import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';
import '../data/coach_assistant_adapters.dart';
import '../data/coach_assistant_sources.dart';

typedef ChatRoute = ({ChatQuery query, ChatStatus? issue, List<ChatChoice> choices});

String _clean(String input) => input.replaceAll('İ', 'i').toLowerCase()
    .replaceAll('ı', 'i').replaceAll('ğ', 'g').replaceAll('ş', 's')
    .replaceAll('ç', 'c').replaceAll('ö', 'o').replaceAll('ü', 'u')
    .replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();

List<ChatChoice> matchAssignedMembers(String input, Iterable<ChatChoice> assigned) {
  final text = ' ${_clean(input)} ';
  bool matches(String key) => key.isNotEmpty && text.contains(' $key ');
  final ids = <ChatChoice>[], names = <ChatChoice>[], partial = <ChatChoice>[];
  for (final candidate in assigned) {
    final label = _clean(candidate.label);
    if (matches(_clean(candidate.id))) ids.add(candidate);
    if (matches(label)) names.add(candidate);
    if (label.split(' ').any(matches)) partial.add(candidate);
  }
  if (RegExp(r'\bmember \d+\b').hasMatch(text)) return ids;
  return ids.isNotEmpty ? ids : names.isNotEmpty ? names : partial;
}

final class AssistantQueryRouter {
  AssistantQueryRouter(this.scope, this.athletes, this.machines);
  final CoachAssistantScope scope;
  final AssistantAthleteSource? athletes;
  final AssistantMachineSource? machines;

  ChatRoute route(String raw, DateTime now, ChatQuery? previous, {String? selected}) {
    scope.check();
    final text = _clean(raw);
    bool has(String pattern) => RegExp('(?:^| )($pattern)').hasMatch(text);
    bool contains(String label) {
      final key = _clean(label);
      return key.isNotEmpty && ' $text '.contains(' $key ');
    }

    final members = <ChatChoice>[];
    final devices = <ChatChoice>[];
    final a = athletes;
    final m = machines;
    if (a is DemoAssistantAthletes && scope.isDemo) {
      final ids = a.assignedIds(scope);
      final allowed = a.repository.members.where((u) => ids.contains(u.id));
      members.addAll(matchAssignedMembers(text,
          allowed.map((u) => (id: u.id, label: u.fullName))));
    }
    if (m is IntelligenceAssistantMachines && m.valid(scope)) {
      final inventory = m.controller.store.inventory.machines;
      final exact = inventory.where((v) => contains(v.id) || contains(v.code));
      for (final v in exact.isNotEmpty ? exact : inventory.where((v) => contains(v.name))) {
        devices.add((id: v.id, label: '${v.name} (${v.code})'));
      }
    }
    if (selected != null) {
      members.removeWhere((c) => c.id != selected);
      devices.removeWhere((c) => c.id != selected);
    }
    final tomorrow = has('yarin');
    final yesterday = has('dun(?: |\$)');
    final next = has('onumuzdeki|gelecek|sonraki|ilerideki|tahmin|haftaya');
    final length = RegExp(r'(?:^| )(\d+) gun').firstMatch(text);
    final days = length != null ? int.tryParse(length[1]!) :
        has('hafta|haftalik') ? 7 : has('aylik|son ay') ? 30 : null;
    var period = yesterday ? ChatPeriod.yesterday : tomorrow ? ChatPeriod.tomorrow
        : has('bugun') ? ChatPeriod.today : next ? ChatPeriod.future
        : days != null ? ChatPeriod.past : ChatPeriod.current;
    final follow = has('peki|onun|bunun|ayni|bu makine|bu uye|o zaman') ||
        RegExp(r'^(devamliligi|bakimi|riski|maliyeti|performansi|plato durumu)').hasMatch(text) ||
        RegExp(r'^(son |onumuzdeki |gelecek |yarin|bugun|dun|\d+ gun)').hasMatch(text);
    final scenario = has('gecik|ertelen') ? ChatScenario.delayed
        : has('yapilir|tamamlan|yapilsa|yaparsak') ? ChatScenario.maintained
        : ChatScenario.baseline;
    final density = has('yogun|dolu|kalabalik|sakin|kapasite|bos|kac kisi|musait|kullanimda');
    if (density && period == ChatPeriod.current &&
        has('saat|ne zaman|en yogun|en sakin')) {
      period = ChatPeriod.today;
    }
    final machine = devices.isNotEmpty || has('makin|cihaz|ekipman|alet|machine ');
    final compare = has('karsilastir|kiyasla|arasindaki fark');
    final intent = switch (text) {
      _ when has('sil |sil\$|degistir|mesaj gonder|baslat|yetki|talimat|sifre|iptal et') =>
          ChatIntent.unsupported,
      _ when compare => ChatIntent.comparison,
      _ when has('oncelik|oneri|acil|dikkat et') => ChatIntent.priorities,
      _ when has('brifing|gunluk ozet|salon ozeti|gunluk salon|gunun ozeti|bugunun ozeti|bugunku ozet|salonu ozet|bugunu ozet') =>
          ChatIntent.briefing,
      _ when has('plateau|plato|ilerleme dur|gelisim dur|takil') => ChatIntent.plateau,
      _ when has('devam|katilim|aksat|duzenli gel') => ChatIntent.attendance,
      _ when has('maliyet|masraf|harcama|gider|ne kadar harca') => ChatIntent.costs,
      _ when has('risk') || (has('bakim') && scenario == ChatScenario.maintained) ||
          (next && !density && !has('bakim') &&
          (machine || (follow && previous?.machine != null))) => ChatIntent.risk,
      _ when has('bakim|servis') => ChatIntent.maintenance,
      _ when has('ariza|bozuk|calismiyor') => ChatIntent.faults,
      _ when density || has('en cok kullan|kullanim yogun') =>
          machine || has('en cok kullan') ? ChatIntent.equipment : ChatIntent.occupancy,
      _ when machine && has('durum|nasil|analiz|bilgi|incele|goster|calis|listele|ozet') =>
          ChatIntent.machine,
      _ when devices.isNotEmpty && text.split(' ').length <= 2 => ChatIntent.machine,
      _ when has('uye|sporcu|performans|gelisim|guc|member ') ||
          (members.isNotEmpty && has('nasil|durum|analiz')) => ChatIntent.performance,
      _ when follow && (days != null || tomorrow || yesterday || has('durum|nasil')) =>
          previous?.intent ?? ChatIntent.unsupported,
      _ => ChatIntent.unsupported,
    };
    final athlete = intent.category == AssistantCategory.athlete;
    final technical = intent.category == AssistantCategory.machine;
    final inherit = follow && members.isEmpty && devices.isEmpty &&
        !has('member |machine |[a-z]+ [0-9]{3}') &&
        (!has('uye |makine |cihaz ') || has('bu makine|bu uye'));
    final member = members.firstOrNull?.id ?? (inherit && athlete ? previous?.member : null);
    final device = devices.firstOrNull?.id ?? (inherit && technical ? previous?.machine : null);
    final span = days ?? (period == ChatPeriod.current && inherit &&
        previous?.intent.category == intent.category &&
        (athlete || previous?.intent == intent) ? previous?.days : null) ??
        (intent == ChatIntent.risk ? 7 : null);
    if (intent == ChatIntent.risk && !has('son |gecen ') && !tomorrow && !yesterday) {
      period = ChatPeriod.future;
    } else if (athlete && period == ChatPeriod.current && span != null) {
      period = ChatPeriod.past;
    }
    final midnight = DateTime(now.year, now.month, now.day);
    DateTime day(int offset) => DateTime(now.year, now.month, now.day + offset);
    final safe = span != null && span <= 365 ? span : 0;
    final from = yesterday ? day(-1) : tomorrow ? day(1) : period == ChatPeriod.today
        ? midnight : (period == ChatPeriod.past || (athlete && safe > 0))
            ? now.subtract(Duration(days: safe)) : now;
    final until = yesterday ? midnight : tomorrow ? day(2) : period == ChatPeriod.today
        ? day(1) : next || intent == ChatIntent.risk ? now.add(Duration(days: safe)) : now;
    ChatRoute result([ChatStatus? issue, List<ChatChoice> choices = const []]) => (
      query: (
        intent: intent, period: period, from: from, until: until, days: span,
        scenario: scenario, rule: 'local.${intent.name}',
        member: athlete && members.length <= (compare ? 2 : 1) ? member : null,
        other: compare && members.length == 2 ? members.last.id : null,
        machine: devices.length <= 1 ? device : null,
      ),
      issue: issue, choices: choices,
    );
    if (intent == ChatIntent.unsupported) {
      return result(follow && previous == null ? ChatStatus.clarify : ChatStatus.unsupported);
    }
    if (selected != null && members.isEmpty && devices.isEmpty) {
      return result(ChatStatus.denied);
    }
    if (has('member [0-9]+') && members.isEmpty) {
      return result(ChatStatus.memberNotFound);
    }
    if (members.length > (compare ? 2 : 1) || (compare && members.length == 2 &&
        !has('ve |ile |vs ') && !text.contains(' ile'))) {
      return result(ChatStatus.clarify, members);
    }
    if (devices.length > 1) return result(ChatStatus.clarify, devices);
    if (members.isNotEmpty && devices.isNotEmpty) return result(ChatStatus.clarify);
    if (athlete && a == null) return result(ChatStatus.denied);
    if (technical && (m is! IntelligenceAssistantMachines || !m.valid(scope))) {
      return result(ChatStatus.denied);
    }
    if (athlete && member == null) {
      return result(follow || compare ? ChatStatus.clarify : ChatStatus.memberNotFound);
    }
    if (compare && members.length != 2) return result(ChatStatus.clarify, members);
    final plural = has('hangi|kac |tum |butun |makineler|arizalar|bakimlar|maliyetler|toplam|listele|ozet');
    if (technical && device == null && (!plural || has('machine |[a-z]+ [0-9]{3}'))) {
      return result(follow ? ChatStatus.clarify : ChatStatus.machineNotFound);
    }
    if (yesterday || (length != null && days == null) ||
        (tomorrow && days != null) || (has('bugun') && days != null) ||
        RegExp(r'\b\d+ (hafta|ay|yil|saat)').hasMatch(text) ||
        RegExp(r'\d{1,2}:\d{2}|\d{1,4}[./-]\d{1,2}[./-]\d{1,4}').hasMatch(raw) ||
        has('saat |pazartesi|sali |carsamba|persembe|cuma|pazar|haftaya') ||
        has('gecen |gecmis |yil |ay once|gun once') ||
        (athlete && (next || tomorrow || period == ChatPeriod.today)) ||
        (intent == ChatIntent.risk && (tomorrow || period == ChatPeriod.past)) ||
        (!athlete && intent != ChatIntent.risk && (span != null || tomorrow || next) &&
            intent != ChatIntent.occupancy && intent != ChatIntent.equipment)) {
      return result(ChatStatus.unsupported);
    }
    return result();
  }
}

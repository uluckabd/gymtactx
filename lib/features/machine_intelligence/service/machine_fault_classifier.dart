import '../model/machine_fault_history_entry.dart';

class MachineFaultClassifier {
  const MachineFaultClassifier();

  static final _patterns = <MachineFaultCategory, RegExp>{
    MachineFaultCategory.motor: RegExp(r'^motor'),
    MachineFaultCategory.cablePulley: RegExp(r'^(kablo|makara|halat)'),
    MachineFaultCategory.weightMechanism: RegExp(r'^(agirlik|plaka|pim)'),
    MachineFaultCategory.displayElectronics: RegExp(r'^(ekran|elektronik|sensor|panel|display)'),
    MachineFaultCategory.electrical: RegExp(r'^(elektrik|sigorta|priz|voltaj|akim)'),
    MachineFaultCategory.fastener: RegExp(r'^(vida|civata|somun|percin|bulon)'),
    MachineFaultCategory.mechanical: RegExp(r'^(mekanik|disli|rulman|mil$|kasnak|kayis)'),
    MachineFaultCategory.wear: RegExp(r'^(asin|yipra|paslan)'),
    MachineFaultCategory.other: RegExp(r'^diger$'),
  };

  MachineFaultCategory classify(MachineFaultHistoryEntry entry) {
    if (entry.category != null) return entry.category!;
    final words = entry.fault.description.toLowerCase()
        .replaceAll('ı', 'i').replaceAll('ç', 'c').replaceAll('ş', 's')
        .replaceAll('ğ', 'g').replaceAll('ü', 'u').replaceAll('ö', 'o')
        .replaceAll(RegExp(r'[\u0300-\u036f]'), '')
        .split(RegExp('[^a-z]+'));
    final matches = _patterns.entries
        .where((rule) => words.any(rule.value.hasMatch))
        .map((rule) => rule.key).toList();
    return matches.length == 1 ? matches.single : MachineFaultCategory.unknown;
  }
}

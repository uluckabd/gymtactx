import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/explore/core/search_debounce.dart';
import 'package:gymtactx/features/explore/service/explore_search_service.dart';
import 'package:gymtactx/product/formatting/decimal_input.dart';
import 'package:gymtactx/product/formatting/duration_format.dart';
import 'package:gymtactx/product/search/search_normalization.dart';
import 'package:gymtactx/product/validation/form_validators.dart';
import 'package:gymtactx/product/widgets/selection_builder.dart';

void main() {
  testWidgets('SelectionBuilder rebuilds only when the selection changes', (
    tester,
  ) async {
    final source = _SelectionSource();
    addTearDown(source.dispose);
    var builds = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SelectionBuilder<int>(
          listenable: source,
          select: () => source.value,
          builder: (context, selection) {
            builds++;
            return Text('$selection');
          },
        ),
      ),
    );

    source.emit(0);
    await tester.pump();
    expect(builds, 1);

    source.emit(7);
    await tester.pump();
    expect(builds, 2);
    expect(find.text('7'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(source.isObserved, isFalse);
  });

  testWidgets('SelectionBuilder uses the current source and selector', (
    tester,
  ) async {
    final first = _SelectionSource();
    final second = _SelectionSource()..emit(2);
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    Widget build(_SelectionSource source, int factor) => Directionality(
      textDirection: TextDirection.ltr,
      child: SelectionBuilder<int>(
        listenable: source,
        select: () => source.value * factor,
        builder: (context, selection) => Text('$selection'),
      ),
    );

    await tester.pumpWidget(build(first, 1));
    expect(first.isObserved, isTrue);

    await tester.pumpWidget(build(second, 3));
    expect(first.isObserved, isFalse);
    expect(second.isObserved, isTrue);
    expect(find.text('6'), findsOneWidget);

    await tester.pumpWidget(build(second, 4));
    expect(find.text('8'), findsOneWidget);
    second.emit(3);
    await tester.pump();
    expect(find.text('12'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(second.isObserved, isFalse);
  });

  test('required and email validation keep the original error order', () {
    String? email(String? value) => validateEmail(
      value,
      requiredMessage: 'required',
      invalidMessage: 'invalid',
    );

    expect(validateRequired(null, 'required'), 'required');
    expect(validateRequired(' \t ', 'required'), 'required');
    expect(validateRequired(' a ', 'required'), isNull);
    expect(email(null), 'required');
    expect(email('  '), 'required');
    expect(email('name@example'), 'invalid');
    expect(email('name @example.com'), 'invalid');
    expect(email(' name@example.com '), isNull);
    expect(validateAfterSubmit(false), AutovalidateMode.disabled);
    expect(validateAfterSubmit(true), AutovalidateMode.onUserInteraction);
  });

  test('indexed and literal search keep their different normalization', () {
    expect(
      normalizeIndexedSearch('  İç  DIŞ\tGÖĞÜS ÇÖZÜM  '),
      'ic dis gogus cozum',
    );
    expect(normalizeSearch('  GÖĞÜS  A  '), 'göğüs  a');
    expect(normalizeSearch('  A  ', trim: false), '  a  ');
    expect(normalizeIndexedSearch(' \t '), isEmpty);

    const search = ExploreSearchService();
    final expected = search.search('bench press');
    expect(expected, isNotEmpty);
    expect(search.search('  PRESS   BENCH  press  '), orderedEquals(expected));
    expect(search.search('  '), isEmpty);
  });

  testWidgets('SearchDebounce waits 300 ms and cancels replaced work', (
    tester,
  ) async {
    final debounce = SearchDebounce();
    final calls = <String>[];

    debounce.schedule(() => calls.add('first'));
    await tester.pump(const Duration(milliseconds: 299));
    expect(calls, isEmpty);

    debounce.schedule(() => calls.add('second'));
    await tester.pump(const Duration(milliseconds: 299));
    expect(calls, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(calls, ['second']);

    debounce.schedule(() => calls.add('cancelled'));
    debounce.cancel();
    await tester.pump(SearchDebounce.delay);
    expect(calls, ['second']);
  });

  test(
    'decimal parsing accepts comma and dot without enforcing field rules',
    () {
      expect(parseDecimalInput(' 12,5 '), 12.5);
      expect(tryParseDecimalInput('12.5'), 12.5);
      expect(tryParseDecimalInput('-1,5'), -1.5);
      expect(tryParseDecimalInput('0'), 0);
      expect(tryParseDecimalInput('NaN')!.isNaN, isTrue);
      expect(tryParseDecimalInput('1,2.3'), isNull);
      expect(tryParseDecimalInput(''), isNull);
      expect(() => parseDecimalInput('bad'), throwsFormatException);
    },
  );

  test('elapsed time and countdown keep their different hour behavior', () {
    const duration = Duration(hours: 1, minutes: 2, seconds: 3);
    expect(formatElapsedDuration(Duration.zero), '00:00');
    expect(
      formatElapsedDuration(const Duration(minutes: 3, seconds: 4)),
      '03:04',
    );
    expect(formatElapsedDuration(duration), '1:02:03');
    expect(formatCountdown(duration.inSeconds), '62:03');
    expect(formatCountdown(-1), '00:00');
  });
}

class _SelectionSource extends ChangeNotifier {
  int value = 0;
  bool get isObserved => hasListeners;

  void emit(int next) {
    value = next;
    notifyListeners();
  }
}

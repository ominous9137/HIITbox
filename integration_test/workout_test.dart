import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiitbox/editor/general_tab.dart';
import 'package:hiitbox/main.dart' as app;
import 'package:hiitbox/workout/phrases.dart';
import 'package:integration_test/integration_test.dart';

/// Loopt op een toestel met een lege app: maakt een timer en doet de hele
/// workout, met de echte teller op de achtergrond.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('een workout van begin tot einde', (tester) async {
    app.main();
    await _waitFor(tester, find.byKey(const Key('new-timer')));
    await tester.tap(find.byKey(const Key('new-timer')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('name')), 'Test');
    await _fill(tester, 'get-ready', 6);
    await _fill(tester, 'warmup-exercises', 2);
    await _fill(tester, 'warmup', 6);
    await _fill(tester, 'warmup-pause', 8);
    await _fill(tester, 'exercises', 2);
    await _fill(tester, 'work', 4);
    await _fill(tester, 'rest', 3);
    await _fill(tester, 'cooldown', 3);

    await tester.tap(find.byKey(const Key('exercises-tab')));
    await tester.pumpAndSettle();
    await _name(tester, 'warmup-0-0', 'Rekken');
    await _name(tester, 'warmup-0-1', 'Springen');
    await _name(tester, 'exercise-0-0', 'Pompen');
    await _name(tester, 'exercise-0-1', 'Squats');

    // De eerste tik bewaart, de tweede start.
    await tester.tap(find.byKey(const Key('main-button')));
    await _waitFor(tester, find.byIcon(Icons.play_arrow));
    await tester.tap(find.byKey(const Key('main-button')));

    final seen = await _watchWorkout(tester);
    expect(motivations, contains(seen.removeAt(0)));
    expect(praises, contains(seen.removeLast()));
    expect(seen, [
      'Maak je klaar · straks: REKKEN',
      'REKKEN',
      'Opwarming · straks: SPRINGEN',
      'SPRINGEN',
      'Opwarming · straks: PAUZE',
      'PAUZE',
      'Pauze · straks: POMPEN',
      'POMPEN',
      'Rust · straks: SQUATS',
      'SQUATS',
    ]);
  });
}

/// Alles wat er na elkaar groot in beeld komt, tot de workout klaar is.
Future<List<String>> _watchWorkout(WidgetTester tester) async {
  final seen = <String>[];
  final finished = find.text('Goed gedaan!');
  final end = DateTime.now().add(const Duration(seconds: 90));
  while (finished.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Blijft hangen na $seen');
    await tester.pump(const Duration(milliseconds: 100));
    final shown = [
      ..._lastText(tester, find.textContaining('· straks:')),
      ..._lastText(
          tester,
          find.descendant(
              of: find.byKey(const Key('step-text')),
              matching: find.byType(Text))),
    ].join(' ');
    if (shown.isNotEmpty && (seen.isEmpty || seen.last != shown)) {
      seen.add(shown);
    }
  }
  return seen;
}

/// Tijdens een overgang staan de oude en de nieuwe tekst er allebei, de nieuwe
/// als laatste.
Iterable<String> _lastText(WidgetTester tester, Finder finder) => tester
    .widgetList<Text>(finder)
    .map((text) => text.data!)
    .toList()
    .reversed
    .take(1);

Future<void> _fill(WidgetTester tester, String key, int value) async {
  final row = find.byKey(Key(key));
  await tester.scrollUntilVisible(
    row,
    80,
    scrollable: find
        .descendant(
            of: find.byType(GeneralTab), matching: find.byType(Scrollable))
        .first,
  );
  // Een tijd heeft een vak voor de minuten en een voor de seconden.
  final field =
      find.descendant(of: row, matching: find.byType(EditableText)).last;
  await tester.enterText(field, '$value');
  await tester.pumpAndSettle();
}

Future<void> _name(WidgetTester tester, String key, String name) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, name);
  await tester.pumpAndSettle();
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) fail('Niet gevonden: $finder');
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
}

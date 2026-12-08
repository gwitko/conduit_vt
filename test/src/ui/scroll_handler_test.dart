import 'package:conduit_vt/xterm.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String>> swipe(WidgetTester tester, String setup) async {
    final output = <String>[];
    final terminal = Terminal(onOutput: output.add);
    terminal.write(setup);
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: TerminalView(terminal))),
    );
    await tester.drag(find.byType(TerminalView), const Offset(0, 200));
    await tester.pumpAndSettle();
    return output;
  }

  testWidgets(
    'swipes are wheel reports when the app asks for them, even on the main '
    'screen (vim with mouse=a over mosh)',
    (tester) async {
      final output = await swipe(tester, '\x1b[?1002h\x1b[?1006h');
      // Swiping down scrolls up: SGR wheel up is button 64, no modifiers.
      expect(output, isNotEmpty);
      expect(output.toSet(), {'\x1b[<64;31;19M'});
    },
  );

  testWidgets(
    'swipes on the main screen without mouse reporting send nothing',
    (tester) async {
      final output = await swipe(tester, 'hello');
      expect(output, isEmpty);
    },
  );

  testWidgets('swipes in the alternate screen still become arrow keys', (
    tester,
  ) async {
    final output = await swipe(tester, '\x1b[?1049h');
    expect(output.join(), contains('\x1b[A'));
  });
}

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

  testWidgets(
    'wheel reports use the row under the finger, below a header too '
    '(opencode scrolls the element under the pointer)',
    (tester) async {
      Future<String> report({required double header}) async {
        final output = <String>[];
        final terminal = Terminal(onOutput: output.add)
          ..write('\x1b[?1049h\x1b[?1003h\x1b[?1006h');
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  SizedBox(height: header),
                  SizedBox(height: 300, child: TerminalView(terminal)),
                ],
              ),
            ),
          ),
        );
        await tester.drag(find.byType(TerminalView), const Offset(0, 100));
        await tester.pumpAndSettle();
        expect(output, isNotEmpty);
        return output.first;
      }

      final plain = await report(header: 0);
      final belowHeader = await report(header: 150);
      expect(belowHeader, plain);
    },
  );

  testWidgets('swipes in the alternate screen still become arrow keys', (
    tester,
  ) async {
    final output = await swipe(tester, '\x1b[?1049h');
    expect(output.join(), contains('\x1b[A'));
  });
}

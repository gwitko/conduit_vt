import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:conduit_vt/xterm.dart';

void main() {
  testWidgets('mouse report row is the screen row when there is scrollback',
      (tester) async {
    final output = <String>[];
    final terminal = Terminal(onOutput: output.add);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TerminalView(
          terminal,
          controller: TerminalController(pointerInputs: PointerInputs.all()),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    // Push lines into scrollback, then turn on SGR mouse reporting.
    for (var i = 0; i < terminal.viewHeight + 7; i++) {
      terminal.write('line $i\r\n');
    }
    await tester.pumpAndSettle();
    expect(terminal.buffer.scrollBack, greaterThan(0));
    terminal.write('\x1b[?1000h\x1b[?1006h');
    output.clear();

    // The view sticks to the bottom, so the last screen row ends at the
    // bottom edge; a press just above it is on screen row viewHeight.
    final size = tester.getSize(find.byType(TerminalView));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.down(Offset(1, size.height - 3)));
    await tester.pumpAndSettle();

    expect(output.join(), startsWith('\x1b[<0;1;${terminal.viewHeight}M'));
  });

  testWidgets('a press on a scrollback row is not reported', (tester) async {
    final output = <String>[];
    final terminal = Terminal(onOutput: output.add);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: TerminalView(
          terminal,
          controller: TerminalController(pointerInputs: PointerInputs.all()),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    for (var i = 0; i < terminal.viewHeight + 7; i++) {
      terminal.write('line $i\r\n');
    }
    await tester.pumpAndSettle();
    terminal.write('\x1b[?1000h\x1b[?1006h');
    output.clear();

    // Scroll the view to the top of the scrollback and press there.
    await tester.drag(find.byType(TerminalView), const Offset(0, 3000));
    await tester.pumpAndSettle();
    output.clear();
    final pointer = TestPointer(2, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.down(const Offset(1, 20)));
    await tester.pumpAndSettle();

    expect(output.join(), isNot(contains('\x1b[<0;')));
  });
}

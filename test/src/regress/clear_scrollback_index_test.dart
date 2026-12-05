import 'package:test/test.dart';
import 'package:conduit_vt/xterm.dart';

void main() {
  group('clearScrollback (ESC[3J) keeps line indexes', () {
    test('line.index matches its position after scrollback is trimmed', () {
      final terminal = Terminal();
      terminal.resize(20, 10);
      // 25 lines into a 10-row view: 15+ lines go to scrollback.
      for (var i = 0; i < 25; i++) {
        terminal.write('line $i\r\n');
      }
      final scrollBack = terminal.buffer.scrollBack;
      expect(scrollBack, greaterThan(0));

      terminal.write('\x1b[3J');
      expect(terminal.buffer.scrollBack, 0);

      final lines = terminal.buffer.lines;
      for (var i = 0; i < lines.length; i++) {
        expect(lines[i].index, i, reason: 'row $i (scrollBack was $scrollBack)');
      }
    });

    test('a selection anchored after ESC[3J selects the row touched', () {
      final terminal = Terminal();
      terminal.resize(20, 10);
      for (var i = 0; i < 25; i++) {
        terminal.write('line $i\r\n');
      }
      terminal.write('\x1b[3J');

      final buffer = terminal.buffer;
      final anchor = buffer.createAnchorFromOffset(const CellOffset(0, 2));
      expect(anchor.y, 2);
      final text = buffer.getText(BufferRangeLine(
        const CellOffset(0, 2),
        const CellOffset(20, 2),
      ));
      expect(text.trim(), buffer.lines[2].getText().trim());
    });

    test('clearScrollback then more output keeps indexes', () {
      final terminal = Terminal();
      terminal.resize(20, 10);
      for (var i = 0; i < 25; i++) {
        terminal.write('a $i\r\n');
      }
      terminal.write('\x1b[3J');
      for (var i = 0; i < 7; i++) {
        terminal.write('b $i\r\n');
      }
      final lines = terminal.buffer.lines;
      for (var i = 0; i < lines.length; i++) {
        expect(lines[i].index, i);
      }
    });
  });
}

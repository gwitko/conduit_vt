import 'package:test/test.dart';
import 'package:conduit_vt/xterm.dart';

void main() {
  test('width change after ESC[3J keeps rows in order', () {
    final terminal = Terminal();
    terminal.resize(20, 10);
    for (var i = 0; i < 25; i++) {
      terminal.write('row$i\r\n');
    }
    terminal.write('\x1b[3J');
    final before = [for (var i = 0; i < terminal.buffer.lines.length; i++)
      terminal.buffer.lines[i].getText().trimRight()];
    terminal.resize(30, 10);
    final after = [for (var i = 0; i < terminal.buffer.lines.length; i++)
      terminal.buffer.lines[i].getText().trimRight()];
    expect(after.take(before.length).toList(), before);
    for (var i = 0; i < terminal.buffer.lines.length; i++) {
      expect(terminal.buffer.lines[i].index, i);
    }
  });

  test('width change with full scrollback keeps rows in order', () {
    final terminal = Terminal(maxLines: 30);
    terminal.resize(20, 10);
    for (var i = 0; i < 45; i++) {
      terminal.write('row$i\r\n');
    }
    final before = [for (var i = 0; i < terminal.buffer.lines.length; i++)
      terminal.buffer.lines[i].getText().trimRight()];
    terminal.resize(30, 10);
    final after = [for (var i = 0; i < terminal.buffer.lines.length; i++)
      terminal.buffer.lines[i].getText().trimRight()];
    expect(after.take(before.length).toList(), before);
  });
}

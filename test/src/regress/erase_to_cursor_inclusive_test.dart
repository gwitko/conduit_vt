import 'package:test/test.dart';
import 'package:conduit_vt/xterm.dart';

String row(Terminal t, int y) =>
    t.buffer.lines[t.buffer.scrollBack + y].getText().trimRight();

void main() {
  test('EL1 (ESC[1K) erases through the cursor cell', () {
    final t = Terminal();
    t.resize(20, 5);
    t.write('abcdefgh');
    // Cursor to column 4 (1-based), i.e. on 'd'.
    t.write('\x1b[1;4H\x1b[1K');
    expect(row(t, 0), '    efgh');
  });

  test('tmux-style redraw of an indented line leaves no stale char', () {
    final t = Terminal();
    t.resize(20, 5);
    t.write('xxxxxxxxxx');
    // tmux clears a 4-cell indent with the cursor on its last cell, then EL1,
    // then writes the text after it.
    t.write('\x1b[1;4H\x1b[1K\x1b[1;5Hfoo\x1b[K');
    expect(row(t, 0), '    foo');
  });

  test('ED1 (ESC[1J) erases through the cursor cell', () {
    final t = Terminal();
    t.resize(20, 5);
    t.write('aaaa\r\nbbbbbbbb');
    t.write('\x1b[2;3H\x1b[1J');
    expect(row(t, 0), '');
    expect(row(t, 1), '   bbbbb');
  });
}

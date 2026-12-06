import 'package:test/test.dart';
import 'package:conduit_vt/xterm.dart';

void main() {
  group('Alt + letter', () {
    for (final (key, ch) in [
      (TerminalKey.keyX, 'x'),
      (TerminalKey.keyC, 'c'),
      (TerminalKey.keyA, 'a'),
      (TerminalKey.keyZ, 'z'),
    ]) {
      test('Alt+$ch sends ESC + lowercase $ch', () {
        final out = <String>[];
        final t = Terminal(onOutput: out.add);
        t.keyInput(key, alt: true);
        expect(out.join(), '\x1b$ch');
      });
    }
  });
}

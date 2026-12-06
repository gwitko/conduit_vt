import 'package:test/test.dart';
import 'package:conduit_vt/xterm.dart';

void main() {
  group('paste line endings', () {
    test('LF and CRLF become CR without bracketed paste', () {
      final out = <String>[];
      final t = Terminal(onOutput: out.add);
      t.paste('one\ntwo\r\nthree\rfour');
      expect(out.join(), 'one\rtwo\rthree\rfour');
    });

    test('LF and CRLF become CR inside bracketed paste', () {
      final out = <String>[];
      final t = Terminal(onOutput: out.add);
      t.write('\x1b[?2004h');
      t.paste('one\ntwo\r\nthree');
      expect(out.join(), '\x1b[200~one\rtwo\rthree\x1b[201~');
    });
  });
}

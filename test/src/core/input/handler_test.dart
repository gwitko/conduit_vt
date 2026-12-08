import 'package:test/test.dart';
import 'package:conduit_vt/src/core/input/keytab/keytab.dart';
import 'package:conduit_vt/xterm.dart';

void main() {
  group('defaultInputHandler', () {
    // Xterm PC-Style Function Keys: 1 + Shift + 2*Alt + 4*Ctrl.
    // https://invisible-island.net/xterm/ctlseqs/ctlseqs.txt
    const modifiers = [
      ('no modifiers', 0, '\x1b['),
      ('Shift', 1, '\x1b[1;2'),
      ('Alt', 2, '\x1b[1;3'),
      ('Shift+Alt', 3, '\x1b[1;4'),
      ('Ctrl', 4, '\x1b[1;5'),
      ('Shift+Ctrl', 5, '\x1b[1;6'),
      ('Ctrl+Alt', 6, '\x1b[1;7'),
      ('Shift+Ctrl+Alt', 7, '\x1b[1;8'),
    ];
    for (final key in {
      TerminalKey.arrowUp: 'A',
      TerminalKey.arrowDown: 'B',
    }.entries) {
      for (final (name, bits, prefix) in modifiers) {
        test('${key.key.name} preserves $name', () {
          final output = <String>[];
          final terminal = Terminal(onOutput: output.add);

          expect(
            terminal.keyInput(
              key.key,
              shift: bits & 1 != 0,
              alt: bits & 2 != 0,
              ctrl: bits & 4 != 0,
            ),
            isTrue,
          );
          expect(output, ['$prefix${key.value}']);
        });
      }
    }

    test('supports numpad enter', () {
      final output = <String>[];
      final terminal = Terminal(onOutput: output.add);
      terminal.keyInput(TerminalKey.numpadEnter);
      expect(output, ['\r']);
    });
  });

  group('KeytabInputHandler', () {
    test('can insert modifier code', () {
      final handler = KeytabInputHandler(
        Keytab.parse(r'key Home +AnyMod : "\E[1;*H"'),
      );

      final terminal = Terminal(inputHandler: handler);

      late String output;

      terminal.onOutput = (data) {
        output = data;
      };

      terminal.keyInput(TerminalKey.home, ctrl: true);

      expect(output, '\x1b[1;5H');

      terminal.keyInput(TerminalKey.home, shift: true);

      expect(output, '\x1b[1;2H');
    });
  });
}

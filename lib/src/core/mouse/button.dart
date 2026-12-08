enum TerminalMouseButton {
  left(id: 0),

  middle(id: 1),

  right(id: 2),

  wheelUp(id: 64, isWheel: true),

  wheelDown(id: 64 + 1, isWheel: true),

  wheelLeft(id: 64 + 2, isWheel: true),

  wheelRight(id: 64 + 3, isWheel: true);

  /// The id that is used to report a button press or release to the terminal.
  ///
  /// Wheel buttons are X11 buttons 4 to 7, which xterm reports as 64 plus 0
  /// to 3. Adding 4 on top would set the Shift bit: 68 is Shift+wheel up,
  /// which vim scrolls a whole page for.
  final int id;

  /// Whether this button is a mouse wheel button.
  final bool isWheel;

  const TerminalMouseButton({required this.id, this.isWheel = false});
}

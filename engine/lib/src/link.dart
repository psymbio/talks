import 'link_stub.dart' if (dart.library.html) 'link_web.dart' as impl;

/// Where the deck is: which slide, which step, and whether the screen is
/// blanked. This is the whole of what gets shared between windows.
class DeckPosition {
  const DeckPosition({
    required this.index,
    required this.step,
    required this.epoch,
    this.blank = false,
  });

  final int index;
  final int step;
  final int epoch;
  final bool blank;

  Map<String, Object> toMap() =>
      {'i': index, 's': step, 'e': epoch, 'b': blank};

  static DeckPosition? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final i = raw['i'], s = raw['s'], e = raw['e'];
    if (i is! int || s is! int || e is! int) return null;
    return DeckPosition(
      index: i,
      step: s,
      epoch: e,
      blank: raw['b'] == true,
    );
  }
}

/// A channel between two windows showing the same deck: the presenter
/// console and the audience view.
///
/// Every method is allowed to fail quietly. If the platform has no way to
/// do this — a desktop build, a browser that blocks the popup, a renderer
/// without BroadcastChannel — [available] is false and the deck falls back
/// to the single-window presenter overlay, which always works.
abstract class DeckLink {
  /// False when there is no way to talk to another window here.
  bool get available;

  /// How the two windows are talking, for the status line in the console:
  /// 'broadcast channel', 'local storage', or why not.
  String get transport;

  /// True when this window is the audience view rather than the console.
  bool get isAudience;

  void listen(void Function(DeckPosition) onPosition);

  void send(DeckPosition position);

  /// Opens the audience window. Returns false if the browser blocked it,
  /// which is the common failure and needs a visible message.
  bool openAudienceWindow();

  /// Asks the browser for fullscreen. Does nothing where unsupported.
  void requestFullscreen();

  void dispose();
}

DeckLink createDeckLink() => impl.createDeckLink();

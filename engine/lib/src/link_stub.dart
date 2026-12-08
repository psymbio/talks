import 'link.dart';

/// The no-op link, used anywhere that cannot open a second window: desktop
/// builds, tests, the PNG exporter. The deck checks [DeckLink.available]
/// and falls back to the in-window presenter overlay.
class NullDeckLink implements DeckLink {
  @override
  bool get available => false;

  @override
  String get transport => 'not available on this platform';

  @override
  bool get isAudience => false;

  @override
  void listen(void Function(DeckPosition) onPosition) {}

  @override
  void send(DeckPosition position) {}

  @override
  bool openAudienceWindow() => false;

  @override
  void requestFullscreen() {}

  @override
  void dispose() {}
}

DeckLink createDeckLink() => NullDeckLink();

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'link.dart';
import 'pen.dart';
import 'presenter.dart';
import 'slide.dart';
import 'state.dart';
import 'timeline.dart';
import 'touch.dart';

/// Navigation + global state for a deck. Get it with `Deck.of(context)`.
class DeckController extends ChangeNotifier {
  int length = 0;
  final DeckState state = DeckState();

  int _index = 0;
  int _epoch = 0;
  bool _blank = false;
  SlideTimeline? _timeline;

  /// Called whenever the position changes, so a mirror window can follow.
  /// Set by the deck; ignore it elsewhere.
  void Function()? onMoved;

  int get index => length == 0 ? 0 : _index.clamp(0, length - 1);

  /// Changes on every navigation or restart. The deck keys the current slide
  /// on this, so a new epoch means a fresh slide with fresh animations.
  int get epoch => _epoch;

  /// The clock of the slide on screen, once it has mounted. Exporters and
  /// tooling use it to fast-forward a slide to its finished state.
  SlideTimeline? get timeline => _timeline;

  void attach(SlideTimeline newTimeline) => _timeline = newTimeline;

  void detach(SlideTimeline timeline) {
    if (identical(_timeline, timeline)) _timeline = null;
  }

  void goTo(int i) {
    final target = i.clamp(0, length - 1);
    if (target == index) return;
    _index = target;
    _epoch++;
    _moved();
  }

  /// Advances the current slide's next step, or moves to the next slide if
  /// the slide has no steps left.
  void next() {
    final timeline = _timeline;
    if (timeline != null && timeline.advance()) {
      _moved();
      return;
    }
    nextSlide();
  }

  /// Rewinds the current slide by one step, or moves to the previous slide
  /// if it is already at its first step.
  void previous() {
    final timeline = _timeline;
    if (timeline != null && timeline.retreat()) {
      _moved();
      return;
    }
    previousSlide();
  }

  void nextSlide() => goTo(index + 1);
  void previousSlide() => goTo(index - 1);

  /// Replays the current slide from the start.
  void restart() {
    _epoch++;
    _moved();
  }

  /// A black audience screen, for when attention should be on you rather
  /// than the slide. The presenter view keeps showing everything.
  bool get blank => _blank;

  void toggleBlank() {
    _blank = !_blank;
    _moved();
  }

  /// Jumps to an exact position without echoing it back out again — used
  /// when following another window.
  void applyRemote(int index, int step, {bool blank = false}) {
    final target = index.clamp(0, length == 0 ? 0 : length - 1);
    var changed = false;
    if (target != _index) {
      _index = target;
      _epoch++;
      changed = true;
    }
    if (blank != _blank) {
      _blank = blank;
      changed = true;
    }
    if (changed) notifyListeners();

    // The slide for a new index mounts on the next frame, so its steps can
    // only be set after that.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final t = _timeline;
      if (t != null && t.step != step) t.goToStep(step);
    });
  }

  void _moved() {
    notifyListeners();
    onMoved?.call();
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }
}

/// The root of a presentation.
///
/// Controls
///   click / → / Space / PageDown   next step, then next slide
///   ← / PageUp                     previous step, then previous slide
///   ↓ / ↑                          skip straight to next / previous slide
///   R                              restart current slide
///   Home / End                     first / last slide
///   P                              presenter view on this window
///   O                              open the audience window (web)
///   B                              blank the audience screen
///   F                              fullscreen (web)
///
/// Presenting on a projector
///
/// Press O and the deck opens a second browser window showing the slides
/// alone; drag that to the projector and fullscreen it, and keep the
/// presenter view on the laptop. The two windows stay in step over a
/// BroadcastChannel, with localStorage as a second path.
///
/// Every part of that has a fallback, because projectors are where things
/// break:
///
///   * Popup blocked, or no second window? Press P for the presenter view
///     in this window. Notes and the next slide live there, so a mirrored
///     display still works — you just toggle P off before the audience
///     sees it, or use B to blank.
///   * Need the audience window by hand? It is this page's URL with
///     `#audience` on the end. Open it in any window, on any screen.
///   * Windows drifted apart? Any navigation in either window resends the
///     position, so one press of → re-syncs them.
///
/// Slides are laid out on a fixed [size] canvas that is scaled to fit the
/// window, so use absolute sizes (e.g. fontSize: 96) in your slides.
class Deck extends StatefulWidget {
  const Deck({
    super.key,
    required this.slides,
    this.controller,
    this.size = const Size(1920, 1080),
    this.theme,
    this.background,
    this.presenterEnabled = true,
  });

  final List<SlideFn> slides;

  /// Drive the deck from outside — an exporter, a remote, a test. When
  /// omitted the deck makes and owns its own controller.
  final DeckController? controller;
  final Size size;
  final ThemeData? theme;

  /// Defaults to the theme's scaffold background colour.
  final Color? background;

  /// Set false for kiosk-style playback with no presenter view and no
  /// audience window — the PNG exporter uses this.
  final bool presenterEnabled;

  static DeckController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_DeckScope>();
    assert(scope != null, 'Deck.of() called outside of a Deck.');
    return scope!.controller;
  }

  @override
  State<Deck> createState() => _DeckState();
}

class _DeckState extends State<Deck> {
  late final DeckController _controller =
      widget.controller ?? DeckController();

  late final DeckLink _link = createDeckLink();

  /// True in the window that is showing slides to the room.
  bool get _isAudience => widget.presenterEnabled && _link.isAudience;

  /// The pen that draws on the slide, so D, Z and C can reach it.
  final _ink = GlobalKey<InkLayerState>();

  bool _presenting = false;
  bool _audienceOpen = false;
  String _popupMessage = '';

  /// Guards against the two windows bouncing a position back and forth.
  bool _applyingRemote = false;

  @override
  void initState() {
    super.initState();
    if (!widget.presenterEnabled) return;

    _controller.onMoved = _publish;
    _link.listen((position) {
      if (!mounted) return;
      _applyingRemote = true;
      _controller.applyRemote(position.index, position.step,
          blank: position.blank);
      // Release the guard after the frame this triggers.
      SchedulerBinding.instance.addPostFrameCallback((_) {
        _applyingRemote = false;
      });
    });
  }

  void _publish() {
    if (_applyingRemote || !widget.presenterEnabled) return;
    _link.send(DeckPosition(
      index: _controller.index,
      step: _controller.timeline?.step ?? 0,
      epoch: _controller.epoch,
      blank: _controller.blank,
    ));
  }

  void _togglePresenter() {
    if (!widget.presenterEnabled || _isAudience) return;
    setState(() => _presenting = !_presenting);
  }

  void _openAudience() {
    // The audience window must not spawn another audience window.
    if (_isAudience || !_link.available) return;
    final opened = _link.openAudienceWindow();
    setState(() {
      _audienceOpen = opened;
      _popupMessage = opened
          ? ''
          : 'The browser blocked the popup. Allow popups for this page, or '
              'open this URL with #audience on the end in a second window.';
    });
    // Send the current position straight away, so a window opened mid-talk
    // lands on the right slide rather than on slide one.
    if (opened) {
      Future.delayed(const Duration(milliseconds: 400), _publish);
    }
  }

  @override
  void dispose() {
    _controller.onMoved = null;
    _link.dispose();
    // Only dispose a controller this deck made; a caller's outlives it.
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller..length = widget.slides.length;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: widget.theme ?? ThemeData.dark(useMaterial3: true),
      home: _DeckScope(
        controller: c,
        child: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.arrowRight): c.next,
            const SingleActivator(LogicalKeyboardKey.space): c.next,
            const SingleActivator(LogicalKeyboardKey.pageDown): c.next,
            const SingleActivator(LogicalKeyboardKey.arrowLeft): c.previous,
            const SingleActivator(LogicalKeyboardKey.pageUp): c.previous,
            const SingleActivator(LogicalKeyboardKey.arrowDown): c.nextSlide,
            const SingleActivator(LogicalKeyboardKey.arrowUp): c.previousSlide,
            const SingleActivator(LogicalKeyboardKey.keyR): c.restart,
            const SingleActivator(LogicalKeyboardKey.home): () => c.goTo(0),
            const SingleActivator(LogicalKeyboardKey.end): () =>
                c.goTo(c.length - 1),
            // The audience window ignores P: the console belongs on the
            // laptop, never on the projector.
            const SingleActivator(LogicalKeyboardKey.keyP): _togglePresenter,
            const SingleActivator(LogicalKeyboardKey.keyO): _openAudience,
            const SingleActivator(LogicalKeyboardKey.keyB): c.toggleBlank,
            const SingleActivator(LogicalKeyboardKey.keyD): () =>
                _ink.currentState?.toggle(),
            const SingleActivator(LogicalKeyboardKey.keyC): () =>
                _ink.currentState?.clear(),
            const SingleActivator(LogicalKeyboardKey.keyF):
                _link.requestFullscreen,
          },
          child: Focus(
            autofocus: true,
            child: Scaffold(
              backgroundColor: widget.background,
              body: Stack(
                children: [
                  // The pen sits over the slide, under the presenter
                  // console and the blanking screen. It is rebuilt whenever
                  // the deck moves so that it sees the new slide and can
                  // wipe the previous one's marks.
                  ListenableBuilder(
                    listenable: c,
                    builder: (context, _) => TouchHud(
                      controller: c,
                      total: widget.slides.length,
                      child: InkLayer(
                        key: _ink,
                        slideKey: c.index,
                        child: _slideSurface(c),
                      ),
                    ),
                  ),
                  // A blanked audience screen. The presenter window keeps
                  // showing the slide underneath its console.
                  if (c.blank && !_presenting)
                    const Positioned.fill(
                      child: ColoredBox(color: Colors.black),
                    ),
                  if (_presenting)
                    Positioned.fill(
                      child: PresenterOverlay(
                        controller: c,
                        slides: widget.slides,
                        size: widget.size,
                        theme: widget.theme ??
                            ThemeData.dark(useMaterial3: true),
                        statusLine: _link.available
                            ? 'linked by ${_link.transport}'
                            : 'single window — no audience link here',
                        audienceOpen: _audienceOpen,
                        onOpenAudience:
                            _link.available ? _openAudience : null,
                        onClose: _togglePresenter,
                      ),
                    ),
                  if (_popupMessage.isNotEmpty)
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 24,
                      child: _Notice(
                        message: _popupMessage,
                        onDismiss: () =>
                            setState(() => _popupMessage = ''),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The slide itself, at its fixed canvas size, scaled to the window.
  Widget _slideSurface(DeckController c) {
    return Center(
                child: FittedBox(
                  child: SizedBox.fromSize(
                    size: widget.size,
                    // A click anywhere moves on, a finger gets sides and
                    // swipes, and right-click is left to the platform so
                    // the copy menu still works on selected text.
                    child: _Moves(
                      controller: c,
                      // Lets the audience (and the presenter) select and
                      // copy any text on a slide. Dragging with a mouse
                      // selects it instead of advancing; a plain click and
                      // the arrow keys still move the deck.
                      child: SelectionArea(
                        child: ListenableBuilder(
                          listenable: c,
                          builder: (context, _) => KeyedSubtree(
                            key: ValueKey(c.epoch),
                            child: SlideHost(
                              slide: widget.slides[c.index](),
                              controller: c,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
  }
}


/// Pointer handling for the slide surface.
///
/// A mouse keeps the old behaviour: a click anywhere moves on, and dragging
/// selects text. A finger gets what a phone reader expects — the left third
/// goes back and the rest moves on, and a swipe does the same thing — which
/// is why the horizontal drag is restricted to touch: on a laptop it would
/// fight with selecting text.
class _Moves extends StatelessWidget {
  const _Moves({required this.controller, required this.child});

  final DeckController controller;
  final Widget child;

  /// How far left of the slide counts as "go back", for a finger.
  static const _backZone = 0.32;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      behavior: HitTestBehavior.opaque,
      gestures: {
        TapGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
          TapGestureRecognizer.new,
          (r) => r.onTapUp = (details) {
            final width = context.size?.width ?? 0;
            final back = details.kind == PointerDeviceKind.touch &&
                width > 0 &&
                details.localPosition.dx < width * _backZone;
            back ? controller.previous() : controller.next();
          },
        ),
        HorizontalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<
            HorizontalDragGestureRecognizer>(
          () => HorizontalDragGestureRecognizer(
            supportedDevices: const {PointerDeviceKind.touch},
          ),
          (r) => r.onEnd = (details) {
            final v = details.primaryVelocity ?? 0;
            if (v > 220) {
              controller.previous();
            } else if (v < -220) {
              controller.next();
            }
          },
        ),
      },
      child: child,
    );
  }
}

/// A one-line message over the deck, used when the browser refuses
/// something and the presenter needs to know why.
class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2A1518),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                    color: Color(0xFFFFD9DD), fontSize: 17, height: 1.4),
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              icon: const Icon(Icons.close, color: Color(0xFFFFD9DD)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckScope extends InheritedWidget {
  const _DeckScope({required this.controller, required super.child});

  final DeckController controller;

  @override
  bool updateShouldNotify(_DeckScope oldWidget) =>
      controller != oldWidget.controller;
}

/// A still of one slide at one step, laid out on the deck's canvas and
/// scaled to whatever box it is given. The presenter view uses two of
/// these; nothing about them touches the live deck.
class SlidePreview extends StatefulWidget {
  const SlidePreview({
    super.key,
    required this.slides,
    required this.index,
    required this.size,
    required this.theme,
    this.step = 0,
  });

  final List<SlideFn> slides;
  final int index;
  final Size size;
  final ThemeData theme;

  /// Which click to show. The "next slide" thumbnail uses 0, so it shows
  /// what the audience will see when it first appears.
  final int step;

  @override
  State<SlidePreview> createState() => _SlidePreviewState();
}

class _SlidePreviewState extends State<SlidePreview> {
  late final DeckController _controller = DeckController()
    ..length = widget.slides.length;

  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(SlidePreview old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index || old.step != widget.step) _apply();
  }

  void _apply() {
    _controller.applyRemote(widget.index, widget.step);
    // The slide mounts on the next frame; park its clocks then, so the
    // thumbnail is a still rather than a animation starting over.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _controller.timeline?.settleTo(widget.step);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final index = widget.index.clamp(0, widget.slides.length - 1);
    return Theme(
      data: widget.theme,
      child: Material(
        color: widget.theme.scaffoldBackgroundColor,
        child: FittedBox(
          child: SizedBox.fromSize(
            size: widget.size,
            child: _DeckScope(
              controller: _controller,
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => KeyedSubtree(
                  key: ValueKey('${widget.index}:${widget.step}'),
                  child: SlideHost(
                    slide: widget.slides[index](),
                    controller: _controller,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

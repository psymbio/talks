import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'deck.dart';

// ---------------------------------------------------------------------------
// Moving through a deck on a phone.
//
// On a laptop the keyboard does everything and a click moves on. A phone has
// neither, and a deck that can only ever go forwards is a deck nobody can
// read on a train. This adds the three things a touch reader expects:
//
//   tap        the right side moves on, the left side goes back
//   swipe      left for the next step, right for the previous one
//   a HUD      chevrons, a slide counter and a progress bar, so none of the
//              above has to be guessed at
//
// The HUD appears once a finger has touched the screen, or straight away on
// a small screen, and fades out while the reader is reading. It never shows
// on a laptop that is only being clicked.
// ---------------------------------------------------------------------------

/// Wraps the slide with on-screen controls for touch.
class TouchHud extends StatefulWidget {
  const TouchHud({
    super.key,
    required this.child,
    required this.controller,
    required this.total,
  });

  final Widget child;
  final DeckController controller;

  /// How many slides the deck has, for the counter and the progress bar.
  final int total;

  @override
  State<TouchHud> createState() => _TouchHudState();
}

class _TouchHudState extends State<TouchHud> {
  /// True once a finger has been on the glass. A mouse never turns it on.
  bool _touch = false;

  /// The HUD dims itself while the reader is reading.
  bool _awake = true;
  Timer? _sleep;

  /// Shown the first time a finger arrives, then never again.
  bool _hinted = false;

  @override
  void dispose() {
    _sleep?.cancel();
    super.dispose();
  }

  void _wake() {
    _sleep?.cancel();
    if (!_awake) setState(() => _awake = true);
    _sleep = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _awake = false);
    });
  }

  void _sawTouch() {
    if (_touch) {
      _wake();
      return;
    }
    setState(() => _touch = true);
    _wake();
    // One line of instruction, the first time only.
    Timer(const Duration(milliseconds: 2600), () {
      if (mounted) setState(() => _hinted = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // A narrow window is a phone. A short one is just a laptop with the
    // browser chrome taking up room, so width is the test, not shortest
    // side — otherwise the controls turn up on a desktop nobody touched.
    final small = media.size.width < 600;
    final show = _touch || small;
    final portrait = media.size.height > media.size.width * 1.05;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) {
        if (e.kind == PointerDeviceKind.touch) _sawTouch();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (show)
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: _awake ? 1 : 0,
                duration: const Duration(milliseconds: 450),
                // Faded out means out of the way: an invisible button is
                // worse than no button.
                child: IgnorePointer(
                  ignoring: !_awake,
                  child: _Hud(
                    controller: widget.controller,
                    total: widget.total,
                    portrait: portrait,
                    hint: _touch && !_hinted,
                    onWake: _wake,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Hud extends StatelessWidget {
  const _Hud({
    required this.controller,
    required this.total,
    required this.portrait,
    required this.hint,
    required this.onWake,
  });

  final DeckController controller;
  final int total;
  final bool portrait;
  final bool hint;
  final VoidCallback onWake;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final at = controller.index;
        final progress = total <= 1 ? 1.0 : (at + 1) / total;
        return Stack(
          children: [
            // Which way each side of the screen goes. These are buttons,
            // not decoration: people press the arrow they can see.
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: _Chevron(
                  Icons.chevron_left_rounded,
                  dim: at == 0,
                  onTap: () {
                    onWake();
                    controller.previous();
                  },
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _Chevron(
                  Icons.chevron_right_rounded,
                  dim: at >= total - 1,
                  onTap: () {
                    onWake();
                    controller.next();
                  },
                ),
              ),
            ),

            // Where you are, and how far through. Both sit in the bottom
            // left corner, out of the slide's way: the middle of a slide is
            // where the content is.
            IgnorePointer(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 14, bottom: 14),
                  child: _Pill('${at + 1} / $total'),
                ),
              ),
            ),
            IgnorePointer(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 3,
                  color: const Color(0x14000000),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(color: const Color(0x8A000000)),
                  ),
                ),
              ),
            ),

            if (portrait)
              IgnorePointer(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: _Pill('Turn your phone sideways for a bigger view'),
                  ),
                ),
              ),

            if (hint)
              IgnorePointer(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 60),
                    child: _Pill('Tap the right side, or swipe, to move on',
                        large: true),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron(this.icon, {required this.dim, required this.onTap});

  final IconData icon;
  final bool dim;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: dim ? 0.18 : 1,
      child: Material(
        color: const Color(0x12000000),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: dim ? null : onTap,
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, size: 30, color: const Color(0x99000000)),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.large = false});

  final String text;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 20 : 12, vertical: large ? 12 : 6),
      decoration: BoxDecoration(
        color: const Color(0xD9000000),
        borderRadius: BorderRadius.circular(large ? 10 : 20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: large ? 17 : 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

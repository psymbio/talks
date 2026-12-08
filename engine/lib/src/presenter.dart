import 'package:flutter/material.dart';

import 'deck.dart';
import 'slide.dart';

/// The presenter console: what is on screen now, what comes next, the
/// speaker notes for this slide, a timer and the clock.
///
/// It is drawn over the deck in its own window, and it has its own dark
/// styling on purpose — it should never be mistaken for the slide, and it
/// should not inherit the talk's theme.
class PresenterOverlay extends StatefulWidget {
  const PresenterOverlay({
    super.key,
    required this.controller,
    required this.slides,
    required this.size,
    required this.theme,
    required this.statusLine,
    required this.onOpenAudience,
    required this.onClose,
    this.audienceOpen = false,
  });

  final DeckController controller;
  final List<SlideFn> slides;
  final Size size;
  final ThemeData theme;

  /// One line saying how (or whether) the audience window is connected.
  final String statusLine;
  final VoidCallback? onOpenAudience;
  final VoidCallback onClose;
  final bool audienceOpen;

  @override
  State<PresenterOverlay> createState() => _PresenterOverlayState();
}

class _PresenterOverlayState extends State<PresenterOverlay> {
  final _started = DateTime.now();
  late final _ticker =
      Stream<void>.periodic(const Duration(seconds: 1)).listen((_) {
    if (mounted) setState(() {});
  });
  DateTime _timerFrom = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker; // start it
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  String _hhmmss(Duration d) {
    final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final now = DateTime.now();
    final elapsed = now.difference(_timerFrom);
    final total = now.difference(_started);
    final notes = widget.slides[c.index]().notes;
    final hasNext = c.index + 1 < widget.slides.length;

    return Material(
      color: const Color(0xFF101418),
      child: DefaultTextStyle(
        style: const TextStyle(
          color: Color(0xFFE6EBF0),
          fontSize: 18,
          height: 1.4,
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('PRESENTER VIEW',
                      style: TextStyle(
                        color: Colors.white.withAlpha(150),
                        fontSize: 15,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w700,
                      )),
                  const Spacer(),
                  _Chip(
                    label: widget.audienceOpen
                        ? 'audience window open'
                        : 'audience window closed',
                    color: widget.audienceOpen
                        ? const Color(0xFF3DDC97)
                        : const Color(0xFFFFB339),
                  ),
                  const SizedBox(width: 12),
                  _Chip(label: widget.statusLine, color: const Color(0xFF8795A3)),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 5,
                      child: _Framed(
                        caption: 'ON SCREEN NOW · slide ${c.index + 1} of '
                            '${widget.slides.length}',
                        child: SlidePreview(
                          slides: widget.slides,
                          index: c.index,
                          size: widget.size,
                          theme: widget.theme,
                          step: c.timeline?.step ?? 0,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _Framed(
                              caption: hasNext ? 'NEXT' : 'END OF DECK',
                              child: hasNext
                                  ? SlidePreview(
                                      slides: widget.slides,
                                      index: c.index + 1,
                                      size: widget.size,
                                      theme: widget.theme,
                                    )
                                  : const Center(
                                      child: Text('—',
                                          style: TextStyle(fontSize: 40)),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _Readout(
                                  label: 'since last reset',
                                  value: _hhmmss(elapsed),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _Readout(
                                  label: 'total',
                                  value: _hhmmss(total),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _Readout(
                                  label: 'clock',
                                  value: TimeOfDay.fromDateTime(now)
                                      .format(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: _Framed(
                  caption: 'NOTES',
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      notes?.trim().isNotEmpty == true
                          ? notes!
                          : 'No notes for this slide. Add them with '
                              'Slide(notes: "…").',
                      style: TextStyle(
                        fontSize: 19,
                        height: 1.5,
                        color: notes?.trim().isNotEmpty == true
                            ? const Color(0xFFE6EBF0)
                            : const Color(0xFF6C757E),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (widget.onOpenAudience != null)
                    _Button(
                      label: widget.audienceOpen
                          ? 'Reopen audience window  (O)'
                          : 'Open audience window  (O)',
                      onPressed: widget.onOpenAudience!,
                    ),
                  _Button(
                      label: 'Reset timer  (T)',
                      onPressed: () =>
                          setState(() => _timerFrom = DateTime.now())),
                  _Button(label: 'Close presenter view  (P)',
                      onPressed: widget.onClose),
                  const SizedBox(width: 8),
                  Text(
                    '→ / click: next · ← : back · B: blank the audience '
                    'screen · R: replay slide',
                    style: TextStyle(
                        color: Colors.white.withAlpha(120), fontSize: 15),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Framed extends StatelessWidget {
  const _Framed({required this.caption, required this.child});

  final String caption;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(caption,
            style: TextStyle(
              color: Colors.white.withAlpha(130),
              fontSize: 13,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            )),
        const SizedBox(height: 6),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF2A3440), width: 2),
              color: const Color(0xFF161C23),
            ),
            child: ClipRect(child: child),
          ),
        ),
      ],
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: const Color(0xFF161C23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label,
              style: TextStyle(
                  color: Colors.white.withAlpha(120), fontSize: 13)),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(36),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 14)),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFE6EBF0),
        side: const BorderSide(color: Color(0xFF2A3440)),
        shape: const RoundedRectangleBorder(),
      ),
      child: Text(label),
    );
  }
}

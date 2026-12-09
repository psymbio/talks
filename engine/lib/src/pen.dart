import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Drawing on the slide.
//
// A presenter often wants to circle the one bar in a figure they are talking
// about. [InkLayer] puts a transparent sheet over the slide: with the pen on,
// dragging leaves a glowing red line and the slide stops responding to
// clicks; with the pen off, the marks stay visible but every click, drag and
// text selection goes through to the slide as usual.
//
// Marks belong to the slide they were made on, so moving to another slide
// clears them.
// ---------------------------------------------------------------------------

/// One continuous drag.
class _Stroke {
  _Stroke(this.points);

  final List<Offset> points;
}

class InkLayer extends StatefulWidget {
  const InkLayer({
    super.key,
    required this.child,
    required this.slideKey,
    this.color = const Color(0xFFFF2D2D),
  });

  final Widget child;

  /// Anything that identifies the current slide. When it changes, the marks
  /// are wiped.
  final Object slideKey;

  final Color color;

  @override
  State<InkLayer> createState() => InkLayerState();
}

class InkLayerState extends State<InkLayer> {
  final List<_Stroke> _strokes = [];
  _Stroke? _live;
  bool _on = false;

  bool get isOn => _on;

  void toggle() => setState(() => _on = !_on);

  void clear() => setState(() {
        _strokes.clear();
        _live = null;
      });

  @override
  void didUpdateWidget(InkLayer old) {
    super.didUpdateWidget(old);
    // A new slide starts with a clean sheet. The pen stays armed, since the
    // arrow keys move the deck whether or not it is down.
    if (old.slideKey != widget.slideKey && _strokes.isNotEmpty) {
      _strokes.clear();
      _live = null;
    }
  }

  void _start(Offset at) {
    setState(() {
      _live = _Stroke([at]);
      _strokes.add(_live!);
    });
  }

  void _extend(Offset at) {
    if (_live == null) return;
    setState(() => _live!.points.add(at));
  }

  void _end() => setState(() => _live = null);

  void _undo() {
    if (_strokes.isEmpty) return;
    setState(_strokes.removeLast);
  }

  @override
  Widget build(BuildContext context) {
    final marks = IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _InkPainter(_strokes, widget.color),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_strokes.isNotEmpty && !_on) Positioned.fill(child: marks),
        if (_on)
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) => _start(e.localPosition),
              onPointerMove: (e) => _extend(e.localPosition),
              onPointerUp: (_) => _end(),
              child: MouseRegion(
                cursor: SystemMouseCursors.precise,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _InkPainter(_strokes, widget.color),
                ),
              ),
            ),
          ),
        // With the pen down, a click draws instead of moving the deck. That
        // has to be impossible to miss, or the next click looks like a
        // broken slide.
        if (_on)
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: widget.color, width: 3),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 18,
                    bottom: 18,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      color: widget.color,
                      child: const Text(
                        'Pen is down — press D to put it away',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Positioned(
          right: 18,
          bottom: 18,
          child: _Tools(
            on: _on,
            hasMarks: _strokes.isNotEmpty,
            color: widget.color,
            onToggle: toggle,
            onUndo: _undo,
            onClear: clear,
          ),
        ),
      ],
    );
  }
}

/// The pen, undo and clear buttons. Deliberately small and low-contrast
/// until the pen is on, so they do not compete with the slide.
class _Tools extends StatelessWidget {
  const _Tools({
    required this.on,
    required this.hasMarks,
    required this.color,
    required this.onToggle,
    required this.onUndo,
    required this.onClear,
  });

  final bool on;
  final bool hasMarks;
  final Color color;
  final VoidCallback onToggle;
  final VoidCallback onUndo;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String tip, VoidCallback? action,
        {bool lit = false}) {
      return Tooltip(
        message: tip,
        child: Material(
          color: lit ? color : const Color(0x14000000),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: action,
            child: SizedBox(
              width: 46,
              height: 46,
              child: Icon(
                icon,
                size: 23,
                color: lit
                    ? Colors.white
                    : (action == null
                        ? const Color(0x33000000)
                        : const Color(0x8A000000)),
              ),
            ),
          ),
        ),
      );
    }

    return Opacity(
      opacity: on || hasMarks ? 1 : 0.45,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (on || hasMarks) ...[
            button(Icons.undo_rounded, 'Undo the last mark (Z)',
                hasMarks ? onUndo : null),
            const SizedBox(width: 8),
            button(Icons.layers_clear_rounded, 'Clear the slide (C)',
                hasMarks ? onClear : null),
            const SizedBox(width: 8),
          ],
          button(
            on ? Icons.edit_rounded : Icons.edit_outlined,
            on ? 'Put the pen away (D)' : 'Draw on the slide (D)',
            onToggle,
            lit: on,
          ),
        ],
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes, this.color);

  final List<_Stroke> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (strokes.isEmpty) return;

    Path pathOf(_Stroke s) {
      final p = Path();
      if (s.points.isEmpty) return p;
      p.moveTo(s.points.first.dx, s.points.first.dy);
      if (s.points.length == 1) {
        // A tap still leaves a dot.
        p.addOval(Rect.fromCircle(center: s.points.first, radius: 1.4));
        return p;
      }
      // Through the midpoints, so a fast drag is still a smooth line.
      for (var i = 1; i < s.points.length - 1; i++) {
        final mid = (s.points[i] + s.points[i + 1]) / 2;
        p.quadraticBezierTo(
            s.points[i].dx, s.points[i].dy, mid.dx, mid.dy);
      }
      p.lineTo(s.points.last.dx, s.points.last.dy);
      return p;
    }

    // The glow is three passes: a soft halo, a tighter one, then the bright
    // core drawn last so the line still reads as a line.
    final layers = <(double, double, double)>[
      (11, 8, 0.26), // width, blur, opacity
      (5.5, 3, 0.5),
      (2.6, 0, 1.0),
    ];

    for (final s in strokes) {
      final path = pathOf(s);
      for (final (width, blur, opacity) in layers) {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = Color.lerp(color, Colors.white, blur == 0 ? 0.18 : 0)!
              .withAlpha((255 * opacity).round());
        if (blur > 0) {
          paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_InkPainter old) => true;
}

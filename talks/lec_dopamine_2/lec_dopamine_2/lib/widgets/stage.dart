import 'dart:math' as math;

import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// A clock that runs 0 → 1 over and over without bouncing back, for things
/// that travel in one direction: signals along an arrow, a cue down a
/// dendrite. Independent of the slide's own timeline, so it keeps going
/// however long the slide is up.
class Ticker extends StatelessWidget {
  const Ticker({
    super.key,
    this.period = const Duration(seconds: 3),
    this.name = 'tick',
    required this.builder,
  });

  final Duration period;
  final String name;
  final Widget Function(BuildContext context, double t) builder;

  @override
  Widget build(BuildContext context) {
    final clock =
        SlideTimeline.of(context).looping(period, name: name, reverse: false);
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) => builder(context, clock.value),
    );
  }
}

// ---------------------------------------------------------------------------
// The drawing engine: the moving parts that go inside a SlideFrame.
//
//   Plate      a real image (the brain section) that can zoom and pan
//   Pin        a dot on the image, a leader line that draws itself, a label
//   Veil       dims everything except one spot
//   Readout    a figure that counts up
//   FlowPainter  a projection drawn along a route, carrying signals
//   LecLayers  the six entorhinal layers, laid on the real ribbon
//   FanCell    a layer 2a fan cell and the dopamine terminal that gates it
//
// The slide chrome — kicker, title, rule, footer, step dots — is in
// frame.dart, shared with the mouse_huddle deck.
// ---------------------------------------------------------------------------

// --- Plate ------------------------------------------------------------------

/// Where a pin's label sits relative to its dot.
enum Lead { up, down, left, right }

/// A label pinned to a point on the image, in the image's own unit
/// coordinates, so it travels with the zoom.
class Pin {
  const Pin({
    required this.at,
    required this.label,
    this.note,
    this.color = appPurple,
    this.t = 1,
    this.lead = Lead.right,
    this.length = 120,
    this.dot = true,
  });

  /// 0 → 1 across the image, left to right and top to bottom.
  final Offset at;
  final String label;
  final String? note;
  final Color color;

  /// 0 → 1: the dot appears, the leader draws out, the label fades up.
  final double t;
  final Lead lead;
  final double length;
  final bool dot;

  Offset get _dir => switch (lead) {
        Lead.up => const Offset(0, -1),
        Lead.down => const Offset(0, 1),
        Lead.left => const Offset(-1, 0),
        Lead.right => const Offset(1, 0),
      };

  Offset get _anchor => switch (lead) {
        Lead.up => const Offset(-0.5, -1),
        Lead.down => const Offset(-0.5, 0),
        Lead.left => const Offset(-1, -0.5),
        Lead.right => const Offset(0, -0.5),
      };
}

/// One image stacked onto the plate — a segmentation or an activation map,
/// pre-rendered to the same pixel grid as the base image.
class PlateLayer {
  const PlateLayer(this.asset, {this.opacity = 1});

  final String asset;
  final double opacity;
}

/// A real image, shown as large as it will go, with overlays registered to
/// it and labels pinned onto it. [zoom] and [focus] move the camera: focus is
/// the point of the image the camera holds still while it zooms in.
class Plate extends StatelessWidget {
  const Plate({
    super.key,
    required this.asset,
    required this.aspect,
    this.layers = const [],
    this.zoom = 1,
    this.focus = const Offset(0.5, 0.5),
    this.pins = const [],
    this.paint,
    this.veil,
    this.saturation = 1,
    this.clip = false,
  });

  final String asset;

  /// width / height of the image file.
  final double aspect;
  final List<PlateLayer> layers;
  final double zoom;
  final Offset focus;
  final List<Pin> pins;

  /// Anything drawn on top in the image's own coordinate space.
  final CustomPainter? paint;

  /// A soft spotlight: dims everything outside it.
  final Veil? veil;

  /// 1 = as photographed, 0 = grey.
  final double saturation;

  /// Keeps a zoomed plate inside its own box. Off by default, because an
  /// unzoomed plate often wants its labels hanging outside the image.
  final bool clip;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // The largest rectangle of the right shape that fits the slot.
        var w = box.maxWidth;
        var h = w / aspect;
        if (h > box.maxHeight) {
          h = box.maxHeight;
          w = h * aspect;
        }

        Widget image = Image.asset(asset, width: w, height: h, fit: BoxFit.fill);
        if (saturation < 1) {
          image = ColorFiltered(
            colorFilter: ColorFilter.matrix(_saturate(saturation)),
            child: image,
          );
        }

        final stack = SizedBox(
          width: w,
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              image,
              for (final l in layers)
                if (l.opacity > 0.003)
                  Opacity(
                    opacity: l.opacity.clamp(0.0, 1.0),
                    child:
                        Image.asset(l.asset, width: w, height: h, fit: BoxFit.fill),
                  ),
              if (paint != null)
                CustomPaint(size: Size(w, h), painter: paint),
              if (veil != null)
                CustomPaint(size: Size(w, h), painter: _VeilPainter(veil!)),
              for (final pin in pins) ..._pin(pin, w, h),
            ],
          ),
        );

        final camera = Center(
          child: Transform(
            alignment: Alignment(focus.dx * 2 - 1, focus.dy * 2 - 1),
            transform: Matrix4.identity()..scale(zoom),
            child: stack,
          ),
        );
        return clip ? ClipRect(child: camera) : camera;
      },
    );
  }

  List<Widget> _pin(Pin pin, double w, double h) {
    if (pin.t <= 0.002) return const [];
    // A pin lives inside the camera transform, so every length it uses is
    // divided by the zoom: the leader and the label then come out the same
    // size on screen however far the camera has pushed in.
    final s = 1 / zoom;
    final from = Offset(pin.at.dx * w, pin.at.dy * h);
    // The leader draws out first, then the label arrives.
    final draw = (pin.t / 0.55).clamp(0.0, 1.0);
    final show = ((pin.t - 0.45) / 0.55).clamp(0.0, 1.0);
    final reach = pin._dir * pin.length * s;
    final end = from + reach;
    return [
      CustomPaint(
        size: Size(w, h),
        painter: _LeaderPainter(
            from, from + reach * draw, pin.color, draw, pin.dot, s),
      ),
      if (show > 0)
        Positioned(
          left: end.dx,
          top: end.dy,
          child: Transform.scale(
            scale: s,
            alignment: Alignment.topLeft,
            child: FractionalTranslation(
              translation: pin._anchor,
              child: Opacity(
                opacity: show,
                child: Transform.translate(
                  offset: pin._dir * 14 * (1 - show),
                  child: _PinLabel(pin),
                ),
              ),
            ),
          ),
        ),
    ];
  }
}

List<double> _saturate(double s) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  return [
    lr + (1 - lr) * s, lg * (1 - s), lb * (1 - s), 0, 0, //
    lr * (1 - s), lg + (1 - lg) * s, lb * (1 - s), 0, 0, //
    lr * (1 - s), lg * (1 - s), lb + (1 - lb) * s, 0, 0, //
    0, 0, 0, 1, 0,
  ];
}

class _PinLabel extends StatelessWidget {
  const _PinLabel(this.pin);

  final Pin pin;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          color: pin.color,
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
          child: Text(pin.label.toUpperCase(), style: tPin),
        ),
        if (pin.note != null)
          Container(
            constraints: const BoxConstraints(maxWidth: 300),
            color: const Color(0xF2FFFFFF),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
            child: Text(pin.note!, style: tNote),
          ),
      ],
    );
  }
}

class _LeaderPainter extends CustomPainter {
  _LeaderPainter(
      this.from, this.to, this.color, this.t, this.dot, this.scale);

  final Offset from;
  final Offset to;
  final Color color;
  final double t;
  final bool dot;

  /// 1 / the plate's zoom, so the marker keeps its size on screen.
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = 3 * scale
        ..color = color,
    );
    if (!dot) return;
    canvas.drawCircle(from, 11 * t * scale, Paint()..color = Colors.white);
    canvas.drawCircle(
      from,
      9 * t * scale,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * scale
        ..color = color,
    );
    canvas.drawCircle(from, 3.5 * t * scale, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LeaderPainter old) =>
      old.to != to || old.t != t || old.scale != scale;
}

// --- Veil -------------------------------------------------------------------

/// Dims the whole plate except a soft circle, so one structure is left lit.
class Veil {
  const Veil({
    required this.at,
    this.radius = 0.18,
    this.strength = 0.82,
    this.color = const Color(0xFFFFFFFF),
  });

  final Offset at;

  /// As a fraction of the plate's width.
  final double radius;
  final double strength;
  final Color color;
}

class _VeilPainter extends CustomPainter {
  _VeilPainter(this.veil);

  final Veil veil;

  @override
  void paint(Canvas canvas, Size size) {
    if (veil.strength <= 0.003) return;
    final c = Offset(veil.at.dx * size.width, veil.at.dy * size.height);
    final r = veil.radius * size.width;
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    canvas.drawRect(rect, Paint()..color = fade(veil.color, veil.strength));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..blendMode = BlendMode.dstOut
        ..shader = RadialGradient(
          colors: [Colors.black, Colors.black, fade(Colors.black, 0)],
          stops: const [0, 0.62, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_VeilPainter old) => true;
}

// --- Readout ----------------------------------------------------------------

/// A single figure that counts up — a percentage, a month, a cell count.
class Readout extends StatelessWidget {
  const Readout({
    super.key,
    required this.value,
    required this.caption,
    this.color = abRed,
    this.prefix = '',
    this.suffix = '%',
    this.t = 1,
  });

  final double value;
  final String caption;
  final Color color;
  final String prefix;
  final String suffix;
  final double t;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: (t * 3).clamp(0.0, 1.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$prefix${(value * t).round()}$suffix',
            style: TextStyle(
              fontSize: 92,
              height: 0.95,
              letterSpacing: -4,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(caption.toUpperCase(),
              style: tKicker.copyWith(color: color, fontSize: 18)),
        ],
      ),
    );
  }
}

// --- Drawing on top of a plate ----------------------------------------------

/// Signals running along a path over the image: the perforant path from the
/// entorhinal cortex into the hippocampus, drawn as a line that grows and
/// then carries a train of dots.
class FlowPainter extends CustomPainter {
  FlowPainter({
    required this.points,
    required this.grow,
    this.pulse = 0,
    this.color = appPurple,
    this.width = 6,
    this.dots = 4,
  });

  /// The route, in unit coordinates of the plate.
  final List<Offset> points;

  /// 0 → 1, how much of the route has been drawn.
  final double grow;

  /// 0 → 1, repeating: where the train of dots has got to.
  final double pulse;
  final Color color;
  final double width;
  final int dots;

  Path _path(Size size) {
    final pts = [
      for (final p in points) Offset(p.dx * size.width, p.dy * size.height)
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length - 1; i++) {
      final mid = (pts[i] + pts[i + 1]) / 2;
      path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (grow <= 0.002) return;
    final path = _path(size);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * grow);

    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width + 5
        ..strokeCap = StrokeCap.round
        ..color = fade(Colors.white, 0.85),
    );
    canvas.drawPath(
      drawn,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    // The arrowhead at the growing tip.
    final tip = metric.getTangentForOffset(metric.length * grow);
    if (tip != null) {
      final a = tip.angle;
      final p = tip.position;
      final head = Path()
        ..moveTo(p.dx, p.dy)
        ..lineTo(p.dx - 20 * math.cos(a - 0.4), p.dy + 20 * math.sin(a - 0.4))
        ..lineTo(p.dx - 20 * math.cos(a + 0.4), p.dy + 20 * math.sin(a + 0.4))
        ..close();
      canvas.drawPath(head, Paint()..color = color);
    }

    if (pulse > 0) {
      for (var i = 0; i < dots; i++) {
        final at = (pulse - i * 0.13) % 1.0;
        if (at <= 0 || at > grow) continue;
        final t = metric.getTangentForOffset(metric.length * at);
        if (t == null) continue;
        canvas.drawCircle(t.position, width * 1.5,
            Paint()..color = fade(Colors.white, 0.95));
        canvas.drawCircle(t.position, width * 1.05, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(FlowPainter old) =>
      old.grow != grow || old.pulse != pulse || old.color != color;
}

/// A layer 2a fan cell: a tapering, recursively branched dendritic tree, a
/// soma, a descending axon, and the dopamine terminal that gates it.
class FanCell extends CustomPainter {
  FanCell({
    this.odor = 0,
    this.dopamine = 0,
    this.response = 0,
    this.dopamineFails = false,
    this.grow = 1,
    this.labels = true,
  });

  /// The novel odour cue arriving down the dendrites, 0 → 1.
  final double odor;

  /// Dopamine released onto the soma, 0 → 1.
  final double dopamine;

  /// How far the cell has taken the cue on board, 0 → 1.
  final double response;

  /// Draws the terminal present but silent, with the synapse crossed out.
  final bool dopamineFails;

  /// 0 → 1 as the cell draws itself in.
  final double grow;

  /// Names the parts, so the drawing says what it is.
  final bool labels;

  late Color _live;

  void _branch(Canvas canvas, Offset from, double angle, double len,
      double width, int depth, double budget) {
    if (depth == 0 || budget <= 0) return;
    final span = math.min(1.0, budget);
    final to = from + Offset(math.cos(angle), math.sin(angle)) * len * span;
    canvas.drawLine(
      from,
      to,
      Paint()
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..color = _live,
    );
    if (span < 1) return;
    final rnd = math.Random(depth * 31 + (angle * 97).round());
    for (final s in [-1.0, 1.0]) {
      _branch(
        canvas,
        to,
        angle + s * (0.26 + rnd.nextDouble() * 0.2),
        len * 0.72,
        width * 0.66,
        depth - 1,
        budget - 1,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    Offset p(double x, double y) => Offset(x * w, y * size.height);
    final soma = p(0.5, 0.62);
    final r = w * 0.052;
    _live = Color.lerp(const Color(0xFF7D8894), appPurple, response)!;

    // The fan: five primary dendrites, each branching twice more.
    const up = -math.pi / 2;
    final budget = grow * 3.4;
    for (var i = -2; i <= 2; i++) {
      _branch(canvas, soma, up + i * 0.29, size.height * 0.20, w * 0.016, 3,
          budget);
    }

    // The axon, straight down and out of the layer.
    canvas.drawLine(
      soma,
      p(0.5, 0.90),
      Paint()
        ..strokeWidth = w * 0.011
        ..strokeCap = StrokeCap.round
        ..color = _live,
    );

    // The odour cue running down the dendrites to the soma.
    if (odor > 0) {
      for (var i = -2; i <= 2; i++) {
        final tip = soma +
            Offset(math.cos(up + i * 0.29), math.sin(up + i * 0.29)) *
                size.height *
                0.38;
        canvas.drawCircle(Offset.lerp(tip, soma, ease(odor))!, w * 0.014,
            Paint()..color = odor1);
      }
    }

    // The dopamine terminal, arriving from the left onto the soma.
    final termFrom = p(0.08, 0.82);
    final termTo = soma + Offset(-r * 1.6, r * 0.5);
    final dopColor = dopamineFails ? const Color(0xFFB9C2CB) : dopamineGreen;
    canvas.drawLine(
      termFrom,
      termTo,
      Paint()
        ..strokeWidth = w * 0.012
        ..strokeCap = StrokeCap.round
        ..color = dopColor,
    );
    canvas.drawCircle(termTo, w * 0.022, Paint()..color = dopColor);

    if (dopamine > 0 && !dopamineFails) {
      final rnd = math.Random(3);
      for (var i = 0; i < 12; i++) {
        final t = (dopamine * 1.5 - i * 0.05).clamp(0.0, 1.0);
        if (t <= 0) continue;
        final jitter = Offset((rnd.nextDouble() - 0.5) * w * 0.05,
            (rnd.nextDouble() - 0.5) * w * 0.05);
        canvas.drawCircle(Offset.lerp(termTo, soma, t)! + jitter, w * 0.007,
            Paint()..color = fade(dopamineGreen, 0.85 * t));
      }
    }
    if (dopamineFails) {
      final c = Offset.lerp(termTo, soma, 0.45)!;
      final cross = Paint()
        ..strokeWidth = w * 0.013
        ..strokeCap = StrokeCap.round
        ..color = abRed;
      final d = w * 0.024;
      canvas.drawLine(c + Offset(-d, -d), c + Offset(d, d), cross);
      canvas.drawLine(c + Offset(d, -d), c + Offset(-d, d), cross);
    }

    // The soma, which takes on the colour of the cue it has learned.
    if (response > 0) {
      canvas.drawCircle(soma, r * (1.5 + 0.7 * response),
          Paint()..color = fade(odor1, 0.20 * response));
    }
    canvas.drawCircle(soma, r,
        Paint()..color = Color.lerp(const Color(0xFFAEB7C1), odor1, response)!);
    canvas.drawCircle(
      soma,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.007
        ..color = ink,
    );

    if (!labels) return;
    final type = w * 0.052;

    void name(String text, Offset at, Color color,
        {Alignment anchor = Alignment.center, double scale = 1}) {
      paintText(canvas, text, at,
          size: type * scale,
          color: color,
          weight: FontWeight.w900,
          anchor: anchor);
    }

    final dopColour = dopamineFails ? abRed : dopamineGreen;

    // Top: the dendritic tree, which is where the smell lands.
    name('Dendrites', p(0.5, 0.04), ink);
    name('a new smell arrives here', p(0.5, 0.105), odor1, scale: 0.78);

    // Left: the dopamine terminal, and where it comes from. Kept short so
    // it cannot run into the axon label on the other side.
    name('Dopamine', p(0.02, 0.86), dopColour, anchor: Alignment.centerLeft);
    name('VTA · SNc', p(0.02, 0.925), dopColour,
        anchor: Alignment.centerLeft, scale: 0.78);

    // Right of the soma: the cell body, which is what changes on learning.
    name('Cell body', soma + Offset(r * 1.6, 0), ink,
        anchor: Alignment.centerLeft, scale: 0.86);

    // Bottom right: the axon leaving for the hippocampus.
    name('Axon', p(0.98, 0.86), appPurple, anchor: Alignment.centerRight);
    name('to the hippocampus', p(0.98, 0.925), appPurple,
        anchor: Alignment.centerRight, scale: 0.78);
  }

  @override
  bool shouldRepaint(FanCell old) =>
      old.odor != odor ||
      old.dopamine != dopamine ||
      old.response != response ||
      old.grow != grow ||
      old.dopamineFails != dopamineFails ||
      old.labels != labels;
}

// --- The entorhinal layers, drawn onto the section --------------------------

/// The pial surface of the entorhinal ribbon on circuit_plate.png, read off
/// the section itself and running dorsolateral to ventromedial.
const lecSurface = <Offset>[
  Offset(0.930, 0.645),
  Offset(0.906, 0.712),
  Offset(0.868, 0.775),
  Offset(0.818, 0.827),
  Offset(0.758, 0.872),
  Offset(0.694, 0.900),
];

/// The six layers of the LEC, laid over the section as a ribbon that follows
/// the cortical surface round the ventrolateral corner — layer I against the
/// pia, layer VI deepest, the way the reference figure draws it.
///
/// The cortex curves here, so the band is built by offsetting [surface]
/// inwards rather than as a straight block: each layer is the strip between
/// two offset curves.
class LecLayers extends CustomPainter {
  LecLayers({
    this.surface = lecSurface,
    this.thickness = 0.125,
    this.inset = 0.010,
    this.reveal = 1,
    this.loss = 0,
    this.spread = 0,
    this.labels = true,
  });

  /// The pial surface, in the plate's unit coordinates.
  final List<Offset> surface;

  /// How deep the ribbon runs, as a fraction of the plate's width.
  final double thickness;

  /// How far inside the surface layer I starts.
  final double inset;

  /// 0 → 1, layer I inwards.
  final double reveal;

  /// 0 → 1, how far layer II has been emptied of its fan cells.
  final double loss;

  /// 0 → 1, how far the loss has spread to the other layers.
  final double spread;
  final bool labels;

  static const _names = ['I', 'II', 'III', 'IV', 'V', 'VI'];

  /// Walks a polyline and returns the point a fraction [s] along it.
  static Offset _along(List<Offset> pts, double s) {
    var total = 0.0;
    for (var i = 0; i < pts.length - 1; i++) {
      total += (pts[i + 1] - pts[i]).distance;
    }
    var want = s.clamp(0.0, 1.0) * total;
    for (var i = 0; i < pts.length - 1; i++) {
      final seg = (pts[i + 1] - pts[i]).distance;
      if (want <= seg || i == pts.length - 2) {
        return Offset.lerp(pts[i], pts[i + 1], seg == 0 ? 0 : want / seg)!;
      }
      want -= seg;
    }
    return pts.last;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (reveal <= 0.002 || surface.length < 2) return;
    final w = size.width;
    final pts = [
      for (final p in surface) Offset(p.dx * w, p.dy * size.height)
    ];
    // Inward is whichever side of the surface the middle of the brain is on.
    final centre = Offset(0.45 * w, 0.45 * size.height);
    final normals = <Offset>[];
    for (var i = 0; i < pts.length; i++) {
      final a = pts[i == 0 ? 0 : i - 1];
      final b = pts[i == pts.length - 1 ? i : i + 1];
      final d = (b - a) / (b - a).distance;
      var n = Offset(-d.dy, d.dx);
      final toCentre = centre - pts[i];
      if (toCentre.dx * n.dx + toCentre.dy * n.dy < 0) {
        n = Offset(d.dy, -d.dx);
      }
      normals.add(n);
    }
    final base = [
      for (var i = 0; i < pts.length; i++) pts[i] + normals[i] * inset * w
    ];
    List<Offset> depth(double f) => [
          for (var i = 0; i < pts.length; i++)
            base[i] + normals[i] * thickness * w * f
        ];

    final n = _names.length;
    final band = thickness * w / n;

    for (final (i, name) in _names.indexed) {
      final shown = ((reveal * n) - i).clamp(0.0, 1.0);
      if (shown <= 0) break;
      final isTwo = name == 'II';
      final hurt = isTwo ? loss : spread * 0.55;

      final outer = depth(i / n);
      final inner = depth((i + 1) / n);
      final strip = Path()..moveTo(outer.first.dx, outer.first.dy);
      for (final p in outer.skip(1)) {
        strip.lineTo(p.dx, p.dy);
      }
      for (final p in inner.reversed) {
        strip.lineTo(p.dx, p.dy);
      }
      strip.close();

      canvas.drawPath(
        strip,
        Paint()
          ..color = isTwo
              ? fade(Color.lerp(appPurple, abRed, loss)!, 0.40 * shown)
              : fade(Colors.white, (0.26 + 0.14 * hurt) * shown),
      );
      canvas.drawPath(
        strip,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isTwo ? band * 0.14 : band * 0.07
          ..color = fade(isTwo ? appPurple : ink, (isTwo ? 1.0 : 0.5) * shown),
      );

      // Cells down the ribbon. Layer II carries the big fan cells, and those
      // are the ones that empty.
      final mid = depth((i + 0.5) / n);
      final count = isTwo ? 11 : 13;
      final cell = band * (isTwo ? 0.30 : 0.19);
      for (var k = 0; k < count; k++) {
        final at = _along(mid, (k + 0.5) / count);
        final gone = hurt * count * 1.25 > (count - k);
        if (gone) {
          canvas.drawCircle(
            at,
            cell,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = cell * 0.34
              ..color = fade(abRed, shown),
          );
        } else {
          canvas.drawCircle(at, cell,
              Paint()..color = fade(isTwo ? appPurple : ink, (isTwo ? 1.0 : 0.5) * shown));
        }
      }

      if (labels && shown > 0.9) {
        // The numerals sit just past the ventromedial end of each layer.
        final end = mid.last;
        final back = mid[mid.length - 2];
        final dir = (end - back) / (end - back).distance;
        paintText(canvas, name, end + dir * band * 0.95,
            size: band * 0.72,
            color: isTwo ? appPurple : fade(ink, 0.7),
            weight: FontWeight.w900,
            anchor: Alignment.center);
      }
    }
  }

  @override
  bool shouldRepaint(LecLayers old) =>
      old.reveal != reveal || old.loss != loss || old.spread != spread;
}

/// Several [FlowPainter] routes on one plate, so a whole projection pattern
/// can be drawn at once.
class Routes extends CustomPainter {
  Routes(this.routes);

  final List<CustomPainter> routes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final r in routes) {
      r.paint(canvas, size);
    }
  }

  @override
  bool shouldRepaint(Routes old) => true;
}

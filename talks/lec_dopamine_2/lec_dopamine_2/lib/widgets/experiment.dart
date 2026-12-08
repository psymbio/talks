import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

// ---------------------------------------------------------------------------
// The pieces that explain the experiment itself: the trial, the learning
// curve, the population geometry, the dopamine trace.
//
// None of these redraw the paper's data. They are the explanation that goes
// in front of each figure, so that when the real figure appears the audience
// already knows what they are looking at. Every one of them is labelled as a
// schematic in its slide's source line.
// ---------------------------------------------------------------------------

// --- One trial of the task --------------------------------------------------

/// What a single trial looks like, second by second: the odour arrives, a
/// delay follows, and the mouse either licks or holds back.
///
/// [t] is the play head, 0 → 1 across the whole trial.
class TrialStrip extends StatelessWidget {
  const TrialStrip({
    super.key,
    required this.odor,
    required this.odorColor,
    required this.outcome,
    required this.licks,
    required this.t,
    this.subtitle,
  });

  final String odor;
  final Color odorColor;

  /// 'sucrose' or 'quinine'.
  final String outcome;

  /// Whether the correct response is to lick.
  final bool licks;
  final double t;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              color: odorColor,
              padding: const EdgeInsets.fromLTRB(13, 7, 13, 8),
              child: Text(odor.toUpperCase(), style: tPin),
            ),
            if (subtitle != null) ...[
              const SizedBox(width: 14),
              Text(subtitle!.toUpperCase(),
                  style: tKicker.copyWith(color: muted, fontSize: 19)),
            ],
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 150,
          child: CustomPaint(
            size: Size.infinite,
            painter: _TrialPainter(
              odorColor: odorColor,
              licks: licks,
              outcome: outcome,
              t: t,
            ),
          ),
        ),
      ],
    );
  }
}

class _TrialPainter extends CustomPainter {
  _TrialPainter({
    required this.odorColor,
    required this.licks,
    required this.outcome,
    required this.t,
  });

  final Color odorColor;
  final bool licks;
  final String outcome;
  final double t;

  // The phases of a trial, as fractions of the strip.
  static const _cue = (0.12, 0.30);
  static const _delay = (0.30, 0.58);
  static const _answer = (0.58, 0.82);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final baseline = size.height * 0.74;

    // The time axis.
    canvas.drawLine(
      Offset(0, baseline),
      Offset(w, baseline),
      Paint()
        ..strokeWidth = 3
        ..color = fade(ink, 0.3),
    );

    void phase((double, double) at, String name, Color color, double top) {
      final r = Rect.fromLTRB(
          at.$1 * w, size.height * top, at.$2 * w, baseline);
      canvas.drawRect(r, Paint()..color = fade(color, 0.22));
      canvas.drawRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color,
      );
      paintText(canvas, name, Offset(r.center.dx, baseline + 24),
          size: 21, color: color, weight: FontWeight.w900,
          anchor: Alignment.topCenter);
    }

    phase(_cue, 'odour', odorColor, 0.18);
    phase(_delay, 'delay', muted, 0.46);
    phase(_answer, licks ? 'lick' : 'hold', licks ? good : muted, 0.30);

    // The outcome at the end of the trial.
    if (t > _answer.$2) {
      final at = Offset(w * 0.92, baseline - size.height * 0.26);
      final c = outcome == 'sucrose' ? good : abRed;
      canvas.drawCircle(at, 26, Paint()..color = fade(c, 0.18));
      canvas.drawCircle(
        at,
        26,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = c,
      );
      paintText(canvas, outcome, Offset(at.dx, baseline + 24),
          size: 21, color: c, weight: FontWeight.w900,
          anchor: Alignment.topCenter);
    }

    // The play head.
    final x = t.clamp(0.0, 1.0) * w;
    canvas.drawLine(
      Offset(x, size.height * 0.08),
      Offset(x, baseline + 6),
      Paint()
        ..strokeWidth = 3
        ..color = ink,
    );
    canvas.drawCircle(Offset(x, size.height * 0.08), 7, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_TrialPainter old) => old.t != t;
}

// --- A plot --------------------------------------------------------------

/// One line on a [Plot].
class Series {
  const Series({
    required this.points,
    required this.color,
    this.label,
    this.dashed = false,
  });

  /// Unit coordinates: x 0 → 1 left to right, y 0 → 1 bottom to top.
  final List<Offset> points;
  final Color color;
  final String? label;
  final bool dashed;
}

/// A small, clean plot: two axes, a dashed criterion line, and lines that
/// draw themselves left to right.
class Plot extends CustomPainter {
  Plot({
    required this.series,
    required this.grow,
    this.xLabels = const [],
    this.yFrom = 0,
    this.yTo = 100,
    this.yTitle = '',
    this.criterion,
  });

  final List<Series> series;

  /// 0 → 1 per series, in order; pass a single value to draw them together.
  final List<double> grow;
  final List<String> xLabels;
  final double yFrom;
  final double yTo;
  final String yTitle;

  /// A horizontal reference line, in the same units as the axis.
  final double? criterion;

  @override
  void paint(Canvas canvas, Size size) {
    // Room under the axis for a legend: a label at the end of each line
    // runs off the right-hand edge.
    const padL = 86.0, padB = 104.0, padT = 18.0, padR = 28.0;
    final box = Rect.fromLTRB(padL, padT, size.width - padR, size.height - padB);

    Offset at(Offset u) =>
        Offset(box.left + u.dx * box.width, box.bottom - u.dy * box.height);

    final axis = Paint()
      ..strokeWidth = 3
      ..color = fade(ink, 0.55);
    canvas.drawLine(box.bottomLeft, box.bottomRight, axis);
    canvas.drawLine(box.bottomLeft, box.topLeft, axis);

    // y ticks
    for (var i = 0; i <= 4; i++) {
      final v = yFrom + (yTo - yFrom) * i / 4;
      final y = box.bottom - box.height * i / 4;
      paintText(canvas, v.round().toString(), Offset(box.left - 14, y),
          size: 22, color: muted, anchor: Alignment.centerRight);
    }
    if (yTitle.isNotEmpty) {
      canvas.save();
      canvas.translate(22, box.center.dy);
      canvas.rotate(-math.pi / 2);
      paintText(canvas, yTitle, Offset.zero,
          size: 22, color: muted, weight: FontWeight.w700,
          anchor: Alignment.center);
      canvas.restore();
    }
    for (final (i, l) in xLabels.indexed) {
      final x = box.left + box.width * (i / math.max(1, xLabels.length - 1));
      paintText(canvas, l, Offset(x, box.bottom + 14),
          size: 22, color: muted, anchor: Alignment.topCenter);
    }

    if (criterion != null) {
      final y = box.bottom -
          box.height * ((criterion! - yFrom) / (yTo - yFrom));
      for (var x = box.left; x < box.right; x += 16) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 9, box.right), y),
          Paint()
            ..strokeWidth = 2.5
            ..color = fade(ink, 0.4),
        );
      }
      paintText(canvas, '${criterion!.round()}%', Offset(box.right, y - 10),
          size: 20, color: muted, weight: FontWeight.w900,
          anchor: Alignment.bottomRight);
    }

    for (final (i, s) in series.indexed) {
      final g = (i < grow.length ? grow[i] : grow.last).clamp(0.0, 1.0);
      if (g <= 0.002) continue;
      final pts = [for (final p in s.points) at(p)];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var k = 1; k < pts.length; k++) {
        final prev = pts[k - 1];
        path.cubicTo((prev.dx + pts[k].dx) / 2, prev.dy,
            (prev.dx + pts[k].dx) / 2, pts[k].dy, pts[k].dx, pts[k].dy);
      }
      final metric = path.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * g),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..color = s.color,
      );
      final tip = metric.getTangentForOffset(metric.length * g);
      if (tip != null) {
        canvas.drawCircle(tip.position, 9, Paint()..color = Colors.white);
        canvas.drawCircle(tip.position, 7, Paint()..color = s.color);
      }
    }

    // The legend, in a row under the axis, so no label can leave the box.
    final labelled = [for (final s in series) if (s.label != null) s];
    if (labelled.isNotEmpty) {
      final y = box.bottom + 68;
      final slot = box.width / labelled.length;
      for (final (i, s) in labelled.indexed) {
        final x = box.left + slot * i + 18;
        canvas.drawLine(
          Offset(x, y),
          Offset(x + 34, y),
          Paint()
            ..strokeWidth = 6
            ..strokeCap = StrokeCap.round
            ..color = s.color,
        );
        paintText(canvas, s.label!, Offset(x + 46, y),
            size: 23,
            color: s.color,
            weight: FontWeight.w900,
            anchor: Alignment.centerLeft);
      }
    }
  }

  @override
  bool shouldRepaint(Plot old) => true;
}

// --- Population geometry ----------------------------------------------------

/// What the population analysis is actually showing: each odour drives the
/// LEC population along its own path, and in a healthy brain the path for a
/// new rewarded cue slides over to join the path for the familiar rewarded
/// one. [together] 0 → 1 pulls them into register.
class CueSpace extends CustomPainter {
  CueSpace({
    required this.together,
    this.reveal = 1,
    this.showB = true,
  });

  final double together;
  final double reveal;
  final bool showB;

  List<Offset> _arc(Offset from, Offset to, double bow) {
    final mid = Offset.lerp(from, to, 0.5)!;
    final n = (to - from);
    final perp = Offset(-n.dy, n.dx) / n.distance;
    final c = mid + perp * bow;
    return [
      for (var i = 0; i <= 24; i++)
        () {
          final t = i / 24;
          final a = Offset.lerp(from, c, t)!;
          final b = Offset.lerp(c, to, t)!;
          return Offset.lerp(a, b, t)!;
        }()
    ];
  }

  void _trace(Canvas canvas, Size size, List<Offset> pts, Color color,
      String label, double g) {
    final s = [
      for (final p in pts) Offset(p.dx * size.width, p.dy * size.height)
    ];
    final path = Path()..moveTo(s.first.dx, s.first.dy);
    for (final p in s.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * g),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    final tip = m.getTangentForOffset(m.length * g);
    if (tip == null) return;
    canvas.drawCircle(tip.position, 13, Paint()..color = Colors.white);
    canvas.drawCircle(tip.position, 10, Paint()..color = color);
    paintText(canvas, label, tip.position + const Offset(18, -14),
        size: 26, color: color, weight: FontWeight.w900);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Axes, unlabelled on purpose: the numbers do not matter, the distance
    // between the paths does.
    final axis = Paint()
      ..strokeWidth = 3
      ..color = fade(ink, 0.35);
    canvas.drawLine(Offset(60, size.height - 50),
        Offset(size.width - 30, size.height - 50), axis);
    canvas.drawLine(
        Offset(60, size.height - 50), const Offset(60, 20), axis);
    paintText(canvas, 'population activity, 2 of many dimensions',
        Offset(70, size.height - 40),
        size: 20, color: muted);

    const start = Offset(0.16, 0.74);
    final aEnd = const Offset(0.74, 0.26);
    final oneApart = const Offset(0.80, 0.72);
    final oneEnd = Offset.lerp(oneApart, aEnd + const Offset(0.035, 0.05),
        Curves.easeInOut.transform(together.clamp(0.0, 1.0)))!;

    if (showB) {
      _trace(canvas, size, _arc(start, const Offset(0.40, 0.14), 0.07), odorB,
          'Odour B', reveal);
    }
    _trace(canvas, size, _arc(start, aEnd, -0.06), odorA, 'Odour A', reveal);
    _trace(canvas, size, _arc(start, oneEnd, 0.06), odor1, 'Odour 1', reveal);
  }

  @override
  bool shouldRepaint(CueSpace old) =>
      old.together != together || old.reveal != reveal;
}

// --- Dopamine ---------------------------------------------------------------

/// A photometry trace: a flat baseline, a cue mark, and a bump whose height
/// is [amplitude]. Several of these stacked make the point of Fig. 4 before
/// the figure is shown.
class DopaTrace extends CustomPainter {
  DopaTrace({
    required this.amplitude,
    required this.color,
    this.grow = 1,
    this.label = '',
  });

  final double amplitude;
  final Color color;
  final double grow;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final base = size.height * 0.78;
    final cueAt = size.width * 0.26;

    canvas.drawRect(
      Rect.fromLTWH(cueAt, 0, size.width * 0.12, size.height),
      Paint()..color = fade(ink, 0.06),
    );
    canvas.drawLine(
      Offset(0, base),
      Offset(size.width, base),
      Paint()
        ..strokeWidth = 2
        ..color = fade(ink, 0.25),
    );

    final path = Path()..moveTo(0, base);
    for (var x = 0.0; x <= size.width; x += 4) {
      final u = x / size.width;
      // A single smooth rise after the cue, decaying away.
      final bump = math.exp(-math.pow((u - 0.46) / 0.13, 2).toDouble());
      final y = base - bump * amplitude * size.height * 0.52;
      path.lineTo(x, y);
    }
    final m = path.computeMetrics().first;
    canvas.drawPath(
      m.extractPath(0, m.length * grow),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    if (label.isNotEmpty) {
      paintText(canvas, label, Offset(4, 2),
          size: 23, color: color, weight: FontWeight.w900);
    }
  }

  @override
  bool shouldRepaint(DopaTrace old) =>
      old.amplitude != amplitude || old.grow != grow;
}

// --- The causal chain -------------------------------------------------------

/// The argument of the paper as four boxes and three arrows, built one step
/// at a time.
class Chain extends StatelessWidget {
  const Chain({super.key, required this.links, required this.shown});

  /// Each step: its text and its colour.
  final List<(String, Color)> links;

  /// How many steps are up, as a continuous value.
  final double shown;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (text, color)) in links.indexed) ...[
          if (i > 0)
            _Arrow(t: (shown - i).clamp(0.0, 1.0)),
          Expanded(
            child: Opacity(
              opacity: (0.12 + 0.88 * (shown - i).clamp(0.0, 1.0)),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                decoration: BoxDecoration(
                  color: fade(color, 0.08),
                  border: Border(top: BorderSide(color: color, width: 8)),
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.18,
                      letterSpacing: -0.6,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({required this.t});

  final double t;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Center(
        child: Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(-14 * (1 - t), 0),
            child: const Icon(Icons.arrow_forward_rounded,
                size: 40, color: muted),
          ),
        ),
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

// ---------------------------------------------------------------------------
// The four drawings the pitch keeps returning to: a head in section, a
// particle in cutaway, a spectrum, and a waveform tile. Everything is in
// unit coordinates so the same drawing scales anywhere.
// ---------------------------------------------------------------------------

const _hippocampus = Offset(0.52, 0.62);

/// A head in sagittal section: scalp, skull, cortex, and a deep target.
class HeadPainter extends CustomPainter {
  HeadPainter({
    this.sensitivity = 0,
    this.opms = 0,
    this.coil = 0,
    this.fus = 0,
    this.particles = 0,
    this.implant = 0,
    this.carrierField = 0,
    this.labels = true,
  });

  /// Shows how scalp sensitivity falls away with depth.
  final double sensitivity;

  /// Fades in the OPM sensor array over the scalp.
  final double opms;

  /// Fades in the drive coil.
  final double coil;

  /// Focused-ultrasound cone converging on the target.
  final double fus;

  /// Particles accumulated at the target.
  final double particles;

  /// A penetrating electrode, for the comparison slide.
  final double implant;

  /// Field lines washing through the head at the drive frequency.
  final double carrierField;
  final bool labels;

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);
    final w = size.width;

    final head = Path()
      ..addOval(Rect.fromCenter(
        center: p(0.5, 0.56),
        width: w * 0.68,
        height: size.height * 0.78,
      ));

    // Carrier field washing through everything, drawn behind the head.
    if (carrierField > 0) {
      for (var i = 0; i < 7; i++) {
        final y = size.height * (0.14 + i * 0.12);
        canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          Paint()
            ..strokeWidth = 3
            ..color = fade(drive, 0.22 * carrierField),
        );
      }
    }

    canvas.drawPath(head, Paint()..color = const Color(0xFFEDF0F3));
    canvas.drawPath(
      head,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.012
        ..color = ink,
    );

    // Cortex: a band just inside the skull.
    canvas.save();
    canvas.clipPath(head);
    canvas.drawPath(
      head,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.055
        ..color = const Color(0xFFDDE2E7),
    );

    // Scalp sensitivity: bright at the surface, gone by the middle.
    if (sensitivity > 0) {
      final rect = Rect.fromCenter(
        center: p(0.5, 0.56),
        width: w * 0.68,
        height: size.height * 0.78,
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            radius: 0.75,
            colors: [
              fade(recovered, 0),
              fade(recovered, 0.10 * sensitivity),
              fade(recovered, 0.45 * sensitivity),
            ],
            stops: const [0, 0.55, 1],
          ).createShader(rect),
      );
    }
    canvas.restore();

    // The deep target.
    final target = p(_hippocampus.dx, _hippocampus.dy);
    canvas.drawOval(
      Rect.fromCenter(center: target, width: w * 0.2, height: w * 0.1),
      Paint()..color = const Color(0xFFCBD3DB),
    );
    if (particles > 0) {
      final rnd = math.Random(3);
      for (var i = 0; i < 70; i++) {
        final a = rnd.nextDouble() * math.pi * 2;
        final r = rnd.nextDouble();
        final at = target +
            Offset(math.cos(a) * r * w * 0.095, math.sin(a) * r * w * 0.048);
        if (i / 70 > particles) continue;
        canvas.drawCircle(at, w * 0.008, Paint()..color = particle);
      }
    }
    if (labels) {
      paintText(canvas, 'hippocampus', target + Offset(0, w * 0.08),
          size: w * 0.035, color: ink, anchor: Alignment.center);
    }

    // OPM array over the scalp.
    if (opms > 0) {
      for (var i = 0; i < 9; i++) {
        final a = deg(-170 + i * 17.5);
        final at = p(0.5, 0.56) +
            Offset(math.cos(a) * w * 0.375, math.sin(a) * size.height * 0.43);
        canvas.drawRect(
          Rect.fromCenter(center: at, width: w * 0.055, height: w * 0.038),
          Paint()..color = fade(recovered, opms),
        );
      }
      if (labels) {
        paintText(canvas, 'OPM array', p(0.5, 0.06),
            size: w * 0.04,
            color: recovered,
            weight: FontWeight.w600,
            anchor: Alignment.center);
      }
    }

    // Drive coil, drawn as two rings either side of the head.
    if (coil > 0) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawOval(
          Rect.fromCenter(
            center: p(0.5 + side * 0.46, 0.56),
            width: w * 0.07,
            height: size.height * 0.5,
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.018
            ..color = fade(drive, coil),
        );
      }
      if (labels) {
        paintText(canvas, 'drive coil', p(0.05, 0.9),
            size: w * 0.035,
            color: fade(drive, coil),
            weight: FontWeight.w900);
      }
    }

    // Focused ultrasound converging on the target.
    if (fus > 0) {
      final apex = p(0.5, 0.1);
      final cone = Path()
        ..moveTo(target.dx, target.dy)
        ..lineTo(apex.dx - w * 0.12, apex.dy)
        ..lineTo(apex.dx + w * 0.12, apex.dy)
        ..close();
      canvas.drawPath(cone, Paint()..color = fade(signal, 0.2 * fus));
      canvas.drawCircle(
          target, w * 0.05 * fus, Paint()..color = fade(signal, 0.5 * fus));
      if (labels) {
        paintText(canvas, 'FUS', apex + Offset(0, -w * 0.02),
            size: w * 0.038,
            color: signal,
            weight: FontWeight.w600,
            anchor: Alignment.bottomCenter);
      }
    }

    // A penetrating electrode, for contrast.
    if (implant > 0) {
      final top = p(0.5, 0.08);
      canvas.drawLine(
        top,
        Offset.lerp(top, target, implant)!,
        Paint()
          ..strokeWidth = w * 0.014
          ..color = risk,
      );
      canvas.drawCircle(top, w * 0.03, Paint()..color = risk);
    }
  }

  @override
  bool shouldRepaint(HeadPainter old) => true;
}

// ---------------------------------------------------------------------------
// The particle, in cutaway: shell strains, core's magnetization turns.
// ---------------------------------------------------------------------------

class MenpPainter extends CustomPainter {
  MenpPainter(this.stage);

  /// 0 at rest · 1 field arrives · 2 shell strains · 3 magnetization turns
  /// · 4 the perturbation leaves the particle.
  final double stage;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * 0.26;
    final field = stepIn(stage, 1);
    final strain = stepIn(stage, 2);
    final turn = stepIn(stage, 3);
    final emit = stepIn(stage, 4);

    // Incoming signal E field.
    if (field > 0) {
      for (var i = -1; i <= 1; i++) {
        final y = c.dy + i * r * 0.8;
        final from = Offset(c.dx - size.width * 0.44, y);
        final to = Offset(c.dx - r * 1.25, y);
        canvas.drawLine(
          from,
          Offset.lerp(from, to, field)!,
          Paint()
            ..strokeWidth = 5
            ..color = fade(signal, field),
        );
      }
      paintText(canvas, 'neuronal E field',
          Offset(c.dx - size.width * 0.44, c.dy - r * 1.5),
          size: 24, color: fade(signal, field), weight: FontWeight.w900);
    }

    // Piezoelectric shell: squeezed along x, stretched along y.
    final squeeze = 0.14 * strain * (1 - 0.3 * emit);
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: 2 * r * (1 - squeeze),
        height: 2 * r * (1 + squeeze),
      ),
      Paint()..color = fade(drive, 0.16),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: 2 * r * (1 - squeeze),
        height: 2 * r * (1 + squeeze),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = drive,
    );

    // Magnetostrictive core.
    final coreR = r * 0.54;
    canvas.drawCircle(c, coreR, Paint()..color = fade(particle, 0.85));

    // Magnetization: turns as the strain reaches the core.
    final angle = deg(-90 + 52 * turn);
    final tip = c + Offset(math.cos(angle), math.sin(angle)) * coreR * 0.78;
    canvas.drawLine(
      c - (tip - c),
      tip,
      Paint()
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = ink,
    );
    canvas.drawCircle(tip, 9, Paint()..color = ink);

    // The perturbation leaving the particle.
    if (emit > 0) {
      for (var i = 0; i < 3; i++) {
        final phase = (emit * 1.4 - i * 0.22).clamp(0.0, 1.0);
        if (phase <= 0) continue;
        canvas.drawCircle(
          c,
          r * (1.3 + phase * 2.4),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = fade(particle, 0.7 * (1 - phase)),
        );
      }
      paintText(canvas, 'magnetic response →',
          Offset(c.dx + size.width * 0.2, c.dy - r * 1.5),
          size: 24, color: fade(particle, emit), weight: FontWeight.w900);
    }

    paintText(canvas, 'piezoelectric shell', Offset(c.dx, c.dy + r * 1.55),
        size: 23, color: drive, anchor: Alignment.center);
    paintText(canvas, 'magnetostrictive core', Offset(c.dx, c.dy + r * 1.95),
        size: 23, color: particle, anchor: Alignment.center);
  }

  @override
  bool shouldRepaint(MenpPainter old) => old.stage != stage;
}

// ---------------------------------------------------------------------------
// The spectrum. This is the slide the whole pitch turns on, so the painter
// takes each element separately and the slide fades them in one at a time.
// ---------------------------------------------------------------------------

class SpectrumPainter extends CustomPainter {
  SpectrumPainter({
    this.neuralBand = 0,
    this.carrierTone = 0,
    this.sidebands = 0,
    this.demod = 0,
    this.noiseFloor = 1,
  });

  /// The signal sitting in the 1–300 Hz mud.
  final double neuralBand;

  /// The drive tone at the drive frequency.
  final double carrierTone;

  /// Modulation products either side of the drive.
  final double sidebands;

  /// Folding the sidebands back down to baseband, clean.
  final double demod;
  final double noiseFloor;

  /// Decades: 1 Hz at the left, 100 kHz at the right.
  double _x(double hz, Size size) {
    final decades = (math.log(hz.clamp(1, 1e5)) / math.ln10) / 5;
    return 70 + (size.width - 110) * decades;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final floor = size.height - 64;
    double y(double amp) => floor - (size.height - 110) * amp.clamp(0.0, 1.0);

    // Axes.
    canvas.drawLine(
      Offset(60, floor),
      Offset(size.width - 20, floor),
      Paint()
        ..strokeWidth = 2
        ..color = rule,
    );
    for (final (hz, label) in [
      (1.0, '1 Hz'),
      (100.0, '100 Hz'),
      (1e4, '10 kHz'),
      (1e5, '100 kHz'),
    ]) {
      paintText(canvas, label, Offset(_x(hz, size), floor + 10),
          size: 21, anchor: Alignment.topCenter);
    }
    paintText(canvas, 'amplitude', Offset(16, 14), size: 21);

    // 1/f noise floor, falling away with frequency.
    final noise = Path()..moveTo(_x(1, size), floor);
    for (var d = 0.0; d <= 5.0; d += 0.05) {
      final hz = math.pow(10, d).toDouble();
      final amp = noiseFloor * (0.62 / (1 + d * 1.5) + 0.05);
      noise.lineTo(_x(hz, size), y(amp));
    }
    noise
      ..lineTo(_x(1e5, size), floor)
      ..close();
    canvas.drawPath(noise, Paint()..color = fade(risk, 0.22));
    paintText(canvas, '1/f + ambient noise', Offset(_x(3, size), y(0.72)),
        size: 23, color: risk, weight: FontWeight.w900);

    void stem(double hz, double amp, Color color, String? label) {
      final x = _x(hz, size);
      canvas.drawLine(
        Offset(x, floor),
        Offset(x, y(amp)),
        Paint()
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..color = color,
      );
      if (label != null) {
        paintText(canvas, label, Offset(x, y(amp) - 12),
            size: 23,
            color: color,
            weight: FontWeight.w600,
            anchor: Alignment.bottomCenter);
      }
    }

    // The signal band, buried.
    if (neuralBand > 0) {
      for (final hz in [8.0, 20.0, 60.0, 140.0, 280.0]) {
        stem(hz, 0.22 * neuralBand, fade(signal, neuralBand), null);
      }
      paintText(canvas, 'signal band, under the floor',
          Offset(_x(60, size), y(0.3)),
          size: 23,
          color: fade(signal, neuralBand),
          weight: FontWeight.w600,
          anchor: Alignment.bottomCenter);
    }

    // The drive, parked where the spectrum is quiet.
    if (carrierTone > 0) {
      stem(5e4, 0.92 * carrierTone, fade(drive, carrierTone),
          'drive  f_c');
    }

    // Sidebands at f_c ± f_neural.
    if (sidebands > 0) {
      stem(3.4e4, 0.42 * sidebands, fade(particle, sidebands), null);
      stem(7.4e4, 0.42 * sidebands, fade(particle, sidebands), 'f_c ± f_n');
    }

    // Demodulation: the sidebands come back down, now above the floor.
    if (demod > 0) {
      final from = Offset(_x(7.4e4, size), y(0.42));
      final to = Offset(_x(60, size), y(0.62));
      final arc = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(
            (from.dx + to.dx) / 2, y(0.95), to.dx, y(0.62));
      canvas.drawPath(
        arc,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..color = fade(recovered, demod),
      );
      for (final hz in [8.0, 20.0, 60.0, 140.0, 280.0]) {
        stem(hz, 0.62 * demod, fade(recovered, demod), null);
      }
      paintText(canvas, 'recovered, above the floor',
          Offset(_x(60, size), y(0.68)),
          size: 24,
          color: fade(recovered, demod),
          weight: FontWeight.w600,
          anchor: Alignment.bottomCenter);
    }
  }

  @override
  bool shouldRepaint(SpectrumPainter old) => true;
}

// ---------------------------------------------------------------------------
// A small waveform tile, used at each tap point along the signal chain.
// ---------------------------------------------------------------------------

enum WaveKind { neuralSpikes, carrierTone, modulated, noisy, clean, flat }

class WavePainter extends CustomPainter {
  WavePainter(this.kind, this.color, {this.reveal = 1});

  final WaveKind kind;
  final Color color;
  final double reveal;

  double _value(WaveKind kind, double t, math.Random rnd) {
    switch (kind) {
      case WaveKind.neuralSpikes:
        var v = 0.0;
        for (final at in [0.18, 0.44, 0.52, 0.78]) {
          final d = (t - at) * 60;
          v += math.exp(-d * d) * (1 - 2 * math.exp(-d * d / 3));
        }
        return v;
      case WaveKind.carrierTone:
        return 0.8 * math.sin(t * 90);
      case WaveKind.modulated:
        final env = 0.55 + 0.45 * _value(WaveKind.neuralSpikes, t, rnd);
        return env * math.sin(t * 90);
      case WaveKind.noisy:
        return 0.9 * (rnd.nextDouble() - 0.5) * 2;
      case WaveKind.clean:
        return 0.85 * _value(WaveKind.neuralSpikes, t, rnd);
      case WaveKind.flat:
        return 0.04 * math.sin(t * 20);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(11);
    final mid = size.height / 2;
    final path = Path();
    final end = reveal.clamp(0.0, 1.0);
    for (var t = 0.0; t <= end; t += 0.004) {
      final v = _value(kind, t, rnd);
      final point = Offset(t * size.width, mid - v * size.height * 0.4);
      if (t == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(WavePainter old) =>
      old.kind != kind || old.reveal != reveal;
}

/// A labelled waveform tile.
class WaveTile extends StatelessWidget {
  const WaveTile({
    super.key,
    required this.label,
    required this.kind,
    required this.color,
    this.reveal = 1,
  });

  final String label;
  final WaveKind kind;
  final Color color;
  final double reveal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            color: fade(color, 0.07),
            child: CustomPaint(
              size: Size.infinite,
              painter: WavePainter(kind, color, reveal: reveal),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: tMono.copyWith(color: color)),
      ],
    );
  }
}

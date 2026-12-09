import 'dart:math' as math;

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Two typefaces with different jobs. Barlow, a slightly condensed grotesk,
// carries everything the audience reads: it sets tight, so long titles fit
// on one line. IBM Plex Mono carries labels, units, numbers and anything a
// machine would have printed.
// ---------------------------------------------------------------------------

const displayFont = 'Display'; // Barlow
const monoFont = 'Mono'; // IBM Plex Mono

// ---------------------------------------------------------------------------
// White page. Five colours, each with one meaning, used nowhere else:
//
//   drive      the magnetic field we send in
//   signal     the neural activity we want
//   particle   the nanoparticles and what they send back
//   recovered  anything that worked
//   risk       noise, limits, things that can go wrong
// ---------------------------------------------------------------------------

const paper = Color(0xFFFFFFFF);
const ink = Color(0xFF14171B);
const muted = Color(0xFF6C757E);
const rule = Color(0xFFE2E6EA);
const tintBg = Color(0xFFF6F7F9);

const drive = Color(0xFF2B3A8F);
const signal = Color(0xFFC07214);
const particle = Color(0xFF6B3FA0);
const recovered = Color(0xFF11745F);
const risk = Color(0xFFB3203B);

const accent = drive;

// ---------------------------------------------------------------------------
// Type scale — canvas is 1920 × 1080.
// ---------------------------------------------------------------------------

const tH1 = TextStyle(
    fontFamily: displayFont,
    fontSize: 90,
    fontWeight: FontWeight.w800,
    height: 1.02,
    letterSpacing: -1.5,
    color: ink);
const tH2 = TextStyle(
    fontFamily: displayFont,
    fontSize: 56,
    fontWeight: FontWeight.w800,
    height: 1.08,
    letterSpacing: -0.8,
    color: ink);
const tLead = TextStyle(
    fontFamily: displayFont, fontSize: 38, height: 1.4, color: ink);
const tBody = TextStyle(
    fontFamily: displayFont, fontSize: 32, height: 1.5, color: ink);
const tNote = TextStyle(
    fontFamily: displayFont, fontSize: 27, height: 1.5, color: ink);

/// Mono: labels, units, captions, anything measured.
const tMono = TextStyle(
    fontFamily: monoFont, fontSize: 23, height: 1.45, color: muted);
const tKicker = TextStyle(
    fontFamily: monoFont,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 2,
    color: accent);
const tStat = TextStyle(
    fontFamily: monoFont,
    fontSize: 80,
    fontWeight: FontWeight.w600,
    height: 1.0,
    color: ink);

final talkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  fontFamily: displayFont,
  scaffoldBackgroundColor: paper,
  colorScheme: ColorScheme.fromSeed(seedColor: accent),
);

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Color fade(Color c, double a) => c.withAlpha((255 * a.clamp(0.0, 1.0)).round());

Color lerpColors(List<Color> colors, double x) {
  final i = math.min(math.max(x.floor(), 0), colors.length - 2);
  return Color.lerp(colors[i], colors[i + 1], (x - i).clamp(0.0, 1.0))!;
}

double deg(double degrees) => degrees * math.pi / 180;

double ease(double t) {
  final x = t.clamp(0.0, 1.0);
  return x * x * (3 - 2 * x);
}

double focusAt(double stage, int index) =>
    (1 - (stage - index).abs()).clamp(0.0, 1.0);

/// How far a click-driven slide is into step [index]: 0 before it, 1 after.
double stepIn(double stage, int index) => (stage - index + 1).clamp(0.0, 1.0);

void paintText(
  Canvas canvas,
  String text,
  Offset at, {
  double size = 22,
  Color color = muted,
  FontWeight weight = FontWeight.w400,
  Alignment anchor = Alignment.topLeft,
  String family = monoFont,
}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: family,
        fontSize: size,
        color: color,
        fontWeight: weight,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    at -
        Offset(
          (anchor.x + 1) / 2 * painter.width,
          (anchor.y + 1) / 2 * painter.height,
        ),
  );
}

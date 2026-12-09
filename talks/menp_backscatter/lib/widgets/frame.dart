import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

// ---------------------------------------------------------------------------
// Layout: a narrow left gutter carries the mono furniture — section label,
// click dots, slide number — and a vertical progress bar runs up the very
// edge of the page. Everything the audience reads sits to the right of a
// single hairline. It keeps the reading column clean and gives the deck a
// shape you can recognise from the back of a room.
// ---------------------------------------------------------------------------

class SlideFrame extends StatelessWidget {
  const SlideFrame({
    super.key,
    required this.title,
    this.kicker,
    this.source,
    this.accentColor,
    required this.child,
  });

  final String title;
  final String? kicker;
  final String? source;
  final Color? accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final deck = Deck.of(context);
    final progress = deck.length < 2 ? 0.0 : deck.index / (deck.length - 1);
    final mark = accentColor ?? accent;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(60, 56, 80, 54),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 190,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (kicker != null)
                      Anim(
                        child: Text(kicker!.toUpperCase(),
                            style: tKicker.copyWith(color: mark)),
                      ),
                    const Spacer(),
                    const StepDots(),
                    const SizedBox(height: 14),
                    Text('${deck.index + 1} / ${deck.length}',
                        style: tMono.copyWith(color: ink)),
                  ],
                ),
              ),
              Container(width: 1, color: rule),
              const SizedBox(width: 44),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Anim(
                      at: 0.05,
                      from: const Offset(0, 14),
                      child: Text(title, style: tH2),
                    ),
                    const SizedBox(height: 26),
                    Expanded(child: child),
                    if (source != null) ...[
                      const SizedBox(height: 14),
                      Text(source!, style: tMono),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        // Progress runs up the left edge rather than along the bottom.
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: SizedBox(
            width: 7,
            child: Column(
              children: [
                Expanded(
                  flex: (progress * 1000).round().clamp(1, 1000),
                  child: Container(color: mark),
                ),
                Expanded(
                  flex: (1000 - progress * 1000).round().clamp(1, 1000),
                  child: Container(color: rule),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class StepDots extends StatelessWidget {
  const StepDots({super.key});

  @override
  Widget build(BuildContext context) {
    final timeline = SlideTimeline.of(context);
    if (timeline.steps == 0) return const SizedBox.shrink();
    return AnimatedBuilder(
      animation: timeline.stage,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('click', style: tMono.copyWith(fontSize: 19)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 1; i <= timeline.steps; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 11,
                  height: 11,
                  margin: const EdgeInsets.only(right: 7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: timeline.stage.value >= i - 0.5 ? accent : rule,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class Bullets extends StatelessWidget {
  const Bullets(
    this.items, {
    super.key,
    this.start = 0.3,
    this.gap = 0.2,
    this.style = tBody,
    this.color = accent,
  });

  final List<String> items;
  final double start;
  final double gap;
  final TextStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, text) in items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Anim(
              at: start + i * gap,
              from: const Offset(-24, 0),
              child: Bullet(text, style: style, color: color),
            ),
          ),
      ],
    );
  }
}

class Bullet extends StatelessWidget {
  const Bullet(this.text, {super.key, this.style = tBody, this.color = accent});

  final String text;
  final TextStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final size = style.fontSize ?? 32;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 14,
          height: 2,
          margin: EdgeInsets.only(top: size * 0.72, right: 16),
          color: color,
        ),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}

/// The sentence a slide turns on. A tinted block with a mono opener.
class Callout extends StatelessWidget {
  const Callout(
    this.text, {
    super.key,
    this.lead,
    this.color = accent,
    this.style = tBody,
  });

  final String text;
  final String? lead;
  final Color color;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: BoxDecoration(
        color: fade(color, 0.06),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (lead != null) ...[
            Text(lead!.toUpperCase(),
                style: tKicker.copyWith(color: color, fontSize: 18)),
            const SizedBox(height: 6),
          ],
          Text(text, style: style),
        ],
      ),
    );
  }
}

/// A full-width band for the line that should leave the room with them.
class IdeaBand extends StatelessWidget {
  const IdeaBand(this.text, {super.key, this.lead, this.color = accent});

  final String text;
  final String? lead;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 22),
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (lead != null) ...[
            Text(lead!.toUpperCase(),
                style: tKicker.copyWith(color: fade(paper, 0.75))),
            const SizedBox(height: 6),
          ],
          Text(text, style: tLead.copyWith(color: paper)),
        ],
      ),
    );
  }
}

/// A plain card. Outlined, never shadowed.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.accentColor,
    this.padding = const EdgeInsets.all(22),
    this.tinted = false,
  });

  final Widget child;
  final Color? accentColor;
  final EdgeInsets padding;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: tinted ? tintBg : paper,
        border: Border.all(color: rule, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (accentColor != null) Container(height: 5, color: accentColor),
          Flexible(child: Padding(padding: padding, child: child)),
        ],
      ),
    );
  }
}

class ListPanel extends StatelessWidget {
  const ListPanel({
    super.key,
    required this.title,
    required this.items,
    this.color = accent,
    this.at = 0.3,
  });

  final String title;
  final List<String> items;
  final Color color;
  final double at;

  @override
  Widget build(BuildContext context) {
    return Anim(
      at: at,
      dur: 0.6,
      from: const Offset(0, 20),
      child: Panel(
        accentColor: color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title.toUpperCase(),
                style: tKicker.copyWith(color: color, fontSize: 19)),
            const SizedBox(height: 14),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Bullet(item, style: tNote, color: fade(color, 0.5)),
              ),
          ],
        ),
      ),
    );
  }
}

/// A number, in mono, with its caption.
class Stat extends StatelessWidget {
  const Stat(
    this.value,
    this.label, {
    super.key,
    this.color = accent,
    this.size = 72,
  });

  final String value;
  final String label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: tStat.copyWith(color: color, fontSize: size)),
        const SizedBox(height: 8),
        Text(label, style: tMono),
      ],
    );
  }
}

/// Plain-language gloss for a term the audience may not know. Mono term,
/// serif explanation — used all through the teaching slides.
class Term extends StatelessWidget {
  const Term(this.term, this.plain, {super.key, this.color = accent});

  final String term;
  final String plain;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 250,
            child: Text(term,
                style: tMono.copyWith(
                    color: color, fontWeight: FontWeight.w600, fontSize: 22)),
          ),
          const SizedBox(width: 18),
          Expanded(child: Text(plain, style: tNote)),
        ],
      ),
    );
  }
}

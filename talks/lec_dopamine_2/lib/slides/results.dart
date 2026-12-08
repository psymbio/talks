import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/experiment.dart';
import '../widgets/frame.dart';

// ---------------------------------------------------------------------------
// The experiment. Each result gets one slide.
//
// Published panels use the standard shape: the figure in an outlined box,
// the points to make underneath. Where a figure needs setting up first, the
// slide animates the idea and the figure sits next to it.
// ---------------------------------------------------------------------------

/// The one figure this deck shows twice over: the photometry panels, which
/// take the whole slide once the idea behind them has been drawn.
const _fig4File = 'figure_4_a_to_f.png';

/// One image, one list of points: the shape every panel slide takes.
Slide _panelSlide({
  required String kicker,
  required String title,
  required String source,
  required String file,
  required List<String> points,
  String? notes,
  Color color = accent,
}) =>
    Slide(
      duration: const Duration(milliseconds: 2400),
      notes: notes,
      builder: (context) => SlideFrame(
        kicker: kicker,
        title: title,
        accentColor: color,
        source: source,
        child: Column(
          children: [
            Expanded(child: FigureImage(file)),
            const SizedBox(height: 16),
            Anim(
              at: 0.9,
              child: Bullets(points,
                  start: 0.9, gap: 0.16, style: tNote, color: color),
            ),
          ],
        ),
      ),
    );

/// Lays a stack of cards into whatever room is left, shrinking them to fit
/// rather than running off the slide. A card column that does not quite fit
/// is better slightly smaller than striped.
Widget _fitted(List<Widget> cards, {Axis axis = Axis.vertical}) {
  return LayoutBuilder(
    builder: (context, box) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: box.maxWidth,
        child: axis == Axis.vertical
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cards,
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cards,
                ),
              ),
      ),
    ),
  );
}

/// A compact explanation card. Deliberately smaller than a ListPanel: on
/// these slides the figure is the thing to look at, and the words are there
/// to be glanced at, so they get the smaller half of the page.
class _Card extends StatelessWidget {
  const _Card(this.title, this.items, this.color, {this.at = 0.5});

  final String title;
  final List<String> items;
  final Color color;
  final double at;

  @override
  Widget build(BuildContext context) {
    return Anim(
      at: at,
      dur: 0.7,
      from: const Offset(0, 18),
      child: Panel(
        accentColor: color,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title,
                style: TextStyle(
                  fontSize: 25,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  color: color,
                )),
            const SizedBox(height: 8),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(top: 11, right: 12),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: fade(color, 0.6),
                      ),
                    ),
                    Expanded(
                      child: Text(item,
                          style: const TextStyle(
                              fontSize: 21, height: 1.3, color: ink)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A dense figure that has to be read before it can be understood: the
/// panel, and up to three small cards — how to read it, then what it shows —
/// with an optional line of conclusion underneath.
///
/// Nothing here is given a fixed height. A figure that is wider than it is
/// tall gets the full width with the cards in a row beneath it; a squarer
/// figure sits beside the cards instead, because stacking one of those
/// leaves a band of empty page either side of it.
Slide _readSlide({
  required String kicker,
  required String title,
  required String source,
  required String file,
  required double aspect,
  required List<(String, List<String>)> cards,
  required String notes,
  String? band,
  String? bandLead,
  Color color = accent,
}) =>
    Slide(
      duration: const Duration(milliseconds: 3000),
      notes: notes,
      builder: (context) {
        final stacked = aspect > 2.0;
        final panels = [
          for (final (i, (head, items)) in cards.indexed)
            _Card(head, items, i == 0 ? muted : color, at: 0.7 + i * 0.3),
        ];
        final conclusion = band == null
            ? null
            : Anim(
                at: 1.9,
                from: const Offset(0, 14),
                child: IdeaBand(band, lead: bandLead, color: color),
              );

        return SlideFrame(
          kicker: kicker,
          title: title,
          accentColor: color,
          source: source,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: stacked
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: FigureImage(file, at: 0.1)),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 250),
                            child: _fitted(
                              [
                                for (final (i, p) in panels.indexed) ...[
                                  if (i > 0) const SizedBox(width: 18),
                                  Expanded(child: p),
                                ],
                              ],
                              axis: Axis.horizontal,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 13,
                            child: FigureImage(file, at: 0.1),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 7,
                            child: _fitted([
                              for (final (i, p) in panels.indexed) ...[
                                if (i > 0) const SizedBox(height: 14),
                                p,
                              ],
                            ]),
                          ),
                        ],
                      ),
              ),
              if (conclusion != null) ...[
                const SizedBox(height: 14),
                conclusion,
              ],
            ],
          ),
        );
      },
    );

// ===========================================================================
// The task.
// ===========================================================================

Slide theTask() => Slide(
      duration: const Duration(milliseconds: 2200),
      steps: 2,
      stepDuration: const Duration(milliseconds: 1800),
      notes: 'The prelearned pair plays on its own. Two clicks after '
          'that.\n\n'
          'Opening: a head-fixed mouse gets a smell, waits through a delay, '
          'then decides whether to lick. Odour A means sucrose, so lick. '
          'Odour B means quinine, so hold back. Mice are trained on A and B '
          'until they are above 80% correct — that is the prelearned '
          'knowledge they bring in.\n\n'
          '1. Then, in a single session, two brand-new odours appear mixed '
          'in with A and B. Odour 1 is rewarded, Odour 2 is punished, and '
          'the mouse has about 160 trials to work out which is which.\n'
          '2. So one session asks two different questions at once.\n\n'
          'This task is already known to depend on LEC layer 2a and on the '
          'dopamine input to the LEC — that is why they chose it.',
      builder: (context) => SlideFrame(
        kicker: 'Methods',
        title: 'An olfactory cue–outcome task that separates retrieval from '
            'formation',
        source: 'Schematic of the olfactory cue–outcome association task '
            '(Fig. 1b).',
        child: StageBuilder(
          builder: (context, stage) {
            final novel = ease(stepIn(stage, 1));
            return Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Anim(
                              at: 0.3,
                              dur: 1.0,
                              builder: (context, t, _) => TrialStrip(
                                odor: 'Odour A',
                                subtitle: 'Already known',
                                odorColor: odorA,
                                outcome: 'sucrose',
                                licks: true,
                                t: t,
                              ),
                            ),
                            Anim(
                              at: 0.8,
                              dur: 1.0,
                              builder: (context, t, _) => TrialStrip(
                                odor: 'Odour B',
                                subtitle: 'Already known',
                                odorColor: odorB,
                                outcome: 'quinine',
                                licks: false,
                                t: t,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 44),
                      Expanded(
                        child: Opacity(
                          opacity:
                              (0.06 + 0.94 * stepIn(stage, 1)).clamp(0.0, 1.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              TrialStrip(
                                odor: 'Odour 1',
                                subtitle: 'New today · rewarded',
                                odorColor: odor1,
                                outcome: 'sucrose',
                                licks: true,
                                t: novel,
                              ),
                              TrialStrip(
                                odor: 'Odour 2',
                                subtitle: 'New today · punished',
                                odorColor: odor2,
                                outcome: 'quinine',
                                licks: false,
                                t: novel,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: stepIn(stage, 2),
                  child: Row(
                    children: const [
                      Expanded(
                        child: Callout(
                          'using Odours A and B, learned days earlier.',
                          lead: 'Retrieval:',
                          color: odorA,
                          style: tNote,
                        ),
                      ),
                      SizedBox(width: 30),
                      Expanded(
                        child: Callout(
                          'learning Odours 1 and 2 within this session.',
                          lead: 'Formation:',
                          color: odor1,
                          style: tNote,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

// ===========================================================================
// Figure 1.
// ===========================================================================

Slide amyloidEarly() => _panelSlide(
      kicker: 'Figure 1a',
      title: 'Amyloid-β accumulates from 2 months across cortex, including '
          'the LEC',
      source: 'Nakagawa et al. 2026, Fig. 1a · anti-Aβ immunostaining, '
          '3-month WT and 2-, 6- and 12-month APP-KI',
      file: 'figure_1_a.png',
      notes: 'Anti-Aβ staining. Wild type on the left is clean; the knock-in '
          'line at two months already has plaques across cortex, the LEC '
          'included. Six and twelve months, it only grows.\n\n'
          'Why this model and not a transgenic one: the knock-in builds up '
          'amyloid gradually, the way the human disease does, instead of '
          'being overwhelmed from the start.',
      points: [
        'Wild type is clean',
        'Two months: plaques already across cortex, the LEC included',
        'Six and twelve months: it only grows',
      ],
    );

Slide behaviour() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 2,
      stepDuration: const Duration(milliseconds: 1800),
      notes: 'The schematic draws itself. Two clicks.\n\n'
          'Opening: correct rate across one session. The pink line is the '
          'prelearned pair, flat and high in both animals. The grey line is '
          'a healthy mouse on the brand-new pair, climbing to about 90% '
          'inside the session — that is learning, live. The purple line is '
          'the knock-in mouse, which barely reaches the 80% criterion.\n\n'
          '1. Say the asymmetry out loud: retrieval intact, formation '
          'broken.\n'
          '2. The published panels.\n\n'
          'Numbers: 90.6% versus 78.6% at T5 in young mice; 84.9% versus '
          '67.9% at 7–11 months. No difference on prelearned odours at any '
          'age.',
      builder: (context) => SlideFrame(
        kicker: 'Figure 1c–h',
        title: 'Associative memory formation is impaired while retrieval is '
            'spared',
        source: 'Left: schematic of the learning curves. Right: Nakagawa et '
            'al. 2026, Fig. 1c–h · n = 11 WT, 16 APP-KI (young)',
        child: StageBuilder(
          builder: (context, stage) {
            final real = ease(stepIn(stage, 2));
            return Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Panel(
                          accentColor: wtGrey,
                          padding: const EdgeInsets.all(16),
                          child: Anim(
                            dur: 2.2,
                            fade: false,
                            builder: (context, t, _) => CustomPaint(
                              size: Size.infinite,
                              painter: Plot(
                                xLabels: const ['T1', 'T2', 'T3', 'T4', 'T5'],
                                yFrom: 40,
                                yTo: 100,
                                yTitle: '% correct',
                                criterion: 80,
                                grow: [
                                  (t * 3).clamp(0.0, 1.0),
                                  ((t - 0.25) * 2.2).clamp(0.0, 1.0),
                                  ((t - 0.55) * 2.2).clamp(0.0, 1.0),
                                ],
                                series: [
                                  Series(
                                    points: const [
                                      Offset(0, 0.82),
                                      Offset(0.25, 0.85),
                                      Offset(0.5, 0.86),
                                      Offset(0.75, 0.84),
                                      Offset(1, 0.86),
                                    ],
                                    color: odorA,
                                    label: 'A / B · known',
                                  ),
                                  Series(
                                    points: const [
                                      Offset(0, 0.12),
                                      Offset(0.25, 0.45),
                                      Offset(0.5, 0.68),
                                      Offset(0.75, 0.80),
                                      Offset(1, 0.84),
                                    ],
                                    color: wtGrey,
                                    label: 'Wild type · new',
                                  ),
                                  Series(
                                    points: const [
                                      Offset(0, 0.10),
                                      Offset(0.25, 0.26),
                                      Offset(0.5, 0.40),
                                      Offset(0.75, 0.52),
                                      Offset(1, 0.62),
                                    ],
                                    color: appPurple,
                                    label: 'Knock-in · new',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 30),
                      Expanded(
                        flex: 5,
                        child: Opacity(
                          opacity: 0.12 + 0.88 * real,
                          child: const FigureImage('figure_1_c_to_h.png',
                              at: 0.0),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Bullets(
                  [
                    'Retrieval is intact — the prelearned line never moves',
                    'A healthy mouse learns the new pair inside one session',
                    'The knock-in mouse never gets there: 78.6% against '
                        '90.6% at T5',
                  ],
                  start: 0.8,
                  gap: 0.18,
                  style: tNote,
                ),
                const SizedBox(height: 10),
                Opacity(
                  opacity: stepIn(stage, 1),
                  child: const IdeaBand(
                    'the deficit is specific to forming new associations, '
                    'not to retrieving established ones.',
                    lead: 'Finding:',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

// ===========================================================================
// Figure 2.
// ===========================================================================

Slide generalization() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 2,
      stepDuration: const Duration(milliseconds: 1800),
      notes: 'The paths draw themselves. Two clicks.\n\n'
          'Opening: record LEC layer 2/3 while the mouse works. Each odour '
          'drives the population along its own path through activity '
          'space.\n\n'
          '1. In a healthy mouse, as the animal learns, the path for the '
          'new rewarded odour slides over and joins the path for the '
          'familiar rewarded one. The brain is saying: this new smell means '
          'the same thing as that old one. That is generalization, and it '
          'is what lets the animal act correctly on a cue it met ten '
          'minutes ago.\n'
          '2. In the knock-in mouse the two paths stay apart all session. '
          'The new cue never gets filed with the old one.\n\n'
          'Numbers: 479 cells from 5 WT mice, 846 from 5 APP-KI.',
      builder: (context) => SlideFrame(
        kicker: 'Rationale for Figure 2',
        title: 'Population coding: generalising a novel rewarded cue with a '
            'familiar one',
        source: 'Schematic of the population analysis in Fig. 2e–i.',
        child: StageBuilder(
          builder: (context, stage) {
            final healthy = ease(stepIn(stage, 1));
            final broken = ease(stepIn(stage, 2));
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Panel(
                    accentColor: broken > 0.5 ? abRed : good,
                    padding: const EdgeInsets.all(16),
                    child: Anim(
                      dur: 1.2,
                      fade: false,
                      builder: (context, t, _) => CustomPaint(
                        size: Size.infinite,
                        painter: CueSpace(
                          reveal: t,
                          together: healthy * (1 - broken),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 40),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Bullets(
                        [
                          'Each odour drives the population its own way',
                          'Healthy: the new rewarded cue moves in with the '
                              'familiar one — that is generalization',
                          'Knock-in: the two paths never meet',
                        ],
                        start: 0.3,
                        gap: 0.2,
                        style: tNote,
                      ),
                      const SizedBox(height: 16),
                      Opacity(
                        opacity: stepIn(stage, 2),
                        child: const IdeaBand(
                          'in APP-KI mice the novel rewarded cue is never '
                          'generalised with the familiar one.',
                          lead: 'Failure:',
                          color: abRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

Slide fig2cells() => _readSlide(
      kicker: 'Figure 2a–d',
      title: 'LEC layer 2/3 neurons pair the novel cue with the wrong '
          'outcome',
      source: 'Nakagawa et al. 2026, Fig. 2a–c · 64-electrode drives in '
          'LEC layer 2/3; 479 cells from 5 young WT and 846 from 5 young '
          'APP-KI mice',
      file: 'figure_2_a_b_c.png',
      aspect: 1981 / 670,
      color: abRed,
      band: 'the APP-KI cell is not quiet, it is indiscriminate — it fires '
          'more, and what it fires at means less.',
      bandLead: 'The point:',
      notes: 'Take this slowly; it is the hardest figure in the talk.\n\n'
          'WHAT THE TASK ASKS OF A NEURON. Two cues say lick — the familiar '
          'A and the new 1. Two say hold — the familiar B and the new 2. To '
          'build a usable memory the brain should file the new cue with the '
          'old cue that shares its outcome: 1 with A, 2 with B.\n\n'
          'HOW TO READ EACH COLUMN. One column is one neuron’s response to '
          'one cue. Top: a raster — every row is a trial, running from the '
          'start of the session at the top to the end at the bottom, and '
          'every tick is one spike. Bottom: the same spikes averaged, black '
          'for the first ten trials (T1, before the new cue is learned) and '
          'red for the last ten (T5, after). Asterisks mark firing '
          'significantly above baseline, P < 0.01.\n\n'
          'PANEL b, WILD TYPE. The cell starts tuned to the familiar reward '
          'cue A and ignores B. When the new reward cue 1 appears it is '
          'silent at first — flat black curve, no stars — and by the end of '
          'the session fires strongly to it. An A cell has become an A/1 '
          'cell. It has learned, through outcome, that the new smell '
          'belongs with the old one.\n\n'
          'PANEL c, APP KNOCK-IN. This cell starts tuned to the no-lick cue '
          'B. When the new reward cue 1 appears it fires heavily '
          'immediately — stars at T1 as well as T5, so no learning '
          'happened. A B/1 cell: a rewarded cue filed into the '
          'representation of a punished one.\n\n'
          'WHY IT MATTERS. Baseline firing is 3.7 Hz in APP-KI against 0.55 '
          'Hz in WT, and 34% of LEC cells respond during the task against '
          '16%. The pathology makes these neurons hyperexcitable and '
          'unselective, so a new experience is captured by whichever '
          'ensemble is easiest to fire rather than the one that matches its '
          'outcome.',
      cards: [
        (
          'How to read one column',
          [
            'One column = one neuron, one cue',
            'Raster: a row per trial, top to bottom; a tick per spike',
            'Curve: black = first 10 trials, red = last 10; ** = above '
                'baseline',
          ]
        ),
        (
          'Wild type: A → A/1 cell',
          [
            'Tuned to the familiar reward cue A, silent to B',
            'Silent to the new cue 1 at first, then fires to it by T5',
            'The new reward cue has been filed with the old one',
          ]
        ),
        (
          'APP-KI: a B/1 cell',
          [
            'Tuned to the no-lick cue B',
            'Fires to the new cue 1 from the first trials — no learning',
            'A rewarded cue merged into a punished representation',
          ]
        ),
      ],
    );

Slide fig2pca() => _panelSlide(
      kicker: 'Figure 2e,f',
      title: 'Odour-A and Odour-1 population trajectories fail to converge '
          'in APP-KI mice',
      source: 'Nakagawa et al. 2026, Fig. 2e,f · population trajectories and '
          'Euclidean distance, young WT and young APP-KI',
      file: 'figure_2_e_f.png',
      notes: 'This is the quantitative version of the animation two slides '
          'back.\n\n'
          'Top rows: the population firing of every recorded cell, one '
          'row per cell, at the start, middle and end of the session. '
          'Middle rows: the same activity reduced to two principal '
          'components, so each cue traces a path. Bottom rows: the '
          'Euclidean distance between pairs of cues at each moment — '
          'yellow far apart, blue close.\n\n'
          'Wild type: the Odour A and Odour 1 paths start apart at T1 and '
          'come together from T3 on. Knock-in: they stay apart the whole '
          'session.\n\n'
          'If asked: Fig. 2g puts a shuffle threshold on that distance, '
          'and the Similarity Index in Fig. 2h,i turns it into one number '
          'per timepoint.',
      points: [
        'Wild type: A and 1 converge from T3 onwards',
        'Knock-in: separate at T1, still separate at T5',
        'Bottom rows: Euclidean distance between pairs of cues — yellow is '
            'far apart, blue is close',
      ],
    );

// ===========================================================================
// Figure 3.
// ===========================================================================

Slide axonsSpared() => _readSlide(
      kicker: 'Figure 3',
      title: 'Dopamine axons in the LEC are structurally intact in APP-KI '
          'mice',
      source: 'Nakagawa et al. 2026, Fig. 3 · anti-TH and anti-Aβ staining; '
          'TH+ fibre density in the LEC, n = 8 young and 6 old per strain',
      file: 'figure_3.png',
      aspect: 1647 / 1134,
      color: good,
      band: 'the wiring survives, so whatever is wrong is about what gets '
          'sent down it.',
      bandLead: 'The point:',
      notes: 'This is the control that makes everything after it '
          'interesting.\n\n'
          'WHERE THE DOPAMINE COMES FROM. Two midbrain nuclei: the ventral '
          'tegmental area (VTA) and the substantia nigra pars compacta '
          '(SNc). Their cells make dopamine and send axons up to the LEC. '
          'The SNc is the nucleus that dies in Parkinson’s disease.\n\n'
          'HOW THE STAINING WORKS. Tyrosine hydroxylase (TH) is the enzyme '
          'that makes dopamine, so an anti-TH stain marks dopamine neurons '
          'and their axons — green here. Anti-Aβ marks amyloid plaques — '
          'red. Where the two overlap, a plaque is sitting on a dopamine '
          'cell.\n\n'
          'PANEL a: plaques do sit on dopamine cell bodies in the VTA and '
          'SNc. Panel b quantifies that, and the VTA-against-SNc '
          'comparison is worth making for two reasons. It shows amyloid '
          'reaches the source of the LEC’s dopamine at all, rather than '
          'only the cortex. And the heavier burden falls on the SNc, which '
          'is the nucleus whose dopamine neurons are already known to be '
          'the vulnerable ones — it is the nucleus that dies in '
          'Parkinson’s. So the input is under attack at its most fragile '
          'end (P = 1.4 × 10⁻³).\n\n'
          'PANEL d IS THE ONE THAT MATTERS. Each bar is the density of TH+ '
          'fibres in the LEC — how much dopamine axon is physically present '
          '— for wild type and APP-KI, young and old. Every dot is one '
          'animal. No comparison is significant; every P value shown is '
          'above 0.05. The axons are still there.\n\n'
          'So the terminals exist, which is also what makes the rescue '
          'experiments possible later: there is still something to '
          'stimulate.',
      cards: [
        (
          'How to read the stains',
          [
            'Green = TH, the enzyme that makes dopamine: marks dopamine '
                'cells and axons',
            'Red = Aβ plaques; overlap = a plaque on a dopamine cell',
            'VTA and SNc: the midbrain nuclei that supply the LEC',
          ]
        ),
        (
          'Plaques reach the dopamine cells',
          [
            'Panel a: plaques overlap TH+ cell bodies in both nuclei',
            'Panel b: the burden is heavier in the SNc — the nucleus '
                'already known to be the fragile one',
            'So the source of the input is under attack',
          ]
        ),
        (
          'But the axons are not lost',
          [
            'Panel d: TH+ fibre density in the LEC, a dot per animal',
            'WT against APP-KI, young and old: no difference, all P > 0.05',
            'This is a signalling failure, not a wiring failure',
          ]
        ),
      ],
    );

// ===========================================================================
// Figure 4.
// ===========================================================================

Slide dopamine() => Slide(
      duration: const Duration(milliseconds: 3000),
      steps: 1,
      stepDuration: const Duration(milliseconds: 1800),
      notes: 'The four traces draw themselves. One click hands the whole '
          'width over to the figure.\n\n'
          'WHAT IS BEING MEASURED. Fibre photometry. A calcium indicator, '
          'GCaMP, is expressed only in dopamine neurons — the virus is '
          'Cre-dependent and the mice carry Cre under the dopamine '
          'transporter, so nothing else lights up. It is injected into the '
          'VTA or the SNc, and an optic fibre sits over the LEC. The signal '
          'is therefore dopamine axon activity arriving in the LEC, trial '
          'by trial, in an awake working mouse.\n\n'
          'HOW TO READ IT. ΔF/F means change in fluorescence against each '
          'animal’s own baseline, z-scored. Four columns, one per cue: A, '
          'B, 1, 2. The rows split sessions the mouse got right from '
          'sessions it got wrong. Time runs from one second before the cue '
          'to several seconds after.\n\n'
          'THE RESULT. In a healthy mouse dopamine arrives for the '
          'familiar rewarded cue A, and also for the brand-new rewarded cue '
          '1, from the very first trials. That release is the signal that '
          'lets the cell learn. In APP-KI mice the response to A is intact '
          'while the response to 1 is absent at T1, emerges only late, and '
          'in error sessions never appears at all. The deficit is '
          'significant at T1 for Odour 1, P = 4.2 × 10⁻³.\n\n'
          'The specificity is the whole point: dopamine has not gone. It '
          'stops arriving for exactly the cue the animal needs to learn '
          'about.',
      builder: (context) => SlideFrame(
        kicker: 'Figure 4',
        title: 'LEC dopamine release for novel rewarded cues is lost in '
            'APP-KI mice',
        accentColor: dopamineGreen,
        source: 'Fibre photometry of LEC dopamine axons · Nakagawa et al. '
            '2026, Fig. 4a–f · n = 10 and 8 hemispheres',
        child: StageBuilder(
          builder: (context, stage) {
            final real = ease(stepIn(stage, 1));
            Widget trace(String label, Color c, double amp, double at) =>
                Expanded(
                  child: Anim(
                    at: at,
                    dur: 0.9,
                    fade: false,
                    builder: (context, t, _) => CustomPaint(
                      size: Size.infinite,
                      painter: DopaTrace(
                        label: label,
                        color: c,
                        amplitude: amp,
                        grow: t,
                      ),
                    ),
                  ),
                );
            return Stack(
              children: [
                // The idea, drawn, while the slide is still being set up.
                if (real < 0.995)
                  Opacity(
                    opacity: 1 - real,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Panel(
                            accentColor: dopamineGreen,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                trace('Wild type · Odour A', odorA, 1.0, 0.1),
                                trace('Wild type · Odour 1', odor1, 1.1, 0.6),
                                trace('Knock-in · Odour A', odorA, 0.95, 1.2),
                                trace('Knock-in · Odour 1', odor1, 0.12, 1.7),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 34),
                        const Expanded(
                          flex: 5,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ListPanel(
                                title: 'What is being measured',
                                items: [
                                  'A calcium sensor expressed only in '
                                      'dopamine neurons of the VTA and SNc',
                                  'An optic fibre over the LEC reads their '
                                      'axons releasing there, trial by trial',
                                  'So the trace is dopamine arriving in the '
                                      'LEC in an awake, working mouse',
                                ],
                                color: dopamineGreen,
                                at: 0.3,
                              ),
                              SizedBox(height: 20),
                              ListPanel(
                                title: 'What to expect',
                                items: [
                                  'Healthy: a clean release for the familiar '
                                      'rewarded cue A, and for the new '
                                      'rewarded cue 1 from the first trials',
                                  'APP-KI: A is intact, 1 is missing',
                                ],
                                color: abRed,
                                at: 1.2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                // Then the published panels, across the whole slide.
                if (real > 0.005)
                  Opacity(
                    opacity: real,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Expanded(
                          flex: 13,
                          child: FigureImage(_fig4File, at: 0.0),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 7,
                          child: _fitted([
                              _Card(
                                'How to read it',
                                const [
                                  'ΔF/F: change in fluorescence against the '
                                      'animal’s own baseline',
                                  'Four columns, one per cue: A, B, 1, 2',
                                  'Rows split correct sessions from error '
                                      'sessions',
                                ],
                                muted,
                                at: 0.1,
                              ),
                              const SizedBox(height: 14),
                              _Card(
                                'Wild type',
                                const [
                                  'Dopamine arrives for the familiar '
                                      'rewarded cue A',
                                  'And for the new rewarded cue 1, from the '
                                      'first trials',
                                ],
                                good,
                                at: 0.25,
                              ),
                              const SizedBox(height: 14),
                              _Card(
                                'APP knock-in',
                                const [
                                  'The response to A is intact',
                                  'The response to 1 is absent at T1 and '
                                      'emerges only late',
                                  'In error sessions it never appears; '
                                      'P = 4.2 × 10⁻³ at T1',
                                ],
                                abRed,
                                at: 0.4,
                              ),
                          ]),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );

// ===========================================================================
// Figures 5 and 6 — put the dopamine back.
// ===========================================================================

Slide rescueOpto() => _readSlide(
      kicker: 'Figure 5',
      title: 'Optogenetic stimulation of LEC dopamine fibres on Odour-1 '
          'trials rescues learning',
      source: 'Nakagawa et al. 2026, Fig. 5 · ChR2 in VTA/SNc dopamine '
          'neurons, optic fibres over the LEC, n = 11 young APP-KI mice',
      file: 'figure_5.png',
      aspect: 1638 / 1165,
      color: laserBlue,
      band: 'the machinery works the moment the missing signal is '
          'supplied.',
      bandLead: 'The point:',
      notes: 'Context first, or the figure is just bar charts.\n\n'
          'THE LOGIC. Fig. 4 showed one signal missing: dopamine release in '
          'the LEC on trials with the new rewarded cue. If that absence is '
          'what causes the memory failure, then supplying it artificially, '
          'on exactly those trials, should restore learning. If the deficit '
          'were cell damage, it should not.\n\n'
          'HOW IT IS DONE. Channelrhodopsin-2 is a light-gated ion channel '
          'from algae: a neuron expressing it fires when blue light hits '
          'it. A Cre-dependent virus puts ChR2 into dopamine neurons only, '
          'injected into the VTA and SNc, and it travels down their axons '
          'to the LEC. Optic fibres implanted over the LEC then fire those '
          'terminals on command. Crucially, the laser comes on only during '
          'Odour-1 trials — the trials where the signal was missing.\n\n'
          'THE RESULT. Panel b: the same animal, control sessions on the '
          'left and stimulation sessions on the right. The red trace is '
          'performance on the novel pair; under stimulation it climbs '
          'through the 80% criterion. Panel c: 78% to 95% correct at T5, '
          'P = 0.024. Panel d: the share of sessions the mouse actually '
          'learned in goes from 50% to 87%, P = 0.019.\n\n'
          'THE CONTROL THAT MATTERS. Stimulating on every odour instead of '
          'only Odour 1 does nothing (Supplementary Fig. 9). So it is not '
          'that more dopamine is better; the dopamine has to arrive on the '
          'right trial.',
      cards: [
        (
          'How the experiment works',
          [
            'ChR2, a light-gated channel, in VTA and SNc dopamine neurons '
                'only',
            'It travels down their axons; fibres over the LEC fire the '
                'terminals',
            'Laser on Odour-1 trials only — where the signal was missing',
          ]
        ),
        (
          'What the panels show',
          [
            'b: same mice, control against stimulation; red is the novel '
                'pair',
            'c: correct trials at T5, 78% to 95%, P = 0.024',
            'd: sessions actually learned in, 50% to 87%, P = 0.019',
          ]
        ),
        (
          'Why it is convincing',
          [
            'Supplying the one missing signal restores the behaviour',
            'Stimulating on every odour instead does nothing',
            'So the timing is the treatment, not the amount',
          ]
        ),
      ],
    );

Slide rescueLdopa() => _panelSlide(
      kicker: 'Figure 6a–d',
      title: 'Systemic L-DOPA restores associative memory formation',
      source: 'Nakagawa et al. 2026, Fig. 6a–d · L-DOPA versus saline in '
          'young APP-KI mice, n = 9 and 8',
      file: 'figure_6_a_b_c_d.png',
      color: ldopaGreen,
      notes: 'Same question, but with a drug a person could actually take: '
          'L-DOPA, injected systemically. The Parkinson’s drug.\n\n'
          'Memory formation comes back to wild-type level — 67% to 83% '
          'correct, and correct sessions from 33% to 79%. It works in PS19 '
          'mice too, which are a tau model rather than an amyloid one: '
          'different pathology, same rescue.\n\n'
          'Be careful with the claim. This is mice, one task, and memory '
          'formation only. It is not a treatment for Alzheimer’s.',
      points: [
        'L-DOPA, injected systemically',
        '67% to 83% correct; correct sessions from 33% to 79%',
        'Works in a tau model too — different pathology, same rescue',
      ],
    );

Slide rescueEncoding() => _panelSlide(
      kicker: 'Figure 6e–i',
      title: 'L-DOPA also restores the population code in LEC layer 2/3',
      source: 'Nakagawa et al. 2026, Fig. 6e,f · LEC population trajectories '
          'under saline and under L-DOPA, n = 132 and 144 cells',
      file: 'figure_6_e_f.png',
      color: ldopaGreen,
      notes: 'This closes the loop.\n\n'
          'Record the LEC again. Under saline the trajectories for Odour A '
          'and Odour 1 are still apart. Under L-DOPA they come together, '
          'and the Similarity Index goes positive from the seventh trial '
          'onwards.\n\n'
          'So the drug does not just move the animal’s behaviour. It '
          'restores the code in the cells. That is the strongest evidence '
          'in the paper that dopamine is the thing that was broken.',
      points: [
        'Saline: Odour A and Odour 1 are still apart',
        'L-DOPA: they converge again, from the seventh trial on',
        'The drug restores the code, not only the behaviour',
      ],
    );

// ===========================================================================
// Close.
// ===========================================================================

Slide theChain() => Slide(
      duration: const Duration(milliseconds: 3000),
      steps: 1,
      stepDuration: const Duration(milliseconds: 1500),
      notes: 'The chain builds itself, left to right. One click for the '
          'last line.\n\n'
          'Walk it: amyloid lands on the dopamine neurons of the VTA and '
          'SNc. Their axons survive, but they stop releasing in the LEC for '
          'novel rewarded cues. Without that signal, LEC layer 2/3 cells '
          'cannot bind the new cue to the familiar one. And so the animal '
          'cannot form the association — while everything it already knew '
          'stays intact.\n\n'
          '1. Then say the last line slowly.',
      builder: (context) => SlideFrame(
        kicker: 'Synthesis',
        title: 'Proposed mechanism, from amyloid to the memory deficit',
        source: 'Summary of Nakagawa et al. 2026, Figs. 1–6',
        child: StageBuilder(
          builder: (context, stage) => Column(
            children: [
              Expanded(
                child: Anim(
                  at: 0.2,
                  dur: 2.2,
                  fade: false,
                  builder: (context, t, _) => Chain(
                    shown: t * 4,
                    links: const [
                      ('Aβ lands on the dopamine\nneurons of the VTA and SNc',
                          abRed),
                      ('Their axons survive, but stop\nreleasing in the LEC '
                          'for novel\nrewarded cues', appPurple),
                      ('LEC layer 2/3 cannot bind the\nnew cue to the '
                          'familiar one', cCA3),
                      ('No new association forms —\nold ones are untouched',
                          cSub),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Opacity(
                opacity: stepIn(stage, 1),
                child: const IdeaBand(
                  'restoring dopamine, optogenetically or pharmacologically, '
                  'reverses the deficit.',
                  lead: 'And:',
                  color: dopamineGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );

class _Takeaway extends StatelessWidget {
  const _Takeaway(this.number, this.head, this.detail);

  final String number;
  final String head;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(number, style: tH1.copyWith(height: 1.0)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(head, style: tLead.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(detail, style: tBody.copyWith(color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Slide takeaways() => Slide(
      duration: const Duration(seconds: 3),
      notes: 'The long-standing question — why the entorhinal cortex goes '
          'first — now has a circuit-level answer: it is the one station in '
          'this memory circuit that depends on a dopamine input, and '
          'dopamine neurons are the fragile ones.\n\n'
          'Two things to leave them with. Nobody has measured dopamine in '
          'the entorhinal cortex of a human Alzheimer’s brain, which is the '
          'obvious next study. And L-DOPA is already on the shelf — but say '
          'plainly that this is mice, one task, and formation only.',
      builder: (context) => const SlideFrame(
        kicker: 'Conclusions',
        title: 'LEC vulnerability in Alzheimer’s disease reflects its '
            'dopaminergic input',
        source: 'Nakagawa et al., Nat Neurosci 29, 1386–1396 (2026) · '
            'Discussion',
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Anim(
              at: 0.3,
              from: Offset(-40, 0),
              child: _Takeaway(
                '1',
                'Making memories fails; having them does not',
                'APP knock-in mice retrieve prelearned odour associations '
                    'normally but cannot form new ones, from four months.',
              ),
            ),
            Anim(
              at: 0.8,
              from: Offset(-40, 0),
              child: _Takeaway(
                '2',
                'The dopamine input to the LEC is what breaks',
                'Axons are spared, but release for novel rewarded cues is '
                    'lost — and with it the generalizing code in LEC layer '
                    '2/3.',
              ),
            ),
            Anim(
              at: 1.3,
              from: Offset(-40, 0),
              child: _Takeaway(
                '3',
                'Putting the dopamine back restores both',
                'Optogenetic stimulation on Odour-1 trials, or systemic '
                    'L-DOPA, recovers the behaviour and the population '
                    'code. In mice, in one task.',
              ),
            ),
          ],
        ),
      ),
    );

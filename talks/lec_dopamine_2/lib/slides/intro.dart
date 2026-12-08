import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/frame.dart';
import '../widgets/stage.dart';

// ---------------------------------------------------------------------------
// Why the study exists: five slides that take an audience from "what is
// Alzheimer's doing to this mouse" to the question the paper asks.
//
// The picture is the paper's own annotated section, so the subfield labels,
// the projections and the entorhinal layers are already drawn on it. Nothing
// here redraws them. The camera moves, and the slide dims and talks over
// what is already there.
// ---------------------------------------------------------------------------

/// width / height of circuit_plate.png (800 x 1014).
const _section = 800 / 1014;

/// The entorhinal corner of the section — where the layer box is drawn.
const _lec = Offset(0.82, 0.78);

// ===========================================================================
// Title.
// ===========================================================================

Slide title() => Slide(
      duration: const Duration(seconds: 4),
      notes: 'Read the title, name the journal, move on — thirty seconds. '
          'The section on the left is where the whole talk takes place; you '
          'come back to it three more times.',
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(84, 56, 84, 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Anim(
              child: Text(
                'NATURE NEUROSCIENCE 29, 1386–1396 (2026)',
                textAlign: TextAlign.center,
                style: tKicker,
              ),
            ),
            const SizedBox(height: 10),
            const Anim(
              at: 0.1,
              dur: 1.0,
              from: Offset(0, 28),
              child: Text(
                'Early dopamine disruption in the entorhinal cortex '
                'of a knock-in model of Alzheimer’s disease',
                textAlign: TextAlign.center,
                style: tH1,
              ),
            ),
            const SizedBox(height: 18),
            Anim(
              at: 0.2,
              dur: 1.0,
              builder: (context, t, _) => Center(
                child: FractionallySizedBox(
                  widthFactor: t,
                  child: Container(height: 4, color: accent),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Anim(
              at: 0.9,
              child: Text(
                'Nakagawa, Vo, Sanchez-Bellot & Igarashi   ·   '
                'University of California, Irvine',
                textAlign: TextAlign.center,
                style: tNote,
              ),
            ),
            const SizedBox(height: 26),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Anim(
                      at: 0.5,
                      dur: 1.2,
                      scale: 0.95,
                      child: const Plate(
                        asset: 'images/circuit_plate.png',
                        aspect: _section,
                      ),
                    ),
                  ),
                  const SizedBox(width: 56),
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Anim(
                          at: 1.0,
                          from: Offset(0, 20),
                          child: Callout(
                            'Alzheimer’s does not start everywhere at once. '
                            'One small region stops working before any '
                            'other: the entorhinal cortex, the doorway into '
                            'the brain’s memory system.',
                            lead: 'What happens:',
                            style: tNote,
                          ),
                        ),
                        SizedBox(height: 20),
                        Anim(
                          at: 1.5,
                          from: Offset(0, 20),
                          child: Callout(
                            'Why that region, and not any of the others?',
                            lead: 'The question:',
                            color: abRed,
                            style: tNote,
                          ),
                        ),
                        SizedBox(height: 20),
                        Anim(
                          at: 2.0,
                          from: Offset(0, 20),
                          child: Callout(
                            'Because it is the only part of the memory '
                            'circuit that runs on dopamine — and dopamine '
                            'cells are the first to go. Put the dopamine '
                            'back, and the memories form again.',
                            lead: 'This paper:',
                            color: dopamineGreen,
                            style: tNote,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

// ===========================================================================
// The phenomenon.
// ===========================================================================

Slide twoMice() => Slide(
      duration: const Duration(milliseconds: 1200),
      steps: 4,
      stepDuration: const Duration(milliseconds: 1700),
      notes: 'Four clicks, and almost nothing to read. Narrate it.\n\n'
          '1. Amyloid floods the knock-in brain. Already by two months.\n'
          '2. Ask both animals to recall something they learned days ago. '
          'Both are fine — say that out loud. The disease has not taken '
          'their old memories away.\n'
          '3. Now ask them to learn something new, today.\n'
          '4. Only the healthy one can.\n\n'
          'That asymmetry is the whole paper. Everything after this asks '
          'why.',
      builder: (context) => SlideFrame(
        kicker: 'The model and the phenotype',
        title: 'APP knock-in mice retain old memories but cannot form '
            'new ones',
        source: 'Section after Nakagawa et al. 2026. The amyloid overlay '
            'illustrates the reported plaque load in the App knock-in line.',
        child: StageBuilder(
          builder: (context, stage) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Animal(
                  name: 'Wild type',
                  color: wtGrey,
                  amyloid: 0,
                  oldMemory: stepIn(stage, 2),
                  newMemory: stepIn(stage, 4),
                  newFails: false,
                  asking: stepIn(stage, 3) > 0.4,
                ),
              ),
              const SizedBox(width: 44),
              Expanded(
                child: _Animal(
                  name: 'APP knock-in',
                  color: appPurple,
                  amyloid: ease(stepIn(stage, 1)),
                  oldMemory: stepIn(stage, 2),
                  newMemory: 0,
                  newFails: stepIn(stage, 4) > 0.4,
                  asking: stepIn(stage, 3) > 0.4,
                ),
              ),
            ],
          ),
              ),
              const SizedBox(height: 16),
              const Anim(
                at: 0.2,
                from: Offset(0, 16),
                child: Callout(
                  'the mouse’s own amyloid precursor protein gene carries '
                  'humanised mutations, so amyloid-β builds up gradually '
                  'with age instead of being overexpressed. Controls are '
                  'wild-type littermates of the same background.',
                  lead: 'APP knock-in (APP-KI, APPNL-G-F):',
                  style: tSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );

class _Animal extends StatelessWidget {
  const _Animal({
    required this.name,
    required this.color,
    required this.amyloid,
    required this.oldMemory,
    required this.newMemory,
    required this.newFails,
    required this.asking,
  });

  final String name;
  final Color color;
  final double amyloid;
  final double oldMemory;
  final double newMemory;
  final bool newFails;
  final bool asking;

  @override
  Widget build(BuildContext context) {
    // The three plaque overlays come in one after another, so the load
    // builds rather than popping on. Each one is fully in before the next
    // starts, which means at most one layer is ever part-transparent: a
    // layer at opacity 1 paints straight through, while a part-transparent
    // one costs the browser a whole offscreen buffer the size of the
    // picture. Three of those animating at once is what made this stutter.
    final pos = (amyloid * 3).clamp(0.0, 3.0);
    double load(int i) => (pos - i).clamp(0.0, 1.0);
    return Panel(
      accentColor: color,
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name,
              textAlign: TextAlign.center,
              style:
                  tBody.copyWith(fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 12),
          Expanded(
            child: RepaintBoundary(
              child: Plate(
                asset: 'images/circuit_plate.png',
                aspect: _section,
                layers: [
                  PlateLayer('images/plaques_1.png', opacity: load(0)),
                  PlateLayer('images/plaques_2.png', opacity: load(1)),
                  PlateLayer('images/plaques_3.png', opacity: load(2)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 152,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _Slot(
                  label: 'A',
                  caption: 'Learned days ago',
                  color: odorA,
                  fill: oldMemory,
                  verdict: true,
                ),
                _Slot(
                  label: '1',
                  caption: asking ? 'Learned today' : 'Something new',
                  color: odor1,
                  fill: newMemory,
                  failed: newFails,
                  waiting: asking && newMemory < 0.1 && !newFails,
                  // The new association either forms or it does not, so this
                  // slot answers with a tick or a cross rather than the cue.
                  verdict: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A memory, as a slot that either fills with its cue or stays empty.
///
/// With [verdict] set it answers instead of filling: a tick when the memory
/// formed, a cross when it did not.
class _Slot extends StatelessWidget {
  const _Slot({
    required this.label,
    required this.caption,
    required this.color,
    required this.fill,
    this.failed = false,
    this.waiting = false,
    this.verdict = false,
  });

  final String label;
  final String caption;
  final Color color;
  final double fill;
  final bool failed;
  final bool waiting;
  final bool verdict;

  @override
  Widget build(BuildContext context) {
    final shown = failed ? 0.0 : ease(fill);
    final edge = failed ? abRed : (verdict && shown > 0.5 ? good : color);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: failed
                        ? abRed
                        : fade(waiting ? ink : edge, 0.3 + 0.7 * shown),
                    width: 3,
                  ),
                ),
              ),
              if (verdict)
                Opacity(
                  opacity: shown,
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * shown,
                    child:
                        const Icon(Icons.check_rounded, size: 70, color: good),
                  ),
                )
              else
                Opacity(
                  opacity: shown,
                  child: Transform.scale(
                    scale: 0.55 + 0.45 * shown,
                    child: Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      color: color,
                      child: Text(label, style: tPin.copyWith(fontSize: 30)),
                    ),
                  ),
                ),
              if (failed)
                const Icon(Icons.close_rounded, size: 64, color: abRed),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          caption,
          style: tSmall.copyWith(
              color: failed ? abRed : (shown > 0.5 ? ink : muted)),
        ),
      ],
    );
  }
}

// ===========================================================================
// Where it starts.
// ===========================================================================

Slide lecLayers() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1600),
      notes: 'Three clicks. The camera pushes into the corner of the section '
          'they have already seen twice — same picture, closer. The layers '
          'are the ones drawn on the figure, I at the surface out to VI.\n\n'
          '1. The lateral entorhinal cortex and its six layers. Layer II '
          'holds the fan cells, and those are the cells that send the '
          'perforant path out to the hippocampus.\n'
          '2. In Alzheimer’s, layer II is the first thing to go — earlier '
          'than the hippocampus, earlier than the layers either side of it. '
          'Decades-old post-mortem histology.\n'
          '3. Only later does it spread.\n\n'
          'Leave the question hanging: why these cells?',
      builder: (context) => SlideFrame(
        kicker: 'Anatomical background',
        title: 'Entorhinal cortex layer II degenerates before the '
            'hippocampus',
        accentColor: abRed,
        source: 'Section and layer scheme after Nakagawa et al. 2026. The '
            'order of cell loss is the long-established post-mortem finding '
            '(refs 3, 6, 7).',
        child: StageBuilder(
          builder: (context, stage) {
            final zoom = ease(stepIn(stage, 1));
            final loss = ease(stepIn(stage, 2));
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Plate(
                    asset: 'images/circuit_plate.png',
                    aspect: _section,
                    zoom: 1 + 1.1 * zoom,
                    focus: _lec,
                    clip: true,
                    veil: Veil(at: _lec, radius: 0.32, strength: 0.72 * zoom),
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
                          'Six layers; layer II is the one that projects to '
                              'the hippocampus',
                          'Its fan cells are the earliest casualties in '
                              'post-mortem Alzheimer’s brains',
                          'Earlier than the hippocampus, and earlier than '
                              'the layers either side',
                        ],
                        start: 0.3,
                        gap: 0.2,
                        style: tNote,
                        color: abRed,
                      ),
                      const SizedBox(height: 10),
                      Opacity(
                        opacity: stepIn(stage, 2),
                        child: Readout(
                          value: 60,
                          prefix: '−',
                          caption: 'Layer II, first',
                          t: loss,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Opacity(
                        opacity: stepIn(stage, 3),
                        child: const IdeaBand(
                          'why are layer II neurons selectively vulnerable?',
                          lead: 'Open question:',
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

// ===========================================================================
// The circuit.
// ===========================================================================

Slide theCircuit() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 2,
      stepDuration: const Duration(milliseconds: 1700),
      notes: 'Two clicks. Everything on this picture is the paper’s own '
          'figure — walk them round it.\n\n'
          'Layer II of the entorhinal cortex sends the perforant path to '
          'the dentate gyrus and CA3; the deeper layers reach CA1, and the '
          'loop closes back through the subiculum. This is the only way '
          'into the hippocampus.\n\n'
          '1. Push in on the entorhinal end: in early-stage patients this '
          'is what goes quiet first, before the hippocampus shows '
          'anything.\n'
          '2. So the whole chain depends on the one station that fails '
          'first. Why that one?',
      builder: (context) => SlideFrame(
        kicker: 'Anatomical background',
        title: 'The entorhinal–hippocampal circuit: layer II is the sole '
            'input pathway',
        source: 'Nakagawa et al. 2026 · the order of functional loss follows '
            'the reported fMRI result in early-stage patients (ref 8).',
        child: StageBuilder(
          builder: (context, stage) {
            final quiet = ease(stepIn(stage, 1));
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Anim(
                    at: 0.1,
                    dur: 1.0,
                    scale: 0.97,
                    child: Plate(
                      asset: 'images/circuit_plate.png',
                      aspect: _section,
                      veil:
                          Veil(at: _lec, radius: 0.30, strength: 0.70 * quiet),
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
                          'Layer II feeds the dentate gyrus and CA3; the '
                              'deeper layers reach CA1',
                          'The loop closes back through the subiculum',
                          'In early-stage patients the entorhinal end goes '
                              'quiet first',
                        ],
                        start: 0.4,
                        gap: 0.2,
                        style: tNote,
                      ),
                      const SizedBox(height: 10),
                      Opacity(
                        opacity: stepIn(stage, 1),
                        child: Readout(
                          value: 92,
                          prefix: '−',
                          caption: 'Entorhinal activity, first',
                          t: quiet,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Opacity(
                        opacity: stepIn(stage, 2),
                        child: const IdeaBand(
                          'the entorhinal cortex is both the only input to '
                          'the circuit and the first site of failure.',
                          lead: 'Note:',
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
// The idea.
// ===========================================================================

Slide theClue() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1800),
      notes: 'Three clicks. This is the hinge of the talk — how they got '
          'the idea.\n\n'
          '1. Down to a single cell: a fan cell in LEC layer 2a, one of the '
          'cells that sends the perforant path to the hippocampus. From the '
          'authors’ own earlier work, in healthy mice: a new smell that '
          'predicts reward lands on these cells.\n'
          '2. But the cell only takes the cue on board if dopamine arrives '
          'with it, from the VTA and the SNc. That is the input the LEC '
          'gets and almost nothing else in this circuit does.\n'
          '3. And dopamine neurons run hot — high metabolic demand, heavy '
          'oxidative load, the classic casualties of ageing. Put the two '
          'together and you have the question the paper sets out to '
          'answer.\n\n'
          'Worth saying: these are precisely the cells the histology said '
          'die first.',
      builder: (context) => SlideFrame(
        kicker: 'Rationale',
        title: 'LEC layer 2a fan cells need dopamine to encode a new '
            'reward cue',
        accentColor: dopamineGreen,
        source: 'Section after Nakagawa et al. 2026; the cell is a '
            'schematic. Findings from the authors’ earlier work (ref 16) '
            'and refs 17–19.',
        child: StageBuilder(
          builder: (context, stage) {
            final grow = ease((stepIn(stage, 1) * 1.8).clamp(0.0, 1.0));
            final odor =
                ease(((stepIn(stage, 1) - 0.4) / 0.6).clamp(0.0, 1.0));
            final dop = ease(stepIn(stage, 2));
            final frail = stepIn(stage, 3) > 0.5;
            return Column(
              children: [
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Plate(
                          asset: 'images/circuit_plate.png',
                          aspect: _section,
                          zoom: 1 + 0.55 * grow,
                          focus: _lec,
                          clip: true,
                          veil: Veil(
                              at: _lec, radius: 0.28, strength: 0.62 * grow),
                        ),
                      ),
                      const SizedBox(width: 26),
                      Expanded(
                        flex: 4,
                        child: Panel(
                          accentColor: dopamineGreen,
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'One fan cell in LEC layer 2a',
                                textAlign: TextAlign.center,
                                style: tSmall.copyWith(
                                    color: ink,
                                    fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: 6),
                              Expanded(
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: FanCell(
                                    grow: grow,
                                    odor: odor,
                                    dopamine: dop,
                                    response: dop,
                                    dopamineFails: frail,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 26),
                      const Expanded(
                        flex: 3,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Bullets(
                              [
                                'A new rewarded smell lands on LEC layer 2a '
                                    'fan cells',
                                'It only keeps it if dopamine arrives at '
                                    'the same moment, from the ventral '
                                    'tegmental area (VTA) and the '
                                    'substantia nigra pars compacta (SNc)',
                                'Those are the midbrain’s two dopamine '
                                    'nuclei; the SNc is the one that dies '
                                    'in Parkinson’s disease',
                                'Dopamine neurons run hot — high metabolic '
                                    'demand, heavy oxidative load — and age '
                                    'badly',
                              ],
                              start: 0.25,
                              gap: 0.18,
                              style: tSmall,
                              color: dopamineGreen,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Opacity(
                  opacity: stepIn(stage, 3),
                  child: const IdeaBand(
                    'LEC vulnerability arises from its dependence on a '
                    'dopaminergic input that nothing else in the circuit '
                    'receives.',
                    lead: 'Hypothesis:',
                    color: dopamineGreen,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

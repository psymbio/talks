import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/frame.dart';
import '../widgets/physics.dart';

// ---------------------------------------------------------------------------
// Act 4 — what the thing actually is.
// ---------------------------------------------------------------------------

class _Block {
  const _Block(this.name, this.detail, this.color, this.wave);

  final String name;
  final String detail;
  final Color color;
  final WaveKind wave;
}

const _chain = [
  _Block('Coil', 'sends a steady magnetic tone into the head', drive,
      WaveKind.carrierTone),
  _Block('Particles', 'neurons nearby change how they answer it', particle,
      WaveKind.modulated),
  _Block('Sensors', 'hear the answer plus everything else in the room', risk,
      WaveKind.noisy),
  _Block('Subtract', 'cancel the tone we sent and the ambient noise', signal,
      WaveKind.modulated),
  _Block('Decode', 'keep only what varied, bring it back to brain speed',
      recovered, WaveKind.clean),
  _Block('Signal', 'activity from a chosen structure, no implant',
      recovered, WaveKind.clean),
];

Slide chain() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 5,
      stepDuration: const Duration(milliseconds: 1000),
      builder: (context) => SlideFrame(
        kicker: 'The system',
        title: 'Six boxes, end to end',
        child: StageBuilder(
          builder: (context, stage) => Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, block) in _chain.indexed) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Center(
                            child: Opacity(
                              opacity: stepIn(stage, i),
                              child: Text('→',
                                  style: tMono.copyWith(fontSize: 26)),
                            ),
                          ),
                        ),
                      Expanded(
                        child: Opacity(
                          opacity: 0.16 + 0.84 * stepIn(stage, i),
                          child: Panel(
                            accentColor: block.color,
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(block.name.toUpperCase(),
                                    style: tKicker.copyWith(
                                        color: block.color, fontSize: 18)),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 92,
                                  child:
                                      Text(block.detail, style: tMono),
                                ),
                                SizedBox(
                                  height: 100,
                                  child: WaveTile(
                                    label: '',
                                    kind: block.wave,
                                    color: block.color,
                                    reveal: stepIn(stage, i),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Opacity(
                opacity: (stage - 4.3).clamp(0.0, 1.0),
                child: const Callout(
                  'nothing in this chain is implanted, and every box except '
                  'the second is standard laboratory equipment today.',
                  lead: 'Worth saying out loud',
                ),
              ),
            ],
          ),
        ),
      ),
    );

Slide theSiren() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'The hard part',
        title: 'Hearing a whisper while standing next to the siren',
        accentColor: risk,
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'The difficulty',
                      color: risk,
                      at: 0.25,
                      items: [
                        'The tone we send is overwhelmingly stronger than '
                            'the answer we are listening for',
                        'A sensitive magnetic sensor can be blinded by it '
                            'entirely',
                        'This, not the particle, is the main engineering '
                            'risk',
                      ],
                    ),
                  ),
                  SizedBox(width: 22),
                  Expanded(
                    child: ListPanel(
                      title: 'Four ways to deal with it',
                      color: recovered,
                      at: 0.45,
                      items: [
                        'Cancel the tone right at each sensor with an '
                            'opposing coil',
                        'Use sensor pairs, so anything hitting both equally '
                            'subtracts away',
                        'Keep reference sensors away from the head to '
                            'measure the room',
                        'Listen only at the frequency we expect',
                      ],
                    ),
                  ),
                  SizedBox(width: 22),
                  Expanded(
                    child: ListPanel(
                      title: 'Somebody already does this',
                      color: drive,
                      at: 0.65,
                      items: [
                        'Magnetic particle imaging scanners drive a strong '
                            'tone and read a far weaker particle response',
                        'Every radar sees its own transmitter and copes',
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Anim(
              step: 1,
              from: Offset(0, 16),
              child: Callout(
                'the same tone that makes the signal detectable is the thing '
                'that threatens to drown it. We are buying sensitivity with '
                'a problem we know how to engineer.',
                lead: 'The honest framing',
                color: risk,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: Callout(
                'expect this question first from anyone who knows the field. '
                'We treat it as the core engineering task, not a detail.',
                lead: 'In the room',
              ),
            ),
          ],
        ),
      ),
    );

Slide delivery() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1300),
      builder: (context) => SlideFrame(
        kicker: 'The system',
        title: 'Getting particles to one place, without surgery',
        accentColor: signal,
        child: StageBuilder(
          builder: (context, stage) => Row(
            children: [
              Expanded(
                flex: 5,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: HeadPainter(
                    fus: ease(stepIn(stage, 1)),
                    particles: ease(stepIn(stage, 2)),
                    coil: 0.8 * ease(stepIn(stage, 3)),
                    opms: 0.8 * ease(stepIn(stage, 3)),
                  ),
                ),
              ),
              const SizedBox(width: 40),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Step('01', 'Inject',
                        'Particles travel in the bloodstream. A barrier in '
                            'the brain’s blood vessels keeps them out of the '
                            'tissue everywhere.',
                        1, muted),
                    _Step('02', 'Open one window',
                        'Focused ultrasound, aimed from outside, loosens '
                            'that barrier only where the beams cross. The '
                            'crossing point is the address.',
                        stepIn(stage, 1), signal),
                    _Step('03', 'Gather them',
                        'A magnetic pull concentrates particles in that '
                            'window. The barrier closes again over hours.',
                        stepIn(stage, 2), particle),
                    _Step('04', 'Read',
                        'Coil and sensors go on the outside of the head. '
                            'Nothing crosses the skin at any point.',
                        stepIn(stage, 3), recovered),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

class _Step extends StatelessWidget {
  const _Step(this.n, this.title, this.detail, this.opacity, this.color);

  final String n;
  final String title;
  final String detail;
  final double opacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.16 + 0.84 * opacity,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 54,
              child: Text(n,
                  style: tMono.copyWith(
                      color: color, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: tBody.copyWith(fontWeight: FontWeight.w600)),
                  Text(detail, style: tNote),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Slide manyChannels() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1100),
      builder: (context) => SlideFrame(
        kicker: 'Why it could scale',
        title: 'One reader, several listening posts',
        accentColor: particle,
        child: StageBuilder(
          builder: (context, stage) => Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Bullets([
                      'An electrode array grows by adding wires. Every extra '
                          'channel is another object in the brain.',
                      'Particles made to slightly different recipes answer '
                          'best at slightly different tones.',
                      'Give each target its own tone and they can be told '
                          'apart in one recording — like tuning a radio '
                          'across stations.',
                    ], style: tNote, color: particle),
                    const SizedBox(height: 10),
                    Opacity(
                      opacity: stepIn(stage, 3),
                      child: const Callout(
                        'a few well-separated tones is realistic. Dozens is '
                        'not, and we are not claiming it.',
                        lead: 'Honest ceiling',
                        color: risk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 30),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(
                        child: Opacity(
                          opacity: 0.18 + 0.82 * stepIn(stage, i + 1),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ChannelRow(index: i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({required this.index});

  final int index;

  static const _colors = [drive, particle, recovered];
  static const _freqs = ['tone 1', 'tone 2', 'tone 3'];
  static const _targets = ['hippocampus', 'amygdala', 'thalamus'];

  @override
  Widget build(BuildContext context) {
    final color = _colors[index];
    return Panel(
      accentColor: color,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_freqs[index].toUpperCase(),
                    style: tKicker.copyWith(color: color, fontSize: 18)),
                const SizedBox(height: 4),
                Text(_targets[index], style: tNote),
              ],
            ),
          ),
          Expanded(
            child: SizedBox(
              height: 72,
              child: CustomPaint(
                size: Size.infinite,
                painter: WavePainter(WaveKind.modulated, color),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Slide resolution() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 1,
      builder: (context) => SlideFrame(
        kicker: 'What to expect',
        title: 'What this can and cannot see',
        source: 'Scale arguments follow the published MENP theory '
            '(Zhang et al., Advanced Science, 2026); none of these are our '
            'measurements',
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'What sets the spatial detail',
                      color: drive,
                      at: 0.25,
                      items: [
                        'Not the number of sensors — where the particles are '
                            'and where the magnetic field is focused',
                        'The published theory argues a region of roughly a '
                            'cubic millimetre is a reasonable target',
                        'That is a small structure, not a single cell',
                      ],
                    ),
                  ),
                  SizedBox(width: 24),
                  Expanded(
                    child: ListPanel(
                      title: 'What sets the speed',
                      color: recovered,
                      at: 0.45,
                      items: [
                        'The particle responds far faster than any neuron, '
                            'so the brain is the slow part',
                        'Millisecond timing is the goal, which is what makes '
                            'this recording rather than imaging',
                      ],
                    ),
                  ),
                  SizedBox(width: 24),
                  Expanded(
                    child: ListPanel(
                      title: 'What it is not',
                      color: risk,
                      at: 0.65,
                      items: [
                        'Not single-neuron spikes from an arbitrary cell',
                        'Not a whole-brain map',
                        'Not a replacement for an implant where single '
                            'units are required',
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Anim(
              step: 1,
              from: Offset(0, 16),
              child: IdeaBand(
                'a local population in a chosen deep structure, at '
                'millisecond timing, with nothing implanted. That is the '
                'product.',
                lead: 'In one sentence',
              ),
            ),
          ],
        ),
      ),
    );

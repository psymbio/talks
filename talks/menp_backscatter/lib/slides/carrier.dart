import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/frame.dart';
import '../widgets/physics.dart';

// ---------------------------------------------------------------------------
// Act 3 — the problem of hearing it, and the one idea that fixes it.
// ---------------------------------------------------------------------------

Slide noisyRoom() => Slide(
      duration: const Duration(milliseconds: 2200),
      steps: 2,
      stepDuration: const Duration(milliseconds: 1200),
      builder: (context) => SlideFrame(
        kicker: 'The obstacle',
        title: 'The problem is not loudness. It is where the noise lives.',
        accentColor: risk,
        child: StageBuilder(
          builder: (context, stage) => Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Bullets([
                            'Brains work slowly, in the range of about 1 to '
                                '300 cycles per second.',
                            'Unfortunately so does almost everything else: '
                                'mains hum, lifts, passing cars, the earth’s '
                                'field drifting, your own breathing.',
                            'Magnetic noise is also worst at exactly these '
                                'low frequencies — the slower you look, the '
                                'noisier it gets.',
                          ], style: tNote, color: risk),
                        ],
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      flex: 4,
                      child: Panel(
                        padding: const EdgeInsets.all(12),
                        child: SizedBox(
                          height: 400,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: SpectrumPainter(
                              neuralBand: ease(stepIn(stage, 1)),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Opacity(
                opacity: stepIn(stage, 2),
                child: const IdeaBand(
                  'Trying to hear a whisper by standing closer, in a room '
                  'where everyone is shouting at the same pitch.',
                  lead: 'What direct detection is',
                  color: risk,
                ),
              ),
            ],
          ),
        ),
      ),
    );

Slide theMove() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1800),
      builder: (context) => SlideFrame(
        kicker: 'The idea',
        title: 'Move the conversation to a quiet part of the spectrum',
        child: StageBuilder(
          builder: (context, stage) {
            final i = stage.round().clamp(0, 3);
            const steps = [
              ('Where we start',
                  'The neural signal sits down in the noise, at a few '
                      'hundred cycles per second or less.'),
              ('Send a steady tone',
                  'A coil drives every particle with a magnetic tone at, '
                      'say, 50,000 cycles per second — a band where almost '
                      'nothing else is happening.'),
              ('Let the neuron change the tone',
                  'When a neuron fires, it changes how strongly the '
                      'particles answer. The returning tone gets louder and '
                      'quieter in step with the brain.'),
              ('Bring it back down',
                  'Knowing exactly what tone we sent, we can subtract it and '
                      'keep only the variation. The signal lands back at '
                      'neural frequencies — but the low-frequency noise was '
                      'never carried along with it.'),
            ];
            return Column(
              children: [
                Expanded(
                  flex: 5,
                  child: Panel(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox.expand(
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: SpectrumPainter(
                          neuralBand: 1,
                          carrierTone: ease(stepIn(stage, 1)),
                          sidebands: ease(stepIn(stage, 2)),
                          demod: ease(stepIn(stage, 3)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (k, step) in steps.indexed) ...[
                        if (k > 0) const SizedBox(width: 16),
                        Expanded(
                          child: Opacity(
                            opacity: k <= i ? (k == i ? 1 : 0.4) : 0.12,
                            child: Container(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 10, 10, 10),
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(
                                    color: [signal, drive, particle, recovered]
                                        [k],
                                    width: 4,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(step.$1,
                                      style: tNote.copyWith(
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Expanded(
                                    child: Text(step.$2,
                                        style: tMono.copyWith(
                                            color: ink, fontSize: 19)),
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
              ],
            );
          },
        ),
      ),
    );

Slide youOwnThree() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'The idea',
        title: 'You already own three devices that do this',
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'AM radio',
                      color: drive,
                      at: 0.25,
                      items: [
                        'Music is a slow signal; it would never travel far on '
                            'its own',
                        'It rides on a fast radio tone and is peeled off at '
                            'the other end',
                        'Exactly the same manoeuvre, a century old',
                      ],
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: ListPanel(
                      title: 'The tag on your keys',
                      color: particle,
                      at: 0.45,
                      items: [
                        'No battery, no transmitter',
                        'The reader supplies the energy; the tag just changes '
                            'how it reflects it',
                        'Our particles are passive in exactly this way',
                      ],
                    ),
                  ),
                  SizedBox(width: 20),
                  Expanded(
                    child: ListPanel(
                      title: 'Noise-cancelling headphones',
                      color: recovered,
                      at: 0.65,
                      items: [
                        'A second microphone measures the noise alone',
                        'Subtract it and what remains is what you wanted',
                        'We use reference sensors the same way',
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
                'none of the three are new physics. The contribution is '
                'applying them to a passive nanoparticle sitting next to a '
                'neuron, which nobody has done.',
                lead: 'What is new here',
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: IdeaBand(
                'the particle never transmits. It only changes what we are '
                'already sending — which is the one thing a passive object '
                'can do.',
                lead: 'That is "backscatter"',
              ),
            ),
          ],
        ),
      ),
    );

Slide physicsBonus() => Slide(
      duration: const Duration(milliseconds: 2800),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'A second reason',
        title: 'Going fast also helps the physics, not just the noise',
        accentColor: recovered,
        source: 'Reasoning follows the published MENP theory '
            '(Zhang et al., Advanced Science, 2026)',
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'The ions need time to hide the signal',
                      color: signal,
                      at: 0.25,
                      items: [
                        'Right after a neuron fires, its field briefly '
                            'reaches further than usual',
                        'Only after the surrounding ions rearrange, over '
                            'about a millisecond, does it shrink to a '
                            'nanometre',
                        'Looking faster than that catches the field while it '
                            'is still reaching out',
                      ],
                    ),
                  ),
                  SizedBox(width: 24),
                  Expanded(
                    child: ListPanel(
                      title: 'But not too fast, and not too slow',
                      color: risk,
                      at: 0.5,
                      items: [
                        'Too slow and the particle’s magnetism wanders on its '
                            'own with heat, washing out the effect',
                        'The particle itself can respond far faster than any '
                            'neuron, so speed is not the limit',
                        'There is a usable window, and the particle’s size '
                            'and recipe set where it sits',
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
                'the carrier frequency is not a free parameter we picked for '
                'convenience. It has to satisfy the noise argument and the '
                'particle physics at the same time.',
                lead: 'Why this matters',
                color: recovered,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: Callout(
                'choosing that frequency, for a given particle, is the first '
                'piece of real design work in this proposal.',
                lead: 'So the first job is',
              ),
            ),
          ],
        ),
      ),
    );

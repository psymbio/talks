import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/frame.dart';
import '../widgets/physics.dart';

// ---------------------------------------------------------------------------
// Act 2 — the building blocks, one idea per slide, assuming no background.
// ---------------------------------------------------------------------------

Slide neuronIsBattery() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'Block 1 of 5',
        title: 'A firing neuron is a very small, very brief battery',
        accentColor: signal,
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 4,
                    child: Panel(
                      tinted: true,
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Term('≈ 70 mV',
                              'The voltage a resting neuron holds across its '
                                  'membrane, like a charged capacitor.',
                              color: signal),
                          Term('≈ 1 ms',
                              'How long a spike lasts when it discharges. '
                                  'Fast — which is why timing matters.',
                              color: signal),
                          Term('≈ 5 nm',
                              'The thickness of the membrane that voltage '
                                  'sits across. Tiny gap, strong field.',
                              color: signal),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 200,
                      child: WaveTile(
                        label: 'what one neuron does, in time',
                        kind: WaveKind.neuralSpikes,
                        color: signal,
                      ),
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
                'that voltage makes an electric field in the salty fluid '
                'around the cell. An electrode works by sitting in that '
                'fluid and measuring it.',
                lead: 'Key point',
                color: signal,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: Callout(
                'the fluid is full of ions, and they rearrange to cancel the '
                'field within about a nanometre. The signal does not travel. '
                'You have to be right next to it.',
                lead: 'And here is the catch',
                color: risk,
              ),
            ),
          ],
        ),
      ),
    );

Slide fieldsAndSkull() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'Block 2 of 5',
        title: 'Magnetic fields pass through the head. Electric ones do not.',
        accentColor: drive,
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'Electric signals',
                      color: risk,
                      at: 0.25,
                      items: [
                        'Blocked and smeared by skull, scalp and fluid',
                        'Cancelled by ions within a nanometre of the source',
                        'This is why EEG is blurry and why electrodes have '
                            'to be inside',
                      ],
                    ),
                  ),
                  SizedBox(width: 26),
                  Expanded(
                    child: ListPanel(
                      title: 'Magnetic signals',
                      color: drive,
                      at: 0.5,
                      items: [
                        'Tissue is effectively transparent to them',
                        'They cross the skull without distortion, in both '
                            'directions',
                        'This is why MRI works from outside the body',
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
                'the brain speaks in electricity. The skull only lets '
                'magnetism through. We need something that speaks both.',
                lead: 'The mismatch',
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: IdeaBand(
                'we need a translator, sitting next to the neuron, that '
                'turns electricity into magnetism.',
                lead: 'So',
              ),
            ),
          ],
        ),
      ),
    );

Slide whatIsMenp() => Slide(
      duration: const Duration(milliseconds: 2400),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'Block 3 of 5',
        title: 'The translator: a particle made of two materials',
        accentColor: particle,
        source: 'Core–shell magnetoelectric nanoparticle, tens of '
            'nanometres across',
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: MenpPainter(0),
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Anim(
                          at: 0.3,
                          from: Offset(0, 18),
                          child: Callout(
                            'a material that physically changes shape when '
                            'its magnetism changes — and the reverse: '
                            'squeeze it and its magnetism shifts.',
                            lead: 'The core · magnetostrictive',
                            color: particle,
                          ),
                        ),
                        SizedBox(height: 18),
                        Anim(
                          at: 0.6,
                          from: Offset(0, 18),
                          child: Callout(
                            'a material that produces voltage when squeezed, '
                            'and squeezes when you apply voltage. The same '
                            'effect as a quartz watch crystal.',
                            lead: 'The shell · piezoelectric',
                            color: drive,
                          ),
                        ),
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
                'glue the two together and strain carries the message '
                'between them. Electricity goes in one side, magnetism comes '
                'out the other. That is all "magnetoelectric" means.',
                lead: 'Together',
                color: particle,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: Callout(
                'the shell also keeps the core away from tissue, which is '
                'how a usable core material can sit safely in the brain.',
                lead: 'A useful side effect',
                color: recovered,
              ),
            ),
          ],
        ),
      ),
    );

Slide cascade() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 4,
      stepDuration: const Duration(milliseconds: 1300),
      builder: (context) => SlideFrame(
        kicker: 'Block 4 of 5',
        title: 'How the translation actually happens',
        accentColor: particle,
        child: StageBuilder(
          builder: (context, stage) {
            final i = stage.round().clamp(0, 4);
            const steps = [
              ('Resting', 'The particle sits against the membrane, doing '
                  'nothing in particular.'),
              ('The neuron fires',
                  'Its electric field reaches the shell — but only because '
                      'the particle is close enough to be inside the '
                      'nanometre the field survives.'),
              ('The shell squeezes',
                  'Piezoelectricity turns that electric field into a '
                      'mechanical strain. Voltage becomes shape.'),
              ('The core feels it',
                  'The strain crosses the join into the core, and the core’s '
                      'magnetism turns slightly in response.'),
              ('A magnetic change leaves',
                  'That change radiates outward, through tissue and skull, '
                      'to a sensor in a helmet. The message is out.'),
            ];
            return Row(
              children: [
                Expanded(
                  flex: 5,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: MenpPainter(stage),
                  ),
                ),
                const SizedBox(width: 36),
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (k, step) in steps.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Opacity(
                            opacity: k <= i ? (k == i ? 1 : 0.35) : 0.12,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 54,
                                  child: Text('0${k + 1}',
                                      style: tMono.copyWith(
                                          color: particle,
                                          fontWeight: FontWeight.w600)),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(step.$1,
                                          style: tBody.copyWith(
                                              fontWeight: FontWeight.w600)),
                                      Text(step.$2, style: tNote),
                                    ],
                                  ),
                                ),
                              ],
                            ),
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

Slide bothDirections() => Slide(
      duration: const Duration(milliseconds: 2400),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'Block 5 of 5',
        title: 'The same particle works in both directions',
        accentColor: particle,
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'Magnetic in → electric out',
                      color: drive,
                      at: 0.25,
                      items: [
                        'Send a magnetic field; the particle makes a small '
                            'electric field beside the neuron',
                        'That can nudge a neuron into firing',
                        'This direction has been demonstrated: in dishes, in '
                            'live rodents, and in human brain slices',
                      ],
                    ),
                  ),
                  SizedBox(width: 26),
                  Expanded(
                    child: ListPanel(
                      title: 'Electric in → magnetic out',
                      color: recovered,
                      at: 0.5,
                      items: [
                        'The neuron’s own field changes the particle’s '
                            'magnetism',
                        'A sensor outside the head could read that change',
                        'This direction is where our work sits — and it has '
                            'not been shown yet',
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
                'the stimulation direction is real and published. We are '
                'proposing the reading direction, and we should be clear '
                'about which is which.',
                lead: 'Being honest about status',
                color: risk,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: Callout(
                'the particle has no battery and no radio. It cannot '
                'announce anything. It can only change how it responds to '
                'something we send.',
                lead: 'Why reading is the hard one',
                color: risk,
              ),
            ),
          ],
        ),
      ),
    );

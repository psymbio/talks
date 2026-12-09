import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/frame.dart';
import '../widgets/physics.dart';

// ---------------------------------------------------------------------------
// Act 1 — the question, in plain language.
// ---------------------------------------------------------------------------

Slide cover() => Slide(
      duration: const Duration(seconds: 5),
      steps: 2,
      stepDuration: const Duration(milliseconds: 1800),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(90, 70, 90, 60),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Anim(
              child: Text('A PROPOSAL · NEURAL RECORDING', style: tKicker),
            ),
            const SizedBox(height: 18),
            const Anim(
              at: 0.1,
              dur: 1.0,
              from: Offset(0, 24),
              child: Text(
                'Listening to the deep brain\nfrom outside the head',
                style: tH1,
              ),
            ),
            const SizedBox(height: 20),
            Anim(
              at: 0.3,
              dur: 1.0,
              builder: (context, t, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: t,
                  child: Container(height: 3, color: drive),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Anim(
              at: 0.8,
              child: Text(
                'Backscatter-style wireless readout of magnetoelectric '
                'nanoparticles',
                style: tLead,
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Anim(
                      at: 0.4,
                      dur: 1.4,
                      scale: 0.96,
                      child: StageBuilder(
                        builder: (context, stage) => CustomPaint(
                          size: Size.infinite,
                          painter: HeadPainter(
                            particles: ease(stepIn(stage, 1)),
                            opms: ease(stepIn(stage, 2)),
                            coil: ease(stepIn(stage, 2)),
                            carrierField: 0.8 * ease(stepIn(stage, 2)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 46),
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Anim(
                          at: 1.4,
                          from: Offset(0, 18),
                          child: Callout(
                            'tiny particles, delivered to one chosen '
                            'structure. No electrode, no opening in the '
                            'skull.',
                            lead: 'Inside',
                            color: particle,
                          ),
                        ),
                        SizedBox(height: 20),
                        Anim(
                          at: 1.8,
                          from: Offset(0, 18),
                          child: Callout(
                            'a coil that sends a magnetic tone in, and '
                            'sensors that listen for what comes back.',
                            lead: 'Outside',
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
              at: 2.4,
              dur: 1.0,
              from: Offset(0, 20),
              child: IdeaBand(
                'Instead of straining to hear a whisper in a noisy room, we '
                'move the conversation to a quiet one.',
                lead: 'The whole idea',
              ),
            ),
          ],
        ),
      ),
    );

Slide whyDeepIsHard() => Slide(
      duration: const Duration(milliseconds: 2000),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1300),
      builder: (context) => SlideFrame(
        kicker: 'The problem',
        title: 'The signals we most want are the ones we cannot reach',
        child: StageBuilder(
          builder: (context, stage) => Row(
            children: [
              Expanded(
                flex: 5,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: HeadPainter(
                    sensitivity: ease(stepIn(stage, 1)),
                    implant: ease(stepIn(stage, 2)),
                  ),
                ),
              ),
              const SizedBox(width: 44),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Memory, epilepsy, movement disorders — the structures '
                      'behind all three sit in the middle of the head.',
                      style: tLead,
                    ),
                    const SizedBox(height: 26),
                    Opacity(
                      opacity: stepIn(stage, 1),
                      child: const Callout(
                        'sensors on the scalp mostly hear whatever is '
                        'nearest the scalp. Depth is where they go deaf.',
                        lead: 'From outside',
                        color: recovered,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Opacity(
                      opacity: stepIn(stage, 2),
                      child: const Callout(
                        'an electrode gets there by being pushed there. '
                        'Surgery, infection risk, and scar tissue that grows '
                        'around it over months.',
                        lead: 'From inside',
                        color: risk,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Opacity(
                      opacity: stepIn(stage, 3),
                      child: const IdeaBand(
                        'deep, and outside the skull. Nobody is in that box.',
                        lead: 'What is missing',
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

Slide theTradeoff() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 1,
      builder: (context) => SlideFrame(
        kicker: 'The problem',
        title: 'Everything on the market trades depth against surgery',
        source: 'Public materials from each company, 2026',
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'Electrodes in the brain',
                      color: risk,
                      at: 0.25,
                      items: [
                        'Neuralink, Paradromics, Blackrock',
                        'Single neurons, excellent detail',
                        'Skull opened; electrodes stay in tissue',
                        'Reaches only where it was placed',
                      ],
                    ),
                  ),
                  SizedBox(width: 22),
                  Expanded(
                    child: ListPanel(
                      title: 'Electrodes on the brain',
                      color: signal,
                      at: 0.45,
                      items: [
                        'Precision Neuroscience and similar',
                        'Does not pierce tissue',
                        'Still needs a surgical opening',
                        'Surface only',
                      ],
                    ),
                  ),
                  SizedBox(width: 22),
                  Expanded(
                    child: ListPanel(
                      title: 'Sensors on the scalp',
                      color: recovered,
                      at: 0.65,
                      items: [
                        'EEG, and magnetic MEG',
                        'No surgery at all',
                        'Signal blurred by skull and scalp',
                        'Surface only, again',
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Anim(
              step: 1,
              from: Offset(0, 18),
              child: Callout(
                'nobody has found a way to put the sensor deep without '
                'putting hardware deep. What if the sensor were small enough '
                'to be delivered, rather than implanted?',
                lead: 'The gap, and the question',
              ),
            ),
          ],
        ),
      ),
    );

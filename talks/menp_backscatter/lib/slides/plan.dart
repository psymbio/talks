import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/frame.dart';

// ---------------------------------------------------------------------------
// Act 5 — what we do not know, how we would find out, and why it matters.
// No results are claimed anywhere in this deck.
// ---------------------------------------------------------------------------

Slide unknowns() => Slide(
      duration: const Duration(milliseconds: 2600),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'Status',
        title: 'What is settled, and what is not',
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'Shown by others, published',
                      color: recovered,
                      at: 0.25,
                      items: [
                        'Particles can be delivered into deep brain regions, '
                            'including in a non-human primate',
                        'They can stimulate neurons wirelessly, in dishes, '
                            'in rodents and in human brain slices',
                        'Magnetic sensors sensitive enough to work outside a '
                            'shielded room now exist and are wearable',
                      ],
                    ),
                  ),
                  SizedBox(width: 24),
                  Expanded(
                    child: ListPanel(
                      title: 'Not shown by anyone, including us',
                      color: risk,
                      at: 0.5,
                      items: [
                        'Reading neural activity through these particles — '
                            'this remains theoretical',
                        'How much the tone actually changes when one neuron '
                            'fires nearby',
                        'Whether the sent tone can be suppressed well enough '
                            'to hear the answer',
                        'How many particles must sit against membranes, and '
                            'how to make them do so',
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
                'this talk contains no results. It is a mechanism, an '
                'architecture, and a test plan.',
                lead: 'To be completely clear',
                color: risk,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: Callout(
                'the pieces exist separately and have never been combined '
                'this way. That is the opportunity, and it is also why no '
                'one can tell you yet whether it works.',
                lead: 'Why that is the interesting position',
              ),
            ),
          ],
        ),
      ),
    );

Slide decisiveExperiment() => Slide(
      duration: const Duration(milliseconds: 2800),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'The plan',
        title: 'One measurement decides whether any of this is worth doing',
        accentColor: recovered,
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
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text('THE QUESTION',
                              style: TextStyle(
                                  fontFamily: monoFont,
                                  fontSize: 19,
                                  letterSpacing: 2,
                                  fontWeight: FontWeight.w600,
                                  color: recovered)),
                          SizedBox(height: 14),
                          Text(
                            'Drive a known population of particles with a '
                            'tone. Apply an electric field the size of a '
                            'real neuron’s. Measure how much the returning '
                            'tone changes.',
                            style: tLead,
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Everything downstream — sensors, delivery, '
                            'channels, clinical use — depends on that one '
                            'number being large enough.',
                            style: tNote,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 36),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Anim(
                          at: 0.4,
                          scale: 0.94,
                          child: const Stat('Bench', 'no animals, no surgery',
                              color: recovered),
                        ),
                        const SizedBox(height: 26),
                        Anim(
                          at: 0.6,
                          scale: 0.94,
                          child: const Stat(
                              'Months', 'not years, with borrowed sensors',
                              color: drive),
                        ),
                        const SizedBox(height: 26),
                        Anim(
                          at: 0.8,
                          scale: 0.94,
                          child: const Stat('Falsifiable',
                              'a bad answer ends the project',
                              color: risk),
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
                'if the change is far smaller than the theory suggests, no '
                'amount of clever sensing rescues it, and we say so.',
                lead: 'The kill criterion',
                color: risk,
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: IdeaBand(
                'we would rather learn that in month four than in year four.',
                lead: 'Which is the point',
              ),
            ),
          ],
        ),
      ),
    );

const _phases = [
  ('Phase 1', 'Does the particle answer?',
      'Measure how much a tone changes when a neuron-sized electric field is '
          'applied. Pass: close enough to theory to be worth continuing.',
      drive),
  ('Phase 2', 'Can we hear it through noise?',
      'Readout through a skull-like phantom, with the sent tone suppressed. '
          'Pass: recover a known waveform we injected.',
      particle),
  ('Phase 3', 'Does it track real neurons?',
      'Cultured neurons recorded both ways at once, ours and a conventional '
          'electrode array. Pass: our timing matches theirs.',
      signal),
  ('Phase 4', 'Does it work in a living brain?',
      'Delivery to one structure in a rodent, read from outside, checked '
          'against an implanted reference. Pass: the two agree, and the '
          'tissue is unharmed.',
      recovered),
];

Slide roadmap() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 4,
      stepDuration: const Duration(milliseconds: 900),
      builder: (context) => SlideFrame(
        kicker: 'The plan',
        title: 'Four questions, in order, each able to stop the project',
        child: StageBuilder(
          builder: (context, stage) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, p) in _phases.indexed)
                Expanded(
                  child: Opacity(
                    opacity: 0.16 + 0.84 * stepIn(stage, i + 1),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                      decoration: BoxDecoration(
                        border:
                            Border(left: BorderSide(color: p.$4, width: 5)),
                        color: tintBg,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 290,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(p.$1.toUpperCase(),
                                    style: tKicker.copyWith(
                                        color: p.$4, fontSize: 18)),
                                const SizedBox(height: 4),
                                Text(p.$2,
                                    style: tH2.copyWith(fontSize: 31)),
                              ],
                            ),
                          ),
                          Expanded(child: Text(p.$3, style: tNote)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

Slide whyNow() => Slide(
      duration: const Duration(milliseconds: 1600),
      steps: 3,
      stepDuration: const Duration(milliseconds: 1000),
      builder: (context) => SlideFrame(
        kicker: 'Timing',
        title: 'Three things became true recently',
        child: StageBuilder(
          builder: (context, stage) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in const [
                (
                  'Sensors left the shielded room',
                  'Magnetic sensors sensitive enough for brain signals now '
                      'fit in a wearable helmet and tolerate movement.',
                  recovered
                ),
                (
                  'The drive hardware has a precedent',
                  'Scanners that send a strong magnetic tone and read a far '
                      'weaker particle response have been built at head '
                      'scale.',
                  drive
                ),
                (
                  'The particles reached human tissue',
                  'Stimulation has been demonstrated in live human brain '
                      'slices; delivery has been demonstrated in a primate.',
                  particle
                ),
              ].indexed)
                Expanded(
                  child: Opacity(
                    opacity: 0.16 + 0.84 * stepIn(stage, i + 1),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
                      decoration: BoxDecoration(
                        color: tintBg,
                        border:
                            Border(left: BorderSide(color: item.$3, width: 5)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.$1,
                              style:
                                  tH2.copyWith(fontSize: 34, color: item.$3)),
                          const SizedBox(height: 6),
                          Text(item.$2, style: tNote),
                        ],
                      ),
                    ),
                  ),
                ),
              const Anim(
                at: 0.9,
                child: IdeaBand(
                  'the sensors, the drive hardware and the particles all '
                  'arrived separately. Nobody has put them in one room.',
                  lead: 'Why now',
                ),
              ),
            ],
          ),
        ),
      ),
    );

Slide whereItGoes() => Slide(
      duration: const Duration(milliseconds: 2800),
      steps: 2,
      builder: (context) => SlideFrame(
        kicker: 'If it works',
        title: 'What changes',
        child: Column(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: const [
                  Expanded(
                    child: ListPanel(
                      title: 'First · epilepsy',
                      color: recovered,
                      at: 0.25,
                      items: [
                        'Finding where seizures start can today mean '
                            'electrodes placed into the brain',
                        'A read from outside changes who is even offered '
                            'that evaluation',
                      ],
                    ),
                  ),
                  SizedBox(width: 22),
                  Expanded(
                    child: ListPanel(
                      title: 'Then · stimulation that listens',
                      color: drive,
                      at: 0.45,
                      items: [
                        'Deep brain stimulators mostly run blind',
                        'Reading the structure being stimulated, without a '
                            'second implant, is immediately useful',
                      ],
                    ),
                  ),
                  SizedBox(width: 22),
                  Expanded(
                    child: ListPanel(
                      title: 'Later · research, then everyone',
                      color: particle,
                      at: 0.65,
                      items: [
                        'Laboratories gain deep recording without surgery',
                        'Consumer neurotechnology has demand and no depth — '
                            'but only after a clinical track record',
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
                'an implant’s risk arrives at surgery and never fully '
                'leaves. A particle’s risk is more like a drug’s: dose, '
                'clearance, repeat exposure. A different conversation, and '
                'a reversible one.',
                lead: 'Why the risk profile differs',
              ),
            ),
            const SizedBox(height: 12),
            const Anim(
              step: 2,
              from: Offset(0, 16),
              child: IdeaBand(
                'deep-brain recording stops being an operation and becomes '
                'an injection and a helmet.',
                lead: 'The prize',
              ),
            ),
          ],
        ),
      ),
    );

Slide closing() => Slide(
      duration: const Duration(milliseconds: 2600),
      builder: (context) => SlideFrame(
        kicker: 'Thank you',
        title: 'Four sentences, if you remember nothing else',
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Anim(
              at: 0.3,
              child: Bullets([
                'The deep brain is where the important signals are, and we '
                    'can only reach it by operating.',
                'A two-material nanoparticle can turn a neuron’s electricity '
                    'into magnetism, which leaves the head freely.',
                'That signal is too slow to hear through the noise — so we '
                    'send a fast tone in, let the brain change it, and '
                    'decode what comes back.',
                'None of it is proven. One bench measurement tells us '
                    'whether to continue.',
              ], start: 0.3, gap: 0.3, style: tLead),
            ),
          ],
        ),
      ),
    );

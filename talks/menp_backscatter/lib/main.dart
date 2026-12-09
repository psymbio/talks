import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import 'slides/carrier.dart';
import 'slides/concept.dart';
import 'slides/plan.dart';
import 'slides/problem.dart';
import 'slides/system.dart';
import 'theme.dart';

// Backscatter-style wireless readout of magnetoelectric nanoparticles.
// One function per slide, in order; "clicks" are presenter-controlled steps.
//
// The deck claims no results. Everything is either published work by others
// (labelled as such), physical reasoning, or a proposed test.
const deckSlides = <SlideFn>[
  // Act 1 — the question
  cover, //               2 clicks
  whyDeepIsHard, //       3 clicks
  theTradeoff, //         1 click

  // Act 2 — the building blocks, taught from zero
  neuronIsBattery, //     2 clicks
  fieldsAndSkull, //      2 clicks
  whatIsMenp, //          2 clicks
  cascade, //             4 clicks: one step of the translation per click
  bothDirections, //      2 clicks

  // Act 3 — the obstacle and the idea
  noisyRoom, //           2 clicks
  theMove, //             3 clicks: carrier → sidebands → decode
  youOwnThree, //         2 clicks
  physicsBonus, //        2 clicks

  // Act 4 — the system
  chain, //               5 clicks: one box per click
  theSiren, //            2 clicks
  delivery, //            3 clicks
  manyChannels, //        3 clicks
  resolution, //          1 click

  // Act 5 — the plan
  unknowns, //            2 clicks
  decisiveExperiment, //  2 clicks
  roadmap, //             4 clicks
  whyNow, //              3 clicks
  whereItGoes, //         2 clicks
  closing,
];

void main() => runApp(Deck(theme: talkTheme, slides: deckSlides));

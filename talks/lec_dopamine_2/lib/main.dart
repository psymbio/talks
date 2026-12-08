import 'package:deck_engine/deck_engine.dart';
import 'package:flutter/material.dart';

import 'slides/intro.dart';
import 'slides/results.dart';
import 'theme.dart';

// Nakagawa et al., Nat Neurosci 29, 1386–1396 (2026).
//
// The same talk as lec_dopamine, dressed in the mouse_huddle style: centred
// kicker and title over a drawn rule, outlined panels rather than full-bleed
// pictures, bullets, an idea band for the one sentence that matters, and a
// footer carrying the figure reference, the step dots and the page number.
//
// One function per slide, in order. "clicks" are presenter-controlled steps
// inside a slide — → takes the next, ← steps back, ↓ / ↑ skip a whole slide,
// P opens the presenter view.
//
// The list lives apart from main() so the PNG exporters in lib/export.dart
// and lib/export_web.dart can walk the same deck.
const deckSlides = <SlideFn>[
  title, //            the paper

  // Why the study exists
  twoMice, //          4 clicks: amyloid, old memory intact, new memory fails
  lecLayers, //        3 clicks: zoom to the LEC with its layers, loss, spread
  theCircuit, //       3 clicks: the projections, the flow, the LEC goes quiet
  theClue, //          3 clicks: odour, dopamine gates it, dopamine is frail

  // The experiment
  theTask, //          2 clicks: the novel pair, then the two questions
  amyloidEarly, //     Fig. 1a — plaques from two months
  behaviour, //        2 clicks: the asymmetry, then Fig. 1c–h
  generalization, //   2 clicks: the paths converge, then they do not
  fig2cells, //        Fig. 2a–d — the A/1 cell and the B/1 cell
  fig2pca, //          Fig. 2e,f — the trajectories
  axonsSpared, //      Fig. 3 — the cable is intact
  dopamine, //         1 click:  the missing signal, then Fig. 4
  rescueOpto, //       Fig. 5 — laser on Odour-1 trials
  rescueLdopa, //      Fig. 6a–d — L-DOPA
  rescueEncoding, //   Fig. 6e,f — the code comes back

  // Close
  // theChain,         the synthesis diagram — the takeaways say the same
  //                   thing in words, so it is out of the running order.
  //                   Put this line back to restore it.
  takeaways,
];

void main() => runApp(Deck(theme: talkTheme, slides: deckSlides));

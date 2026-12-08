# lec_dopamine_2

Nakagawa et al., *Early dopamine disruption in the entorhinal cortex of a
knock-in model of Alzheimer's disease*, Nature Neuroscience 29, 1386–1396
(2026).

The same talk as `lec_dopamine`, in the `mouse_huddle` house style.

## What differs from lec_dopamine

| | lec_dopamine | lec_dopamine_2 |
|---|---|---|
| Slide chrome | none — full-bleed picture, corner tag | centred kicker, title, drawn rule, footer |
| Footer | source line only | source · step dots · page number · progress bar |
| Pictures | edge to edge | inside outlined boxes (`Panel`, `FigureImage`) |
| Text | oversized headline bottom-left, colour-rule facts | `Bullets`, `Callout`, `IdeaBand` |
| Titles | lowercase, negative-tracked, 54–108 px | sentence case, centred, 58 px in the accent |
| Close | two statement slides | numbered `takeaways`, as in mouse_huddle |

The animations are unchanged: the same brain section, the same layer bands,
projections, fan cell, trial strips, learning curves, cue-space paths,
photometry traces and causal chain.

`accent` in `lib/theme.dart` is the LEC purple rather than mouse_huddle's
poster red, so the chrome matches the subject. One constant to change it.

## Running

    flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

Keys: → / Space next, ← back, ↓ / ↑ whole slide, R restart, Home / End,
P presenter view, O audience window, B blank, F fullscreen.

**Drawing on a slide.** D, or the pen button in the bottom-right corner,
turns on a glowing red pen; drag to draw. Z undoes the last mark, C clears
the slide. While the pen is on, clicks and drags go to the pen rather than
to the deck, so put it away (D again) to carry on clicking through. Marks
belong to the slide they were made on and are wiped when you leave it.

## Exporting every slide as a PNG

    flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080 \
      -t lib/export_web.dart

Open the page, press Export, and the browser downloads `slides.zip` holding
`slide_01.png` … `slide_18.png`. On desktop, `-t lib/export.dart` writes the
files straight to `export/`.

## Layout

    lib/
      main.dart            the deck: one function per slide, in order
      theme.dart           palette, type scale, helpers
      slides/intro.dart    title, the phenomenon, the layers, the circuit, the idea
      slides/results.dart  the task, Figs. 1-6, the argument, the takeaways
      widgets/frame.dart   SlideFrame, Bullets, Callout, IdeaBand, Panel, FigureImage
      widgets/stage.dart   Plate, Pin, Veil, Readout, FlowPainter, LecLayers, FanCell
      widgets/experiment.dart  TrialStrip, Plot, CueSpace, DopaTrace, Chain
    images/                the figure crops and the brain section

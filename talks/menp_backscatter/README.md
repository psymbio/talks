# menp_backscatter

An explainer and pitch: backscatter-style wireless readout of magnetoelectric
nanoparticles for deep-brain neural recording. 23 slides, written so that a
mixed-background audience can follow it from zero.

    flutter create .
    flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

    lib/main.dart          the slide list, with the click count per slide
    lib/slides/problem     Act 1 — why the deep brain is unreachable
    lib/slides/concept     Act 2 — five building blocks, taught from zero
    lib/slides/carrier     Act 3 — the noise problem and the carrier idea
    lib/slides/system      Act 4 — chain, leakage, delivery, channels, limits
    lib/slides/plan        Act 5 — unknowns, the decisive test, roadmap
    lib/widgets/physics    head, particle, spectrum and waveform painters
    lib/theme.dart         palette and the two typefaces

## No results are claimed

Nothing in this deck reports a measurement of ours. Every statement is one
of three things: published work by other groups, labelled as such; physical
reasoning; or a proposed experiment. The `unknowns` slide says this outright,
and the `decisiveExperiment` slide names the measurement that would end the
project if it came out badly.

## Design

White page. Spectral, a serif, carries everything the audience reads; IBM
Plex Mono carries labels, units and numbers. A narrow left gutter holds the
section label, the click dots and the slide number, with a hairline
separating it from the reading column, and the progress bar runs up the left
edge rather than along the bottom.

Five colours, each with exactly one meaning: indigo for the drive field,
ochre for the neural signal, violet for the particles and what they send
back, green for anything recovered or working, crimson for noise and risk.

## Controls

    click  →  Space  PageDown     next step, then next slide
    ←  PageUp                     previous step, then previous slide
    ↓ / ↑                         skip a whole slide
    R                             restart the current slide

## Exporting every slide as a PNG

    flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080 \
      -t lib/export_web.dart

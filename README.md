# flutter_deck

    engine/               deck_engine package: reusable across every talk
    talks/demo/           tiny example deck (engine features only)
    talks/mouse_huddle/   the Raam et al. 2026 presentation

Each talk is its own Flutter app:

    cd talks/mouse_huddle
    flutter create .       # once, to generate the platform folders
    flutter run -d macos   # or windows, linux, chrome

## Controls

    click  →  Space  PageDown     next step, then next slide
    ←  PageUp                     previous step, then previous slide
    ↓ / ↑                         skip to next / previous slide
    R                             restart current slide
    Home / End                    first / last slide

## Click-controlled animation

    Slide(
      steps: 3,                       // three clicks before the next slide
      builder: (context) => Column(children: [
        StageBuilder(                 // stage runs 0 → 3, eased, as you click
          builder: (context, stage) => CustomPaint(painter: MyPainter(stage)),
        ),
        Anim(step: 2, child: Text('appears on the second click')),
      ]),
    )

## Presenting on a projector

Plug in the HDMI cable and set the display to **extend**, not mirror. Then,
in the deck:

    O       opens a second browser window with the slides alone
    P       presenter view in this window: next slide, notes, timer
    D       pen: draw on the slide in glowing red (Z undo, C clear)

On a phone or a tablet there is no keyboard, so the deck adds its own
controls: tap the right-hand side to move on and the left third to go back,
or swipe either way. A slide counter, a progress bar and two chevrons appear
the first time you touch the screen and fade out while you read. None of it
shows on a laptop that is only being clicked.
    B       blank the audience screen
    F       fullscreen

Drag the audience window to the projector and press F there. Keep the
presenter view on the laptop. The two windows stay in step over a
BroadcastChannel, with localStorage as a second path, and either window can
drive — clicking or arrowing in one moves both.

### When it does not work

Projectors are where things break, so each piece has a fallback.

* **Popup blocked.** A red notice says so. The audience window is just this
  page's URL with `#audience` on the end — open it by hand in a second
  window, on any screen, and it will sync.
* **No second window at all** (desktop build, locked-down browser). Press P
  for the presenter view in this window. You lose the separate screen but
  keep notes, the next slide and the timer; toggle P off before the audience
  sees it, or hold B to blank while you read.
* **Windows drift apart.** Any navigation resends the position, so one press
  of the arrow key re-syncs them.
* **Mirrored display instead of extended.** Keep P closed and use B to blank
  when you need the room looking at you.

### Speaker notes

    Slide(
      notes: 'What to say here.\n\nClick 1 does X.',
      builder: ...,
    )

Notes appear only in the presenter view, never on the audience screen.

## Copying text off a slide

Slide text sits in real `Text` widgets inside a `SelectionArea`, so drag
across it to select and use Ctrl/Cmd-C, or right-click for the copy menu.
Right-click is deliberately not bound to "previous" for this reason — use
the left arrow instead.

Labels drawn inside a `CustomPaint` (axis ticks, the C / NC marks, the
contact counts) are painted pixels, not text, so they cannot be selected.

## Jumping to a step

A slide can offer its own targets instead of making the presenter click
through in order:

    final timeline = SlideTimeline.of(context);
    GestureDetector(
      onTap: () => timeline.goToStep(3),   // animates there from anywhere
      child: ...,
    )

A tap handler inside the slide wins over the deck's tap-to-advance, so the
target jumps rather than stepping. The state strip on the huddle-states
slide works this way.

## Exporting every slide as a PNG

    flutter run -d macos -t lib/export.dart

It walks the deck in order, fast-forwards each slide to its finished state
— main timeline at its end, every click taken — captures it, and quits.
Files land in `export/` as `slide_01.png`, `slide_02.png`, and so on, ready
to drop into PowerPoint, Keynote or a PDF.

    --dart-define=out=/some/path    where to write      (default: export/)
    --dart-define=scale=2           pixels per logical  (default: 2 -> 4K)
    --dart-define=settle=500        ms per slide before the shutter

Raise `settle` if a figure panel comes out blank: that is the image still
decoding. Desktop only — it writes files with dart:io.

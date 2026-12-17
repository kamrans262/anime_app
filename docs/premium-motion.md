# Premium motion

Motion tokens: press 120ms, selection 200ms, standard 250ms, tab 280ms, page 350ms, cinematic 650ms. Use the shared easing curve and short spring-back for press feedback.

- One sliding circular mobile indicator, with synchronized foreground colors, subtle icon scale and selection haptics. Large text retains the flexible pill.
- Active tabs enter with fade/slide. Hidden navigators remain mounted and tickers are disabled; state and scroll positions are preserved.
- Root routes use reversible fade/slide transitions. Anime cards still open playback directly. No second WebView, fake controls or shared-element flight into native video.
- Shared press effects, bookmark icon transitions and successful-save haptics, season selection colors, staggered search entrances, image frame fades and cinematic swipe parallax.
- Saved grid changes animate the occupied height; no artificial delay to writes. Existing Material dialogs, sheet animations and skeleton pulses are retained.
- Reduced-motion preference disables custom motion. Native video and provider fullscreen are intentionally left to their own lifecycle and controls.

Tests cover selected-circle movement and geometry, press feedback, preserved branch state, accessibility and existing catalog/player behavior. Actual frame timing and tactile feel require a physical-device check; CI compilation alone cannot establish a guaranteed frame rate.

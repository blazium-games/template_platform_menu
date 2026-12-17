# Review (phase 2: art, flair, media)

## What was missing or weak

- Readability: the sheet was three flat grey boxes with default-font labels and a green highlight. Nothing said what each platform rule was until you opened it.
- Art: no assets at all. The board was three plain labels ("android", "kept", "rejected") on a flat fill; the rules (status bar 48, notch 62, focus) were never shown visually.
- Audio: silent. Moving, opening, a rejected value and going back had no feedback.
- Feedback: "kept" and "rejected" looked the same (same colour, no motion). Pause (Esc) froze the tree with no on-screen sign.
- Input: a click anywhere opened the highlighted row, not the row under the cursor; hovering did nothing. Returning from a board always reset the highlight to Android.
- Docs: no header image, relative media links (broken in the zip), no publish or credits section.

## What changed

- Theme: Hub colours (#231C37 base, #AD41DE accent) via `scripts/look.gd`; monogram for titles, m5x7 for body text (pixel fonts imported without antialiasing); dot-grid backdrop with an accent glow and top strip.
- Sheet: each row has a drawn platform icon (phone with status bar, phone with notch, globe), its rule line, an accent bar and arrow when highlighted, and a slide tween. A stage on the right shows a device mockup of the highlighted rule with a fade/slide on change. Mouse hover highlights; clicking a row opens that row. The sheet comes back on the row you opened. "Made with Blazium" and a controls hint in the footer.
- Board: two device mockups (kept value left, rejected value right) slide in; a green tick pops with a confirm tone, then a red cross pops with an error tone and a shake. Phones show the status bar or notch, a ruler with the value, and red hatching where the app overlaps the system area at top 0. Web shows a focused browser (accent glow, blinking caret) next to an unfocused one ("click to focus"). The unknown-kind guard shows a red "Unknown example" with an error tone.
- Pause veil ("Paused / Esc to resume") on both scenes.
- Sounds: four obsydianx UI tones trimmed to 0.8 s mono, played at -12 dB on the root so they survive scene changes.
- Capture driver: m5x7 caption strip, `DEMO_NO_CAPTIONS=1`, real mouse input dropped during recording, click now targets the iOS row directly, checks that the sheet returns on the opened row.
- README: absolute media URLs, header, controls updated, Publish on Blazium Games, Credits.
- Rules, tests, node names (`AndroidRow`, `IosRow`, `WebRow`, `Caption`, `PassLine`, `RejectLine`, `SheetLens`) and the MCP tools are unchanged.

## Still left

- The mockups use a half-scale stand-in for real pixels (48 is drawn as 24 px); they illustrate the rule, they are not a safe-area preview of a real device.
- The board caption is drawn uppercase, so "ios" reads "IOS" rather than "iOS".
- No gamepad hint glyphs; the hint line names keyboard keys only.
- The unknown-kind path on the sheet (reject tone and row shake) is only reachable if a fourth row is added without a rule.

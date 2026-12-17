# Platform Menu

![Platform Menu](https://raw.githubusercontent.com/blazium-games/template_platform_menu/master/docs/media/header.png)

![Platform Menu screenshot](https://raw.githubusercontent.com/blazium-games/template_platform_menu/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_platform_menu/blob/master/docs/media/preview.mp4)

One front sheet for Android, iOS, and Web. Choosing a row opens `scenes/board.tscn`, which runs that rule once with a passing value and once with a rejecting value. `example_ok(kind)` rejects an unknown kind.

Follow-on scene: `scenes/board.tscn`.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

Stride north and stride south move the highlight. Hovering a row with the mouse highlights it. F or the west gamepad button opens the highlighted example; a left click on a row opens that row, and a click anywhere else opens the highlighted one. On the board, F or a click returns to the sheet. Escape or Start pauses and shows a "Paused / Esc to resume" veil.

## What you get

- A front sheet in the Hub colours with three rows: Android, iOS, and Web. Each row has a drawn icon and its rule. The highlighted row slides out with an accent bar, and the stage on the right shows a device mockup of that rule. Coming back from a board keeps the row you opened.
- A board for each row. It runs that platform's rule twice: a passing value shows "kept" with a green tick, a rejecting value shows "rejected" with a red cross and a shake. Each value is drawn on a small device mockup: the status bar or notch area and where the app starts (red hatching when the app overlaps it), or a browser window with or without focus.
- Quiet UI sounds: move, open (confirm), rejected (error), and back.
  - Android: the status bar top must be at least 48. 48 is kept, 0 is rejected.
  - iOS: the notch top must be at least 62. 62 is kept, 0 is rejected.
  - Web: the page must have focus. Focused is kept, unfocused is rejected.
- An unknown kind (for example "desktop") never opens. `take_example` refuses it, and the board shows "Unknown example" if one slips through.

## How to play

1. Press W or S (or hover with the mouse) to move the highlight. It wraps at both ends.
2. Press F to open the highlighted row, or left click a row.
3. Read the board, then press F or click to go back.
4. Escape pauses and unpauses.

## Where to start editing

- `scripts/rules.gd`: the platform rules and the unknown-kind reject. Start here for a fourth example.
- `scenes/opener.tscn` and `scripts/presenter.gd`: the rows and the input that moves between them.
- `scenes/board.tscn` and `scripts/board.gd`: the pass line and the reject line, and the two mockups.
- `scripts/device_mock.gd` and `scripts/platform_icon.gd`: the drawn mockups and icons. `scripts/look.gd`: colours, fonts, sounds, and the one-line rule text.
- `tests/gdscript/test_loop.gd`: the Autowork tests for the rules.
- `tools/capture/demo_driver.gd`: the scripted walkthrough used for the preview. Run `blazium --path . res://tools/capture/capture.tscn` to watch it. It prints PASS or FAIL for each step and ends with `demo_driver done: misses=0`. Set `DEMO_NO_CAPTIONS=1` to hide its caption strip.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_platform_menu, reset_platform_menu, set_halt, exercise_platform_menu`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

Fonts (m5x7, monogram) and UI sounds (obsydianx Interface SFX Pack 1) are CC0. See [assets/CREDITS.md](assets/CREDITS.md).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).

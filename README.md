# City

![City](https://raw.githubusercontent.com/blazium-games/template_3d_city/master/docs/media/header.png)

![City screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_city/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_city/blob/master/docs/media/preview.mp4)

A short block street and a walker. Block widths come from a seed.

Follow-on scene: `scenes/cross.tscn`.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## What you get

- A 3D street with four blocks. Their widths come from `block_widths(7)` in `scripts/rules.gd`, so the layout repeats every run. Each block's width picks its KayKit buildings: width 2 gets a low building, 3 a mid one, 4 two tall ones. Blocks are placed by their centres, so the gaps between them are not all the same; a gap narrower than 0.8 is too tight for the walker.
- A walker (a capsule `CharacterBody3D` dressed as the KayKit Rogue, with idle, walk, leap, and reach animations) with gravity, a leap, and a camera that follows it from above.
- A red and white bar on the far curb, with post lamps that glow red while it is down. While it is closed the walker cannot step past it, and bumping it plays a reject sound and says why. The primary action lifts it (the lamps turn green), and walking on across the road loads `scenes/cross.tscn`. A zebra crossing marks the walkable gap nearest the start; once the bar is up, cars wait before the crossing.
- A HUD in the m5x7 font, a pause veil, short sounds for leap, reject, and open, and a quiet wind and bird ambience.
- Autowork tests for the rules, a name check, and game MCP tools.

## How to play

Walk through a gap between the blocks with WASD (the zebra crossing shows a gap that fits). The striped bar stops you at the curb. Press F or left click to open the bar, then keep walking north across the road to cross into the next scene. Space leaps. Escape pauses and resumes.

## Where to start editing

- `scripts/rules.gd`: block widths, the scale check, and the crossing rule (`open_bar`, `curb_open`, `may_cross`).
- `scripts/presenter.gd`: input, the walker, building the blocks, rule feedback, and the scene change.
- `scripts/street_art.gd`: the look of the street: buildings by block width, road and sidewalk tiles, lamps, props, the bar's posts and stripes, and the traffic. No rules.
- `scripts/walker_look.gd`: the Rogue model and its animations.
- `scripts/feel.gd`: sounds, ambience, the follow camera, and screen shake.
- `scripts/hud.gd`: the title panel, notice line, pause veil, and "Made with Blazium".
- `scenes/opener.tscn`: the street, walker, bar, camera, sky, and light.
- `scenes/cross.tscn`: the follow-on scene.
- `assets/`: the CC0 art, sounds, and font. See [Credits](#credits).
- `tests/gdscript/test_loop.gd`: rule tests.
- `tools/capture/demo_driver.gd`: the scripted run that made the preview. Run `blazium --path . res://tools/capture/capture.tscn` to watch it. It prints `demo: PASS` or `demo: FAIL` for each check. Set `DEMO_NO_CAPTIONS=1` to hide its captions and the HUD.

## Controls

WASD or the left stick moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_city, reset_city, set_halt, exercise_city`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). The docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, from the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

The buildings, roads, props, cars, and walker are from KayKit (Kay Lousberg), the sounds from Ninja Adventure (pixel-boy) and obsydianx's Interface SFX Pack 1, and the font is m5x7 (Daniel Linssen). All are CC0. The full list is in [assets/CREDITS.md](assets/CREDITS.md).

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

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

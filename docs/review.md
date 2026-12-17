# Review (phase 2: art, sound, feedback)

## What was missing or weak

- Art: every block was a grey BoxMesh, the street a flat grey slab, the walker an orange capsule, the bar a plain red box. Nothing said "city", and the seeded widths were the only thing that varied.
- Readability: the camera sat still at (0, 6, 12) and only turned. Blocks hid the walker once it was in a gap or at the curb. Nothing showed where the gaps were or that some gaps are too narrow to pass (blocks are placed by their centres, so gaps range from 0.5 to 1.5 for seed 7).
- Feedback: bumping the closed bar did nothing visible or audible, opening it just made it vanish, and leaping or crossing made no sound. The README said "the red bar stops you" but the player was never told why or what to press.
- HUD: none. There was no title, no controls hint, no pause screen (Escape paused the tree with no sign of it).
- Audio: none.
- The follow-on scene was a grey deck with a grey cube and a camera looking at the horizon.

## What changed

- Buildings from KayKit City Builder Bits replace the block boxes. The seeded width picks the model (2: building_A/B, 3: building_E/F stretched 1.5x, 4: two of building_C/D/G/H). The collision boxes are unchanged.
- A road with a zebra crossing, sidewalk slabs, streetlights, a traffic light, benches, bushes, a hydrant, and a skyline row behind the road. Four cars loop along the road; once the bar is up they wait before the crossing.
- The zebra crossing sits in the walkable gap (wider than 0.8) nearest the walker's start. `presenter.cross_x` holds it, and the capture driver now walks to the same gap.
- The curb bar has red and white stripes and seven posts whose lamps glow red while it is down and green once it is up. Bumping it flashes the bar, shakes the camera, plays a reject tone, and shows "The bar is down. Press F or click to open it". Opening it swings a copy of the bar up, plays a confirm tone, and says "Bar up: walk north to cross". These follow the rule state, so they also fire when the bar opens through the game MCP.
- The walker is the KayKit Rogue with idle, walk, leap, and reach (on the primary action) animations from the Rig_Medium libraries. The capsule collider is unchanged.
- A follow camera from above (offset 0, 10, 6) keeps the walker visible in the gaps and at the curb, with a little shake on rejection.
- Sky, ACES tonemapping, SSAO, light glow and fog, and shadows from a warm sun.
- HUD in m5x7 with the Hub colours (#231C37 panel, #AD41DE bar): title, controls, a notice line, the "Paused / Esc to resume" veil, and "Made with Blazium".
- Sounds: leap, reject, open, an arrival jingle in the follow-on scene, and a quiet wind loop with an occasional bird.
- The follow-on scene is now a small plaza: buildings, a water tower (the `CrossMark` node), the idle Rogue, a parked taxi, its own HUD title.
- The street ground was enlarged (30 x 16, centred at z = -2) so the walker has ground under it while it crosses the road up to the z = -5 trigger.
- The capture driver can hide captions and the HUD (`DEMO_NO_CAPTIONS=1`) and checks that the zebra crossing sits in the gap it walks through.
- README: header, screenshot, and preview as absolute URLs, the new files, Publish on Blazium Games, and Credits. docs/engineer.md lists the new scripts and all exercise_city actions.

## Still left

- Props and cars have no collision; the walker can pass through benches, lamps, and cars. Traffic is decoration, not a rule.
- The buildings are stretched for width 3 blocks, which is visible on close look.
- Seeds where no gap is wider than 0.8 put the zebra crossing at the walker's start x; the walker then has to go around the ends of the row.
- First headless import of the KayKit .gltf files prints `ERROR: Parameter "t" is null.` once per model (engine importer); a second import is clean.
- No in-game volume setting; BootGuard's loudness (0.8) is the only control.

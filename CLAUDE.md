# DigIncremental

Godot 4.8 sidescrolling incremental digging game, exported to the web and deployed to GitHub Pages.

## Rules

**Do not infer requirements.** Build only what was asked for. Before doing anything that was not
asked for (extra features, placeholder content, design choices the request leaves open), ask first.

1. **Tests with every change.** Every new feature gets tests. When a feature changes, update its
   tests in the same commit. A bug fix gets a test that fails without the fix. Never delete or
   weaken a test just to make the suite pass.
2. **Always commit and push to `main`.** No feature branches or pull requests, even if a session
   suggests another branch. Run the tests first: a push to `main` deploys.
3. **One responsibility per script.** If describing a script needs "and", split it.
4. **Communicate through events.** Systems emit and listen to signals on the `Events` autoload
   (`src/core/events.gd`). Do not look up or call another system's node. A parent may configure its
   own children. New signals go in `events.gd`, which holds no state or logic.
5. **Static data lives in `.tres` files.** Balance numbers, item definitions and player-facing
   strings go in `resources/`, typed by `Resource` scripts in `src/data/`. No such constants in
   logic scripts or scenes.

## Layout

- `src/<feature>/`: scripts and scenes, one folder per feature
- `src/data/`: `Resource` class definitions
- `resources/`: `.tres` data
- `tests/unit/test_*.gd`: tests (extend `TestCase`; methods named `test_*`)

## Commands

- Tests: `GODOT=/path/to/godot tools/run_tests.sh`
- Web build: `mkdir -p build/web && touch build/.gdignore && godot --headless --export-release Web`

Commit the `.uid` files Godot generates next to scripts.

## CI

`.github/workflows/deploy.yml` runs the tests on pushes and pull requests, and on `main` exports
the web build and deploys it to Pages. The Godot version is set there (`GODOT_VERSION`).

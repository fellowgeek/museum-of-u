# Launch configuration reference

`museum.settings.json` sits beside the executable or beside the macOS application bundle. In a source checkout the loader looks in the project root. A missing file uses the built-in settings. Invalid values fall back to their defaults. An explicit `--world-settings <file>` selects another JSON file.

The [default example](../configs/defaults.json) lists the accepted groups for the current schema. The [settings schema](../scripts/settings/settings_schema.gd) defines the allowed choices and numeric ranges. The example leaves resolution unset so each platform uses its default. Default render resolution is 1280 × 720 on macOS and 1920 × 1080 on Windows. Version-one museum configurations are translated when read. Existing saves and reports retain their visit layout.

| Group | What it controls |
| --- | --- |
| `display`, `render` | Window mode and dimensions, resolution, frame pacing, render scale, antialiasing and geometry detail |
| `lighting`, `environment` | Gallery shadows, ambient occlusion and distance haze |
| `audio` | Music, footsteps, interaction sounds and master volume |
| `player`, `ui` | Movement, camera comfort, flashlight state and hints |
| `diagnostics` | Captures, reports and the gallery information display |
| `layout`, `world` | Gallery expansion and deterministic layout identity for source checks and report replay |

New visits enable `layout.exposure_wing`. Saved visits and reports that omit the field retain their previous layout and generation identity. The first wing owns the new entrance and its basement and lounge rooms. For a reproducible source run, use `./launch.sh --source --preset balanced --seed 1930`. To select a particular photo collection, pass a game argument after the launcher separator, for example `./launch.sh --source --preset balanced -- --photos "/absolute/path/to/album"`. The photo directory is chosen at launch independently of your graphics and audio preset. [Photo library selection](museum_draft.md#start-a-visit-and-add-photos) · [Report replay](bug_capture.md)

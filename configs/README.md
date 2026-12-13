# Museum launch presets

| Preset | Use |
| --- | --- |
| [Balanced](balanced.json) | Medium graphics with a 60 FPS cap |
| [Performance](performance.json) | Low graphics with a 60 FPS cap |
| [Max Frames](max-frames.json) | Low graphics, VSync off and no desktop frame cap |
| [Defaults](defaults.json) | Reference values for the current settings schema |

The visitor menu offers graphics, audio and comfort settings. From a source checkout, start a gallery with `./launch.sh --source --preset balanced`. To use a preset as the default for a downloaded app, copy its JSON to `museum.settings.json` beside the executable or the outer macOS app bundle. Keep a copy of any settings you have customized there. [Visitor settings](../docs/settings.md) · [Configuration reference](../docs/settings_reference.md)

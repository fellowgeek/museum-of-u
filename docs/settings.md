# Museum settings

Open **Settings** on the title or pause screen. Under **Display**, choose window mode, resolution, VSync and the 60 FPS cap. Confirm a display change within 15 seconds to keep it. Under **Graphics**, choose Low, Medium or High, or adjust individual options under **Advanced settings**. The shadow and ambient occlusion controls affect the actual gallery lighting.

**Audio** has independent Master, Music, Footsteps and Impacts volume sliders. Set one to zero to mute it. **Controls & Comfort** adjusts mouse sensitivity, inverted look, field of view, head bob and on-screen hints. Headset users can select **Max Frames** or **Balanced** and adjust the same four volume channels.

The **Music** slider controls the built-in soundtrack and any custom MP3 playlist. Fresh settings start at 20%. Moving the slider changes playback immediately, including during pause. Existing saved volumes and mute choices take precedence. [Set up a custom playlist](museum_draft.md#bring-your-own-music)

The optional `museum.settings.json` beside the application provides launch defaults. Your photographs live in the library opened by **Open photos folder**. Device preferences and visit snapshots use Godot’s **Photo Museum** user-data directory so an update can read earlier settings. On macOS it is `~/Library/Application Support/Photo Museum`. On Windows it is `%APPDATA%\Photo Museum`. [Photo library](museum_draft.md#start-a-visit-and-add-photos) · [Configuration reference](settings_reference.md) · [Preset list](../configs/README.md)

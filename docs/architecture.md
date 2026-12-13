# Museum architecture

[Application](../scripts/ui/application.gd) owns the title, settings, desktop and headset menus, visit lifetime and graphics reload. It starts the [museum scene](../scenes/museum/museum.tscn). Direct developer launches enter the same scene.

[GalleryPlan](../scripts/museum/gallery_plan.gd) chooses a deterministic sequence of public rooms, annexes and service spaces. [GalleryBuilder](../scripts/museum/gallery_builder.gd) constructs each wing from that plan. [MuseumManager](../scripts/museum/museum_manager.gd) retains the current wing and its neighbors, shifts the local origin during long walks, and supplies a collision-checked arrival.

[PhotoFolders](../scripts/museum/photo_folders.gd) resolves the active library from the command line, the visitor’s home folder or a portable album. The title screen and a visit can request setup concurrently. The resolver copies the bundled originals into a temporary album and publishes the finished directory together. If an empty library cannot be populated, the visit can display the bundled samples directly. [Library selection and sample behavior](museum_draft.md#start-a-visit-and-add-photos)

[PhotoLibrary](../scripts/museum/photo_library.gd) indexes supported files recursively, sorts their relative paths, and decodes artwork for resident frames on a worker. Texture uploads happen on the main thread. Desktop and OpenXR share the visit and its photo pool. [Streaming limits](museum_draft.md#streaming-and-limits)

The museum world uses the active photo library’s `Music` or `music` folders to build a playlist. It loads MP3s one at a time, advances on playback completion and wraps to the first playable track. The built-in pair provides the fallback. [Music playback source](../scripts/museum/museum_world.gd) · [Custom music setup](museum_draft.md#bring-your-own-music)

Desktop seating targets the static furniture hull. A camera tween moves between the approach pose and the model’s seated eye point. The collision capsule stays at the approach so the player can stand there again. [Player source](../scripts/player/player.gd) · [Seating controls](controllers.md#sit-and-look-around)

[GameSettings](../scripts/settings/game_settings.gd) keeps the launch snapshot, visit configuration and device preferences separate. [SaveStore](../scripts/saves/save_store.gd) retains revisions and the [door journal](../scripts/session/run_memory.gd) restores interactions when wings stream back in.

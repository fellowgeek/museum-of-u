# Focused verification and player handoffs

Use `python3 scripts/tools/agent_context.py` to list topics and pass a topic name for its source entry points and checks. Select checks for the changed behavior. For GDScript, run Godot headless with `-s scripts/tools/<test>.gd`. Record assertion summaries and inspect warnings and errors as well as exit status. Keep logs and source captures beneath `captures/`.

## Photo library, soundtrack and packaging

Run the media fixture from the source checkout with the following command. It uses isolated folders to check home and portable selection, original sample copies, existing photos, built-in fallback, both custom music folder names and playlist wrap.

```sh
MUSEUM_MUSIC_REVIEW=1 /Applications/Godot.app/Contents/MacOS/Godot --headless -s scripts/tools/test_museum_draft.gd
```

The menu and lifecycle fixtures cover offline license reading and headset menu navigation. The Python release tests exercise document packaging, bundled-media placement and preservation of visitor files through simulated exports. For a documentation-only change, check repository links, navigation within the packaged guides and the topic catalog. [Test inventory](agent_catalog.md)

## Desktop seating

Run `test_museum_seating.gd` headlessly to check that **E** animates the camera along a clear path, the player capsule stays at the approach, and seated look covers a half-circle around a fixed eye point. The source renderer captures the sitting and standing transitions, the forward view and both yaw limits for each furniture model. `MUSEUM_SEATING_CAPTURE_DIR` selects an output folder under `res://captures/`.

## Gallery geometry and rendering

For changes to walls, openings, trim or ceilings, cover the affected layout variants and heights. Check for overlapping exposed faces, Z-fighting, texture joins, backsides and gaps. Inspect junctions, reveals and corners from both accessible sides, at oblique angles and with small camera translations in the source GPU renderer before building. Use the gallery fixture for collision and circulation checks. See the [gallery guide](museum_draft.md) and [collection rooms](museum_annexes.md).

## Player handoff

After source verification, promote the macOS build for game changes. Erfan checks the packaged experience, physical controllers and headset. Describe a short repeatable scenario and the behavior to observe. Source tests use isolated save, photo and capture fixtures. The release procedure and cleanup rules are in the [development guide](development.md).

For a first-visit player check, use an empty test library. Choose **Open photos folder**, confirm the **Sample** album has 21 JPEGs, then choose **New visit → Start**. Add a personal image, start a second visit and check the count with **X**. Pause, change **Settings → Audio → Music**, and open **Credits & Licenses** to read a notice.

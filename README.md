# Museum of U

Walk through a museum filled with your own photographs. Start with the 21 pictures that come with the app, or bring an album of your own. Follow the Garden Lounge out to a reflecting pool and a woodland trail.

![Arrival Gallery with framed sample photographs, marble sculptures and a sunlit oak skylight](docs/images/readme-tour/arrival-gallery.jpg)

| Sculpture Hall | Afterimage Sky Lounge |
| --- | --- |
| ![Bronze and marble sculptures on stone plinths against terracotta walls](docs/images/readme-tour/sculpture-hall.jpg) | ![Lounge chairs beneath an oak ceiling overlooking the autumn ridge](docs/images/readme-tour/sky-lounge.jpg) |
| **Reflection Court** | **Forest Walk** |
| ![The pool reflecting the tall windows of the Garden Lounge](docs/images/readme-tour/reflection-court.jpg) | ![A gravel path through birches, ferns and sunlit woodland](docs/images/readme-tour/forest-walk.jpg) |

## Take your first walk

1. Unpack the download. On **macOS**, open **Museum of U.app**. You can move it into Applications. On **Windows**, extract the ZIP and keep **Museum of U.exe** and **Museum of U.pck** together, then open the executable. On **Linux x86-64**, extract the ZIP, open the extracted folder in a terminal and run `./"Museum of U.x86_64"`. Keep its PCK beside it.
2. Choose **New visit → Start**. The museum places sample photographs in an empty library, so you can explore right away.
3. Walk with **W A S D**, look around with the **mouse**, and press **Esc** to pause.

On a new visit, turn around in the Arrival Gallery and walk through the arch behind you. The left ramp descends to Aperture Court, where a palm grows beside a hardwood bench and one of your photographs hangs in a six-metre frame. Take the opening to the right of the photograph to reach the sculpture garden in Negative Court and the basement cinema. The right ramp from the entrance climbs to the Afterimage Sky Lounge. Pass through its far window wall and turn left around the bird photograph to reach Lantern Cinema and its 12 m screen. [Explore the Exposure Wing](docs/exposure_wing.md)

In the first Garden Lounge, follow the park-window wall to the open arch. A bronze spout feeds the pool just outside. Follow either end of the gravel path to the hardwood benches and animal sculpture in the clearing. Beyond the benches, you can leave the loop and wander among ferns, birches and firs. Both arms of the gravel loop lead back to the pool. [Outdoor courts and forest walk](docs/assets/museum/woodland.md)

## Hang your own photographs

Choose **Open photos folder** on the title screen. This opens the exact folder the museum is using. On a fresh installation, it’s in your home folder.

| Platform | Default photo folder |
| --- | --- |
| macOS and Linux | `~/Museum of U` |
| Windows | `%USERPROFILE%\Museum of U` |

Copy JPEG, PNG or still WebP images into that folder. Albums in subfolders work too. Start a **new visit** to pick up your changes. The museum reads your originals in place and keeps their proportions on the wall. Pictures are sorted by folder and filename, so `2.jpg` comes before `10.jpg`.

The **Sample** album is yours to keep or remove. Add at least one of your own photographs before removing it if you want to see only your collection. An empty library gets the samples again on the next visit.

If you already keep a `photos` or `Photos` folder beside the app, the museum uses it when you have no home library yet. On a Mac, place it beside the outer **Museum of U.app**. When updating a portable installation, keep that folder with the new app. [Photo library details](docs/museum_draft.md#start-a-visit-and-add-photos)

## Play your own music

1. On the title screen, choose **Open photos folder**.
2. Create a `Music` or `music` subfolder there and put your MP3s directly inside it.
3. Choose **New visit → Start**. Tracks play in filename order (`2.mp3` before `10.mp3`) and repeat. The two built-in tracks play if the folder has no playable MP3s.

Use **Settings → Audio → Music** to adjust or mute either soundtrack. New installations start at 20%. Music fades as you step outside and returns at the current point in the playlist when you come back in. [Custom music details](docs/museum_draft.md#bring-your-own-music)

## Controls and comfort

| Action | Keyboard and mouse | Controller |
| --- | --- | --- |
| Walk and look | W A S D and mouse | Left and right sticks |
| Sprint | Hold Shift | Hold L3 or LB / L1 |
| Open or close a service door | E | Y / Triangle |
| Sit or stand | E | Y / Triangle |
| Toggle the flashlight | F | X / Square |
| Pause | Esc | Start / Options |
| Take a screenshot | P | Back / Share |

In desktop mode, look at a nearby bench, chair or sofa and press **E**. The camera eases into the seat, where you can look 90° to either side. Press **E** again to rise and return to your approach point. [Seating controls](docs/controllers.md#sit-and-look-around)

Under **Controls & Comfort** you can adjust mouse sensitivity, field of view and head bob. Try the **Low** graphics preset for a smoother visit on a slower computer. [Full controls](docs/controllers.md) · [Settings](docs/settings.md)

For **Windows VR**, connect your headset and start its OpenXR runtime. Open the museum and choose **Enter VR** if the headset hasn’t entered automatically. [VR setup and controls](docs/vr.md)

## When you need help

- **A picture is missing.** Choose **Open photos folder** to confirm the location, then start a new visit. Convert HEIC or RAW pictures to JPEG. Images can be up to 64 MiB, 64 megapixels and 16,384 pixels per side. During a visit, press **X** to see how many photos loaded and how many files were skipped.
- **You found a problem in a gallery.** Look at it and press **B**. The app displays the location of a report with a screenshot. [Screenshots and bug reports](docs/bug_capture.md)
- **You want to see who made the museum assets.** Choose **Credits & Licenses** from the title screen or pause menu. You can read the credits and license texts offline.

[All project guides](docs/README.md) · [Running from source](docs/development.md)

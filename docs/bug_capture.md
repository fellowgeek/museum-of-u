# Screenshots and bug reports

Press **P** for a screenshot. Press **B** while looking at a problem to save a report with a screenshot, the gallery configuration and your exact camera pose. On a controller use **Back / Share** for a screenshot or both triggers together for a report. In VR use **Y** for a screenshot or **B** for a report.

The on-screen message gives the destination. By default, the game uses `screenshots/` and `bug-reports/` beside the app. When this location is read-only, as it can be after installing on macOS, captures go into the per-user **Photo Museum** data folder. A report contains `report.json`, `settings.json`, `screenshot.png` and `REPLAY.txt`. When sharing one, check the screenshot and file paths for personal information and describe what you expected to see. [Per-user folder locations](settings.md)

From a source checkout, open the same photo library and run Godot with `-- --replay-bug "/path/to/bug-report-001"`. Replay starts paused at the recorded pose. Press Enter to resume. A compatible generator and the original photos reproduce the visit layout. The soundtrack position, temporary interactions and rendering can differ.

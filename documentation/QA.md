# Milestone 1 • QA record

Godot 4.8.stable.official.6b1d9928d Standard, Windows, Vulkan Forward+, NVIDIA GeForce GTX 1650. The project loads in the graphical engine. The test harness runs the normal main scene with optional command-line arguments. Run these from the project directory with the Godot 4.8 executable on PATH.

```powershell
godot --headless --import
godot --headless --quit-after 1200 -- --verify
godot --headless --quit-after 850 -- --controls
godot --resolution 1920x1080 --quit-after 920 -- --capture
```

Check console output for PASS or captures finished and for errors. A quit-after timeout by itself is not a pass. The screenshots are written to captures/ and kept outside the asset pipeline. The harness advances the ship directly or positions it for scene comparisons. The voyage test separately exercises the passage with fixed steps.

## Evidence and observations

* Headless import and script validation, Vulkan launch and graphical capture all ran. Keyboard event checks cover F, Space, F4, F2 and Escape, followed by scene restart. A screenshot check caught and corrected the pause panel placement.
* A straight run with a ram every 4.5 seconds reached 171 m north, broke 104 cells, entered the wreck sequence and advanced through calm recovery. Sweeping the first 78 m again at the same heading produced zero further breaks. Isolating an interior site in a controlled graph test released one independent floe. The test also checks steering and impact against a dock.
* Four repeated ice resets showed static memory falling from roughly 87.7 to 87.6 MB in the headless test as pending nodes cleared. This is a short check, not a long-session soak. Audio voices now stop before scene replacement and application shutdown.
* A 1920 × 1080 launch request with Smooth at 1440 × 810 measured about 171 frames/s over 120 warmed harbor frames and 129 frames/s over an 85-frame scripted fracture segment. Harbor draw calls were around 519–541 and pack ice around 223. The latter sample advances the cutter twice per rendered frame. Individual Godot FPS readings around synchronous screenshot readbacks and PNG writes dropped into the 20s. These short samples do not establish sustained 60 FPS or 1% lows on a laptop. The window manager can constrain a windowed 1080p request to the usable desktop.
* Reviewed daylight, sunset, night, pack, whale, blizzard and wreck views along with the HUD and pause menu. The 40° fixed view puts the initial cutter near 12% of image width. The refinement pass softened sampling, added boughs and shore detail, lowered light spill, reshaped sheet edges, restored intact faces, improved visibility of the distress lamp and added windblown snow. The supplied atmospheric references guide color, haze and value separation. The camera stays elevated at sea.

## Current boundaries

This is a short, finite expedition. The latitude is illustrative. The game has no persistence across restarts. Routes and channels last within one run. F6 resets all seven local sheets. Shore collisions use sampled hull points against plan outlines. Small decorative rocks, skiffs and wildlife are not collision bodies. Loose shards use planar separation and limited lifetimes. Detached patches can drift through other formations and land. Sheet boundaries act as anchors and a cut must close within a sheet. Channel retracing on a different heading can widen the cut.

Water, aurora and light reflections are shader approximations. Wildlife follows scripted cycles, including simple perch and dive motions. The whale can clip the coast. The emergency light and environmental sequence support visual inspection by proximity. The audio is synthesized placeholder instrumentation with a master control. No listening test or speaker mix calibration is recorded. Photo mode hides UI and freezes gameplay, with residual shader animation. No alternate renderer or packaged Steam build was validated.

## Next work

1. Record frame-time percentiles on the target laptop during a longer manual run. Prioritize pooling spray emitters, incremental sheet mesh updates and a spatial broad phase for chips if those costs dominate.
2. Add hull sweeps, floe-to-shore contacts, cross-sheet connectivity and tests for irregular closed cuts. Test reverse maneuvers around docks and ram recovery with new players.
3. Refine the silhouettes and weathering of the cabins, winches and ship. Add authored animal transitions, spatial audio, richer ice recordings and separate effects/music levels before extending the route.

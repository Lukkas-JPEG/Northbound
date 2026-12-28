# Northbound

**A single-player Arctic icebreaking game made in Godot 4.8** · Playable prototype · Windows

[![The Last Harbor at night, with a lighthouse beam crossing the icebreaker’s path and cottage lights reflected in the water](captures/night.png)](captures/night.png)

Leave the fishing piers of **The Last Harbor** aboard a little red icebreaker. Find a line through the pack ice, build up speed and let the bow split the sheet. Turn back and the channel you cut is still there.

There’s no timer. Stay alongside the lighthouse for sunset, watch seals slip off the ice, or follow a distant horn north into a squall.

[Play the prototype](#play-the-prototype) · [Controls](#helm) · [Technical notes](#project-map) · [Testing and limitations](documentation/QA.md)

## A passage north

| The Last Harbor | Golden hour |
| --- | --- |
| [![Snow-covered cottages, piers and the lighthouse in daylight](captures/day.png)](captures/day.png) | [![Peach light and long shadows on the harbor snow](captures/gold.png)](captures/gold.png) |
| **Cutting a channel** | **The squall** |
| [![Fractures spreading out from the reinforced bow in pack ice](captures/pack.png)](captures/pack.png) | [![Windblown snow obscuring the passage between dark cliffs](captures/blizzard.png)](captures/blizzard.png) |

*Captured in Godot. Select any screenshot to see it at full size.*

- **Read the ice.** Thin sheets give way easily. Pack ice rewards momentum. Thick ridges can take several runs with the ram.
- **Make your own route.** Cut a closed loop within a sheet to free a drifting floe. Ease alongside it to push it out of your path.
- **Watch the light change.** An eight-minute day takes the harbor through blue shadows, golden light and moonlit water. Fog and wind change visibility and handling.

<details>
<summary>Beyond the ice · two encounter screenshots with spoilers</summary>

| The Silent Wreck | After the storm |
| --- | --- |
| [![A red distress light on a listing expedition ship in the fog](captures/wreck.png)](captures/wreck.png) | [![A whale surfacing alongside the cutter in open water](captures/wildlife.png)](captures/wildlife.png) |

Look for a blinking red lamp just east of the channel. Approach the vessel and wait for the wind to drop. The encounter unfolds without an interaction prompt.

</details>

## Play the prototype

1. Install [Godot 4.8 Standard](https://godotengine.org/download/archive/). The project uses GDScript and the Forward+ renderer.
2. Download the [source ZIP](https://github.com/Lukkas-JPEG/Northbound/archive/refs/heads/main.zip) and extract it, or clone the repository.

   ~~~sh
   git clone https://github.com/Lukkas-JPEG/Northbound.git
   ~~~

3. Import [project.godot](project.godot) in the Godot Project Manager, let the first import finish and press **F5**. No external assets or plugins are required.

**First trip:** The bow starts pointed at the lighthouse. Hold **A** for about a second to face north, then use **W** to pass between the headlands. The amber ring around the compass shows when the ram is ready again.

This milestone contains one short expedition. Cleared channels last until you reset the ice or restart. There is no save system, campaign or economy yet.

## Helm

| Input | Action |
| --- | --- |
| W / S | Ahead / astern, release to coast |
| A / D | Port / starboard |
| Space | Ram forward |
| F / H | Toggle headlights / blow horn |
| Mouse wheel | Zoom in or out |
| Escape | Pause, adjust master volume, resolution and contact shading, restart or quit |

Change bindings in Project Settings → Input Map. Smooth is the default, with 2× MSAA at 1440 × 810. Fine renders at 1920 × 1080. Soft is a lighter 960 × 540. Pixel modes use nearest sampling and subtle dithering. Settings are per session.

## Debug controls and photo mode

| Debug | Action |
| --- | --- |
| F1 / F2 | Performance line / hide all HUD |
| F3 / F4 | Advance hour preset / override automatic weather until restart |
| F6 | Regenerate the expedition ice, including previous channels |
| F7 | Jump to the storm approach |
| F9 | Reveal fracture edges |
| F10 | Freeze and hide the HUD, press again to return |

F5 and F8 remain editor commands. For a moving screenshot without the overlay use F2. Use F10 for a still composition. Shader time can continue while simulation is paused.

## Project map

* [scenes/main.tscn](scenes/main.tscn) combines the landscape viewport, display texture and Climate. Select Climate to edit the two light gradients and day length. [scenes/world.tscn](scenes/world.tscn) contains the fixed orthographic camera. The harbor and actors are assembled at runtime.
* [scripts/core/main.gd](scripts/core/main.gd) connects the systems. Model batches procedural faces by material. Harbor owns the seeded coastline, collision outlines and buildings. The wildlife, atmosphere, audio, ship and interface each run in separate components.
* [resources/kittiwake.tres](resources/kittiwake.tres) tunes engine and ram response. Bow, Bridge and Stern markers on the hull provide equipment anchors.
* [scripts/ice/field.gd](scripts/ice/field.gd) clips jittered Voronoi sites, caches the shared edges, then deforms the completed sheets. Only impacted sheets are rebuilt. Flood filling the changed sheet releases interior islands. A capped pool reuses fragment nodes. Loose pieces bob, repel one another, then sink or recycle with distance. Split cells remain absent until reset or restart.
* [shaders/water.gdshader](shaders/water.gdshader) uses scene depth, directional ripples, light positions and ship state. ice.gdshader adds wind-scoured snow. veil.gdshader adds atmospheric depth cues and snow over the 3D surface. print.gdshader handles optional quantization independently of the HUD.
* Audio is synthesized in memory. No third-party game art, music or code is required.

See [QA and scope](documentation/QA.md) for repro steps, performance observations and next work.

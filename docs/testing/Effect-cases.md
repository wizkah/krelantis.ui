# Runtime effect cases

Use the Effects page with the installed module. The
[effect settings contract](../design/Effects.md) defines ranges and
defaults. For each policy change, restore the previous policy and check
that the requested settings take effect again.

| Input and expected result | Effects Off | Reduced Motion |
|---|---|---|
| In Cinematic, drag **Glow intensity** from 0.3 to 0.8. The glow follows the drag with the same layer. | Static surface. No glow layer. | The static glow remains available. |
| Change **Scanline spacing** and **Scanline strength**. The signal surface changes without distorting labels. | Static surface. | The static scanlines remain available. |
| Change **Band speed** while a band is rolling. The new speed applies without restarting the sweep. Zero stops it. | No band or frame animation. | No decorative band or frame animation. |
| Switch Balanced → Cinematic → Off → Balanced. Check the visible surface, state of optional resources and control operation. | Release optional materials, textures and animation. | Use the profile's static effects. |
| Toggle Scanlines, Rolling band, Glow and Refraction individually. Check that the other effects and parameter values are retained. | Store the choices for the next supported profile. | Store the rolling band choice for later and apply the static switches immediately. |
| Drag **Glow resolution** across multiple steps and release. While dragging, the handle previews the next size. On release the layer uses the committed size. Arrow keys commit each step. | Keep the committed size for the next Cinematic session. | The static glow uses the new size when available. |
| Open **Preview dialog material** in Cinematic. Change the supplied scene behind the dialog and check the sampled surface. | Static frame and modal scrim. | The host scene remains visible through the static distortion. |
| Hide, minimize and restore a view with effects active. Check resource release and restoration using the requested settings. | Keep the static frame. | Restore only static effects. |
| Open the **Grid** section. Select Static, then GPU in Balanced. Change spacing, both opacities and the major interval while the grid is visible. Zero interval leaves only minor lines. | An enabled grid uses the static path. Grid Off releases it. | The stationary grid remains visible. |
| Select Global, Local and Anchored. Toggle **Offset preview** and compare the panel against the scene lines. Global and Local retain the scene phase, while Anchored moves with the panel. **Reset grid** restores the original values and alignment. | The same alignment and reset apply to the static grid. | The same alignment and reset apply. |
| Open the **Light** section. In Balanced, switch on ambient lighting, dynamic light and bloom. Change light strength and bloom radius and intensity and compare the falloff beyond the emission strips. Drag **Bloom resolution** and release to apply the new capture size. | No light, emission capture or blur passes. | Static light and bloom remain. |
| Enable **Bloom** in Balanced, then visit **Grid**, **Signal** and the **Key-value** page. Check the light around headings and values. Compare with Bloom disabled. The glyphs keep their shape and the scene backdrop stays available throughout the Effects sections. | Plain text and static frames. | Text and scene bloom remain stationary. |
| In **Light**, choose Cinematic with the Blue family. Check the preset values 0.9, 14 px and 0.5. Toggle **Streak** to isolate the horizontal highlight, then adjust **Frequency**. | The buttons update the plain display. | The additive bloom and the stationary streak follow the changing value. |
| In **Character**, change **Character strength** and switch colour families. The frequency readout stays in place. Turn Blue Streak off and check that Violet retains its own setting. Enable Violet Depth and adjust its grid spacing. | Settings are retained and the underlying controls work. | The stationary effects remain available. |
| Enable Green Pulse and Lock effect, Amber Grain, Measuring line and Focus sweep, or Red Contrast pulse on the Character preview. Use the event button for the applicable family. | No decorative signal effects. | Green Lock can fade in place, Amber Grain remains, and moving effects are suppressed. |
| Select Red in **Character**. Compare Flicker, Idle interference and Error interference independently. Use **Raise error** and check the short displacement and the updated error count. | Only the status changes. | Only the status changes. |
| Open **CRT** and enable CRT. In Blue or Red use **Lose sync**. In Green use **Step signal** to see a fading trace. In Amber use **Step signal** and watch the raster build and scan beam. | The waveform updates directly. | Green keeps its afterglow. HSync, raster build and the scan beam are paused. |
| In Violet toggle Shadow mask and Colour fringing. Drag **CRT strength** between 0 and 1.50 and **Panel amount** between 0 and 2.00. Turn Panel CRT off and compare the heading and buttons against the chart. The chart retains its CRT and the panel controls retain their positions. | Optional passes are released. | The stationary effects remain available. |
| In Amber switch **CRT** and **Panel CRT** on independently. On the chart, compare rows beside the trace. Verify that Signal scanlines and the Character strength are unaffected by either switch. Cycle the family and compare the chart fill. | The chart keeps its family tint. | The family tint, independent switches and stationary CRT shading remain available. |
| On the Glass tab enable transparency, blur, dispersion and parallax. Move the pointer across the preview. Switch to software rendering and compare the preview's translucent tint. | The frame uses its normal surface. | Blur and dispersion remain with a scene source. Parallax is centred. |
| Launch the Gallery and check Cinematic and GPU grid. In Interference, check the Event and Continuous master switches, then trigger Event over the light Continuous noise. Set each group's Interference, Noise and Scan sweep switches and sliders. Turn each master off and on and verify its values and the other group's activity. | No signal effects. | Continuous noise stays stationary and the disturbance and sweeps stop. |
| In Cinematic select Violet and open Character. Move the pointer across the preview. Change **Parallax strength** between 0 and 12 and compare the grid, middle plate and body against the stable header. | The panel is stationary. | The layers centre. |

Repeat with the Qt Quick software backend and operate controls with
the pointer and keyboard. See [Gallery verification](Gallery.md) for
the renderer, environment and recorded coverage.

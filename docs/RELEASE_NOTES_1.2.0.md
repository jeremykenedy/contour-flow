# Contour Flow 1.2.0

Light moves across raised ridges, recessed basins and a rolling coastline. Each scene runs offline without text or overlays.

## Upgrade guide

Update 1.0.0 or 1.1.0 in place with the signed APK. Android API 23 and OpenGL ES 2.0 are required. Download both release assets into one directory and replace TV_IP with your device address.

```sh
shasum -a 256 -c contour-flow.apk.sha256
adb -s TV_IP:5555 install -r contour-flow.apk
```

Open Contour Flow and select **Open full-screen preview**. Check that the terrain moves and Back returns to the app. All seven settings and random choices carry over. No migration, separate assets, configuration, permission or cache changes are required. To roll back, choose a different saver first and record the options. If Android blocks downgrades, uninstall Contour Flow, install the signed 1.1.0 APK and restore the options and system selection manually. Uninstalling clears app data.

## Breaking changes

None. The package, settings provider, default values and DreamService are unchanged.

## Major changes

The renderer now raises the terrain into a depth-tested surface. Moving highlights follow slopes, while contours pick up light along their edges. Preview and idle mode share the same scene. Drivers without sufficient fragment precision or support for the mesh shaders keep the previous rendering path.

## Minor changes and fixes

Changing speed now affects future movement without repositioning the scene. The system preview tile shows the new terrain.

## Verification

Local tests, coverage, style, documentation and signed and unsigned builds passed. A Google TV API 34 emulator ran the normal idle Dream at 1080p. An API 28 Fire TV displayed the live preview at about 34 FPS in two short samples. Three Fire TVs retained their saved choices and timers. Native 4K and sustained performance remain unverified.

[Gallery](https://github.com/jeremykenedy/contour-flow/blob/v1.2.0/docs/ARTWORK.md) | [Settings](https://github.com/jeremykenedy/contour-flow/blob/v1.2.0/docs/CONFIGURATION.md) | [Compare v1.1.0 to v1.2.0](https://github.com/jeremykenedy/contour-flow/compare/v1.1.0...v1.2.0)

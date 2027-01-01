# Extending Forever Battleground Alerts

The TOC defines the load order. Each Lua file receives the same addon-private table as its second argument. Core/Init.lua creates registries and transient state. Core/Settings.lua validates persisted settings at login, after registration.

## Add a theme

Create Themes/Moonlight.lua with the following contents.

```lua
local _, F = ...
F:RegisterTheme("moonlight", {
    name = "Moonlight",
    inherits = "gold",
    palette = {
        normal = {.65, .80, 1},
        hover = {.85, .96, 1},
    },
    colors = {text = {.83, .91, 1}},
})
```

Add `Themes/Moonlight.lua` on its own line immediately after `Themes/Ornate.lua` in the TOC. The options panel builds the dropdown from registration order. Use a stable unique ID and load parents first. Missing parents and duplicate IDs raise a load error. Existing players keep their saved choice. An unrecognized saved ID falls back to Engraved Gold.

- UI/ThemeManager.lua copies nested tables at load time. Override only the properties that differ. Use complete RGB triplets with channels from 0 to 1.
- Inherit gold or ornate for tinted artwork. The palette keys are normal, hover, selected, incoming, omw, clear and dimmed. UI/VisualState.lua owns priority and interpolation. The colors table controls text and wedge feedback separately.
- Use icons keyed by the objective's symbol name for full texture paths. For example, `icons = {Corn = F.art.."FarmCorn"}` overrides Farm. Set tint to false for a full-color set. The default iconSize is 26 and labelSize is 12 for capture maps.
- Optional `factionSuffixes` maps Alliance and Horde to suffixes appended to each face basename. Supply complete textures for each map and faction. The unsuffixed face is the fallback.
- Set `factionSuffixes=false` on a child theme with fixed face names to disable inherited faction selection. See the two fixed variants in Themes/Ornate.lua.
- Faces are indexed by geometry suffix (AB, "4", WSG). Values and center are texture basenames within Art/. Match the existing angular divisions and radii. Decorative graphics never change secure selection.
- New themes need no renderer or settings edits. Test the panel at the smallest supported UI scale when adding many choices.

## Add a battleground

Use Battlegrounds/ArathiBasin.lua as a capture-map example. Register its module after the existing maps in the TOC. Each objective row contains the full name, display label, symbol key and optional aliases. The order matches the hit indices. Use verified map IDs and a unique name fallback. The test-map buttons currently share a single row, so review available width and update slash help for additional maps.

An existing mode can reuse its geometry, masks and face suffix. A new sector layout requires coordinated changes to Core/Geometry.lua, the artwork and parity tests. A new game mode may also require message, parser, timer and secure-action changes. Keep those changes outside theme definitions.

## Test and release

From the directory containing ForeverBattlegroundAlerts, run `texlua ForeverBattlegroundAlerts/Tests.lua`. The harness reads the TOC and injects an extra test theme before options load. It is absent in-game. Verify the five built-in choices, preserved settings, previews, active reports, cancellation and combat transitions in the Forever client before release.

Art/Drawing.lua supplies offline TGA utilities. See README.md for generator commands. Keep generators and tests out of the TOC. Package the addon directory with its module subfolders, textures and TOC, excluding .git.

# Agent guidance

## Project

Forever Battleground Alerts (FBA) is a lightweight Lua addon for World of Warcraft: Forever. It currently supports Arathi Basin (AB), Battle for the Darkspear Islands (DI) and Warsong Gulch (WSG). Preserve the single left-button drag gesture. Right-button drag moves the wheel when unlocked and out of combat. Test mode defaults to private output.

The TOC targets Forever interfaces 16001 and 16002. Check the current Forever client/API before changing compatibility declarations. Runtime code must remain compatible with WoW's Lua 5.1-derived language environment. Do not require libraries, external services, or another addon.

## Layout

| File | Responsibility |
| --- | --- |
| ForeverBattlegroundAlerts.toc | Metadata, SavedVariables, runtime load order |
| Core/ | Initialization, settings, shared geometry, secure actions, reports, callouts and events |
| Battlegrounds/ | One registration per map with objective names, aliases, IDs and geometry |
| Themes/ | Data-only visual definitions, with parent themes loaded before their children |
| UI/ThemeManager.lua and UI/VisualState.lua | Theme registration, inheritance and visual state selection |
| UI/Surface.lua, UI/Wheel.lua and UI/Renderer.lua | Secure surface, input lifecycle and shared rendering |
| UI/Options.lua | Settings, test controls and slash commands |
| DEVELOPMENT.md | Extension guide and release checks |
| Art/ | Original wheel textures, focus overlays and offline generator |
| Tests.lua | Offline Lua harness (excluded from TOC) |
| README.md | Installation, operation and in-client test checklist |
| GLOSSARY.md | Game terms, project state and API/function reference |
| CHANGELOG.md | User-facing version history |

## Extension rules

- Keep gameplay and secure actions shared. Never copy a handler into a theme or branch on theme IDs in the renderer.
- Inherit shared artwork and palette values. Register themes in TOC order before the options panel is built.
- Keep map IDs, names and objective aliases in Battlegrounds/. Keep visual-only changes independent of hit geometry.
- Preserve existing saved IDs. Run regression tests across every registered theme, including the offline-only extension example.
- Keep the changelog, glossary and developer guide current when changing extension points.

## Secure execution and combat

- All live and public test callouts must be deliberate player-initiated secure macro actions. Never replace the click with automated SendChatMessage, synthetic clicks, timers, or insecure fallbacks.
- Prepare allowed macro strings outside combat. The wrapped secure OnClick pre-body selects a prebuilt macro from attributes. The post-body removes temporary macro attributes and reports the attempted action.
- Do not change protected frame anchors, size, visibility, click registrations or ordinary secure attributes from insecure Lua during combat lockdown. Visual regions and local alert state are independent.
- When a protected layout becomes stale during combat, suppress the old wheel and place an independent unprotected mouse shield above it until the deferred refresh. Never anchor the shield to the protected wheel. Validate this behavior in the client.
- A valid release is an attempted callout. It does not prove chat delivery. Do not describe visual feedback or a local alert as a delivery acknowledgement.
- Invalid presses/releases and boundary dead zones must never announce. New down-strokes replace the prior secure held state. Handle canceled/off-widget releases and simultaneous mouse buttons.
- AB objective order is clockwise from north (Stables, Gold Mine, Farm, Lumber Mill), then center (Blacksmith). DI uses clockwise diagonal quadrants from northeast, then center (Mid Flag). WSG has six equal wedges around a single Mid center, clockwise from north: Our Roof (6), Our Ramp (1), Enemy Ramp (2), Enemy Roof (7), Enemy Tunnel (3), Our Tunnel (4), plus Middle (5). The F.wsgSectorDest mapping is shared by model, secure hit testing and artwork. Keep visual and secure hit testing in sync. Use the same integer vectors, squared-radius thresholds, angular gap and destination ordering in both paths. Run geometry parity tests for any changes.
- WSG destination labels, count backgrounds and carrier text use separate visual rows; keep Mid centered and use text-width-aware FC/EFC placement. Run the report bounds and simultaneous-report tests for both factions after visual changes.
- Position lock defaults to disabled. Manual movement is out-of-combat only. Do not use StartMoving on the protected wheel.

## Chat and map detection

- Live output uses instance chat (/i). Private and simulated tests never send chat. Say, Party and Raid are explicit test choices with a TEST prefix. Validate group availability and return to local output on group loss.
- Accept only readable, unambiguous callouts. Check potentially secret data with F.public before string operations or comparisons.
- Alerts represent reports of enemy activity. In AB/DI, CLEAR removes a selected local alert and attempts an all-clear callout. CLEAR to SILENT resets local alerts without sending. In WSG, action 6 is the red Horde flag, action 7 the blue Alliance flag. Map flag ownership to EFC/FC using F.playerFaction before preparing macros. Do not permit flag-to-flag SILENT gestures in WSG. Track one report per physical flag independently of incoming counts, with a separate WSG duration.
- Map detection requires a PvP instance and uses UiMapID 1461 (AB), 2524 (DI), 1460 (WSG), AB instance ID 529, WSG instance ID 489, then English names. UiMapID, instance ID and Area ID are distinct. Verify new IDs against Forever data and in-game diagnostics.

## Development and release checks

- Run texlua ForeverBattlegroundAlerts/Tests.lua from the containing directory. It mocks secure dispatch and protected mutations in combat. It does not emulate Blizzard's actual secure environment, networking, rendering or server chat policy.
- Add regression cases for bugs, including boundary coordinates, parsing variants, group changes, missed releases, combat transitions and SavedVariables migration.
- Regenerate deterministic assets with texlua ForeverBattlegroundAlerts/Art/GenerateArt.lua only when modifying artwork. Use texlua ForeverBattlegroundAlerts/Art/GenerateIcons.lua for the objective symbols (Inkscape and ImageMagick). Use texlua ForeverBattlegroundAlerts/Art/GenerateThemes.lua for the Classic corn and Ornate wheels. Keep theme changes outside combat and preserve hit geometry. Do not include developer scripts in the TOC.
- The /fba command is retained. The new SavedVariables table is ForeverBattlegroundAlertsDB; ForeverBattleAlertsDB is declared only to import a manually copied legacy settings file and is cleared after initialization. Do not remove compatibility without documenting the upgrade path.
- Keep README.md and GLOSSARY.md current. Update CHANGELOG.md and the TOC version for releases. Keep the /fba status version in UI/Options.lua synchronized.
- Release the ZIP with one top-level ForeverBattlegroundAlerts/ directory. Ensure the TOC, runtime Lua and all referenced textures are present.
- Validate secure gesture and chat delivery in the Forever client both outside and during combat before claiming full compatibility. See README.md.

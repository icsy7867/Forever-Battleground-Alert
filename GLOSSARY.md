# Glossary

## Game and callout terms

| Term | Meaning |
| --- | --- |
| WoW Forever | World of Warcraft: Forever client and ruleset targeted by this addon. |
| FBA | Forever Battleground Alerts, the addon. |
| BG / battleground | Instanced PvP match. FBA supports AB, DI and WSG. |
| AB / Arathi Basin | Five capture objectives in map-oriented positions: Stables (ST) north, Gold Mine (GM) east, Farm south, Lumber Mill (LM) west, Blacksmith (BS) center. |
| DI / DSI / Darkspear Islands | Four bases: Abandoned Tower, Ruins, Camp, Shipwreck Cove; plus Mid Flag in the center. |
| WSG / Warsong Gulch | 10v10 capture-the-flag battleground. The wheel represents our tunnel/roof/ramp on the top half, enemy tunnel/roof/ramp on the bottom half and a single Mid circle. |
| FC / EFC | Our flag carrier (friendly runner with the enemy flag) / enemy flag carrier (opponent carrying our flag). |
| Blue / red flag | Physical Alliance / Horde flag, respectively. Which team carries it depends on the player's faction. |
| PvP | Player versus player. |
| INC / incoming | Reported enemies approaching an objective. Digits 1–5+ represent the reported count. |
| OMW | On my way. Announces an intended destination. |
| CLEAR | Reports the selected objective as safe and deletes its local alert. |
| SILENT | Replaces OMW while CLEAR is held. Releasing CLEAR over it resets all local alerts without a chat announcement. |
| Alert | Local record of a report with a count or warning marker and timestamp. FBA does not detect enemy units. |
| Instance chat / /i | Chat to the instanced group, used for live battleground callouts. |
| Party / /p, Raid / /raid, Say / /s | Explicit public test output channels; Party/Raid require a corresponding group. |
| LOCAL | Private test output, printed only to the player's client. |
| Player class | WoW class (e.g. Druid, Warrior). FBA is class- and specialization-independent. |
| UiMapID | Map UI identifier returned by C_Map.GetBestMapForUnit; AB 1461, DI 2524, WSG 1460. |
| Instance ID | Instance/map identifier returned by GetInstanceInfo; AB 529 and WSG 489. Distinct from UiMapID and Area ID. |
| Area ID | Zone/subzone identity in game data. Distinct from UiMapID and instance ID. |

## WoW Lua and frame terminology

| Term / API | Meaning and usage |
| --- | --- |
| Lua | WoW addon scripting language. Runtime code uses the client-compatible Lua 5.1 subset. |
| Frame, Button, Slider, CheckButton | WoW widget classes. Button handles click input; Slider and CheckButton are settings widgets. |
| FontString / Texture | Text and image regions attached to a frame. Their alpha/color may be changed independently of action configuration. |
| UIParent | Root UI frame used for wheel, settings and shield positioning. |
| TOC | Addon metadata and ordered runtime file list. |
| SavedVariables / ForeverBattlegroundAlertsDB | Client-persisted table of settings, sanitized by F.settings. The legacy ForeverBattleAlertsDB global can be imported when the old SavedVariables file has been copied to the new addon filename. |
| SecureActionButtonTemplate | WoW template executing permitted protected actions from hardware clicks. |
| SecureHandlerBaseTemplate | Template for restricted snippets and frame references. |
| Protected frame | Frame whose action attributes and layout operations are restricted during combat. |
| Combat lockdown / InCombatLockdown() | State in which insecure addon execution may not reconfigure protected frames. Different from being in a PvP match. |
| SecureHandlerWrapScript | Attaches restricted pre/post snippets to a widget handler. FBA wraps OnClick. False pre-return suppresses the original action; non-nil message enables the post-body. |
| OnClick(button, down) | Button script called for registered press/release directions. FBA registers LeftButtonDown and LeftButtonUp. |
| OnMouseDown / OnMouseUp | Mouse widget callbacks. FBA uses the right-button callbacks for movement; the secure wrapper owns callout selection. |
| OnUpdate | Repeating callback used for pointer tracking, missed release detection, alert aging and opacity. |
| GetCursorPosition() | Screen cursor coordinates. Convert using GetEffectiveScale before normalization. |
| self:GetMousePosition() | Restricted frame-handle method for normalized cursor position. Exact availability in Forever needs live verification. |
| IsMouseButtonDown() | Polls physical button state. Detects missed releases. |
| SetAttribute / GetAttribute | Secure button action data. Outside combat, insecure code may prepare attributes; restricted snippets select the action. |
| type1 / macrotext1 | Left-click action type and macro text. Set for valid public releases and cleared in the post-body. |
| ready / held / diagonal / isWSG / flagReady / lineA_D | Secure attributes for wheel availability, chosen action, map shape, WSG mode, known faction and prebuilt action/destination macros. A and D are numeric indices. |
| CallMethod | Restricted frame bridge to an ordinary Lua method. Used for visual Begin, Cancel and Commit notifications. |
| Secret value / issecretvalue | Client-protected data that cannot safely undergo ordinary comparisons or string operations. F.public returns nil for secret values. |
| GetInstanceInfo / GetRealZoneText | Instance type, identity and fallback English zone name. |
| C_Map.GetBestMapForUnit / GetMapInfo | Current UI map identifier and parent map metadata. |
| PLAYER_ENTERING_WORLD / PLAYER_LEAVING_WORLD | World transition events used to reset alerts and refresh/suppress layouts. |
| PLAYER_REGEN_DISABLED / PLAYER_REGEN_ENABLED | Entering/leaving combat events. Stop movement and apply deferred secure configuration. |
| GROUP_ROSTER_UPDATE | Group change event used to invalidate inaccessible test channels. |
| CHAT_MSG_* | Group/instance chat event family; readable live messages may update local reports. |
| SOUNDKIT / PlaySound | Built-in UI feedback sound identifiers/playback API. No audio assets are shipped. |

## FBA-specific functions and state

| Symbol | Purpose |
| --- | --- |
| F | Addon-private namespace provided to each TOC-loaded Lua file. |
| F.actions / F.maps / F.prefix | Action labels, objective data and command prefixes. Destination order must match geometry. |
| F.defaults / F.ranges / F.settings | Defaults, numeric bounds and SavedVariables migration. |
| F.vector / F.hit | Integer-vector-derived positions and normalized cursor hit testing. F.hit returns 0 (cancel), 1–7 (action), or 8–12 (AB/DI destination), or 8–14 (WSG destination). |
| F.click / F.clickPost | Restricted OnClick pre/post snippets. Same geometry as F.hit. Select a preprepared macro on release and clear temporary attributes. |
| F:RegisterTheme / F.themeOrder | Registers a visual definition, copies parent values and records dropdown order. |
| F:RegisterBattleground / F.mapOrder | Registers map metadata, objective rows and test button order. |
| F.state | Transient gesture, movement, notification and report state shared by the runtime modules. |
| F.iconState / F.tintObjective | Choose a visual state and apply its theme color using the alert age. |
| F.prepareActions / F.clearSecure | Set up the protected macro choices and clear temporary attributes outside combat. |
| F.themes / F.db.theme | Saved wheel style. Classic uses full-color icons, Engraved Gold and the three Ornate options use tinted silhouettes. Fixed red and blue styles affect artwork only. |
| F.message | Builds one incoming, all-clear, OMW or WSG flag carrier message. |
| F.playerFaction / F.flagFaction / F.flagName / F.flagAction | Read the player's faction safely, map actions to physical flags and resolve friendly/enemy carrier meaning. |
| carriers / setCarrier | Independent recent WSG report per physical flag; newer reports replace the old location. |
| wsgDuration | Separate WSG report expiration setting (default 15 seconds). |
| F.parse | Conservatively extracts one location and count (or false for clear). |
| F.context | Detects supported PvP maps and returns kind, name, instance ID and UiMapID. |
| F.canOutput | Checks availability of private/public test channels. |
| F.refresh / F.redraw | Apply secure map, scale/channel configuration outside combat; refresh visual-only settings and alert appearance. |
| F.testMode / F.simulate | Select/stop test map/output; locally generate incoming, multiple, clear or reset simulation. |
| F.key / F.test / F.output / F.pending | Configured map, requested test map, test output and deferred configuration flag. |
| wheel:Begin / wheel:Commit / wheel:Cancel | Visual callbacks from the secure snippet. Commit updates state after valid local action or attempted macro dispatch. |
| active / held / hover | Active report records, currently dragged action and visual hovered hit index. |
| setAlert / ageAlerts / paint / applyAlpha | Update reports, expire reports, render interface and choose opacity. |
| moving / suspended / shield | In-progress movement, suppressed stale layout, independent mouse-blocking frame during deferred refresh. |
| Dead zone | Non-selectable space between radial sections or rings, preventing ambiguous releases. |
| Flash / focus mask | Brief completion border or thicker bright selected-destination overlay. |
| Offline harness | Tests.lua exercises Lua and compiled snippets using mock WoW widgets. It is not a running WoW client. |

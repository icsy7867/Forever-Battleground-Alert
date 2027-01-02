# Forever Battleground Alerts

**Quick, visual PvP battleground communication for World of Warcraft: Forever.**

Forever Battleground Alerts is a compact, map-oriented radial interface that lets you communicate with your team using a single left-button click-and-drag gesture. Call out incoming enemies, tell teammates where you're headed, mark a location clear, or report a flag carrier's route without typing a message during a fight.

The addon supports Arathi Basin, Battle for the Darkspear Islands, and Warsong Gulch. It automatically appears when you enter one of these battlegrounds and disappears when you leave. It works with any player class and does not require other players to install the addon: live callouts use ordinary instance chat.

## Wheel themes

Open `/fba` outside combat and select **Wheel theme** near the bottom of the panel. Try `/fba test ab`, then switch themes to preview the same map with your active reports. The selection is saved account-wide. **Restore defaults** returns to Engraved Gold.

| Theme | Appearance |
| --- | --- |
| Classic | The original bronze wheel with full-color game icons and the golden corn at Farm. Indicators and counts show incoming reports. |
| Engraved Gold (default) | The bronze wheel with transparent gold symbols that change color as you interact. |
| Ornate (Auto) | Engraved symbols with a blue Alliance or red Horde outer ring, matching jewels and brass dividers. Each faction uses a single texture at every opacity. The split-color ring remains when faction data is unavailable. |
| Horde Ornate | Always use the red ring and jewels, regardless of your faction. |
| Alliance Ornate | Always use the blue ring and jewels, regardless of your faction. |

All themes share the same targets, gestures, and messages. In Warsong Gulch, your actual faction always determines FC and EFC, even when you choose the opposite color. Ornate adds the decorated rim and dividers to that layout too.

## Engraved Gold and Ornate icons

Arathi Basin and Darkspear Islands use matching gold symbols with transparent backgrounds. Stables uses a horseshoe, Gold Mine uses crossed picks, Farm uses corn, Lumber Mill uses a stack of logs and Blacksmith uses an anvil. Darkspear uses a tower, broken columns, a campfire, an anchor and a flag.

Hovering over an idle location brightens it to parchment. During a drag the target turns bright gold and idle alternatives dim. Incoming reports turn red-orange and gradually return toward gold when fading is enabled. CLEAR flashes green and OMW flashes blue. An existing incoming report returns after the OMW flash. Counts and wedge highlights remain visible independently of the icon color. Warsong Gulch retains its faction colors.

## Installation

1. Close World of Warcraft: Forever.
2. For the packaged ZIP, extract the included `ForeverBattlegroundAlerts` folder into `Interface/AddOns/`. For a GitHub source download, rename the extracted folder containing the TOC to `ForeverBattlegroundAlerts` and place it in the client's `Interface/AddOns/` directory.
3. Confirm the following folder structure (avoid double nesting):

   ```
   Interface/
     AddOns/
       ForeverBattlegroundAlerts/
         ForeverBattlegroundAlerts.toc
         Core/
         Battlegrounds/
         Themes/
         UI/
         Art/
         README.md
   ```

4. Start the client, check that **Forever Battleground Alerts** is enabled on the AddOns list, and log in.
5. Type `/fba test ab` to try a private test before entering a battleground. Use `/fba off` to end the test.

### Upgrading from Forever Battle Alerts (0.3.2 or older)

Version 0.3.3 changes the addon name, installation folder, TOC, and settings filename. The `/fba` command remains unchanged.

- With the game closed, move the old `Interface/AddOns/ForeverBattleAlerts/` folder out of the AddOns directory. Do not run both versions together.
- Install the new `ForeverBattlegroundAlerts/` folder as described above.
- **Optional: keep your old settings.** Before starting the game, locate your account's `WTF/Account/<account>/SavedVariables/` directory. Copy `ForeverBattleAlerts.lua` to `ForeverBattlegroundAlerts.lua` in the same directory if the new file does not already exist. Keep the original as a backup. The addon imports the old settings table from that copied file; no edits to its contents are needed. If the new file already exists, keep it unless you deliberately want to replace its settings.
- Without this copy, the renamed addon starts with default settings. WoW uses the addon folder name to locate its saved settings, so the old file is not automatically loaded by the renamed addon.

## Quick start: how to click and drag

The wheel has two areas: an **outer action ring** and an **inner destination area**.

To announce **3 incoming to Farm** in Arathi Basin:

1. Move your pointer onto **3** in the outer ring.
2. Press and **hold the left mouse button**. Do not release yet.
3. While holding the button, move the pointer to **Farm** at the bottom of the inner area.
4. Release the left button over Farm.

The selected number and destination highlight while you drag, and a message preview appears below the wheel. The callout is attempted **on release**, not on the initial press. No confirmation button or second click is needed.

```text
Hold 3 (outer ring)  -->  Drag to Farm (inner area)  -->  Release
                                                        3 incoming Farm!
```

The wheel briefly highlights the completed action. Incoming reports stay highlighted for the configured alert lifetime, with their count displayed on the location.

### Cancelling a callout

If you choose the wrong number or change your mind, drag outside the wheel or into a gap between sections and release. A press and release without selecting a destination does not announce anything. In the capture-point modes, the deliberate CLEAR-to-SILENT gesture described below is the one exception to the normal destination rule.

### Moving the wheel

Left-drag is for callouts; right-drag is for repositioning:

1. Type `/fba` to open settings.
2. If **Lock wheel position** is checked, uncheck it. It starts off on fresh installs.
3. Outside combat, hold the **right mouse button** on the wheel, move it to your preferred location and release.
4. Enable **Lock wheel position** if you want to prevent accidental repositioning.

The position is remembered. Manual movement and resizing are restricted during combat, but an already configured wheel is intended to remain available for callouts.

## Supported battlegrounds

### Arathi Basin and Battle for the Darkspear Islands

Both capture-point battlegrounds have seven actions on the outer ring and five destinations in the center area.

| Outer action | Meaning | Example (Arathi Basin) |
| --- | --- | --- |
| 1, 2, 3, 4, 5+ | Report the approximate number of incoming enemies; 5+ means five or more. | Hold 5+, drag to Stables, release: `5+ incoming Stables!` |
| OMW | On my way: tell the team where you are going. | Hold OMW, drag to Gold Mine, release: `OMW to Gold Mine!` |
| CLEAR | Announce an all-clear and remove that location's local incoming alert. | Hold CLEAR, drag to Lumber Mill, release: `Lumber Mill all clear!` |
| SILENT | While holding CLEAR, the OMW section changes to SILENT. Drag to SILENT and release to remove all local reports without sending chat. | Useful for clearing outdated information from your own wheel. |

Holding CLEAR emphasizes currently reported incoming locations. Releasing CLEAR over one location only clears that location; SILENT clears the entire local wheel. Neither action detects whether enemies are actually gone.

**Arathi Basin layout**

| Position | Location (wheel label) |
| --- | --- |
| North / top | Stables (ST) |
| East / right | Gold Mine (GM) |
| Middle | Blacksmith (BS) |
| West / left | Lumber Mill (LM) |
| South / bottom | Farm |

**Darkspear Islands layout**

| Upper left | Upper right |
| --- | --- |
| Shipwreck Cove | Abandoned Tower |
| Camp (lower left) | Ruins (lower right) |

The Mid Flag is in the center. The same left-drag actions work on all five destinations, for example `3 incoming Ruins!` or `Camp all clear!`.

### Warsong Gulch

Warsong Gulch is a capture-the-flag battleground. Its wheel uses the same incoming enemy-count actions, but replaces OMW and CLEAR with blue and red flag actions.

Route names fill their wedges while idle. An incoming count or flag carrier report makes just that route name more compact until the report clears or expires. Mid stays centered.

There are seven destinations, oriented relative to your team:

| Left | Center | Right |
| --- | --- | --- |
| Our Tunnel | Our Roof | Our Ramp |
| | Mid | |
| Enemy Tunnel | Enemy Roof | Enemy Ramp |

Each roof has a dedicated wedge, and Mid is a single target. Your team's side is always at the top, regardless of faction.

**Calling incoming enemies:** Hold a number and drag to the appropriate destination. For example, hold **4** and release over **Our Tunnel** to send `4 incoming our tunnel!`.

**Reporting a flag carrier:** Hold a flag and drag to the carrier's reported route or position. The flags always represent the physical flags, but their FC/EFC labels change with your faction.

| Your faction | Blue Alliance flag | Red Horde flag |
| --- | --- | --- |
| Alliance | Enemy flag carrier (EFC) | Our flag carrier (FC) |
| Horde | Our flag carrier (FC) | Enemy flag carrier (EFC) |

For example, a Horde player drags the red flag to **Our Roof** to announce `Enemy flag carrier on our roof!`. An Alliance player would use the blue flag for the same enemy-carrier callout. Drag your friendly-carrier flag to **Enemy Ramp** to announce `Our flag carrier going via enemy ramp!`. Both flags can be dragged to **Mid** as well.

A new report for a flag replaces its previous reported position. Friendly and enemy carrier reports can coexist with each other and incoming enemy counts. Warsong Gulch reports expire after 15 seconds by default, separately from the capture-point battlegrounds.

The addon does not automatically track flag carriers, enemies, or the player's facing. All destinations are fixed, team-relative locations. If faction information is unavailable, the flag actions are disabled to prevent misleading reports, but incoming counts remain usable.

## Alerts and visual feedback

- The currently selected action and destination highlight as you hold and move the mouse.
- Active incoming locations display their reported count; Warsong Gulch also shows separate FC/EFC markers for carrier reports. Counts and carrier labels have separate rows to stay inside each destination, and Mid stays centered.
- Hover a reported location to see its remaining alert time.
- Reports automatically expire according to the appropriate battleground's alert timer. Optional fading reduces the prominence of older highlighting.
- The addon recognizes readable, unambiguous incoming and all-clear messages in party, raid, or instance chat during a supported live match. In Warsong Gulch it also understands flag-carrier reports.
- Examples of recognized team messages include `3 inc farm`, `5+ inc ruins`, `farm clear`, `EFC our roof`, `our FC mid`, and `4 incoming enemy tunnel`. It understands faction-qualified tunnel, ramp and roof locations when your faction is known.
- Ambiguous messages, questions, negative statements, inaccessible chat values and test-prefixed messages are ignored. An incoming report with an unclear or missing count may display an exclamation mark instead.

Reports represent what players have called out, not a verified snapshot of enemy positions. A completed gesture indicates a local preview or attempted chat macro; it does not prove that the server delivered the message.

## Options

Type **`/fba`** to open the settings window, or navigate to **Options > AddOns > Forever Battleground Alerts** and click **Open Forever Battleground Alerts** (when the client supports the AddOns settings category).

Settings are account-wide and persist between sessions.

### Appearance and timing

| Setting | Default | Range / behavior |
| --- | --- | --- |
| Wheel scale | 100% | 60–180%. Resize the entire callout wheel. Change outside combat. |
| Idle opacity | 70% | 10–100%. Transparency when the pointer is away from the wheel. |
| Hover opacity | 100% | 10–100%. Transparency when hovering over the wheel without dragging. |
| Dragging opacity | 100% | 10–100%. Transparency while choosing a destination. |
| Alert min. opacity | 100% | 10–100%. Minimum wheel opacity when a report is active, even if the idle value is lower. |
| AB / DI alert time | 45 seconds | 15–120 seconds. Incoming report lifetime in Arathi Basin and Darkspear Islands. |
| WSG alert time | 15 seconds | 5–30 seconds. Incoming and flag-carrier report lifetime in Warsong Gulch. |
| Fade older alerts | On | Gradually reduce report highlighting as alerts approach expiration. |
| Lock wheel position | Off | Prevent right-drag movement. Uncheck to reposition outside combat. |

Opacity and scale sliders use five-percentage-point increments; duration sliders use five-second increments.

### Sounds

Each sound can be enabled or disabled independently. The addon uses built-in WoW interface sounds.

| Setting | Default | Plays when |
| --- | --- | --- |
| Completed gesture | On | A valid callout is previewed or attempted. |
| Incoming report | Off | A new or changed incoming or carrier report is received (or simulated). |
| All-clear report | Off | A received or simulated clear message removes an active incoming alert. |
| Cancelled gesture | Off | You cancel an active gesture. |
| Silent reset | Off | You release CLEAR over SILENT to reset the local wheel. |

### Layout controls

- **Reset position** restores the default wheel location without resetting other options.
- **Restore defaults** restores all standard options and exits test mode.
- The settings window shows the current test/live state or a message when a protected layout update is waiting for combat to end.

## Test mode and simulations

You do not need to queue for a match to practice using the addon.

1. Outside a battleground and out of combat, open `/fba`.
2. Under **Test map**, choose Arathi Basin, Darkspear Islands, or Warsong Gulch.
3. Leave **Test output** set to **LOCAL** to practice privately. Messages are displayed in your own chat as previews.
4. Optionally choose **SAY**, **PARTY**, or **RAID** to verify actual chat delivery. Public test messages are prefixed with `[TEST]`. Party requires a non-raid party; Raid requires a raid group.
5. Use **Auto / Off** or `/fba off` to return to automatic battleground detection.

Test mode is temporary. A live PvP instance ends testing automatically. If the selected test group is no longer available, the output returns to Local.

### Simulated reports (always local)

The buttons under **Simulated reports** let you preview alerts without real teammates sending messages. These never send public chat, even if a public test output is selected.

| Button | Behavior |
| --- | --- |
| Incoming | Simulates one incoming report at a random location. |
| Multiple | Simulates three incoming reports at distinct locations. |
| All clear | Clears one currently active simulated incoming report. |
| Reset | Clears all local test reports. |
| Enemy carrier (WSG) | Simulates a report of the enemy flag carrier at a random location. |
| Our carrier (WSG) | Simulates a report of your team's flag carrier at a random location. |

Carrier simulation requires a Warsong Gulch test and a known faction.

## Slash commands

| Command | Result |
| --- | --- |
| `/fba` | Open or close settings. |
| `/fba test ab` | Private Arathi Basin test. |
| `/fba test di` | Private Darkspear Islands test (`dsi` also works). |
| `/fba test wsg` | Private Warsong Gulch test using your faction. |
| `/fba test ab say` | Send deliberate test gestures to Say. |
| `/fba test di party` | Send deliberate test gestures to Party. |
| `/fba test wsg raid` | Send deliberate test gestures to Raid. |
| `/fba sim incoming` | Simulate one incoming report locally. |
| `/fba sim multiple` | Simulate three incoming reports locally. |
| `/fba sim clear` | Simulate an all-clear for an active report. |
| `/fba sim enemyfc` | Simulate an enemy flag-carrier report in Warsong Gulch. |
| `/fba sim ourfc` | Simulate a friendly flag-carrier report in Warsong Gulch. |
| `/fba sim reset` | Reset local test reports. |
| `/fba off` | End test mode and return to automatic detection. |
| `/fba status` | Print version, map IDs, detected battleground, output mode and pending-layout diagnostics. |

Any supported map test accepts optional `local`, `say`, `party` or `raid` output.

## Troubleshooting

| Problem | What to check |
| --- | --- |
| The wheel is not visible | It is intentionally hidden outside supported battlegrounds. Try `/fba test ab`. Confirm that the new addon folder is directly inside AddOns and the addon is enabled. |
| Dragging does not announce | Start on an outer action, keep the left button held, and release over the inside of a valid destination rather than a border or gap. |
| Nothing appears in other players' chat | Local mode is private. In live matches, confirm that the instance chat message actually appears. Public test output needs the appropriate group. |
| The wheel cannot be moved | Unlock the position and use right-drag while out of combat. |
| Wrong or missing flag label | Check the faction shown in the Warsong Gulch title. If it is unavailable, incoming counts remain usable but flag reports are disabled. |
| Old settings are missing | Follow the upgrade instructions to copy the old SavedVariables file while the game is closed. |
| Layout is waiting for combat to end | Wait until combat ends. Protected layout changes must be deferred; a stale layout is temporarily suppressed rather than used for the wrong map. |

For error reports, enable Lua errors with `/console scriptErrors 1`, run `/reload`, and capture the first error plus the output of `/fba status`. Include the client build, combat state, starting action, and destination.

## Developer notes and verification

See [DEVELOPMENT.md](DEVELOPMENT.md) for the module layout and a working theme example. Version 0.5.1 retains the same saved settings and theme IDs. When updating, replace the addon folder so the obsolete root-level Lua files are removed. Leave the account SavedVariables file in place.

This is an original addon for the Forever client (TOC interfaces 16001 and 16002). Actual chat delivery and secure-click behavior depend on the client and server. The offline test harness checks logic but cannot replace in-game validation.

- Run `texlua ForeverBattlegroundAlerts/Tests.lua` from the directory containing the addon folder.
- To regenerate the ten objective icons, run `texlua ForeverBattlegroundAlerts/Art/GenerateIcons.lua` with Inkscape and ImageMagick installed. Players only need the bundled textures.
- Run `texlua ForeverBattlegroundAlerts/Art/GenerateThemes.lua` to regenerate the Ornate artwork and Classic corn.
- To regenerate the deterministic wheel artwork, run `texlua ForeverBattlegroundAlerts/Art/GenerateArt.lua` from the same directory.
- See [AGENTS.md](AGENTS.md), [GLOSSARY.md](GLOSSARY.md), and [CHANGELOG.md](CHANGELOG.md) for maintenance guidance, terminology and release history.
- Verify private gestures and cancellation, then deliberate Say/Party/Raid tests, live instance chat both outside and during combat, report handling, settings, and show/hide behavior when joining or leaving a battleground. Do not interpret visual completion feedback as server delivery confirmation.
- Live and public test callouts are player-initiated secure macro actions. No automatic chat sending, automatic enemy detection, synthesized clicks, or queued announcements are used.

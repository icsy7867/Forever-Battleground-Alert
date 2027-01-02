# Changelog

## 0.5.1

- The wheel starts unlocked on fresh installs and after Restore defaults. Existing lock preferences are preserved.
- Added Horde Ornate and Alliance Ornate to the Wheel theme menu. Existing Ornate users keep automatic faction colors under Ornate (Auto).
- Fixed the split tint on translucent Ornate wheels. Each faction now has a complete face for every battleground, with even left-to-right enamel shading.
- Increased Warsong Gulch idle route and Mid labels by one font size where space permits, and enlarged the FC and EFC action labels.
- Enlarged and centered idle Warsong Gulch labels. Only routes with active reports use compact text to make room for counts and carriers.
- Replaced the Lumber Mill saw blade with stacked logs in Engraved Gold and Ornate.
- Fitted Warsong Gulch route labels inside their wedges and placed FC and EFC beside their flags. Moved Darkspear Islands captions away from the borders across all themes.
- Ornate now colors the outer ring and gems blue for Alliance and red for Horde on all three maps. Unknown faction keeps the split-color fallback.
- Consolidated all themes into a shared renderer with inherited artwork, icon palettes and automatically registered theme choices.
- Split map definitions, settings, report handling, events and secure input into modules. Kept existing settings, theme IDs, hit areas and artwork.
- Shared offline texture utilities and expanded the test suite to cover each theme and a test-only extension.

## 0.5.0

- Added a saved Wheel theme dropdown for Classic, Engraved Gold (default) and Ornate.
- Restored full-color capture point icons in Classic, including the corn at Farm.
- Added a jeweled blue and crimson outer ring, brass dividers and corner ornaments for all three battlegrounds in Ornate.
- Switching themes outside combat preserves active reports, action positions and callouts.

## 0.4.0

- Added ten matching gold objective symbols with transparent backgrounds for Arathi Basin and Darkspear Islands.
- Added hover, drag, incoming, OMW and CLEAR colors. Incoming icons follow the existing fade setting.
- Preserved wheel geometry, labels, count badges, chat behavior and Warsong Gulch faction flags.

## 0.3.5

- Replaced the Arathi Basin Farm icon with an original golden ear of corn and green husks, bundled as a small texture.
- Other icons, layouts and callout behavior remain unchanged.

## 0.3.4

- Centered the WSG Mid label in its circle, with independent count and carrier rows above/below it.
- Separated incoming counts from FC/EFC markers in all WSG wedges. Carrier pairs use measured text widths and compact centered placement, preventing the marker row from spilling into adjacent destinations.
- Added both-faction visual-layout regression checks and simultaneous 5+, FC and EFC reports at every WSG destination. Hit areas, secure gestures, chat behavior and AB/DI are unchanged.

## 0.3.3

- Renamed the addon to **Forever Battleground Alerts**, including the installation folder, TOC, interface labels, texture paths and internal identifiers.
- Retained the /fba slash command. Added legacy SavedVariables import for users who copy the previous settings file to the renamed filename.
- Reworked the README with installation and upgrade instructions, step-by-step drag gestures, map layouts, flag meanings, all settings and local testing commands.

## 0.3.2

- Replaced the cramped three-part WSG center with one uninterrupted Mid circle and six surrounding destination wedges. Roofs now occupy the top and bottom wedges, between their team's tunnel and ramp.
- Repositioned destination labels and alert markers for the new geometry. All seven destinations retain existing chat messages and independent expiry.
- Regenerated WSG artwork and expanded regression coverage for the new sector boundaries. AB/DI are unchanged.

## 0.3.1

- Added Our Roof and Enemy Roof as independent WSG destinations in the enlarged three-part center circle, with Mid retained between them.
- Both roofs support incoming counts, friendly and enemy carrier reports, faction-qualified chat parsing and the existing WSG expiry.
- Expanded secure/visual geometry parity and callout tests. AB/DI layouts remain unchanged.

## 0.3.0

- Added automatic Warsong Gulch detection and a team-relative WSG wheel with our ramp/tunnel, enemy ramp/tunnel and midfield.
- Added red Horde and blue Alliance flag actions, resolved to friendly/enemy carriers according to the player faction and labeled FC/EFC for accessibility.
- Added independent recent carrier locations and higher-contrast WSG incoming counts. WSG reports expire after 15 seconds by default, independent of AB/DI timers.
- Added WSG test mode, optional local carrier simulations, a WSG duration slider and parsing for unambiguous WSG callouts.
- Expanded regression coverage to both factions, all output modes and literal WSG positions. AB/DI retain their layouts and behavior.

## 0.2.1

- Reoriented Arathi Basin to match the map: Stables at the top, Gold Mine to the right, Farm at the bottom, Lumber Mill to the left, and Blacksmith in the center.
- Added matching artwork, highlight masks and secure/insecure hit testing for the four cardinal sectors and center.
- Added orientation and literal-coordinate callout regression tests. Darkspear's layout and action ring remain unchanged.

## 0.2.0

- Unified preview and secure selection geometry using integer vectors, consistent boundary rules and cancellation gaps.
- Restructured secure clicks to select macros only on valid releases and clear temporary attributes.
- Improved cancellation and independent mouse handling. Movement stops before protected layout changes during combat.
- Added position lock, enabled by default, with right-drag movement when unlocked and out of combat.
- Improved recognition of incoming and clear callouts, including compact counts and 5+. Ignore ambiguous questions, negative reports and inaccessible messages.
- Added map ID detection with parent-map, instance-ID and name fallbacks. Stale protected layouts are suppressed pending combat end.
- Added configurable duration, fading and minimum alert opacity.
- Added thicker selected-destination borders, muted inactive sections, completion flash and clearer contextual SILENT feedback.
- Added local simulations and group validation for public test output.
- Replaced numeric adjustment buttons with sliders. Added settings toggles and status feedback.
- Added optional built-in UI sounds for completion, incoming and clear reports, cancellation and silent reset.
- Added developer documentation, texture generation source and an expanded offline test harness.

Live secure gesture delivery and combat-transition behavior still require verification in the Forever client.

## 0.1.0

- Initial proof of concept supporting Arathi Basin and Darkspear Islands, drag callouts, automatic detection and configurable appearance.
- Private/public test output, incoming alert tracking and CLEAR/SILENT interactions.

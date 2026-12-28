# Forever Reactions

A lightweight social reaction addon for WoW Forever. Alpha 1 uses floating, color-coded reaction cards with a movable favorite bar and a draggable minimap launcher. It is an original game overlay, not a recreation of a particular chat application.

## Install
Double-click **Install.bat**, then restart WoW Forever (first install or manifest changes). Subsequent Lua changes can use /reload. The installer defaults to D:\World of Warcraft\_forever_, checks the runtime manifest, hashes the copied files, and retains the previous version outside AddOns. Use Install.bat -GameRoot "E:\Games\_forever_" to choose a different client folder. SavedVariables are not touched.

## Try it
- Click the top bar to send a reaction. Drag the :: handle to move it.
- Click the minimap launcher or type /fr to open settings. Drag the launcher along the minimap rim.
- /fr test previews each reaction locally; /fr reset restores positions.
- /fr like, /fr love, /fr laugh, /fr cheer, /fr wow, /fr sad, /fr smile send a reaction.
- Type whitespace-separated aliases like :heart:, :laugh:, :), <3, or supported Unicode emojis in normal say, party, raid, guild or yell chat. Detected messages are displayed without rewriting or rebroadcasting chat.
- Try native /laugh, /cheer, /agree and /cry. English emote detection is provisional.
- Favorite buttons default to group/raid addon messages (other recipients need the addon). Settings can switch to guild or local-only; solo sends preview locally. Text/emotes are observed independently.

## Development
See [Plan](docs/Plan.md) and [Local testing](docs/Local-Test.md). Execute the PowerShell installer test with scripts/test.ps1 and the pure logic checks with lua scripts/test-reactions.lua (Lua 5.1). No required third-party addons.


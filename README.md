# Forever Reactions - Beta 1

A lightweight social reaction addon for WoW Forever. Float expressive illustrated emojis near the top of the screen without rewriting normal chat.

![Original reaction icon atlas](docs/Emoji-preview.png)

## Install
Double-click **Install.bat**. Restart WoW Forever for this release (new assets and manifest). The installer defaults to D:\World of Warcraft\_forever_, checks and hashes all runtime files including textures, and retains the prior version outside AddOns. Use Install.bat -GameRoot "E:\Games\_forever_" for a different client folder. SavedVariables are untouched.

## Use
- Click an emoji to send it; hold the :: handle to reposition the bar immediately.
- Click the illustrated minimap icon or type /fr for settings. Drag the launcher around the rim.
- Left-click a favorite to toggle it, right-click to move it to the front. Existing alpha favorites are preserved.
- Settings control overlay backdrop opacity (transparent by default), top offset, icon size, sender names, sources and scope.
- /fr test previews all 16 icons locally; /fr reset restores positions; /fr <reaction-id> sends one.
- Send whitespace-separated shortcuts in say, yell, party, raid or guild chat. Supported Unicode equivalents are also recognized when the client exposes them as ordinary strings.
- Native English emotes are detected provisionally. Restricted/secret chat values are intentionally ignored.
- Rapid clicks are supported: eight immediate sends, then four per second sustainable; received reaction bursts can display a multiplier. Group/raid, guild or local scope; recipients need the addon for button broadcasts.
- No chat rewriting, no automatic emote sending, no external traffic.

| Reaction | Shortcuts | Emote candidate |
| --- | --- | --- |
| Like | :like: :+1: | /agree |
| Love | :heart: <3 | /love |
| Laugh | :laugh: XD | /laugh |
| Cheer | :cheer: :tada: | /cheer |
| Wow | :wow: :O | /gasp |
| Sad | :sad: :( | /cry |
| Smile | :smile: :) | /smile |
| Angry | :angry: >:( | /angry |
| Clap | :clap: | /clap |
| Thanks | :thanks: :pray: | /thank |
| Salute | :salute: o7 | /salute |
| Shrug | :shrug: | /shrug |
| Confused | :confused: :/ | /confused |
| Facepalm | :facepalm: | /facepalm |
| Cool | :cool: B) | /cool |
| Skull | :skull: :rip: | /mourn |

Native emote availability and exact English wording must be validated in Forever. Existing alpha peers understand the original seven reaction IDs; unknown IDs are ignored.

## Development
Original TGA artwork is reproducible via Python 3: python scripts/generate-icons.py. See [Plan](docs/Plan.md), [Beta 1 changes](docs/Beta1.md), and [Local testing](docs/Local-Test.md). Run scripts/test.ps1 and lua scripts/test-reactions.lua (Lua 5.1). No required third-party addons.

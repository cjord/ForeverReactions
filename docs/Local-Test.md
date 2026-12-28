# Local alpha test matrix

The TOC interface value 16001 matches the installed EnchantsAndEnhancements manifest. Installed AtlasLootClassic ForeverCompat.lua also references C_ChatInfo and legacy addon-message functions. These are local compatibility clues, not confirmation that every event or API works.

| Check | Expected |
| --- | --- |
| Restart with addon enabled | Ready line; top bar and minimap icon, no Lua errors |
| /fr test | Seven colored cards rise and fade; no outbound messages |
| Repeated clicks | Bounded display and send rate, no duplicate self-echo |
| Drag bar and minimap, /reload | Locations retained |
| Toggle favorite / text / emote / bar | Setting persists; at least one favorite remains |
| Say :heart: and :laugh: | One reaction per distinct alias, no chat rewrite |
| /laugh, /cheer, /cry, /agree | Native English emotes render once |
| Two enabled clients in party, raid, guild | Selected scope delivers one reaction; other scopes not accepted |
| Solo/group leave | Button click previews local when no selected channel exists |
| Combat, resolution change, UI scale | No errors, no blocked interaction, no off-screen bar |
| Unsupported emoji or malformed addon payload | Ignored, no error |
| Upgrade using Install.bat | Previous runtime backup retained; settings preserved |

Record client build, locale and any Lua errors. Live client validation is pending.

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

## Beta 1 regression checklist
- Restart: verify all sixteen icons and minimap launcher show, no missing green textures.
- /fr test: all icons appear near the top with transparent background. Adjust opacity, size, offset and names; settings persist.
- Hold the grip: moves immediately without the old drag threshold; verify 100%, 75% and 125% UI scale.
- Left/right-click favorites; verify old choices survive upgrade and order persists.
- Spam a reaction: xN counts intentional clicks; initial burst of eight, refill four/sec; receive cap applies independently.
- Have Avacyn with Archangel title send text/emote; verify no second card under a title-suffixed name. Compare repeated unique line IDs against mirrored events.
- During combat or restricted chat, secret messages or metadata are silently skipped; no Lua errors.
- Check native /clap, /thank, /salute, /shrug and other supported client emotes. Capture sanitized event type and public message only if troubleshooting is needed.
- Two clients: original seven IDs work across alpha/beta; both beta clients recognize all sixteen.

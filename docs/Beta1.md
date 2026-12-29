# Beta 1

## Changes
- Original 16-icon atlas plus original launcher and addon-list icon; uncompressed 32-bit alpha TGA, generated from standard-library Python.
- Nine new reactions; toggle any favorite and right-click to move it to the front.
- Direct cursor tracking on bar mouse-down, using UI scale and maintaining the initial cursor offset.
- Transparent reaction backdrop by default; adjustable opacity, top offset, emoji size and sender visibility.
- Eight-send token bucket, four per second refill. Display bucket: 24 burst, 12 per second. Recent repeated sender/reaction visually merges into xN.
- Guard secret strings and metadata before string operations; use safe GUID name when available or first sender token (title suffix removed), lowercase key for dedupe. Use line ID and cross-event time window; do not block repeated addon/button sends.
- Alpha protocol remains compatible for original IDs.
- Installer copies and validates assets as well as manifest files.

## Further ideas
- Separate local/group/guild receive switches and mute list.
- Optional per-reaction aliases and native emote bind mode; validate native emote localization.
- Drag-and-drop favorite ordering and separate draggable overlay anchor with preview.
- Adjustable duration, movement direction, spread, animation presets; choose icons-only or sender names.
- Compact aggregate mode for raid-wide reactions, optional personal sound (off by default), accessible reduced motion.
- Optional reaction picker/overflow menu so the top bar stays compact while all reactions remain reachable.
- Optional debug counters (no chat text stored) for event source, secret skips and dedupe behavior.
- Investigate reaction-to-chat-line context only if supported by readable client metadata.

## Verification
Alpha 1 user validated in game. Beta changes require a fresh live test of TGA display, ToC icon, mouse drag, names/titles, emotes, protected events and multi-client bursts. The sender-title cause is inferred from the report; actual event arguments have not been captured. Secret values are safely skipped, not decrypted or bypassed.

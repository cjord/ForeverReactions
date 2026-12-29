# Product and engineering plan

## Goal
Make small social interactions visible without consuming chat space or disrupting combat. Inspired by floating reactions in modern collaboration products, with distinct compact game-friendly visuals.

## Alpha 1 scope
- Seven catalog reactions; stable protocol IDs and editable favorite order via removal/re-addition.
- Top-center bar with dedicated drag handle; per-character positions and preferences.
- Three-lane upward fading cards with sender, reaction label and colored emoticon. Original illustrative emoji textures are a follow-up: old client fonts may not contain Unicode glyphs.
- Main settings via minimap or /fr: master switch, favorite bar, favorite selection, group/guild/local sends and independent text/emote detection.
- Chat observation is passive; no automatic replies, chat substitutions or transitive relay.
- Native emotes use conservative English message parsing; transport and locale behavior require live tests.
- Versioned addon protocol: prefix ForeverReact, payload 1:<id>. Sender comes from game event metadata, not payload. Only known IDs and configured group/guild channels accepted; own echo ignored; bounded display and rate limits (3 button sends per 4 seconds, 10 displays per 2 seconds, same sender/reaction dedupe 650 ms).
- No external network, dependencies, tracking, chat history persistence, or non-social gameplay automation.

## Interaction sketch
    [::]  [+1] [<3] [XD] [GG] [:O]                 [minimap :)]

                       XD Laugh
                          Mira
         <3 Love                 GG Cheer
           Dreme                   Ardan
                         (float upward, fade out)

## Next milestones
1. Local test: verify client API, event arguments, addon message delivery and emotes with two accounts; check UI scaling, reload and combat.
2. Visual polish: original illustrated emoji texture atlas, selectable size/speed/lane anchor, smoother lane placement, minimize bar, optional classic-style theme.
3. Social controls: separate per-channel receive filters, group-only receive, block list, individual reaction toggles, opt-in custom channel if API permits, localization using native emote strings.
4. Release: automated mocked event/UI tests, reliable versioning, runtime-only ZIP and release notes. Consider binding support and configurable aliases.
5. Optional: aggregated reaction bursts rather than per-message cards; contextual message-based reactions only if game APIs provide reliable message identifiers.

## Decisions to revisit
Should clicks send actual native emotes as an optional mode? Should only group members' chat be observed? What emoji style, animation intensity, default favorites and screen placement feel right? Alpha uses group broadcasts and passive local observation instead of public chat spam.

## Beta 1 follow-up
See [Beta 1](Beta1.md) for the implemented illustrated atlas, nine additional reactions, immediate drag, top offset, opacity and burst controls. The original Alpha 1 plan above is retained for history.

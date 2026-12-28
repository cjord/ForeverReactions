local FR = ForeverReactions
FR.prefix = "ForeverReact"
FR.allowSend = FR.NewLimiter(4, 3)
FR.allowReceive = FR.NewLimiter(2, 10)
local recent, recentCount = {}, 0
local function short(name) return (string.match(name or "", "^([^-]+)") or name or "") end
local function selfName() return UnitName("player") or "You" end
local function say(message)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffe8c47cForever Reactions:|r " .. message) end
end
FR.Print = say

function FR.Emit(id, sender, source)
    if not FR.db.enabled or not FR.byID[id] then return end
    local now = GetTime()
    sender = short(sender)
    if now - recentCount > 5 then recent, recentCount = {}, now end
    local key = sender .. ":" .. id
    if recent[key] and now - recent[key] < 0.65 then return end
    if not FR.allowReceive(now) then return end
    recent[key] = now
    if FR.ShowReaction then FR.ShowReaction(id, sender, source) end
end

function FR.Channel()
    if FR.db.scope == "GUILD" then
        if IsInGuild and IsInGuild() then return "GUILD" end
    elseif FR.db.scope == "GROUP" then
        if (IsInRaid and IsInRaid()) or (GetNumRaidMembers and GetNumRaidMembers() > 0) then return "RAID" end
        if (IsInGroup and IsInGroup()) or (GetNumPartyMembers and GetNumPartyMembers() > 0) then return "PARTY" end
    end
end

function FR.Send(id)
    if not FR.db.enabled or not FR.byID[id] then return end
    if not FR.allowSend(GetTime()) then say("Slow down a little."); return end
    FR.Emit(id, selfName(), "button")
    local channel = FR.Channel()
    if not channel then return end
    local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or SendAddonMessage
    if not FR.registered or not send then
        say("Addon messaging unavailable; displayed locally.")
        return
    end
    local ok, result = pcall(send, FR.prefix, "1:" .. id, channel)
    if not ok or result == false then say("Could not send; displayed locally.") end
end

local textEvents = {
    CHAT_MSG_SAY = true, CHAT_MSG_YELL = true, CHAT_MSG_PARTY = true,
    CHAT_MSG_PARTY_LEADER = true, CHAT_MSG_RAID = true, CHAT_MSG_RAID_LEADER = true,
    CHAT_MSG_GUILD = true,
}
local emoteEvents = { CHAT_MSG_TEXT_EMOTE = true, CHAT_MSG_EMOTE = true }
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
local function register(event) pcall(events.RegisterEvent, events, event) end
events:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if (...) ~= "ForeverReactions" then return end
        ForeverReactionsDB = FR.NormalizeDB(ForeverReactionsDB)
        FR.db = ForeverReactionsDB
        local prefix = C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix or RegisterAddonMessagePrefix
        if prefix then
            local ok, result = pcall(prefix, FR.prefix)
            FR.registered = ok and result ~= false
        else
            -- Some legacy clients do not require prefix registration.
            FR.registered = type(SendAddonMessage) == "function"
        end
        for evt in pairs(textEvents) do register(evt) end
        for evt in pairs(emoteEvents) do register(evt) end
        register("CHAT_MSG_ADDON")
        events:UnregisterEvent("ADDON_LOADED")
        FR.InitUI()
        say("Ready. /fr opens settings; /fr test previews reactions.")
    elseif event == "CHAT_MSG_ADDON" then
        local prefix, payload, channel, sender = ...
        if prefix ~= FR.prefix or not sender or short(sender) == selfName() then return end
        if channel ~= "PARTY" and channel ~= "RAID" and channel ~= "GUILD" then return end
        if channel ~= FR.Channel() and not (FR.db.scope == "GROUP" and channel == "PARTY" and FR.Channel() == "RAID") then return end
        local id = FR.Decode(payload)
        if id then FR.Emit(id, sender, "addon") end
    elseif textEvents[event] and FR.db.text then
        local message, sender = ...
        for _, id in ipairs(FR.ParseText(message) or {}) do FR.Emit(id, sender, "text") end
    elseif emoteEvents[event] and FR.db.emotes then
        local message, sender = ...
        local id = FR.ParseEmote(message, sender)
        if id then FR.Emit(id, sender, "emote") end
    end
end)
SLASH_FOREVERREACTIONS1 = "/fr"
SLASH_FOREVERREACTIONS2 = "/foreverreactions"
SlashCmdList["FOREVERREACTIONS"] = function(message)
    local command = string.lower(message or "")
    if command == "test" then
        for _, reaction in ipairs(FR.catalog) do FR.Emit(reaction.id, selfName(), "preview") end
    elseif command == "reset" then
        FR.db.x, FR.db.y, FR.db.angle = 0, -55, 225
        FR.RefreshUI()
    elseif FR.byID[command] then FR.Send(command)
    else FR.ToggleSettings() end
end

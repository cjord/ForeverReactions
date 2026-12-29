local FR=ForeverReactions
FR.prefix="ForeverReact"
FR.allowSend=FR.NewBucket(8,4)
FR.allowReceive=FR.NewBucket(24,12)
local permits=FR.NewDeduper()
local function selfName()
    local name=UnitName("player")
    return FR.Name(name) or "You"
end
local function say(message)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cffe8c47cForever Reactions:|r "..message) end
end
FR.Print=say
function FR.Emit(id,sender,source,line)
    if not FR.db.enabled or not FR.byID[id] then return end
    local name=FR.Name(sender)
    if not name then return end
    local now=GetTime()
    if not permits(now,string.lower(name),id,source,line) then return end
    if source~="preview" and not FR.allowReceive(now) then return end
    if FR.ShowReaction then FR.ShowReaction(id,name,source) end
end
function FR.Channel()
    if FR.db.scope=="GUILD" then
        if IsInGuild and IsInGuild() then return "GUILD" end
    elseif FR.db.scope=="GROUP" then
        if (IsInRaid and IsInRaid()) or (GetNumRaidMembers and GetNumRaidMembers()>0) then return "RAID" end
        if (IsInGroup and IsInGroup()) or (GetNumPartyMembers and GetNumPartyMembers()>0) then return "PARTY" end
    end
end
local lastNotice=-100
function FR.Send(id)
    if not FR.db.enabled or not FR.byID[id] then return end
    local now=GetTime()
    if not FR.allowSend(now) then
        if now-lastNotice>3 then say("Reaction cooldown; try again shortly."); lastNotice=now end
        return
    end
    FR.Emit(id,selfName(),"button")
    local channel=FR.Channel()
    if not channel then return end
    local send=C_ChatInfo and C_ChatInfo.SendAddonMessage or SendAddonMessage
    if not FR.registered or not send then say("Addon messaging unavailable; displayed locally."); return end
    local ok,result=pcall(send,FR.prefix,"1:"..id,channel)
    if not ok or result==false then say("Could not send; displayed locally.") end
end
local textEvents={CHAT_MSG_SAY=true,CHAT_MSG_YELL=true,CHAT_MSG_PARTY=true,CHAT_MSG_PARTY_LEADER=true,CHAT_MSG_RAID=true,CHAT_MSG_RAID_LEADER=true,CHAT_MSG_GUILD=true}
local emoteEvents={CHAT_MSG_TEXT_EMOTE=true,CHAT_MSG_EMOTE=true}
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
local function register(event) pcall(events.RegisterEvent,events,event) end
-- Chat metadata is also potentially secret, including sender, line ID and GUID.
local function canonical(sender,guid)
    if not FR.Safe(sender,"string") then return end
    if FR.Safe(guid,"string") and GetPlayerInfoByGUID then
        local ok,_,_,_,_,_,name=pcall(GetPlayerInfoByGUID,guid)
        if ok and FR.Safe(name,"string") and FR.Name(name) then return FR.Name(name) end
    end
    return FR.Name(sender)
end
FR.CanonicalSender=canonical
events:SetScript("OnEvent",function(_,event,...)
    if event=="ADDON_LOADED" then
        local name=...
        if not FR.Safe(name,"string") or name~="ForeverReactions" then return end
        ForeverReactionsDB=FR.NormalizeDB(ForeverReactionsDB); FR.db=ForeverReactionsDB
        local prefix=C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix or RegisterAddonMessagePrefix
        if prefix then
            local ok,result=pcall(prefix,FR.prefix); FR.registered=ok and result~=false
        else FR.registered=type(SendAddonMessage)=="function" end
        for evt in pairs(textEvents) do register(evt) end
        for evt in pairs(emoteEvents) do register(evt) end
        register("CHAT_MSG_ADDON"); events:UnregisterEvent("ADDON_LOADED")
        FR.InitUI(); say("Ready. /fr opens settings; /fr test previews reactions.")
    elseif event=="CHAT_MSG_ADDON" then
        local prefix,payload,channel,sender=...
        if not FR.Safe(prefix,"string") or not FR.Safe(payload,"string") or not FR.Safe(channel,"string") or not FR.Safe(sender,"string") then return end
        if prefix~=FR.prefix or FR.NameKey(sender)==FR.NameKey(selfName()) then return end
        if channel~="PARTY" and channel~="RAID" and channel~="GUILD" then return end
        if channel~=FR.Channel() and not (FR.db.scope=="GROUP" and channel=="PARTY" and FR.Channel()=="RAID") then return end
        local id=FR.Decode(payload); if id then FR.Emit(id,sender,"addon") end
    elseif (textEvents[event] and FR.db.text) or (emoteEvents[event] and FR.db.emotes) then
        local message,sender=...
        if not FR.Safe(message,"string") or not FR.Safe(sender,"string") then return end
        local line,guid=select(11,...),select(12,...)
        if not FR.Safe(line,"number") then line=nil end
        local name=canonical(sender,guid); if not name then return end
        if textEvents[event] then
            for _,id in ipairs(FR.ParseText(message) or {}) do FR.Emit(id,name,event,line) end
        else
            local id=FR.ParseEmote(message,sender)
            if id then FR.Emit(id,name,event,line) end
        end
    end
end)
SLASH_FOREVERREACTIONS1="/fr"
SLASH_FOREVERREACTIONS2="/foreverreactions"
SlashCmdList.FOREVERREACTIONS=function(message)
    if not FR.Safe(message,"string") then return end
    local command=string.lower(message)
    if command=="test" then
        for _,r in ipairs(FR.catalog) do FR.Emit(r.id,selfName(),"preview") end
    elseif command=="reset" then
        FR.db.x,FR.db.y,FR.db.angle,FR.db.overlayY=0,-55,225,185; FR.RefreshUI()
    elseif FR.byID[command] then FR.Send(command)
    else FR.ToggleSettings() end
end

local FR = ForeverReactions
local bar, overlay, settings, minimap
local tiles, active, pool = {}, {}, {}
local maxActive = 12

local function panel(parent, width, height)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(width, height)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.06, 0.055, 0.08, 0.86)
    return f
end
local function label(parent, text, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontNormal")
    fs:SetText(text)
    return fs
end
local function button(parent, text, width, height, action)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, height)
    b:SetText(text)
    b:SetScript("OnClick", action)
    return b
end
local function tooltip(frame, title, detail)
    frame:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(title)
        if detail then GameTooltip:AddLine(detail, 1, 1, 1, true) end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function release(index)
    local entry = table.remove(active, index)
    entry.frame:Hide()
    pool[#pool + 1] = entry.frame
end
function FR.ShowReaction(id, sender)
    local r = FR.byID[id]
    if not overlay or not r then return end
    if #active >= maxActive then release(1) end
    local f = table.remove(pool)
    if not f then
        f = panel(overlay, 150, 46)
        f.symbol = label(f, "", "GameFontNormalHuge")
        f.symbol:SetPoint("TOP", 0, -4)
        f.sender = label(f, "", "GameFontHighlightSmall")
        f.sender:SetPoint("BOTTOM", 0, 4)
        f.sender:SetWidth(146)
    end
    f.symbol:SetText(r.glyph .. "  " .. r.label)
    f.symbol:SetTextColor(unpack(r.color))
    f.sender:SetText(sender)
    f:SetAlpha(1)
    f:Show()
    -- Alternate between three lanes; shift prior cards upward to avoid collisions.
    for _, entry in ipairs(active) do entry.slot = entry.slot + 1 end
    active[#active + 1] = {frame = f, age = 0, slot = 0}
    f:ClearAllPoints()
    f:SetPoint("BOTTOM", overlay, "BOTTOM", -156, 0)
    overlay:Show()
end
local function tick(_, elapsed)
    for i = #active, 1, -1 do
        local e = active[i]
        e.age = e.age + elapsed
        if e.age >= 2.7 or not FR.db.enabled then
            release(i)
        else
            local lane = e.slot % 3
            local row = math.floor(e.slot / 3)
            e.frame:ClearAllPoints()
            e.frame:SetPoint("BOTTOM", overlay, "BOTTOM", (lane - 1) * 156, row * 50 + e.age * 20)
            e.frame:SetAlpha(math.min(1, e.age * 8, (2.7 - e.age) / 0.75))
        end
    end
    if #active == 0 then overlay:Hide() end
end
local function positionMinimap()
    minimap:ClearAllPoints()
    local a = math.rad(FR.db.angle)
    local radius = Minimap:GetWidth() / 2 + 4
    minimap:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * radius, math.sin(a) * radius)
end
local function dragMinimap()
    local x, y = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    local cx, cy = Minimap:GetCenter()
    if not cx then return end
    local dx, dy = x / scale - cx, y / scale - cy
    if dx == 0 and dy == 0 then return end
    local angle
    if math.atan2 then angle = math.atan2(dy, dx)
    elseif dx == 0 then angle = dy > 0 and math.pi/2 or -math.pi/2
    else angle = math.atan(dy / dx); if dx < 0 then angle = angle + math.pi end end
    FR.db.angle = math.deg(angle)
    positionMinimap()
end
local function hasFavorite(id)
    for i, value in ipairs(FR.db.favorites) do if value == id then return i end end
end
local function refreshSettings()
    if not settings then return end
    settings.scope:SetText("Send: " .. FR.db.scope)
    for key, b in pairs(settings.toggles) do
        b:SetText(b.title .. ": " .. (FR.db[key] and "On" or "Off"))
    end
    for _, b in ipairs(settings.favorites) do
        b:SetText((hasFavorite(b.id) and "[x] " or "[ ] ") .. FR.byID[b.id].label)
    end
end
function FR.RefreshUI()
    bar:ClearAllPoints()
    bar:SetPoint("TOP", UIParent, "TOP", FR.db.x, FR.db.y)
    for _, b in ipairs(tiles) do b:Hide() end
    for i, id in ipairs(FR.db.favorites) do
        local r = FR.byID[id]
        local b = tiles[i]
        if not b then
            b = button(bar, "", 56, 30, function(self) FR.Send(self.id) end)
            tiles[i] = b
        end
        b.id = id
        b:SetText(r.glyph)
        b:GetFontString():SetTextColor(unpack(r.color))
        b:ClearAllPoints()
        b:SetPoint("LEFT", bar, "LEFT", 26 + (i - 1) * 60, 0)
        tooltip(b, r.label, table.concat(r.aliases, "  ") .. "  |  /" .. r.emote)
        b:Show()
    end
    bar:SetWidth(32 + #FR.db.favorites * 60)
    if FR.db.bar then bar:Show() else bar:Hide() end
    positionMinimap()
    refreshSettings()
end
function FR.ToggleSettings()
    if settings:IsShown() then settings:Hide() else refreshSettings(); settings:Show() end
end

function FR.InitUI()
    bar = panel(UIParent, 340, 38)
    bar:SetClampedToScreen(true)
    bar:SetMovable(true)
    local handle = CreateFrame("Button", nil, bar)
    handle:SetSize(24, 36)
    handle:SetPoint("LEFT", 1, 0)
    local grip = label(handle, "::", "GameFontNormalLarge")
    grip:SetPoint("CENTER")
    handle:RegisterForDrag("LeftButton")
    handle:SetScript("OnDragStart", function() bar:StartMoving() end)
    handle:SetScript("OnDragStop", function()
        bar:StopMovingOrSizing()
        local x, y = bar:GetCenter()
        local px, py = UIParent:GetCenter()
        FR.db.x = x - px
        FR.db.y = y + bar:GetHeight()/2 - py - UIParent:GetHeight()/2
        FR.RefreshUI()
    end)
    tooltip(handle, "Move reaction bar", "Drag to move. /fr reset restores its position.")
    overlay = CreateFrame("Frame", nil, UIParent)
    overlay:SetSize(480, 260)
    overlay:SetPoint("BOTTOM", UIParent, "CENTER", 0, -150)
    overlay:SetFrameStrata("HIGH")
    overlay:EnableMouse(false)
    overlay:SetScript("OnUpdate", tick)
    overlay:Hide()

    minimap = CreateFrame("Button", "ForeverReactionsMinimap", Minimap)
    minimap:SetSize(32, 32)
    minimap:SetFrameStrata("MEDIUM")
    minimap:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    local disc = minimap:CreateTexture(nil, "BACKGROUND")
    disc:SetAllPoints()
    disc:SetColorTexture(0.13, 0.10, 0.20, 0.95)
    local face = label(minimap, ":)", "GameFontNormalLarge")
    face:SetPoint("CENTER")
    minimap:RegisterForDrag("LeftButton")
    minimap:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", dragMinimap) end)
    minimap:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    minimap:SetScript("OnClick", FR.ToggleSettings)
    tooltip(minimap, "Forever Reactions", "Click for settings. Drag around the minimap.")

    settings = panel(UIParent, 360, 350)
    settings:SetPoint("CENTER", 0, 0)
    settings:SetFrameStrata("DIALOG")
    settings:EnableMouse(true)
    settings:SetMovable(true)
    settings:SetClampedToScreen(true)
    settings:RegisterForDrag("LeftButton")
    settings:SetScript("OnDragStart", function(self) self:StartMoving() end)
    settings:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    local title = label(settings, "Forever Reactions", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -14)
    button(settings, "X", 30, 24, function() settings:Hide() end):SetPoint("TOPRIGHT", -8, -8)
    settings.scope = button(settings, "", 160, 26, function()
        local nextScope = {GROUP = "GUILD", GUILD = "LOCAL", LOCAL = "GROUP"}
        FR.db.scope = nextScope[FR.db.scope]
        refreshSettings()
    end)
    settings.scope:SetPoint("TOPLEFT", 12, -48)
    tooltip(settings.scope, "Button broadcast", "Click to cycle group, guild and local. Chat and emotes are detected independently.")
    settings.toggles = {}
    local toggles = {{"enabled", "Reactions"}, {"bar", "Favorite bar"}, {"text", "Text emojis"}, {"emotes", "Emotes"}}
    for i, item in ipairs(toggles) do
        local key = item[1]
        local b = button(settings, "", 160, 26, function()
            FR.db[key] = not FR.db[key]
            FR.RefreshUI()
        end)
        b.title = item[2]
        b:SetPoint("TOPLEFT", 12 + ((i - 1) % 2) * 172, -82 - math.floor((i - 1) / 2) * 30)
        settings.toggles[key] = b
    end
    label(settings, "Favorite reactions"):SetPoint("TOPLEFT", 14, -148)
    settings.favorites = {}
    for i, r in ipairs(FR.catalog) do
        local b = button(settings, "", 160, 25, function(self)
            local index = hasFavorite(self.id)
            if index then
                if #FR.db.favorites > 1 then table.remove(FR.db.favorites, index) end
            else
                table.insert(FR.db.favorites, self.id)
            end
            FR.RefreshUI()
        end)
        b.id = r.id
        b:SetPoint("TOPLEFT", 12 + ((i - 1) % 2) * 172, -168 - math.floor((i - 1) / 2) * 29)
        settings.favorites[i] = b
    end
    button(settings, "Preview", 160, 26, function() SlashCmdList.FOREVERREACTIONS("test") end):SetPoint("BOTTOMLEFT", 12, 14)
    button(settings, "Reset positions", 160, 26, function() SlashCmdList.FOREVERREACTIONS("reset") end):SetPoint("BOTTOMRIGHT", -12, 14)
    settings:Hide()
    FR.RefreshUI()
end

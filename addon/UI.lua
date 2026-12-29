local FR=ForeverReactions
local bar,overlay,settings,minimap
local tiles,active,pool={}, {}, {}
local maxActive=16
local atlas="Interface\\AddOns\\ForeverReactions\\Reactions.tga"
local launcher="Interface\\AddOns\\ForeverReactions\\Launcher.tga"
local function panel(parent,w,h,alpha)
    local f=CreateFrame("Frame",nil,parent); f:SetSize(w,h)
    f.bg=f:CreateTexture(nil,"BACKGROUND"); f.bg:SetAllPoints()
    f.bg:SetColorTexture(0.06,0.055,0.08,alpha or 0.92)
    return f
end
local function label(parent,text,template)
    local fs=parent:CreateFontString(nil,"OVERLAY",template or "GameFontNormal"); fs:SetText(text); return fs
end
local function button(parent,text,w,h,action)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(w,h); b:SetText(text); b:SetScript("OnClick",action); return b
end
local function texture(parent,size)
    local t=parent:CreateTexture(nil,"ARTWORK"); t:SetSize(size,size); return t
end
local function setIcon(t,id)
    local i=FR.byID[id].index; local x,y=i%4,math.floor(i/4)
    t:SetTexture(atlas); t:SetTexCoord((32*x+0.25)/128,(32*x+31.75)/128,(32*y+0.25)/128,(32*y+31.75)/128)
end
local function tooltip(frame,title,detail)
    frame:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_BOTTOM"); GameTooltip:SetText(title)
        if detail then GameTooltip:AddLine(detail,1,1,1,true) end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
local function release(i)
    local e=table.remove(active,i); e.frame:Hide(); pool[#pool+1]=e.frame
end
local function appearance(f)
    local size=FR.db.iconSize
    f:SetSize(math.max(95,size+24),size+23)
    f.icon:SetSize(size,size)
    f.bg:SetColorTexture(0.04,0.035,0.06,FR.db.backdrop)
    if FR.db.names then f.sender:Show() else f.sender:Hide() end
end
local function place(e)
    local col=e.slot%6; local row=math.floor(e.slot/6)
    local spacing=math.max(102,FR.db.iconSize+30)
    local rise=math.min(e.age*35,math.max(0,FR.db.overlayY-12))
    e.frame:ClearAllPoints()
    e.frame:SetPoint("TOP",overlay,"TOP",(col-2.5)*spacing,-row*(FR.db.iconSize+26)+rise)
end
function FR.ShowReaction(id,sender,source)
    if not overlay or not FR.byID[id] then return end
    -- Intentional bursts get a visible count instead of dropping repeat clicks.
    if source~="preview" then
        for i=#active,1,-1 do
            local e=active[i]
            if e.id==id and e.nameKey==FR.NameKey(sender) and e.age<0.7 then
                e.count=e.count+1; e.age=0.15
                e.frame.count:SetText("x"..e.count); e.frame.count:Show(); e.frame:SetAlpha(1); return
            end
        end
    end
    if #active>=maxActive then release(1) end
    local f=table.remove(pool)
    if not f then
        f=panel(overlay,100,65,0)
        f.icon=texture(f,44); f.icon:SetPoint("TOP",0,-2)
        f.sender=label(f,"","GameFontHighlightSmall"); f.sender:SetPoint("BOTTOM",0,3); f.sender:SetWidth(95)
        f.count=label(f,"","GameFontNormalLarge"); f.count:SetPoint("TOPRIGHT",0,-2)
    end
    appearance(f); setIcon(f.icon,id); f.sender:SetText(sender); f.count:Hide(); f:SetAlpha(1); f:Show()
    for i,e in ipairs(active) do e.slot=#active-i+1 end
    local e={frame=f,age=0,slot=0,id=id,nameKey=FR.NameKey(sender),count=1}
    active[#active+1]=e; place(e); overlay:Show()
end
local function tick(_,elapsed)
    for i=#active,1,-1 do
        local e=active[i]; e.age=e.age+elapsed
        if e.age>=2.6 or not FR.db.enabled then release(i)
        else place(e); e.frame:SetAlpha(math.min(1,e.age*12,(2.6-e.age)/0.7)) end
    end
    if #active==0 then overlay:Hide() end
end
local function positionMinimap()
    minimap:ClearAllPoints()
    local a=math.rad(FR.db.angle); local radius=Minimap:GetWidth()/2+4
    minimap:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*radius,math.sin(a)*radius)
end
local function dragMinimap()
    local x,y=GetCursorPosition(); local scale=Minimap:GetEffectiveScale(); local cx,cy=Minimap:GetCenter()
    if not cx then return end
    local dx,dy=x/scale-cx,y/scale-cy
    if dx==0 and dy==0 then return end
    local a
    if math.atan2 then a=math.atan2(dy,dx)
    elseif dx==0 then a=dy>0 and math.pi/2 or -math.pi/2
    else a=math.atan(dy/dx); if dx<0 then a=a+math.pi end end
    FR.db.angle=math.deg(a); positionMinimap()
end
local function hasFavorite(id)
    for i,v in ipairs(FR.db.favorites) do if v==id then return i end end
end
local function refreshSettings()
    if not settings then return end
    settings.scope:SetText("Send: "..FR.db.scope)
    for key,b in pairs(settings.toggles) do b:SetText(b.title..": "..(FR.db[key] and "On" or "Off")) end
    for _,b in ipairs(settings.favorites) do
        local i=hasFavorite(b.id)
        b:SetText((i and tostring(i)..". " or "")..FR.byID[b.id].label)
        b:GetFontString():SetTextColor(i and 1 or 0.65,i and 0.85 or 0.65,i and 0.48 or 0.65)
    end
    settings.opacity:SetText("Backdrop: "..math.floor(FR.db.backdrop*100+0.5).."%")
    settings.heightLabel:SetText("Top offset: "..FR.db.overlayY)
    settings.sizeLabel:SetText("Emoji size: "..FR.db.iconSize)
end
local function barPosition()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local half=bar:GetWidth()/2
    local limit=math.max(0,w/2-half)
    FR.db.x=math.max(-limit,math.min(limit,FR.db.x))
    FR.db.y=math.max(-h+bar:GetHeight(),math.min(0,FR.db.y))
    bar:ClearAllPoints(); bar:SetPoint("TOP",UIParent,"TOP",FR.db.x,FR.db.y)
end
function FR.RefreshUI()
    bar:SetWidth(28+#FR.db.favorites*38)
    barPosition()
    for _,b in ipairs(tiles) do b:Hide() end
    for i,id in ipairs(FR.db.favorites) do
        local r=FR.byID[id]; local b=tiles[i]
        if not b then
            b=CreateFrame("Button",nil,bar); b:SetSize(36,36)
            b.icon=texture(b,30); b.icon:SetPoint("CENTER")
            local hi=b:CreateTexture(nil,"HIGHLIGHT"); hi:SetAllPoints(); hi:SetColorTexture(1,1,1,0.18)
            b:SetScript("OnClick",function(self) FR.Send(self.id) end); tiles[i]=b
        end
        b.id=id; setIcon(b.icon,id)
        b:ClearAllPoints(); b:SetPoint("LEFT",bar,"LEFT",26+(i-1)*38,0)
        tooltip(b,r.label,table.concat(r.aliases,"  ").."  |  /"..r.emote)
        b:Show()
    end
    if FR.db.bar then bar:Show() else bar:Hide() end
    overlay:ClearAllPoints(); overlay:SetPoint("TOP",UIParent,"TOP",0,-FR.db.overlayY)
    for _,e in ipairs(active) do appearance(e.frame); place(e) end
    positionMinimap(); refreshSettings()
end
function FR.ToggleSettings()
    if settings:IsShown() then settings:Hide() else refreshSettings(); settings:Show() end
end
local function stopDrag(self) self:SetScript("OnUpdate",nil) end
local function startDrag(self,mouse)
    if mouse~="LeftButton" then return end
    GameTooltip:Hide()
    local x,y=GetCursorPosition(); local scale=UIParent:GetEffectiveScale()
    local sx,sy=FR.db.x,FR.db.y
    self:SetScript("OnUpdate",function(handle)
        if IsMouseButtonDown and not IsMouseButtonDown("LeftButton") then stopDrag(handle); return end
        local nx,ny=GetCursorPosition()
        FR.db.x=sx+(nx-x)/scale; FR.db.y=sy+(ny-y)/scale; barPosition()
    end)
end
function FR.InitUI()
    bar=panel(UIParent,218,40,0.48); bar:SetClampedToScreen(true)
    local handle=CreateFrame("Button",nil,bar); handle:SetSize(24,38); handle:SetPoint("LEFT",1,0)
    local grip=label(handle,"::","GameFontNormalLarge"); grip:SetPoint("CENTER")
    handle:SetScript("OnMouseDown",startDrag); handle:SetScript("OnMouseUp",stopDrag); handle:SetScript("OnHide",stopDrag)
    tooltip(handle,"Move reaction bar","Hold left mouse and move immediately. /fr reset restores positions.")
    overlay=CreateFrame("Frame",nil,UIParent); overlay:SetSize(650,260); overlay:SetFrameStrata("HIGH")
    overlay:EnableMouse(false); overlay:SetScript("OnUpdate",tick); overlay:Hide()

    minimap=CreateFrame("Button","ForeverReactionsMinimap",Minimap); minimap:SetSize(32,32)
    minimap:SetFrameStrata("MEDIUM"); minimap:SetFrameLevel(Minimap:GetFrameLevel()+8)
    local icon=texture(minimap,32); icon:SetPoint("CENTER"); icon:SetTexture(launcher)
    minimap:RegisterForDrag("LeftButton"); minimap:SetScript("OnDragStart",function(self) self:SetScript("OnUpdate",dragMinimap) end)
    minimap:SetScript("OnDragStop",stopDrag); minimap:SetScript("OnClick",FR.ToggleSettings)
    tooltip(minimap,"Forever Reactions","Click for settings. Drag around the minimap.")

    settings=panel(UIParent,530,406,0.96); settings:SetPoint("CENTER",0,0); settings:SetFrameStrata("DIALOG")
    settings:EnableMouse(true); settings:SetMovable(true); settings:SetClampedToScreen(true); settings:RegisterForDrag("LeftButton")
    settings:SetScript("OnDragStart",function(self) self:StartMoving() end); settings:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    local logo=texture(settings,28); logo:SetTexture(launcher); logo:SetPoint("TOPLEFT",13,-10)
    label(settings,"Forever Reactions","GameFontNormalLarge"):SetPoint("TOPLEFT",48,-17)
    button(settings,"X",30,24,function() settings:Hide() end):SetPoint("TOPRIGHT",-8,-8)
    settings.scope=button(settings,"",160,26,function()
        local nextScope={GROUP="GUILD",GUILD="LOCAL",LOCAL="GROUP"}
        FR.db.scope=nextScope[FR.db.scope]; refreshSettings()
    end); settings.scope:SetPoint("TOPLEFT",12,-48)
    tooltip(settings.scope,"Button broadcast","Group, guild or local. Chat and emotes are observed independently.")
    settings.toggles={}
    local toggles={{"enabled","Reactions"},{"bar","Favorite bar"},{"text","Text emojis"},{"emotes","Emotes"},{"names","Names"}}
    for i,item in ipairs(toggles) do
        local key=item[1]
        local b=button(settings,"",160,26,function() FR.db[key]=not FR.db[key]; FR.RefreshUI() end)
        b.title=item[2]; b:SetPoint("TOPLEFT",12+((i)%3)*172,-48-math.floor(i/3)*30); settings.toggles[key]=b
    end
    label(settings,"Favorites  (left-click toggle; right-click move to front)"):SetPoint("TOPLEFT",14,-117)
    settings.favorites={}
    for i,r in ipairs(FR.catalog) do
        local b=button(settings,"",123,33,function(self,mouse)
            local index=hasFavorite(self.id)
            if mouse=="RightButton" then
                if index then table.remove(FR.db.favorites,index); table.insert(FR.db.favorites,1,self.id)
                else table.insert(FR.db.favorites,1,self.id) end
            elseif index then
                if #FR.db.favorites>1 then table.remove(FR.db.favorites,index) end
            else table.insert(FR.db.favorites,self.id) end
            FR.RefreshUI()
        end)
        b:RegisterForClicks("LeftButtonUp","RightButtonUp"); b.id=r.id
        b:SetPoint("TOPLEFT",12+((i-1)%4)*126,-139-math.floor((i-1)/4)*36)
        b.icon=texture(b,23); b.icon:SetPoint("LEFT",5,0); setIcon(b.icon,r.id); b:GetFontString():ClearAllPoints(); b:GetFontString():SetPoint("LEFT",30,0)
        tooltip(b,r.label,table.concat(r.aliases,"  ").."  |  /"..r.emote)
        settings.favorites[i]=b
    end
    settings.opacity=button(settings,"",160,26,function()
        local n=math.floor(FR.db.backdrop*10+0.5); FR.db.backdrop=((n+2)%10)/10; FR.RefreshUI()
    end); settings.opacity:SetPoint("TOPLEFT",12,-292)
    tooltip(settings.opacity,"Overlay backdrop","Cycle 0%, 20%, 40%, 60%, 80%. Default transparent.")
    local function adjust(key,change,lo,hi)
        FR.db[key]=math.max(lo,math.min(hi,FR.db[key]+change)); FR.RefreshUI()
    end
    settings.heightLabel=label(settings,""); settings.heightLabel:SetPoint("TOPLEFT",211,-299)
    button(settings,"-",25,26,function() adjust("overlayY",-15,30,420) end):SetPoint("TOPLEFT",180,-292)
    button(settings,"+",25,26,function() adjust("overlayY",15,30,420) end):SetPoint("TOPLEFT",312,-292)
    settings.sizeLabel=label(settings,""); settings.sizeLabel:SetPoint("TOPLEFT",380,-299)
    button(settings,"-",25,26,function() adjust("iconSize",-4,24,64) end):SetPoint("TOPLEFT",350,-292)
    button(settings,"+",25,26,function() adjust("iconSize",4,24,64) end):SetPoint("TOPRIGHT",-12,-292)
    button(settings,"Preview",160,26,function() SlashCmdList.FOREVERREACTIONS("test") end):SetPoint("BOTTOMLEFT",12,14)
    button(settings,"Reset positions",160,26,function() SlashCmdList.FOREVERREACTIONS("reset") end):SetPoint("BOTTOMRIGHT",-12,14)
    settings:Hide(); FR.RefreshUI()
end


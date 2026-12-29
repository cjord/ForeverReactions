ForeverReactions = {}
local FR = ForeverReactions
-- Atlas order is fixed; stable IDs keep alpha clients compatible.
FR.catalog = {
    {id="like",label="Like",aliases={":like:",":+1:","\240\159\145\141"},emote="agree",verbs={"agrees","agree","nods","nod"}},
    {id="love",label="Love",aliases={":heart:",":love:","<3","\226\157\164\239\184\143","\226\157\164"},emote="love",verbs={"loves","love"}},
    {id="laugh",label="Laugh",aliases={":laugh:",":joy:","xd",":D","\240\159\152\130"},emote="laugh",verbs={"laughs","laugh"}},
    {id="cheer",label="Cheer",aliases={":cheer:",":tada:","\240\159\142\137"},emote="cheer",verbs={"cheers","cheer"}},
    {id="wow",label="Wow",aliases={":wow:",":o","\240\159\152\174"},emote="gasp",verbs={"gasps","gasp"}},
    {id="sad",label="Sad",aliases={":sad:",":cry:",":(","\240\159\152\162"},emote="cry",verbs={"cries","cry"}},
    {id="smile",label="Smile",aliases={":smile:",":)","\240\159\152\138"},emote="smile",verbs={"smiles","smile"}},
    {id="angry",label="Angry",aliases={":angry:",">:(","\240\159\152\161"},emote="angry",verbs={"angrily","growls","growl"}},
    {id="clap",label="Clap",aliases={":clap:","\240\159\145\143"},emote="clap",verbs={"claps","clap","applauds","applaud"}},
    {id="thanks",label="Thanks",aliases={":thanks:",":pray:","\240\159\153\143"},emote="thank",verbs={"thanks","thank"}},
    {id="salute",label="Salute",aliases={":salute:","o7","\240\159\171\161"},emote="salute",verbs={"salutes","salute"}},
    {id="shrug",label="Shrug",aliases={":shrug:","\240\159\164\183"},emote="shrug",verbs={"shrugs","shrug"}},
    {id="confused",label="Confused",aliases={":confused:",":/","\240\159\152\149"},emote="confused",verbs={"confused","looks confused"}},
    {id="facepalm",label="Facepalm",aliases={":facepalm:","\240\159\164\166"},emote="facepalm",verbs={"facepalms","facepalm"}},
    {id="cool",label="Cool",aliases={":cool:","b)","\240\159\152\142"},emote="cool",verbs={"cool"}},
    {id="skull",label="Skull",aliases={":skull:",":rip:","\240\159\146\128"},emote="mourn",verbs={"mourns","mourn"}},
}
FR.byID, FR.aliases = {}, {}
for i,r in ipairs(FR.catalog) do
    r.index=i-1; FR.byID[r.id]=r
    for _,a in ipairs(r.aliases) do FR.aliases[string.lower(a)]=r.id end
end
-- Never inspect, compare, stringify, concatenate or store secret event values.
function FR.Safe(value, kind)
    if issecretvalue and issecretvalue(value) then return false end
    return type(value)==kind
end
function FR.ParseText(message)
    if not FR.Safe(message,"string") or #message>512 then return end
    local found,seen={},{}
    for token in string.gmatch(string.lower(message),"%S+") do
        local id=FR.aliases[token]
        if id and not seen[id] then
            found[#found+1],seen[id]=id,true
            if #found==3 then break end
        end
    end
    return found
end
function FR.Name(sender)
    if not FR.Safe(sender,"string") then return end
    -- Titles can arrive appended to an ordinary name; use the first token, strip realm.
    local name=string.match(sender,"^%s*([^%s%-]+)")
    if not name or #name>50 then return end
    return name
end
function FR.NameKey(sender)
    local name=FR.Name(sender)
    if name then return string.lower(name) end
end
function FR.ParseEmote(message,sender)
    if not FR.Safe(message,"string") or not FR.Safe(sender,"string") or #message>512 then return end
    local name=FR.Name(sender)
    if not name then return end
    local lower=string.lower(message)
    local full=string.lower(sender).." "
    local short=string.lower(name).." "
    if string.sub(lower,1,#full)==full then lower=string.sub(lower,#full+1)
    elseif string.sub(lower,1,#short)==short then lower=string.sub(lower,#short+1)
    elseif string.sub(lower,1,4)=="you " then lower=string.sub(lower,5)
    else return end
    for _,r in ipairs(FR.catalog) do
        for _,verb in ipairs(r.verbs) do
            local nextChar=string.sub(lower,#verb+1,#verb+1)
            if string.sub(lower,1,#verb)==verb and (nextChar=="" or not string.match(nextChar,"[a-z]")) then return r.id end
        end
    end
end
function FR.Decode(message)
    if not FR.Safe(message,"string") or #message>64 then return end
    local id=string.match(message,"^1:([a-z]+)$")
    if id and FR.byID[id] then return id end
end
function FR.NewBucket(capacity,rate)
    local tokens,last=capacity,nil
    return function(now)
        if last then tokens=math.min(capacity,tokens+math.max(0,now-last)*rate) end
        last=now
        if tokens<1 then return false end
        tokens=tokens-1
        return true
    end
end
-- Same chat line is unique; overlapping channels/emote events can echo under different names.
-- Do not dedupe intentional repeated clicks/addon packets.
function FR.NewDeduper()
    local recent,lines={},{}
    local prune=0
    return function(now,name,id,source,line)
        if now>=prune then
            for k,v in pairs(recent) do if now-v.time>1 then recent[k]=nil end end
            for k,v in pairs(lines) do if now-v>5 then lines[k]=nil end end
            prune=now+1
        end
        local key=name..":"..id
        if FR.Safe(line,"number") and line>0 then
            local lk=tostring(line)..":"..id
            if lines[lk] and now-lines[lk]<5 then return false end
            lines[lk]=now
        end
        local old=recent[key]
        if source~="button" and source~="addon" and source~="preview" and old and now-old.time<0.35 then
            if old.source~=source or not (FR.Safe(line,"number") and line>0) then return false end
        end
        recent[key]={source=source,time=now}
        return true
    end
end
local function clamp(v,lo,hi,default)
    v=tonumber(v); if not v or v~=v then return default end
    return math.max(lo,math.min(hi,v))
end
function FR.NormalizeDB(db)
    if type(db)~="table" then db={} end
    local valid,seen={},{}
    if type(db.favorites)=="table" then
        for _,id in ipairs(db.favorites) do
            if FR.byID[id] and not seen[id] then valid[#valid+1],seen[id]=id,true end
        end
    end
    if #valid==0 then valid={"like","love","laugh","cheer","wow"} end
    db.favorites=valid
    if db.scope~="GUILD" and db.scope~="LOCAL" then db.scope="GROUP" end
    for _,key in ipairs({"text","emotes","enabled","bar","names"}) do db[key]=db[key]~=false end
    db.angle=clamp(db.angle,-360,360,225)
    db.x,db.y=tonumber(db.x) or 0,tonumber(db.y) or -55
    db.backdrop=clamp(db.backdrop,0,0.9,0)
    db.overlayY=clamp(db.overlayY,30,420,185)
    db.iconSize=clamp(db.iconSize,24,64,44)
    return db
end


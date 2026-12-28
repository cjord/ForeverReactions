ForeverReactions = {}
local FR = ForeverReactions

-- Stable protocol identifiers; labels and aliases may change independently.
FR.catalog = {
    { id = "like", label = "Like", glyph = "+1", color = {0.35, 0.85, 0.58}, aliases = {":like:", ":+1:", "👍"}, emote = "agree", verbs = {"agrees", "agree", "nods", "nod"} },
    { id = "love", label = "Love", glyph = "<3", color = {1, 0.42, 0.51}, aliases = {":heart:", ":love:", "<3", "❤️", "❤"}, emote = "love", verbs = {"loves", "love"} },
    { id = "laugh", label = "Laugh", glyph = "XD", color = {1, 0.79, 0.35}, aliases = {":laugh:", ":joy:", "xd", ":D", "😂"}, emote = "laugh", verbs = {"laughs", "laugh"} },
    { id = "cheer", label = "Cheer", glyph = "GG", color = {0.66, 0.77, 1}, aliases = {":cheer:", ":tada:", "🎉"}, emote = "cheer", verbs = {"cheers", "cheer", "claps", "clap"} },
    { id = "wow", label = "Wow", glyph = ":O", color = {0.95, 0.66, 0.40}, aliases = {":wow:", ":o", "😮"}, emote = "gasp", verbs = {"gasps", "gasp"} },
    { id = "sad", label = "Sad", glyph = ":(", color = {0.55, 0.76, 1}, aliases = {":sad:", ":cry:", ":(", "😢"}, emote = "cry", verbs = {"cries", "cry"} },
    { id = "smile", label = "Smile", glyph = ":)", color = {1, 0.87, 0.46}, aliases = {":smile:", ":)", "😊"}, emote = "smile", verbs = {"smiles", "smile"} },
}
FR.byID = {}
FR.aliases = {}
for _, reaction in ipairs(FR.catalog) do
    FR.byID[reaction.id] = reaction
    for _, alias in ipairs(reaction.aliases) do FR.aliases[string.lower(alias)] = reaction.id end
end
function FR.ParseText(message)
    if type(message) ~= "string" or #message > 512 then return end
    -- Whole whitespace-delimited tokens only. No substring hits in ordinary words.
    local found, seen = {}, {}
    for token in string.gmatch(string.lower(message), "%S+") do
        local id = FR.aliases[token]
        if id and not seen[id] then
            found[#found + 1], seen[id] = id, true
            if #found == 3 then break end
        end
    end
    return found
end

function FR.ParseEmote(message, sender)
    if type(message) ~= "string" or type(sender) ~= "string" then return end
    -- Alpha: conservative English client matching at the beginning of the emote.
    local name = string.match(sender, "^([^-]+)") or sender
    local lower = string.lower(message)
    local prefix = string.lower(name) .. " "
    if string.sub(lower, 1, #prefix) == prefix then
        lower = string.sub(lower, #prefix + 1)
    elseif string.sub(lower, 1, 4) == "you " then
        lower = string.sub(lower, 5)
    else
        return
    end
    local verb = string.match(lower, "^([a-z]+)")
    for _, reaction in ipairs(FR.catalog) do
        for _, candidate in ipairs(reaction.verbs) do
            if verb == candidate then return reaction.id end
        end
    end
end

function FR.Decode(message)
    if type(message) ~= "string" then return end
    local id = string.match(message, "^1:([a-z]+)$")
    if FR.byID[id] then return id end
end

function FR.NewLimiter(interval, limit)
    local window, count = 0, 0
    return function(now)
        if now < window or now - window >= interval then window, count = now, 0 end
        if count >= limit then return false end
        count = count + 1
        return true
    end
end

function FR.NormalizeDB(db)
    if type(db) ~= "table" then db = {} end
    local valid = {}
    if type(db.favorites) == "table" then
        local seen = {}
        for _, id in ipairs(db.favorites) do
            if FR.byID[id] and not seen[id] then
                valid[#valid + 1], seen[id] = id, true
            end
        end
    end
    if #valid == 0 then valid = {"like", "love", "laugh", "cheer", "wow"} end
    db.favorites = valid
    if db.scope ~= "GUILD" and db.scope ~= "LOCAL" then db.scope = "GROUP" end
    db.text = db.text ~= false
    db.emotes = db.emotes ~= false
    db.enabled = db.enabled ~= false
    db.bar = db.bar ~= false
    db.angle = tonumber(db.angle) or 225
    db.x, db.y = tonumber(db.x) or 0, tonumber(db.y) or -55
    return db
end

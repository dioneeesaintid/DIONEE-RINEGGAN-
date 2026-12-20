--// ============================================================
--// DIONEE HUB — FINAL NAME THEM ALL SCRIPT
--// Repo: dioneeesaintid/DIONEE-RINEGGAN-
--// Uses: rinnegan_ui.lua (Multi-Eye + SFX + System Info Grid)
--//       wordbank.lua
--// Remote-only submit (NO keyboard popup) + Strict Round Lock
--// ============================================================

local UI_URL = "https://raw.githubusercontent.com/dioneeesaintid/DIONEE-RINEGGAN-/main/rinnegan_ui.lua?v=" .. tostring(os.time())
local WORDBANK_URL = "https://raw.githubusercontent.com/dioneeesaintid/DIONEE-RINEGGAN-/main/wordbank.lua"

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

--// Load Final Multi-Eye Rinnegan UI (with Sharingan SFX & SYSTEM INFO Grid)
local RinneganUI = loadstring(game:HttpGet(UI_URL))()
local Hub = RinneganUI:CreateWindow({
    Title = "Dionee Hub",
    IntroSubtitle = "Loading script made by Dionee Rinnegan",
})

local SPEED_PRESETS = {
    { Name = "Instant (0.1s)", Delay = 0.10 },
    { Name = "Fast (0.25s)",   Delay = 0.25 },
    { Name = "Normal (0.6s)",  Delay = 0.60 },
    { Name = "Human (1.1s)",   Delay = 1.10 },
    { Name = "Slow (1.8s)",    Delay = 1.80 },
}

local WORD_ORDERS = {
    "Unique First",
    "Random",
    "Sequential",
    "Shortest First",
    "Longest First",
}

local State = {
    Running = true,
    Enabled = false,
    RoundActive = false,          -- STRICT: only true after RoundStarted fires
    OrderIndex = 1,
    PickMode = "Unique First",
    SpeedIndex = 2,
    Delay = 0.25,
    CurrentCategory = "Waiting...",
    LastWord = "-",
    Accepted = 0,
    Rejected = 0,
    WordBank = {},
    UsedWords = {},
}

local conns = {}
Hub.OnUnload = function()
    State.Running = false
    State.Enabled = false
    State.RoundActive = false
    for _, c in ipairs(conns) do
        if c and c.Disconnect then c:Disconnect() end
    end
end

--// Helpers
local function getRemote(name)
    local folder = ReplicatedStorage:FindFirstChild("Remotes")
    return folder and folder:FindFirstChild(name) or nil
end

local function normalizeCat(str)
    if typeof(str) ~= "string" then return "" end
    return str:lower()
        :gsub("&", "and")
        :gsub("[^%w%s]", "")
        :gsub("%s+", " ")
        :gsub("^%s+", "")
        :gsub("%s+$", "")
end

local function applyWordBankTable(data)
    local normalized = {}
    local catCount, wordCount = 0, 0
    for k, list in pairs(data) do
        if typeof(k) == "string" and typeof(list) == "table" then
            local key = normalizeCat(k)
            if key ~= "" then
                normalized[key] = list
                catCount += 1
                wordCount += #list
            end
        end
    end
    State.WordBank = normalized
    return catCount, wordCount
end

local function loadWordBank()
    local raw = nil

    local ok1, res1 = pcall(function() return game:HttpGet(WORDBANK_URL) end)
    if ok1 and typeof(res1) == "string" and #res1 > 100 then
        raw = res1
    end

    if not raw then
        local ok2, res2 = pcall(function()
            return game:HttpGet(WORDBANK_URL .. "?v=" .. tostring(os.time()), true)
        end)
        if ok2 and typeof(res2) == "string" and #res2 > 100 then
            raw = res2
        end
    end

    if not raw then
        local req = request or http_request or (http and http.request)
        if req then
            local ok3, res3 = pcall(function()
                return req({ Url = WORDBANK_URL, Method = "GET" })
            end)
            if ok3 and res3 and typeof(res3.Body) == "string" and #res3.Body > 100 then
                raw = res3.Body
            end
        end
    end

    if not raw then return false, "Wordbank fetch failed" end

    local fn, err = loadstring(raw)
    if not fn then return false, "Syntax error: " .. tostring(err):sub(1, 30) end

    local ok, data = pcall(fn)
    if not ok or typeof(data) ~= "table" then return false, "Invalid wordbank table" end

    local c, w = applyWordBankTable(data)
    return true, ("Loaded %d categories / %d words"):format(c, w)
end

local function findCategoryKey(rawCat)
    local clean = normalizeCat(rawCat)
    if clean == "" then return nil end
    if State.WordBank[clean] then return clean end
    local bestKey, bestLen = nil, 0
    for k, _ in pairs(State.WordBank) do
        if clean:find(k, 1, true) or k:find(clean, 1, true) then
            if #k > bestLen then
                bestKey = k
                bestLen = #k
            end
        end
    end
    return bestKey
end

local function fetchMyCategory()
    local GetActiveCategories = getRemote("GetActiveCategories")
    if GetActiveCategories and GetActiveCategories:IsA("RemoteFunction") then
        local ok, res = pcall(function() return GetActiveCategories:InvokeServer() end)
        if ok and typeof(res) == "table" then
            local myId = LocalPlayer.UserId
            local fallbackCat = nil
            for _, entry in pairs(res) do
                if typeof(entry) == "table" and entry.category then
                    fallbackCat = entry.category
                    if typeof(entry.seatUserIds) == "table" then
                        for _, uid in pairs(entry.seatUserIds) do
                            if tonumber(uid) == myId then
                                return tostring(entry.category)
                            end
                        end
                    end
                end
            end
            if fallbackCat then return tostring(fallbackCat) end
        end
    end

    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        local roundUI = pg:FindFirstChild("RoundUI")
        local title = roundUI and roundUI:FindFirstChild("Title")
        local cat = title and title:FindFirstChild("Category")
        if cat and cat:IsA("TextLabel") and cat.Text ~= "" and cat.Text:lower() ~= "category" then
            return cat.Text
        end
        local stripUI = pg:FindFirstChild("CategoryStripGui")
        local strip = stripUI and stripUI:FindFirstChild("Strip")
        local scat = strip and strip:FindFirstChild("CategoryLabel")
        if scat and scat:IsA("TextLabel") and scat.Text ~= "" and scat.Text:lower() ~= "category" then
            return scat.Text
        end
    end
    return nil
end

local function pickWord(catKey)
    local list = State.WordBank[catKey]
    if not list or #list == 0 then return nil end
    State.UsedWords[catKey] = State.UsedWords[catKey] or {}
    local used = State.UsedWords[catKey]

    local available = {}
    for _, w in ipairs(list) do
        if typeof(w) == "string" and not used[w:lower()] then
            table.insert(available, w)
        end
    end

    if #available == 0 then
        State.UsedWords[catKey] = {}
        for _, w in ipairs(list) do
            if typeof(w) == "string" then
                table.insert(available, w)
            end
        end
    end
    if #available == 0 then return nil end

    local mode = State.PickMode
    if mode == "Unique First" then
        return available[#available]
    elseif mode == "Random" then
        return available[math.random(1, #available)]
    elseif mode == "Sequential" then
        return available[1]
    elseif mode == "Shortest First" then
        table.sort(available, function(a, b) return #a < #b end)
        return available[1]
    elseif mode == "Longest First" then
        table.sort(available, function(a, b) return #a > #b end)
        return available[1]
    end
    return available[1]
end

--// REMOTE-ONLY SUBMIT (Never touches TextBox, never opens mobile keyboard)
local function submitWordRemoteOnly(word, catKey)
    if not word or word == "" then return end
    local r = getRemote("SubmitWord")
    if r and r:IsA("RemoteEvent") then
        State.UsedWords[catKey] = State.UsedWords[catKey] or {}
        State.UsedWords[catKey][word:lower()] = true
        State.LastWord = word
        pcall(function()
            r:FireServer(word)
        end)
    end
end

--// Build Tabs
Hub:AddSectionLabel("MAIN")
local AutoTab = Hub:AddTab("Auto Answer", "spark")

Hub:AddSectionLabel("SYSTEM")
local CreditsTab  = Hub:AddTab("Credits", "credits")
local SettingsTab = Hub:AddTab("Settings", "settings")

--// Auto Answer Tab
local RoundCard = AutoTab:AddInfoCard("ROUND STATUS", "Waiting for round to start...")
local CatCard   = AutoTab:AddInfoCard("DETECTED CATEGORY", "Waiting...")
local StatsCard = AutoTab:AddInfoCard("SESSION STATS", "Last: -  |  Accepted: 0  |  Rejected: 0")

local function updateUI()
    RoundCard:Set(State.RoundActive and "LIVE — Auto Answer Active" or "Waiting for round to start...")
    CatCard:Set(State.CurrentCategory)
    StatsCard:Set(("Last: %s  |  Accepted: %d  |  Rejected: %d"):format(
        State.LastWord, State.Accepted, State.Rejected
    ))
end

AutoTab:AddToggle("Auto Answer", "Only submits after the round starts (spammable)", false, function(state)
    State.Enabled = state
    Hub:SetStatus(state and "Armed" or "Paused", state and RinneganUI.Theme.Online or RinneganUI.Theme.Accent)
    Hub:Notify("Dionee Hub", "Auto Answer: " .. (state and "ON" or "OFF"), 2)
end)

AutoTab:AddButton(
    "Word Order: " .. State.PickMode,
    "Tap to cycle: Unique First / Random / Sequential / Shortest / Longest",
    function(tLbl)
        State.OrderIndex = (State.OrderIndex % #WORD_ORDERS) + 1
        State.PickMode = WORD_ORDERS[State.OrderIndex]
        tLbl.Text = "Word Order: " .. State.PickMode
        Hub:Notify("Dionee Hub", "Word Order: " .. State.PickMode, 1.8)
    end,
    "glow"
)

AutoTab:AddButton(
    "Typing Speed: " .. SPEED_PRESETS[State.SpeedIndex].Name,
    "Tap to cycle: Instant / Fast / Normal / Human / Slow",
    function(tLbl)
        State.SpeedIndex = (State.SpeedIndex % #SPEED_PRESETS) + 1
        local preset = SPEED_PRESETS[State.SpeedIndex]
        State.Delay = preset.Delay
        tLbl.Text = "Typing Speed: " .. preset.Name
        Hub:Notify("Dionee Hub", "Speed: " .. preset.Name, 1.8)
    end,
    "glow"
)

--// Credits Tab (Matches SYSTEM INFO 2-column grid design + Eye Badges)
CreditsTab:AddSpacer(4)
CreditsTab:AddHeader("CREDITS & COMMUNITY")
CreditsTab:AddGrid({
    { eye = "Rinnegan",   label = "Creator",        value = "DIONEE" },
    { eye = "Itachi MS",  label = "Lead Developer", value = "DIONEE SAIND " },
    { eye = "3-Tomoe",    label = "Discord",        value = "MAINTENANCE" },
    { eye = "Sasuke EMS", label = "Repository",     value = "MAINTENANCE" },
    { eye = "Madara EMS", label = "Detected Game",  value = Hub.GameInfo.Name },
    { icon = "exec",      label = "Executor",       value = Hub.Executor },
})

--// Settings Tab
SettingsTab:AddButton("Rejoin Server", "Rejoins the current game server", function()
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end)

SettingsTab:AddButton("Unload Dionee Hub", "Stops all loops and closes the UI", function()
    Hub:Destroy()
end, "danger")

--// Connect Remotes (STRICT Round Lock)
local WordAcceptedRemote   = getRemote("WordAccepted")
local WordRejectedRemote   = getRemote("WordRejected")
local CategoryRevealRemote = getRemote("CategoryReveal")
local CategoryPhaseRemote  = getRemote("CategoryPhase")
local RoundStartedRemote   = getRemote("RoundStarted")
local RoundEndedRemote     = getRemote("RoundEnded")

if WordAcceptedRemote and WordAcceptedRemote:IsA("RemoteEvent") then
    table.insert(conns, WordAcceptedRemote.OnClientEvent:Connect(function(_, acceptedWord)
        State.Accepted += 1
        if typeof(acceptedWord) == "string" then
            local key = findCategoryKey(State.CurrentCategory)
            if key then
                State.UsedWords[key] = State.UsedWords[key] or {}
                State.UsedWords[key][acceptedWord:lower()] = true
            end
        end
        updateUI()
    end))
end

if WordRejectedRemote and WordRejectedRemote:IsA("RemoteEvent") then
    table.insert(conns, WordRejectedRemote.OnClientEvent:Connect(function()
        State.Rejected += 1
        updateUI()
    end))
end

if CategoryRevealRemote and CategoryRevealRemote:IsA("RemoteEvent") then
    table.insert(conns, CategoryRevealRemote.OnClientEvent:Connect(function(cat)
        if typeof(cat) == "string" and cat ~= "" then
            State.CurrentCategory = cat
            updateUI()
        end
    end))
end

if CategoryPhaseRemote and CategoryPhaseRemote:IsA("RemoteEvent") then
    table.insert(conns, CategoryPhaseRemote.OnClientEvent:Connect(function()
        State.RoundActive = false
        local raw = fetchMyCategory()
        if raw then State.CurrentCategory = raw end
        updateUI()
    end))
end

if RoundStartedRemote and RoundStartedRemote:IsA("RemoteEvent") then
    table.insert(conns, RoundStartedRemote.OnClientEvent:Connect(function()
        State.UsedWords = {}
        State.RoundActive = true
        local raw = fetchMyCategory()
        if raw then State.CurrentCategory = raw end
        updateUI()
    end))
end

if RoundEndedRemote and RoundEndedRemote:IsA("RemoteEvent") then
    table.insert(conns, RoundEndedRemote.OnClientEvent:Connect(function()
        State.RoundActive = false
        updateUI()
    end))
end

--// Boot Wordbank & Auto Loop
task.spawn(function()
    local _, msg = loadWordBank()
    Hub:Notify("Dionee Hub", msg, 3)

    while State.Running do
        local raw = fetchMyCategory()
        if raw and raw ~= "" then
            State.CurrentCategory = raw
        else
            raw = State.CurrentCategory
        end

        -- STRICT: Only submits when Enabled AND RoundStarted has fired
        if State.Enabled and State.RoundActive and next(State.WordBank) ~= nil then
            if raw and raw ~= "" and raw ~= "Waiting..." then
                local key = findCategoryKey(raw)
                if key then
                    local w = pickWord(key)
                    if w then
                        submitWordRemoteOnly(w, key)
                    end
                end
            end
        end

        updateUI()
        task.wait(State.Delay)
    end
end)

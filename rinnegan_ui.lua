--// ============================================================
--// RINNEGAN UI LIBRARY — UPGRADED MULTI-EYE + SFX EDITION
--// Eyes: Rinnegan | Itachi MS | 3-Tomoe | Sasuke EMS | Madara EMS
--// Features: Live Theme Sync (Icons + Toggles), Eye-Morph Ripple,
--//           SFX Mute Toggle, Slider, Dropdown, Input, Keybind
--// Repo: dioneeesaintid/DIONEE-RINEGGAN-
--// File: rinnegan_ui.lua
--// ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")
local SoundService = game:GetService("SoundService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local RinneganUI = {}
RinneganUI.__index = RinneganUI

--// Configurable Sharingan Sound IDs & Mute State
RinneganUI.Muted = false
RinneganUI.Sounds = {
    IntroAwaken  = "rbxassetid://9125402735", -- Replace with distinct deep bass/pulse ID if desired
    SharinganSFX = "rbxassetid://9125402735", -- Eye pop-up / cycle sound
    Volume       = 0.85,
}

local function playSFX(soundId, pitch, vol)
    if RinneganUI.Muted then return end
    task.spawn(function()
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = soundId or RinneganUI.Sounds.SharinganSFX
            s.Volume = vol or RinneganUI.Sounds.Volume
            s.PlaybackSpeed = pitch or 1.0
            s.Parent = SoundService
            s:Play()
            task.delay(3.5, function()
                if s and s.Parent then s:Destroy() end
            end)
        end)
    end)
end

--// Safe GUI Parent
local GuiParent = (pcall(function() return gethui() end) and gethui())
    or (pcall(function() return CoreGui.Name end) and CoreGui)
    or LocalPlayer:WaitForChild("PlayerGui")

for _, name in ipairs({ "DioneRinneganIntro", "DioneRinneganHub", "DioneeRinegganGUI" }) do
    local old = GuiParent:FindFirstChild(name)
    if old then old:Destroy() end
end

--// Dual Theme Palettes
local PALETTES = {
    Rinnegan = {
        BgDark     = Color3.fromHex("#040208"),
        BgMain     = Color3.fromHex("#090611"),
        Sidebar    = Color3.fromHex("#0B0714"),
        Card       = Color3.fromHex("#120C21"),
        CardTop    = Color3.fromHex("#18102B"),
        CardHover  = Color3.fromHex("#1C1333"),
        DockBg     = Color3.fromHex("#0D0818"),
        ActiveTab  = Color3.fromHex("#1F1438"),
        Accent     = Color3.fromHex("#8B5CF6"),
        AccentSoft = Color3.fromHex("#C4B5FD"),
        AccentDeep = Color3.fromHex("#5B21B6"),
        Border     = Color3.fromHex("#281A46"),
        BorderGlow = Color3.fromHex("#7C3AED"),
        Online     = Color3.fromHex("#34D399"),
        Text       = Color3.fromHex("#F5F3FF"),
        SubText    = Color3.fromHex("#A193BE"),
        Muted      = Color3.fromHex("#64577E"),
        EyeCore    = Color3.fromHex("#7E57A6"),
        EyeLight   = Color3.fromHex("#DDD6FE"),
        EyeRing    = Color3.fromHex("#0D0718"),
        Danger     = Color3.fromHex("#EF4444"),
        DangerBg   = Color3.fromHex("#240D1B"),
    },
    Sharingan = {
        BgDark     = Color3.fromHex("#090204"),
        BgMain     = Color3.fromHex("#110406"),
        Sidebar    = Color3.fromHex("#140508"),
        Card       = Color3.fromHex("#1D080C"),
        CardTop    = Color3.fromHex("#270A10"),
        CardHover  = Color3.fromHex("#320D14"),
        DockBg     = Color3.fromHex("#140508"),
        ActiveTab  = Color3.fromHex("#380C14"),
        Accent     = Color3.fromHex("#DC2626"),
        AccentSoft = Color3.fromHex("#FCA5A5"),
        AccentDeep = Color3.fromHex("#7F1D1D"),
        Border     = Color3.fromHex("#4A141E"),
        BorderGlow = Color3.fromHex("#EF4444"),
        Online     = Color3.fromHex("#F87171"),
        Text       = Color3.fromHex("#FFF1F2"),
        SubText    = Color3.fromHex("#D49AA3"),
        Muted      = Color3.fromHex("#8A4E58"),
        EyeCore    = Color3.fromHex("#DC2626"),
        EyeLight   = Color3.fromHex("#FF6B6B"),
        EyeRing    = Color3.fromHex("#1A0004"),
        Danger     = Color3.fromHex("#EF4444"),
        DangerBg   = Color3.fromHex("#2E080E"),
    },
}

local EYE_TYPES = {
    "Rinnegan",
    "Itachi MS",
    "3-Tomoe",
    "Sasuke EMS",
    "Madara EMS",
}
RinneganUI.EyeTypes = EYE_TYPES

local T = {}
for k, v in pairs(PALETTES.Rinnegan) do T[k] = v end
RinneganUI.Theme = T

--// Helpers
local function detectGameInfo()
    local info = {
        Name = "Place " .. tostring(game.PlaceId),
        PlaceId = tostring(game.PlaceId),
        Creator = "Unknown",
    }
    pcall(function()
        local prod = MarketplaceService:GetProductInfo(game.PlaceId)
        if prod then
            if prod.Name and prod.Name ~= "" then info.Name = prod.Name end
            if prod.Creator and prod.Creator.Name then info.Creator = prod.Creator.Name end
        end
    end)
    return info
end

local function detectExecutor()
    local name = "Unknown"
    pcall(function()
        if identifyexecutor then
            local n, v = identifyexecutor()
            name = v and (tostring(n) .. " " .. tostring(v)) or tostring(n)
        elseif getexecutorname then
            name = tostring(getexecutorname())
        end
    end)
    return name
end

local function getAvatarImage()
    local content = ""
    pcall(function()
        content = Players:GetUserThumbnailAsync(
            LocalPlayer.UserId,
            Enum.ThumbnailType.HeadShot,
            Enum.ThumbnailSize.Size150x150
        )
    end)
    return content
end

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function addCardGradient(parent, topColor, botColor, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, topColor or T.CardTop),
        ColorSequenceKeypoint.new(1, botColor or T.Card),
    })
    g.Rotation = rot or 90
    g.Parent = parent
    return g
end

local function makeDraggable(handle, target, onTap)
    local dragging, moved = false, false
    local dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = target.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then moved = true end
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if dragging and not moved and onTap then onTap() end
            dragging = false
        end
    end)
end

--// Vector Icon Builder (with live theme sync support)
local function drawIcon(parent, iconType, color, sizePx, regBg, regStroke, colorKey)
    local s = sizePx or 16
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.fromOffset(s, s)
    wrap.Position = UDim2.fromScale(0.5, 0.5)
    wrap.AnchorPoint = Vector2.new(0.5, 0.5)
    wrap.BackgroundTransparency = 1
    wrap.Parent = parent

    local function box(w, h, x, y, rot, col, transp, rad, customKey)
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(w, h)
        f.Position = UDim2.new(0.5, x, 0.5, y)
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Rotation = rot or 0
        f.BackgroundColor3 = col or color
        f.BackgroundTransparency = transp or 0
        f.BorderSizePixel = 0
        f.Parent = wrap
        if rad then addCorner(f, rad) end
        if regBg and (transp or 0) < 1 then
            regBg(f, customKey or colorKey or "AccentSoft")
        end
        return f
    end

    local function ring(d, x, y, thick, col, customKey)
        local f = box(d, d, x, y, 0, color, 1, d)
        local st = addStroke(f, col or color, thick or 1.4, 0)
        if regStroke then
            regStroke(st, customKey or colorKey or "AccentSoft")
        end
        return f
    end

    if iconType == "home" then
        local base = box(s * 0.58, s * 0.44, 0, s * 0.16, 0, color, 1, 1.5)
        local st = addStroke(base, color, 1.4, 0)
        if regStroke then regStroke(st, colorKey or "AccentSoft") end
        box(s * 0.52, 1.6, -s * 0.17, -s * 0.17, -40, color, 0, 2)
        box(s * 0.52, 1.6, s * 0.17, -s * 0.17, 40, color, 0, 2)
    elseif iconType == "spark" then
        box(s * 0.16, s * 0.85, 0, 0, 0, color, 0, 99)
        box(s * 0.85, s * 0.16, 0, 0, 0, color, 0, 99)
        box(s * 0.13, s * 0.55, 0, 0, 45, color, 0.35, 99)
        box(s * 0.13, s * 0.55, 0, 0, -45, color, 0.35, 99)
    elseif iconType == "misc" then
        box(s * 0.34, s * 0.34, -s * 0.22, -s * 0.22, 0, color, 0, 2)
        box(s * 0.34, s * 0.34, s * 0.22, -s * 0.22, 0, color, 0.35, 2)
        box(s * 0.34, s * 0.34, -s * 0.22, s * 0.22, 0, color, 0.35, 2)
        box(s * 0.34, s * 0.34, s * 0.22, s * 0.22, 0, color, 0, 2)
    elseif iconType == "credits" then
        local d = box(s * 0.52, s * 0.52, 0, 0, 45, color, 1, 1.5)
        local st = addStroke(d, color, 1.4, 0)
        if regStroke then regStroke(st, colorKey or "AccentSoft") end
        box(3, 3, 0, 0, 0, color, 0, 99)
    elseif iconType == "settings" then
        ring(s * 0.58, 0, 0, 1.6)
        for i = 0, 3 do
            box(s * 0.16, s * 0.88, 0, 0, i * 45, color, 0.25, 2)
        end
        box(s * 0.28, s * 0.28, 0, 0, 0, T.Card, 0, 99, "Card")
    elseif iconType == "fps" then
        box(s * 0.22, 1.5, -s * 0.32, 0, 0, color, 0, 2)
        box(s * 0.42, 1.5, -s * 0.12, -s * 0.16, -68, color, 0, 2)
        box(s * 0.62, 1.5, s * 0.04, 0, 72, color, 0, 2)
        box(s * 0.38, 1.5, s * 0.18, s * 0.15, -62, color, 0, 2)
        box(s * 0.22, 1.5, s * 0.33, 0, 0, color, 0, 2)
    elseif iconType == "ping" then
        box(2.5, s * 0.24, -s * 0.28, s * 0.22, 0, color, 0, 2)
        box(2.5, s * 0.44, -s * 0.09, s * 0.12, 0, color, 0, 2)
        box(2.5, s * 0.62, s * 0.10, s * 0.03, 0, color, 0, 2)
        box(2.5, s * 0.80, s * 0.29, -s * 0.06, 0, color, 0, 2)
    elseif iconType == "exec" then
        box(s * 0.36, 1.6, -s * 0.16, -s * 0.12, 38, color, 0, 2)
        box(s * 0.36, 1.6, -s * 0.16, s * 0.12, -38, color, 0, 2)
        box(s * 0.34, 1.6, s * 0.22, s * 0.22, 0, color, 0, 2)
    elseif iconType == "game" then
        local body = box(s * 0.88, s * 0.52, 0, 0, 0, color, 1, 5)
        local st = addStroke(body, color, 1.4, 0)
        if regStroke then regStroke(st, colorKey or "AccentSoft") end
        box(s * 0.26, 1.5, -s * 0.20, 0, 0, color, 0, 2)
        box(1.5, s * 0.26, -s * 0.20, 0, 0, color, 0, 2)
        box(2.5, 2.5, s * 0.22, -s * 0.06, 0, color, 0, 99)
        box(2.5, 2.5, s * 0.14, s * 0.06, 0, color, 0, 99)
    elseif iconType == "players" then
        ring(s * 0.34, -s * 0.12, -s * 0.20, 1.3)
        local body = box(s * 0.52, s * 0.34, -s * 0.12, s * 0.20, 0, color, 1, 4)
        local st = addStroke(body, color, 1.3, 0)
        if regStroke then regStroke(st, colorKey or "AccentSoft") end
        ring(s * 0.24, s * 0.24, -s * 0.16, 1.1)
    elseif iconType == "clock" then
        ring(s * 0.82, 0, 0, 1.4)
        box(1.5, s * 0.28, 0, -s * 0.10, 0, color, 0, 2)
        box(s * 0.24, 1.5, s * 0.10, s * 0.04, 15, color, 0, 2)
    elseif iconType == "chevron_up" then
        box(s * 0.45, 1.8, -s * 0.15, 0, -40, color, 0, 2)
        box(s * 0.45, 1.8, s * 0.15, 0, 40, color, 0, 2)
    elseif iconType == "chevron_down" then
        box(s * 0.45, 1.8, -s * 0.15, 0, 40, color, 0, 2)
        box(s * 0.45, 1.8, s * 0.15, 0, -40, color, 0, 2)
    elseif iconType == "close" then
        box(s * 0.68, 1.8, 0, 0, 45, color, 0, 2)
        box(s * 0.68, 1.8, 0, 0, -45, color, 0, 2)
    elseif iconType == "sound" then
        box(s * 0.26, s * 0.34, -s * 0.22, 0, 0, color, 0, 1)
        box(s * 0.24, s * 0.56, -s * 0.06, 0, 0, color, 0, 2)
        box(1.5, s * 0.32, s * 0.16, 0, 0, color, 0, 2)
        box(1.5, s * 0.54, s * 0.30, 0, 0, color, 0.25, 2)
    elseif iconType == "mute" then
        box(s * 0.26, s * 0.34, -s * 0.22, 0, 0, color, 0.35, 1)
        box(s * 0.24, s * 0.56, -s * 0.06, 0, 0, color, 0.35, 2)
        box(s * 0.38, 1.6, s * 0.22, 0, 45, T.Danger, 0, 2, "Danger")
        box(s * 0.38, 1.6, s * 0.22, 0, -45, T.Danger, 0, 2, "Danger")
    end

    return wrap
end

--// Multi-Eye Builder (with Scale Punch & Shockwave Ripple)
local function buildMultiEye(parent, sizePx, withTomoe, initialType)
    local eye = Instance.new("Frame")
    eye.Name = "MultiEye"
    eye.Size = UDim2.fromOffset(sizePx, sizePx)
    eye.Position = UDim2.fromScale(0.5, 0.5)
    eye.AnchorPoint = Vector2.new(0.5, 0.5)
    eye.BackgroundColor3 = PALETTES.Rinnegan.EyeCore
    eye.BorderSizePixel = 0
    eye.ClipsDescendants = true
    eye.Parent = parent

    addCorner(eye, math.ceil(sizePx))
    local glow = addStroke(eye, PALETTES.Rinnegan.AccentSoft, math.max(1.2, sizePx * 0.025), 0.15)

    local eyeScale = Instance.new("UIScale")
    eyeScale.Scale = 1
    eyeScale.Parent = eye

    local grad = Instance.new("UIGradient")
    grad.Rotation = 45
    grad.Parent = eye

    local outerRim = Instance.new("Frame")
    outerRim.Size = UDim2.fromOffset(math.floor(sizePx * 0.94), math.floor(sizePx * 0.94))
    outerRim.Position = UDim2.fromScale(0.5, 0.5)
    outerRim.AnchorPoint = Vector2.new(0.5, 0.5)
    outerRim.BackgroundTransparency = 1
    outerRim.Parent = eye
    addCorner(outerRim, math.ceil(sizePx))
    addStroke(outerRim, Color3.fromHex("#0B0004"), math.max(1.2, sizePx * 0.045), 0.18)

    local function newLayer(name)
        local f = Instance.new("Frame")
        f.Name = name
        f.Size = UDim2.fromScale(1, 1)
        f.BackgroundTransparency = 1
        f.Visible = false
        f.Parent = eye
        return f
    end

    -- 1. RINNEGAN
    local rinLayer = newLayer("Rinnegan")
    for _, ratio in ipairs({ 0.80, 0.62, 0.44, 0.26 }) do
        local rSize = math.max(4, math.floor(sizePx * ratio))
        local ring = Instance.new("Frame")
        ring.Size = UDim2.fromOffset(rSize, rSize)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.Parent = rinLayer
        addCorner(ring, rSize)
        addStroke(ring, Color3.fromHex("#0D0718"), math.max(1.0, sizePx * 0.018), 0.08)
    end
    local rPupil = Instance.new("Frame")
    local rp = math.max(3, math.floor(sizePx * 0.11))
    rPupil.Size = UDim2.fromOffset(rp, rp)
    rPupil.Position = UDim2.fromScale(0.5, 0.5)
    rPupil.AnchorPoint = Vector2.new(0.5, 0.5)
    rPupil.BackgroundColor3 = Color3.fromHex("#090412")
    rPupil.BorderSizePixel = 0
    rPupil.Parent = rinLayer
    addCorner(rPupil, rp)
    if withTomoe then
        for _, cfg in ipairs({ { 0.22, -90 }, { 0.31, 90 } }) do
            local radius = sizePx * cfg[1]
            local ds = math.max(2, math.floor(sizePx * 0.055))
            for i = 1, 3 do
                local ang = math.rad(120 * (i - 1) + cfg[2])
                local dot = Instance.new("Frame")
                dot.Size = UDim2.fromOffset(ds, ds)
                dot.AnchorPoint = Vector2.new(0.5, 0.5)
                dot.Position = UDim2.new(0.5, math.cos(ang) * radius, 0.5, math.sin(ang) * radius)
                dot.BackgroundColor3 = Color3.fromHex("#090412")
                dot.BorderSizePixel = 0
                dot.Parent = rinLayer
                addCorner(dot, ds)
            end
        end
    end

    -- 2. ITACHI MANGEKYŌ SHARINGAN
    local itachiLayer = newLayer("Itachi MS")
    local itCenter = Instance.new("Frame")
    local ic = math.max(4, math.floor(sizePx * 0.66))
    itCenter.Size = UDim2.fromOffset(ic, ic)
    itCenter.Position = UDim2.fromScale(0.5, 0.5)
    itCenter.AnchorPoint = Vector2.new(0.5, 0.5)
    itCenter.BackgroundColor3 = Color3.fromHex("#080002")
    itCenter.BorderSizePixel = 0
    itCenter.Parent = itachiLayer
    addCorner(itCenter, ic)

    for i = 0, 2 do
        local ang = math.rad(i * 120 - 30)
        local cutSize = math.max(4, math.floor(sizePx * 0.44))
        local cut = Instance.new("Frame")
        cut.Size = UDim2.fromOffset(cutSize, cutSize)
        cut.AnchorPoint = Vector2.new(0.5, 0.5)
        cut.Position = UDim2.new(0.5, math.cos(ang) * (sizePx * 0.25), 0.5, math.sin(ang) * (sizePx * 0.25))
        cut.BackgroundColor3 = Color3.fromHex("#C8102E")
        cut.BorderSizePixel = 0
        cut.Parent = itachiLayer
        addCorner(cut, cutSize)
    end
    local itPupil = Instance.new("Frame")
    local ip = math.max(3, math.floor(sizePx * 0.14))
    itPupil.Size = UDim2.fromOffset(ip, ip)
    itPupil.Position = UDim2.fromScale(0.5, 0.5)
    itPupil.AnchorPoint = Vector2.new(0.5, 0.5)
    itPupil.BackgroundColor3 = Color3.fromHex("#FF1E2D")
    itPupil.BorderSizePixel = 0
    itPupil.Parent = itachiLayer
    addCorner(itPupil, ip)

    -- 3. 3-TOMOE SHARINGAN
    local tomoeLayer = newLayer("3-Tomoe")
    local tRing = Instance.new("Frame")
    local trSize = math.floor(sizePx * 0.62)
    tRing.Size = UDim2.fromOffset(trSize, trSize)
    tRing.Position = UDim2.fromScale(0.5, 0.5)
    tRing.AnchorPoint = Vector2.new(0.5, 0.5)
    tRing.BackgroundTransparency = 1
    tRing.Parent = tomoeLayer
    addCorner(tRing, trSize)
    addStroke(tRing, Color3.fromHex("#090002"), math.max(1.2, sizePx * 0.032), 0)

    local tPupil = Instance.new("Frame")
    local tp = math.max(3, math.floor(sizePx * 0.16))
    tPupil.Size = UDim2.fromOffset(tp, tp)
    tPupil.Position = UDim2.fromScale(0.5, 0.5)
    tPupil.AnchorPoint = Vector2.new(0.5, 0.5)
    tPupil.BackgroundColor3 = Color3.fromHex("#090002")
    tPupil.BorderSizePixel = 0
    tPupil.Parent = tomoeLayer
    addCorner(tPupil, tp)

    for i = 0, 2 do
        local ang = math.rad(i * 120 - 90)
        local ds = math.max(4, math.floor(sizePx * 0.15))
        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(ds, ds)
        dot.AnchorPoint = Vector2.new(0.5, 0.5)
        dot.Position = UDim2.new(0.5, math.cos(ang) * (sizePx * 0.31), 0.5, math.sin(ang) * (sizePx * 0.31))
        dot.BackgroundColor3 = Color3.fromHex("#090002")
        dot.BorderSizePixel = 0
        dot.Parent = tomoeLayer
        addCorner(dot, ds)
    end

    -- 4. SASUKE EMS
    local sasukeLayer = newLayer("Sasuke EMS")
    local sBg = Instance.new("Frame")
    sBg.Size = UDim2.fromOffset(math.floor(sizePx * 0.72), math.floor(sizePx * 0.72))
    sBg.Position = UDim2.fromScale(0.5, 0.5)
    sBg.AnchorPoint = Vector2.new(0.5, 0.5)
    sBg.BackgroundColor3 = Color3.fromHex("#090002")
    sBg.BorderSizePixel = 0
    sBg.Parent = sasukeLayer
    addCorner(sBg, math.ceil(sizePx))

    for i = 0, 2 do
        local bar = Instance.new("Frame")
        bar.Size = UDim2.fromOffset(math.floor(sizePx * 0.24), math.floor(sizePx * 0.68))
        bar.Position = UDim2.fromScale(0.5, 0.5)
        bar.AnchorPoint = Vector2.new(0.5, 0.5)
        bar.Rotation = i * 60
        bar.BackgroundTransparency = 1
        bar.Parent = sasukeLayer
        addCorner(bar, math.ceil(sizePx * 0.2))
        addStroke(bar, Color3.fromHex("#FF1E2D"), math.max(1.3, sizePx * 0.045), 0)
    end
    local sDot = Instance.new("Frame")
    local sd = math.max(3, math.floor(sizePx * 0.14))
    sDot.Size = UDim2.fromOffset(sd, sd)
    sDot.Position = UDim2.fromScale(0.5, 0.5)
    sDot.AnchorPoint = Vector2.new(0.5, 0.5)
    sDot.BackgroundColor3 = Color3.fromHex("#090002")
    sDot.BorderSizePixel = 0
    sDot.Parent = sasukeLayer
    addCorner(sDot, sd)

    -- 5. MADARA EMS
    local madaraLayer = newLayer("Madara EMS")
    for i = 0, 2 do
        local ang = math.rad(i * 120 - 90)
        local rSize = math.floor(sizePx * 0.42)
        local mr = Instance.new("Frame")
        mr.Size = UDim2.fromOffset(rSize, rSize)
        mr.AnchorPoint = Vector2.new(0.5, 0.5)
        mr.Position = UDim2.new(0.5, math.cos(ang) * (sizePx * 0.16), 0.5, math.sin(ang) * (sizePx * 0.16))
        mr.BackgroundTransparency = 1
        mr.Parent = madaraLayer
        addCorner(mr, rSize)
        addStroke(mr, Color3.fromHex("#090002"), math.max(1.5, sizePx * 0.055), 0)
    end
    local mDot = Instance.new("Frame")
    local md = math.max(3, math.floor(sizePx * 0.16))
    mDot.Size = UDim2.fromOffset(md, md)
    mDot.Position = UDim2.fromScale(0.5, 0.5)
    mDot.AnchorPoint = Vector2.new(0.5, 0.5)
    mDot.BackgroundColor3 = Color3.fromHex("#FF1E2D")
    mDot.BorderSizePixel = 0
    mDot.Parent = madaraLayer
    addCorner(mDot, md)
    addStroke(mDot, Color3.fromHex("#090002"), math.max(1, sizePx * 0.03), 0)

    local shine = Instance.new("Frame")
    local sh = math.max(2, math.floor(sizePx * 0.16))
    shine.Size = UDim2.fromOffset(sh, math.max(2, math.floor(sizePx * 0.10)))
    shine.Position = UDim2.new(0.28, 0, 0.24, 0)
    shine.Rotation = -30
    shine.BackgroundColor3 = Color3.fromHex("#FFFFFF")
    shine.BackgroundTransparency = 0.68
    shine.BorderSizePixel = 0
    shine.ZIndex = 5
    shine.Parent = eye
    addCorner(shine, sh)

    local layers = {
        ["Rinnegan"]   = rinLayer,
        ["Itachi MS"]  = itachiLayer,
        ["3-Tomoe"]    = tomoeLayer,
        ["Sasuke EMS"] = sasukeLayer,
        ["Madara EMS"] = madaraLayer,
    }

    local function playRipple(ringColor)
        -- Scale punch
        eyeScale.Scale = 1.0
        local punch = TweenService:Create(eyeScale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1.18 })
        punch:Play()
        punch.Completed:Connect(function()
            TweenService:Create(eyeScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.0 }):Play()
        end)

        -- Expanding shockwave ring
        local ripple = Instance.new("Frame")
        ripple.Size = UDim2.fromOffset(sizePx, sizePx)
        ripple.Position = UDim2.fromScale(0.5, 0.5)
        ripple.AnchorPoint = Vector2.new(0.5, 0.5)
        ripple.BackgroundTransparency = 1
        ripple.ZIndex = eye.ZIndex + 2
        ripple.Parent = parent
        addCorner(ripple, 999)
        local rStroke = addStroke(ripple, ringColor or glow.Color, 2.2, 0.05)

        local expandSize = math.floor(sizePx * 1.95)
        TweenService:Create(ripple, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(expandSize, expandSize),
        }):Play()
        TweenService:Create(rStroke, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Transparency = 1,
            Thickness = 0.6,
        }):Play()
        task.delay(0.46, function()
            if ripple and ripple.Parent then ripple:Destroy() end
        end)
    end

    local function setType(eyeType, withRipple)
        local isRin = (eyeType == "Rinnegan")
        for name, lyr in pairs(layers) do lyr.Visible = (name == eyeType) end
        if isRin then
            eye.BackgroundColor3 = PALETTES.Rinnegan.EyeCore
            glow.Color = PALETTES.Rinnegan.AccentSoft
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, PALETTES.Rinnegan.EyeLight),
                ColorSequenceKeypoint.new(0.55, PALETTES.Rinnegan.EyeCore),
                ColorSequenceKeypoint.new(1, Color3.fromHex("#2B1145")),
            })
        else
            eye.BackgroundColor3 = Color3.fromHex("#C8102E")
            glow.Color = Color3.fromHex("#FF4D4D")
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromHex("#FF2A3C")),
                ColorSequenceKeypoint.new(0.60, Color3.fromHex("#B91C1C")),
                ColorSequenceKeypoint.new(1, Color3.fromHex("#3B040A")),
            })
        end
        if withRipple then
            playRipple(glow.Color)
        end
    end

    setType(initialType or "Rinnegan", false)
    return { Frame = eye, Glow = glow, SetType = setType, Ripple = playRipple }
end

--// Intro Animation (with Sharingan Sound + Eye Cycle!)
function RinneganUI.PlayIntro(titleText, subtitleText, gameName)
    playSFX(RinneganUI.Sounds.IntroAwaken, 0.92, 0.9)

    local IntroGui = Instance.new("ScreenGui")
    IntroGui.Name = "DioneRinneganIntro"
    IntroGui.IgnoreGuiInset = true
    IntroGui.ResetOnSpawn = false
    IntroGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    IntroGui.Parent = GuiParent

    local Backdrop = Instance.new("Frame")
    Backdrop.Size = UDim2.fromScale(1, 1)
    Backdrop.BackgroundColor3 = PALETTES.Rinnegan.BgDark
    Backdrop.BackgroundTransparency = 1
    Backdrop.BorderSizePixel = 0
    Backdrop.Parent = IntroGui
    addCardGradient(Backdrop, Color3.fromHex("#160D2B"), Color3.fromHex("#040208"), 90)

    local Container = Instance.new("Frame")
    Container.Size = UDim2.fromOffset(340, 320)
    Container.Position = UDim2.fromScale(0.5, 0.48)
    Container.AnchorPoint = Vector2.new(0.5, 0.5)
    Container.BackgroundTransparency = 1
    Container.Parent = Backdrop

    local EyeHolder = Instance.new("Frame")
    EyeHolder.Size = UDim2.fromOffset(152, 152)
    EyeHolder.Position = UDim2.fromScale(0.5, 0.34)
    EyeHolder.AnchorPoint = Vector2.new(0.5, 0.5)
    EyeHolder.BackgroundTransparency = 1
    EyeHolder.Parent = Container

    local eyeObj = buildMultiEye(EyeHolder, 138, true, "Rinnegan")

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 32)
    Title.Position = UDim2.fromScale(0.5, 0.70)
    Title.AnchorPoint = Vector2.new(0.5, 0.5)
    Title.BackgroundTransparency = 1
    Title.Font = Enum.Font.GothamBold
    Title.Text = titleText or "DIONEE HUB"
    Title.TextColor3 = PALETTES.Rinnegan.Text
    Title.TextSize = 27
    Title.TextTransparency = 1
    Title.Parent = Container

    local SubTitle = Instance.new("TextLabel")
    SubTitle.Size = UDim2.new(1, 0, 0, 20)
    SubTitle.Position = UDim2.fromScale(0.5, 0.79)
    SubTitle.AnchorPoint = Vector2.new(0.5, 0.5)
    SubTitle.BackgroundTransparency = 1
    SubTitle.Font = Enum.Font.GothamMedium
    SubTitle.Text = subtitleText or "Loading Rinnegan UI..."
    SubTitle.TextColor3 = PALETTES.Rinnegan.EyeLight
    SubTitle.TextSize = 13.5
    SubTitle.TextTransparency = 1
    SubTitle.Parent = Container

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.fromOffset(240, 5)
    BarBg.Position = UDim2.fromScale(0.5, 0.89)
    BarBg.AnchorPoint = Vector2.new(0.5, 0.5)
    BarBg.BackgroundColor3 = Color3.fromHex("#1F1536")
    BarBg.BorderSizePixel = 0
    BarBg.Parent = Container
    addCorner(BarBg, 99)

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.fromScale(0, 1)
    BarFill.BackgroundColor3 = PALETTES.Rinnegan.Accent
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg
    addCorner(BarFill, 99)

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, 0, 0, 18)
    Status.Position = UDim2.fromScale(0.5, 0.96)
    Status.AnchorPoint = Vector2.new(0.5, 0.5)
    Status.BackgroundTransparency = 1
    Status.Font = Enum.Font.Gotham
    Status.Text = "Awakening... 0%"
    Status.TextColor3 = PALETTES.Rinnegan.SubText
    Status.TextSize = 11.5
    Status.Parent = Container

    TweenService:Create(Backdrop, TweenInfo.new(0.28), { BackgroundTransparency = 0.05 }):Play()
    TweenService:Create(Title, TweenInfo.new(0.32), { TextTransparency = 0 }):Play()
    TweenService:Create(SubTitle, TweenInfo.new(0.38), { TextTransparency = 0 }):Play()

    local spinning = true
    local spinConn = RunService.RenderStepped:Connect(function(dt)
        if spinning then eyeObj.Frame.Rotation = (eyeObj.Frame.Rotation + 72 * dt) % 360 end
    end)

    for _, step in ipairs({
        { eye = "3-Tomoe",    pct = 0.25, pitch = 1.05, msg = "Scanning: " .. (gameName or "Game"), wait = 0.28 },
        { eye = "Itachi MS",  pct = 0.55, pitch = 1.15, msg = "Awakening Mangekyō... 55%", wait = 0.28 },
        { eye = "Sasuke EMS", pct = 0.80, pitch = 1.25, msg = "Loading Multi-Eye UI... 80%", wait = 0.26 },
        { eye = "Rinnegan",   pct = 1.00, pitch = 0.95, msg = "Complete Awakening", wait = 0.28 },
    }) do
        eyeObj.SetType(step.eye, true)
        playSFX(RinneganUI.Sounds.SharinganSFX, step.pitch, 0.65)
        Status.Text = step.msg
        TweenService:Create(BarFill, TweenInfo.new(step.wait), { Size = UDim2.fromScale(step.pct, 1) }):Play()
        task.wait(step.wait)
    end

    spinning = false
    spinConn:Disconnect()
    TweenService:Create(Backdrop, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
    task.wait(0.32)
    IntroGui:Destroy()
end

--// Create Main Window
function RinneganUI:CreateWindow(opts)
    opts = opts or {}
    local gameInfo = detectGameInfo()
    local executorName = detectExecutor()
    local avatarImg = getAvatarImage()
    local hubTitle = opts.Title or "Dionee Hub"
    local hubSub = opts.Subtitle or gameInfo.Name

    if opts.Intro ~= false then
        RinneganUI.PlayIntro(hubTitle:upper(), opts.IntroSubtitle or "Loading script made by Dionee Rinnegan", gameInfo.Name)
    end

    local win = setmetatable({
        Running = true,
        Muted = RinneganUI.Muted,
        EyeIndex = 1,
        EyeType = "Rinnegan",
        RinneganMode = true,
        GameInfo = gameInfo,
        Executor = executorName,
        Pages = {},
        TabButtons = {},
        CurrentTab = "",
        OnUnload = opts.OnUnload,
        _conns = {},
        _eyes = {},
        _tabOrder = 0,
        _themeBg = {},
        _themeStroke = {},
        _themeText = {},
        _themeGrad = {},
        _themeHooks = {},
    }, RinneganUI)

    local function regBg(obj, key) table.insert(win._themeBg, { obj = obj, key = key }) end
    local function regStroke(obj, key) table.insert(win._themeStroke, { obj = obj, key = key }) end
    local function regText(obj, key) table.insert(win._themeText, { obj = obj, key = key }) end
    local function regGrad(obj, topKey, botKey) table.insert(win._themeGrad, { obj = obj, topKey = topKey, botKey = botKey }) end
    local function regHook(fn) table.insert(win._themeHooks, fn) end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DioneRinneganHub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = GuiParent
    win.ScreenGui = ScreenGui

    local function getAutoScale()
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        if vp.X < 720 or vp.Y < 450 then return 0.78 elseif vp.X < 940 then return 0.90 end
        return 1.0
    end

    --// Toast Notifications (slide-in)
    local ToastHolder = Instance.new("Frame")
    ToastHolder.Size = UDim2.fromOffset(250, 190)
    ToastHolder.Position = UDim2.new(1, -18, 1, -18)
    ToastHolder.AnchorPoint = Vector2.new(1, 1)
    ToastHolder.BackgroundTransparency = 1
    ToastHolder.ZIndex = 30
    ToastHolder.Parent = ScreenGui

    local ToastLayout = Instance.new("UIListLayout")
    ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    ToastLayout.Padding = UDim.new(0, 8)
    ToastLayout.Parent = ToastHolder

    function win:Notify(title, msg, duration)
        local toast = Instance.new("Frame")
        toast.Size = UDim2.new(1, 0, 0, 52)
        toast.BackgroundColor3 = T.DockBg
        toast.BackgroundTransparency = 0.06
        toast.BorderSizePixel = 0
        toast.Parent = ToastHolder
        addCorner(toast, 10)
        addStroke(toast, T.BorderGlow, 1.2, 0.25)
        addCardGradient(toast, T.CardTop, T.DockBg, 90)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 3, 1, -16)
        bar.Position = UDim2.new(0, 8, 0, 8)
        bar.BackgroundColor3 = T.AccentSoft
        bar.BorderSizePixel = 0
        bar.Parent = toast
        addCorner(bar, 99)

        local tTitle = Instance.new("TextLabel")
        tTitle.Size = UDim2.new(1, -24, 0, 18)
        tTitle.Position = UDim2.new(0, 18, 0, 8)
        tTitle.BackgroundTransparency = 1
        tTitle.Font = Enum.Font.GothamBold
        tTitle.Text = title or hubTitle
        tTitle.TextColor3 = T.Text
        tTitle.TextSize = 12.5
        tTitle.TextXAlignment = Enum.TextXAlignment.Left
        tTitle.Parent = toast

        local tMsg = Instance.new("TextLabel")
        tMsg.Size = UDim2.new(1, -24, 0, 16)
        tMsg.Position = UDim2.new(0, 18, 0, 27)
        tMsg.BackgroundTransparency = 1
        tMsg.Font = Enum.Font.Gotham
        tMsg.Text = tostring(msg or "")
        tMsg.TextColor3 = T.SubText
        tMsg.TextSize = 11
        tMsg.TextTruncate = Enum.TextTruncate.AtEnd
        tMsg.TextXAlignment = Enum.TextXAlignment.Left
        tMsg.Parent = toast

        task.delay(duration or 3, function()
            if toast and toast.Parent then
                TweenService:Create(toast, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
                TweenService:Create(tTitle, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
                TweenService:Create(tMsg, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
                TweenService:Create(bar, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
                task.wait(0.28)
                toast:Destroy()
            end
        end)
    end

    --// Floating Pill Dock
    local Dock = Instance.new("Frame")
    Dock.Size = UDim2.fromOffset(238, 44)
    Dock.Position = UDim2.new(0.5, 0, 0, 14)
    Dock.AnchorPoint = Vector2.new(0.5, 0)
    Dock.BackgroundColor3 = T.DockBg
    Dock.BackgroundTransparency = 0.08
    Dock.BorderSizePixel = 0
    Dock.Visible = false
    Dock.ZIndex = 20
    Dock.Parent = ScreenGui
    addCorner(Dock, 99)
    local DockGrad = addCardGradient(Dock, T.CardTop, T.DockBg, 90)
    local DockStroke = addStroke(Dock, T.Accent, 1.4, 0.25)
    regBg(Dock, "DockBg"); regStroke(DockStroke, "Accent"); regGrad(DockGrad, "CardTop", "DockBg")

    local dockEyeWrap = Instance.new("Frame")
    dockEyeWrap.Size = UDim2.fromOffset(28, 28)
    dockEyeWrap.Position = UDim2.new(0, 8, 0.5, 0)
    dockEyeWrap.AnchorPoint = Vector2.new(0, 0.5)
    dockEyeWrap.BackgroundTransparency = 1
    dockEyeWrap.Parent = Dock
    local dockEye = buildMultiEye(dockEyeWrap, 26, false, "Rinnegan")
    table.insert(win._eyes, { obj = dockEye, speed = 28 })

    local dockTitle = Instance.new("TextLabel")
    dockTitle.Size = UDim2.fromOffset(78, 18)
    dockTitle.Position = UDim2.new(0, 42, 0, 7)
    dockTitle.BackgroundTransparency = 1
    dockTitle.Font = Enum.Font.GothamBold
    dockTitle.Text = hubTitle
    dockTitle.TextColor3 = T.Text
    dockTitle.TextSize = 12
    dockTitle.TextXAlignment = Enum.TextXAlignment.Left
    dockTitle.Parent = Dock
    regText(dockTitle, "Text")

    local dockDot = Instance.new("Frame")
    dockDot.Size = UDim2.fromOffset(5, 5)
    dockDot.Position = UDim2.new(0, 43, 0, 28)
    dockDot.BackgroundColor3 = T.Online
    dockDot.BorderSizePixel = 0
    dockDot.Parent = Dock
    addCorner(dockDot, 99)

    local dockStatus = Instance.new("TextLabel")
    dockStatus.Size = UDim2.fromOffset(70, 12)
    dockStatus.Position = UDim2.new(0, 52, 0, 24)
    dockStatus.BackgroundTransparency = 1
    dockStatus.Font = Enum.Font.GothamMedium
    dockStatus.Text = "Active"
    dockStatus.TextColor3 = T.SubText
    dockStatus.TextSize = 9.5
    dockStatus.TextXAlignment = Enum.TextXAlignment.Left
    dockStatus.Parent = Dock
    regText(dockStatus, "SubText")

    function win:SetStatus(text, dotColor)
        dockStatus.Text = tostring(text or "Active")
        if dotColor then dockDot.BackgroundColor3 = dotColor end
    end

    local dockDiv = Instance.new("Frame")
    dockDiv.Size = UDim2.new(0, 1, 0, 22)
    dockDiv.Position = UDim2.new(0, 124, 0.5, 0)
    dockDiv.AnchorPoint = Vector2.new(0, 0.5)
    dockDiv.BackgroundColor3 = T.Border
    dockDiv.BorderSizePixel = 0
    dockDiv.Parent = Dock
    regBg(dockDiv, "Border")

    local function makeDockBtn(iconType, posX, cb)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(28, 28)
        b.Position = UDim2.new(0, posX, 0.5, 0)
        b.AnchorPoint = Vector2.new(0, 0.5)
        b.BackgroundColor3 = T.CardHover
        b.Text = ""
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.Parent = Dock
        addCorner(b, 99)
        local st = addStroke(b, T.Border, 1, 0.35)
        regBg(b, "CardHover"); regStroke(st, "Border")
        drawIcon(b, iconType, T.AccentSoft, 13, regBg, regStroke, "AccentSoft")
        b.MouseButton1Click:Connect(cb)
        return b
    end

    --// Main Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.fromOffset(660, 434)
    MainFrame.Position = UDim2.fromScale(0.5, 0.5)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.BackgroundColor3 = T.BgMain
    MainFrame.BackgroundTransparency = 0.06
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    addCorner(MainFrame, 16)
    local MainGrad = addCardGradient(MainFrame, T.CardTop, T.BgMain, 135)
    regBg(MainFrame, "BgMain"); regGrad(MainGrad, "CardTop", "BgMain")

    local MainScale = Instance.new("UIScale")
    MainScale.Scale = getAutoScale()
    MainScale.Parent = MainFrame
    local MainStroke = addStroke(MainFrame, T.BorderGlow, 1.5, 0.3)
    regStroke(MainStroke, "BorderGlow")

    if workspace.CurrentCamera then
        table.insert(win._conns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if MainFrame.Visible then
                MainScale.Scale = getAutoScale()
            end
        end))
    end

    -- Faded neon TopAccent bar
    local TopAccent = Instance.new("Frame")
    TopAccent.Size = UDim2.new(1, -90, 0, 2)
    TopAccent.Position = UDim2.new(0.5, 0, 0, 0)
    TopAccent.AnchorPoint = Vector2.new(0.5, 0)
    TopAccent.BackgroundColor3 = T.AccentSoft
    TopAccent.BorderSizePixel = 0
    TopAccent.ZIndex = 5
    TopAccent.Parent = MainFrame
    regBg(TopAccent, "AccentSoft")
    local TopAccentFade = Instance.new("UIGradient")
    TopAccentFade.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.25),
        NumberSequenceKeypoint.new(1, 1),
    })
    TopAccentFade.Parent = TopAccent

    -- Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, 178, 1, 0)
    Sidebar.BackgroundColor3 = T.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.ZIndex = 2
    Sidebar.Parent = MainFrame
    local SideGrad = addCardGradient(Sidebar, T.CardTop, T.Sidebar, 180)
    regBg(Sidebar, "Sidebar"); regGrad(SideGrad, "CardTop", "Sidebar")

    local SidebarLine = Instance.new("Frame")
    SidebarLine.Size = UDim2.new(0, 1, 1, 0)
    SidebarLine.Position = UDim2.new(1, -1, 0, 0)
    SidebarLine.BackgroundColor3 = T.Border
    SidebarLine.BorderSizePixel = 0
    SidebarLine.Parent = Sidebar
    regBg(SidebarLine, "Border")

    local BrandArea = Instance.new("Frame")
    BrandArea.Size = UDim2.new(1, 0, 0, 70)
    BrandArea.BackgroundTransparency = 1
    BrandArea.Parent = Sidebar

    local BrandEyeWrap = Instance.new("Frame")
    BrandEyeWrap.Size = UDim2.fromOffset(40, 40)
    BrandEyeWrap.Position = UDim2.new(0, 14, 0.5, 0)
    BrandEyeWrap.AnchorPoint = Vector2.new(0, 0.5)
    BrandEyeWrap.BackgroundTransparency = 1
    BrandEyeWrap.Parent = BrandArea
    local brandEye = buildMultiEye(BrandEyeWrap, 36, false, "Rinnegan")
    table.insert(win._eyes, { obj = brandEye, speed = 20 })

    local BrandTitle = Instance.new("TextLabel")
    BrandTitle.Size = UDim2.new(1, -64, 0, 20)
    BrandTitle.Position = UDim2.new(0, 60, 0, 18)
    BrandTitle.BackgroundTransparency = 1
    BrandTitle.Font = Enum.Font.GothamBold
    BrandTitle.Text = hubTitle
    BrandTitle.TextColor3 = T.Text
    BrandTitle.TextSize = 15
    BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
    BrandTitle.Parent = BrandArea
    regText(BrandTitle, "Text")

    local BrandSub = Instance.new("TextLabel")
    BrandSub.Size = UDim2.new(1, -64, 0, 14)
    BrandSub.Position = UDim2.new(0, 60, 0, 38)
    BrandSub.BackgroundTransparency = 1
    BrandSub.Font = Enum.Font.Gotham
    BrandSub.Text = hubSub
    BrandSub.TextColor3 = T.SubText
    BrandSub.TextSize = 10
    BrandSub.TextTruncate = Enum.TextTruncate.AtEnd
    BrandSub.TextXAlignment = Enum.TextXAlignment.Left
    BrandSub.Parent = BrandArea
    regText(BrandSub, "SubText")

    local TabList = Instance.new("Frame")
    TabList.Size = UDim2.new(1, -24, 1, -184)
    TabList.Position = UDim2.new(0, 12, 0, 76)
    TabList.BackgroundTransparency = 1
    TabList.Parent = Sidebar

    local TabLayout = Instance.new("UIListLayout")
    TabLayout.Padding = UDim.new(0, 5)
    TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabLayout.Parent = TabList

    local SideAvatarWrap = Instance.new("Frame")
    SideAvatarWrap.Size = UDim2.fromOffset(58, 58)
    SideAvatarWrap.Position = UDim2.new(0.5, 0, 1, -76)
    SideAvatarWrap.AnchorPoint = Vector2.new(0.5, 0.5)
    SideAvatarWrap.BackgroundColor3 = T.Card
    SideAvatarWrap.BorderSizePixel = 0
    SideAvatarWrap.Parent = Sidebar
    addCorner(SideAvatarWrap, 99)
    local AvatarStroke = addStroke(SideAvatarWrap, T.BorderGlow, 1.8, 0.25)
    regBg(SideAvatarWrap, "Card"); regStroke(AvatarStroke, "BorderGlow")

    local SideAvatarImg = Instance.new("ImageLabel")
    SideAvatarImg.Size = UDim2.new(1, -4, 1, -4)
    SideAvatarImg.Position = UDim2.fromScale(0.5, 0.5)
    SideAvatarImg.AnchorPoint = Vector2.new(0.5, 0.5)
    SideAvatarImg.BackgroundTransparency = 1
    SideAvatarImg.Image = avatarImg
    SideAvatarImg.Parent = SideAvatarWrap
    addCorner(SideAvatarImg, 99)

    local HintRow = Instance.new("Frame")
    HintRow.Size = UDim2.new(1, -24, 0, 26)
    HintRow.Position = UDim2.new(0, 12, 1, -34)
    HintRow.BackgroundTransparency = 1
    HintRow.Parent = Sidebar

    local KeyCap = Instance.new("Frame")
    KeyCap.Size = UDim2.fromOffset(42, 20)
    KeyCap.Position = UDim2.new(0, 0, 0.5, 0)
    KeyCap.AnchorPoint = Vector2.new(0, 0.5)
    KeyCap.BackgroundColor3 = T.Card
    KeyCap.BorderSizePixel = 0
    KeyCap.Parent = HintRow
    addCorner(KeyCap, 5)
    local KeyStroke = addStroke(KeyCap, T.Border, 1, 0.2)
    regBg(KeyCap, "Card"); regStroke(KeyStroke, "Border")

    local KeyCapLbl = Instance.new("TextLabel")
    KeyCapLbl.Size = UDim2.fromScale(1, 1)
    KeyCapLbl.BackgroundTransparency = 1
    KeyCapLbl.Font = Enum.Font.GothamBold
    KeyCapLbl.Text = "RCtrl"
    KeyCapLbl.TextColor3 = T.SubText
    KeyCapLbl.TextSize = 9.5
    KeyCapLbl.Parent = KeyCap
    regText(KeyCapLbl, "SubText")

    local HintText = Instance.new("TextLabel")
    HintText.Size = UDim2.new(1, -50, 1, 0)
    HintText.Position = UDim2.new(0, 48, 0, 0)
    HintText.BackgroundTransparency = 1
    HintText.Font = Enum.Font.Gotham
    HintText.Text = "or tap the pill"
    HintText.TextColor3 = T.Muted
    HintText.TextSize = 10.5
    HintText.TextXAlignment = Enum.TextXAlignment.Left
    HintText.Parent = HintRow
    regText(HintText, "Muted")

    -- TopBar
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, -178, 0, 52)
    TopBar.Position = UDim2.new(0, 178, 0, 0)
    TopBar.BackgroundTransparency = 1
    TopBar.ZIndex = 2
    TopBar.Parent = MainFrame
    makeDraggable(TopBar, MainFrame)
    makeDraggable(BrandArea, MainFrame)

    local PageTitle = Instance.new("TextLabel")
    PageTitle.Size = UDim2.new(1, -225, 1, 0)
    PageTitle.Position = UDim2.new(0, 22, 0, 0)
    PageTitle.BackgroundTransparency = 1
    PageTitle.Font = Enum.Font.GothamBold
    PageTitle.Text = "Home"
    PageTitle.TextColor3 = T.Text
    PageTitle.TextSize = 18
    PageTitle.TextXAlignment = Enum.TextXAlignment.Left
    PageTitle.Parent = TopBar
    regText(PageTitle, "Text")

    -- Close Button (two-tap confirm so mobile users don't accidentally unload)
    local closeArmed = false
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.fromOffset(26, 26)
    CloseBtn.Position = UDim2.new(1, -16, 0.5, 0)
    CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
    CloseBtn.BackgroundColor3 = T.Card
    CloseBtn.Text = ""
    CloseBtn.AutoButtonColor = false
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Parent = TopBar
    addCorner(CloseBtn, 99)
    local CloseStroke = addStroke(CloseBtn, T.Border, 1, 0.25)
    regBg(CloseBtn, "Card"); regStroke(CloseStroke, "Border")
    local closeIconWrap = drawIcon(CloseBtn, "close", T.SubText, 11, regBg, regStroke, "SubText")

    local MinBtn = Instance.new("TextButton")
    MinBtn.Size = UDim2.fromOffset(26, 26)
    MinBtn.Position = UDim2.new(1, -50, 0.5, 0)
    MinBtn.AnchorPoint = Vector2.new(1, 0.5)
    MinBtn.BackgroundColor3 = T.Card
    MinBtn.Text = ""
    MinBtn.AutoButtonColor = false
    MinBtn.BorderSizePixel = 0
    MinBtn.Parent = TopBar
    addCorner(MinBtn, 99)
    local MinStroke = addStroke(MinBtn, T.Border, 1, 0.25)
    regBg(MinBtn, "Card"); regStroke(MinStroke, "Border")
    drawIcon(MinBtn, "chevron_up", T.SubText, 12, regBg, regStroke, "SubText")

    -- SFX Mute Toggle Button
    local MuteBtn = Instance.new("TextButton")
    MuteBtn.Size = UDim2.fromOffset(26, 26)
    MuteBtn.Position = UDim2.new(1, -84, 0.5, 0)
    MuteBtn.AnchorPoint = Vector2.new(1, 0.5)
    MuteBtn.BackgroundColor3 = T.Card
    MuteBtn.Text = ""
    MuteBtn.AutoButtonColor = false
    MuteBtn.BorderSizePixel = 0
    MuteBtn.Parent = TopBar
    addCorner(MuteBtn, 99)
    local MuteStroke = addStroke(MuteBtn, T.Border, 1, 0.25)
    regBg(MuteBtn, "Card"); regStroke(MuteStroke, "Border")
    local muteIconHolder = Instance.new("Frame")
    muteIconHolder.Size = UDim2.fromScale(1, 1)
    muteIconHolder.BackgroundTransparency = 1
    muteIconHolder.Parent = MuteBtn

    local function refreshMuteIcon()
        muteIconHolder:ClearAllChildren()
        drawIcon(muteIconHolder, win.Muted and "mute" or "sound", win.Muted and T.Muted or T.AccentSoft, 13)
    end
    refreshMuteIcon()
    regHook(refreshMuteIcon)

    function win:SetMuted(state)
        win.Muted = state and true or false
        RinneganUI.Muted = win.Muted
        refreshMuteIcon()
        win:Notify(hubTitle, win.Muted and "SFX muted" or "SFX enabled", 1.5)
    end

    MuteBtn.MouseButton1Click:Connect(function()
        win:SetMuted(not win.Muted)
    end)

    local ModeSwitch = Instance.new("TextButton")
    ModeSwitch.Size = UDim2.fromOffset(38, 20)
    ModeSwitch.Position = UDim2.new(1, -120, 0.5, 0)
    ModeSwitch.AnchorPoint = Vector2.new(1, 0.5)
    ModeSwitch.BackgroundColor3 = T.Accent
    ModeSwitch.Text = ""
    ModeSwitch.AutoButtonColor = false
    ModeSwitch.BorderSizePixel = 0
    ModeSwitch.Parent = TopBar
    addCorner(ModeSwitch, 99)
    regBg(ModeSwitch, "Accent")

    local ModeKnob = Instance.new("Frame")
    ModeKnob.Size = UDim2.fromOffset(14, 14)
    ModeKnob.Position = UDim2.new(1, -17, 0.5, 0)
    ModeKnob.AnchorPoint = Vector2.new(0, 0.5)
    ModeKnob.BackgroundColor3 = Color3.fromHex("#FFFFFF")
    ModeKnob.BorderSizePixel = 0
    ModeKnob.Parent = ModeSwitch
    addCorner(ModeKnob, 99)

    local HeaderEyeWrap = Instance.new("Frame")
    HeaderEyeWrap.Size = UDim2.fromOffset(26, 26)
    HeaderEyeWrap.Position = UDim2.new(1, -166, 0.5, 0)
    HeaderEyeWrap.AnchorPoint = Vector2.new(1, 0.5)
    HeaderEyeWrap.BackgroundTransparency = 1
    HeaderEyeWrap.Parent = TopBar
    local headerEye = buildMultiEye(HeaderEyeWrap, 24, false, "Rinnegan")
    table.insert(win._eyes, { obj = headerEye, speed = 24 })

    local HeaderLine = Instance.new("Frame")
    HeaderLine.Size = UDim2.new(1, -214, 0, 1)
    HeaderLine.Position = UDim2.new(0, 196, 0, 50)
    HeaderLine.BackgroundColor3 = T.Border
    HeaderLine.BackgroundTransparency = 0.25
    HeaderLine.BorderSizePixel = 0
    HeaderLine.ZIndex = 2
    HeaderLine.Parent = MainFrame
    regBg(HeaderLine, "Border")

    local PagesHolder = Instance.new("Frame")
    PagesHolder.Size = UDim2.new(1, -206, 1, -68)
    PagesHolder.Position = UDim2.new(0, 192, 0, 58)
    PagesHolder.BackgroundTransparency = 1
    PagesHolder.ZIndex = 2
    PagesHolder.Parent = MainFrame

    -- Apply Eye Type & Theme (+ Sound + Ripple + Hooks)
    local EyeTitleLbl, EyeSubLbl, EyeBadgeLbl
    local function applyEyeType(eyeType, silent)
        win.EyeType = eyeType
        local isRin = (eyeType == "Rinnegan")
        win.RinneganMode = isRin
        local pal = isRin and PALETTES.Rinnegan or PALETTES.Sharingan
        for k, v in pairs(pal) do T[k] = v end

        for _, item in ipairs(win._themeBg) do
            if item.obj and item.obj.Parent then
                TweenService:Create(item.obj, TweenInfo.new(0.28), { BackgroundColor3 = pal[item.key] }):Play()
            end
        end
        for _, item in ipairs(win._themeStroke) do
            if item.obj and item.obj.Parent then
                TweenService:Create(item.obj, TweenInfo.new(0.28), { Color = pal[item.key] }):Play()
            end
        end
        for _, item in ipairs(win._themeText) do
            if item.obj and item.obj.Parent then
                TweenService:Create(item.obj, TweenInfo.new(0.28), { TextColor3 = pal[item.key] }):Play()
            end
        end
        for _, item in ipairs(win._themeGrad) do
            if item.obj and item.obj.Parent then
                item.obj.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, pal[item.topKey]),
                    ColorSequenceKeypoint.new(1, pal[item.botKey]),
                })
            end
        end
        for _, e in ipairs(win._eyes) do e.obj.SetType(eyeType, not silent) end
        for _, fn in ipairs(win._themeHooks) do pcall(fn, pal) end

        TweenService:Create(ModeKnob, TweenInfo.new(0.18), {
            Position = isRin and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
        }):Play()

        if EyeTitleLbl then EyeTitleLbl.Text = eyeType end
        if EyeSubLbl then EyeSubLbl.Text = isRin and "Complete Awakening" or "Crimson Dōjutsu" end
        if EyeBadgeLbl then
            EyeBadgeLbl.Text = tostring(win.EyeIndex) .. " / " .. tostring(#EYE_TYPES) .. "  •  TAP TO CYCLE"
        end
        if not silent then
            playSFX(RinneganUI.Sounds.SharinganSFX, isRin and 0.96 or 1.12, 0.75)
        end
    end

    function win:SetEyeType(eyeType)
        for i, name in ipairs(EYE_TYPES) do
            if name == eyeType then win.EyeIndex = i break end
        end
        applyEyeType(eyeType)
    end
    function win:CycleEyeType()
        win.EyeIndex = (win.EyeIndex % #EYE_TYPES) + 1
        applyEyeType(EYE_TYPES[win.EyeIndex])
        return EYE_TYPES[win.EyeIndex]
    end

    ModeSwitch.MouseButton1Click:Connect(function()
        if win.RinneganMode then
            win.EyeIndex = 2
            applyEyeType("Itachi MS")
        else
            win.EyeIndex = 1
            applyEyeType("Rinnegan")
        end
    end)

    function win:SelectTab(name)
        win.CurrentTab = name
        PageTitle.Text = name
        for k, page in pairs(win.Pages) do page.Visible = (k == name) end
        for k, data in pairs(win.TabButtons) do
            local active = (k == name)
            TweenService:Create(data.btn, TweenInfo.new(0.16), {
                BackgroundColor3 = active and T.ActiveTab or T.Sidebar,
                BackgroundTransparency = active and 0 or 1,
            }):Play()
            data.stroke.Transparency = active and 0.18 or 1
            data.label.TextColor3 = active and T.Text or T.SubText
            data.accent.Visible = active
        end
    end

    regHook(function()
        for k, data in pairs(win.TabButtons) do
            local active = (k == win.CurrentTab)
            data.btn.BackgroundColor3 = active and T.ActiveTab or T.Sidebar
            data.label.TextColor3 = active and T.Text or T.SubText
        end
    end)

    function win:Open(tabName)
        Dock.Visible = false
        MainFrame.Visible = true
        playSFX(RinneganUI.Sounds.SharinganSFX, 1.05, 0.75)
        if tabName and win.Pages[tabName] then win:SelectTab(tabName) end
        local target = getAutoScale()
        MainScale.Scale = target * 0.94
        TweenService:Create(MainScale, TweenInfo.new(0.2), { Scale = target }):Play()
    end

    function win:Minimize() MainFrame.Visible = false; Dock.Visible = true end

    function win:Destroy()
        win.Running = false
        for _, c in ipairs(win._conns) do if c and c.Disconnect then c:Disconnect() end end
        if win.OnUnload then pcall(win.OnUnload) end
        ScreenGui:Destroy()
    end

    makeDockBtn("home", 134, function() win:Open("Home") end)
    makeDockBtn("spark", 167, function()
        if win.Pages["Auto Answer"] then win:Open("Auto Answer") else win:Open() end
    end)
    makeDockBtn("settings", 200, function()
        if win.Pages["Settings"] then win:Open("Settings") else win:Open() end
    end)
    makeDraggable(Dock, Dock, function() win:Open() end)

    function win:AddSectionLabel(text)
        win._tabOrder += 1
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 0, 18)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.Text = text
        lbl.TextColor3 = T.AccentSoft
        lbl.TextSize = 9.5
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.LayoutOrder = win._tabOrder
        lbl.Parent = TabList
        regText(lbl, "AccentSoft")

        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingTop = UDim.new(0, 6)
        pad.Parent = lbl
    end

    function win:AddTab(name, iconType)
        win._tabOrder += 1
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 34)
        btn.BackgroundColor3 = T.Sidebar
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.BorderSizePixel = 0
        btn.LayoutOrder = win._tabOrder
        btn.Parent = TabList
        addCorner(btn, 9)

        local st = addStroke(btn, T.BorderGlow, 1, 1)
        regStroke(st, "BorderGlow")

        local leftBar = Instance.new("Frame")
        leftBar.Size = UDim2.new(0, 3, 0, 16)
        leftBar.Position = UDim2.new(0, 0, 0.5, 0)
        leftBar.AnchorPoint = Vector2.new(0, 0.5)
        leftBar.BackgroundColor3 = T.AccentSoft
        leftBar.BorderSizePixel = 0
        leftBar.Visible = false
        leftBar.Parent = btn
        addCorner(leftBar, 99)
        regBg(leftBar, "AccentSoft")

        local iconHolder = Instance.new("Frame")
        iconHolder.Size = UDim2.fromOffset(18, 18)
        iconHolder.Position = UDim2.new(0, 11, 0.5, 0)
        iconHolder.AnchorPoint = Vector2.new(0, 0.5)
        iconHolder.BackgroundTransparency = 1
        iconHolder.Parent = btn
        drawIcon(iconHolder, iconType or "misc", T.AccentSoft, 14, regBg, regStroke, "AccentSoft")

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -38, 1, 0)
        lbl.Position = UDim2.new(0, 35, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamSemibold
        lbl.Text = name
        lbl.TextColor3 = T.SubText
        lbl.TextSize = 12.5
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = btn

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.fromScale(1, 1)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 2
        page.ScrollBarImageColor3 = T.Accent
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false
        page.Parent = PagesHolder
        regHook(function() page.ScrollBarImageColor3 = T.Accent end)

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 10)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page

        win.Pages[name] = page
        win.TabButtons[name] = { btn = btn, label = lbl, stroke = st, accent = leftBar }
        btn.MouseButton1Click:Connect(function() win:SelectTab(name) end)

        local tab = { Page = page, _order = 0 }

        function tab:AddSpacer(height)
            tab._order += 1
            local sp = Instance.new("Frame")
            sp.Size = UDim2.new(1, -6, 0, height or 14)
            sp.BackgroundTransparency = 1
            sp.LayoutOrder = tab._order
            sp.Parent = page
            return sp
        end

        function tab:AddHeader(text)
            tab._order += 1
            local hl = Instance.new("TextLabel")
            hl.Size = UDim2.new(1, -6, 0, 14)
            hl.BackgroundTransparency = 1
            hl.Font = Enum.Font.GothamBold
            hl.Text = tostring(text)
            hl.TextColor3 = T.AccentSoft
            hl.TextSize = 10
            hl.TextXAlignment = Enum.TextXAlignment.Left
            hl.LayoutOrder = tab._order
            hl.Parent = page
            regText(hl, "AccentSoft")
            return hl
        end

        function tab:AddGrid(items)
            tab._order += 1
            local rows = math.ceil(#items / 2)
            local grid = Instance.new("Frame")
            grid.Size = UDim2.new(1, -6, 0, rows * 52 + math.max(0, rows - 1) * 8)
            grid.BackgroundTransparency = 1
            grid.LayoutOrder = tab._order
            grid.Parent = page

            local gl = Instance.new("UIGridLayout")
            gl.CellSize = UDim2.new(0.488, 0, 0, 52)
            gl.CellPadding = UDim2.new(0.024, 0, 0, 8)
            gl.SortOrder = Enum.SortOrder.LayoutOrder
            gl.Parent = grid

            local valueLabels = {}
            for i, info in ipairs(items) do
                local card = Instance.new("Frame")
                card.BackgroundColor3 = T.Card
                card.BorderSizePixel = 0
                card.LayoutOrder = i
                card.Parent = grid
                addCorner(card, 11)
                local cg = addCardGradient(card, T.CardTop, T.Card, 90)
                local cs = addStroke(card, T.Border, 1, 0.22)
                regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "Border")

                local iconCircle = Instance.new("Frame")
                iconCircle.Size = UDim2.fromOffset(30, 30)
                iconCircle.Position = UDim2.new(0, 11, 0.5, 0)
                iconCircle.AnchorPoint = Vector2.new(0, 0.5)
                iconCircle.BackgroundColor3 = T.ActiveTab
                iconCircle.BorderSizePixel = 0
                iconCircle.Parent = card
                addCorner(iconCircle, 99)
                local is = addStroke(iconCircle, T.Border, 1, 0.2)
                regBg(iconCircle, "ActiveTab"); regStroke(is, "Border")

                if info.eye then
                    buildMultiEye(iconCircle, 26, false, info.eye)
                else
                    drawIcon(iconCircle, info.icon or "credits", T.AccentSoft, 14, regBg, regStroke, "AccentSoft")
                end

                local l = Instance.new("TextLabel")
                l.Size = UDim2.new(1, -54, 0, 14)
                l.Position = UDim2.new(0, 49, 0, 9)
                l.BackgroundTransparency = 1
                l.Font = Enum.Font.Gotham
                l.Text = tostring(info.label or "")
                l.TextColor3 = T.SubText
                l.TextSize = 10
                l.TextXAlignment = Enum.TextXAlignment.Left
                l.Parent = card
                regText(l, "SubText")

                local v = Instance.new("TextLabel")
                v.Size = UDim2.new(1, -54, 0, 20)
                v.Position = UDim2.new(0, 49, 0, 23)
                v.BackgroundTransparency = 1
                v.Font = Enum.Font.GothamBold
                v.Text = tostring(info.value or "")
                v.TextColor3 = T.Text
                v.TextSize = 12.5
                v.TextTruncate = Enum.TextTruncate.AtEnd
                v.TextXAlignment = Enum.TextXAlignment.Left
                v.Parent = card
                regText(v, "Text")

                valueLabels[i] = v
            end
            return valueLabels
        end

        function tab:AddInfoCard(title, initialVal, eyeType)
            tab._order += 1
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 52)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            local cg = addCardGradient(card, T.CardTop, T.Card, 90)
            local cs = addStroke(card, T.BorderGlow, 1, 0.35)
            regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "BorderGlow")

            local textX = 15
            if eyeType then
                local ew = Instance.new("Frame")
                ew.Size = UDim2.fromOffset(30, 30)
                ew.Position = UDim2.new(0, 12, 0.5, 0)
                ew.AnchorPoint = Vector2.new(0, 0.5)
                ew.BackgroundTransparency = 1
                ew.Parent = card
                buildMultiEye(ew, 28, false, eyeType)
                textX = 52
            end

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -(textX + 14), 0, 15)
            tLabel.Position = UDim2.new(0, textX, 0, 9)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.AccentSoft
            tLabel.TextSize = 10
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card
            regText(tLabel, "AccentSoft")

            local vLabel = Instance.new("TextLabel")
            vLabel.Size = UDim2.new(1, -(textX + 14), 0, 20)
            vLabel.Position = UDim2.new(0, textX, 0, 25)
            vLabel.BackgroundTransparency = 1
            vLabel.Font = Enum.Font.GothamBold
            vLabel.Text = tostring(initialVal or "")
            vLabel.TextColor3 = T.Text
            vLabel.TextSize = 13
            vLabel.TextTruncate = Enum.TextTruncate.AtEnd
            vLabel.TextXAlignment = Enum.TextXAlignment.Left
            vLabel.Parent = card
            regText(vLabel, "Text")

            return {
                Card = card,
                Label = vLabel,
                Set = function(_, text) vLabel.Text = tostring(text) end,
            }
        end

        function tab:AddToggle(title, desc, defaultVal, callback)
            tab._order += 1
            local state = defaultVal or false
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 56)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            local cg = addCardGradient(card, T.CardTop, T.Card, 90)
            local cs = addStroke(card, T.Border, 1, 0.22)
            regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "Border")

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -74, 0, 18)
            tLabel.Position = UDim2.new(0, 15, 0, 10)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card
            regText(tLabel, "Text")

            local dLabel = Instance.new("TextLabel")
            dLabel.Size = UDim2.new(1, -74, 0, 16)
            dLabel.Position = UDim2.new(0, 15, 0, 29)
            dLabel.BackgroundTransparency = 1
            dLabel.Font = Enum.Font.Gotham
            dLabel.Text = desc or ""
            dLabel.TextColor3 = T.SubText
            dLabel.TextSize = 10.5
            dLabel.TextXAlignment = Enum.TextXAlignment.Left
            dLabel.Parent = card
            regText(dLabel, "SubText")

            local sw = Instance.new("TextButton")
            sw.Size = UDim2.fromOffset(42, 22)
            sw.Position = UDim2.new(1, -56, 0.5, 0)
            sw.AnchorPoint = Vector2.new(0, 0.5)
            sw.BackgroundColor3 = state and T.Accent or T.ActiveTab
            sw.Text = ""
            sw.AutoButtonColor = false
            sw.BorderSizePixel = 0
            sw.Parent = card
            addCorner(sw, 99)
            local swStroke = addStroke(sw, state and T.AccentSoft or T.Border, 1, state and 0.25 or 0.55)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.fromOffset(16, 16)
            knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            knob.AnchorPoint = Vector2.new(0, 0.5)
            knob.BackgroundColor3 = Color3.fromHex("#FFFFFF")
            knob.BorderSizePixel = 0
            knob.Parent = sw
            addCorner(knob, 99)

            local function syncVisual()
                TweenService:Create(sw, TweenInfo.new(0.18), {
                    BackgroundColor3 = state and T.Accent or T.ActiveTab,
                }):Play()
                TweenService:Create(swStroke, TweenInfo.new(0.18), {
                    Color = state and T.AccentSoft or T.Border,
                    Transparency = state and 0.25 or 0.55,
                }):Play()
            end
            regHook(syncVisual)

            local function setState(newVal, silent)
                state = newVal and true or false
                syncVisual()
                TweenService:Create(knob, TweenInfo.new(0.16), {
                    Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                }):Play()
                if not silent and callback then callback(state) end
            end

            sw.MouseButton1Click:Connect(function() setState(not state) end)
            return { Card = card, Set = function(_, v, silent) setState(v, silent) end, Get = function() return state end }
        end

        function tab:AddButton(title, desc, callback, style)
            tab._order += 1
            local topCol = (style == "danger") and Color3.fromHex("#301022") or T.CardTop
            local botCol = (style == "danger") and T.DangerBg or T.Card
            local strokeCol = (style == "danger") and T.Danger or ((style == "glow") and T.BorderGlow or T.Border)

            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -6, 0, 54)
            btn.BackgroundColor3 = botCol
            btn.Text = ""
            btn.AutoButtonColor = false
            btn.BorderSizePixel = 0
            btn.LayoutOrder = tab._order
            btn.Parent = page
            addCorner(btn, 11)
            local bg = addCardGradient(btn, topCol, botCol, 90)
            local st = addStroke(btn, strokeCol, 1, 0.22)
            local bScale = Instance.new("UIScale")
            bScale.Scale = 1
            bScale.Parent = btn

            if style ~= "danger" then
                regBg(btn, "Card"); regGrad(bg, "CardTop", "Card")
                regStroke(st, (style == "glow") and "BorderGlow" or "Border")
            end

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -28, 0, 18)
            tLabel.Position = UDim2.new(0, 15, 0, 9)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = btn
            regText(tLabel, "Text")

            local dLabel = Instance.new("TextLabel")
            dLabel.Size = UDim2.new(1, -28, 0, 16)
            dLabel.Position = UDim2.new(0, 15, 0, 28)
            dLabel.BackgroundTransparency = 1
            dLabel.Font = Enum.Font.Gotham
            dLabel.Text = desc or ""
            dLabel.TextColor3 = T.SubText
            dLabel.TextSize = 10.5
            dLabel.TextXAlignment = Enum.TextXAlignment.Left
            dLabel.Parent = btn
            regText(dLabel, "SubText")

            btn.MouseEnter:Connect(function() st.Transparency = 0.05 end)
            btn.MouseLeave:Connect(function() st.Transparency = 0.22 end)
            btn.MouseButton1Click:Connect(function()
                TweenService:Create(bScale, TweenInfo.new(0.08), { Scale = 0.975 }):Play()
                task.delay(0.09, function()
                    if bScale and bScale.Parent then
                        TweenService:Create(bScale, TweenInfo.new(0.14), { Scale = 1 }):Play()
                    end
                end)
                if callback then callback(tLabel, dLabel) end
            end)
            return btn, tLabel, dLabel
        end

        --// NEW: AddSlider(title, desc, min, max, default, step, callback)
        function tab:AddSlider(title, desc, minVal, maxVal, defaultVal, step, callback)
            tab._order += 1
            minVal = tonumber(minVal) or 0
            maxVal = tonumber(maxVal) or 100
            step = tonumber(step) or 1
            local value = math.clamp(tonumber(defaultVal) or minVal, minVal, maxVal)

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 66)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            local cg = addCardGradient(card, T.CardTop, T.Card, 90)
            local cs = addStroke(card, T.Border, 1, 0.22)
            regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "Border")

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -90, 0, 18)
            tLabel.Position = UDim2.new(0, 15, 0, 8)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card
            regText(tLabel, "Text")

            local valBadge = Instance.new("TextLabel")
            valBadge.Size = UDim2.fromOffset(58, 20)
            valBadge.Position = UDim2.new(1, -14, 0, 8)
            valBadge.AnchorPoint = Vector2.new(1, 0)
            valBadge.BackgroundColor3 = T.ActiveTab
            valBadge.Font = Enum.Font.GothamBold
            valBadge.Text = tostring(value)
            valBadge.TextColor3 = T.AccentSoft
            valBadge.TextSize = 11
            valBadge.BorderSizePixel = 0
            valBadge.Parent = card
            addCorner(valBadge, 6)
            regBg(valBadge, "ActiveTab"); regText(valBadge, "AccentSoft")

            local dLabel = Instance.new("TextLabel")
            dLabel.Size = UDim2.new(1, -90, 0, 14)
            dLabel.Position = UDim2.new(0, 15, 0, 26)
            dLabel.BackgroundTransparency = 1
            dLabel.Font = Enum.Font.Gotham
            dLabel.Text = desc or ""
            dLabel.TextColor3 = T.SubText
            dLabel.TextSize = 10
            dLabel.TextXAlignment = Enum.TextXAlignment.Left
            dLabel.Parent = card
            regText(dLabel, "SubText")

            local track = Instance.new("Frame")
            track.Size = UDim2.new(1, -30, 0, 6)
            track.Position = UDim2.new(0, 15, 1, -14)
            track.AnchorPoint = Vector2.new(0, 0.5)
            track.BackgroundColor3 = T.ActiveTab
            track.BorderSizePixel = 0
            track.Parent = card
            addCorner(track, 99)
            regBg(track, "ActiveTab")

            local fill = Instance.new("Frame")
            fill.Size = UDim2.fromScale((value - minVal) / math.max(0.0001, maxVal - minVal), 1)
            fill.BackgroundColor3 = T.Accent
            fill.BorderSizePixel = 0
            fill.Parent = track
            addCorner(fill, 99)
            regBg(fill, "Accent")

            local thumb = Instance.new("Frame")
            thumb.Size = UDim2.fromOffset(14, 14)
            thumb.Position = UDim2.fromScale((value - minVal) / math.max(0.0001, maxVal - minVal), 0.5)
            thumb.AnchorPoint = Vector2.new(0.5, 0.5)
            thumb.BackgroundColor3 = Color3.fromHex("#FFFFFF")
            thumb.BorderSizePixel = 0
            thumb.Parent = track
            addCorner(thumb, 99)
            local thStroke = addStroke(thumb, T.Accent, 2, 0)
            regStroke(thStroke, "Accent")

            local function formatVal(v)
                if step < 1 then
                    return string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", "")
                end
                return tostring(math.floor(v + 0.5))
            end

            local function setValue(newVal, silent)
                local snapped = math.floor((newVal - minVal) / step + 0.5) * step + minVal
                value = math.clamp(snapped, minVal, maxVal)
                local pct = (value - minVal) / math.max(0.0001, maxVal - minVal)
                fill.Size = UDim2.fromScale(pct, 1)
                thumb.Position = UDim2.fromScale(pct, 0.5)
                valBadge.Text = formatVal(value)
                if not silent and callback then callback(value) end
            end

            local sliding = false
            local function updateFromInput(input)
                local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
                setValue(minVal + pct * (maxVal - minVal))
            end

            local hit = Instance.new("TextButton")
            hit.Size = UDim2.new(1, 10, 0, 22)
            hit.Position = UDim2.fromScale(0.5, 0.5)
            hit.AnchorPoint = Vector2.new(0.5, 0.5)
            hit.BackgroundTransparency = 1
            hit.Text = ""
            hit.Parent = track

            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    updateFromInput(input)
                end
            end)
            table.insert(win._conns, UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                    updateFromInput(input)
                end
            end))
            table.insert(win._conns, UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end))

            return {
                Card = card,
                Set = function(_, v, silent) setValue(v, silent) end,
                Get = function() return value end,
            }
        end

        --// NEW: AddDropdown(title, options, default, multi, callback)
        function tab:AddDropdown(title, options, default, multi, callback)
            tab._order += 1
            options = options or {}
            local isOpen = false
            local selected = multi and {} or default
            if multi and type(default) == "table" then
                for _, v in ipairs(default) do selected[v] = true end
            end

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 52)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.ClipsDescendants = true
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            local cg = addCardGradient(card, T.CardTop, T.Card, 90)
            local cs = addStroke(card, T.Border, 1, 0.22)
            regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "Border")

            local header = Instance.new("TextButton")
            header.Size = UDim2.new(1, 0, 0, 52)
            header.BackgroundTransparency = 1
            header.Text = ""
            header.Parent = card

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -54, 0, 18)
            tLabel.Position = UDim2.new(0, 15, 0, 9)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = header
            regText(tLabel, "Text")

            local sLabel = Instance.new("TextLabel")
            sLabel.Size = UDim2.new(1, -54, 0, 16)
            sLabel.Position = UDim2.new(0, 15, 0, 27)
            sLabel.BackgroundTransparency = 1
            sLabel.Font = Enum.Font.Gotham
            sLabel.TextColor3 = T.AccentSoft
            sLabel.TextSize = 10.5
            sLabel.TextTruncate = Enum.TextTruncate.AtEnd
            sLabel.TextXAlignment = Enum.TextXAlignment.Left
            sLabel.Parent = header
            regText(sLabel, "AccentSoft")

            local arrowWrap = Instance.new("Frame")
            arrowWrap.Size = UDim2.fromOffset(18, 18)
            arrowWrap.Position = UDim2.new(1, -24, 0.5, 0)
            arrowWrap.AnchorPoint = Vector2.new(0.5, 0.5)
            arrowWrap.BackgroundTransparency = 1
            arrowWrap.Parent = header
            drawIcon(arrowWrap, "chevron_down", T.SubText, 12, regBg, regStroke, "SubText")

            local listHolder = Instance.new("ScrollingFrame")
            listHolder.Size = UDim2.new(1, -20, 0, 0)
            listHolder.Position = UDim2.new(0, 10, 0, 52)
            listHolder.BackgroundTransparency = 1
            listHolder.BorderSizePixel = 0
            listHolder.ScrollBarThickness = 2
            listHolder.ScrollBarImageColor3 = T.Accent
            listHolder.AutomaticCanvasSize = Enum.AutomaticSize.Y
            listHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
            listHolder.Parent = card
            regHook(function() listHolder.ScrollBarImageColor3 = T.Accent end)

            local lLayout = Instance.new("UIListLayout")
            lLayout.Padding = UDim.new(0, 4)
            lLayout.Parent = listHolder

            local function getSelectedText()
                if multi then
                    local out = {}
                    for _, opt in ipairs(options) do
                        if selected[opt] then table.insert(out, tostring(opt)) end
                    end
                    return #out > 0 and table.concat(out, ", ") or "None selected"
                end
                return selected ~= nil and tostring(selected) or "Select..."
            end
            sLabel.Text = getSelectedText()

            local optButtons = {}
            local function refreshOptColors()
                for opt, b in pairs(optButtons) do
                    local isSel = multi and selected[opt] or (selected == opt)
                    b.BackgroundColor3 = isSel and T.ActiveTab or T.BgDark
                    b.TextColor3 = isSel and T.AccentSoft or T.SubText
                end
            end
            regHook(refreshOptColors)

            local function rebuildOptions(newOpts)
                options = newOpts or options
                for _, child in ipairs(listHolder:GetChildren()) do
                    if child:IsA("TextButton") then child:Destroy() end
                end
                optButtons = {}
                for _, opt in ipairs(options) do
                    local b = Instance.new("TextButton")
                    b.Size = UDim2.new(1, -4, 0, 28)
                    b.BackgroundColor3 = T.BgDark
                    b.Font = Enum.Font.GothamMedium
                    b.Text = "  " .. tostring(opt)
                    b.TextColor3 = T.SubText
                    b.TextSize = 11.5
                    b.TextXAlignment = Enum.TextXAlignment.Left
                    b.AutoButtonColor = false
                    b.BorderSizePixel = 0
                    b.Parent = listHolder
                    addCorner(b, 7)
                    optButtons[opt] = b

                    b.MouseButton1Click:Connect(function()
                        if multi then
                            selected[opt] = not selected[opt]
                        else
                            selected = opt
                            isOpen = false
                            TweenService:Create(card, TweenInfo.new(0.18), { Size = UDim2.new(1, -6, 0, 52) }):Play()
                            TweenService:Create(listHolder, TweenInfo.new(0.18), { Size = UDim2.new(1, -20, 0, 0) }):Play()
                            arrowWrap.Rotation = 0
                        end
                        sLabel.Text = getSelectedText()
                        refreshOptColors()
                        if callback then callback(selected) end
                    end)
                end
                refreshOptColors()
                sLabel.Text = getSelectedText()
            end

            rebuildOptions(options)

            header.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                local maxH = math.min(#options * 32, 128)
                TweenService:Create(card, TweenInfo.new(0.2), {
                    Size = UDim2.new(1, -6, 0, isOpen and (60 + maxH) or 52),
                }):Play()
                TweenService:Create(listHolder, TweenInfo.new(0.2), {
                    Size = UDim2.new(1, -20, 0, isOpen and maxH or 0),
                }):Play()
                TweenService:Create(arrowWrap, TweenInfo.new(0.18), {
                    Rotation = isOpen and 180 or 0,
                }):Play()
            end)

            return {
                Card = card,
                Refresh = function(_, newOpts) rebuildOptions(newOpts) end,
                Set = function(_, val)
                    selected = val
                    sLabel.Text = getSelectedText()
                    refreshOptColors()
                end,
                Get = function() return selected end,
            }
        end

        --// NEW: AddInput(title, placeholder, numericOnly, callback)
        function tab:AddInput(title, placeholder, numericOnly, callback)
            tab._order += 1
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 56)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            local cg = addCardGradient(card, T.CardTop, T.Card, 90)
            local cs = addStroke(card, T.Border, 1, 0.22)
            regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "Border")

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(0.46, 0, 1, 0)
            tLabel.Position = UDim2.new(0, 15, 0, 0)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card
            regText(tLabel, "Text")

            local box = Instance.new("TextBox")
            box.Size = UDim2.new(0.50, -20, 0, 30)
            box.Position = UDim2.new(1, -14, 0.5, 0)
            box.AnchorPoint = Vector2.new(1, 0.5)
            box.BackgroundColor3 = T.BgDark
            box.PlaceholderText = placeholder or "Type here..."
            box.PlaceholderColor3 = T.Muted
            box.Text = ""
            box.Font = Enum.Font.Gotham
            box.TextColor3 = T.Text
            box.TextSize = 11.5
            box.ClearTextOnFocus = false
            box.BorderSizePixel = 0
            box.Parent = card
            addCorner(box, 8)
            local bs = addStroke(box, T.Border, 1, 0.2)
            regBg(box, "BgDark"); regStroke(bs, "Border"); regText(box, "Text")
            regHook(function() box.PlaceholderColor3 = T.Muted end)

            box.Focused:Connect(function()
                TweenService:Create(bs, TweenInfo.new(0.15), { Color = T.AccentSoft, Transparency = 0 }):Play()
            end)
            box.FocusLost:Connect(function(enterPressed)
                TweenService:Create(bs, TweenInfo.new(0.15), { Color = T.Border, Transparency = 0.2 }):Play()
                if numericOnly then
                    local cleaned = box.Text:gsub("[^%d%.%-]", "")
                    box.Text = cleaned
                end
                if callback then
                    callback(numericOnly and tonumber(box.Text) or box.Text, enterPressed)
                end
            end)

            return {
                Card = card,
                Box = box,
                Set = function(_, text) box.Text = tostring(text or "") end,
                Get = function() return numericOnly and tonumber(box.Text) or box.Text end,
            }
        end

        --// NEW: AddKeybind(title, defaultKey, callback)
        function tab:AddKeybind(title, defaultKey, callback)
            tab._order += 1
            local boundKey = typeof(defaultKey) == "EnumItem" and defaultKey or (defaultKey and Enum.KeyCode[tostring(defaultKey)]) or Enum.KeyCode.F
            local listening = false

            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 52)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            local cg = addCardGradient(card, T.CardTop, T.Card, 90)
            local cs = addStroke(card, T.Border, 1, 0.22)
            regBg(card, "Card"); regGrad(cg, "CardTop", "Card"); regStroke(cs, "Border")

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -110, 1, 0)
            tLabel.Position = UDim2.new(0, 15, 0, 0)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card
            regText(tLabel, "Text")

            local keyBtn = Instance.new("TextButton")
            keyBtn.Size = UDim2.fromOffset(78, 28)
            keyBtn.Position = UDim2.new(1, -14, 0.5, 0)
            keyBtn.AnchorPoint = Vector2.new(1, 0.5)
            keyBtn.BackgroundColor3 = T.ActiveTab
            keyBtn.Font = Enum.Font.GothamBold
            keyBtn.Text = boundKey and boundKey.Name or "None"
            keyBtn.TextColor3 = T.AccentSoft
            keyBtn.TextSize = 11
            keyBtn.AutoButtonColor = false
            keyBtn.BorderSizePixel = 0
            keyBtn.Parent = card
            addCorner(keyBtn, 8)
            local ks = addStroke(keyBtn, T.BorderGlow, 1, 0.35)
            regBg(keyBtn, "ActiveTab"); regText(keyBtn, "AccentSoft"); regStroke(ks, "BorderGlow")

            keyBtn.MouseButton1Click:Connect(function()
                listening = true
                keyBtn.Text = "..."
            end)

            table.insert(win._conns, UserInputService.InputBegan:Connect(function(input, gp)
                if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                    listening = false
                    if input.KeyCode ~= Enum.KeyCode.Escape then
                        boundKey = input.KeyCode
                    end
                    keyBtn.Text = boundKey and boundKey.Name or "None"
                    return
                end
                if not gp and boundKey and input.KeyCode == boundKey then
                    if callback then callback(boundKey) end
                end
            end))

            return {
                Card = card,
                Set = function(_, k)
                    boundKey = typeof(k) == "EnumItem" and k or Enum.KeyCode[tostring(k)]
                    keyBtn.Text = boundKey and boundKey.Name or "None"
                end,
                Get = function() return boundKey end,
            }
        end

        return tab
    end

    --// Built-in Home Tab (Hero + SYSTEM INFO Grid + Upgraded Eye Status Card)
    local HomeTab = win:AddTab("Home", "home")
    local HomePage = HomeTab.Page

    local HeroCard = Instance.new("Frame")
    HeroCard.Size = UDim2.new(1, -6, 0, 70)
    HeroCard.BackgroundColor3 = T.Card
    HeroCard.BorderSizePixel = 0
    HeroCard.ClipsDescendants = true
    HeroCard.LayoutOrder = 1
    HeroCard.Parent = HomePage
    addCorner(HeroCard, 12)
    local hg = addCardGradient(HeroCard, T.CardTop, T.Card, 15)
    local hs = addStroke(HeroCard, T.BorderGlow, 1, 0.42)
    regBg(HeroCard, "Card"); regGrad(hg, "CardTop", "Card"); regStroke(hs, "BorderGlow")

    local HeroAvatar = Instance.new("ImageLabel")
    HeroAvatar.Size = UDim2.fromOffset(44, 44)
    HeroAvatar.Position = UDim2.new(0, 14, 0.5, 0)
    HeroAvatar.AnchorPoint = Vector2.new(0, 0.5)
    HeroAvatar.BackgroundColor3 = T.BgDark
    HeroAvatar.Image = avatarImg
    HeroAvatar.Parent = HeroCard
    addCorner(HeroAvatar, 99)
    local has = addStroke(HeroAvatar, T.AccentSoft, 1.4, 0.35)
    regStroke(has, "AccentSoft")

    local WelcomeName = Instance.new("TextLabel")
    WelcomeName.Size = UDim2.new(1, -170, 0, 20)
    WelcomeName.Position = UDim2.new(0, 70, 0, 16)
    WelcomeName.BackgroundTransparency = 1
    WelcomeName.Font = Enum.Font.GothamBold
    WelcomeName.Text = "Hello, " .. LocalPlayer.DisplayName
    WelcomeName.TextColor3 = T.Text
    WelcomeName.TextSize = 15.5
    WelcomeName.TextTruncate = Enum.TextTruncate.AtEnd
    WelcomeName.TextXAlignment = Enum.TextXAlignment.Left
    WelcomeName.Parent = HeroCard
    regText(WelcomeName, "Text")

    local WelcomeSub = Instance.new("TextLabel")
    WelcomeSub.Size = UDim2.new(1, -170, 0, 16)
    WelcomeSub.Position = UDim2.new(0, 70, 0, 38)
    WelcomeSub.BackgroundTransparency = 1
    WelcomeSub.Font = Enum.Font.Gotham
    WelcomeSub.Text = "Welcome to " .. hubTitle .. " — Multi-Eye Edition."
    WelcomeSub.TextColor3 = T.SubText
    WelcomeSub.TextSize = 11.5
    WelcomeSub.TextXAlignment = Enum.TextXAlignment.Left
    WelcomeSub.Parent = HeroCard
    regText(WelcomeSub, "SubText")

    local HeroEyeWrap = Instance.new("Frame")
    HeroEyeWrap.Size = UDim2.fromOffset(96, 96)
    HeroEyeWrap.Position = UDim2.new(1, -46, 0.5, 0)
    HeroEyeWrap.AnchorPoint = Vector2.new(0.5, 0.5)
    HeroEyeWrap.BackgroundTransparency = 1
    HeroEyeWrap.Parent = HeroCard
    local heroEye = buildMultiEye(HeroEyeWrap, 90, false, "Rinnegan")
    heroEye.Frame.BackgroundTransparency = 0.55
    heroEye.Glow.Transparency = 0.55
    table.insert(win._eyes, { obj = heroEye, speed = -14 })

    --// SYSTEM INFO 2-Column Grid
    HomeTab._order = 1
    HomeTab:AddHeader("SYSTEM INFO")
    local statLabels = HomeTab:AddGrid({
        { icon = "fps",     label = "FPS",      value = "60" },
        { icon = "ping",    label = "Ping",     value = "-- ms" },
        { icon = "exec",    label = "Executor", value = executorName },
        { icon = "game",    label = "Game",     value = gameInfo.Name },
        { icon = "players", label = "Players",  value = #Players:GetPlayers() .. " / " .. Players.MaxPlayers },
        { icon = "clock",   label = "Session",  value = "0:00:00" },
    })
    local fpsVal, pingVal, playersVal, sessionVal = statLabels[1], statLabels[2], statLabels[5], statLabels[6]

    --// Upgraded Eye Status Card (Right-Anchored Eye + Pill Badge)
    HomeTab:AddHeader("EYE STATUS")
    HomeTab._order += 1
    local EyeCard = Instance.new("TextButton")
    EyeCard.Size = UDim2.new(1, -6, 0, 92)
    EyeCard.BackgroundColor3 = T.Card
    EyeCard.Text = ""
    EyeCard.AutoButtonColor = false
    EyeCard.BorderSizePixel = 0
    EyeCard.ClipsDescendants = true
    EyeCard.LayoutOrder = HomeTab._order
    EyeCard.Parent = HomePage
    addCorner(EyeCard, 12)
    local eg = addCardGradient(EyeCard, T.CardTop, T.Card, 90)
    local es = addStroke(EyeCard, T.BorderGlow, 1.2, 0.35)
    regBg(EyeCard, "Card"); regGrad(eg, "CardTop", "Card"); regStroke(es, "BorderGlow")

    local EyeBadge = Instance.new("Frame")
    EyeBadge.Size = UDim2.fromOffset(124, 18)
    EyeBadge.Position = UDim2.new(0, 16, 0, 14)
    EyeBadge.BackgroundColor3 = T.ActiveTab
    EyeBadge.BorderSizePixel = 0
    EyeBadge.Parent = EyeCard
    addCorner(EyeBadge, 99)
    local ebStroke = addStroke(EyeBadge, T.Border, 1, 0.3)
    regBg(EyeBadge, "ActiveTab"); regStroke(ebStroke, "Border")

    EyeBadgeLbl = Instance.new("TextLabel")
    EyeBadgeLbl.Size = UDim2.fromScale(1, 1)
    EyeBadgeLbl.BackgroundTransparency = 1
    EyeBadgeLbl.Font = Enum.Font.GothamBold
    EyeBadgeLbl.Text = "1 / " .. tostring(#EYE_TYPES) .. "  •  TAP TO CYCLE"
    EyeBadgeLbl.TextColor3 = T.AccentSoft
    EyeBadgeLbl.TextSize = 8.5
    EyeBadgeLbl.Parent = EyeBadge
    regText(EyeBadgeLbl, "AccentSoft")

    EyeTitleLbl = Instance.new("TextLabel")
    EyeTitleLbl.Size = UDim2.new(1, -170, 0, 22)
    EyeTitleLbl.Position = UDim2.new(0, 16, 0, 38)
    EyeTitleLbl.BackgroundTransparency = 1
    EyeTitleLbl.Font = Enum.Font.GothamBold
    EyeTitleLbl.Text = "Rinnegan"
    EyeTitleLbl.TextColor3 = T.Text
    EyeTitleLbl.TextSize = 16
    EyeTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
    EyeTitleLbl.Parent = EyeCard
    regText(EyeTitleLbl, "Text")

    EyeSubLbl = Instance.new("TextLabel")
    EyeSubLbl.Size = UDim2.new(1, -170, 0, 16)
    EyeSubLbl.Position = UDim2.new(0, 16, 0, 60)
    EyeSubLbl.BackgroundTransparency = 1
    EyeSubLbl.Font = Enum.Font.Gotham
    EyeSubLbl.Text = "Complete Awakening"
    EyeSubLbl.TextColor3 = T.SubText
    EyeSubLbl.TextSize = 11.5
    EyeSubLbl.TextXAlignment = Enum.TextXAlignment.Left
    EyeSubLbl.Parent = EyeCard
    regText(EyeSubLbl, "SubText")

    local EyeFrame = Instance.new("Frame")
    EyeFrame.Size = UDim2.fromOffset(124, 68)
    EyeFrame.Position = UDim2.new(1, -16, 0.5, 0)
    EyeFrame.AnchorPoint = Vector2.new(1, 0.5)
    EyeFrame.BackgroundColor3 = Color3.fromHex("#090412")
    EyeFrame.BorderSizePixel = 0
    EyeFrame.ClipsDescendants = true
    EyeFrame.Parent = EyeCard
    addCorner(EyeFrame, 34)
    local mainEyeGlow = addStroke(EyeFrame, T.AccentSoft, 1.8, 0.25)
    regStroke(mainEyeGlow, "AccentSoft")

    local centerEye = buildMultiEye(EyeFrame, 60, true, "Rinnegan")
    table.insert(win._eyes, { obj = centerEye, speed = 26 })

    EyeCard.MouseButton1Click:Connect(function()
        local newType = win:CycleEyeType()
        win:Notify(hubTitle, "Eye switched to: " .. newType, 1.8)
    end)

    -- Animations & Live Telemetry
    local startTime = os.clock()
    local frames = 0
    local pulseT = 0
    table.insert(win._conns, RunService.RenderStepped:Connect(function(dt)
        frames += 1
        pulseT += dt
        for _, e in ipairs(win._eyes) do
            e.obj.Frame.Rotation = (e.obj.Frame.Rotation + e.speed * dt) % 360
        end
        local glowAlpha = 0.24 + math.sin(pulseT * 2.1) * 0.12
        MainStroke.Transparency = glowAlpha
        DockStroke.Transparency = glowAlpha
        mainEyeGlow.Transparency = glowAlpha
    end))

    task.spawn(function()
        while win.Running do
            local fps = frames
            frames = 0
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            local elapsed = math.floor(os.clock() - startTime)
            fpsVal.Text = tostring(fps)
            pingVal.Text = tostring(ping) .. " ms"
            playersVal.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
            sessionVal.Text = string.format("%d:%02d:%02d", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), elapsed % 60)
            task.wait(1)
        end
    end)

    table.insert(win._conns, UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == Enum.KeyCode.RightControl then
            if MainFrame.Visible then win:Minimize() else win:Open() end
        end
    end))

    MinBtn.MouseButton1Click:Connect(function() win:Minimize() end)
    CloseBtn.MouseButton1Click:Connect(function()
        if not closeArmed then
            closeArmed = true
            CloseBtn.BackgroundColor3 = T.Danger
            CloseStroke.Color = T.Danger
            closeIconWrap.Visible = false
            CloseBtn.Text = "?"
            CloseBtn.TextColor3 = Color3.fromHex("#FFFFFF")
            CloseBtn.Font = Enum.Font.GothamBold
            CloseBtn.TextSize = 14
            win:Notify(hubTitle, "Tap X again to unload", 2.2)
            task.delay(2.5, function()
                if closeArmed and CloseBtn and CloseBtn.Parent then
                    closeArmed = false
                    CloseBtn.Text = ""
                    closeIconWrap.Visible = true
                    CloseBtn.BackgroundColor3 = T.Card
                    CloseStroke.Color = T.Border
                end
            end)
        else
            win:Destroy()
        end
    end)

    win:SelectTab("Home")
    playSFX(RinneganUI.Sounds.SharinganSFX, 1.0, 0.7)
    win:Notify(hubTitle, "Detected: " .. gameInfo.Name, 3.0)
    return win
end

return RinneganUI

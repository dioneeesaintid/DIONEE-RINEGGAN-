--// ============================================================
--// RINNEGAN UI LIBRARY — STANDALONE MODULE
--// Repo: dioneeesaintid/DIONEE-RINEGGAN-
--// File: rinnegan_ui.lua
--// ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local RinneganUI = {}
RinneganUI.__index = RinneganUI

--// Safe GUI Parent (Delta & mobile/PC executors)
local GuiParent = (pcall(function() return gethui() end) and gethui())
    or (pcall(function() return CoreGui.Name end) and CoreGui)
    or LocalPlayer:WaitForChild("PlayerGui")

--// Cleanup old instances
for _, name in ipairs({ "DioneRinneganIntro", "DioneRinneganHub", "DioneeRinegganGUI" }) do
    local old = GuiParent:FindFirstChild(name)
    if old then old:Destroy() end
end

--// Theme Palette (Obsidian Black + Glowing Rinnegan Violet)
local T = {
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
}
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

--// Vector Icon Builder
local function drawIcon(parent, iconType, color, sizePx)
    local s = sizePx or 16
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.fromOffset(s, s)
    wrap.Position = UDim2.fromScale(0.5, 0.5)
    wrap.AnchorPoint = Vector2.new(0.5, 0.5)
    wrap.BackgroundTransparency = 1
    wrap.Parent = parent

    local function box(w, h, x, y, rot, col, transp, rad)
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
        return f
    end

    local function ring(d, x, y, thick, col)
        local f = box(d, d, x, y, 0, color, 1, d)
        addStroke(f, col or color, thick or 1.4, 0)
        return f
    end

    if iconType == "home" then
        local base = box(s * 0.58, s * 0.44, 0, s * 0.16, 0, color, 1, 1.5)
        addStroke(base, color, 1.4, 0)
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
        addStroke(d, color, 1.4, 0)
        box(3, 3, 0, 0, 0, color, 0, 99)
    elseif iconType == "settings" then
        ring(s * 0.58, 0, 0, 1.6)
        for i = 0, 3 do
            box(s * 0.16, s * 0.88, 0, 0, i * 45, color, 0.25, 2)
        end
        box(s * 0.28, s * 0.28, 0, 0, 0, T.Card, 0, 99)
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
        addStroke(body, color, 1.4, 0)
        box(s * 0.26, 1.5, -s * 0.20, 0, 0, color, 0, 2)
        box(1.5, s * 0.26, -s * 0.20, 0, 0, color, 0, 2)
        box(2.5, 2.5, s * 0.22, -s * 0.06, 0, color, 0, 99)
        box(2.5, 2.5, s * 0.14, s * 0.06, 0, color, 0, 99)
    elseif iconType == "players" then
        ring(s * 0.34, -s * 0.12, -s * 0.20, 1.3)
        local body = box(s * 0.52, s * 0.34, -s * 0.12, s * 0.20, 0, color, 1, 4)
        addStroke(body, color, 1.3, 0)
        ring(s * 0.24, s * 0.24, -s * 0.16, 1.1)
    elseif iconType == "clock" then
        ring(s * 0.82, 0, 0, 1.4)
        box(1.5, s * 0.28, 0, -s * 0.10, 0, color, 0, 2)
        box(s * 0.24, 1.5, s * 0.10, s * 0.04, 15, color, 0, 2)
    elseif iconType == "chevron_up" then
        box(s * 0.45, 1.8, -s * 0.15, 0, -40, color, 0, 2)
        box(s * 0.45, 1.8, s * 0.15, 0, 40, color, 0, 2)
    elseif iconType == "close" then
        box(s * 0.68, 1.8, 0, 0, 45, color, 0, 2)
        box(s * 0.68, 1.8, 0, 0, -45, color, 0, 2)
    end

    return wrap
end

--// Rinnegan Eye Builder
local function buildRinneganEye(parent, sizePx, withTomoe)
    local eye = Instance.new("Frame")
    eye.Name = "RinneganEye"
    eye.Size = UDim2.fromOffset(sizePx, sizePx)
    eye.Position = UDim2.fromScale(0.5, 0.5)
    eye.AnchorPoint = Vector2.new(0.5, 0.5)
    eye.BackgroundColor3 = T.EyeCore
    eye.BorderSizePixel = 0
    eye.Parent = parent

    addCorner(eye, math.ceil(sizePx))
    local glow = addStroke(eye, T.AccentSoft, math.max(1.1, sizePx * 0.02), 0.15)

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, T.EyeLight),
        ColorSequenceKeypoint.new(0.55, T.EyeCore),
        ColorSequenceKeypoint.new(1, Color3.fromHex("#2B1145")),
    })
    grad.Rotation = 45
    grad.Parent = eye

    local rings = {}
    for _, ratio in ipairs({ 0.81, 0.63, 0.45, 0.27 }) do
        local rSize = math.max(4, math.floor(sizePx * ratio))
        local ring = Instance.new("Frame")
        ring.Size = UDim2.fromOffset(rSize, rSize)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.Parent = eye
        addCorner(ring, rSize)
        local rs = addStroke(ring, T.EyeRing, math.max(1.0, sizePx * 0.017), 0.08)
        table.insert(rings, rs)
    end

    local pSize = math.max(3, math.floor(sizePx * 0.11))
    local pupil = Instance.new("Frame")
    pupil.Size = UDim2.fromOffset(pSize, pSize)
    pupil.Position = UDim2.fromScale(0.5, 0.5)
    pupil.AnchorPoint = Vector2.new(0.5, 0.5)
    pupil.BackgroundColor3 = Color3.fromHex("#090412")
    pupil.BorderSizePixel = 0
    pupil.Parent = eye
    addCorner(pupil, pSize)

    local tomoeDots = {}
    if withTomoe then
        local function createTomoe(radiusRatio, count, angleOffset)
            local radius = sizePx * radiusRatio
            local dotSize = math.max(2, math.floor(sizePx * 0.055))
            for i = 1, count do
                local angle = math.rad((360 / count) * (i - 1) + angleOffset)
                local dot = Instance.new("Frame")
                dot.Size = UDim2.fromOffset(dotSize, dotSize)
                dot.AnchorPoint = Vector2.new(0.5, 0.5)
                dot.Position = UDim2.new(0.5, math.cos(angle) * radius, 0.5, math.sin(angle) * radius)
                dot.BackgroundColor3 = Color3.fromHex("#090412")
                dot.BorderSizePixel = 0
                dot.Parent = eye
                addCorner(dot, dotSize)
                table.insert(tomoeDots, dot)
            end
        end
        createTomoe(0.22, 3, -90)
        createTomoe(0.31, 3, 90)
    end

    return eye, glow, rings, pupil, tomoeDots
end

--// Intro Animation
function RinneganUI.PlayIntro(titleText, subtitleText, gameName)
    local IntroGui = Instance.new("ScreenGui")
    IntroGui.Name = "DioneRinneganIntro"
    IntroGui.IgnoreGuiInset = true
    IntroGui.ResetOnSpawn = false
    IntroGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    IntroGui.Parent = GuiParent

    local Backdrop = Instance.new("Frame")
    Backdrop.Size = UDim2.fromScale(1, 1)
    Backdrop.BackgroundColor3 = T.BgDark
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

    local Eye, EyeGlow, rings, Pupil, tomoeDots = buildRinneganEye(EyeHolder, 138, true)
    Eye.BackgroundTransparency = 1
    EyeGlow.Transparency = 1
    Pupil.BackgroundTransparency = 1
    for _, rs in ipairs(rings) do rs.Transparency = 1 end
    for _, dot in ipairs(tomoeDots) do dot.BackgroundTransparency = 1 end

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 32)
    Title.Position = UDim2.fromScale(0.5, 0.70)
    Title.AnchorPoint = Vector2.new(0.5, 0.5)
    Title.BackgroundTransparency = 1
    Title.Font = Enum.Font.GothamBold
    Title.Text = titleText or "DIONEE HUB"
    Title.TextColor3 = T.Text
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
    SubTitle.TextColor3 = T.EyeLight
    SubTitle.TextSize = 13.5
    SubTitle.TextTransparency = 1
    SubTitle.Parent = Container

    local BarBg = Instance.new("Frame")
    BarBg.Size = UDim2.fromOffset(240, 5)
    BarBg.Position = UDim2.fromScale(0.5, 0.89)
    BarBg.AnchorPoint = Vector2.new(0.5, 0.5)
    BarBg.BackgroundColor3 = Color3.fromHex("#1F1536")
    BarBg.BackgroundTransparency = 1
    BarBg.BorderSizePixel = 0
    BarBg.Parent = Container
    addCorner(BarBg, 99)

    local BarFill = Instance.new("Frame")
    BarFill.Size = UDim2.fromScale(0, 1)
    BarFill.BackgroundColor3 = T.Accent
    BarFill.BorderSizePixel = 0
    BarFill.Parent = BarBg
    addCorner(BarFill, 99)

    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1, 0, 0, 18)
    Status.Position = UDim2.fromScale(0.5, 0.96)
    Status.AnchorPoint = Vector2.new(0.5, 0.5)
    Status.BackgroundTransparency = 1
    Status.Font = Enum.Font.Gotham
    Status.Text = "Awakening Rinnegan... 0%"
    Status.TextColor3 = T.SubText
    Status.TextSize = 11.5
    Status.TextTransparency = 1
    Status.Parent = Container

    TweenService:Create(Backdrop, TweenInfo.new(0.3), { BackgroundTransparency = 0.05 }):Play()
    TweenService:Create(Eye, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.04,
        Size = UDim2.fromOffset(146, 146),
    }):Play()
    TweenService:Create(EyeGlow, TweenInfo.new(0.4), { Transparency = 0.14 }):Play()
    TweenService:Create(Pupil, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()
    for _, rs in ipairs(rings) do TweenService:Create(rs, TweenInfo.new(0.4), { Transparency = 0.08 }):Play() end
    for _, dot in ipairs(tomoeDots) do TweenService:Create(dot, TweenInfo.new(0.45), { BackgroundTransparency = 0 }):Play() end
    TweenService:Create(Title, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()
    TweenService:Create(SubTitle, TweenInfo.new(0.45), { TextTransparency = 0 }):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play()
    TweenService:Create(Status, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()

    local spinning = true
    local spinConn = RunService.RenderStepped:Connect(function(dt)
        if spinning then
            Eye.Rotation = (Eye.Rotation + 48 * dt) % 360
        end
    end)

    local steps = {
        { pct = 0.30, msg = "Scanning: " .. (gameName or "Game"), wait = 0.25 },
        { pct = 0.65, msg = "Loading Rinnegan UI... 65%", wait = 0.25 },
        { pct = 1.00, msg = "Complete Awakening", wait = 0.28 },
    }
    for _, step in ipairs(steps) do
        Status.Text = step.msg
        TweenService:Create(BarFill, TweenInfo.new(step.wait, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = UDim2.fromScale(step.pct, 1),
        }):Play()
        task.wait(step.wait)
    end

    spinning = false
    spinConn:Disconnect()

    TweenService:Create(Backdrop, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(Eye, TweenInfo.new(0.3), { BackgroundTransparency = 1, Size = UDim2.fromOffset(175, 175) }):Play()
    TweenService:Create(EyeGlow, TweenInfo.new(0.25), { Transparency = 1 }):Play()
    TweenService:Create(Pupil, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
    for _, rs in ipairs(rings) do TweenService:Create(rs, TweenInfo.new(0.25), { Transparency = 1 }):Play() end
    for _, dot in ipairs(tomoeDots) do TweenService:Create(dot, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play() end
    TweenService:Create(Title, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
    TweenService:Create(SubTitle, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
    TweenService:Create(BarBg, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(BarFill, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
    TweenService:Create(Status, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
    task.wait(0.36)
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
        BlinkEnabled = true,
        GameInfo = gameInfo,
        Executor = executorName,
        Pages = {},
        TabButtons = {},
        CurrentTab = "",
        OnUnload = opts.OnUnload,
        _conns = {},
        _eyes = {},
        _tabOrder = 0,
    }, RinneganUI)

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "DioneRinneganHub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = GuiParent
    win.ScreenGui = ScreenGui

    local function getAutoScale()
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        if vp.X < 720 or vp.Y < 450 then
            return 0.78
        elseif vp.X < 940 then
            return 0.90
        end
        return 1.0
    end

    --// Toast Notifications
    local ToastHolder = Instance.new("Frame")
    ToastHolder.Size = UDim2.fromOffset(250, 180)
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
        toast.BackgroundTransparency = 0.02
        toast.BorderSizePixel = 0
        toast.Parent = ToastHolder
        addCorner(toast, 10)
        addStroke(toast, T.BorderGlow, 1.2, 0.28)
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
    Dock.Name = "DioneDock"
    Dock.Size = UDim2.fromOffset(238, 44)
    Dock.Position = UDim2.new(0.5, 0, 0, 14)
    Dock.AnchorPoint = Vector2.new(0.5, 0)
    Dock.BackgroundColor3 = T.DockBg
    Dock.BackgroundTransparency = 0.02
    Dock.BorderSizePixel = 0
    Dock.Visible = false
    Dock.ZIndex = 20
    Dock.Parent = ScreenGui
    addCorner(Dock, 99)
    addCardGradient(Dock, Color3.fromHex("#18102C"), T.DockBg, 90)
    local DockStroke = addStroke(Dock, T.Accent, 1.4, 0.25)

    local dockEyeWrap = Instance.new("Frame")
    dockEyeWrap.Size = UDim2.fromOffset(28, 28)
    dockEyeWrap.Position = UDim2.new(0, 8, 0.5, 0)
    dockEyeWrap.AnchorPoint = Vector2.new(0, 0.5)
    dockEyeWrap.BackgroundTransparency = 1
    dockEyeWrap.Parent = Dock
    local dockEye = buildRinneganEye(dockEyeWrap, 26, false)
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
        drawIcon(b, iconType, T.AccentSoft, 13)
        b.MouseEnter:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.14), { BackgroundColor3 = T.ActiveTab }):Play()
            st.Color = T.AccentSoft
        end)
        b.MouseLeave:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.14), { BackgroundColor3 = T.CardHover }):Play()
            st.Color = T.Border
        end)
        b.MouseButton1Click:Connect(cb)
        return b
    end

    --// Main Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.fromOffset(660, 434)
    MainFrame.Position = UDim2.fromScale(0.5, 0.5)
    MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    MainFrame.BackgroundColor3 = T.BgMain
    MainFrame.BackgroundTransparency = 0.02
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    addCorner(MainFrame, 16)
    addCardGradient(MainFrame, Color3.fromHex("#0F091B"), T.BgMain, 135)

    local MainScale = Instance.new("UIScale")
    MainScale.Scale = getAutoScale()
    MainScale.Parent = MainFrame
    local MainStroke = addStroke(MainFrame, T.BorderGlow, 1.5, 0.3)

    local TopAccent = Instance.new("Frame")
    TopAccent.Size = UDim2.new(1, -120, 0, 2)
    TopAccent.Position = UDim2.new(0.5, 0, 0, 0)
    TopAccent.AnchorPoint = Vector2.new(0.5, 0)
    TopAccent.BackgroundColor3 = T.AccentSoft
    TopAccent.BackgroundTransparency = 0.45
    TopAccent.BorderSizePixel = 0
    TopAccent.ZIndex = 5
    TopAccent.Parent = MainFrame

    -- Sidebar
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, 178, 1, 0)
    Sidebar.BackgroundColor3 = T.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.ZIndex = 2
    Sidebar.Parent = MainFrame
    addCardGradient(Sidebar, Color3.fromHex("#0F0A1B"), T.Sidebar, 180)

    local SidebarLine = Instance.new("Frame")
    SidebarLine.Size = UDim2.new(0, 1, 1, 0)
    SidebarLine.Position = UDim2.new(1, -1, 0, 0)
    SidebarLine.BackgroundColor3 = T.Border
    SidebarLine.BorderSizePixel = 0
    SidebarLine.Parent = Sidebar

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
    local brandEye = buildRinneganEye(BrandEyeWrap, 36, false)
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
    addStroke(SideAvatarWrap, T.BorderGlow, 1.8, 0.25)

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
    addStroke(KeyCap, T.Border, 1, 0.2)

    local KeyCapLbl = Instance.new("TextLabel")
    KeyCapLbl.Size = UDim2.fromScale(1, 1)
    KeyCapLbl.BackgroundTransparency = 1
    KeyCapLbl.Font = Enum.Font.GothamBold
    KeyCapLbl.Text = "RCtrl"
    KeyCapLbl.TextColor3 = T.SubText
    KeyCapLbl.TextSize = 9.5
    KeyCapLbl.Parent = KeyCap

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
    PageTitle.Size = UDim2.new(1, -200, 1, 0)
    PageTitle.Position = UDim2.new(0, 22, 0, 0)
    PageTitle.BackgroundTransparency = 1
    PageTitle.Font = Enum.Font.GothamBold
    PageTitle.Text = "Home"
    PageTitle.TextColor3 = T.Text
    PageTitle.TextSize = 18
    PageTitle.TextXAlignment = Enum.TextXAlignment.Left
    PageTitle.Parent = TopBar

    local HeaderEyeWrap = Instance.new("Frame")
    HeaderEyeWrap.Size = UDim2.fromOffset(26, 26)
    HeaderEyeWrap.Position = UDim2.new(1, -124, 0.5, 0)
    HeaderEyeWrap.AnchorPoint = Vector2.new(0.5, 0.5)
    HeaderEyeWrap.BackgroundTransparency = 1
    HeaderEyeWrap.Parent = TopBar
    local headerEye = buildRinneganEye(HeaderEyeWrap, 24, false)
    table.insert(win._eyes, { obj = headerEye, speed = 24 })

    local BlinkSwitch = Instance.new("TextButton")
    BlinkSwitch.Size = UDim2.fromOffset(38, 20)
    BlinkSwitch.Position = UDim2.new(1, -98, 0.5, 0)
    BlinkSwitch.AnchorPoint = Vector2.new(0, 0.5)
    BlinkSwitch.BackgroundColor3 = T.Accent
    BlinkSwitch.Text = ""
    BlinkSwitch.AutoButtonColor = false
    BlinkSwitch.BorderSizePixel = 0
    BlinkSwitch.Parent = TopBar
    addCorner(BlinkSwitch, 99)

    local BlinkKnob = Instance.new("Frame")
    BlinkKnob.Size = UDim2.fromOffset(14, 14)
    BlinkKnob.Position = UDim2.new(1, -17, 0.5, 0)
    BlinkKnob.AnchorPoint = Vector2.new(0, 0.5)
    BlinkKnob.BackgroundColor3 = Color3.fromHex("#FFFFFF")
    BlinkKnob.BorderSizePixel = 0
    BlinkKnob.Parent = BlinkSwitch
    addCorner(BlinkKnob, 99)

    local MinBtn = Instance.new("TextButton")
    MinBtn.Size = UDim2.fromOffset(26, 26)
    MinBtn.Position = UDim2.new(1, -54, 0.5, 0)
    MinBtn.AnchorPoint = Vector2.new(0, 0.5)
    MinBtn.BackgroundColor3 = T.Card
    MinBtn.Text = ""
    MinBtn.AutoButtonColor = false
    MinBtn.BorderSizePixel = 0
    MinBtn.Parent = TopBar
    addCorner(MinBtn, 99)
    addStroke(MinBtn, T.Border, 1, 0.25)
    drawIcon(MinBtn, "chevron_up", T.SubText, 12)

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.fromOffset(26, 26)
    CloseBtn.Position = UDim2.new(1, -24, 0.5, 0)
    CloseBtn.AnchorPoint = Vector2.new(0.5, 0.5)
    CloseBtn.BackgroundColor3 = T.Card
    CloseBtn.Text = ""
    CloseBtn.AutoButtonColor = false
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Parent = TopBar
    addCorner(CloseBtn, 99)
    addStroke(CloseBtn, T.Border, 1, 0.25)
    drawIcon(CloseBtn, "close", T.SubText, 11)

    local HeaderLine = Instance.new("Frame")
    HeaderLine.Size = UDim2.new(1, -214, 0, 1)
    HeaderLine.Position = UDim2.new(0, 196, 0, 50)
    HeaderLine.BackgroundColor3 = T.Border
    HeaderLine.BackgroundTransparency = 0.25
    HeaderLine.BorderSizePixel = 0
    HeaderLine.ZIndex = 2
    HeaderLine.Parent = MainFrame

    local PagesHolder = Instance.new("Frame")
    PagesHolder.Size = UDim2.new(1, -206, 1, -68)
    PagesHolder.Position = UDim2.new(0, 192, 0, 58)
    PagesHolder.BackgroundTransparency = 1
    PagesHolder.ZIndex = 2
    PagesHolder.Parent = MainFrame

    function win:SelectTab(name)
        win.CurrentTab = name
        PageTitle.Text = name
        for k, page in pairs(win.Pages) do
            page.Visible = (k == name)
        end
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

    function win:Open(tabName)
        Dock.Visible = false
        MainFrame.Visible = true
        if tabName and win.Pages[tabName] then win:SelectTab(tabName) end
        local target = getAutoScale()
        MainScale.Scale = target * 0.94
        TweenService:Create(MainScale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Scale = target,
        }):Play()
    end

    function win:Minimize()
        MainFrame.Visible = false
        Dock.Visible = true
    end

    function win:Destroy()
        win.Running = false
        for _, c in ipairs(win._conns) do
            if c and c.Disconnect then c:Disconnect() end
        end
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

        local leftBar = Instance.new("Frame")
        leftBar.Size = UDim2.new(0, 3, 0, 16)
        leftBar.Position = UDim2.new(0, 0, 0.5, 0)
        leftBar.AnchorPoint = Vector2.new(0, 0.5)
        leftBar.BackgroundColor3 = T.AccentSoft
        leftBar.BorderSizePixel = 0
        leftBar.Visible = false
        leftBar.Parent = btn
        addCorner(leftBar, 99)

        local iconHolder = Instance.new("Frame")
        iconHolder.Size = UDim2.fromOffset(18, 18)
        iconHolder.Position = UDim2.new(0, 11, 0.5, 0)
        iconHolder.AnchorPoint = Vector2.new(0, 0.5)
        iconHolder.BackgroundTransparency = 1
        iconHolder.Parent = btn
        drawIcon(iconHolder, iconType or "misc", T.AccentSoft, 14)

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

        btn.MouseEnter:Connect(function()
            if win.CurrentTab ~= name then
                TweenService:Create(btn, TweenInfo.new(0.14), {
                    BackgroundColor3 = T.CardHover,
                    BackgroundTransparency = 0.35,
                }):Play()
            end
        end)
        btn.MouseLeave:Connect(function()
            if win.CurrentTab ~= name then
                TweenService:Create(btn, TweenInfo.new(0.14), {
                    BackgroundTransparency = 1,
                }):Play()
            end
        end)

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

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 10)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page

        win.Pages[name] = page
        win.TabButtons[name] = { btn = btn, label = lbl, stroke = st, accent = leftBar }

        btn.MouseButton1Click:Connect(function()
            win:SelectTab(name)
        end)

        -- Tab Object with Controls
        local tab = { Page = page, _order = 0 }

        function tab:AddInfoCard(title, initialVal)
            tab._order += 1
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 52)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            addCardGradient(card, Color3.fromHex("#1B1230"), T.Card, 90)
            addStroke(card, T.BorderGlow, 1, 0.35)

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(1, -28, 0, 15)
            tLabel.Position = UDim2.new(0, 15, 0, 9)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.AccentSoft
            tLabel.TextSize = 10
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card

            local vLabel = Instance.new("TextLabel")
            vLabel.Size = UDim2.new(1, -28, 0, 20)
            vLabel.Position = UDim2.new(0, 15, 0, 25)
            vLabel.BackgroundTransparency = 1
            vLabel.Font = Enum.Font.GothamBold
            vLabel.Text = tostring(initialVal or "")
            vLabel.TextColor3 = T.Text
            vLabel.TextSize = 13
            vLabel.TextTruncate = Enum.TextTruncate.AtEnd
            vLabel.TextXAlignment = Enum.TextXAlignment.Left
            vLabel.Parent = card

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
            addCardGradient(card, T.CardTop, T.Card, 90)
            addStroke(card, T.Border, 1, 0.22)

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

            local sw = Instance.new("TextButton")
            sw.Size = UDim2.fromOffset(42, 22)
            sw.Position = UDim2.new(1, -56, 0.5, 0)
            sw.AnchorPoint = Vector2.new(0, 0.5)
            sw.BackgroundColor3 = state and T.Accent or Color3.fromHex("#25193D")
            sw.Text = ""
            sw.AutoButtonColor = false
            sw.BorderSizePixel = 0
            sw.Parent = card
            addCorner(sw, 99)

            local knob = Instance.new("Frame")
            knob.Size = UDim2.fromOffset(16, 16)
            knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
            knob.AnchorPoint = Vector2.new(0, 0.5)
            knob.BackgroundColor3 = Color3.fromHex("#FFFFFF")
            knob.BorderSizePixel = 0
            knob.Parent = sw
            addCorner(knob, 99)

            local function setState(newVal)
                state = newVal
                TweenService:Create(sw, TweenInfo.new(0.16), {
                    BackgroundColor3 = state and T.Accent or Color3.fromHex("#25193D"),
                }):Play()
                TweenService:Create(knob, TweenInfo.new(0.16), {
                    Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                }):Play()
                if callback then callback(state) end
            end

            sw.MouseButton1Click:Connect(function() setState(not state) end)
            return { Card = card, Set = function(_, v) setState(v) end }
        end

        function tab:AddSlider(title, minVal, maxVal, defaultVal, callback)
            tab._order += 1
            local current = defaultVal
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -6, 0, 62)
            card.BackgroundColor3 = T.Card
            card.BorderSizePixel = 0
            card.LayoutOrder = tab._order
            card.Parent = page
            addCorner(card, 11)
            addCardGradient(card, T.CardTop, T.Card, 90)
            addStroke(card, T.Border, 1, 0.22)

            local tLabel = Instance.new("TextLabel")
            tLabel.Size = UDim2.new(0.7, 0, 0, 18)
            tLabel.Position = UDim2.new(0, 15, 0, 10)
            tLabel.BackgroundTransparency = 1
            tLabel.Font = Enum.Font.GothamBold
            tLabel.Text = title
            tLabel.TextColor3 = T.Text
            tLabel.TextSize = 12.5
            tLabel.TextXAlignment = Enum.TextXAlignment.Left
            tLabel.Parent = card

            local vLabel = Instance.new("TextLabel")
            vLabel.Size = UDim2.new(0.25, 0, 0, 18)
            vLabel.Position = UDim2.new(0.75, -15, 0, 10)
            vLabel.BackgroundTransparency = 1
            vLabel.Font = Enum.Font.GothamBold
            vLabel.Text = tostring(current)
            vLabel.TextColor3 = T.AccentSoft
            vLabel.TextSize = 12.5
            vLabel.TextXAlignment = Enum.TextXAlignment.Right
            vLabel.Parent = card

            local track = Instance.new("Frame")
            track.Size = UDim2.new(1, -30, 0, 6)
            track.Position = UDim2.new(0, 15, 0, 41)
            track.BackgroundColor3 = Color3.fromHex("#25193D")
            track.BorderSizePixel = 0
            track.Parent = card
            addCorner(track, 99)

            local fill = Instance.new("Frame")
            fill.Size = UDim2.fromScale(math.clamp((current - minVal) / (maxVal - minVal), 0, 1), 1)
            fill.BackgroundColor3 = T.Accent
            fill.BorderSizePixel = 0
            fill.Parent = track
            addCorner(fill, 99)

            local dragging = false
            local function updateInput(input)
                local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                current = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
                fill.Size = UDim2.fromScale(rel, 1)
                vLabel.Text = tostring(current)
                if callback then callback(current) end
            end

            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    updateInput(input)
                end
            end)
            table.insert(win._conns, UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Touch) then
                    updateInput(input)
                end
            end))
            table.insert(win._conns, UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))
            return card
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
            addCardGradient(btn, topCol, botCol, 90)
            local st = addStroke(btn, strokeCol, 1, 0.22)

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

            btn.MouseEnter:Connect(function() st.Transparency = 0.05 end)
            btn.MouseLeave:Connect(function() st.Transparency = 0.22 end)
            btn.MouseButton1Click:Connect(function()
                if callback then callback(tLabel, dLabel) end
            end)
            return btn, tLabel, dLabel
        end

        return tab
    end

    --// Built-in Home Tab (Hero + Stats + Blinking Rinnegan Eye)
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
    addCardGradient(HeroCard, Color3.fromHex("#1D1336"), T.Card, 15)
    addStroke(HeroCard, T.BorderGlow, 1, 0.42)

    local HeroAvatar = Instance.new("ImageLabel")
    HeroAvatar.Size = UDim2.fromOffset(44, 44)
    HeroAvatar.Position = UDim2.new(0, 14, 0.5, 0)
    HeroAvatar.AnchorPoint = Vector2.new(0, 0.5)
    HeroAvatar.BackgroundColor3 = T.BgDark
    HeroAvatar.Image = avatarImg
    HeroAvatar.Parent = HeroCard
    addCorner(HeroAvatar, 99)
    addStroke(HeroAvatar, T.AccentSoft, 1.4, 0.35)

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

    local WelcomeSub = Instance.new("TextLabel")
    WelcomeSub.Size = UDim2.new(1, -170, 0, 16)
    WelcomeSub.Position = UDim2.new(0, 70, 0, 38)
    WelcomeSub.BackgroundTransparency = 1
    WelcomeSub.Font = Enum.Font.Gotham
    WelcomeSub.Text = "Welcome to " .. hubTitle .. " — Rinnegan Edition."
    WelcomeSub.TextColor3 = T.SubText
    WelcomeSub.TextSize = 11.5
    WelcomeSub.TextXAlignment = Enum.TextXAlignment.Left
    WelcomeSub.Parent = HeroCard

    local HeroEyeWrap = Instance.new("Frame")
    HeroEyeWrap.Size = UDim2.fromOffset(96, 96)
    HeroEyeWrap.Position = UDim2.new(1, -46, 0.5, 0)
    HeroEyeWrap.AnchorPoint = Vector2.new(0.5, 0.5)
    HeroEyeWrap.BackgroundTransparency = 1
    HeroEyeWrap.Parent = HeroCard
    local heroEye, heroGlow, heroRings, heroPupil = buildRinneganEye(HeroEyeWrap, 90, false)
    heroEye.BackgroundTransparency = 0.58
    heroGlow.Transparency = 0.58
    heroPupil.BackgroundTransparency = 0.4
    for _, rs in ipairs(heroRings) do rs.Transparency = 0.4 end
    table.insert(win._eyes, { obj = heroEye, speed = -14 })

    local SysLbl = Instance.new("TextLabel")
    SysLbl.Size = UDim2.new(1, -6, 0, 14)
    SysLbl.BackgroundTransparency = 1
    SysLbl.Font = Enum.Font.GothamBold
    SysLbl.Text = "SYSTEM INFO"
    SysLbl.TextColor3 = T.AccentSoft
    SysLbl.TextSize = 10
    SysLbl.TextXAlignment = Enum.TextXAlignment.Left
    SysLbl.LayoutOrder = 2
    SysLbl.Parent = HomePage

    local StatsGrid = Instance.new("Frame")
    StatsGrid.Size = UDim2.new(1, -6, 0, 174)
    StatsGrid.BackgroundTransparency = 1
    StatsGrid.LayoutOrder = 3
    StatsGrid.Parent = HomePage

    local GridLayout = Instance.new("UIGridLayout")
    GridLayout.CellSize = UDim2.new(0.488, 0, 0, 52)
    GridLayout.CellPadding = UDim2.new(0.024, 0, 0, 8)
    GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
    GridLayout.Parent = StatsGrid

    local function makeStatCard(iconType, label, initialVal, order)
        local card = Instance.new("Frame")
        card.BackgroundColor3 = T.Card
        card.BorderSizePixel = 0
        card.LayoutOrder = order
        card.Parent = StatsGrid
        addCorner(card, 11)
        addCardGradient(card, T.CardTop, T.Card, 90)
        addStroke(card, T.Border, 1, 0.22)

        local iconCircle = Instance.new("Frame")
        iconCircle.Size = UDim2.fromOffset(30, 30)
        iconCircle.Position = UDim2.new(0, 11, 0.5, 0)
        iconCircle.AnchorPoint = Vector2.new(0, 0.5)
        iconCircle.BackgroundColor3 = T.ActiveTab
        iconCircle.BorderSizePixel = 0
        iconCircle.Parent = card
        addCorner(iconCircle, 99)
        addStroke(iconCircle, T.Border, 1, 0.2)
        drawIcon(iconCircle, iconType, T.AccentSoft, 14)

        local l = Instance.new("TextLabel")
        l.Size = UDim2.new(1, -54, 0, 14)
        l.Position = UDim2.new(0, 49, 0, 9)
        l.BackgroundTransparency = 1
        l.Font = Enum.Font.Gotham
        l.Text = label
        l.TextColor3 = T.SubText
        l.TextSize = 10
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.Parent = card

        local v = Instance.new("TextLabel")
        v.Size = UDim2.new(1, -54, 0, 20)
        v.Position = UDim2.new(0, 49, 0, 23)
        v.BackgroundTransparency = 1
        v.Font = Enum.Font.GothamBold
        v.Text = initialVal
        v.TextColor3 = T.Text
        v.TextSize = 12.5
        v.TextTruncate = Enum.TextTruncate.AtEnd
        v.TextXAlignment = Enum.TextXAlignment.Left
        v.Parent = card

        return v
    end

    local fpsVal     = makeStatCard("fps", "FPS", "60", 1)
    local pingVal    = makeStatCard("ping", "Ping", "-- ms", 2)
    makeStatCard("exec", "Executor", executorName, 3)
    makeStatCard("game", "Game", gameInfo.Name, 4)
    local playersVal = makeStatCard("players", "Players", #Players:GetPlayers() .. " / " .. Players.MaxPlayers, 5)
    local sessionVal = makeStatCard("clock", "Session", "0:00:00", 6)

    local EyeLbl = Instance.new("TextLabel")
    EyeLbl.Size = UDim2.new(1, -6, 0, 14)
    EyeLbl.BackgroundTransparency = 1
    EyeLbl.Font = Enum.Font.GothamBold
    EyeLbl.Text = "EYE STATUS"
    EyeLbl.TextColor3 = T.AccentSoft
    EyeLbl.TextSize = 10
    EyeLbl.TextXAlignment = Enum.TextXAlignment.Left
    EyeLbl.LayoutOrder = 4
    EyeLbl.Parent = HomePage

    local EyeCard = Instance.new("Frame")
    EyeCard.Size = UDim2.new(1, -6, 0, 84)
    EyeCard.BackgroundColor3 = T.Card
    EyeCard.BorderSizePixel = 0
    EyeCard.ClipsDescendants = true
    EyeCard.LayoutOrder = 5
    EyeCard.Parent = HomePage
    addCorner(EyeCard, 12)
    addCardGradient(EyeCard, Color3.fromHex("#19112E"), Color3.fromHex("#100A1D"), 90)
    addStroke(EyeCard, T.BorderGlow, 1.2, 0.35)

    local EyeTitle = Instance.new("TextLabel")
    EyeTitle.Size = UDim2.fromOffset(120, 20)
    EyeTitle.Position = UDim2.new(0, 16, 0, 22)
    EyeTitle.BackgroundTransparency = 1
    EyeTitle.Font = Enum.Font.GothamBold
    EyeTitle.Text = "Rinnegan"
    EyeTitle.TextColor3 = T.Text
    EyeTitle.TextSize = 14
    EyeTitle.TextXAlignment = Enum.TextXAlignment.Left
    EyeTitle.Parent = EyeCard

    local EyeSub = Instance.new("TextLabel")
    EyeSub.Size = UDim2.fromOffset(140, 16)
    EyeSub.Position = UDim2.new(0, 16, 0, 42)
    EyeSub.BackgroundTransparency = 1
    EyeSub.Font = Enum.Font.Gotham
    EyeSub.Text = "Complete Awakening"
    EyeSub.TextColor3 = T.SubText
    EyeSub.TextSize = 11
    EyeSub.TextXAlignment = Enum.TextXAlignment.Left
    EyeSub.Parent = EyeCard

    local EyeFrame = Instance.new("Frame")
    EyeFrame.Size = UDim2.fromOffset(120, 62)
    EyeFrame.Position = UDim2.fromScale(0.5, 0.5)
    EyeFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    EyeFrame.BackgroundColor3 = Color3.fromHex("#090412")
    EyeFrame.BorderSizePixel = 0
    EyeFrame.ClipsDescendants = true
    EyeFrame.Parent = EyeCard
    addCorner(EyeFrame, 32)
    local mainEyeGlow = addStroke(EyeFrame, T.AccentSoft, 1.8, 0.25)

    local centerEye = buildRinneganEye(EyeFrame, 60, true)
    table.insert(win._eyes, { obj = centerEye, speed = 26 })

    local TopLid = Instance.new("Frame")
    TopLid.Size = UDim2.new(1, 0, 0, 0)
    TopLid.BackgroundColor3 = Color3.fromHex("#150E26")
    TopLid.BorderSizePixel = 0
    TopLid.ZIndex = 6
    TopLid.Parent = EyeFrame

    local BotLid = Instance.new("Frame")
    BotLid.Size = UDim2.new(1, 0, 0, 0)
    BotLid.Position = UDim2.new(0, 0, 1, 0)
    BotLid.AnchorPoint = Vector2.new(0, 1)
    BotLid.BackgroundColor3 = Color3.fromHex("#120B20")
    BotLid.BorderSizePixel = 0
    BotLid.ZIndex = 6
    BotLid.Parent = EyeFrame

    --// Blink switch
    local function setBlink(state)
        win.BlinkEnabled = state
        TweenService:Create(BlinkSwitch, TweenInfo.new(0.16), {
            BackgroundColor3 = state and T.Accent or Color3.fromHex("#25193D"),
        }):Play()
        TweenService:Create(BlinkKnob, TweenInfo.new(0.16), {
            Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
        }):Play()
        if not state then
            TweenService:Create(TopLid, TweenInfo.new(0.15), { Size = UDim2.new(1, 0, 0, 0) }):Play()
            TweenService:Create(BotLid, TweenInfo.new(0.15), { Size = UDim2.new(1, 0, 0, 0) }):Play()
        end
    end
    BlinkSwitch.MouseButton1Click:Connect(function() setBlink(not win.BlinkEnabled) end)

    --// Animations & Telemetry
    local startTime = os.clock()
    local frames = 0
    local pulseT = 0

    table.insert(win._conns, RunService.RenderStepped:Connect(function(dt)
        frames += 1
        pulseT += dt
        for _, e in ipairs(win._eyes) do
            e.obj.Rotation = (e.obj.Rotation + e.speed * dt) % 360
        end
        local glowAlpha = 0.24 + math.sin(pulseT * 2.1) * 0.12
        MainStroke.Transparency = glowAlpha
        DockStroke.Transparency = glowAlpha
        mainEyeGlow.Transparency = glowAlpha
    end))

    task.spawn(function()
        while win.Running do
            task.wait(math.random(26, 44) / 10)
            if not win.Running then break end
            if win.BlinkEnabled and MainFrame.Visible and HomePage.Visible then
                TweenService:Create(TopLid, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Size = UDim2.new(1, 0, 0.52, 0),
                }):Play()
                TweenService:Create(BotLid, TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Size = UDim2.new(1, 0, 0.52, 0),
                }):Play()
                task.wait(0.13)
                TweenService:Create(TopLid, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(1, 0, 0, 0),
                }):Play()
                TweenService:Create(BotLid, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Size = UDim2.new(1, 0, 0, 0),
                }):Play()
            end
        end
    end)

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
    CloseBtn.MouseButton1Click:Connect(function() win:Destroy() end)

    win:SelectTab("Home")
    win:Notify(hubTitle, "Detected: " .. gameInfo.Name, 3.0)
    return win
end

return RinneganUI

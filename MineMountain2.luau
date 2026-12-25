-- Generated from Main/MineMountain2.client.luau and GUI/NCHub.luau by GUI/Build-Hub.ps1
-- Mine a Mountain 2 \226\128\162 Ncore_service/ClientRuntime_Code_116790130327036.lua
-- PickaxeController 95142/95732, CrystalController 37510, CrystalConfig 165451,
-- Trader 128952/129177, TopHUDController 128064, Shop 109629/113704/113778, GearShop 53040.
local Build = {place=116790130327036, universe=10778268171}
if not game:IsLoaded() then game.Loaded:Wait() end
assert(game.PlaceId==Build.place and game.GameId==Build.universe, "NC HUB: Mine a Mountain 2 only")
local players=game:GetService("Players")
local player=players.LocalPlayer
local storage=game:GetService("ReplicatedStorage")
local paths=game:GetService("PathfindingService")
local input=game:GetService("UserInputService")
local menu=game:GetService("GuiService")
local http=game:GetService("HttpService")
local function child(parent,name)
    return parent and parent:FindFirstChild(name)
end
local function module(parent,name)
    local source=parent and parent:WaitForChild(name,12)
    if source and source:IsA("ModuleScript") then
        local ok,value=pcall(require,source)
        if ok and type(value)=="table" then return value end
    end
end

local NCHub = (function()
-- NC HUB shared client UI. Loading this module does not create a window.
local NCHub = {}

local function createRenderer(usePlayerGui)
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local Library = {}
Library.__index = Library

local COLORS = {
    Panel = Color3.fromRGB(9, 9, 9),
    Surface = Color3.fromRGB(13, 13, 13),
    Icon = Color3.fromRGB(209, 209, 209),
    Discord = Color3.fromRGB(88, 101, 242),
    White = Color3.fromRGB(255, 255, 255),
    Danger = Color3.fromRGB(237, 66, 69),
    Title = Color3.fromRGB(221, 221, 221),
}

local LOGO_URLS = {
    "https://cdn.discordapp.com/icons/1568945564933030019/5536fc8ac4f292febac5bd02ba19207e.png?size=256",
}
local LOGO_FILE = "NC_NewLogo_20261225.png"
local LOGO_CACHE_FILES = {
    "NC_415bb496fb7b.png",
    "NC_NewLogo_20261225.png",
}
local LOGO_VERSION = "nc-new-logo-20261225"

local LOGO_MAGIC = "\137PNG\r\n\26\n"
local logoFetching = false
local logoListeners = {}

local function isUsableLocalAsset(value)
    return type(value) == "string" and value ~= "" and not value:match("^https?://")
end

local function isValidLogoBytes(bytes)
    return type(bytes) == "string" and #bytes >= 1024 and bytes:sub(1, 8) == LOGO_MAGIC
end

local function fetchLogoBytes(env)
    local reqFn = (type(env) == "table" and (env.request or env.http_request or env.httprequest))
        or request or http_request or httprequest
    if not reqFn and type(env) == "table" then
        for _, ns in ipairs({ "http", "syn", "fluxus" }) do
            local tbl = env[ns]
            if type(tbl) == "table" and type(tbl.request) == "function" then reqFn = tbl.request break end
        end
    end
    for _, url in ipairs(LOGO_URLS) do
        local okGet, res = pcall(function() return game:HttpGet(url) end)
        if okGet and isValidLogoBytes(res) then return res end
        if type(reqFn) == "function" then
            local okReq, resp = pcall(reqFn, { Url = url, Method = "GET" })
            if okReq and type(resp) == "table" then
                local body = resp.Body or resp.body or resp.ResponseBody
                if isValidLogoBytes(body) then return body end
            end
        end
    end
    return nil
end

local function resolveLogoSync(env)
    env = env or ((type(getgenv) == "function" and getgenv()) or _G)
    if type(env) == "table" and env.NullCoreLogoVersion == LOGO_VERSION and isUsableLocalAsset(env.NullCoreLogoAsset) then
        return env.NullCoreLogoAsset
    end
    local ok, asset = pcall(function()
        local reader = (type(env) == "table" and env.readfile) or readfile
        local checker = (type(env) == "table" and env.isfile) or isfile
        local custom = (type(env) == "table" and (env.getcustomasset or env.getsynasset or env.get_custom_asset))
            or getcustomasset or getsynasset or get_custom_asset
        assert(type(reader) == "function" and type(custom) == "function", "Local asset API unavailable")
        for _, path in ipairs(LOGO_CACHE_FILES) do
            if type(checker) == "function" then
                local okEx, exists = pcall(checker, path)
                if not (okEx and exists) then continue end
            end
            local okR, bytes = pcall(reader, path)
            if okR and isValidLogoBytes(bytes) then
                local okA, value = pcall(custom, path)
                if okA and isUsableLocalAsset(value) then return value end
            end
        end
        error("Cached logo missing")
    end)
    if ok and isUsableLocalAsset(asset) then
        if type(env) == "table" then
            env.NullCoreLogoAsset = asset
            env.NullCoreNewLogoAsset = asset
            env.NullCoreLogoVersion = LOGO_VERSION
        end
        return asset
    end
    return ""
end

local function ensureLogoAsync(env)
    env = env or ((type(getgenv) == "function" and getgenv()) or _G)
    local cached = resolveLogoSync(env)
    if cached ~= "" then return cached end
    if logoFetching then return "" end
    logoFetching = true
    task.spawn(function()
        local ok, asset = pcall(function()
            local writer = (type(env) == "table" and env.writefile) or writefile
            local custom = (type(env) == "table" and (env.getcustomasset or env.getsynasset or env.get_custom_asset))
                or getcustomasset or getsynasset or get_custom_asset
            assert(type(writer) == "function" and type(custom) == "function", "Asset writer unavailable")
            local bytes = fetchLogoBytes(env)
            assert(isValidLogoBytes(bytes), "Invalid Null Core HUB logo")
            writer(LOGO_FILE, bytes)
            local value = custom(LOGO_FILE)
            assert(isUsableLocalAsset(value), "Invalid local asset")
            return value
        end)
        logoFetching = false
        if ok and isUsableLocalAsset(asset) then
            if type(env) == "table" then
                env.NullCoreLogoAsset = asset
                env.NullCoreNewLogoAsset = asset
                env.NullCoreLogoVersion = LOGO_VERSION
            end
            for _, cb in ipairs(logoListeners) do
                pcall(cb, asset)
            end
        end
    end)
    return ""
end
local function applyLogoToTarget(imageLabel, fallbackLabel)
    local function update(asset)
        if not imageLabel or not imageLabel.Parent then return end
        local valid = isUsableLocalAsset(asset)
        imageLabel.Image = valid and asset or ""
        if fallbackLabel and fallbackLabel.Parent then
            fallbackLabel.Visible = not valid
        end
    end
    local current = resolveLogoSync()
    update(current)
    if current == "" then
        table.insert(logoListeners, update)
        ensureLogoAsync()
    end
end


local function make(className, properties, parent)
    local ok, instance = pcall(Instance.new, className)
    local shadowFallback = not ok and className == "UIShadow"
    local blurFallback = not ok and className == "UIBlur"
    if shadowFallback then
        instance = Instance.new("UIStroke")
        instance.Thickness = 1
    elseif blurFallback then
        instance = Instance.new("UIStroke")
        instance.Thickness = 0
        instance.Enabled = false
    elseif not ok then
        error(instance)
    end
    for property, value in pairs(properties) do
        local allow = true
        if shadowFallback or blurFallback then
            allow = property == "Name" or property == "Color" or property == "Transparency" or (shadowFallback and property == "Enabled")
        end
        if allow then
            if className == "UIShadow" and not shadowFallback and property == "Mode" and type(value) == "string" then
                value = Enum.ApplyShadowMode[value]
            elseif className == "UIBlur" and not blurFallback and property == "Strength" and type(value) == "string" then
                value = Enum.UIBlurStrength[value]
            end
            instance[property] = value
        end
    end
    instance.Parent = parent
    return instance
end

local function tween(instance, duration, style, direction, goals)
    local animation = TweenService:Create(
        instance,
        TweenInfo.new(duration, style, direction),
        goals
    )
    animation:Play()
    return animation
end

-- Outline paths on a 16-unit grid, drawn at the same scale as the window.
local navigationPaths = {
    Egg = {
        {8,1, 10,2, 12,5, 13.3,9, 13,11.6, 11,14, 8,15, 5,14, 3,11.6, 2.7,9, 4,5, 6,2, 8,1},
        {3,8, 6,10, 8,7, 10,9, 12.8,7.5},
    },
    Scroll = {
        {4,2, 12,2, 13,3, 13,11},
        {6,5, 2,5, 2,4, 2.5,2.7, 4,2, 5.5,2.7, 6,4, 6,12, 6.6,13.4, 8,14},
        {8,14, 9.4,13.4, 10,12, 10,11, 15,11, 15,12, 14.4,13.4, 13,14, 8,14},
    },
    Trend = {{1,12, 6,7, 9,10, 15,4}, {10,4, 15,4, 15,9}},
    Pin = {
        {8,15, 4.5,11, 3,8, 2.8,6, 3.4,4, 5,2.2, 8,1.3, 11,2.2, 12.6,4, 13.2,6, 13,8, 11.5,11, 8,15},
        {8,4.6, 9.4,5.2, 10,6.6, 9.4,8, 8,8.6, 6.6,8, 6,6.6, 6.6,5.2, 8,4.6},
    },
    Bubble = {{1.5,14.5, 2.6,11, 1.7,9, 1.7,6.5, 2.6,4.2, 4.5,2.5, 7,1.6, 9,1.6,
        11.5,2.5, 13.4,4.3, 14.3,6.7, 14.3,9, 13.4,11.3, 11.5,13.1, 9,14, 7,14, 5,13.4, 1.5,14.5}},
}

local function navigationButton(window, parent, name, caption, symbol, x, y, width, height, inset)
    local button = make("TextButton", {
        Name = name, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        BackgroundColor3 = Color3.fromRGB(48,48,50), BorderSizePixel = 0,
        Position = UDim2.fromOffset(x,y), Size = UDim2.fromOffset(width,height), ZIndex = 7,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0,4)}, button)
    local icon = make("Frame", {
        Name = symbol, BackgroundTransparency = 1, Position = UDim2.new(0,inset,0.5,-8),
        Size = UDim2.fromOffset(16,16), ZIndex = 8,
    }, button)
    local strokes = {}
    for _,path in ipairs(navigationPaths[symbol]) do
        for i = 1,#path-2,2 do
            local dx,dy = path[i+2]-path[i],path[i+3]-path[i+1]
            local segment = make("Frame", {
                Name = "Stroke", AnchorPoint = Vector2.new(0.5,0.5), BorderSizePixel = 0,
                Position = UDim2.fromScale((path[i]+dx/2)/16,(path[i+1]+dy/2)/16),
                Size = UDim2.fromScale((math.sqrt(dx*dx+dy*dy)+0.8)/16,1.5/16),
                Rotation = math.deg(math.atan2(dy,dx)), ZIndex = 9,
            }, icon)
            table.insert(strokes,segment)
        end
    end
    local label = make("TextLabel", {
        Name = "Caption", Text = caption, TextSize = 12, Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(inset+24,0), Size = UDim2.new(1,-inset-28,1,0), ZIndex = 8,
    }, button)
    local selected, hovered = false, false
    local function paint(active)
        selected = active
        local ink = selected and COLORS.White or hovered and COLORS.Title or Color3.fromRGB(151,151,155)
        button.BackgroundTransparency = selected and 0 or hovered and 0.56 or 1
        label.TextColor3 = ink
        for _,segment in ipairs(strokes) do segment.BackgroundColor3 = ink end
    end
    table.insert(window._connections, button.MouseEnter:Connect(function() hovered = true; paint(selected) end))
    table.insert(window._connections, button.MouseLeave:Connect(function() hovered = false; paint(selected) end))
    paint(false)
    return button, paint
end

function Library.new(config)
    config = type(config) == "table" and config or {}
    local self = setmetatable({}, Library)
    self._connections = {}
    self._destroyed = false
    self.Notifications = {}
    self._notificationId = 0

    local guiParent = nil
    if not usePlayerGui and type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and hui then guiParent = hui end
    end
    if not guiParent then
        guiParent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    local guiName = config.GuiName or "NullCoreR1n"
    local floatingName = guiName == "NullCoreR1n" and "NullCoreFloat" or guiName .. "_Float"
    for _, prevName in ipairs({guiName, floatingName}) do
        local previous = guiParent:FindFirstChild(prevName)
        if previous and previous:GetAttribute("DevilCustomUI") then previous:Destroy() end
    end

    local screenGui = make("ScreenGui", {
        Name = guiName,
        DisplayOrder = 1000,
        IgnoreGuiInset = false,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    screenGui:SetAttribute("DevilCustomUI", true)
    screenGui:SetAttribute("NullCoreRenderer", "R1n")
    screenGui.Parent = guiParent

    local panel = make("Frame", {
        Name = "Window",
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.new(0.5, 0, 0.5, 20),
        Size = UDim2.fromOffset(782, 511),
    }, screenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, panel)

    make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 20),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 0),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.5,
        ZIndex = -1,
    }, panel)

    -- The pill lives in its own ScreenGui with a very high DisplayOrder, so it is always drawn above the
    -- window and any other interface regardless of their layering.
    local pillGui = make("ScreenGui", {
        Name = floatingName,
        DisplayOrder = 1000000,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    pillGui:SetAttribute("DevilCustomUI", true)
    pillGui.Parent = guiParent
    local floatingButton = make("TextButton", {
        Name = "FloatingToggle",
        Active = true,
        AnchorPoint = Vector2.new(0.5, 0),
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
        BorderSizePixel = 0,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Bold,
            Enum.FontStyle.Normal
        ),
        Position = config.FloatingPosition or UDim2.new(0.5, 0, 0, 4),
        Size = UDim2.fromOffset(270, 32),
        Visible = false,
        Text = "",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14,
        ZIndex = 100,
    }, pillGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, floatingButton)
    local ncFloatingStroke = make("UIStroke", {
        Name = "NCFloatingStroke",
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(184, 184, 184),
        Thickness = 1.2,
        Transparency = 0.35,
    }, floatingButton)
    local ncLogo = make("ImageLabel", {
        Name = "NCFloatingLogo",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(8, 5),
        Size = UDim2.fromOffset(22, 22),
        ScaleType = Enum.ScaleType.Fit,
        Image = "",
        ZIndex = 101,
    }, floatingButton)
    local ncFloatingFallback = make("TextLabel", {
        Name = "NCFloatingLogoFallback",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(8, 5),
        Size = UDim2.fromOffset(22, 22),
        Font = Enum.Font.GothamBold,
        Text = "NC",
        TextColor3 = Color3.fromRGB(205,205,205),
        TextSize = 11,
        Visible = true,
        ZIndex = 102,
    }, floatingButton)
    applyLogoToTarget(ncLogo, ncFloatingFallback)
    -- Floating status and performance indicators.
    make("TextLabel", {
        Name = "NCPillStatus",
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.fromOffset(112, 32),
        Text = "Runtime 00:00",
        TextColor3 = Color3.fromRGB(235, 240, 248),
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, floatingButton)
    local pillDot = make("Frame", {
        Name = "NCPillDot",
        BackgroundColor3 = Color3.fromRGB(205,205,205),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(156, 12),
        Size = UDim2.fromOffset(8, 8),
        ZIndex = 102,
    }, floatingButton)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, pillDot)
    make("TextLabel", {
        Name = "NCPillStats",
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Position = UDim2.fromOffset(172, 0),
        Size = UDim2.fromOffset(92, 32),
        Text = "-- FPS \194\183 --ms",
        TextColor3 = Color3.fromRGB(160, 175, 195),
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 102,
    }, floatingButton)
    -- Collapse tab: hangs off the right edge, outside the pill, so it follows the edge while the pill resizes.
    -- Drawn from two bars like the Studio chevron: "<" while the pill is open, ">" once it is collapsed.
    local pillChevron = make("TextButton", {
        Name = "NCPillChevron",
        Active = true,
        AnchorPoint = Vector2.new(0, 0.5),
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
        BorderSizePixel = 0,
        Position = UDim2.new(1, 5, 0.5, 0),
        Size = UDim2.fromOffset(22, 32),
        Text = "",
        ZIndex = 101,
    }, floatingButton)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, pillChevron)
    make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(184, 184, 184),
        Thickness = 1.2,
        Transparency = 0.35,
    }, pillChevron)
    for _, bar in ipairs({
        {Name = "NCChevronTop", Rotation = -45, Position = UDim2.fromOffset(10.83, 13.17)},
        {Name = "NCChevronBottom", Rotation = 45, Position = UDim2.fromOffset(10.83, 18.83)},
    }) do
        make("Frame", {
            Name = bar.Name,
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.fromRGB(220, 225, 235),
            BorderSizePixel = 0,
            Position = bar.Position,
            Rotation = bar.Rotation,
            Size = UDim2.fromOffset(8, 2),
            ZIndex = 102,
        }, pillChevron)
    end
    make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 12),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 2),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.55,
        ZIndex = -1,
    }, floatingButton)

    local sidebar = make("Frame", {
        Name = "Sidebar",
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(159, 511),
        ZIndex = 1,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, sidebar)

    local content = make("Frame", {
        Name = "Content",
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(159, 52),
        Size = UDim2.fromOffset(623, 435),

        ZIndex = 1,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, content)

    local topbar = make("Frame", {
        Name = "Topbar",
        Active = true,
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(782, 52),
        ZIndex = 2,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, topbar)

    local searchContainer = make("Frame", {
        Name = "SearchContainer",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(582, 12),
        Size = UDim2.fromOffset(143, 28),
        ZIndex = 3,
    }, topbar)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, searchContainer)

    local searchBar = make("TextBox", {
        Name = "Search",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        MultiLine = false,
        PlaceholderColor3 = Color3.fromRGB(110, 110, 110),
        PlaceholderText = tostring(config.SearchPlaceholder or "Search"),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(143, 28),
        Text = "",
        TextColor3 = Color3.fromRGB(205, 205, 205),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.None,
        TextWrapped = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, searchContainer)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 29),
        PaddingRight = UDim.new(0, 8),
    }, searchBar)
    do
        local lens = make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(10,8),
            Size = UDim2.fromOffset(10,10), ZIndex = 5}, searchContainer)
        make("UICorner", {CornerRadius = UDim.new(1,0)}, lens)
        make("UIStroke", {Color = Color3.fromRGB(150,150,150), Thickness = 1.5}, lens)
        make("Frame", {Position = UDim2.fromOffset(8,10), Size = UDim2.fromOffset(6,2),
            Rotation = 45, BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(150,150,150), ZIndex = 5}, lens)
        make("Frame", {Name = "Rail", Position = UDim2.fromOffset(158,0), Size = UDim2.new(0,1,1,0),
            BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(34,34,34), ZIndex = 4}, panel)
        make("TextLabel", {Name = "Game", Text = config.GameName or game.Name, BackgroundTransparency = 1,
            Position = UDim2.fromOffset(159,487), Size = UDim2.fromOffset(623,24),
            Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromRGB(140,140,140), ZIndex = 3}, panel)
    end

    -- Profile card: pinned to the bottom of the sidebar, below the scrollable tab list. Shows the player's
    -- avatar with an online dot, their username, the host executor (identifyexecutor is the standard UNC
    -- function; absence just shows "Unknown Executor") and, when a map reports one, the Free/Premium tier.
    local profileCard = make("Frame", {
        Name = "ProfileCard",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 441),
        Size = UDim2.fromOffset(143, 66),
        ZIndex = 3,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, profileCard)
    make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(48, 48, 56),
        Thickness = 1,
        Transparency = 1,
    }, profileCard)

    local profileAvatar = make("ImageLabel", {
        Name = "Avatar",
        BackgroundColor3 = Color3.fromRGB(18, 18, 20),
        BorderSizePixel = 0,
        Image = "",
        Position = UDim2.fromOffset(8, 13),
        ScaleType = Enum.ScaleType.Crop,
        Size = UDim2.fromOffset(40, 40),
        ZIndex = 4,
    }, profileCard)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, profileAvatar)
    task.spawn(function()
        local localPlayer = Players.LocalPlayer
        if not localPlayer then return end
        local ok, content = pcall(Players.GetUserThumbnailAsync, Players, localPlayer.UserId,
            Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        if ok and profileAvatar.Parent then
            profileAvatar.Image = content
        end
    end)

    -- Online dot on the avatar's bottom-right corner; the stroke is the card color so it reads as cut out.
    local profileOnlineDot = make("Frame", {
        Name = "OnlineDot",
        Visible = false,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(38, 43),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 6,
    }, profileCard)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, profileOnlineDot)
    make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(20, 20, 20),
        Thickness = 2,
    }, profileOnlineDot)

    local profileUserName = make("TextLabel", {
        Name = "UserName",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(54, 9),
        Size = UDim2.fromOffset(70, 16),
        Text = (function()
            local localPlayer = Players.LocalPlayer
            return localPlayer and localPlayer.Name or "Player"
        end)(),
        TextColor3 = COLORS.Title,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, profileCard)

    local profileExecutorName = make("TextLabel", {
        Name = "ExecutorName",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(54, 26),
        Size = UDim2.fromOffset(70, 14),
        Text = (function()
            local ok, name = pcall(function()
                local fn = identifyexecutor or identify_executor
                return fn and fn() or nil
            end)
            return (ok and type(name) == "string" and name ~= "") and name or "Unknown Executor"
        end)(),
        TextColor3 = Color3.fromRGB(145, 145, 145),
        TextSize = 11,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, profileCard)

    -- Free/Premium tier line under the executor. Hidden until a map reports a tier.
    local profileTier = make("Frame", {
        Name = "ProfileTier",
        BackgroundColor3 = Color3.fromRGB(205,205,205),
        BackgroundTransparency = 0.9,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(54, 44),
        Size = UDim2.fromOffset(58, 16),
        Visible = false,
        ZIndex = 4,
    }, profileCard)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, profileTier)
    local profileTierIcon = make("ImageLabel", {
        Name = "TierIcon",
        BackgroundTransparency = 1,
        Image = "",
        Position = UDim2.fromOffset(5, 2),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 5,
    }, profileTier)
    local profileTierLabel = make("TextLabel", {
        Name = "TierText",
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Position = UDim2.fromOffset(21, 0),
        Size = UDim2.new(1, -25, 1, 0),
        Text = "",
        TextColor3 = Color3.fromRGB(205,205,205),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
    }, profileTier)
    -- tier -> {color, pill width, icon}. Same colors and icons the ACX header badge used.
    local PROFILE_TIERS = {
        FREE = {Color3.fromRGB(205,205,205), 58, "rbxassetid://112013913867836"},
        PREMIUM = {Color3.fromRGB(205,205,205), 84, "rbxassetid://105103561540296"},
        VERIFYING = {Color3.fromRGB(205,205,205), 76, ""},
    }
    local function setProfileTier(tier)
        local style = PROFILE_TIERS[tier]
        if not style then
            profileTier.Visible = false
            return
        end
        local hasIcon = style[3] ~= ""
        profileTier.BackgroundColor3 = style[1]
        profileTier.Size = UDim2.fromOffset(style[2], 16)
        profileTierIcon.Image = style[3]
        profileTierIcon.ImageColor3 = style[1]
        profileTierIcon.Visible = hasIcon
        profileTierLabel.Text = tier
        profileTierLabel.TextColor3 = style[1]
        profileTierLabel.Position = UDim2.fromOffset(hasIcon and 21 or 7, 0)
        profileTierLabel.Size = UDim2.new(1, hasIcon and -25 or -11, 1, 0)
        profileTier.Visible = true
    end
    -- ACX mounts its tier as a header badge (a Frame named NullCoreAccessBadge carrying a KeyTier attribute).
    -- Adopt it into the card and hide the header copy so the tier shows in exactly one place.
    local function adoptAccessBadge(node)
        if node.Name ~= "NullCoreAccessBadge" then return end
        setProfileTier(node:GetAttribute("KeyTier"))
        node.Visible = false
    end
    table.insert(self._connections, topbar.DescendantAdded:Connect(adoptAccessBadge))
    for _, node in ipairs(topbar:GetDescendants()) do
        adoptAccessBadge(node)
    end

    local profileStudioButton = make("TextButton", {
        Name = "StudioButton",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(113, 8),
        Size = UDim2.fromOffset(28, 40),
        Text = "",
        ZIndex = 5,
    }, profileCard)
    -- Chevron ">": two 9x2 bars, each centered so its near end meets the shared vertex at (22, 20)
    -- (button-local), opposite ends fanning up-left/down-left. Rotation pivots on each bar's own
    -- center (Roblox GuiObject rotation always pivots on center, not AnchorPoint) -- do not collapse
    -- these back onto one shared Position or the two bars will cross into an X again.
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(150, 158, 171),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(18.818, 16.818),
        Rotation = 45,
        Size = UDim2.fromOffset(9, 2),
        ZIndex = 6,
    }, profileStudioButton)
    make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(150, 158, 171),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(18.818, 23.182),
        Rotation = -45,
        Size = UDim2.fromOffset(9, 2),
        ZIndex = 6,
    }, profileStudioButton)
    self._connections = self._connections or {}
    table.insert(self._connections, profileStudioButton.Activated:Connect(function()
        for _, tabComponent in ipairs(self.Tabs or {}) do
            if tabComponent.Title == "Studio" then
                self:SelectTab(tabComponent)
                break
            end
        end
    end))


    local tabList = make("ScrollingFrame", {
        Name = "TabList",
        Active = true,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true,
        Position = UDim2.fromOffset(0, 60),
        ScrollBarImageColor3 = Color3.fromRGB(85, 85, 85),
        ScrollBarThickness = 2,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Size = UDim2.fromOffset(159, 355),
        ZIndex = 3,
    }, panel)

    local selectionBox = make("Frame", {
        Name = "TabSelection",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 4),
        Size = UDim2.fromOffset(143, 32),
        Visible = false,
        ZIndex = 3,
    }, tabList)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, selectionBox)

    local headerLogo = make("ImageLabel", {
        Name = "NCHeaderLogo",
        BackgroundTransparency = 1,
        Image = "",
        Position = UDim2.fromOffset(12, 8),
        ScaleType = Enum.ScaleType.Fit,
        Size = UDim2.fromOffset(34, 34),
        ZIndex = 5,
    }, topbar)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, headerLogo)
    local headerFallback = make("TextLabel", {
        Name = "NCHeaderLogoFallback",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = "NC",
        TextColor3 = Color3.fromRGB(205,205,205),
        TextSize = 11,
        Visible = true,
        ZIndex = 6,
    }, headerLogo)
    applyLogoToTarget(headerLogo, headerFallback)

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(52, 6),
        Size = UDim2.fromOffset(105, 21),

        Text = tostring(config.Title or "NC HUB"),
        TextColor3 = COLORS.Title,
        TextSize = 16,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, topbar)

    -- macOS-style window controls, top right: red closes (the old trash action), yellow minimizes to the
    -- floating button, green copies the Discord invite (the old Discord action). Each control is a 28x34
    -- transparent hit area around a 18px dot so touch stays easy to hit. icons.Trash / icons.Discord keep
    -- their old keys: the Activated handlers further down still bind to them.
    local icons = {}
    local trafficGlyphs = {}
    local trafficHovered = 0
    local function showTrafficGlyphs(visible)
        for _, glyph in ipairs(trafficGlyphs) do
            glyph.Visible = visible
        end
    end
    local TRAFFIC_LIGHTS = {
        {Name = "Trash", Color = Color3.fromRGB(255, 95, 87), Glyph = "close"},
        {Name = "Minimize", Color = Color3.fromRGB(254, 188, 46), Glyph = "minimize"},
        {Name = "Discord", Color = Color3.fromRGB(40, 200, 64)},
    }
    for index, spec in ipairs(TRAFFIC_LIGHTS) do
        local button = make("TextButton", {
            Name = spec.Name,
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(1, -90 + (index - 1) * 28, 0.5, -17),
            Size = UDim2.fromOffset(28, 34),
            Text = "",
            ZIndex = 3,
        }, topbar)
        local dot = make("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = spec.Color,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(18, 18),
            ZIndex = 4,
        }, button)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
        make("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = Color3.fromRGB(0, 0, 0),
            Thickness = 1,
            Transparency = 0.8,
        }, dot)
        local function glyphBar(width, rotation)
            local bar = make("Frame", {
                Name = "Glyph",
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = Color3.fromRGB(72, 24, 20),
                BorderSizePixel = 0,
                Position = UDim2.fromScale(0.5, 0.5),
                Rotation = rotation,
                Size = UDim2.fromOffset(width, 2),
                Visible = false,
                ZIndex = 5,
            }, dot)
            table.insert(trafficGlyphs, bar)
        end
        if spec.Glyph == "close" then
            glyphBar(11, 45)
            glyphBar(11, -45)
        elseif spec.Glyph == "minimize" then
            glyphBar(11, 0)
        end
        table.insert(self._connections, button.MouseEnter:Connect(function()
            trafficHovered += 1
            showTrafficGlyphs(true)
        end))
        table.insert(self._connections, button.MouseLeave:Connect(function()
            trafficHovered = math.max(0, trafficHovered - 1)
            if trafficHovered == 0 then
                showTrafficGlyphs(false)
            end
        end))
        icons[spec.Name] = button
    end
    table.insert(self._connections, icons.Minimize.Activated:Connect(function()
        self:SetMinimized(true)
    end))

    local function getMiniMenuPosition(horizontalOffset)
        local windowPosition = panel.Position
        return UDim2.new(
            windowPosition.X.Scale,
            windowPosition.X.Offset + 398 + (horizontalOffset or 0),
            windowPosition.Y.Scale,
            windowPosition.Y.Offset - 158.5
        )
    end

    local miniMenu = make("Frame", {
        Name = "MiniMenu",
        Active = true,
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = COLORS.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Position = getMiniMenuPosition(-12),
        Size = UDim2.fromOffset(249, 194),
        Visible = false,
        ZIndex = 1,
    }, screenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, miniMenu)
    local miniMenuShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 20),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 0),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 1,
        ZIndex = -1,
    }, miniMenu)
    local miniMenuScale = make("UIScale", {Scale = 0.92}, miniMenu)

    local closeOverlay = make("Frame", {
        Name = "CloseConfirmation",
        Active = true,
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 200,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeOverlay)
    local closeBlur = make("UIBlur", {
        Color = Color3.fromRGB(255, 255, 255),
        Enabled = true,
        Strength = "Medium",
        Transparency = 1,
    }, closeOverlay)

    local closeCard = make("Frame", {
        Name = "Question",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = COLORS.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(360, 160),
        ZIndex = 202,
    }, closeOverlay)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, closeCard)
    local closeStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(43, 43, 43),
        Thickness = 1,
        Transparency = 1,
    }, closeCard)
    local closeShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 22),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(0, 2),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 1,
        ZIndex = -1,
    }, closeCard)
    local closeScale = make("UIScale", {Scale = 0.9}, closeCard)

    local closeBadge = make("Frame", {
        Name = "IconBadge",
        BackgroundColor3 = Color3.fromRGB(176, 62, 62),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(20, 20),
        Size = UDim2.fromOffset(36, 36),
        ZIndex = 203,
    }, closeCard)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, closeBadge)
    local closeIcon = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Image = "rbxassetid://107271966094468",
        ImageColor3 = Color3.fromRGB(225, 100, 100),
        ImageTransparency = 1,
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 204,
    }, closeBadge)

    local closeQuestion = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(68, 18),
        Size = UDim2.fromOffset(268, 24),
        Text = "Close interface?",
        TextColor3 = Color3.fromRGB(220, 220, 220),
        TextSize = 18,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
    }, closeCard)

    local closeDescription = make("TextLabel", {
        Name = "Description",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(68, 41),
        Size = UDim2.fromOffset(268, 20),
        Text = "Are you sure you want to close the UI?",
        TextColor3 = Color3.fromRGB(125, 125, 125),
        TextSize = 13,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 203,
    }, closeCard)

    local closeDivider = make("Frame", {
        Name = "Divider",
        BackgroundColor3 = Color3.fromRGB(38, 38, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(20, 82),
        Size = UDim2.fromOffset(320, 1),
        ZIndex = 203,
    }, closeCard)

    local noButton = make("TextButton", {
        Name = "No",
        Active = false,
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(34, 34, 34),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(140, 104),
        Size = UDim2.fromOffset(100, 34),
        Text = "Cancel",
        TextColor3 = Color3.fromRGB(195, 195, 195),
        TextSize = 14,
        TextTransparency = 1,
        ZIndex = 203,
    }, closeCard)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, noButton)

    local yesButton = make("TextButton", {
        Name = "Yes",
        Active = false,
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(132, 48, 48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(250, 104),
        Size = UDim2.fromOffset(90, 34),
        Text = "Close",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 14,
        TextTransparency = 1,
        ZIndex = 203,
    }, closeCard)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, yesButton)

    local dragArea = make("Frame", {
        Name = "DragArea",
        Active = true,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -208, 1, 0),
        ZIndex = 4,
    }, topbar)

    local function fitScale()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local fits = math.min(viewport.X * 0.9 / 782, viewport.Y * 0.85 / 511)
        return math.clamp(fits, 0.1, 2)
    end
    self.Scale = fitScale()
    local windowScale = make("UIScale", {Scale = self.Scale * 0.78}, panel)
    self.WindowScale = windowScale
    local entranceDone = false
    local dragging = false
    local dragType = nil
    local dragStart = Vector2.zero
    local dragStartPosition = panel.Position

    -- Drag outline: while the window is moved its contents stay visible and a light-blue frame lights up
    -- around it: a bright outer line, a faint inner hairline set in from the edge, a whisper of tint, and
    -- short brackets in the four corners. It fades in on grab and out on release.
    local DRAG_BLUE = Color3.fromRGB(190, 190, 190)
    local dragStroke = make("UIStroke", {
        Name = "NCDragStroke",
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = DRAG_BLUE,
        Thickness = 2,
        Transparency = 1,
    }, panel)
    local dragFrame = make("Frame", {
        Name = "NCDragFrame",
        Active = false,
        BackgroundColor3 = DRAG_BLUE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.new(1, -12, 1, -12),
        ZIndex = 250,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, dragFrame)
    local dragInnerStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = DRAG_BLUE,
        Thickness = 1,
        Transparency = 1,
    }, dragFrame)
    local dragBrackets = {}
    for _, corner in ipairs({{0, 0}, {1, 0}, {0, 1}, {1, 1}}) do
        for _, size in ipairs({UDim2.fromOffset(18, 2), UDim2.fromOffset(2, 18)}) do
            table.insert(dragBrackets, make("Frame", {
                Name = "NCDragBracket",
                Active = false,
                AnchorPoint = Vector2.new(corner[1], corner[2]),
                BackgroundColor3 = DRAG_BLUE,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Position = UDim2.fromScale(corner[1], corner[2]),
                Size = size,
                ZIndex = 251,
            }, dragFrame))
        end
    end
    local dragGlowOn = false
    local function setDragGlow(on)
        if dragGlowOn == on then
            return
        end
        dragGlowOn = on
        local duration = on and 0.18 or 0.3
        tween(dragStroke, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = on and 0.1 or 1})
        tween(dragInnerStroke, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = on and 0.55 or 1})
        tween(dragFrame, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = on and 0.95 or 1})
        for _, bracket in ipairs(dragBrackets) do
            tween(bracket, duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = on and 0.05 or 1})
        end
    end

    local function beginDrag(input)
        if not entranceDone then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end

        if self._openDropdown then self._openDropdown:SetOpen(false) end
        dragging = true
        dragType = input.UserInputType
        dragStart = Vector2.new(input.Position.X, input.Position.Y)
        dragStartPosition = panel.Position
        setDragGlow(true)
    end

    table.insert(self._connections, dragArea.InputBegan:Connect(beginDrag))
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end

        local matchesMouse = dragType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        local matchesTouch = dragType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch
        if not matchesMouse and not matchesTouch then
            return
        end

        local pointer = Vector2.new(input.Position.X, input.Position.Y)
        local delta = pointer - dragStart
        panel.Position = UDim2.new(
            dragStartPosition.X.Scale,
            dragStartPosition.X.Offset + delta.X,
            dragStartPosition.Y.Scale,
            dragStartPosition.Y.Offset + delta.Y
        )
        if miniMenu.Visible then
            miniMenu.Position = getMiniMenuPosition(0)
        end
    end))

    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if dragging and input.UserInputType == dragType then
            dragging = false
            dragType = nil
            setDragGlow(false)
        end
    end))

    self.ScreenGui = screenGui
    self.Window = panel
    self.FloatingButton = floatingButton
    self._ncLogoImage = ncLogo
    self._ncFloatingStroke = ncFloatingStroke
    self.PillGui = pillGui
    self.PillCollapsed = false
    if screenGui.Destroying then
        table.insert(self._connections, screenGui.Destroying:Connect(function()
            if pillGui.Parent then
                pillGui:Destroy()
            end
        end))
    end
    local pillChevronButton = floatingButton:FindFirstChild("NCPillChevron")
    if pillChevronButton then
        table.insert(self._connections, pillChevronButton.Activated:Connect(function()
            self:SetPillCollapsed(not self.PillCollapsed)
        end))
    end
    table.insert(self._connections, floatingButton:GetPropertyChangedSignal("Position"):Connect(function()
        self:_ClampPill()
    end))
    table.insert(self._connections, pillGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        self:_ClampPill()
    end))

    -- Pill HUD. The status line alternates between the session runtime and what is switched on (every
    -- enabled toggle, one at a time); the right side shows live FPS and ping. Ping comes from the same
    -- Stats item the Studio telemetry card reads; when it is unavailable the pill shows "--".
    do
        local pillStatus = floatingButton:FindFirstChild("NCPillStatus")
        local pillStats = floatingButton:FindFirstChild("NCPillStats")
        local hasRunService, RunService = pcall(function()
            return game:GetService("RunService")
        end)
        if pillStatus and pillStats and hasRunService and RunService and RunService.Heartbeat then
            local startClock = os.clock()
            local frames, frameTime = 0, 0
            local HOLD_SECONDS, FADE_SECONDS = 2.6, 0.16
            local phase, phaseTime = "hold", 0
            local shown, showingRuntime = 1, true

            local function runtimeText()
                local elapsed = math.max(0, math.floor(os.clock() - startClock))
                local hours, minutes, seconds = math.floor(elapsed / 3600), math.floor(elapsed / 60) % 60, elapsed % 60
                if hours > 0 then
                    return string.format("Runtime %d:%02d:%02d", hours, minutes, seconds)
                end
                return string.format("Runtime %02d:%02d", minutes, seconds)
            end
            local function statusEntries()
                local names, total = {}, 0
                for _, tab in ipairs(self.Tabs or {}) do
                    for _, section in ipairs(tab.Sections or {}) do
                        for _, component in ipairs(section.Components or {}) do
                            if component.Track and component.Value == true and component.Title then
                                total += 1
                                local name = tostring(component.Title.Text or "")
                                if name ~= "" and #names < 8 then
                                    table.insert(names, name)
                                end
                            end
                        end
                    end
                end
                local entries = {{runtime = true}}
                if total == 0 then
                    table.insert(entries, {text = "Idle - nothing enabled"})
                else
                    table.insert(entries, {text = total == 1 and "1 feature on" or (total .. " features on")})
                    for _, name in ipairs(names) do
                        table.insert(entries, {text = name})
                    end
                end
                return entries
            end
            local function readPing()
                local ok, value = pcall(function()
                    return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
                end)
                if ok and type(value) == "number" then
                    return tostring(math.floor(value + 0.5))
                end
                return "--"
            end

            pillStatus.Text = runtimeText()
            table.insert(self._connections, RunService.Heartbeat:Connect(function(delta)
                if self._destroyed then
                    return
                end
                if not floatingButton.Visible or (self.FloatingGui and not self.FloatingGui.Enabled) then
                    frames, frameTime = 0, 0
                    return
                end
                delta = type(delta) == "number" and delta or 0
                frames += 1
                frameTime += delta
                if frameTime >= 0.5 then
                    pillStats.Text = string.format("%d FPS \194\183 %sms", math.floor(frames / frameTime + 0.5), readPing())
                    frames, frameTime = 0, 0
                    if showingRuntime and phase ~= "out" then
                        pillStatus.Text = runtimeText()
                    end
                end
                if self.PillCollapsed then
                    return
                end
                phaseTime += delta
                if phase == "hold" and phaseTime >= HOLD_SECONDS then
                    phase, phaseTime = "out", 0
                    tween(pillStatus, FADE_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = 1})
                elseif phase == "out" and phaseTime >= FADE_SECONDS then
                    local entries = statusEntries()
                    shown = shown % #entries + 1
                    local entry = entries[shown]
                    showingRuntime = entry.runtime == true
                    pillStatus.Text = showingRuntime and runtimeText() or entry.text
                    phase, phaseTime = "in", 0
                    tween(pillStatus, FADE_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = 0})
                elseif phase == "in" and phaseTime >= FADE_SECONDS then
                    phase, phaseTime = "hold", 0
                end
            end))
        end
    end
    -- Scroll hints. When categories sit out of view below (or above) the tab list, a small pill with a
    -- hand-drawn arrow and the number of hidden categories floats just above the profile card (or just under
    -- the search box) so nobody misses that the list scrolls. At the very end of the list the "down" hint is
    -- gone and the "up" hint takes over; in the middle both show. Pressing a hint scrolls one page that way.
    do
        local ROW_HEIGHT = 32
        local hintNodes = {}
        local function buildHint(name, position, pointsDown)
            local button = make("TextButton", {
                Name = name,
                Active = true,
                AutoButtonColor = false,
                BackgroundColor3 = Color3.fromRGB(18, 18, 20),
                BackgroundTransparency = 0.1,
                BorderSizePixel = 0,
                Position = position,
                Size = UDim2.fromOffset(46, 20),
                Text = "",
                Visible = false,
                ZIndex = 6,
            }, panel)
            make("UICorner", {CornerRadius = UDim.new(0, 10)}, button)
            make("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = Color3.fromRGB(184, 184, 184),
                Thickness = 1,
                Transparency = 0.5,
            }, button)
            -- Arrow: two bars meeting at a vertex ("v" for down, "^" for up), each rotating on its own centre.
            local vertexY = pointsDown and 12 or 8
            local armY = pointsDown and vertexY - 2.83 or vertexY + 2.83
            for index, side in ipairs({-1, 1}) do
                local rotation = (pointsDown and -1 or 1) * side * 45
                make("Frame", {
                    Name = "Arrow",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.fromRGB(220, 225, 235),
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(13 + side * 2.83, armY),
                    Rotation = rotation,
                    Size = UDim2.fromOffset(8, 2),
                    ZIndex = 7,
                }, button)
            end
            local count = make("TextLabel", {
                Name = "Count",
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Position = UDim2.fromOffset(24, 0),
                Size = UDim2.fromOffset(18, 20),
                Text = "0",
                TextColor3 = Color3.fromRGB(205, 215, 230),
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 7,
            }, button)
            hintNodes[name] = {button = button, count = count}
            return button
        end
        local hintDown = buildHint("ScrollHintDown", UDim2.fromOffset(56, 410), true)
        local hintUp = buildHint("ScrollHintUp", UDim2.fromOffset(56, 82), false)

        local function pixelScale()
            local viewHeight = tabList.Size.Y.Offset
            local window = tabList.AbsoluteWindowSize
            if viewHeight > 0 and window and window.Y and window.Y > 0 then
                return window.Y / viewHeight
            end
            return 1
        end
        local function refreshScrollHints()
            if self._destroyed then
                return
            end
            local viewHeight = tabList.Size.Y.Offset
            local canvasY = (tabList.CanvasPosition and tabList.CanvasPosition.Y or 0) / pixelScale()
            local above, below = 0, 0
            for _, component in ipairs(self.Tabs or {}) do
                local row = component.Button
                if row and row.Visible and component.RowOffset then
                    local center = 4 + component.RowOffset + ROW_HEIGHT / 2
                    if center < canvasY then
                        above += 1
                    elseif center > canvasY + viewHeight then
                        below += 1
                    end
                end
            end
            hintNodes.ScrollHintUp.count.Text = tostring(above)
            hintNodes.ScrollHintDown.count.Text = tostring(below)
            hintUp.Visible = above > 0
            hintDown.Visible = below > 0
        end
        self._RefreshScrollHints = refreshScrollHints

        local function scrollPage(direction)
            local viewHeight = tabList.Size.Y.Offset
            local scale = pixelScale()
            local maxY = math.max(0, tabList.CanvasSize.Y.Offset - viewHeight) * scale
            local current = tabList.CanvasPosition and tabList.CanvasPosition.Y or 0
            local target = math.clamp(current + direction * (viewHeight - 38) * scale, 0, maxY)
            tween(tabList, 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                CanvasPosition = Vector2.new(0, target),
            })
        end
        table.insert(self._connections, hintDown.Activated:Connect(function()
            scrollPage(1)
        end))
        table.insert(self._connections, hintUp.Activated:Connect(function()
            scrollPage(-1)
        end))
        for _, property in ipairs({"CanvasPosition", "CanvasSize", "AbsoluteWindowSize"}) do
            table.insert(self._connections, tabList:GetPropertyChangedSignal(property):Connect(refreshScrollHints))
        end
        refreshScrollHints()
    end
    self.HeaderLogo = headerLogo
    self.TabList = tabList
    self.Minimized = false
    self.Topbar = topbar
    self.Sidebar = sidebar
    self.Content = content
    self.Tabs = {}
    self._tabCount = 0
    self.SelectionBox = selectionBox
    self.SearchContainer = searchContainer
    self.SearchBar = searchBar
    self.SelectedTab = nil
    self._selectionTween = nil
    self._sectionAnimationGeneration = 0
    self._windowReady = false
    self.Title = title
    self.Icons = icons
    self.MiniMenu = miniMenu
    self.MiniMenuShadow = miniMenuShadow
    self.MiniMenuScale = miniMenuScale
    self.MiniMenuOpen = false
    self._miniMenuAnimation = 0
    self.CloseOverlay = closeOverlay
    self.CloseBlur = closeBlur
    self.CloseCard = closeCard
    self.CloseStroke = closeStroke
    self.CloseShadow = closeShadow
    self.CloseScale = closeScale
    self.CloseBadge = closeBadge
    self.CloseIcon = closeIcon
    self.CloseQuestion = closeQuestion
    self.CloseDescription = closeDescription
    self.CloseDivider = closeDivider
    self.CloseYes = yesButton
    self.CloseNo = noButton
    self.CloseConfirmationOpen = false
    self._closeConfirmationAnimation = 0

    local function pointInside(guiObject, point)
        local position = guiObject.AbsolutePosition
        local size = guiObject.AbsoluteSize
        return point.X >= position.X
            and point.X <= position.X + size.X
            and point.Y >= position.Y
            and point.Y <= position.Y + size.Y
    end

    local communityButton = navigationButton(self, panel, "Community", "Discord", "Bubble", 8,402,143,32,15)
    local function copyInvite()
        local discordLink = tostring(config.DiscordLink or "discord.gg/GDY87PYt9n")
        local copied = pcall(function()
            setclipboard(discordLink)
        end)
        self:Notify({
            Text = copied
                and "Discord link copied: " .. discordLink
                or "Discord: " .. discordLink,
            Duration = 4.5,
        })
    end
    table.insert(self._connections, icons.Discord.Activated:Connect(copyInvite))
    table.insert(self._connections, communityButton.Activated:Connect(copyInvite))

    -- Red is two-step: the first press arms it (dot grows, x shown), the second press closes. It disarms by
    -- itself after 3 seconds so a stray tap never leaves it primed.
    local closeArmed = false
    local closeArmToken = 0
    local function setCloseArmed(armed)
        closeArmed = armed
        closeArmToken += 1
        local dot = icons.Trash:FindFirstChild("Dot")
        if dot then
            tween(dot, 0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
                Size = armed and UDim2.fromOffset(24, 24) or UDim2.fromOffset(18, 18),
            })
        end
        if armed then
            if dot then
                for _, child in ipairs(dot:GetChildren()) do
                    if child.Name == "Glyph" then
                        child.Visible = true
                    end
                end
            end
        else
            showTrafficGlyphs(trafficHovered > 0)
        end
        if armed then
            local token = closeArmToken
            task.delay(3, function()
                if closeArmed and closeArmToken == token and not self._destroyed then
                    setCloseArmed(false)
                end
            end)
        end
    end
    table.insert(self._connections, icons.Trash.Activated:Connect(function()
        if self._destroyed then
            return
        end
        if not closeArmed then
            setCloseArmed(true)
            return
        end
        self:Destroy()
    end))
    local floatingPressed = false
    local floatingPressType = nil
    local floatingDragInput = nil
    local floatingPointerStart = Vector2.zero
    local floatingPositionStart = floatingButton.Position
    local floatingAbsoluteStart = Vector2.zero
    local floatingMoved = false

    table.insert(self._connections, floatingButton.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        floatingPressed = true
        floatingPressType = input.UserInputType
        floatingPointerStart = Vector2.new(input.Position.X, input.Position.Y)
        floatingPositionStart = floatingButton.Position
        floatingAbsoluteStart = floatingButton.AbsolutePosition
        floatingMoved = false
    end))
    table.insert(self._connections, floatingButton.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            floatingDragInput = input
        end
    end))
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if not floatingPressed or input ~= floatingDragInput then
            return
        end
        local pointer = Vector2.new(input.Position.X, input.Position.Y)
        local delta = pointer - floatingPointerStart
        if delta.Magnitude > 4 then
            floatingMoved = true
        end
        floatingButton.Position = UDim2.new(
            floatingPositionStart.X.Scale,
            floatingPositionStart.X.Offset + delta.X,
            floatingPositionStart.Y.Scale,
            floatingPositionStart.Y.Offset + delta.Y
        )
    end))
    table.insert(self._connections, floatingButton:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        if floatingPressed
            and (floatingButton.AbsolutePosition - floatingAbsoluteStart).Magnitude > 4 then
            floatingMoved = true
        end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if not floatingPressed or input.UserInputType ~= floatingPressType then
            return
        end
        floatingPressed = false
        floatingPressType = nil
        floatingDragInput = nil
    end))
    table.insert(self._connections, floatingButton.Activated:Connect(function()
        if not floatingMoved then
            self:SetMinimized(not self.Minimized)
        end
    end))
    table.insert(self._connections, floatingButton.MouseEnter:Connect(function()
        tween(floatingButton, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        })
    end))
    table.insert(self._connections, floatingButton.MouseLeave:Connect(function()
        tween(floatingButton, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(10, 10, 10),
        })
    end))
    self.ToggleKey = config.ToggleKey or Enum.KeyCode.LeftControl
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed or UserInputService:GetFocusedTextBox() then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:SetMinimized(not self.Minimized)
        end
    end))

    local searchFocusTween = nil
    local revealGeneration = 0
    local lastTextLength = 0

    table.insert(self._connections, searchBar:GetPropertyChangedSignal("Text"):Connect(function()
        local newLength = utf8.len(searchBar.Text) or #searchBar.Text
        local previousLength = lastTextLength
        lastTextLength = newLength
        revealGeneration += 1
        local generation = revealGeneration

        if newLength > previousLength then
            searchBar.MaxVisibleGraphemes = previousLength
            task.spawn(function()
                local visible = previousLength
                while visible < newLength
                    and generation == revealGeneration
                    and not self._destroyed do
                    task.wait(0.065)
                    visible += 1
                    searchBar.MaxVisibleGraphemes = visible
                end
                if generation == revealGeneration and not self._destroyed then
                    searchBar.MaxVisibleGraphemes = -1
                end
            end)
        else
            searchBar.MaxVisibleGraphemes = -1
        end

        self:_FilterTabs(searchBar.Text)
    end))
    table.insert(self._connections, searchBar.Focused:Connect(function()
        if searchFocusTween then
            searchFocusTween:Cancel()
        end
        searchFocusTween = tween(
            searchContainer,
            0.2,
            Enum.EasingStyle.Sine,
            Enum.EasingDirection.Out,
            {BackgroundTransparency = 0.52}
        )
    end))
    table.insert(self._connections, searchBar.FocusLost:Connect(function()
        if searchFocusTween then
            searchFocusTween:Cancel()
        end
        searchFocusTween = tween(
            searchContainer,
            0.24,
            Enum.EasingStyle.Sine,
            Enum.EasingDirection.Out,
            {BackgroundTransparency = 0.68}
        )
    end))

    local function applyScale()
        local scale = fitScale()
        if scale == self.Scale then
            return
        end
        self.Scale = scale
        if entranceDone then
            windowScale.Scale = scale
        end
    end
    local cameraConnection
    local function watchCamera()
        if cameraConnection then
            cameraConnection:Disconnect()
        end
        local camera = workspace.CurrentCamera
        if camera then
            cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
            table.insert(self._connections, cameraConnection)
        end
    end
    watchCamera()
    table.insert(self._connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        watchCamera()
        applyScale()
    end))

    local finalPosition = UDim2.fromScale(0.5, 0.5)
    tween(panel, 0.58, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        Position = finalPosition,
    })
    tween(windowScale, 0.64, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
        Scale = self.Scale,
    })

    task.delay(0.68, function()
        if self._destroyed then
            return
        end
        panel.Position = finalPosition
        panel.Rotation = 0
        windowScale.Scale = self.Scale
        self._windowReady = true
        entranceDone = true
    end)

    return self
end

function Library:CreateWindow(config)
    return Library.new(config)
end

function Library:SetMiniMenu(open)
    if self._destroyed or self.MiniMenuOpen == open then
        return
    end

    self.MiniMenuOpen = open
    self._miniMenuAnimation += 1
    local animation = self._miniMenuAnimation

    if open then
        self.MiniMenu.Visible = true
        self.MiniMenu.Position = UDim2.new(
            self.Window.Position.X.Scale,
            self.Window.Position.X.Offset + 386,
            self.Window.Position.Y.Scale,
            self.Window.Position.Y.Offset - 158.5
        )
        self.MiniMenu.BackgroundTransparency = 1
        self.MiniMenuShadow.Transparency = 1
        self.MiniMenuScale.Scale = 0.92

        tween(self.MiniMenu, 0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Position = UDim2.new(
                self.Window.Position.X.Scale,
                self.Window.Position.X.Offset + 398,
                self.Window.Position.Y.Scale,
                self.Window.Position.Y.Offset - 158.5
            ),
            BackgroundTransparency = 0,
        })
        tween(self.MiniMenuShadow, 0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.5,
        })
        tween(self.MiniMenuScale, 0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Scale = 1,
        })
        return
    end

    tween(self.MiniMenu, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Position = UDim2.new(
            self.Window.Position.X.Scale,
            self.Window.Position.X.Offset + 386,
            self.Window.Position.Y.Scale,
            self.Window.Position.Y.Offset - 158.5
        ),
        BackgroundTransparency = 1,
    })
    tween(self.MiniMenuShadow, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.MiniMenuScale, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Scale = 0.92,
    })

    task.delay(0.31, function()
        if self._destroyed or animation ~= self._miniMenuAnimation or self.MiniMenuOpen then
            return
        end
        self.MiniMenu.Visible = false
    end)
end

function Library:SetCloseConfirmation(open)
    if self._destroyed or self.CloseConfirmationOpen == open then
        return
    end

    self.CloseConfirmationOpen = open
    self._closeConfirmationAnimation += 1
    local animation = self._closeConfirmationAnimation

    if open then
        if self.MiniMenuOpen then
            self:SetMiniMenu(false)
        end
        for _, tab in ipairs(self.Tabs) do
            for _, section in ipairs(tab.Sections) do
                for _, child in ipairs(section.Components) do
                    if child.Open and child.SetOpen then
                        child:SetOpen(false)
                    end
                end
            end
        end

        self.CloseOverlay.Visible = true
        self.CloseOverlay.BackgroundTransparency = 1
        self.CloseBlur.Transparency = 1
        self.CloseCard.BackgroundTransparency = 1
        self.CloseStroke.Transparency = 1
        self.CloseShadow.Transparency = 1
        self.CloseScale.Scale = 0.9
        self.CloseBadge.BackgroundTransparency = 1
        self.CloseIcon.ImageTransparency = 1
        self.CloseQuestion.TextTransparency = 1
        self.CloseDescription.TextTransparency = 1
        self.CloseDivider.BackgroundTransparency = 1
        self.CloseYes.BackgroundTransparency = 1
        self.CloseYes.TextTransparency = 1
        self.CloseNo.BackgroundTransparency = 1
        self.CloseNo.TextTransparency = 1
        self.CloseYes.Active = true
        self.CloseNo.Active = true

        tween(self.CloseOverlay, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.5,
        })
        tween(self.CloseBlur, 0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.18,
        })
        tween(self.CloseCard, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0,
        })
        tween(self.CloseScale, 0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Scale = 1,
        })
        tween(self.CloseStroke, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.55,
        })
        tween(self.CloseShadow, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.5,
        })
        tween(self.CloseQuestion, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextTransparency = 0,
        })
        tween(self.CloseBadge, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.82,
        })
        tween(self.CloseIcon, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            ImageTransparency = 0,
        })
        tween(self.CloseDescription, 0.27, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextTransparency = 0,
        })
        tween(self.CloseDivider, 0.27, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0.25,
        })
        tween(self.CloseYes, 0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0,
            TextTransparency = 0,
        })
        tween(self.CloseNo, 0.26, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = 0,
            TextTransparency = 0,
        })
        return
    end

    self.CloseYes.Active = false
    self.CloseNo.Active = false
    tween(self.CloseOverlay, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseBlur, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.CloseCard, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseScale, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Scale = 0.92,
    })
    tween(self.CloseStroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.CloseShadow, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })
    tween(self.CloseQuestion, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        TextTransparency = 1,
    })
    tween(self.CloseBadge, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseIcon, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        ImageTransparency = 1,
    })
    tween(self.CloseDescription, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        TextTransparency = 1,
    })
    tween(self.CloseDivider, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
    })
    tween(self.CloseYes, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
        TextTransparency = 1,
    })
    tween(self.CloseNo, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        BackgroundTransparency = 1,
        TextTransparency = 1,
    })

    task.delay(0.26, function()
        if self._destroyed
            or animation ~= self._closeConfirmationAnimation
            or self.CloseConfirmationOpen then
            return
        end
        self.CloseOverlay.Visible = false
    end)
end

function Library:_ReflowNotifications()
    local bottomOffset = 14

    for index = #self.Notifications, 1, -1 do
        local notification = self.Notifications[index]
        if notification.Frame.Parent then
            local target = UDim2.new(1, -14, 1, -(bottomOffset + notification.Height))
            notification.TargetPosition = target

            if notification.PositionTween then
                notification.PositionTween:Cancel()
            end
            notification.PositionTween = tween(
                notification.Frame,
                0.48,
                Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out,
                {Position = target}
            )
            bottomOffset += notification.Height + 8
        end
    end
end

function Library:_DismissNotification(notification)
    if notification.Closing or self._destroyed or not notification.Frame.Parent then
        return
    end
    notification.Closing = true

    if notification.PositionTween then
        notification.PositionTween:Cancel()
    end
    tween(notification.Frame, 0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
        Position = UDim2.new(1, 270, notification.Frame.Position.Y.Scale, notification.Frame.Position.Y.Offset),
        BackgroundTransparency = 1,
    })
    tween(notification.TextLabel, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        TextTransparency = 1,
    })
    if notification.Logo then
        tween(notification.Logo, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {ImageTransparency = 1})
        tween(notification.Accent, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {BackgroundTransparency = 1})
    end
    tween(notification.Shadow, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {
        Transparency = 1,
    })

    task.delay(0.4, function()
        if self._destroyed then
            return
        end
        local position = table.find(self.Notifications, notification)
        if position then
            table.remove(self.Notifications, position)
        end
        if notification.Frame.Parent then
            notification.Frame:Destroy()
        end
        self:_ReflowNotifications()
    end)
end

function Library:Notify(config)
    assert(not self._destroyed, "Cannot create a notification after the UI is destroyed")

    if type(config) == "string" then
        config = {Text = config}
    end
    config = config or {}

    local message = tostring(config.Text or config.Description or "Notification")
    local duration = math.max(1.5, tonumber(config.Duration) or 4.5)
    local icon = tostring(config.Icon or "")
    local hasIcon = icon ~= ""
    local textWidth = hasIcon and 189 or 233
    local bounds = TextService:GetTextSize(
        message,
        16,
        Enum.Font.Roboto,
        Vector2.new(textWidth, 10000)
    )
    local height = math.max(hasIcon and 46 or 35, math.ceil(bounds.Y) + 12)

    self._notificationId += 1
    local frame = make("Frame", {
        Name = "Notification_" .. tostring(self._notificationId),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Position = UDim2.new(1, 270, 1, -(14 + height)),
        Size = UDim2.fromOffset(249, height),
        ZIndex = 50,
    }, self.ScreenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, frame)
    local shadow = make("UIShadow", {
        Name = "UIShadow",
        Color = Color3.new(0, 0, 0),
        Offset = UDim2.fromOffset(0, 0),
        Transparency = 1,
        ZIndex = -1,
    }, frame)
    local textLabel = make("TextLabel", {
        Name = "TextLabel",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        MaxVisibleGraphemes = 0,
        Position = UDim2.fromOffset(hasIcon and 52 or 8, 6),
        Size = UDim2.new(1, hasIcon and -60 or -16, 1, -12),
        Text = message,
        TextColor3 = Color3.fromRGB(176, 176, 176),
        TextSize = 16,
        TextTransparency = 1,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 51,
    }, frame)

    local logo, accent
    if hasIcon then
        logo = make("ImageLabel", {
            Name = "Logo",
            BackgroundTransparency = 1,
            Image = icon,
            ImageTransparency = 1,
            Position = UDim2.new(0, 10, 0.5, -15),
            ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.fromOffset(30, 30),
            ZIndex = 51,
        }, frame)
        make("UICorner", {CornerRadius = UDim.new(0, 6)}, logo)
        accent = make("Frame", {
            Name = "Accent",
            BackgroundColor3 = Color3.fromRGB(120, 200, 150),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(46, 8),
            Size = UDim2.new(0, 2, 1, -16),
            ZIndex = 51,
        }, frame)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, accent)
    end

    local notification = {
        Frame = frame,
        Height = height,
        Shadow = shadow,
        TextLabel = textLabel,
        Logo = logo,
        Accent = accent,
        Closing = false,
    }
    table.insert(self.Notifications, notification)
    self:_ReflowNotifications()

    tween(frame, 0.46, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        BackgroundTransparency = 0,
    })
    tween(shadow, 0.48, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
        Transparency = 0.5,
    })
    tween(textLabel, 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
        TextTransparency = 0,
    })
    if logo then
        tween(logo, 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {ImageTransparency = 0})
        tween(accent, 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = 0.15})
    end

    task.spawn(function()
        task.wait(0.13)
        local graphemes = utf8.len(message) or #message
        local delayPerLetter = math.clamp(1.15 / math.max(graphemes, 1), 0.012, 0.045)
        for visible = 1, graphemes do
            if self._destroyed or notification.Closing or not frame.Parent then
                return
            end
            textLabel.MaxVisibleGraphemes = visible
            task.wait(delayPerLetter)
        end
        if frame.Parent then
            textLabel.MaxVisibleGraphemes = -1
        end
    end)

    task.delay(duration, function()
        self:_DismissNotification(notification)
    end)

    return notification
end

function Library:CreateTab(config)
    assert(type(config) == "table", "CreateTab expects a configuration table")
    assert(not self._destroyed, "Cannot create a tab after the UI is destroyed")

    self._tabCount += 1

    local rowOffset = (self._tabCount - 1) * 38
    local finalIconPosition = UDim2.fromOffset(17, 8 + rowOffset)
    local finalLabelPosition = UDim2.fromOffset(47, 9 + rowOffset)

    local icon = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Image = tostring(config.Icon or ""),
        ImageColor3 = COLORS.Icon,
        ImageTransparency = 1,
        Position = UDim2.fromOffset(9, 8 + rowOffset),
        Size = UDim2.fromOffset(23, 24),
        ZIndex = 4,
    }, self.TabList)

    local labelText = tostring(config.Title or "")
    local descriptionText = tostring(config.Description or "")
    if descriptionText ~= "" then
        labelText ..= " " .. descriptionText
    end

    local label = make("TextLabel", {
        Name = "Label",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(39, 9 + rowOffset),
        Size = UDim2.fromOffset(104, 24),
        Text = labelText,
        TextColor3 = Color3.fromRGB(176, 176, 176),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, self.TabList)

    local button = make("TextButton", {
        Name = "Button",
        Active = false,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 4 + rowOffset),
        Size = UDim2.fromOffset(143, 32),
        Text = "",
        ZIndex = 5,
    }, self.TabList)

    local page = make("ScrollingFrame", {
        Name = descriptionText .. "Page",
        Active = true,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromOffset(0, 0),
        ClipsDescendants = true,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        Position = UDim2.fromOffset(0, 0),
        ScrollBarImageColor3 = Color3.fromRGB(95, 95, 95),
        ScrollBarImageTransparency = 1,
        ScrollBarThickness = 0,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Size = UDim2.fromScale(1, 1),
        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        Visible = false,
        ZIndex = 2,
    }, self.Content)
    make("UIPadding", {
        PaddingBottom = UDim.new(0, 16),
    }, page)

    local fullWidth = config.FullWidth == true
    local leftWidth = fullWidth and 596 or 292
    local leftColumn = make("Frame", {
        Name = "Left",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.fromOffset(leftWidth, 0),
        ZIndex = 2,
    }, page)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, leftColumn)

    local rightColumn = make("Frame", {
        Name = "Right",
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(316, 12),
        Size = UDim2.fromOffset(292, 0),
        Visible = not fullWidth,
        ZIndex = 2,
    }, page)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, rightColumn)

    local component = {
        Icon = icon,
        Label = label,
        Button = button,
        Index = self._tabCount,
        RowOffset = rowOffset,
        Page = page,
        Left = leftColumn,
        Right = rightColumn,
        FullWidth = fullWidth,
        Sections = {},
        LeftCount = 0,
        RightCount = 0,
        Title = tostring(config.Title or ""),
        Description = descriptionText,
        _indent = 0,
        _collapsed = false,
    }
    local function applyFullWidth()
        local fw = page:GetAttribute("DevilFullWidth") == true or component.FullWidth == true
        component.FullWidth = fw
        local w = fw and 596 or 292
        leftColumn.Size = UDim2.fromOffset(w, 0)
        rightColumn.Visible = not fw
        for _, sec in ipairs(component.Sections) do
            if sec.Side ~= "right" then
                sec.Width = w
                if sec.Title then sec.Title.Size = UDim2.fromOffset(w - 27, 24) end
                for _, child in ipairs(sec.Container:GetChildren()) do
                    if child:IsA("GuiObject") and (child.Size.X.Offset == 292 or child.Size.X.Offset == 596) and child.Size.X.Scale == 0 then
                        child.Size = UDim2.fromOffset(w, child.Size.Y.Offset)
                    end
                end
                self:_RecalcSection(sec)
            end
        end
    end
    table.insert(self._connections, page:GetAttributeChangedSignal("DevilFullWidth"):Connect(applyFullWidth))
    table.insert(self._connections, button.Activated:Connect(function()
        if component.NavigationMenu and type(component.NavigationMenu.Toggle) == "function" then
            component.NavigationMenu.Toggle()
        end
        self:SelectTab(component)
    end))
    table.insert(self.Tabs, component)

    local window = self
    function component:CreateSection(sectionConfig)
        return window:CreateSection(self, sectionConfig)
    end
    if #self.Tabs == 1 then
        task.defer(function()
            if not window._destroyed and not window.SelectedTab then
                window:SelectTab(component, true)
            end
        end)
    end

    local entranceDelay = 0.72 + (self._tabCount - 1) * 0.085
    task.delay(entranceDelay, function()
        if self._destroyed or not icon.Parent or not label.Parent then
            return
        end
        local indent = component._indent or 0
        finalIconPosition = UDim2.fromOffset(17 + indent, 8 + component.RowOffset)
        finalLabelPosition = UDim2.fromOffset(47 + indent, 9 + component.RowOffset)

        tween(
            icon,
            0.38,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out,
            {
                ImageTransparency = 0,
                Position = finalIconPosition,
            }
        )
        tween(
            label,
            0.42,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.Out,
            {
                Position = finalLabelPosition,
                TextTransparency = 0,
            }
        )

        task.delay(0.3, function()
            if not self._destroyed and button.Parent then
                button.Active = true
            end
        end)
    end)

    return component
end

function Library:CreateSection(tab, config)
    assert(type(tab) == "table", "CreateSection expects a tab component")
    assert(type(config) == "table", "CreateSection expects a configuration table")
    assert(not self._destroyed, "Cannot create a section after the UI is destroyed")

    local side = string.lower(tostring(config.Side or "Left"))
    local useFull = tab.FullWidth == true or (tab.Page and tab.Page:GetAttribute("DevilFullWidth") == true)
    if useFull then side = "left" end
    local width = useFull and 596 or 292
    local column
    local layoutOrder
    if side == "right" then
        tab.RightCount += 1
        column = tab.Right
        layoutOrder = tab.RightCount * 100
    else
        tab.LeftCount += 1
        column = tab.Left
        layoutOrder = tab.LeftCount * 100
    end

    local section = make("Frame", {
        Name = "Section",
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = layoutOrder,
        Size = UDim2.fromOffset(width, 30),
        ZIndex = 2,
    }, column)

    local icon = make("ImageLabel", {
        Name = "Icon",
        BackgroundTransparency = 1,
        Image = tostring(config.Icon or ""),
        ImageColor3 = COLORS.Icon,
        Position = UDim2.fromOffset(10, 7),
        Size = UDim2.fromOffset(16, 16),
        ZIndex = 3,
    }, section)

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(33, 3),
        Size = UDim2.fromOffset(width - 64, 24),

        Text = tostring(config.Title or "Section"),
        TextColor3 = COLORS.Title,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, section)

    local container = make("Frame", {
        Name = "Components",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 30),
        Size = UDim2.fromOffset(width, 0),
        ZIndex = 3,
    }, section)
    make("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, container)

    local component = {
        Frame = section,
        Icon = icon,
        Title = title,
        Container = container,
        Side = side,
        Tab = tab,
        Width = width,
        Height = 30,
        ComponentsHeight = 0,
        Components = {},
        _watched = {},
        _animatingZero = false,
    }
    local window = self
    local function watchChild(child)
        if not child or not child:IsA("GuiObject") or component._watched[child] then return end
        component._watched[child] = true
        table.insert(window._connections, child:GetPropertyChangedSignal("Size"):Connect(function()
            window:_RecalcSection(component)
        end))
        table.insert(window._connections, child:GetPropertyChangedSignal("Visible"):Connect(function()
            window:_RecalcSection(component)
        end))
    end
    table.insert(self._connections, container.ChildAdded:Connect(function(child)
        watchChild(child)
        window:_RecalcSection(component)
    end))
    table.insert(self._connections, container.ChildRemoved:Connect(function()
        window:_RecalcSection(component)
    end))
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, section)
    make("UIStroke", {Color = Color3.fromRGB(40,40,40), Thickness = 1}, section)
    make("Frame", {Name = "Divider", BackgroundColor3 = Color3.fromRGB(31,31,31),
        BorderSizePixel = 0, Position = UDim2.fromOffset(0,29), Size = UDim2.new(1,0,0,1), ZIndex = 4}, section)
    local fold = make("TextButton", {
        Name = "Fold", Text = "", BackgroundTransparency = 1,
        Size = UDim2.new(1,0,0,30), ZIndex = 5,
    }, section)
    local arrow = make("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(12,12),
        Position = UDim2.new(1,-24,0,9), ZIndex = 6}, fold)
    for _,sign in ipairs({-1,1}) do
        make("Frame", {AnchorPoint = Vector2.new(0.5,0.5), Rotation = sign*40,
            Position = UDim2.fromOffset(6+sign*2.4,6), Size = UDim2.fromOffset(7,1),
            BackgroundColor3 = COLORS.Icon, BorderSizePixel = 0, ZIndex = 7}, arrow)
    end
    table.insert(self._connections, fold.Activated:Connect(function()
        component.Collapsed = not component.Collapsed
        for _,control in ipairs(component.Components) do
            if control.Open then control:SetOpen(false) end
        end
        container.Visible = not component.Collapsed
        arrow.Rotation = component.Collapsed and 180 or 0
        window:_RecalcSection(component)
    end))
    table.insert(tab.Sections, component)

    local window = self
    for _, kind in ipairs({"Toggle", "Slider", "Input", "Button", "Comment", "LargeText", "Dropdown",
        "MultiDropdown", "Paragraph", "Keybind", "ColorPicker"}) do
        component["Create" .. kind] = function(sectionSelf, componentConfig)
            return window["Create" .. kind](window, sectionSelf, componentConfig)
        end
    end
    return component
end

function Library:_RecalcSection(section)
    if self._destroyed or not section or not section.Container then return end
    local width = section.Width or 292
    local total = 0
    local visibleCount = 0
    for _, child in ipairs(section.Container:GetChildren()) do
        if child:IsA("GuiObject") and child.Visible ~= false then
            local h = child.Size.Y.Offset
            if h <= 0 and child.AbsoluteSize and child.AbsoluteSize.Y > 0 then
                h = child.AbsoluteSize.Y
            end
            if h > 0 then
                total += h
                visibleCount += 1
            end
        end
    end
    local spacing = math.max(0, visibleCount - 1) * 2
    section.ComponentsHeight = total
    section.Container.Size = UDim2.fromOffset(width, total + spacing)
    section.Height = section.Collapsed and 30 or 36 + total + spacing
    if not section._animatingZero then
        section.Frame.Size = UDim2.fromOffset(width, section.Height)
    end
end

function Library:_CreateComponentBox(section, height, name)
    height = math.clamp(tonumber(height) or 36, 29, 140)
    local width = section.Width or 292
    local count = #section.Components + 1
    local card = make("Frame", {
        Name = name or "Component",
        Active = true,
        BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        BorderSizePixel = 0,
        LayoutOrder = count,
        Size = UDim2.fromOffset(width, height),
        ZIndex = 4,
    }, section.Container)
    make("UICorner", {CornerRadius = UDim.new(0, 4)}, card)
    local stroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = name == "Button" and Color3.fromRGB(85,85,85) or COLORS.Surface,
        Thickness = 1,
        Transparency = 0.72,
    }, card)

    self:_RecalcSection(section)
    return card, stroke
end

function Library:CreateToggle(section, config)
    assert(type(section) == "table" and section.Container, "CreateToggle expects a section component")
    assert(type(config) == "table", "CreateToggle expects a configuration table")
    assert(not self._destroyed, "Cannot create a toggle after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 29, "Toggle")

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(36, 4),
        Size = UDim2.new(1, -44, 0, 21),

        Text = tostring(config.Title or config.Text or "Toggle"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local offColor = Color3.fromRGB(18,18,18)
    local onColor = Color3.fromRGB(240,240,240)
    local track = make("Frame", {
        Name = "Track", AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(16,16),
        BackgroundColor3 = offColor, BorderSizePixel = 0, ZIndex = 6,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 4)}, track)
    make("UIStroke", {Color = Color3.fromRGB(58,58,58), Thickness = 1}, track)
    make("UIGradient", {Rotation = 90, Color = ColorSequence.new(COLORS.White,Color3.fromRGB(188,188,188))}, track)

    local button = make("TextButton", {
        Name = "Button",
        Active = true,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        ZIndex = 8,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = title,
        Track = track,

        Button = button,
        Section = section,
        Value = false,
        Callback = config.Callback,
        _tweens = {},
    }

    function component:SetValue(value, silent)
        value = value == true
        if self.Value == value and self._initialized and silent then
            return
        end
        self.Value = value
        self._initialized = true

        for _, activeTween in ipairs(self._tweens) do
            activeTween:Cancel()
        end
        table.clear(self._tweens)

        table.insert(self._tweens, tween(track, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
            BackgroundColor3 = value and onColor or offColor,
        }))
        table.insert(self._tweens, tween(title, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
            TextColor3 = value and COLORS.White or Color3.fromRGB(165,165,165),
        }))

        if not silent and type(self.Callback) == "function" then
            local _ok, _err = pcall(self.Callback, value); if not _ok then warn(_err) end
        end
    end

    function component:GetValue()
        return self.Value
    end

    table.insert(self._connections, button.Activated:Connect(function()
        component:SetValue(not component.Value)
    end))
    table.insert(self._connections, button.MouseEnter:Connect(function()
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        })
        tween(stroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.48,
        })
    end))
    table.insert(self._connections, button.MouseLeave:Connect(function()
        tween(card, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        })
        tween(stroke, 0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.72,
        })
    end))

    table.insert(section.Components, component)
    component:SetValue(config.Default == true, true)
    return component
end

function Library:CreateSlider(section, config)
    assert(type(section) == "table" and section.Container, "CreateSlider expects a section component")
    assert(type(config) == "table", "CreateSlider expects a configuration table")
    assert(not self._destroyed, "Cannot create a slider after the UI is destroyed")

    local minimum = tonumber(config.Min) or 0
    local maximum = tonumber(config.Max) or 100
    if maximum <= minimum then
        maximum = minimum + 1
    end
    local increment = math.max(tonumber(config.Increment) or 1, 0.0001)
    local card, stroke = self:_CreateComponentBox(section, 49, "Slider")
    card.BackgroundTransparency = 0
    stroke.Enabled = true

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 3),
        Size = UDim2.fromOffset(235, 20),

        Text = tostring(config.Title or config.Text or "Slider"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local track = make("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Color3.fromRGB(43, 43, 43),
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Position = UDim2.fromOffset(14, 34),
        Size = UDim2.fromOffset(264, 5),

        ZIndex = 6,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)

    local fill = make("Frame", {
        Name = "Fill",
        BackgroundColor3 = Color3.fromRGB(123, 123, 123),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        ZIndex = 7,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    local valueBox = make("TextBox", {
        Name = "Value",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(246, 2),
        Size = UDim2.fromOffset(34, 22),
        Text = "0",
        TextColor3 = Color3.fromRGB(166, 166, 166),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 10,
    }, card)

    local handle = make("Frame", {
        Name = "Handle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(235, 235, 235),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(10, 13),
        Visible = false,
        ZIndex = 8,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(0, 2)}, handle)
    local handleShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 5),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(1, 1),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.68,
        ZIndex = -1,
    }, handle)

    local hitbox = make("TextButton", {
        Name = "Hitbox",
        Active = true,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(6, 23),
        Size = UDim2.fromOffset(280, 26),

        Text = "",
        ZIndex = 9,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = title,
        Track = track,
        Knob = handle,
        KnobCenter = fill,
        KnobShadow = handleShadow,
        Hitbox = hitbox,
        ValueBox = valueBox,
        Section = section,
        NoBox = false,
        Min = minimum,
        Max = maximum,
        Increment = increment,
        Value = minimum,
        Callback = config.Callback,
        _valueTweens = {},
    }

    local function valueToAlpha(value)
        return math.clamp((value - minimum) / (maximum - minimum), 0, 1)
    end

    local decimals = 0
    local decimalTest = increment
    while decimals < 4 and math.abs(decimalTest - math.floor(decimalTest + 0.5)) > 0.000001 do
        decimalTest *= 10
        decimals += 1
    end
    local function formatValue(value)
        return string.format("%." .. tostring(decimals) .. "f", value)
    end

    function component:SetValue(value, silent, instant)
        value = math.clamp(tonumber(value) or minimum, minimum, maximum)
        value = minimum + math.floor(((value - minimum) / increment) + 0.5) * increment
        value = math.clamp(value, minimum, maximum)
        if self._initialized and self.Value == value and silent then
            return
        end
        self._initialized = true
        self.Value = value
        valueBox.Text = formatValue(value)

        for _, activeTween in ipairs(self._valueTweens) do
            activeTween:Cancel()
        end
        table.clear(self._valueTweens)

        local alpha = valueToAlpha(value)
        local fillSize = UDim2.fromScale(alpha, 1)
        local handlePosition = UDim2.fromScale(alpha, 0.5)
        if instant then
            fill.Size = fillSize
            handle.Position = handlePosition
        else
            table.insert(self._valueTweens, tween(fill, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                Size = fillSize,
            }))
            table.insert(self._valueTweens, tween(handle, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                Position = handlePosition,
            }))
        end

        if not silent and type(self.Callback) == "function" then
            local _ok, _err = pcall(self.Callback, value); if not _ok then warn(_err) end
        end
    end

    function component:GetValue()
        return self.Value
    end

    function component:SetRange(newMinimum, newMaximum, silent)
        newMinimum = tonumber(newMinimum) or minimum
        newMaximum = tonumber(newMaximum) or maximum
        if newMaximum <= newMinimum then
            newMaximum = newMinimum + increment
        end
        minimum = newMinimum
        maximum = newMaximum
        self.Min = minimum
        self.Max = maximum
        self._initialized = false
        self:SetValue(self.Value, silent == true, false)
    end

    function component:SetMin(newMinimum, silent)
        self:SetRange(newMinimum, maximum, silent)
    end

    function component:SetMax(newMaximum, silent)
        self:SetRange(minimum, newMaximum, silent)
    end

    local dragging = false
    local dragType = nil
    local fillColorTween = nil
    local function setInteracting(interacting)
        if fillColorTween then
            fillColorTween:Cancel()
        end
        fillColorTween = tween(fill, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = interacting
                and Color3.fromRGB(205, 205, 205)
                or Color3.fromRGB(123, 123, 123),
        })
    end
    local function updateFromX(x, instant)
        if track.AbsoluteSize.X <= 0 then
            return
        end
        local alpha = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        component:SetValue(minimum + (maximum - minimum) * alpha, false, instant)
    end

    table.insert(self._connections, hitbox.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        dragging = true
        dragType = input.UserInputType
        setInteracting(true)
        updateFromX(input.Position.X, false)
    end))
    table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        local mouseMove = dragType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        local touchMove = dragType == Enum.UserInputType.Touch
            and input.UserInputType == Enum.UserInputType.Touch
        if mouseMove or touchMove then
            updateFromX(input.Position.X, true)
        end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if dragging and input.UserInputType == dragType then
            dragging = false
            dragType = nil
            setInteracting(false)
        end
    end))
    table.insert(self._connections, hitbox.MouseEnter:Connect(function()
        tween(track, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(51, 51, 51),
        })
    end))
    table.insert(self._connections, hitbox.MouseLeave:Connect(function()
        tween(track, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(43, 43, 43),
        })
    end))
    table.insert(self._connections, valueBox.Focused:Connect(function()
        setInteracting(true)
        tween(valueBox, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextColor3 = Color3.fromRGB(235, 235, 235),
        })
    end))
    table.insert(self._connections, valueBox.FocusLost:Connect(function()
        setInteracting(false)
        local typed = tonumber((string.gsub(valueBox.Text, ",", ".")))
        if typed then
            component:SetValue(typed, false, false)
            valueBox.Text = formatValue(component.Value)
        else
            valueBox.Text = formatValue(component.Value)
        end
        tween(valueBox, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextColor3 = Color3.fromRGB(166, 166, 166),
        })
    end))

    table.insert(section.Components, component)
    component:SetValue(tonumber(config.Default) or minimum, true, true)
    return component
end

function Library:CreateInput(section, config)
    assert(type(section) == "table" and section.Container, "CreateInput expects a section component")
    assert(type(config) == "table", "CreateInput expects a configuration table")
    assert(not self._destroyed, "Cannot create an input after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 36, "Input")
    card.ClipsDescendants = true
    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.fromOffset(94, 20),
        Text = tostring(config.Title or config.Name or "Input"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local inputFrame = make("Frame", {
        Name = "InputArea",
        BackgroundColor3 = Color3.fromRGB(18, 18, 18),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(116, 5),
        Size = UDim2.fromOffset(164, 26),
        ZIndex = 7,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, inputFrame)

    local textBox = make("TextBox", {
        Name = "TextBox",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClearTextOnFocus = false,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        PlaceholderColor3 = Color3.fromRGB(91, 91, 91),
        PlaceholderText = tostring(config.Placeholder or "Type here..."),
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromScale(1, 1),
        Text = tostring(config.Default or ""),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.None,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 8,
    }, inputFrame)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, 9),
        PaddingRight = UDim.new(0, 9),
    }, textBox)
    local inputStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(45, 45, 45),
        Thickness = 1,
        Transparency = 0.75,
    }, inputFrame)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = title,
        InputArea = inputFrame,
        TextBox = textBox,
        Section = section,
        Value = textBox.Text,
        Callback = config.Callback,
    }

    function component:SetValue(value, silent)
        value = tostring(value or "")
        self.Value = value
        textBox.Text = value
        if not silent and type(self.Callback) == "function" then
            local _ok, _err = pcall(self.Callback, value); if not _ok then warn(_err) end
        end
    end

    function component:GetValue()
        return self.Value
    end

    table.insert(self._connections, textBox.Focused:Connect(function()
        tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        })
        tween(inputStroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Color = Color3.fromRGB(82, 82, 82),
            Transparency = 0.35,
        })
    end))
    table.insert(self._connections, textBox.FocusLost:Connect(function()
        component:SetValue(textBox.Text)
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        })
        tween(inputStroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Color = Color3.fromRGB(45, 45, 45),
            Transparency = 0.75,
        })
    end))

    table.insert(section.Components, component)
    return component
end

function Library:CreateButton(section, config)
    assert(type(section) == "table" and section.Container, "CreateButton expects a section component")
    assert(type(config) == "table", "CreateButton expects a configuration table")
    assert(not self._destroyed, "Cannot create a button after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 36, "Button")
    local button = make("TextButton", {
        Name = "Button",
        Active = true,
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -24, 1, 0),
        Text = tostring(config.Name or config.Title or "Button"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 7,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = button,
        Button = button,
        Section = section,
        Callback = config.Callback,
    }

    function component:SetName(name)
        button.Text = tostring(name or "Button")
    end

    table.insert(self._connections, button.Activated:Connect(function()
        tween(card, 0.08, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        })
        task.delay(0.09, function()
            if not self._destroyed and card.Parent then
                tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
                    BackgroundColor3 = Color3.fromRGB(17, 17, 17),
                })
            end
        end)
        if type(component.Callback) == "function" then
            task.spawn(component.Callback)
        end
    end))
    table.insert(self._connections, button.MouseEnter:Connect(function()
        tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(17, 17, 17),
        })
        tween(stroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.46,
        })
    end))
    table.insert(self._connections, button.MouseLeave:Connect(function()
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        })
        tween(stroke, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            Transparency = 0.72,
        })
    end))

    table.insert(section.Components, component)
    return component
end

function Library:CreateComment(section, config)
    assert(type(section) == "table" and section.Container, "CreateComment expects a section component")
    assert(type(config) == "table", "CreateComment expects a configuration table")
    assert(not self._destroyed, "Cannot create a comment after the UI is destroyed")

    local card, stroke = self:_CreateComponentBox(section, 34, "Comment")

    local textLabel = make("TextLabel", {
        Name = "Text",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(1, -24, 0, 20),
        Text = tostring(config.Text or config.Name or "Comment"),
        TextColor3 = Color3.fromRGB(130, 130, 130),
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = textLabel,
        Text = textLabel,
        Section = section,
        NoBox = false,
    }

    function component:SetText(text)
        textLabel.Text = tostring(text or "")
    end

    table.insert(section.Components, component)
    return component
end

function Library:CreateLargeText(section, config)
    assert(type(section) == "table" and section.Container, "CreateLargeText expects a section component")
    assert(type(config) == "table", "CreateLargeText expects a configuration table")
    assert(not self._destroyed, "Cannot create large text after the UI is destroyed")

    local currentHeight = 36
    local secWidth = section.Width or 292
    local innerWidth = secWidth - 24
    local card, stroke = self:_CreateComponentBox(section, currentHeight, "LargeText")
    local textLabel = make("TextLabel", {
        Name = "Text",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Regular,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 9),
        Size = UDim2.fromOffset(innerWidth, 18),
        Text = tostring(config.Text or "Large text"),
        TextColor3 = Color3.fromRGB(145, 145, 145),
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 6,
    }, card)

    local component = {
        Card = card,
        Stroke = stroke,
        Title = textLabel,
        Text = textLabel,
        Section = section,
        NoBox = false,
        Height = currentHeight,
    }

    local winRef = self
    local function resizeToText()
        local w = section.Width or 292
        local iw = w - 24
        local bounds = TextService:GetTextSize(
            textLabel.Text,
            textLabel.TextSize,
            Enum.Font.Roboto,
            Vector2.new(iw, 10000)
        )
        local newHeight = math.max(36, math.ceil(bounds.Y) + 18)
        if newHeight == currentHeight then
            textLabel.Size = UDim2.fromOffset(iw, newHeight - 18)
            return
        end
        currentHeight = newHeight
        component.Height = newHeight
        card.Size = UDim2.fromOffset(w, newHeight)
        textLabel.Size = UDim2.fromOffset(iw, newHeight - 18)
        winRef:_RecalcSection(section)
    end

    function component:SetText(text)
        textLabel.Text = tostring(text or "")
        resizeToText()
    end

    table.insert(section.Components, component)
    resizeToText()
    return component
end

function Library:_ResizeComponent(section, card, newHeight)
    local width = section.Width or 292
    if card.Size.Y.Offset ~= newHeight or card.Size.X.Offset ~= width then
        card.Size = UDim2.fromOffset(width, newHeight)
    end
    self:_RecalcSection(section)
end

local function regularFont(weight)
    return Font.new("rbxasset://fonts/families/Roboto.json", weight or Enum.FontWeight.Regular, Enum.FontStyle.Normal)
end

-- ScreenGui coordinates are pixels. The menu's children use the panel's logical units.
local DOCK_WIDTH, DOCK_GAP, DOCK_MARGIN = 212, 9, 8
local function dockLayout(view, left, panelWidth, fieldY, scale, height, side)
    local width = DOCK_WIDTH * scale
    local gap = DOCK_GAP * scale
    local rightSpace = view.X - left - panelWidth
    if not side then
        side = (rightSpace >= width + gap + DOCK_MARGIN or rightSpace >= left) and 1 or -1
    end
    local minLeft = DOCK_MARGIN + (side == -1 and width + gap or 0)
    local maxLeft = view.X - DOCK_MARGIN - panelWidth - (side == 1 and width + gap or 0)
    local target = math.clamp(left, minLeft, math.max(minLeft, maxLeft))
    local x = side == 1 and target + panelWidth + gap or target - gap - width
    local pixels = math.min(height * scale, math.max(1, view.Y - DOCK_MARGIN * 2))
    local y = math.clamp(fieldY, DOCK_MARGIN, math.max(DOCK_MARGIN, view.Y - DOCK_MARGIN - pixels))
    return side, target - left, x, y, pixels / scale
end

function Library:CreateDropdown(section, config)
    assert(type(section) == "table" and section.Container, "CreateDropdown expects a section component")
    assert(type(config) == "table", "CreateDropdown expects a configuration table")
    assert(not self._destroyed, "Cannot create a dropdown after the UI is destroyed")

    local window = self
    local multi = config.Multi == true
    local ROW, MAX_LIST = 29, 232
    local card, stroke = self:_CreateComponentBox(section, 54, "Dropdown")
    local field = make("Frame", {
        Name = "Field", BackgroundColor3 = Color3.fromRGB(20,20,20), BorderSizePixel = 0,
        Position = UDim2.fromOffset(11,23), Size = UDim2.new(1,-22,0,26), ZIndex = 5,
    }, card)
    make("UIStroke", {Color = Color3.fromRGB(37,37,37), Thickness = 1}, field)
    make("UICorner", {CornerRadius = UDim.new(0,3)}, field)

    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(11, 1), Size = UDim2.new(1,-22,0,20),
        Text = tostring(config.Title or config.Text or "Dropdown"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, card)
    local summary = make("TextLabel", {
        Name = "Summary", BackgroundTransparency = 1, FontFace = regularFont(),
        Position = UDim2.fromOffset(20, 26), Size = UDim2.new(1,-56,0,20),
        Text = "None", TextColor3 = Color3.fromRGB(202,202,202), TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,


    }, card)
    local arrow = make("Frame", {
        Name = "Arrow", BackgroundTransparency = 1,
        Position = UDim2.new(1,-34,0,29), Size = UDim2.fromOffset(14,14), ZIndex = 7,
    }, card)
    for _, spec in ipairs({{0.35, 45}, {0.65, -45}}) do
        local bar = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(155, 155, 155),
            BorderSizePixel = 0, Position = UDim2.fromScale(spec[1], 0.5), Rotation = spec[2],
            Size = UDim2.fromOffset(7, 2), ZIndex = 8,
        }, arrow)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)
    end
    local headerButton = make("TextButton", {
        Name = "HeaderButton", Active = true, AutoButtonColor = false, BackgroundTransparency = 1,
        BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Text = "", ZIndex = 9,
    }, card)

    local popup = make("Frame", {
        Name = "DropdownPopup", Active = true, BackgroundColor3 = Color3.fromRGB(13, 13, 13),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true,
        Size = UDim2.fromOffset(DOCK_WIDTH, 0), Visible = false, ZIndex = 100,
    }, self.ScreenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, popup)
    local popupScale = make("UIScale", {Scale = self.Scale}, popup)
    local popupStroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(38, 38, 38),
        Thickness = 1, Transparency = 1,
    }, popup)
    local popupShadow = make("UIShadow", {
        Name = "UIShadow", BlurRadius = UDim.new(0, 18), Color = Color3.new(0, 0, 0), Enabled = true,
        Inset = false, Mode = "Shape", Offset = UDim2.fromOffset(0, 2),
        ShowBehindParent = true, Spread = UDim2.fromOffset(0, 0), Transparency = 1, ZIndex = -1,
    }, popup)

    local search = make("TextBox", {
        Name = "Search", BackgroundColor3 = Color3.fromRGB(20, 20, 20), BackgroundTransparency = 0,
        BorderSizePixel = 0, ClearTextOnFocus = false, FontFace = regularFont(),
        PlaceholderColor3 = Color3.fromRGB(95, 95, 95), PlaceholderText = "Search...",
        Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 26), Text = "",
        TextColor3 = Color3.fromRGB(200, 200, 200), TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left, Visible = false, ZIndex = 102,
    }, popup)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, search)
    make("UIPadding", {PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9)}, search)

    local list = make("ScrollingFrame", {
        Name = "Options", Active = true, AutomaticCanvasSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, 0, 1, 0),
        ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70), ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 101,
    }, popup)
    make("UIListLayout", {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, list)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6),
    }, list)

    local component = {
        Card = card, Stroke = stroke, Title = title, ValueBox = summary, Arrow = arrow,
        HeaderButton = headerButton, Popup = popup, PopupStroke = popupStroke, PopupShadow = popupShadow,
        Section = section, Options = {}, Multi = multi, Entries = {}, Open = false,
        Callback = config.Callback, Placeholder = config.Placeholder,
    }
    local selected = {}
    local lookup = {}
    local popupHeight = 0

    local function isSelected(name)
        return table.find(selected, name) ~= nil
    end

    local function paintRow(name)
        local entry = component.Entries[name]
        if not entry then return end
        local chosen = isSelected(name)
        tween(entry.Row, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            BackgroundTransparency = chosen and 0.68 or 1,
        })
        tween(entry.Label, 0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
            TextColor3 = chosen and Color3.fromRGB(215, 215, 215) or Color3.fromRGB(160, 160, 160),
        })
        if entry.Check then
            entry.Check.BackgroundTransparency = chosen and 0 or 1
        end
    end

    local function updateSummary()
        if #selected == 0 then
            summary.Text = tostring(component.Placeholder or "None")
        else
            summary.Text = table.concat(selected, ", ")
        end
    end

    local function currentValue()
        if multi then return table.clone(selected) end
        return selected[1]
    end

    local function fire(silent)
        updateSummary()
        if not silent and type(component.Callback) == "function" then
            local _ok, _err = pcall(component.Callback, currentValue()); if not _ok then warn(_err) end
        end
    end

    local function applyFilter()
        local query = string.lower(search.Text)
        for name, entry in pairs(component.Entries) do
            entry.Row.Visible = query == "" or string.find(string.lower(name), query, 1, true) ~= nil
        end
        list.CanvasPosition = Vector2.zero
    end

    local function layoutPopup()
        local useSearch = #component.Options > 6
        search.Visible = useSearch
        local top = useSearch and 36 or 0
        list.Position = UDim2.fromOffset(0, top)
        list.Size = UDim2.new(1, 0, 1, -top)
        popupHeight = math.min(#component.Options * (ROW) + 8, MAX_LIST) + top
        if #component.Options == 0 then popupHeight = 34 end
    end

    local function rebuild(options)
        for _, entry in pairs(component.Entries) do
            entry.Row:Destroy()
        end
        table.clear(component.Entries)
        table.clear(lookup)
        component.Options = {}
        for _, option in ipairs(type(options) == "table" and options or {}) do
            local name = tostring(option)
            if not lookup[name] then
                lookup[name] = true
                table.insert(component.Options, name)
            end
        end
        for index, name in ipairs(component.Options) do
            local row = make("TextButton", {
                Name = "Option", Active = true, AutoButtonColor = false,
                BackgroundColor3 = Color3.fromRGB(26, 26, 26), BackgroundTransparency = 1,
                BorderSizePixel = 0, LayoutOrder = index, Size = UDim2.new(1, -2, 0, 27),
                Text = "", ZIndex = 102,
            }, list)
            make("UICorner", {CornerRadius = UDim.new(0, 6)}, row)
            local label = make("TextLabel", {
                Name = "Label", BackgroundTransparency = 1, FontFace = regularFont(),
                Position = UDim2.fromOffset(multi and 28 or 10, 3), Size = UDim2.new(1, multi and -38 or -20, 1, -6),
                Text = name, TextColor3 = Color3.fromRGB(160, 160, 160), TextSize = 13,
                TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 103,
            }, row)
            local check
            if multi then
                local box = make("Frame", {
                    BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 7),
                    Size = UDim2.fromOffset(13, 13), ZIndex = 103,
                }, row)
                make("UICorner", {CornerRadius = UDim.new(0, 3)}, box)
                make("UIStroke", {Color = Color3.fromRGB(90, 90, 90), Thickness = 1}, box)
                check = make("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(210, 210, 210),
                    BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(7, 7), ZIndex = 104,
                }, box)
                make("UICorner", {CornerRadius = UDim.new(0, 2)}, check)
            end
            local entry = {Row = row, Label = label, Check = check}
            component.Entries[name] = entry
            table.insert(window._connections, row.Activated:Connect(function()
                if multi then
                    local position = table.find(selected, name)
                    if position then table.remove(selected, position) else table.insert(selected, name) end
                    paintRow(name)
                    fire(false)
                else
                    if selected[1] == name then
                        component:SetOpen(false)
                        return
                    end
                    local previous = selected[1]
                    selected[1] = name
                    if previous then paintRow(previous) end
                    paintRow(name)
                    fire(false)
                    component:SetOpen(false)
                end
            end))
            table.insert(window._connections, row.MouseEnter:Connect(function()
                if not isSelected(name) then
                    tween(row, 0.12, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = 0.86})
                end
            end))
            table.insert(window._connections, row.MouseLeave:Connect(function()
                tween(row, 0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
                    BackgroundTransparency = isSelected(name) and 0.68 or 1,
                })
            end))
            paintRow(name)
        end
        layoutPopup()
        applyFilter()
    end

    function component:GetValue()
        return currentValue()
    end
    function component:GetValues()
        return table.clone(selected)
    end

    function component:SetValue(value, silent)
        local previous = table.clone(selected)
        table.clear(selected)
        if multi then
            if type(value) == "table" then
                for key, item in pairs(value) do
                    local name = type(key) == "number" and tostring(item) or (item == true and tostring(key) or nil)
                    if name and not table.find(selected, name) then table.insert(selected, name) end
                end
            elseif value ~= nil then
                table.insert(selected, tostring(value))
            end
        elseif type(value) == "table" then
            if value[1] ~= nil then selected[1] = tostring(value[1]) end
        elseif value ~= nil then
            selected[1] = tostring(value)
        end
        for _, name in ipairs(previous) do paintRow(name) end
        for _, name in ipairs(selected) do paintRow(name) end
        fire(silent)
    end
    component.SetValues = component.SetValue

    local panel, screen = window.Window, window.ScreenGui
    local side, savedPosition, updating
    local function placePopup()
        if not component.Open or updating or window._destroyed then return end
        local view, origin = screen.AbsoluteSize, screen.AbsolutePosition
        local scale = window.WindowScale.Scale
        if view.X <= 0 or view.Y <= 0 or scale <= 0 then return end
        updating = true
        local direction, dx, x, y, h = dockLayout(view, panel.AbsolutePosition.X - origin.X,
            panel.AbsoluteSize.X, field.AbsolutePosition.Y - origin.Y, scale, popupHeight, side)
        side = direction
        if math.abs(dx) > 0.5 then
            local pos = panel.Position
            panel.Position = UDim2.new(pos.X.Scale, pos.X.Offset + dx, pos.Y.Scale, pos.Y.Offset)
        end
        popupScale.Scale = scale
        popup.Position = UDim2.fromOffset(x, y)
        popup.Size = UDim2.fromOffset(DOCK_WIDTH, h)
        updating = false
    end

    function component:SetOptions(options)
        rebuild(options)
        for index = #selected, 1, -1 do
            if not lookup[selected[index]] then table.remove(selected, index) end
        end
        for _, name in ipairs(selected) do paintRow(name) end
        updateSummary()
        placePopup()
    end
    component.Refresh = component.SetOptions

    function component:SetOpen(open)
        open = open == true
        if self.Open == open then return end
        if open and window._openDropdown then window._openDropdown:SetOpen(false) end
        self.Open = open
        if open then
            window._openDropdown = self
            savedPosition, side = panel.Position, nil
            search.Text = ""
            applyFilter()
            if window._fitDock then window._fitDock(DOCK_WIDTH + DOCK_GAP, DOCK_MARGIN) end
            placePopup()
            popup.Visible = true
            popup.BackgroundTransparency = 1
            tween(popup, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {BackgroundTransparency = 0})
            tween(popupStroke, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = 0.55})
            tween(popupShadow, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = 0.5})
            tween(arrow, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Rotation = 180})
            return
        end
        search:ReleaseFocus()
        window._openDropdown = nil
        if savedPosition then panel.Position = savedPosition end
        savedPosition, side = nil, nil
        if window._fitDock then window._fitDock(nil) end
        popup.Visible = false
        tween(popupStroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {Transparency = 1})
        tween(popupShadow, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {Transparency = 1})
        tween(arrow, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Rotation = 0})
    end

    local function pointInside(guiObject, point)
        local position, size = guiObject.AbsolutePosition, guiObject.AbsoluteSize
        return point.X >= position.X and point.X <= position.X + size.X
            and point.Y >= position.Y and point.Y <= position.Y + size.Y
    end

    table.insert(self._connections, search:GetPropertyChangedSignal("Text"):Connect(applyFilter))
    table.insert(self._connections, headerButton.Activated:Connect(function()
        component:SetOpen(not component.Open)
    end))
    table.insert(self._connections, headerButton.MouseEnter:Connect(function()
        tween(card, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundColor3 = Color3.fromRGB(17, 17, 17)})
    end))
    table.insert(self._connections, headerButton.MouseLeave:Connect(function()
        tween(card, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundColor3 = Color3.fromRGB(13, 13, 13)})
    end))
    -- Wait for release so restoring the panel cannot move a button away from the pointer mid-click.
    local outsidePress
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input)
        if not component.Open then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local point = Vector2.new(input.Position.X, input.Position.Y)
        if not pointInside(card, point) and not pointInside(popup, point) then outsidePress = input end
    end))
    table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
        if input ~= outsidePress then return end
        outsidePress = nil
        if component.Open then component:SetOpen(false) end
    end))
    for _, source in ipairs({field, panel, screen}) do
        for _, property in ipairs({"AbsolutePosition", "AbsoluteSize"}) do
            table.insert(self._connections, source:GetPropertyChangedSignal(property):Connect(placePopup))
        end
    end

    table.insert(section.Components, component)
    rebuild(config.Options)
    component:SetValue(config.Default, true)
    return component
end

function Library:CreateMultiDropdown(section, config)
    config = table.clone(config or {})
    config.Multi = true
    return self:CreateDropdown(section, config)
end

function Library:CreateParagraph(section, config)
    assert(type(section) == "table" and section.Container, "CreateParagraph expects a section component")
    config = config or {}
    local card, stroke = self:_CreateComponentBox(section, 36, "Paragraph")
    local titleText = tostring(config.Title or config.Name or "")
    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(268, 18), Text = titleText,
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, card)
    local body = make("TextLabel", {
        Name = "Description", BackgroundTransparency = 1, FontFace = regularFont(),
        Position = UDim2.fromOffset(12, 28), Size = UDim2.fromOffset(268, 16),
        Text = tostring(config.Description or config.Content or config.Text or ""),
        TextColor3 = Color3.fromRGB(135, 135, 135), TextSize = 13, TextWrapped = true, RichText = true,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 6,
    }, card)
    local component = {Card = card, Stroke = stroke, Title = title, ValueBox = body, Section = section, NoBox = false}
    local window = self

    local function resize()
        local w = section.Width or 292
        local hasTitle = title.Text ~= ""
        title.Visible = hasTitle
        local top = hasTitle and 28 or 9
        body.Position = UDim2.fromOffset(12, top)
        local plain = string.gsub(body.Text, "<[^>]+>", "")
        local bounds = TextService:GetTextSize(plain, 13, Enum.Font.Roboto, Vector2.new(w - 30, 10000))
        local textHeight = body.Text == "" and 0 or math.ceil(bounds.Y) + 2
        body.Size = UDim2.fromOffset(w - 24, textHeight)
        window:_ResizeComponent(section, card, math.max(36, top + textHeight + 9))
    end

    function component:SetDescription(text)
        body.Text = tostring(text or "")
        resize()
    end
    function component:SetTitle(text)
        title.Text = tostring(text or "")
        resize()
    end
    function component:GetValue()
        return body.Text
    end
    component.SetValue = component.SetDescription

    table.insert(section.Components, component)
    resize()
    return component
end

function Library:CreateKeybind(section, config)
    assert(type(section) == "table" and section.Container, "CreateKeybind expects a section component")
    config = config or {}
    local card, stroke = self:_CreateComponentBox(section, 36, "Keybind")
    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(170, 20),
        Text = tostring(config.Title or config.Name or "Keybind"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, card)
    local keyButton = make("TextButton", {
        Name = "Key", AnchorPoint = Vector2.new(1, 0.5), AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(22, 22, 22), BorderSizePixel = 0, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(92, 24), Text = "None",
        TextColor3 = Color3.fromRGB(170, 170, 170), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 8,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, keyButton)

    local component = {Card = card, Stroke = stroke, Title = title, ValueBox = keyButton, Section = section,
        Value = nil, Callback = config.Callback, OnPressed = config.OnPressed}
    local capturing = false

    function component:SetValue(value, silent)
        local name = typeof(value) == "EnumItem" and value.Name or (value ~= nil and tostring(value) or nil)
        if name then
            local ok, key = pcall(function() return Enum.KeyCode[name] end)
            if not ok or not key then return end
        end
        self.Value = name
        keyButton.Text = name or "None"
        if not silent and type(self.Callback) == "function" then local _ok, _err = pcall(self.Callback, name); if not _ok then warn(_err) end end
    end
    function component:GetValue()
        return self.Value
    end

    table.insert(self._connections, keyButton.Activated:Connect(function()
        capturing = not capturing
        keyButton.Text = capturing and "..." or (component.Value or "None")
    end))
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if capturing then
            capturing = false
            if input.KeyCode == Enum.KeyCode.Escape then
                keyButton.Text = component.Value or "None"
            else
                component:SetValue(input.KeyCode)
            end
            return
        end
        if processed or UserInputService:GetFocusedTextBox() then return end
        if component.Value and input.KeyCode.Name == component.Value and type(component.OnPressed) == "function" then
            task.spawn(component.OnPressed)
        end
    end))

    table.insert(section.Components, component)
    component:SetValue(config.Default, true)
    return component
end

function Library:CreateColorPicker(section, config)
    assert(type(section) == "table" and section.Container, "CreateColorPicker expects a section component")
    config = config or {}
    local palette = {
        Color3.fromRGB(255, 255, 255), Color3.fromRGB(237, 66, 69), Color3.fromRGB(250, 166, 26),
        Color3.fromRGB(254, 231, 92), Color3.fromRGB(87, 242, 135), Color3.fromRGB(88, 101, 242),
        Color3.fromRGB(235, 69, 158), Color3.fromRGB(0, 0, 0),
    }
    local card, stroke = self:_CreateComponentBox(section, 36, "ColorPicker")
    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(200, 20),
        Text = tostring(config.Title or config.Name or "Color"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
    }, card)
    local swatch = make("TextButton", {
        Name = "Swatch", AnchorPoint = Vector2.new(1, 0.5), AutoButtonColor = false, BorderSizePixel = 0,
        Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(38, 20), Text = "", ZIndex = 8,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, swatch)
    make("UIStroke", {Color = Color3.fromRGB(60, 60, 60), Thickness = 1}, swatch)
    local component = {Card = card, Stroke = stroke, Title = title, Section = section, Callback = config.Callback}
    local index = 1

    function component:SetValue(color, silent)
        if typeof(color) ~= "Color3" then return end
        self.Value = color
        swatch.BackgroundColor3 = color
        if not silent and type(self.Callback) == "function" then local _ok, _err = pcall(self.Callback, color); if not _ok then warn(_err) end end
    end
    function component:GetValue()
        return self.Value
    end
    table.insert(self._connections, swatch.Activated:Connect(function()
        index = index % #palette + 1
        component:SetValue(palette[index])
    end))

    table.insert(section.Components, component)
    component:SetValue(typeof(config.Default) == "Color3" and config.Default or palette[1], true)
    return component
end

function Library:_AnimateSections(tab)
    self._sectionAnimationGeneration += 1
    local generation = self._sectionAnimationGeneration
    local startDelay = self._windowReady and 0.03 or 0.72

    tab.Page.CanvasPosition = Vector2.zero

    for _, section in ipairs(tab.Sections) do
        section._animatingZero = true
        section.Frame.Size = UDim2.fromOffset(section.Width or 292, 0)
        section.Icon.ImageTransparency = 1
        section.Title.TextTransparency = 1
        for _, component in ipairs(section.Components) do
            component.Card.BackgroundTransparency = 1
            component.Stroke.Transparency = 1
            component.Title.TextTransparency = 1
            if component.Track then
                component.Track.BackgroundTransparency = 1
            end
            if component.Knob then
                component.Knob.BackgroundTransparency = 1
            end
            if component.KnobCenter then
                component.KnobCenter.BackgroundTransparency = 1
            end
            if component.KnobShadow then
                component.KnobShadow.Transparency = 1
            end
            if component.ValueBox then
                component.ValueBox.TextTransparency = 1
            end
        end
    end

    for index, section in ipairs(tab.Sections) do
        task.delay(startDelay + (index - 1) * 0.075, function()
            if self._destroyed
                or generation ~= self._sectionAnimationGeneration
                or self.SelectedTab ~= tab
                or not section.Frame.Parent then
                return
            end

            section._animatingZero = false
            tween(
                section.Frame,
                0.38,
                Enum.EasingStyle.Quint,
                Enum.EasingDirection.Out,
                {
                    Size = UDim2.fromOffset(section.Width or 292, section.Height),
                }
            )
            tween(
                section.Icon,
                0.28,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out,
                {ImageTransparency = 0}
            )
            tween(
                section.Title,
                0.3,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out,
                {TextTransparency = 0}
            )
            for componentIndex, child in ipairs(section.Components) do
                task.delay((componentIndex - 1) * 0.045, function()
                    if self._destroyed or generation ~= self._sectionAnimationGeneration then
                        return
                    end
                    tween(child.Card, 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                        BackgroundTransparency = child.NoBox and 1 or 0,
                    })
                    tween(child.Stroke, 0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                        Transparency = child.NoBox and 1 or 0.72,
                    })
                    tween(child.Title, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                        TextTransparency = 0,
                    })
                    if child.Track then
                        tween(child.Track, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0,
                        })
                    end
                    if child.Knob then
                        tween(child.Knob, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0,
                        })
                    end
                    if child.KnobCenter then
                        tween(child.KnobCenter, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            BackgroundTransparency = 0,
                        })
                    end
                    if child.KnobShadow then
                        tween(child.KnobShadow, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            Transparency = 0.72,
                        })
                    end
                    if child.ValueBox then
                        tween(child.ValueBox, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
                            TextTransparency = 0,
                        })
                    end
                end)
            end
        end)
    end
end

function Library:MountCategories(tab, entries)
    local group = make("Frame", {
        Name = "Categories", BackgroundColor3 = COLORS.Panel, BorderSizePixel = 0,
        Position = UDim2.fromOffset(171,11), Size = UDim2.fromOffset(0,30), ZIndex = 6,
    }, self.Topbar)
    make("UICorner", {CornerRadius = UDim.new(0,5)}, group)
    make("UIStroke", {Color = Color3.fromRGB(32,32,34), Thickness = 1}, group)
    local paintButtons = {}
    local function activate(index)
        for i,entry in ipairs(entries) do
            local section = entry[2]
            if i ~= index then
                for _,control in ipairs(section.Components) do
                    if control.Open then control:SetOpen(false) end
                end
            end
            section.Frame.Visible = i == index
            paintButtons[i](i == index)
        end
        tab.Page.CanvasPosition = Vector2.zero
    end
    local x = 2
    for i,entry in ipairs(entries) do
        local button, paint = navigationButton(self, group, entry[1], entry.caption or entry[1],
            entry.icon, x,2,entry.width,26,12)
        paintButtons[i] = paint
        x += entry.width + 2
        table.insert(self._connections, button.Activated:Connect(function() activate(i) end))
    end
    group.Size = UDim2.fromOffset(x,30)
    group.Visible = tab.Page.Visible
    table.insert(self._connections, tab.Page:GetPropertyChangedSignal("Visible"):Connect(function()
        group.Visible = tab.Page.Visible
    end))
    activate(1)
end

function Library:SelectTab(component, instant)
    if self._destroyed or self.SelectedTab == component then
        return
    end
    if component._parentMenu and component._collapsed then
        pcall(component._parentMenu.SetExpanded, true)
    end

    if self.SelectedTab and self.SelectedTab.Page then
        for _, section in ipairs(self.SelectedTab.Sections) do
            for _, child in ipairs(section.Components) do
                if child.Open and child.SetOpen then
                    child:SetOpen(false)
                end
            end
        end
        self.SelectedTab.Page.Visible = false
    end
    component.Page.Visible = true
    self.SelectedTab = component
    self:_AnimateSections(component)

    local indent = component._indent or 0
    local target = UDim2.fromOffset(8 + indent, 4 + component.RowOffset)
    self.SelectionBox.Size = UDim2.fromOffset(143 - indent, 32)
    if self._selectionTween then
        self._selectionTween:Cancel()
        self._selectionTween = nil
    end

    self.SelectionBox.Visible = true
    if instant then
        self.SelectionBox.Position = target
        self.SelectionBox.BackgroundTransparency = 0.68
    else
        self.SelectionBox.BackgroundTransparency = 0.46
        self._selectionTween = tween(
            self.SelectionBox,
            0.52,
            Enum.EasingStyle.Quint,
            Enum.EasingDirection.InOut,
            {
                Position = target,
                BackgroundTransparency = 0.68,
            }
        )
    end
end

function Library:_FilterTabs(query)
    local normalized = string.lower(tostring(query or ""))
    local visibleTabs = {}

    for _, component in ipairs(self.Tabs) do
        local matches = (normalized == ""
            or string.find(string.lower(component.Label.Text), normalized, 1, true) ~= nil)
            and not (normalized == "" and component._collapsed == true)

        component.Icon.Visible = matches
        component.Label.Visible = matches
        component.Button.Visible = matches

        if matches then
            local rowOffset = #visibleTabs * 38
            local indent = component._indent or 0
            component.RowOffset = rowOffset
            component.Icon.Position = UDim2.fromOffset(17 + indent, 8 + rowOffset)
            component.Label.Position = UDim2.fromOffset(47 + indent, 9 + rowOffset)
            component.Label.Size = UDim2.fromOffset(104 - indent, 24)
            component.Button.Position = UDim2.fromOffset(8 + indent, 4 + rowOffset)
            component.Button.Size = UDim2.fromOffset(143 - indent, 32)
            table.insert(visibleTabs, component)
        end
    end

    if self.TabList then
        self.TabList.CanvasSize = UDim2.fromOffset(0, #visibleTabs * 38 + 12)
    end

    if self.SelectedTab and self.SelectedTab.Button.Visible then
        if self._selectionTween then
            self._selectionTween:Cancel()
            self._selectionTween = nil
        end
        local selIndent = self.SelectedTab._indent or 0
        self.SelectionBox.Visible = true
        self.SelectionBox.Size = UDim2.fromOffset(143 - selIndent, 32)
        self.SelectionBox.Position = UDim2.fromOffset(8 + selIndent, 4 + self.SelectedTab.RowOffset)
    else
        if self.SelectedTab and self.SelectedTab.Page then
            self.SelectedTab.Page.Visible = false
        end
        self.SelectedTab = nil
        if visibleTabs[1] then
            self:SelectTab(visibleTabs[1], true)
        else
            self.SelectionBox.Visible = false
        end
    end
end

function Library:Build(config)
    assert(type(config) == "table", "Build expects a configuration table")
    assert(not self._destroyed, "Cannot build after the UI is destroyed")

    local creators = {
        Toggle = "CreateToggle",
        Slider = "CreateSlider",
        Input = "CreateInput",
        Button = "CreateButton",
        Comment = "CreateComment",
        LargeText = "CreateLargeText",
        Dropdown = "CreateDropdown",
    }

    local function copyValue(value, index)
        if type(value) == "string" then
            return (string.gsub(value, "{i}", tostring(index)))
        end
        if type(value) ~= "table" then
            return value
        end
        local copied = {}
        for key, nestedValue in pairs(value) do
            copied[key] = copyValue(nestedValue, index)
        end
        return copied
    end

    local function createComponents(section, components, sectionIndex)
        for _, definition in ipairs(type(components) == "table" and components or {}) do
            local componentType = tostring(definition.Type or "")
            local methodName = creators[componentType]
            assert(methodName, "Unknown component type: " .. componentType)
            local amount = math.max(1, math.floor(tonumber(definition.Amount) or 1))
            for componentIndex = 1, amount do
                local componentConfig = {}
                for key, value in pairs(definition) do
                    if key ~= "Type" and key ~= "Amount" then
                        local replacementIndex = amount > 1 and componentIndex or sectionIndex
                        componentConfig[key] = copyValue(value, replacementIndex)
                    end
                end
                self[methodName](self, section, componentConfig)
            end
        end
    end

    for _, tabDefinition in ipairs(type(config.Tabs) == "table" and config.Tabs or {}) do
        local tab = self:CreateTab(tabDefinition)
        local explicitSections = tabDefinition.Sections
        if type(explicitSections) == "table" and #explicitSections > 0 then
            for sectionIndex, definition in ipairs(explicitSections) do
                local sectionConfig = copyValue(definition, sectionIndex)
                local section = self:CreateSection(tab, sectionConfig)
                createComponents(section, definition.Components, sectionIndex)
            end
        else
            local sectionCount = math.max(
                0,
                math.floor(tonumber(tabDefinition.SectionCount or config.SectionCount) or 0)
            )
            local template = tabDefinition.SectionTemplate or config.SectionTemplate or {}
            for sectionIndex = 1, sectionCount do
                local sectionConfig = copyValue(template, sectionIndex)
                if string.lower(tostring(sectionConfig.Side or "")) == "alternate" then
                    sectionConfig.Side = sectionIndex % 2 == 1 and "Left" or "Right"
                end
                if not sectionConfig.Icon or sectionConfig.Icon == "" then
                    sectionConfig.Icon = tabDefinition.Icon
                end
                local section = self:CreateSection(tab, sectionConfig)
                createComponents(section, template.Components, sectionIndex)
            end
        end
    end

    if self.Tabs[1] then
        self:SelectTab(self.Tabs[1], true)
    end
    return self
end

function Library:SetMinimized(minimized)
    if self._destroyed then
        return
    end

    minimized = minimized == true
    if self.Minimized == minimized then
        return
    end
    self.Minimized = minimized

    if minimized then
        if self.MiniMenuOpen then
            self:SetMiniMenu(false)
        end
        for _, tab in ipairs(self.Tabs) do
            for _, section in ipairs(tab.Sections) do
                for _, component in ipairs(section.Components) do
                    if component.Open and component.SetOpen then
                        component:SetOpen(false)
                    end
                end
            end
        end
    end

    self:_AnimateWindow(minimized)
    self.FloatingButton.Text = ""
    if self._ncLogoImage then
        self._ncLogoImage.Visible = true
        self._ncLogoImage.ImageTransparency = minimized and 0.45 or 0
    end
    if self._ncFloatingStroke then
        self._ncFloatingStroke.Color = minimized and Color3.fromRGB(85, 85, 85) or Color3.fromRGB(184, 184, 184)
    end
    tween(self.FloatingButton, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {
        BackgroundColor3 = Color3.fromRGB(10, 10, 10),
    })
end

-- Keeps the whole pill (and the tab hanging off its right edge) inside the screen, while dragging and
-- whenever the screen size changes. Skipped until the gui has a real size.
function Library:_ClampPill()
    local pill, gui = self.FloatingButton, self.PillGui
    if self._destroyed or not (pill and gui) then
        return
    end
    local area = gui.AbsoluteSize
    if not (area and area.X and area.X > 0 and area.Y > 0) then
        return
    end
    local TAB_REACH = 27
    local width, height = pill.Size.X.Offset, pill.Size.Y.Offset
    local position = pill.Position
    local x = position.X.Scale * area.X + position.X.Offset
    local y = position.Y.Scale * area.Y + position.Y.Offset
    local clampedX = math.clamp(x, width / 2, math.max(width / 2, area.X - width / 2 - TAB_REACH))
    local clampedY = math.clamp(y, 0, math.max(0, area.Y - height))
    if math.abs(clampedX - x) > 0.5 or math.abs(clampedY - y) > 0.5 then
        pill.Position = UDim2.new(0, clampedX, 0, clampedY)
    end
end

-- Collapses the pill to just the round logo (the "<" tab becomes ">"), or opens it again.
function Library:SetPillCollapsed(collapsed)
    if self._destroyed or not self.FloatingButton then
        return
    end
    collapsed = collapsed == true
    if self.PillCollapsed == collapsed then
        return
    end
    self.PillCollapsed = collapsed
    self._pillAnimation = (self._pillAnimation or 0) + 1
    local animation = self._pillAnimation

    local pill = self.FloatingButton
    local contents = {
        status = pill:FindFirstChild("NCPillStatus"),
        stats = pill:FindFirstChild("NCPillStats"),
        dot = pill:FindFirstChild("NCPillDot"),
    }
    local logo, fallback = pill:FindFirstChild("NCFloatingLogo"), pill:FindFirstChild("NCFloatingLogoFallback")
    local corner = pill:FindFirstChildOfClass("UICorner")
    local chevron = pill:FindFirstChild("NCPillChevron")
    local FADE = 0.12

    local function fadeContents(transparency)
        if contents.status then
            tween(contents.status, FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = transparency})
        end
        if contents.stats then
            tween(contents.stats, FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {TextTransparency = transparency})
        end
        if contents.dot then
            tween(contents.dot, FADE, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {BackgroundTransparency = transparency})
        end
    end
    local function setContentsVisible(visible)
        for _, node in pairs(contents) do
            node.Visible = visible
        end
    end

    local logoPosition = collapsed and UDim2.fromOffset(5, 5) or UDim2.fromOffset(8, 5)
    tween(pill, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
        Size = collapsed and UDim2.fromOffset(32, 32) or UDim2.fromOffset(270, 32),
    })
    if corner then
        tween(corner, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            CornerRadius = UDim.new(0, collapsed and 16 or 8),
        })
    end
    if logo then
        tween(logo, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Position = logoPosition})
    end
    if fallback then
        tween(fallback, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Position = logoPosition})
    end

    local top = chevron and chevron:FindFirstChild("NCChevronTop")
    local bottom = chevron and chevron:FindFirstChild("NCChevronBottom")
    if top and bottom then
        if collapsed then
            top.Rotation, top.Position = 45, UDim2.fromOffset(11.17, 13.17)
            bottom.Rotation, bottom.Position = -45, UDim2.fromOffset(11.17, 18.83)
        else
            top.Rotation, top.Position = -45, UDim2.fromOffset(10.83, 13.17)
            bottom.Rotation, bottom.Position = 45, UDim2.fromOffset(10.83, 18.83)
        end
    end

    if collapsed then
        fadeContents(1)
        task.delay(FADE + 0.02, function()
            if not self._destroyed and self._pillAnimation == animation then
                setContentsVisible(false)
            end
        end)
    else
        setContentsVisible(true)
        task.delay(0.16, function()
            if not self._destroyed and self._pillAnimation == animation then
                fadeContents(0)
            end
        end)
    end
    task.delay(0.34, function()
        if not self._destroyed and self._pillAnimation == animation then
            self:_ClampPill()
        end
    end)
end

-- Minimize shows the floating pill and shrinks the window toward it and hides it at the end; restore grows it back out
-- of the pill to where it was. Until the entrance animation has finished, or when the pill is missing, it
-- falls back to the old instant show/hide. Every call bumps a counter so a quick second press cancels the
-- first animation's hide/finish step.
function Library:_AnimateWindow(minimized)
    local window, scale, pill = self.Window, self.WindowScale, self.FloatingButton
    self._windowAnimation = (self._windowAnimation or 0) + 1
    local animation = self._windowAnimation
    -- The pill is only on screen while the window is minimized: minimizing shows it at once (the window
    -- shrinks into it), opening hides it at once.
    if pill then
        pill.Visible = minimized
    end
    if not (self._windowReady and scale and pill) then
        window.Visible = not minimized
        return
    end

    local HIDDEN_SCALE = 0.04
    -- The pill's gui ignores the top-bar inset but the window's does not, so shift by the inset to land on the pill.
    local hasInset, inset = pcall(function()
        return game:GetService("GuiService"):GetGuiInset()
    end)
    local insetY = hasInset and inset and type(inset.Y) == "number" and inset.Y or 0
    local pillPosition = pill.Position
    local pillCenter = UDim2.new(pillPosition.X.Scale, pillPosition.X.Offset, pillPosition.Y.Scale, pillPosition.Y.Offset + 16 - insetY)
    if minimized then
        if self._windowHome == nil then
            self._windowHome = window.Position
        end
        tween(window, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {Position = pillCenter})
        tween(scale, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {Scale = HIDDEN_SCALE})
        task.delay(0.28, function()
            if not self._destroyed and self._windowAnimation == animation then
                window.Visible = false
            end
        end)
        return
    end

    local home = self._windowHome or window.Position
    if not window.Visible then
        window.Position = pillCenter
        scale.Scale = HIDDEN_SCALE
        window.Visible = true
    end
    tween(window, 0.36, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Position = home})
    tween(scale, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {Scale = self.Scale})
    task.delay(0.42, function()
        if not self._destroyed and self._windowAnimation == animation then
            window.Position = home
            scale.Scale = self.Scale
            self._windowHome = nil
        end
    end)
end

function Library:ToggleMinimized()
    self:SetMinimized(not self.Minimized)
end

function Library:SetVisible(visible)
    if not self._destroyed then
        self:SetMinimized(not visible)
    end
end

function Library:Destroy()
    if self._destroyed then
        return
    end
    self._destroyed = true
    for _, connection in ipairs(self._connections) do
        connection:Disconnect()
    end
    table.clear(self._connections)
    if self.PillGui then
        self.PillGui:Destroy()
    end
    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
end

if type(getgenv) == "function" then getgenv().LowyxUILibrary = Library end

local ICONS = {
    swords = "rbxassetid://115261723592673", inventory_2 = "rbxassetid://103242000057395",
    person = "rbxassetid://85395556694556", settings = "rbxassetid://128930190321067",
    target = "rbxassetid://73370190905782", smart_toy = "rbxassetid://125680982680567",
    dashboard = "rbxassetid://73140481876812", visibility = "rbxassetid://118778023445223",
    palette = "rbxassetid://128276310382500", travel_explore = "rbxassetid://88317151770145",
    skull = "rbxassetid://82073762701825", trophy = "rbxassetid://91128039959175",
    bolt = "rbxassetid://115510229149037", apparel = "rbxassetid://103754599886158",
    info = "rbxassetid://126009970699961", map = "rbxassetid://92469146308685",
    sailing = "rbxassetid://86887238587096", phishing = "rbxassetid://100508200656394",
    storefront = "rbxassetid://104852286401290", build = "rbxassetid://104847115168721",
    diamond = "rbxassetid://105103561540296", timer = "rbxassetid://107513319675112",
    speed = "rbxassetid://122593296716664", shield = "rbxassetid://112013913867836",
    flag = "rbxassetid://111224331956669", pets = "rbxassetid://121101341112942",
    star = "rbxassetid://129603974151631",
}
local ICON_ALIAS = {
    home = "dashboard", house = "dashboard", studio = "dashboard",
    ["gamepad-2"] = "swords", combat = "swords", weapon = "swords", sprout = "swords",
    sparkles = "star", snowflake = "star", flame = "star", candy = "star", celebration = "star", daily_star = "star",
    gift = "trophy", redeem = "trophy", crown = "trophy", workspace_premium = "trophy",
    ["shopping-bag"] = "storefront", ["shopping-cart"] = "storefront", store = "storefront", shop = "storefront",
    navigation = "travel_explore", teleport = "travel_explore",
    bell = "bolt", hand_fist = "bolt", auto_awesome_motion = "bolt",
    sliders = "build", ["sliders-horizontal"] = "build", construction = "build", ["flask-conical"] = "build", wrench = "build", upgrade = "build",
    fort = "shield", tower = "shield",
    nutrition = "inventory_2", ["book-open"] = "inventory_2", menu_book = "inventory_2", assignment = "inventory_2", egg = "inventory_2", backpack = "inventory_2",
    bug_report = "timer", send = "timer", receipt_long = "timer", monitoring = "timer",
    coins = "diamond", sell = "diamond", mine = "diamond",
    ["message-circle"] = "info", forum = "info", chat = "info", users = "info",
    sports_esports = "smart_toy", casino = "smart_toy", dice = "smart_toy", agriculture = "smart_toy", touch_app = "smart_toy",
    paw = "pets", animal = "pets",
    save = "settings", config = "settings", code = "settings",
}
local ICON_RULES = {
    {"studio", "dashboard"}, {"home", "dashboard"},
    {"auto index", "inventory_2"}, {"index", "inventory_2"},
    {"summon", "star"}, {"reroll", "star"}, {"event", "star"}, {"\224\184\173\224\184\181\224\185\128\224\184\167\224\184\153\224\184\149\224\185\140", "star"}, {"halloween", "star"}, {"hell", "star"},
    {"reward", "trophy"}, {"premium", "trophy"}, {"progress", "trophy"},
    {"shop", "storefront"}, {"store", "storefront"}, {"\224\184\163\224\185\137\224\184\178\224\184\153", "storefront"},
    {"sell", "diamond"}, {"\224\184\130\224\184\178\224\184\162", "diamond"}, {"chest", "diamond"},
    {"enchant", "bolt"}, {"fighting", "bolt"}, {"webhook", "bolt"}, {"haki", "bolt"}, {"skill", "bolt"},
    {"gear", "build"}, {"sword", "build"}, {"fuse", "build"}, {"\224\184\156\224\184\170\224\184\161", "build"}, {"misc", "build"}, {"advanced", "build"}, {"craft", "build"},
    {"dungeon", "shield"}, {"raid", "shield"}, {"tower", "shield"}, {"\224\185\128\224\184\163\224\184\148", "shield"},
    {"aim", "target"}, {"combat", "swords"}, {"auto break", "swords"}, {"farm", "swords"}, {"match", "swords"}, {"\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161", "swords"},
    {"kill", "skull"}, {"boss", "skull"}, {"mob", "skull"}, {"\224\184\154\224\184\173\224\184\170", "skull"},
    {"esp", "visibility"}, {"visual", "visibility"}, {"performance", "speed"},
    {"teleport", "travel_explore"}, {"portal", "travel_explore"}, {"island", "map"}, {"stage", "map"}, {"sea", "sailing"}, {"fish", "phishing"},
    {"quest", "inventory_2"}, {"story", "flag"}, {"fruit", "inventory_2"}, {"item", "inventory_2"}, {"inventory", "inventory_2"}, {"material", "inventory_2"}, {"egg", "inventory_2"},
    {"player", "person"}, {"movement", "person"}, {"equipment", "apparel"},
    {"pet", "pets"}, {"unit", "pets"}, {"\224\184\170\224\184\177\224\184\149\224\184\167\224\185\140", "pets"},
    {"dice", "smart_toy"}, {"roll", "smart_toy"}, {"kaitun", "smart_toy"}, {"automation", "smart_toy"},
    {"log", "timer"}, {"diagnostic", "timer"}, {"session", "timer"},
    {"discord", "info"}, {"community", "info"},
    {"setting", "settings"}, {"config", "settings"}, {"\224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178", "settings"},
}
local function legacyIcon(title, requested: string?)
    if type(requested) == "string" then
        local lowered = string.lower(requested)
        if ICONS[lowered] then return ICONS[lowered] end
        local aliased = ICON_ALIAS[lowered]
        if aliased and ICONS[aliased] then return ICONS[aliased] end
        if ICONS[requested] then return ICONS[requested] end
        if requested:find("^rbxasset") then return requested end
    end
    local name = string.lower(tostring(title or ""))
    for _, rule in ipairs(ICON_RULES) do
        if name:find(rule[1], 1, true) then return ICONS[rule[2]] end
    end
    return ICONS.dashboard
end

local CREATORS = {
    Toggle = "CreateToggle", IconToggle = "CreateToggle", ColorToggle = "CreateToggle",
    Slider = "CreateSlider", Dropdown = "CreateDropdown", MultiDropdown = "CreateDropdown",
    Input = "CreateInput", Button = "CreateButton", Paragraph = "CreateParagraph",
    Keybind = "CreateKeybind", ColorPicker = "CreateColorPicker",
}

function Library.Legacy(initialOptions)
    local api = {Components = {}, Config = {Tabs = {}}, Version = "Lowyx-2", SingleFile = true}
    local changed = Instance.new("BindableEvent")
    changed.Name = "ComponentChanged"
    api.Changed = changed.Event
    local window
    local tabsById = {}
    local sequence = 0

    api.ResolveLogoAsset = function(env)
        local synced = resolveLogoSync(env)
        if synced ~= "" then return synced end
        ensureLogoAsync(env)
        return ""
    end

    local function ensureWindow(options)
        if window and not window._destroyed then return window end
        options = options or {}
        local title = tostring(options.Title or "NC HUB"):gsub("R1n Hub", "NC HUB"):gsub("Lowyx Hub", "NC HUB")
        window = Library.new({
            GameName = options.GameName,
            GuiName = options.GuiName,
            Title = title,
            SearchPlaceholder = "Search",
            DiscordLink = options.DiscordLink or "https://discord.gg/GDY87PYt9n",
            ToggleKey = options.ToggleKey,
        })
        local description = options.Description or options.Subtitle
        window.Title.Text = title
        make("TextLabel", {
            Name = "Subtitle", BackgroundTransparency = 1, Font = Enum.Font.Gotham,
            Position = UDim2.fromOffset(52, 26), Size = UDim2.fromOffset(105, 16),
            Text = tostring(description or ""), TextSize = 10, TextColor3 = Color3.fromRGB(154,154,154),
            TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 3,
        }, window.Topbar)

        changed.Parent = window.ScreenGui
        api.Window = window
        api.Gui = window.ScreenGui
        api.FloatingToggle = window.FloatingButton
        api.FloatingLogo = window._ncLogoImage
        api.HeaderLogo = window.HeaderLogo
        api.Destroyed = window.ScreenGui.Destroying
        return window
    end

    local function normalize(props, kind)
        props = props or {}
        props.Type = kind
        props.Title = props.Title or props.Name or props.Text or kind
        if props.Default == nil then props.Default = props.Value end
        props.Multi = props.Multi == true or kind == "MultiDropdown"
        return props
    end

    local function makeHandle(section, props, prefix)
        local kind = props.Type
        local userCallback = props.Callback
        local handle = {Config = props, Id = prefix, ColorId = prefix .. ".Color"}
        local function relay(value)
            changed:Fire(prefix, value)
            if type(userCallback) == "function" then userCallback(value) end
        end
        local native
        local spec = {Title = props.Title, Name = props.Title, Callback = relay}
        if kind == "Toggle" or kind == "IconToggle" or kind == "ColorToggle" then
            spec.Default = props.Default == true
        elseif kind == "Slider" then
            spec.Min, spec.Max = tonumber(props.Min) or 0, tonumber(props.Max) or 100
            spec.Increment = tonumber(props.Step or props.Increment or props.Rounding) or 1
            spec.Default = tonumber(props.Default) or spec.Min
        elseif kind == "Dropdown" or kind == "MultiDropdown" then
            spec.Options, spec.Multi, spec.Placeholder = props.Options or {}, props.Multi, props.Placeholder
            spec.Default = props.Default
        elseif kind == "Input" then
            spec.Placeholder, spec.Default = props.Placeholder, props.Default
        elseif kind == "Button" then
            spec.Callback = function() if type(userCallback) == "function" then userCallback() end end
        elseif kind == "Paragraph" then
            spec.Description = props.Description or props.Content or ""
            spec.Callback = nil
        elseif kind == "Keybind" then
            spec.Default, spec.OnPressed = props.Default, props.OnPressed
        elseif kind == "ColorPicker" then
            spec.Default = props.Default or props.Color
        end
        native = window[CREATORS[kind]](window, section, spec)
        handle.Native = native
        handle.Instance = native.Card
        native.Card:SetAttribute("ComponentId", prefix)
        native.Card:SetAttribute("LowyxComponent", true)

        function handle:Get()
            if kind == "Button" then return nil end
            if kind == "Paragraph" then return props.Description end
            if native.GetValue then return native:GetValue() end
            return nil
        end
        function handle:Set(value, silent)
            if kind == "Paragraph" then return self:SetDescription(value) end
            if native.SetValue then native:SetValue(value, silent == true) end
            return self
        end
        handle.GetValue, handle.SetValue, handle.Select = handle.Get, handle.Set, handle.Set
        function handle:SetCallback(callback)
            userCallback = callback
            props.Callback = callback
            return self
        end
        function handle:SetOptions(values)
            props.Options = values
            if native.SetOptions then native:SetOptions(values) end
            return self
        end
        handle.Refresh = handle.SetOptions
        function handle:SetDescription(text)
            props.Description = tostring(text or "")
            if native.SetDescription then native:SetDescription(props.Description) end
            return self
        end
        function handle:SetName(text)
            props.Name, props.Title = tostring(text), tostring(text)
            if native.SetTitle then native:SetTitle(props.Title)
            elseif native.SetName then native:SetName(props.Title)
            elseif native.Title then native.Title.Text = props.Title end
            return self
        end
        handle.SetTitle = handle.SetName
        function handle:GetColor() return kind == "ColorPicker" and native:GetValue() or props.Color end
        function handle:SetColor(color)
            if typeof(color) ~= "Color3" then return self end
            props.Color = color
            if kind == "ColorPicker" then native:SetValue(color) end
            changed:Fire(prefix .. ".Color", color)
            return self
        end
        function handle:Destroy()
            local position = table.find(section.Components, native)
            if position then table.remove(section.Components, position) end
            window:_ResizeComponent(section, native.Card, 0)
            native.Card:Destroy()
            if native.Popup then native.Popup:Destroy() end
            api.Components[prefix] = nil
        end
        api.Components[prefix] = handle
        return handle
    end

    local function wrapSection(section, sectionConfig, prefix)
        local wrapper = {Config = sectionConfig, Instance = section.Frame, Id = prefix, Native = section}
        function wrapper:AddComponent(props)
            local kind = props and props.Type or "Toggle"
            assert(CREATORS[kind], "Unsupported Lowyx component: " .. tostring(kind))
            props = normalize(props, kind)
            if not props.Id then
                sequence += 1
                props.Id = "control" .. sequence
            end
            table.insert(sectionConfig.Components, props)
            return makeHandle(section, props, prefix .. "." .. props.Id)
        end
        for kind in pairs(CREATORS) do
            wrapper["Add" .. kind] = function(self, props)
                props = props or {}
                props.Type = kind
                return self:AddComponent(props)
            end
        end
        return wrapper
    end

    local function relayoutTabs()
        table.sort(window.Tabs, function(a, b)
            if a.Order == b.Order then return a.Index < b.Index end
            return a.Order < b.Order
        end)
        window:_FilterTabs(window.SearchBar.Text)
    end

    function api:CreateWindow(options)
        ensureWindow(options or initialOptions)
        return api
    end

    function api:AddTab(config)
        ensureWindow(initialOptions)
        config = config or {}
        config.Id = config.Id or ("tab" .. (#api.Config.Tabs + 1))
        config.Title = config.Title or config.Name or config.Id
        config.Sections = config.Sections or {}
        table.insert(api.Config.Tabs, config)
        local native = window:CreateTab({Title = config.Title, Icon = legacyIcon(config.Title, config.Icon), FullWidth = config.FullWidth == true})
        native.Order = tonumber(config.Order) or (#api.Config.Tabs * 10)
        native.LegacyId = config.Id
        tabsById[config.Id] = native
        relayoutTabs()

        local tab = {Id = config.Id, Config = config, Instance = native.Page, Native = native}
        function tab:AddSection(sectionConfig)
            sectionConfig = sectionConfig or {}
            sectionConfig.Id = sectionConfig.Id or ("section" .. (#config.Sections + 1))
            sectionConfig.Name = sectionConfig.Name or sectionConfig.Title or sectionConfig.Id
            sectionConfig.Components = sectionConfig.Components or {}
            table.insert(config.Sections, sectionConfig)
            local side = sectionConfig.Column == 2 and "Right" or sectionConfig.Column == 1 and "Left"
                or (native.LeftCount <= native.RightCount and "Left" or "Right")
            local section = window:CreateSection(native, {
                Title = sectionConfig.Name, Side = side,
                Icon = legacyIcon(sectionConfig.Name, sectionConfig.Icon),
            })
            if sectionConfig.Order then
                section.Frame.LayoutOrder = tonumber(sectionConfig.Order) * 100 + #config.Sections
            end
            local wrapper = wrapSection(section, sectionConfig, config.Id .. "." .. sectionConfig.Id)
            local children = table.clone(sectionConfig.Components)
            table.clear(sectionConfig.Components)
            for _, props in ipairs(children) do wrapper:AddComponent(props) end
            if window.SelectedTab == native then window:_AnimateSections(native) end
            return wrapper
        end
        tab.AddTopic = tab.AddSection
        function tab:AddSeparator() return {Destroy = function() end, SetTitle = function() end} end
        return tab
    end
    api.CreateTab = api.AddTab
    function api:AddSeparator() return {Destroy = function() end, SetTitle = function() end} end

    function api.SelectTab(first, second)
        local id = second or first
        if type(id) == "table" then id = id.Id end
        local native = tabsById[id]
        if not native then
            for _, candidate in ipairs(window and window.Tabs or {}) do
                if candidate.Title == id then native = candidate break end
            end
        end
        if native then window:SelectTab(native) return true end
        return false
    end
    function api:GetComponent(id) return api.Components[id] end
    function api.GetValue(id) local h = api.Components[id] return h and h:Get() end
    function api.SetValue(id, value) local h = api.Components[id] return h and h:Set(value) end
    function api.GetColor(id) local h = api.Components[id] return h and h:GetColor() end
    function api.SetColor(id, value) local h = api.Components[id] return h and h:SetColor(value) end
    -- Native text selection preserves UTF-8 on clients whose clipboard writer uses ANSI.
    function api:CopyDiagnostic(text)
        local writer = setclipboard or toclipboard
        if type(writer) == "function" then
            local ok, result = pcall(writer, text)
            if ok and result ~= false and not text:find("[\128-\255]") then
                self:Notify({Text="Diagnostic report copied"})
                return
            end
        end
        local gui = api.Gui
        local old = gui:FindFirstChild("DiagnosticCopy")
        if old then old:Destroy() end
        local panel = Instance.new("Frame")
        panel.Name = "DiagnosticCopy"
        panel.AnchorPoint = Vector2.new(0.5,0.5)
        panel.Position = UDim2.fromScale(0.5,0.5)
        panel.Size = UDim2.fromScale(0.72,0.46)
        panel.BackgroundColor3 = Color3.fromRGB(20,20,22)
        panel.BorderSizePixel = 0
        panel.Active = true
        panel.ZIndex = 200
        panel.Parent = gui
        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.TextColor3 = Color3.new(1,1,1)
        title.Size = UDim2.new(1,-52,0,34)
        title.Text = "UTF-8 report  \226\128\162  Ctrl+C / Copy"
        title.TextSize = 14
        title.TextScaled = false
        title.ZIndex = 201
        title.Parent = panel
        local close = Instance.new("TextButton")
        close.Size = UDim2.fromOffset(50,34)
        close.Position = UDim2.new(1,-50,0,0)
        close.BackgroundTransparency = 1
        close.Text = "Close"
        close.TextColor3 = Color3.new(1,1,1)
        close.ZIndex = 201
        close.Parent = panel
        close.Activated:Connect(function() panel:Destroy() end)
        local box = Instance.new("TextBox")
        box.Position = UDim2.fromOffset(8,34)
        box.Size = UDim2.new(1,-16,1,-42)
        box.BackgroundColor3 = Color3.fromRGB(10,10,12)
        box.TextColor3 = Color3.new(1,1,1)
        box.TextXAlignment = Enum.TextXAlignment.Left
        box.TextYAlignment = Enum.TextYAlignment.Top
        box.ClipsDescendants = true
        box.MultiLine = true
        box.ClearTextOnFocus = false
        box.TextSize = 14
        box.Text = text
        box.ZIndex = 201
        box.Parent = panel
        box.Focused:Connect(function()
            task.defer(function()
                if box.Parent and box:IsFocused() then
                    box.CursorPosition = 1
                    box.SelectionStart = #box.Text + 1
                end
            end)
        end)
        box:CaptureFocus()
    end
    function api.Notify(first, second)
        local options = second or first
        if type(options) == "string" then options = {Text = options} end
        options = options or {}
        local text = options.Description or options.Content or options.Text or ""
        if options.Title and options.Title ~= "" and not options.Icon then
            text = text ~= "" and (options.Title .. ": " .. text) or options.Title
        end
        return window and window:Notify({Text = text, Duration = options.Duration, Icon = options.Icon})
    end
    function api.SetStatus() end
    function api.ShowStatus() end
    function api.Apply() end
    function api.Show() if window then window:SetMinimized(false) end return api end
    function api.Hide() if window then window:SetMinimized(true) end return api end
    function api.Toggle() if window then window:ToggleMinimized() end return api end
    function api.Destroy() if window then window:Destroy() end end
    api.OnDestroy = function(_, callback)
        return window and window.ScreenGui.Destroying:Connect(callback)
    end

    local environment = type(getgenv) == "function" and getgenv() or {}
    environment.LowyxUI = api
    environment.R1nUI = api
    return api
end

local applyCompatibility=(function()
-- Compatibility + NC HUB shared extensions for pinned R1n / LowyxInterface.
return function(api)
    local Players = game:GetService("Players")
    local MarketplaceService = game:GetService("MarketplaceService")

    api.SUPPORTED_GAMES = {
        { Name = "Chop a Tree and Grow an Egg", Short = "Chop & Egg", UniverseId = 10774649708, PlaceId = 86473586185495 },
        { Name = "The Pran", Short = "The Pran", UniverseId = 10775368313, PlaceId = 82610847982078 },
        { Name = "Anime Pixel Legends", Short = "Pixel Legends", UniverseId = 10774764208, PlaceId = 127888232241302 },
        { Name = "Swords vs Eggs", Short = "Swords vs Eggs", UniverseId = 10773622411, PlaceId = 130338055423368 },
        { Name = "Native Southerner", Short = "Native", UniverseId = 10775400864, PlaceId = 129481103505596 },
    }

    function api.ResolveGameIcon(universeId, placeId)
        local gid = type(game.GameId) == "number" and game.GameId or 0
        local uid = tonumber(universeId) or (gid > 0 and gid or 0)
        if uid > 0 then
            return "rbxthumb://type=GameIcon&id=" .. tostring(uid) .. "&w=150&h=150"
        end
        local pid = tonumber(placeId) or (type(game.PlaceId) == "number" and game.PlaceId or 0)
        return "rbxthumb://type=Asset&id=" .. tostring(pid) .. "&w=150&h=150"
    end

    function api.MountGameHero(parentCard, opts)
        opts = opts or {}
        if not parentCard then return nil end
        local existing = parentCard:FindFirstChild("GameHeroCard")
        if existing then return existing end
        local universeId = tonumber(opts.universeId) or (type(game.GameId) == "number" and game.GameId or 0)
        local placeId = tonumber(opts.placeId) or (type(game.PlaceId) == "number" and game.PlaceId or 0)

        local heroCard = Instance.new("Frame")
        heroCard.Name = "GameHeroCard"
        heroCard.LayoutOrder = opts.LayoutOrder or 1
        heroCard.Size = UDim2.new(1, 0, 0, 118)
        heroCard.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
        heroCard.BorderSizePixel = 0
        heroCard.Parent = parentCard

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = heroCard

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(48, 48, 56)
        stroke.Thickness = 1
        stroke.Transparency = 0.4
        stroke.Parent = heroCard

        local thumb = Instance.new("ImageLabel")
        thumb.Name = "GameThumbnail"
        thumb.Position = UDim2.fromOffset(10, 10)
        thumb.Size = UDim2.fromOffset(62, 62)
        thumb.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        thumb.BorderSizePixel = 0
        thumb.ScaleType = Enum.ScaleType.Crop
        thumb.ImageTransparency = 0
        thumb.Image = api.ResolveGameIcon(universeId, placeId)
        thumb.ZIndex = 6
        thumb.Parent = heroCard

        local tCorner = Instance.new("UICorner")
        tCorner.CornerRadius = UDim.new(0, 8)
        tCorner.Parent = thumb

        local tStroke = Instance.new("UIStroke")
        tStroke.Color = Color3.fromRGB(184, 184, 184)
        tStroke.Thickness = 1
        tStroke.Transparency = 0.45
        tStroke.Parent = thumb

        local gameTitleLbl = Instance.new("TextLabel")
        gameTitleLbl.Name = "GameTitle"
        gameTitleLbl.BackgroundTransparency = 1
        gameTitleLbl.Position = UDim2.fromOffset(82, 10)
        gameTitleLbl.Size = UDim2.new(1, -154, 0, 20)
        gameTitleLbl.Font = Enum.Font.GothamBold
        gameTitleLbl.TextSize = 14
        gameTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
        gameTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
        gameTitleLbl.TextColor3 = Color3.fromRGB(235, 240, 248)
        gameTitleLbl.Text = tostring(opts.gameName or "Null Core HUB")
        gameTitleLbl.ZIndex = 6
        gameTitleLbl.Parent = heroCard

        local modeBadge = Instance.new("TextLabel")
        modeBadge.Name = "ModeBadge"
        modeBadge.Position = UDim2.new(1, -68, 0, 10)
        modeBadge.Size = UDim2.fromOffset(58, 20)
        modeBadge.BackgroundColor3 = Color3.fromRGB(20, 52, 70)
        modeBadge.BorderSizePixel = 0
        modeBadge.Font = Enum.Font.GothamBold
        modeBadge.TextSize = 10
        modeBadge.TextColor3 = Color3.fromRGB(220, 220, 220)
        modeBadge.Text = type(opts.getModeBadge) == "function" and tostring(opts.getModeBadge()) or "ONLINE"
        modeBadge.ZIndex = 6
        modeBadge.Parent = heroCard

        local bCorner = Instance.new("UICorner")
        bCorner.CornerRadius = UDim.new(0, 6)
        bCorner.Parent = modeBadge

        local function playerLine()
            local okP, count = pcall(function() return #Players:GetPlayers() end)
            return string.format("Online: %d/%d | Place %s", okP and count or 1, tonumber(Players.MaxPlayers) or 0, tostring(placeId))
        end
        local onlineLbl = Instance.new("TextLabel")
        onlineLbl.Name = "OnlinePlayers"
        onlineLbl.BackgroundTransparency = 1
        onlineLbl.Position = UDim2.fromOffset(82, 32)
        onlineLbl.Size = UDim2.new(1, -90, 0, 18)
        onlineLbl.Font = Enum.Font.GothamMedium
        onlineLbl.TextSize = 12
        onlineLbl.TextXAlignment = Enum.TextXAlignment.Left
        onlineLbl.TextColor3 = Color3.fromRGB(120, 232, 180)
        onlineLbl.Text = playerLine()
        onlineLbl.ZIndex = 6
        onlineLbl.Parent = heroCard

        local subLineLbl = Instance.new("TextLabel")
        subLineLbl.Name = "AutoExecStatus"
        subLineLbl.BackgroundTransparency = 1
        subLineLbl.Position = UDim2.fromOffset(82, 52)
        subLineLbl.Size = UDim2.new(1, -90, 0, 18)
        subLineLbl.Font = Enum.Font.Gotham
        subLineLbl.TextSize = 11
        subLineLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLineLbl.TextTruncate = Enum.TextTruncate.AtEnd
        subLineLbl.TextColor3 = Color3.fromRGB(160, 178, 200)
        subLineLbl.Text = type(opts.getSubLine) == "function" and tostring(opts.getSubLine()) or ("Universe " .. tostring(universeId))
        subLineLbl.ZIndex = 6
        subLineLbl.Parent = heroCard

        local statsStrip = Instance.new("Frame")
        statsStrip.Position = UDim2.new(0, 10, 0, 82)
        statsStrip.Size = UDim2.new(1, -20, 0, 26)
        statsStrip.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
        statsStrip.BorderSizePixel = 0
        statsStrip.ZIndex = 6
        statsStrip.Parent = heroCard

        local sCorner = Instance.new("UICorner")
        sCorner.CornerRadius = UDim.new(0, 6)
        sCorner.Parent = statsStrip

        local heroStatsLbl = Instance.new("TextLabel")
        heroStatsLbl.Name = "HeroStats"
        heroStatsLbl.BackgroundTransparency = 1
        heroStatsLbl.Position = UDim2.fromOffset(8, 0)
        heroStatsLbl.Size = UDim2.new(1, -16, 1, 0)
        heroStatsLbl.Font = Enum.Font.GothamMedium
        heroStatsLbl.TextSize = 12
        heroStatsLbl.TextXAlignment = Enum.TextXAlignment.Left
        heroStatsLbl.TextTruncate = Enum.TextTruncate.AtEnd
        heroStatsLbl.TextColor3 = Color3.fromRGB(215, 228, 242)
        heroStatsLbl.Text = type(opts.getStatsText) == "function" and tostring(opts.getStatsText()) or "Ready"
        heroStatsLbl.ZIndex = 7
        heroStatsLbl.Parent = statsStrip

        task.spawn(function()
            local okInfo, info = pcall(function()
                return MarketplaceService:GetProductInfo(placeId)
            end)
            if okInfo and type(info) == "table" and heroCard.Parent then
                if type(info.Name) == "string" and info.Name ~= "" then
                    gameTitleLbl.Text = info.Name
                end
                if type(info.IconImageAssetId) == "number" and info.IconImageAssetId > 0 then
                    thumb.Image = "rbxassetid://" .. tostring(info.IconImageAssetId)
                end
            end
        end)

        return {
            Card = heroCard,
            Thumbnail = thumb,
            Refresh = function()
                if not heroCard.Parent then return end
                if type(opts.getModeBadge) == "function" then
                    modeBadge.Text = tostring(opts.getModeBadge() or "")
                end
                if type(opts.getSubLine) == "function" then
                    subLineLbl.Text = tostring(opts.getSubLine() or "")
                end
                if type(opts.getStatsText) == "function" then
                    heroStatsLbl.Text = tostring(opts.getStatsText() or "")
                end
                onlineLbl.Text = playerLine()
            end,
        }
    end

    function api.MountSupportedGames(parentCard, currentUniverseId)
        if not parentCard then return nil end
        local existing = parentCard:FindFirstChild("NCSupportedGames")
        if existing then return existing end
        local activeUid = tonumber(currentUniverseId) or (type(game.GameId) == "number" and game.GameId or 0)

        local scroller = Instance.new("ScrollingFrame")
        scroller.Name = "NCSupportedGames"
        scroller.BackgroundTransparency = 1
        scroller.BorderSizePixel = 0
        scroller.Size = UDim2.new(1, 0, 0, 104)
        scroller.CanvasSize = UDim2.fromOffset(#api.SUPPORTED_GAMES * 92 - 8, 0)
        scroller.ScrollingDirection = Enum.ScrollingDirection.X
        scroller.ScrollBarThickness = 2
        scroller.ClipsDescendants = true
        scroller.ZIndex = 6
        scroller.Parent = parentCard

        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Padding = UDim.new(0, 8)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = scroller

        for index, item in ipairs(api.SUPPORTED_GAMES) do
            local isCurrent = (activeUid > 0 and activeUid == item.UniverseId)
                or (type(game.PlaceId) == "number" and game.PlaceId == item.PlaceId)
            local card = Instance.new("Frame")
            card.Name = "GameCard_" .. item.Short:gsub("%s+", "")
            card.LayoutOrder = index
            card.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
            card.BorderSizePixel = 0
            card.Size = UDim2.fromOffset(84, 96)
            card.ZIndex = 6
            card.Parent = scroller

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 8)
            corner.Parent = card

            local stroke = Instance.new("UIStroke")
            stroke.Color = isCurrent and Color3.fromRGB(184, 184, 184) or Color3.fromRGB(45, 45, 52)
            stroke.Thickness = isCurrent and 1.4 or 1
            stroke.Transparency = isCurrent and 0.15 or 0.55
            stroke.Parent = card

            local icon = Instance.new("ImageLabel")
            icon.Name = "GameIcon"
            icon.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
            icon.BorderSizePixel = 0
            icon.AnchorPoint = Vector2.new(0.5, 0)
            icon.Position = UDim2.new(0.5, 0, 0, 8)
            icon.Size = UDim2.fromOffset(52, 52)
            icon.ScaleType = Enum.ScaleType.Crop
            icon.Image = api.ResolveGameIcon(item.UniverseId, item.PlaceId)
            icon.ZIndex = 7
            icon.Parent = card

            local iCorner = Instance.new("UICorner")
            iCorner.CornerRadius = UDim.new(0, 8)
            iCorner.Parent = icon

            if isCurrent then
                local badge = Instance.new("TextLabel")
                badge.Name = "ActiveBadge"
                badge.BackgroundColor3 = Color3.fromRGB(20, 90, 115)
                badge.BorderSizePixel = 0
                badge.Position = UDim2.fromOffset(4, 4)
                badge.Size = UDim2.fromOffset(40, 14)
                badge.Font = Enum.Font.GothamBold
                badge.TextSize = 8
                badge.TextColor3 = Color3.fromRGB(220, 248, 255)
                badge.Text = "ACTIVE"
                badge.ZIndex = 8
                badge.Parent = card
                local bc = Instance.new("UICorner")
                bc.CornerRadius = UDim.new(0, 4)
                bc.Parent = badge
            end

            local title = Instance.new("TextLabel")
            title.Name = "Title"
            title.BackgroundTransparency = 1
            title.AnchorPoint = Vector2.new(0.5, 1)
            title.Position = UDim2.new(0.5, 0, 1, -6)
            title.Size = UDim2.new(1, -8, 0, 24)
            title.Font = Enum.Font.GothamMedium
            title.TextSize = 10
            title.TextWrapped = true
            title.TextTruncate = Enum.TextTruncate.AtEnd
            title.TextColor3 = isCurrent and Color3.fromRGB(240, 248, 255) or Color3.fromRGB(185, 192, 204)
            title.Text = item.Short
            title.ZIndex = 7
            title.Parent = card
        end
        return scroller
    end

    local createWindow = api.CreateWindow
    function api:CreateWindow(options)
        options = table.clone(options or {})
        options.DiscordLink = options.DiscordLink or "https://discord.gg/GDY87PYt9n"
        options.Title = options.Title or "NC HUB"
        createWindow(self, options)
        local native = self.Window
        self.NativeWindow = native
        self.Window = native.Window
        self.Instance = native.Window
        self.Gui = native.ScreenGui
        self.Gui.Name = options.GuiName or "NullCoreR1n"
        self.Gui:SetAttribute("DevilCustomUI", true)
        self.Gui:SetAttribute("NullCoreRenderer", "R1n")
        self.HeaderLogo = native.HeaderLogo
        self.FloatingLogo = native._ncLogoImage
        self.FloatingToggle = native.FloatingButton

        local originalDestroy = native.Destroy
        local internalDestroy = false
        self.Destroy = function()
            if internalDestroy or native._destroyed then return end
            internalDestroy = true
            originalDestroy(native)
            internalDestroy = false
        end
        native.Destroy = function()
            if not internalDestroy then return api:Destroy() end
            return originalDestroy(native)
        end
        native.ScreenGui.Destroying:Connect(function()
            if not internalDestroy and not native._destroyed then api:Destroy() end
        end)
        return self
    end

    local addTab = api.AddTab
    function api:AddTab(config)
        local tab = addTab(self, config)
        local addSection = tab.AddSection
        function tab:AddSection(sectionConfig)
            local section = addSection(self, sectionConfig)
            section.Body = section.Native.Container
            function section:AddCustom(options)
                options = options or {}
                local boxed = options.Boxed == true
                local handle = self:AddParagraph({ Id = options.Id or ("custom" .. tostring(#self.Native.Components + 1)), Name = "", Description = "" })
                local native = handle.Native
                native.NoBox = not boxed
                if boxed then
                    native.Card.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
                    native.Card.BackgroundTransparency = 0
                    native.Stroke.Transparency = 0.72
                else
                    native.Card.BackgroundTransparency = 1
                    native.Stroke.Transparency = 1
                end
                native.Title.Visible = false
                native.ValueBox.Visible = false
                api.NativeWindow:_ResizeComponent(self.Native, native.Card, options.Height or 108)
                return native.Card
            end
            return section
        end
        tab.AddTopic = tab.AddSection
        return tab
    end

    api.NullCoreRenderer = "R1n"
    return api
end

end)()
local frontCompat=(function()
-- OuroFlow front-window facade over pinned R1n / Lowyx (Legacy).
-- Preserves native gameplay libraries, callbacks, config keys, and auth intact.
local function stubHandle()
    local frame = Instance.new("Frame")
    local handle = { Instance = frame }
    function handle.Set() return handle end
    function handle.Get() return nil end
    function handle.SetDescription() return handle end
    function handle.SetOptions() return handle end
    function handle.SetName() return handle end
    function handle.Destroy() frame:Destroy() end
    return handle
end

local function stubTab(config)
    local page = Instance.new("Frame")
    local button = Instance.new("Frame")
    local holder = Instance.new("Frame")
    button.Parent = holder
    local label = Instance.new("TextLabel")
    local tab = { Id = config.Id, Config = config, Instance = page, Button = button, Label = label, Hidden = true }
    function tab:AddSection(sectionConfig)
        local frame = Instance.new("Frame")
        local body = Instance.new("Frame")
        body.Parent = frame
        local section = { Config = sectionConfig, Instance = frame, Body = body }
        function section:AddComponent() return stubHandle() end
        for _, kind in ipairs({ "Toggle", "Slider", "Dropdown", "Input", "Button", "Paragraph", "Keybind", "ColorPicker" }) do
            section["Add" .. kind] = function() return stubHandle() end
        end
        return section
    end
    tab.AddTopic = tab.AddSection
    function tab:AddSeparator() return { Destroy = function() end, SetTitle = function() end } end
    return tab
end

return function(api)
    local language = "EN"
    local translateFn = nil
    local setLanguageCb = nil
    local settingsTab
    local currentMapName = nil
    local studioMounted = false
    local fallbackScheduled = false
    local telemetryConns = {}
    local function disconnectTelemetry()
        for _, conn in ipairs(telemetryConns) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(telemetryConns)
    end

    -- Reuse the embedded mark in all entry points.
    function api.ResolveNullCoreLogo(environment)
        return api.ResolveLogoAsset(environment)
    end

    local function findNativeSectionByBody(body)
        local native = api.NativeWindow
        if not native then return nil end
        for _, tab in ipairs(native.Tabs) do
            for _, sec in ipairs(tab.Sections) do
                if sec.Container == body then return sec end
            end
        end
        return nil
    end

    local function mountSupportedStrip(body, order)
        if not body or body:FindFirstChild("NCSupportedGamesHost") then return end
        local sec = findNativeSectionByBody(body)
        local host = Instance.new("Frame")
        host.Name = "NCSupportedGamesHost"
        host.LayoutOrder = order or 40
        host.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
        host.BorderSizePixel = 0
        host.Size = UDim2.new(1, 0, 0, 128)
        host.ZIndex = 5
        host.Parent = body

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = host
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(40, 40, 46)
        stroke.Thickness = 1
        stroke.Transparency = 0.65
        stroke.Parent = host

        local hdr = Instance.new("TextLabel")
        hdr.Name = "Header"
        hdr.BackgroundTransparency = 1
        hdr.Position = UDim2.fromOffset(10, 4)
        hdr.Size = UDim2.new(1, -20, 0, 16)
        hdr.Font = Enum.Font.GothamBold
        hdr.TextSize = 11
        hdr.TextXAlignment = Enum.TextXAlignment.Left
        hdr.TextColor3 = Color3.fromRGB(185, 200, 220)
        hdr.Text = "Supported Games"
        hdr.ZIndex = 6
        hdr.Parent = host

        local wrap = Instance.new("Frame")
        wrap.BackgroundTransparency = 1
        wrap.Position = UDim2.fromOffset(8, 22)
        wrap.Size = UDim2.new(1, -16, 0, 102)
        wrap.ZIndex = 6
        wrap.Parent = host
        api.MountSupportedGames(wrap, game.GameId)
        if sec and api.NativeWindow then
            api.NativeWindow:_RecalcSection(sec)
        end
    end

    local function mountHeroInBody(body, mapName)
        if not body then return end
        local root = body.Parent
        while root and not root:IsA("ScrollingFrame") do root = root.Parent end
        local hasIcon = false
        if root then
            for _, desc in ipairs(root:GetDescendants()) do
                if desc:IsA("ImageLabel") and tostring(desc.Image):find("type=GameIcon", 1, true) then
                    hasIcon = true
                    break
                end
            end
        end
        if not hasIcon and not body:FindFirstChild("NCHeroHost") then
            local host = Instance.new("Frame")
            host.Name = "NCHeroHost"
            host.LayoutOrder = -10
            host.BackgroundTransparency = 1
            host.Size = UDim2.new(1, 0, 0, 118)
            host.ZIndex = 5
            host.Parent = body
            api.MountGameHero(host, {
                gameName = mapName or currentMapName or "Null Core HUB",
                universeId = game.GameId,
                placeId = game.PlaceId,
                getModeBadge = function() return "ONLINE" end,
                getSubLine = function() return "Null Core HUB \194\183 R1n UI" end,
                getStatsText = function() return "All systems active" end,
            })
        end
        mountSupportedStrip(body, 40)
    end

    local function ensureStudioFallback()
        if studioMounted then return end
        local native = api.NativeWindow
        if not native or native._destroyed then return end
        if #api.Config.Tabs == 0 then return end
        for _, cfg in ipairs(api.Config.Tabs) do
            local t = string.lower(tostring(cfg.Title or ""))
            if t == "home" or t == "studio" then
                studioMounted = true
                return
            end
        end
        studioMounted = true
        local tab = api:AddTab({ Id = "Studio", Title = "Studio", Icon = "dashboard", FullWidth = true, Order = -100 })
        local overview = tab:AddSection({ Id = "overview", Name = "Game Overview", Column = 1 })
        local heroHost = overview:AddCustom({ Id = "nc_hero", Height = 122, Boxed = false })
        api.MountGameHero(heroHost, {
            gameName = currentMapName or "Null Core HUB",
            universeId = game.GameId,
            placeId = game.PlaceId,
            getModeBadge = function() return "ONLINE" end,
            getSubLine = function() return "Null Core HUB \194\183 R1n UI" end,
            getStatsText = function() return "Ready" end,
        })
        local gamesSec = tab:AddSection({ Id = "games", Name = "Supported Games", Column = 1 })
        local gamesHost = gamesSec:AddCustom({ Id = "nc_games", Height = 108, Boxed = false })
        api.MountSupportedGames(gamesHost, game.GameId)
        api.StartTelemetry(overview.Body, currentMapName)
    end

    local createWindow = api.CreateWindow
    function api:CreateWindow(options)
        options = table.clone(options or {})
        currentMapName = options.Description or options.Subtitle or currentMapName
        options.Subtitle = currentMapName
        createWindow(self, options)
        local native = self.NativeWindow
        language = options.Language or language
        translateFn = type(options.Translate) == "function" and options.Translate or translateFn
        setLanguageCb = type(options.SetLanguage) == "function" and options.SetLanguage or setLanguageCb
        self.Gui:SetAttribute("DevilWindowOpen", true)
        local setMinimized = native.SetMinimized
        native.SetMinimized = function(window, minimized)
            local result = setMinimized(window, minimized)
            if self.Gui and self.Gui.Parent then
                self.Gui:SetAttribute("DevilWindowOpen", not native.Minimized)
            end
            return result
        end
        self.ViewportScale = native.WindowScale
        local floating = native.FloatingButton
        local floatingGui = floating and floating.Parent
        while floatingGui and not floatingGui:IsA("ScreenGui") do floatingGui = floatingGui.Parent end
        self.FloatingGui = floatingGui or self.Gui
        local baseDestroy = self.Destroy
        self.Destroy = function(...)
            disconnectTelemetry()
            if type(baseDestroy) == "function" then
                return baseDestroy(...)
            end
        end
        if self.Gui and self.Gui.Destroying then
            self.Gui.Destroying:Connect(disconnectTelemetry)
        end

        if not fallbackScheduled then
            fallbackScheduled = true
            task.defer(ensureStudioFallback)
        end
        return self
    end

    function api.IsOpen()
        local n = api.NativeWindow
        return not (n and n.Minimized)
    end

    local function localizeNode(node)
        if not node or not (node:IsA("TextLabel") or node:IsA("TextButton")) then return end
        if node:GetAttribute("DevilLiteralText") then return end
        local base = node:GetAttribute("NCBaseText")
        if base == nil then
            base = node.Text
            node:SetAttribute("NCBaseText", base)
        end
        if type(base) ~= "string" or base == "" then return end
        if language == "EN" then
            node.Text = base
            return
        end
        if type(translateFn) == "function" then
            local ok, out = pcall(translateFn, base, language)
            if ok and type(out) == "string" and out ~= "" then
                node.Text = out
            end
        end
    end

    local function localizeUi()
        local native = api.NativeWindow
        if native and type(native.Tabs) == "table" then
            for _, tab in ipairs(native.Tabs) do
                localizeNode(tab.Label)
                if type(tab.Sections) == "table" then
                    for _, sec in ipairs(tab.Sections) do
                        localizeNode(sec.Title)
                        if type(sec.Components) == "table" then
                            for _, comp in ipairs(sec.Components) do
                                localizeNode(comp.Title)
                                if not comp.SetDescription and comp.Description then
                                    localizeNode(comp.Description)
                                end
                                if comp.Card then
                                    localizeNode(comp.Card:FindFirstChild("Title", true))
                                end
                            end
                        end
                    end
                end
            end
        end
        if type(api.Components) == "table" then
            for _, ctrl in pairs(api.Components) do
                if type(ctrl) == "table" then
                    if ctrl.Native then
                        localizeNode(ctrl.Native.Title)
                    end
                    if ctrl.Instance then
                        localizeNode(ctrl.Instance:FindFirstChild("Title", true))
                    end
                end
            end
        end
    end

    function api.GetLanguage() return language end
    function api.SetLanguage(first, second)
        local value
        if first == api then value = second else value = first end
        if value ~= "EN" and value ~= "TH" then return end
        language = value
        localizeUi()
        if type(setLanguageCb) == "function" then
            pcall(setLanguageCb, value)
        end
    end
    function api.Translate(first, second)
        local text
        if first == api then text = second else text = first end
        if type(translateFn) == "function" then
            local ok, out = pcall(translateFn, text, language)
            if ok and out ~= nil then return out end
        end
        return text
    end
    function api.SetToggleKey(value)
        local native = api.NativeWindow
        if not native then return end
        local key = value
        if type(value) == "string" then
            local ok, resolved = pcall(function() return Enum.KeyCode[value] end)
            key = ok and resolved or nil
        end
        if typeof(key) == "EnumItem" then native.ToggleKey = key end
    end
    function api.SetDescription() end

    function api.StyleHome(root)
        studioMounted = true
        if not root then return end
        local gamesHost = root:FindFirstChild("NCSupportedGamesHost")
        local heroHost = root:FindFirstChild("NCHeroHost")
        local function skin(node)
            if not node then return end
            if (gamesHost and (node == gamesHost or node:IsDescendantOf(gamesHost)))
                or (heroHost and (node == heroHost or node:IsDescendantOf(heroHost))) then
                return
            end
            if node:IsA("Frame") or node:IsA("CanvasGroup") then
                if node.BackgroundTransparency < 0.95 then
                    node.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
                    node.BackgroundTransparency = 0.08
                end
            elseif node:IsA("UIStroke") then
                node.Color = Color3.fromRGB(48, 48, 56)
                node.Transparency = 0.65
            elseif node:IsA("TextLabel") or node:IsA("TextButton") then
                node.TextColor3 = Color3.fromRGB(220, 228, 240)
            end
        end
        for _, d in ipairs(root:GetDescendants()) do skin(d) end
        mountHeroInBody(root, currentMapName)
        local sec = findNativeSectionByBody(root)
        if sec and api.NativeWindow then api.NativeWindow:_RecalcSection(sec) end
    end

    function api.StartTelemetry(body, mapName)
        studioMounted = true
        if not body then return end
        mountSupportedStrip(body, 40)
        if body:FindFirstChild("DevilLiveTelemetry") then return end
        local sec = findNativeSectionByBody(body)
        local card = Instance.new("Frame")
        card.Name = "DevilLiveTelemetry"
        card.LayoutOrder = 50
        card.Size = UDim2.new(1, 0, 0, 58)
        card.BackgroundColor3 = Color3.fromRGB(16, 16, 18)
        card.BorderSizePixel = 0
        card.ZIndex = 5
        card.Parent = body
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 7)
        corner.Parent = card
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(42, 42, 48)
        stroke.Thickness = 1
        stroke.Transparency = 0.65
        stroke.Parent = card

        local title = Instance.new("TextLabel")
        title.Name = "Map"
        title.BackgroundTransparency = 1
        title.Position = UDim2.fromOffset(10, 6)
        title.Size = UDim2.new(1, -20, 0, 18)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = Color3.fromRGB(215, 225, 240)
        title.Text = tostring(mapName or currentMapName or "Null Core HUB")
        title.ZIndex = 6
        title.Parent = card

        local stats = Instance.new("TextLabel")
        stats.Name = "TelemetryStats"
        stats.BackgroundTransparency = 1
        stats.Position = UDim2.fromOffset(10, 26)
        stats.Size = UDim2.new(1, -20, 0, 24)
        stats.Font = Enum.Font.Gotham
        stats.TextSize = 12
        stats.TextXAlignment = Enum.TextXAlignment.Left
        stats.TextColor3 = Color3.fromRGB(155, 175, 200)
        stats.Text = "FPS --   |   Ping --   |   Session 00:00"
        stats.ZIndex = 6
        stats.Parent = card

        if sec and api.NativeWindow then api.NativeWindow:_RecalcSection(sec) end

        task.spawn(function()
            local native = api.NativeWindow
            if not card.Parent or (native and native._destroyed) then return end
            local frames, last, startClock = 0, os.clock(), os.clock()
            local runService = game:GetService("RunService")
            local conn = runService.Heartbeat:Connect(function() frames += 1 end)
            table.insert(telemetryConns, conn)
            local destroyingConn = card.Destroying and card.Destroying:Connect(function()
                conn:Disconnect()
            end)
            while card.Parent and not (native and native._destroyed) and conn.Connected do
                task.wait(1)
                if not (card.Parent and not (native and native._destroyed) and conn.Connected) then break end
                local now = os.clock()
                local fps = math.floor(frames / math.max(now - last, 0.001) + 0.5)
                frames, last = 0, now
                local ping = "-"
                pcall(function()
                    ping = tostring(math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)) .. " ms"
                end)
                local elapsed = math.max(0, math.floor(now - startClock))
                local mins, secs = math.floor(elapsed / 60), elapsed % 60
                if card.Parent and not (native and native._destroyed) then
                    stats.Text = string.format("FPS %d   |   Ping %s   |   Session %02d:%02d", fps, ping, mins, secs)
                end
            end
            conn:Disconnect()
            if destroyingConn then destroyingConn:Disconnect() end
        end)
    end

    local addTab = api.AddTab
    function api:AddTab(config)
        config = config or {}
        if config.Hidden then
            config.Id = config.Id or ("hidden" .. tostring(os.clock()))
            return stubTab(config)
        end
        local nameLower = string.lower(tostring(config.Title or config.Name or ""))
        if nameLower == "home" or nameLower == "studio" then
            studioMounted = true
        end
        local tab = addTab(self, config)
        local native = tab.Native
        tab.Button = native.Button
        tab.Label = native.Label
        return tab
    end

    function api:AddSettingsSection(config)
        config = config or {}
        if not settingsTab then
            settingsTab = api:AddTab({ Id = "ScriptSettings", Title = "Script Settings", Icon = "settings", Order = 950 })
            for index, entry in ipairs(api.Config.Tabs) do
                if entry.Id == "ScriptSettings" then table.remove(api.Config.Tabs, index) break end
            end
        end
        return settingsTab:AddSection({ Id = config.Id, Name = config.Name or "Script Settings", Column = config.Column or 1 })
    end

    function api:SetTabParent(childHandle, parentHandle)
        local native = self.NativeWindow
        if not native or not childHandle or not parentHandle then return nil end
        local child = childHandle.Native or childHandle
        local parent = parentHandle.Native or parentHandle
        if type(child) ~= "table" or type(parent) ~= "table" or child == parent then return nil end
        if child._parentMenu then return child._parentMenu end

        child._parent = parent
        child._indent = 14
        child._collapsed = native.SelectedTab ~= child
        parent._children = parent._children or {}
        table.insert(parent._children, child)

        local arrow = Instance.new("TextLabel")
        arrow.Name = "MenuChevron"
        arrow.BackgroundTransparency = 1
        arrow.AnchorPoint = Vector2.new(1, 0.5)
        arrow.Position = UDim2.new(1, -8, 0.5, 0)
        arrow.Size = UDim2.fromOffset(14, 14)
        arrow.Font = Enum.Font.GothamBold
        arrow.TextSize = 11
        arrow.TextColor3 = Color3.fromRGB(165, 175, 190)
        arrow.Text = child._collapsed and "v" or "^"
        arrow.ZIndex = 5
        arrow.Parent = parent.Button

        local expanded = not child._collapsed
        local dead = false
        local menu = {}

        function menu.SetExpanded(value)
            if dead then return end
            value = value == true
            if native.SelectedTab == child then value = true end
            expanded = value
            child._collapsed = not expanded
            arrow.Text = expanded and "^" or "v"
            native:_FilterTabs(native.SearchBar and native.SearchBar.Text or "")
        end

        function menu.Toggle()
            if dead then return end
            menu.SetExpanded(not expanded)
        end

        function menu:Destroy(windowClosing)
            if dead then return end
            dead = true
            child._parent = nil
            child._indent = 0
            child._collapsed = false
            child._parentMenu = nil
            if parent._children then
                local pos = table.find(parent._children, child)
                if pos then table.remove(parent._children, pos) end
            end
            if arrow and arrow.Parent then arrow:Destroy() end
            if not windowClosing and not native._destroyed then
                native:_FilterTabs(native.SearchBar and native.SearchBar.Text or "")
            end
        end

        child._parentMenu = menu
        parent.NavigationMenu = menu
        native:_FilterTabs(native.SearchBar and native.SearchBar.Text or "")
        return menu
    end

    return api
end

end)()
return frontCompat(applyCompatibility(Library.Legacy()))
end

local function mountAppearance(hub, gameName)
local installGuiStudio = (function()
-- GUI Studio: one collapse button instead of the three coloured dots, plus an "Interface" section in every Settings tab
-- (theme with live shade previews, window opacity, font size, reset). Works on the finished R1n window of every supported map, so
-- no map has to be rebuilt. GUI only: never calls a game callback, never changes a feature setting. Choices are saved in NCHUB/gui-studio.json.
return function(shared,host,game,task,result)
    if type(shared.NullCoreGuiStudioCancel)=="function" then pcall(shared.NullCoreGuiStudioCancel) end
    local UserInputService=game:GetService("UserInputService")
    local RunService=game:GetService("RunService")
    local HttpService=game:GetService("HttpService")
    local alive=true
    local links={}
    local function link(connection) links[#links+1]=connection;return connection end
    local function weak() return setmetatable({},{__mode="k"}) end

    ---------------------------------------------------------------- colour maths (pure)
    local function toHsv(r,g,b)
        local mx,mn=math.max(r,g,b),math.min(r,g,b)
        local d=mx-mn
        local h=0
        if d>0 then
            if mx==r then h=((g-b)/d)%6 elseif mx==g then h=(b-r)/d+2 else h=(r-g)/d+4 end
            h=h*60
        end
        return h,mx==0 and 0 or d/mx,mx
    end
    local function fromHsv(h,s,v)
        local c=v*s
        local x=c*(1-math.abs((h/60)%2-1))
        local m=v-c
        local sector=math.floor(h/60)%6
        local r,g,b
        if sector==0 then r,g,b=c,x,0 elseif sector==1 then r,g,b=x,c,0 elseif sector==2 then r,g,b=0,c,x
        elseif sector==3 then r,g,b=0,x,c elseif sector==4 then r,g,b=x,0,c else r,g,b=c,0,x end
        return r+m,g+m,b+m
    end
    -- dir: surface tint (largest channel 1). gain / bias reshape the dark greys the renderer draws its surfaces with.
    -- accentHue: the renderer's cyan highlight turns this hue (nil keeps it).
    local THEMES={
        {id="black",name="Black / White",identity=true,dir={1,1,1},gain=1,bias=0,
            preview={window=Color3.fromRGB(9,9,9),side=Color3.fromRGB(13,13,13),card=Color3.fromRGB(26,26,26),accent=Color3.fromRGB(70,210,245),text=Color3.fromRGB(235,235,235)}},
        {id="pure",name="Pure Black",dir={0.88,0.94,1},gain=0.42,bias=0,
            preview={window=Color3.fromRGB(0,0,0),side=Color3.fromRGB(3,3,3),card=Color3.fromRGB(12,12,12),accent=Color3.fromRGB(70,210,245),text=Color3.fromRGB(235,235,235)}},
        {id="blue",name="Blue / White",dir={0.22,0.48,1},gain=2.1,bias=0.06,
            preview={window=Color3.fromRGB(10,22,44),side=Color3.fromRGB(14,30,58),card=Color3.fromRGB(26,56,104),accent=Color3.fromRGB(110,180,255),text=Color3.fromRGB(255,255,255)}},
        {id="night",name="Black / Blue",dir={0.30,0.55,1},gain=1.12,bias=0.012,accentHue=219,
            preview={window=Color3.fromRGB(8,10,16),side=Color3.fromRGB(11,14,22),card=Color3.fromRGB(22,30,50),accent=Color3.fromRGB(60,140,255),text=Color3.fromRGB(235,238,245)}},
    }
    local THEME_BY_ID={}
    for _,theme in ipairs(THEMES) do THEME_BY_ID[theme.id]=theme end
    local LIMITS={opacityMin=35,opacityMax=100,fontMin=85,fontMax=115,sizeMin=60,sizeMax=150}
    local SURFACE_LIMIT=0.36

    -- Where a colour sits between "renderer neutral grey" (0) and "this theme's tint" (1). A value the renderer just wrote is
    -- neutral; a value we wrote is tinted; a tween between the two lands in between, so the theme is applied the same way all along.
    local function classify(r,g,b,theme)
        local v=math.max(r,g,b)
        if v<=1e-4 then return "surface",0 end
        local ur,ug,ub=r/v,g/v,b/v
        local d=theme.dir
        local sx,sy,sz=d[1]-1,d[2]-1,d[3]-1
        local sl=sx*sx+sy*sy+sz*sz
        if sl>=0.01 then
            local t=math.clamp(((ur-1)*sx+(ug-1)*sy+(ub-1)*sz)/sl,0,1)
            local rx,ry,rz=ur-(1+t*sx),ug-(1+t*sy),ub-(1+t*sz)
            if math.sqrt(rx*rx+ry*ry+rz*rz)>=0.1 then return "other",0 end
            if t>=0.15 then return "surface",t end
        else
            local dn=math.sqrt((1-ur)^2+(1-ug)^2+(1-ub)^2)
            if dn>=0.22 then return "other",0 end
        end
        if v>SURFACE_LIMIT then return "other",0 end
        return "surface",0
    end
    local function surface(r,g,b,theme,phi)
        local v=math.max(r,g,b)
        local original=math.max((v-phi*theme.bias)/(1+phi*(theme.gain-1)),0)
        local out=math.clamp(original*theme.gain+theme.bias,0,1)
        local d=theme.dir
        return out*d[1],out*d[2],out*d[3]
    end
    local function accent(r,g,b,theme)
        if not theme.accentHue then return r,g,b end
        local h,s,v=toHsv(r,g,b)
        if h>=170 and h<=212 and s>0.35 and v>0.35 then return fromHsv(theme.accentHue,s,v) end
        return r,g,b
    end
    -- allowSurface false = text / image tints: only the highlight colour moves, never the greys
    local function themed(color,theme,allowSurface)
        if theme.identity then return color end
        local r,g,b=color.R,color.G,color.B
        if allowSurface then
            local kind,phi=classify(r,g,b,theme)
            if kind=="surface" then
                local sr,sg,sb=surface(r,g,b,theme,phi)
                return Color3.new(sr,sg,sb)
            end
        end
        local ar,ag,ab=accent(r,g,b,theme)
        if ar==r and ag==g and ab==b then return color end
        return Color3.new(ar,ag,ab)
    end
    -- the colour the renderer meant, recovered from something it (or a tween between its values) just wrote
    local function recover(color,theme)
        if theme.identity then return color end
        local kind,phi=classify(color.R,color.G,color.B,theme)
        if kind=="surface" and phi>0 then
            local v=math.max(color.R,color.G,color.B)
            local original=math.max((v-phi*theme.bias)/(1+phi*(theme.gain-1)),0)
            return Color3.new(original,original,original)
        end
        return color
    end
    local function near(a,b)
        return math.abs(a.R-b.R)<0.0015 and math.abs(a.G-b.G)<0.0015 and math.abs(a.B-b.B)<0.0015
    end

    ---------------------------------------------------------------- saved choices
    local FOLDER,FILE="NCHUB","NCHUB/gui-studio.json"
    local writer=host.writefile or writefile
    local reader=host.readfile or readfile
    local exists=host.isfile or isfile
    local folder=host.makefolder or makefolder
    local state={theme="black",opacity=100,font=100,size=100}
    local function sanitize(data)
        local out={theme="black",opacity=100,font=100,size=100}
        if type(data)=="table" then
            if type(data.theme)=="string" and THEME_BY_ID[data.theme] then out.theme=data.theme end
            local opacity,font=tonumber(data.opacity),tonumber(data.font)
            if opacity then out.opacity=math.clamp(math.floor(opacity/5+0.5)*5,LIMITS.opacityMin,LIMITS.opacityMax) end
            local size=tonumber(data.size)
            if size then out.size=math.clamp(math.floor(size+0.5),LIMITS.sizeMin,LIMITS.sizeMax) end
            if font then out.font=math.clamp(math.floor(font/5+0.5)*5,LIMITS.fontMin,LIMITS.fontMax) end
        end
        return out
    end
    pcall(function()
        if type(reader)=="function" and type(exists)=="function" and exists(FILE) then
            state=sanitize(HttpService:JSONDecode(reader(FILE)))
            state.theme = "black"
        end
    end)
    local saveDue=nil
    local function saveNow()
        saveDue=nil
        if type(writer)~="function" then return end
        pcall(function()
            if type(folder)=="function" then pcall(folder,FOLDER) end
            writer(FILE,HttpService:JSONEncode({theme=state.theme,opacity=state.opacity,font=state.font,size=state.size}))
        end)
    end
    local function isDefault() return state.theme=="black" and state.opacity==100 and state.font==100 end   -- colours / text only
    local function allDefault() return isDefault() and state.size==100 end

    ---------------------------------------------------------------- the engine: every colour / alpha / text size is derived from what the renderer set
    local registry=weak()        -- instance -> entry
    local queue,queueAt={},1
    local engineOn=false
    local applyList,applyAt={},1
    local function theme() return THEME_BY_ID[state.theme] or THEMES[1] end
    local TEXT_CLASS={TextLabel=true,TextButton=true,TextBox=true}
    local IMAGE_CLASS={ImageLabel=true,ImageButton=true}
    local FRAME_CLASS={Frame=true,ScrollingFrame=true,TextLabel=true,TextButton=true,TextBox=true,ImageLabel=true,ImageButton=true,CanvasGroup=true}

    local function put(inst,entry,prop,value)
        entry.put[prop]=value
        pcall(function() inst[prop]=value end)
    end
    local function opacityOf(original)
        if original>=0.999 then return original end
        return 1-(1-original)*(state.opacity/100)
    end
    local function sizeOf(entry)
        local scale=state.font/100
        if scale>1 and entry.wrapped then return entry.size end
        return math.max(8,math.floor(entry.size*scale+0.5))
    end
    local function applyEntry(inst,entry)
        local current=theme()
        if entry.bg then put(inst,entry,"BackgroundColor3",themed(entry.bg,current,true)) end
        if entry.alpha then put(inst,entry,"BackgroundTransparency",opacityOf(entry.alpha)) end
        if entry.text then put(inst,entry,"TextColor3",themed(entry.text,current,false)) end
        if entry.image then put(inst,entry,"ImageColor3",themed(entry.image,current,false)) end
        if entry.stroke then put(inst,entry,"Color",themed(entry.stroke,current,true)) end
        if entry.size then
            put(inst,entry,"TextSize",sizeOf(entry))
            if entry.cut then
                put(inst,entry,"TextTruncate",(state.font>100) and Enum.TextTruncate.AtEnd or entry.cut)
            end
        end
    end
    local function onForeign(inst,entry,prop)
        local ok,value=pcall(function() return inst[prop] end)
        if not ok or value==nil then return end
        local last=entry.put[prop]
        if last~=nil then
            if type(value)=="number" then
                if math.abs(value-last)<1e-4 then return end
            elseif typeof(value)=="Color3" then
                if near(value,last) then return end
            elseif value==last then return end
        end
        local current=theme()
        if prop=="BackgroundColor3" then entry.bg=recover(value,current)
        elseif prop=="BackgroundTransparency" then entry.alpha=value
        elseif prop=="TextColor3" then entry.text=value
        elseif prop=="ImageColor3" then entry.image=value
        elseif prop=="Color" then entry.stroke=recover(value,current)
        elseif prop=="TextSize" then entry.size=value end
        applyEntry(inst,entry)
    end
    local function track(inst)
        if registry[inst] or not alive then return end
        local ok,class=pcall(function() return inst.ClassName end)
        if not ok then return end
        if inst:GetAttribute("NCNoTheme") or inst.Name=="TabSelection" then return end
        local entry={put={}}
        local watch={}
        if FRAME_CLASS[class] then
            entry.bg=inst.BackgroundColor3;watch[#watch+1]="BackgroundColor3"
            local size=inst.AbsoluteSize
            -- also frames that start fully transparent: popups fade in later and must follow the opacity choice
            if size.X>=60 and size.Y>=24 then
                entry.alpha=inst.BackgroundTransparency;watch[#watch+1]="BackgroundTransparency"
            end
        end
        if TEXT_CLASS[class] then
            entry.text=inst.TextColor3;watch[#watch+1]="TextColor3"
            if not inst.TextScaled then
                entry.size=inst.TextSize;watch[#watch+1]="TextSize"
                entry.wrapped=inst.TextWrapped==true
                if class~="TextBox" and not entry.wrapped and inst.TextTruncate==Enum.TextTruncate.None then
                    entry.cut=inst.TextTruncate
                end
            end
        elseif IMAGE_CLASS[class] then
            entry.image=inst.ImageColor3;watch[#watch+1]="ImageColor3"
        elseif class=="UIStroke" then
            entry.stroke=inst.Color;watch[#watch+1]="Color"
        end
        if #watch==0 then return end
        registry[inst]=entry
        for _,prop in ipairs(watch) do
            -- not kept in `links`: these end with the instance, and rebuilt lists must not pile up here
            inst:GetPropertyChangedSignal(prop):Connect(function()
                if alive then onForeign(inst,entry,prop) end
            end)
        end
        applyEntry(inst,entry)
    end
    local function enqueue(inst)
        if engineOn and not registry[inst] then queue[#queue+1]=inst end
    end
    local screens={}
    local function requestApply()
        if not engineOn then
            engineOn=true
            for gui in pairs(screens) do
                for _,node in ipairs(gui:GetDescendants()) do enqueue(node) end
            end
        end
        applyList={}
        for inst in pairs(registry) do applyList[#applyList+1]=inst end
        applyAt=1
    end
    local uiRefresh={}   -- page -> section refresher
    local function changed()
        saveDue=os.clock()+0.6
        requestApply()
        for _,refresh in pairs(uiRefresh) do pcall(refresh) end
    end

    ---------------------------------------------------------------- small widget kit
    local FONT
    pcall(function() FONT=Font.new("rbxasset://fonts/families/Roboto.json",Enum.FontWeight.Medium,Enum.FontStyle.Normal) end)
    local function make(class,props,parent)
        local node=Instance.new(class)
        for key,value in pairs(props) do node[key]=value end
        if parent then node.Parent=parent end
        return node
    end
    local function corner(node,radius) return make("UICorner",{CornerRadius=UDim.new(0,radius)},node) end
    local function label(parent,props)
        props.BackgroundTransparency=1
        props.BorderSizePixel=0
        props.TextXAlignment=props.TextXAlignment or Enum.TextXAlignment.Left
        props.TextYAlignment=props.TextYAlignment or Enum.TextYAlignment.Center
        if FONT then props.FontFace=FONT end
        return make("TextLabel",props,parent)
    end
    local function exempt(node)
        node:SetAttribute("NCNoTheme",true)
        return node
    end
    -- Window parts sit directly under Window; older renderer copies are searched deeper now and then.
    local attempts={}
    local function part(gui,name)
        local window=gui:FindFirstChild("Window")
        local direct=window and window:FindFirstChild(name)
        if direct then return direct end
        local count=(attempts[gui] or 0)
        if count%10==0 then return gui:FindFirstChild(name,true) end
        return nil
    end

    ---------------------------------------------------------------- window controls: red / yellow / green dots -> one collapse button
    local function line(parent,x1,y1,x2,y2,scale,thick,color)
        local dx,dy=(x2-x1)*scale,(y2-y1)*scale
        local length=math.sqrt(dx*dx+dy*dy)+thick*0.6
        return make("Frame",{Name="Stroke",AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=color,BorderSizePixel=0,
            Position=UDim2.fromOffset((x1+x2)/2*scale,(y1+y2)/2*scale),Size=UDim2.fromOffset(length,thick),
            Rotation=math.deg(math.atan2(dy,dx)),ZIndex=6},parent)
    end
    local chromed=weak()
    local function chrome(gui)
        if chromed[gui] then return end
        local top=part(gui,"Topbar")
        local minimize=top and top:FindFirstChild("Minimize")
        if not minimize or not (minimize:IsA("TextButton") or minimize:IsA("ImageButton")) then return end
        chromed[gui]=true
        local hidden={}
        for _,name in ipairs({"Trash","Discord"}) do
            local button=top:FindFirstChild(name)
            if button then
                hidden[#hidden+1]={button,button.Visible}
                button.Visible=false
            end
        end
        local dot=minimize:FindFirstChild("Dot")
        local dotWas=dot and dot.Visible
        if dot then dot.Visible=false end
        local oldPosition,oldSize=minimize.Position,minimize.Size
        minimize.Position=UDim2.new(1,-42,0.5,-17)
        minimize.Size=UDim2.fromOffset(32,34)
        local back=exempt(make("Frame",{Name="NCCollapseBack",AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(255,255,255),
            BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(28,28),ZIndex=4},minimize))
        corner(back,7)
        local icon=exempt(make("Frame",{Name="NCCollapse",AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,BorderSizePixel=0,
            Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(16,16),ZIndex=5},minimize))
        local strokes={}
        local resting=Color3.fromRGB(205,205,205)
        local k=16/24
        for _,segment in ipairs({{4,14,10,14},{10,14,10,20},{20,10,14,10},{14,10,14,4},{14,10,21,3},{3,21,10,14}}) do
            strokes[#strokes+1]=exempt(line(icon,segment[1],segment[2],segment[3],segment[4],k,1.6,resting))
        end
        local function hover(on)
            back.BackgroundTransparency=on and 0.9 or 1
            for _,stroke in ipairs(strokes) do stroke.BackgroundColor3=on and Color3.fromRGB(255,255,255) or resting end
        end
        link(minimize.MouseEnter:Connect(function() hover(true) end))
        link(minimize.MouseLeave:Connect(function() hover(false) end))
        chromed[gui]={undo=function()
            for _,item in ipairs(hidden) do pcall(function() item[1].Visible=item[2] end) end
            if dot then pcall(function() dot.Visible=dotWas end) end
            pcall(function() minimize.Position=oldPosition;minimize.Size=oldSize end)
            pcall(function() back:Destroy();icon:Destroy() end)
        end}
    end

    ---------------------------------------------------------------- window size: the whole window is the renderer's own UIScale, so everything moves and scales together
    local sizers=weak()      -- gui -> {scale=UIScale, base=number, put=number|nil}
    local uiRefreshSize={}   -- page -> function refreshing the size slider
    local clampDue=nil
    local function viewport(gui)
        local size=gui.AbsoluteSize
        if size and size.X>0 and size.Y>0 then return size end
        return nil
    end
    -- the largest multiplier that still fits the screen
    local function effective(gui,rec)
        local want=state.size/100
        local panel=gui:FindFirstChild("Window")
        local view=viewport(gui)
        if panel and view and rec.base>0.3 then
            local fit=math.min((view.X-8)/(panel.Size.X.Offset*rec.base),(view.Y-8)/(panel.Size.Y.Offset*rec.base))
            want=math.min(want,fit)
        end
        want=math.max(want,0.4)
        if rec.dock and view and panel and rec.base>0 then
            local fit=(view.X-2*rec.margin-2)/((panel.Size.X.Offset+rec.dock)*rec.base)
            want=math.min(want,math.max(0.001,fit))
        end
        return want
    end
    local function writeScale(rec,gui)
        local mult=effective(gui,rec)
        if math.abs(mult-1)<1e-4 then
            rec.put=nil
            if math.abs(rec.scale.Scale-rec.base)>1e-5 then rec.scale.Scale=rec.base end
        else
            rec.put=rec.base*mult
            rec.scale.Scale=rec.put
        end
    end
    -- keep the window on screen after it grew
    local function clampWindow(gui)
        local panel=gui:FindFirstChild("Window")
        local view=viewport(gui)
        if not panel or not view or not panel.Visible then return end
        local origin,size,at=gui.AbsolutePosition,panel.AbsoluteSize,panel.AbsolutePosition
        if size.X<=0 or size.Y<=0 then return end
        local dx,dy=0,0
        if size.X>=view.X then dx=origin.X-at.X
        elseif at.X<origin.X then dx=origin.X-at.X
        elseif at.X+size.X>origin.X+view.X then dx=origin.X+view.X-(at.X+size.X) end
        if size.Y>=view.Y then dy=origin.Y-at.Y
        elseif at.Y<origin.Y then dy=origin.Y-at.Y
        elseif at.Y+size.Y>origin.Y+view.Y then dy=origin.Y+view.Y-(at.Y+size.Y) end
        if math.abs(dx)>0.5 or math.abs(dy)>0.5 then
            local position=panel.Position
            panel.Position=UDim2.new(position.X.Scale,position.X.Offset+dx,position.Y.Scale,position.Y.Offset+dy)
        end
    end
    -- user changed the size: scale around the centre, then move the centre so the top-left corner stays where it was
    local function applySize(gui,rec,keepCorner)
        if not rec or not rec.scale.Parent then return end
        local panel=gui:FindFirstChild("Window")
        local before=rec.scale.Scale
        writeScale(rec,gui)
        if keepCorner and panel and panel.Visible and rec.base>0.3 and before>0.3 then
            local grew=rec.scale.Scale-before
            local position=panel.Position
            panel.Position=UDim2.new(position.X.Scale,position.X.Offset+grew*panel.Size.X.Offset/2,position.Y.Scale,position.Y.Offset+grew*panel.Size.Y.Offset/2)
            clampDue=os.clock()+0.08
        end
    end
    local function changedSize()
        saveDue=os.clock()+0.6
        for gui,rec in pairs(sizers) do
            if type(rec)=="table" then applySize(gui,rec,true) end
        end
        for _,refresh in pairs(uiRefresh) do pcall(refresh) end
    end
    local function resizer(gui)
        if sizers[gui] then return end
        local panel=gui:FindFirstChild("Window")
        local scale=panel and panel:FindFirstChildOfClass("UIScale")
        if not panel or not scale then return end
        local rec={scale=scale,base=scale.Scale,put=nil}
        sizers[gui]=rec
        local native=hub.NativeWindow
        native._fitDock=function(width,margin)
            rec.dock,rec.margin=width,margin
            writeScale(rec,gui)
            if not width then clampDue=os.clock()+0.04 end
        end
        -- the renderer rewrites its own scale (entrance, restore from the pill, screen size): keep its number as the base
        scale:GetPropertyChangedSignal("Scale"):Connect(function()
            if not alive then return end
            local value=scale.Scale
            if rec.put and math.abs(value-rec.put)<1e-5 then return end
            rec.base=value
            rec.put=nil
            if math.abs(effective(gui,rec)-1)>1e-4 then writeScale(rec,gui) end
        end)
        link(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if alive and sizers[gui] then applySize(gui,rec,false);clampDue=os.clock()+0.08 end
        end))
        if state.size~=100 then applySize(gui,rec,false) end
        -- Three rounded ridges share the original mouse and touch target.
        local grip=exempt(make("TextButton",{Name="NCResize",Active=true,AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,Text="",
            AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,0,1,0),Size=UDim2.fromOffset(30,30),ZIndex=40},panel))
        local back=exempt(make("Frame",{Name="Back",AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=1,BorderSizePixel=0,
            Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(22,22),ZIndex=41},grip))
        corner(back,5)
        local icon=exempt(make("Frame",{Name="ResizeGrip",BackgroundTransparency=1,BorderSizePixel=0,
            Position=UDim2.fromOffset(8,8),Size=UDim2.fromOffset(14,14),ZIndex=42},grip))
        local resting=Color3.fromRGB(164,164,164)
        local parts={}
        for _,start in ipairs({1,5.5,10}) do
            local ridge=exempt(line(icon,start,13,13,start,1,1.65,resting))
            corner(ridge,2)
            parts[#parts+1]=ridge
        end
        local function paint(on)
            back.BackgroundTransparency=on and 0.9 or 1
            for _,item in ipairs(parts) do item.BackgroundColor3=on and Color3.fromRGB(255,255,255) or resting end
        end
        local dragging,dragType,startPointer,startSize,startAbs=false,nil,nil,100,nil
        link(grip.MouseEnter:Connect(function() paint(true) end))
        link(grip.MouseLeave:Connect(function() if not dragging then paint(false) end end))
        link(grip.InputBegan:Connect(function(input)
            if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
            if native._openDropdown then native._openDropdown:SetOpen(false) end
            local size=panel.AbsoluteSize
            if size.X<=0 or size.Y<=0 then return end
            dragging,dragType=true,input.UserInputType
            startPointer=Vector2.new(input.Position.X,input.Position.Y)
            startSize,startAbs=state.size,size
            paint(true)
        end))
        link(UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            local mouse=dragType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement
            local touch=dragType==Enum.UserInputType.Touch and input.UserInputType==Enum.UserInputType.Touch
            if not (mouse or touch) then return end
            local dx,dy=input.Position.X-startPointer.X,input.Position.Y-startPointer.Y
            local ratio=1+(dx/startAbs.X+dy/startAbs.Y)/2
            local picked=math.clamp(math.floor(startSize*ratio+0.5),LIMITS.sizeMin,LIMITS.sizeMax)
            if picked~=state.size then
                state.size=picked
                changedSize()
            end
        end))
        link(UserInputService.InputEnded:Connect(function(input)
            if dragging and input.UserInputType==dragType then
                dragging,dragType=false,nil
                paint(false)
                clampDue=os.clock()+0.02
            end
        end))
        rec.undo=function()
            native._fitDock=nil
            pcall(function() grip:Destroy() end)
            pcall(function() scale.Scale=rec.base end)
        end
    end

    ---------------------------------------------------------------- selected tab: the stock highlight is nearly invisible on a dark game scene
    local boosted=weak()
    local function boost(gui)
        local list=part(gui,"TabList")
        local selection=list and list:FindFirstChild("TabSelection")
        if not selection or boosted[selection] then return end
        boosted[selection]=true
        selection:SetAttribute("NCNoTheme",true)
        local fill=Color3.fromRGB(58,58,58)
        local function paint()
            if selection:GetAttribute("NCNeuOwned") then return end
            if selection.BackgroundColor3~=fill then selection.BackgroundColor3=fill end
            if selection.BackgroundTransparency>0.3 then selection.BackgroundTransparency=0.3 end
        end
        local stroke=exempt(make("UIStroke",{Name="NCTabStroke",ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(71,71,71),Thickness=1,Transparency=0.55},selection))
        local shade=make("UIGradient",{Rotation=90,Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.65,.65,.65))},selection)

        local was={color=selection.BackgroundColor3,alpha=selection.BackgroundTransparency}
        link(selection:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function() if alive then paint() end end))
        link(selection:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() if alive then paint() end end))
        paint()
        boosted[selection]={undo=function()
            pcall(function() stroke:Destroy();shade:Destroy() end)
            pcall(function() selection.BackgroundColor3=was.color;selection.BackgroundTransparency=was.alpha end)
        end}
    end

    ---------------------------------------------------------------- profile card: Free / Premium for maps whose bootstrap badge is not mounted
    local TIERS={
        FREE={color=Color3.fromRGB(205,205,205),width=58,icon="rbxassetid://112013913867836"},
        PREMIUM={color=Color3.fromRGB(205,205,205),width=84,icon="rbxassetid://105103561540296"},
    }
    local tiered=weak()
    local function tier(gui)
        local features=host.DevilPrivateFeatures
        if type(features)~="table" then features=_G.DevilPrivateFeatures end
        local premium=type(features)=="table" and features.premium
        if type(premium)~="boolean" then
            local rawTier=(type(host.LRM_KeyTier)=="string" and host.LRM_KeyTier) or (type(LRM_KeyTier)=="string" and LRM_KeyTier) or nil
            if type(rawTier)=="string" then
                local low=rawTier:lower()
                if low=="premium" then premium=true elseif low=="free" then premium=false end
            end
        end
        if type(premium)~="boolean" then return end
        local name=premium and "PREMIUM" or "FREE"
        if tiered[gui]==name then return end
        local card=gui:FindFirstChild("ProfileCard",true)
        local frame=card and card:FindFirstChild("ProfileTier")
        local icon=frame and frame:FindFirstChild("TierIcon")
        local text=frame and frame:FindFirstChild("TierText")
        if not (frame and icon and text) then return end
        -- another mount (the header badge) already shows a tier: leave it
        if frame.Visible and text.Text~="" and text.Text~=name and tiered[gui]==nil then return end
        local style=TIERS[name]
        frame.BackgroundColor3=style.color
        frame.Size=UDim2.fromOffset(style.width,16)
        icon.Image=style.icon
        icon.ImageColor3=style.color
        icon.Visible=true
        text.Text=name
        text.TextColor3=style.color
        text.Position=UDim2.fromOffset(21,0)
        text.Size=UDim2.new(1,-25,1,0)
        frame.Visible=true
        tiered[gui]=name
    end

    ---------------------------------------------------------------- the Interface section inside Settings
    local injected=weak()   -- page -> bundle
    local function settingsPage(gui)
        local list=part(gui,"TabList")
        local content=part(gui,"Content")
        if not list or not content then return nil end
        local labels,pages={},{}
        for _,node in ipairs(list:GetChildren()) do
            if node.Name=="Label" and node:IsA("TextLabel") then labels[#labels+1]=node end
        end
        for _,node in ipairs(content:GetChildren()) do
            if node:IsA("ScrollingFrame") and string.sub(node.Name,-4)=="Page" then pages[#pages+1]=node end
        end
        if #labels==0 or #labels~=#pages then return nil end
        local best,exact
        for index,node in ipairs(labels) do
            local text=string.lower(node.Text or "")
            if text=="settings" or text=="setting" or text=="\224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178" or text=="config" then exact=exact or index end
            if not best and (string.find(text,"setting",1,true) or string.find(text,"\224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178",1,true) or string.find(text,"config",1,true)) then best=index end
        end
        -- a map without Settings keeps its options under System
        local system,systemExact
        for index,node in ipairs(labels) do
            local text=string.lower(node.Text or "")
            if text=="system" or text=="\224\184\163\224\184\176\224\184\154\224\184\154" then systemExact=systemExact or index end
            if not system and string.find(text,"system",1,true) then system=index end
        end
        -- no Settings and no System (Native Southerner): the home tab "Studio" carries the Interface section
        local studio
        for index,node in ipairs(labels) do
            if string.lower(node.Text or "")=="studio" then studio=studio or index end
        end
        local pick=exact or best or systemExact or system or studio
        return pick and pages[pick] or nil
    end
    local function build(page)
        local left=page:FindFirstChild("Left")
        if not left then return nil end
        local width=left.Size.X.Offset
        if width<200 then width=292 end
        local bundle={}
        local root=make("Frame",{Name="GuiStudio",BackgroundTransparency=1,BorderSizePixel=0,LayoutOrder=0,
            Size=UDim2.fromOffset(width,10),ZIndex=2},left)
        label(root,{Name="Title",Position=UDim2.fromOffset(2,1),Size=UDim2.fromOffset(width-4,24),Text="Interface",
            TextColor3=Color3.fromRGB(176,176,176),TextSize=14,ZIndex=3})
        local function card(y,height,name)
            local node=make("Frame",{Name=name,BackgroundColor3=Color3.fromRGB(13,13,13),BorderSizePixel=0,
                Position=UDim2.fromOffset(0,y),Size=UDim2.fromOffset(width,height),ZIndex=4},root)
            corner(node,7)
            make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(38,38,38),Thickness=1,Transparency=0.72},node)
            return node
        end
        local y=30

        -- theme card
        local themeHeight=28+2*56+10
        local themeCard=card(y,themeHeight,"Theme")
        label(themeCard,{Name="Name",Position=UDim2.fromOffset(12,7),Size=UDim2.fromOffset(width-24,18),Text="Theme",TextColor3=Color3.fromRGB(190,190,190),TextSize=14,ZIndex=6})
        local gap=8
        local cellW=math.floor((width-24-gap)/2)
        local cells={}
        for index,option in ipairs(THEMES) do
            local column,row=(index-1)%2,math.floor((index-1)/2)
            local cell=make("TextButton",{Name="Theme_"..option.id,AutoButtonColor=false,Active=true,Text="",BackgroundColor3=Color3.fromRGB(17,17,17),
                BorderSizePixel=0,Position=UDim2.fromOffset(12+column*(cellW+gap),28+row*56),Size=UDim2.fromOffset(cellW,50),ZIndex=6},themeCard)
            corner(cell,6)
            local stroke=make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(43,43,43),Thickness=1,Transparency=0.4},cell)
            -- a miniature window in the theme's own colours (exempt from theming so it always shows the real shade)
            local p=option.preview
            local mini=exempt(make("Frame",{Name="Preview",BackgroundColor3=p.window,BorderSizePixel=0,Position=UDim2.fromOffset(8,8),Size=UDim2.fromOffset(48,34),ZIndex=7,ClipsDescendants=true},cell))
            corner(mini,5)
            exempt(make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.82},mini))
            exempt(make("Frame",{Name="Side",BackgroundColor3=p.side,BorderSizePixel=0,Size=UDim2.fromOffset(13,34),ZIndex=8},mini))
            exempt(make("Frame",{Name="Bar",BackgroundColor3=p.card,BorderSizePixel=0,Position=UDim2.fromOffset(16,4),Size=UDim2.fromOffset(28,5),ZIndex=8},mini))
            exempt(make("Frame",{Name="Card",BackgroundColor3=p.card,BorderSizePixel=0,Position=UDim2.fromOffset(16,12),Size=UDim2.fromOffset(28,9),ZIndex=8},mini))
            exempt(make("Frame",{Name="Line",BackgroundColor3=p.text,BorderSizePixel=0,Position=UDim2.fromOffset(18,15),Size=UDim2.fromOffset(14,2),ZIndex=9},mini))
            exempt(make("Frame",{Name="Accent",BackgroundColor3=p.accent,BorderSizePixel=0,Position=UDim2.fromOffset(16,25),Size=UDim2.fromOffset(18,4),ZIndex=8},mini))
            exempt(make("Frame",{Name="Dot",BackgroundColor3=p.accent,BorderSizePixel=0,Position=UDim2.fromOffset(3,5),Size=UDim2.fromOffset(7,3),ZIndex=9},mini))
            label(cell,{Name="Text",Position=UDim2.fromOffset(64,4),Size=UDim2.fromOffset(cellW-70,42),Text=option.name,TextColor3=Color3.fromRGB(205,205,205),
                TextSize=13,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=7})
            link(cell.Activated:Connect(function()
                if state.theme~=option.id then state.theme=option.id;changed() end
            end))
            cells[option.id]={cell=cell,stroke=stroke}
        end
        y=y+themeHeight+8

        -- sliders
        local function slider(name,minimum,maximum,get,set,format,after)
            local node=card(y,48,name)
            label(node,{Name="Name",Position=UDim2.fromOffset(12,6),Size=UDim2.fromOffset(width-96,18),Text=name,TextColor3=Color3.fromRGB(190,190,190),TextSize=14,ZIndex=6})
            local value=label(node,{Name="Value",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-12,0,6),Size=UDim2.fromOffset(70,18),Text="",
                TextColor3=Color3.fromRGB(166,166,166),TextSize=13,TextXAlignment=Enum.TextXAlignment.Right,ZIndex=6})
            local track=make("Frame",{Name="Track",BackgroundColor3=Color3.fromRGB(43,43,43),BorderSizePixel=0,Position=UDim2.fromOffset(12,33),Size=UDim2.fromOffset(width-24,6),ZIndex=6},node)
            corner(track,3)
            local fill=make("Frame",{Name="Fill",BackgroundColor3=Color3.fromRGB(123,123,123),BorderSizePixel=0,Size=UDim2.fromScale(0,1),ZIndex=7},track)
            corner(fill,3)
            local knob=make("Frame",{Name="Knob",AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(235,235,235),BorderSizePixel=0,
                Position=UDim2.fromScale(0,0.5),Size=UDim2.fromOffset(14,14),ZIndex=8},track)
            corner(knob,7)
            make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(0,0,0),Thickness=1,Transparency=0.6},knob)
            local hit=make("TextButton",{Name="Hit",Active=true,AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,Text="",
                Position=UDim2.fromOffset(4,22),Size=UDim2.fromOffset(width-8,26),ZIndex=9},node)
            local function show()
                local alpha=math.clamp((get()-minimum)/(maximum-minimum),0,1)
                fill.Size=UDim2.fromScale(alpha,1)
                knob.Position=UDim2.fromScale(alpha,0.5)
                value.Text=format(get())
            end
            local dragging,dragType=false,nil
            local function fromX(x)
                local size=track.AbsoluteSize.X
                if size<=0 then return end
                local alpha=math.clamp((x-track.AbsolutePosition.X)/size,0,1)
                local picked=math.clamp(math.floor((minimum+(maximum-minimum)*alpha)/5+0.5)*5,minimum,maximum)
                if picked~=get() then set(picked);(after or changed)() else show() end
            end
            link(hit.InputBegan:Connect(function(input)
                if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
                dragging,dragType=true,input.UserInputType
                fromX(input.Position.X)
            end))
            link(UserInputService.InputChanged:Connect(function(input)
                if not dragging then return end
                local mouse=dragType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement
                local touch=dragType==Enum.UserInputType.Touch and input.UserInputType==Enum.UserInputType.Touch
                if mouse or touch then fromX(input.Position.X) end
            end))
            link(UserInputService.InputEnded:Connect(function(input)
                if dragging and input.UserInputType==dragType then dragging,dragType=false,nil end
            end))
            y=y+48+8
            return show
        end
        local showOpacity=slider("Opacity",LIMITS.opacityMin,LIMITS.opacityMax,function() return state.opacity end,function(v) state.opacity=v end,function(v) return v.."%" end)
        local showFont=slider("Font Size",LIMITS.fontMin,LIMITS.fontMax,function() return state.font end,function(v) state.font=v end,function(v) return v.."%" end)
        local showSize=slider("Window Size",LIMITS.sizeMin,LIMITS.sizeMax,function() return state.size end,function(v) state.size=v end,function(v) return v.."%" end,changedSize)

        -- reset
        local resetCard=card(y,36,"Reset")
        local reset=make("TextButton",{Name="ResetButton",Active=true,AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,Text="",
            Size=UDim2.fromScale(1,1),ZIndex=9},resetCard)
        label(resetCard,{Name="Text",Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(width-24,20),Text="Reset Interface",TextColor3=Color3.fromRGB(190,190,190),TextSize=14,
            TextXAlignment=Enum.TextXAlignment.Center,ZIndex=6})
        link(reset.Activated:Connect(function()
            if not allDefault() then
                local sizeWas=state.size
                state.theme,state.opacity,state.font,state.size="black",100,100,100
                changed()
                if sizeWas~=100 then changedSize() end
            end
        end))
        y=y+36
        root.Size=UDim2.fromOffset(width,y)

        function bundle.refresh()
            for id,item in pairs(cells) do
                local on=id==state.theme
                item.stroke.Color=on and Color3.fromRGB(70,210,245) or Color3.fromRGB(43,43,43)
                item.stroke.Thickness=on and 1.5 or 1
                item.stroke.Transparency=on and 0 or 0.4
            end
            showOpacity();showFont();showSize()
        end
        bundle.root=root
        bundle.refresh()
        return bundle
    end
    local studioDone=weak()
    local function studio(gui)
        if studioDone[gui] then return end
        local page=settingsPage(gui)
        if not page then return end
        local left=page:FindFirstChild("Left")
        if injected[page] or (left and left:FindFirstChild("GuiStudio")) then studioDone[gui]=true;return end
        local ok,bundle=pcall(build,page)
        if not ok or not bundle then
            shared.NullCoreGuiStudioLastError=tostring(bundle)
            return
        end
        studioDone[gui]=true
        injected[page]=bundle
        uiRefresh[page]=bundle.refresh
        if engineOn then
            for _,node in ipairs(bundle.root:GetDescendants()) do enqueue(node) end
            enqueue(bundle.root)
        end
    end

    ---------------------------------------------------------------- windows
    local function isR1n(gui)
        if gui~=hub.Gui and gui~=hub.FloatingGui then return false end
        return gui:IsA("ScreenGui") and (gui:GetAttribute("NullCoreRenderer")=="R1n" or gui.Name=="LowyxProjectUI")
    end
    local function adopt(gui)
        if screens[gui] then return end
        local record={}
        screens[gui]=record
        record.added=gui.DescendantAdded:Connect(function(node) enqueue(node) end)
        record.gone=gui.Destroying:Connect(function()
            screens[gui]=nil
            pcall(function() record.added:Disconnect() end)
            pcall(function() record.gone:Disconnect() end)
        end)
        if engineOn then for _,node in ipairs(gui:GetDescendants()) do enqueue(node) end end
    end
    local settled=false
    local ownScreens={}
    if hub.Gui then ownScreens[#ownScreens+1]=hub.Gui end
    if hub.FloatingGui and hub.FloatingGui~=hub.Gui then ownScreens[#ownScreens+1]=hub.FloatingGui end
    local function discover()
        for _,gui in ipairs(ownScreens) do
            if gui and gui.Parent and isR1n(gui) and not screens[gui] then
                settled=false
                adopt(gui)
            end
        end
    end
    local function ensure()
        local allDone=true
        for gui in pairs(screens) do
            local n=(attempts[gui] or 0)+1
            attempts[gui]=n
            if n<8 then allDone=false end
            pcall(chrome,gui)
            pcall(studio,gui)
            pcall(resizer,gui)
            pcall(boost,gui)
            pcall(tier,gui)
        end
        if allDone and next(screens)~=nil then settled=true end
    end
    if not isDefault() then engineOn=true end
    discover()
    ensure()
    local sweep=0
    link(RunService.Heartbeat:Connect(function(delta)
        if not alive then return end
        if queueAt>#queue and applyAt>#applyList and not clampDue and not saveDue and settled then return end
        -- registration of new nodes and theme passes are spread over frames
        local budget=180
        while budget>0 and queueAt<=#queue do
            local inst=queue[queueAt];queue[queueAt]=false;queueAt+=1;budget-=1
            if inst then pcall(track,inst) end
        end
        if queueAt>#queue and queueAt>1 then queue,queueAt={},1 end
        local spent=0
        while spent<220 and applyAt<=#applyList do
            local inst=applyList[applyAt];applyList[applyAt]=false;applyAt+=1;spent+=1
            local entry=inst and registry[inst]
            if entry then pcall(applyEntry,inst,entry) end
        end
        if applyAt>#applyList and applyAt>1 then applyList,applyAt={},1 end
        if not settled then
            sweep+=math.clamp(tonumber(delta) or 0,0,0.25)
            if sweep>=0.5 then
                sweep=0
                discover()
                ensure()
            end
        end
        if clampDue and os.clock()>=clampDue then
            clampDue=nil
            for gui in pairs(screens) do pcall(clampWindow,gui) end
        end
        if saveDue and os.clock()>=saveDue then saveNow() end
    end))

    ---------------------------------------------------------------- unload: everything goes back to what the renderer drew
    local function cancel()
        if not alive then return end
        if saveDue then saveNow() end
        alive=false
        for inst,entry in pairs(registry) do
            pcall(function()
                if entry.bg then inst.BackgroundColor3=entry.bg end
                if entry.alpha then inst.BackgroundTransparency=entry.alpha end
                if entry.text then inst.TextColor3=entry.text end
                if entry.image then inst.ImageColor3=entry.image end
                if entry.stroke then inst.Color=entry.stroke end
                if entry.size then inst.TextSize=entry.size end
                if entry.cut then inst.TextTruncate=entry.cut end
            end)
        end
        for _,item in pairs(boosted) do
            if type(item)=="table" and item.undo then pcall(item.undo) end
        end
        for _,item in pairs(sizers) do
            if type(item)=="table" and item.undo then pcall(item.undo) end
        end
        for _,item in pairs(chromed) do
            if type(item)=="table" and item.undo then pcall(item.undo) end
        end
        for _,bundle in pairs(injected) do
            pcall(function() bundle.root:Destroy() end)
        end
        for _,connection in ipairs(links) do pcall(function() connection:Disconnect() end) end
        table.clear(links)
        for gui,record in pairs(screens) do
            pcall(function() record.added:Disconnect() end)
            pcall(function() record.gone:Disconnect() end)
            screens[gui]=nil
        end
        if shared.NullCoreGuiStudioCancel==cancel then shared.NullCoreGuiStudioCancel=nil end
    end
    shared.NullCoreGuiStudioCancel=cancel
    return {Destroy=cancel,State=state,Themes=THEMES,Math={classify=classify,themed=themed,recover=recover},Rescan=function() discover();ensure() end}
end
	end)()
local installUiPolish = (function()
-- Render the monochrome icon set.
-- GUI only: never calls a callback, never changes a config value.
return function(shared,host,game,task,result)
    if type(shared.NullCoreUiPolishCancel)=="function" then pcall(shared.NullCoreUiPolishCancel) end
    local mapName = gameName
    local glyphData={
[16]={
dumbbell="1,5,2,6,4;3,3,2,10,4;5,7,6,2,3;11,3,2,10,4;13,5,2,6,4;0,7,1,2,2;15,7,1,2,2",
film="1,2,14,1,4;1,13,14,1,4;1,2,1,12,4;14,2,1,12,4;3,2,1,1,2;6,2,1,1,2;9,2,1,1,2;12,2,1,1,2;3,13,1,1,2;6,13,1,1,2;9,13,1,1,2;12,13,1,1,2;6,5,1,6,4;7,6,1,4,4;8,7,1,2,4;9,7,1,2,2",
home="6,2,1,1,1;7,2,2,1,4;9,2,1,1,1;5,3,1,1,2;6,3,1,1,4;7,3,2,1,3;9,3,1,1,4;10,3,1,1,2;4,4,1,1,2;5,4,1,1,4;6,4,1,1,2;9,4,1,1,2;10,4,1,1,4;11,4,1,1,2;3,5,1,1,2;4,5,1,1,4;5,5,1,1,2;10,5,1,1,2;11,5,1,1,4;12,5,1,1,2;2,6,1,1,3;3,6,1,1,4;4,6,1,1,2;11,6,1,1,2;12,6,1,1,4;13,6,1,1,3;1,7,1,1,2;2,7,2,1,4;4,7,1,6,1;11,7,1,6,1;12,7,2,1,4;14,7,1,1,2;3,8,1,5,4;12,8,1,5,4;6,9,4,1,4;6,10,1,3,4;7,10,2,3,2;9,10,1,3,4;3,13,10,1,4;3,14,10,1,1",
gear="7,1,2,3,4;3,2,1,1,2;12,2,1,1,2;2,3,1,1,2;3,3,1,1,4;4,3,1,1,3;6,3,1,1,2;9,3,1,1,2;11,3,1,1,3;12,3,1,1,4;13,3,1,1,2;3,4,1,1,3;4,4,8,1,4;12,4,1,1,3;4,5,2,1,4;6,5,1,1,3;7,5,2,1,1;9,5,1,1,3;10,5,2,1,4;3,6,1,1,2;4,6,1,1,4;5,6,1,1,3;10,6,1,1,3;11,6,1,1,4;12,6,1,1,2;1,7,4,2,4;5,7,1,2,1;10,7,1,2,1;11,7,4,2,4;3,9,1,1,2;4,9,1,1,4;5,9,1,1,3;10,9,1,1,3;11,9,1,1,4;12,9,1,1,2;4,10,2,1,4;6,10,1,1,3;7,10,2,1,1;9,10,1,1,3;10,10,2,1,4;3,11,1,1,3;4,11,8,1,4;12,11,1,1,3;2,12,1,1,2;3,12,1,1,4;4,12,1,1,3;6,12,1,1,2;7,12,2,3,4;9,12,1,1,2;11,12,1,1,3;12,12,1,1,4;13,12,1,1,2;3,13,1,1,2;12,13,1,1,2",
bell="6,2,1,1,2;7,2,2,2,3;9,2,1,1,2;4,3,1,1,1;5,3,2,1,4;9,3,2,1,4;11,3,1,1,1;4,4,1,2,4;5,4,1,1,3;10,4,1,1,3;11,4,1,2,4;3,5,1,1,1;12,5,1,1,1;3,6,1,4,2;4,6,1,4,3;11,6,1,4,3;12,6,1,4,2;3,10,2,1,3;11,10,2,1,3;2,11,1,2,2;3,11,2,1,4;5,11,6,1,3;11,11,2,1,4;13,11,1,2,2;3,12,10,1,3;7,13,2,2,4",
chat="2,2,12,1,2;1,3,1,8,1;2,3,12,1,4;14,3,1,8,1;2,4,1,6,4;13,4,1,6,4;5,6,1,1,2;7,6,2,1,1;10,6,1,1,2;5,7,1,1,4;6,7,1,1,1;7,7,2,1,3;9,7,1,1,1;10,7,1,1,4;2,10,2,1,4;4,10,1,1,2;6,10,1,1,2;7,10,7,1,4;2,11,1,1,2;3,11,1,1,4;4,11,1,1,3;5,11,1,1,2;6,11,1,1,4;7,11,7,1,2;3,12,1,2,3;4,12,2,1,4;6,12,1,1,2;4,13,1,1,4;5,13,1,1,1",
list="2,3,1,2,2;3,3,1,2,4;6,3,8,2,3;2,7,1,2,2;3,7,1,2,4;6,7,8,2,3;2,11,1,2,2;3,11,1,2,4;6,11,8,2,3",
spark="12,1,1,1,2;12,2,1,1,4;6,3,1,2,2;10,3,1,1,2;11,3,3,1,4;14,3,1,1,2;7,4,1,1,1;11,4,1,1,1;12,4,1,1,4;6,5,1,2,4;7,5,1,1,2;12,5,1,1,2;5,6,1,1,1;7,6,1,1,3;4,7,1,1,1;5,7,1,1,2;6,7,2,1,4;8,7,1,1,1;1,8,2,1,2;3,8,7,1,4;10,8,1,1,3;11,8,1,1,2;12,8,1,1,1;2,9,1,1,1;3,9,1,1,2;4,9,1,1,3;5,9,4,1,4;9,9,1,1,3;10,9,1,1,2;5,10,1,1,1;6,10,2,1,4;6,11,1,1,4;7,11,1,1,3;6,12,1,1,3;7,12,1,1,2;6,13,1,1,2;6,14,1,1,1",
dice="2,2,1,1,3;3,2,10,1,4;13,2,1,1,3;2,3,1,10,4;3,3,1,1,3;4,3,8,1,2;12,3,1,1,3;13,3,1,10,4;3,4,1,1,2;5,4,1,1,2;6,4,1,1,1;12,4,1,6,2;3,5,2,1,2;5,5,1,1,4;6,5,1,1,3;3,6,1,6,2;4,6,1,1,1;5,6,1,1,3;6,6,1,1,1;7,7,2,2,4;9,9,1,1,1;10,9,1,1,3;11,9,1,1,1;9,10,1,1,3;10,10,1,1,4;11,10,2,1,2;9,11,1,1,1;10,11,1,1,2;12,11,1,1,2;3,12,1,1,3;4,12,8,1,2;12,12,1,1,3;2,13,1,1,3;3,13,10,1,4;13,13,1,1,3",
cart="1,2,3,1,4;4,2,1,1,1;1,3,2,1,2;3,3,1,1,4;4,3,1,1,2;3,4,1,1,3;4,4,10,1,4;14,4,1,2,2;3,5,1,1,2;4,5,1,3,4;5,5,8,1,2;13,5,1,2,4;3,6,1,1,1;12,6,1,1,2;5,7,1,1,1;12,7,2,1,3;4,8,1,1,3;5,8,1,1,2;12,8,1,1,4;13,8,1,1,1;4,9,1,1,2;5,9,1,1,4;6,9,5,1,3;11,9,2,1,4;4,10,1,1,1;5,10,7,1,3;12,10,1,1,2;5,11,2,1,1;11,11,1,1,2;4,12,1,2,1;5,12,2,2,4;7,12,1,2,1;10,12,2,2,4;12,12,1,2,2;5,14,2,1,1;11,14,1,1,1",
coin="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,2;5,2,6,1,4;11,2,1,1,2;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;10,3,1,1,2;11,3,1,1,4;12,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,1,2;7,4,2,1,2;11,4,1,1,2;12,4,1,1,4;13,4,1,1,2;2,5,1,6,4;3,5,1,1,2;6,5,1,1,2;7,5,2,1,4;9,5,1,3,3;10,5,1,2,2;12,5,1,1,2;13,5,1,6,4;1,6,1,1,1;6,6,3,2,4;14,6,1,1,1;1,7,1,2,2;5,7,1,1,1;14,7,1,2,2;6,8,1,3,3;7,8,3,2,4;10,8,1,2,1;1,9,1,1,1;5,9,1,2,2;14,9,1,1,1;3,10,1,1,2;7,10,2,1,4;9,10,1,1,3;12,10,1,1,2;2,11,1,1,2;3,11,1,1,4;4,11,1,1,2;7,11,2,1,2;11,11,1,1,2;12,11,1,1,4;13,11,1,1,2;3,12,1,1,2;4,12,1,1,4;5,12,1,1,2;10,12,1,1,2;11,12,1,1,4;12,12,1,1,2;4,13,1,1,2;5,13,6,1,4;11,13,1,1,2;6,14,1,1,1;7,14,2,1,2;9,14,1,1,1",
gift="5,1,2,1,1;9,1,2,1,1;4,2,1,1,2;5,2,2,1,4;7,2,2,1,3;9,2,2,1,4;11,2,1,1,2;4,3,1,2,4;7,3,2,2,4;11,3,1,2,4;5,4,1,1,2;6,4,1,1,1;9,4,1,1,1;10,4,1,1,2;1,5,1,3,1;2,5,12,1,4;14,5,1,3,1;2,6,1,2,4;3,6,4,1,1;7,6,2,1,3;9,6,4,1,1;13,6,1,2,4;3,7,4,1,3;7,7,2,2,4;9,7,4,1,3;2,8,1,1,3;3,8,1,5,4;4,8,3,1,3;9,8,3,1,3;12,8,1,5,4;13,8,1,1,3;4,9,1,4,1;7,9,2,4,3;11,9,1,4,1;3,13,10,1,4;3,14,10,1,1",
ticket="2,3,12,1,1;1,4,1,1,3;2,4,12,1,4;14,4,1,1,3;1,5,2,2,3;9,5,2,1,1;13,5,2,2,3;9,6,2,4,2;1,7,1,2,1;2,7,1,2,4;3,7,1,2,2;12,7,1,2,2;13,7,1,2,4;14,7,1,2,1;1,9,2,2,3;13,9,2,2,3;9,10,2,1,1;1,11,1,1,3;2,11,12,1,4;14,11,1,1,3;2,12,12,1,1",
scroll="3,1,1,1,2;4,1,8,1,3;12,1,1,1,2;3,2,1,1,3;4,2,1,1,4;5,2,6,1,3;11,2,1,1,4;12,2,1,1,3;3,3,2,10,3;11,3,2,10,3;5,5,1,1,2;6,5,4,1,4;10,5,1,1,2;6,6,4,2,1;5,8,1,1,2;6,8,4,1,4;10,8,1,1,2;5,10,1,1,1;6,10,3,1,2;5,11,1,1,2;6,11,3,1,4;3,13,1,1,3;4,13,1,1,4;5,13,6,1,3;11,13,1,1,4;12,13,1,1,3;3,14,1,1,2;4,14,8,1,3;12,14,1,1,2",
book="1,2,1,1,2;2,2,4,1,4;6,2,1,1,2;9,2,1,1,2;10,2,4,1,4;14,2,1,1,2;1,3,1,1,3;2,3,1,1,4;3,3,3,1,2;6,3,1,1,4;7,3,2,1,3;9,3,1,1,4;10,3,3,1,2;13,3,1,1,4;14,3,1,1,3;1,4,2,7,3;6,4,1,1,1;7,4,2,1,4;9,4,1,1,1;13,4,2,7,3;7,5,2,7,3;1,11,1,1,3;2,11,1,1,4;3,11,3,1,3;6,11,1,1,1;9,11,1,1,1;10,11,3,1,3;13,11,1,1,4;14,11,1,1,3;1,12,1,1,2;2,12,4,1,3;6,12,4,1,4;10,12,4,1,3;14,12,1,1,2;6,13,1,1,2;7,13,2,1,4;9,13,1,1,2",
castle="2,2,1,1,3;3,2,2,1,4;5,2,1,1,1;6,2,1,1,2;7,2,2,2,4;9,2,1,1,2;10,2,1,1,1;11,2,2,1,4;13,2,1,1,3;2,3,1,10,4;3,3,1,1,3;4,3,1,2,4;5,3,1,1,2;6,3,1,1,3;9,3,1,1,3;10,3,1,1,2;11,3,1,2,4;12,3,1,1,3;13,3,1,10,4;3,4,1,9,2;5,4,1,1,3;6,4,1,1,4;7,4,2,1,3;9,4,1,1,4;10,4,1,1,3;12,4,1,9,2;4,5,1,1,3;5,5,2,1,4;7,5,2,1,2;9,5,2,1,4;11,5,1,1,3;7,8,2,1,2;6,9,1,1,3;7,9,2,1,4;9,9,1,1,3;6,10,1,3,4;7,10,2,3,1;9,10,1,3,4;2,13,12,1,4;2,14,12,1,1",
flag="3,1,1,1,2;3,2,1,1,4;4,2,2,1,2;6,2,2,1,1;3,3,7,1,4;10,3,1,1,3;11,3,2,1,2;3,4,9,1,4;12,4,1,1,1;3,5,7,2,4;10,5,1,2,3;11,5,1,1,1;3,7,8,1,4;11,7,1,1,3;3,8,1,6,4;4,8,8,1,3;12,8,1,1,2;4,9,1,5,1;3,14,1,1,2",
skull="5,1,1,1,1;6,1,1,1,2;7,1,2,1,3;9,1,1,1,2;10,1,1,1,1;4,2,1,1,2;5,2,1,1,4;6,2,1,1,3;7,2,2,1,2;9,2,1,1,3;10,2,1,1,4;11,2,1,1,2;3,3,1,1,2;4,3,1,1,4;5,3,1,1,1;10,3,1,1,1;11,3,1,1,4;12,3,1,1,2;2,4,1,1,1;3,4,1,1,4;4,4,1,1,1;11,4,1,1,1;12,4,1,1,4;13,4,1,1,1;2,5,1,1,2;3,5,1,1,3;5,5,1,1,1;10,5,1,1,1;12,5,1,1,3;13,5,1,1,2;2,6,1,2,3;3,6,1,1,2;4,6,1,1,1;5,6,2,2,4;9,6,2,2,4;11,6,1,1,1;12,6,1,1,2;13,6,1,2,3;3,7,2,1,2;7,7,2,1,1;11,7,2,1,2;2,8,2,1,3;5,8,2,1,2;9,8,2,1,2;12,8,2,1,3;2,9,1,1,2;3,9,1,1,4;4,9,1,1,2;11,9,1,1,2;12,9,1,1,4;13,9,1,1,2;3,10,1,1,2;4,10,1,1,4;5,10,1,1,3;10,10,1,1,3;11,10,1,1,4;12,10,1,1,2;4,11,1,3,2;5,11,1,2,4;7,11,2,2,2;10,11,1,2,4;11,11,1,3,2;5,13,6,1,4;5,14,6,1,1",
ghost="7,1,2,1,1;5,2,1,1,2;6,2,4,1,4;10,2,1,1,2;4,3,2,1,4;6,3,1,1,2;9,3,1,1,2;10,3,2,1,4;3,4,2,1,3;11,4,2,1,3;2,5,1,1,1;3,5,1,7,4;4,5,1,1,1;11,5,1,1,1;12,5,1,7,4;13,5,1,1,1;2,6,1,8,2;5,6,1,1,2;6,6,1,2,4;9,6,1,2,4;10,6,1,1,2;13,6,1,8,2;5,7,1,1,3;7,7,2,1,1;10,7,1,1,3;6,8,1,1,1;9,8,1,1,1;4,11,1,1,1;5,11,1,1,2;10,11,1,1,2;11,11,1,1,1;3,12,3,1,4;6,12,1,1,3;7,12,2,1,4;9,12,1,1,3;10,12,3,1,4;3,13,1,1,4;4,13,2,1,2;6,13,1,1,4;7,13,2,1,3;9,13,1,1,4;10,13,2,1,2;12,13,1,1,4;3,14,1,1,1;6,14,1,1,1;9,14,1,1,1;12,14,1,1,1",
search="4,2,1,1,2;5,2,3,1,4;8,2,1,2,3;9,2,1,1,1;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;6,3,1,1,1;7,3,1,1,2;9,3,1,1,4;10,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,1,1;9,4,1,1,2;10,4,1,2,4;2,5,1,3,4;3,5,1,1,2;11,5,1,4,2;3,6,1,1,1;10,6,1,2,3;3,7,1,1,2;2,8,2,1,3;9,8,1,1,1;10,8,1,2,4;2,9,1,1,1;3,9,1,1,4;4,9,1,1,2;8,9,1,1,1;9,9,1,1,3;3,10,1,1,2;4,10,2,1,4;6,10,2,1,3;8,10,3,1,4;11,10,1,1,3;5,11,4,1,2;10,11,1,1,3;11,11,1,1,4;12,11,1,1,3;11,12,1,1,3;12,12,1,1,4;13,12,1,1,3;12,13,1,1,3;13,13,1,1,4;14,13,1,1,2;13,14,1,1,2;14,14,1,1,1",
portal="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,2;5,2,6,1,4;11,2,1,2,1;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;9,3,1,2,1;10,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,1,2;6,4,1,1,1;7,4,2,1,2;2,5,1,6,4;3,5,1,1,2;5,5,1,1,2;6,5,4,1,4;10,5,1,1,2;1,6,1,1,1;4,6,1,2,1;5,6,1,1,4;6,6,1,1,2;9,6,1,1,2;10,6,1,4,4;11,6,1,1,1;1,7,1,2,2;5,7,1,1,2;7,7,2,2,2;11,7,1,2,2;1,9,1,1,1;3,9,1,1,1;9,9,1,1,2;11,9,1,1,1;13,9,1,1,3;3,10,1,1,2;6,10,4,1,4;10,10,1,1,2;12,10,1,1,2;13,10,1,1,4;2,11,1,1,1;3,11,1,1,4;4,11,1,1,2;6,11,1,2,1;7,11,2,1,2;9,11,1,2,1;11,11,1,1,2;12,11,1,1,4;13,11,1,1,1;3,12,1,1,2;4,12,1,1,4;5,12,1,1,2;10,12,1,1,2;11,12,1,1,4;12,12,1,1,2;4,13,1,1,1;5,13,6,1,4;11,13,1,1,1;6,14,1,1,1;7,14,2,1,2;9,14,1,1,1",
globe="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,2;5,2,6,1,4;11,2,1,1,2;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;6,3,1,1,3;7,3,2,1,2;9,3,1,1,3;10,3,1,1,2;11,3,1,1,4;12,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,1,1;5,4,2,1,2;9,4,2,1,2;11,4,1,1,1;12,4,1,1,4;13,4,1,1,2;2,5,1,6,4;3,5,1,1,2;5,5,1,6,4;10,5,1,6,4;12,5,1,1,2;13,5,1,6,4;1,6,1,1,1;14,6,1,1,1;1,7,1,2,2;3,7,2,2,2;6,7,4,2,2;11,7,2,2,2;14,7,1,2,2;1,9,1,1,1;14,9,1,1,1;3,10,1,1,2;12,10,1,1,2;2,11,1,1,2;3,11,1,1,4;4,11,1,1,1;5,11,2,1,2;9,11,2,1,2;11,11,1,1,1;12,11,1,1,4;13,11,1,1,2;3,12,1,1,2;4,12,1,1,4;5,12,1,1,2;6,12,1,1,3;7,12,2,1,2;9,12,1,1,3;10,12,1,1,2;11,12,1,1,4;12,12,1,1,2;4,13,1,1,2;5,13,6,1,4;11,13,1,1,2;6,14,1,1,1;7,14,2,1,2;9,14,1,1,1",
map="3,2,1,1,2;4,2,1,1,3;5,2,2,1,4;7,2,1,1,3;8,2,1,1,2;11,2,1,1,2;12,2,1,2,3;13,2,1,2,4;14,2,1,2,3;1,3,1,1,2;2,3,2,1,4;4,3,4,1,3;8,3,4,1,4;1,4,1,1,3;2,4,1,1,4;5,4,2,7,2;9,4,2,1,3;13,4,2,7,3;1,5,2,7,3;9,5,2,7,2;5,11,2,1,3;13,11,1,1,4;14,11,1,1,3;1,12,1,2,3;2,12,1,2,4;3,12,1,2,3;4,12,4,1,4;8,12,4,1,3;12,12,2,1,4;14,12,1,1,2;4,13,1,1,2;7,13,1,1,2;8,13,1,1,3;9,13,2,1,4;11,13,1,1,3;12,13,1,1,2",
eye="5,3,1,1,1;6,3,1,1,2;7,3,2,2,3;9,3,1,1,2;10,3,1,1,1;3,4,1,1,1;4,4,3,1,4;9,4,3,1,4;12,4,1,1,1;2,5,1,1,1;3,5,1,1,4;4,5,1,1,3;5,5,1,1,1;7,5,2,1,1;10,5,1,1,1;11,5,1,1,3;12,5,1,1,4;13,5,1,1,1;2,6,1,1,4;3,6,1,1,3;6,6,1,1,2;7,6,2,1,4;9,6,1,1,2;12,6,1,1,3;13,6,1,1,4;1,7,2,2,3;5,7,1,2,1;6,7,4,2,4;10,7,1,2,1;13,7,2,2,3;2,9,1,1,4;3,9,1,1,3;6,9,1,1,2;7,9,2,1,4;9,9,1,1,2;12,9,1,1,3;13,9,1,1,4;2,10,1,1,1;3,10,1,1,4;4,10,1,1,3;5,10,1,1,1;7,10,2,1,1;10,10,1,1,1;11,10,1,1,3;12,10,1,1,4;13,10,1,1,1;3,11,1,1,1;4,11,3,1,4;7,11,2,2,3;9,11,3,1,4;12,11,1,1,1;5,12,1,1,1;6,12,1,1,2;9,12,1,1,2;10,12,1,1,1",
rocket="7,1,2,1,2;7,2,2,2,4;6,3,1,1,2;9,3,1,1,2;6,4,1,2,4;7,4,2,1,2;9,4,1,2,4;5,5,1,1,3;7,5,2,1,1;10,5,1,1,3;5,6,1,3,4;6,6,1,1,2;7,6,2,1,4;9,6,1,1,2;10,6,1,3,4;6,7,1,2,1;7,7,2,1,3;9,7,1,2,1;4,8,1,1,2;11,8,1,1,2;3,9,1,1,2;4,9,2,1,4;6,9,1,1,2;7,9,2,1,1;9,9,1,1,2;10,9,2,1,4;12,9,1,1,2;2,10,1,1,1;3,10,1,1,4;4,10,1,1,3;5,10,6,1,4;11,10,1,1,3;12,10,1,1,4;13,10,1,1,1;2,11,1,2,2;3,11,2,1,4;5,11,1,1,3;7,11,2,1,2;10,11,1,1,3;11,11,2,1,4;13,11,1,2,2;3,12,1,1,4;4,12,1,1,2;7,12,2,2,3;11,12,1,1,2;12,12,1,1,4;2,13,2,1,1;12,13,2,1,1;7,14,2,1,2",
hook="8,1,2,1,2;7,2,1,1,2;8,2,1,1,3;9,2,1,1,2;10,2,1,1,3;7,3,1,1,3;8,3,1,1,2;10,3,1,1,4;7,4,1,1,1;8,4,2,1,4;10,4,1,1,2;8,5,1,6,2;9,5,1,6,4;3,7,1,1,1;3,8,1,1,4;4,8,1,1,3;3,9,2,1,4;5,9,1,1,3;3,10,1,2,4;4,10,2,1,1;4,11,1,1,3;8,11,2,1,3;3,12,1,1,1;4,12,1,1,4;5,12,1,1,3;6,12,1,1,2;7,12,1,1,3;8,12,1,1,4;9,12,1,1,1;4,13,1,1,1;5,13,3,1,3;8,13,1,1,1",
sail="7,1,2,1,2;7,2,2,1,3;7,3,1,7,3;8,3,1,2,4;9,3,1,1,1;9,4,1,1,3;8,5,2,1,4;10,5,1,1,2;8,6,3,2,4;11,6,1,1,1;11,7,1,1,3;8,8,4,1,4;12,8,1,1,2;8,9,1,1,4;9,9,4,1,2;2,10,5,1,3;7,10,2,1,4;9,10,5,1,3;2,11,2,1,4;4,11,8,1,3;12,11,2,1,4;2,12,1,1,1;3,12,1,1,4;4,12,1,1,2;11,12,1,1,2;12,12,1,1,4;13,12,1,1,1;3,13,1,1,2;4,13,8,1,4;12,13,1,1,2;4,14,8,1,1",
fruit="9,1,1,1,1;10,1,1,1,2;11,1,1,2,1;7,2,1,1,1;8,2,2,1,4;10,2,1,1,3;7,3,1,2,2;8,3,1,1,4;8,4,1,1,3;4,5,1,1,2;5,5,6,1,4;11,5,1,1,2;3,6,1,1,3;4,6,1,1,4;5,6,1,1,2;6,6,1,1,3;7,6,2,1,4;9,6,1,1,3;10,6,1,1,2;11,6,1,1,4;12,6,1,1,3;2,7,1,1,2;3,7,1,1,4;6,7,1,2,4;7,7,2,1,2;9,7,1,2,4;12,7,1,1,4;13,7,1,1,2;2,8,1,3,4;3,8,1,1,2;5,8,1,3,2;10,8,1,3,2;12,8,1,1,2;13,8,1,3,4;3,9,1,1,1;6,9,1,1,3;9,9,1,1,3;12,9,1,1,1;3,10,1,1,2;6,10,1,2,4;9,10,1,2,4;12,10,1,1,2;2,11,1,1,2;3,11,1,1,4;4,11,1,1,1;7,11,2,1,2;11,11,1,1,1;12,11,1,1,4;13,11,1,1,2;3,12,1,1,3;4,12,1,1,4;5,12,1,1,2;6,12,1,1,3;7,12,2,1,4;9,12,1,1,3;10,12,1,1,2;11,12,1,1,4;12,12,1,1,3;4,13,1,1,2;5,13,2,1,3;7,13,2,1,2;9,13,2,1,3;11,13,1,1,2",
meat="8,1,1,1,1;9,1,2,1,2;6,2,1,1,1;7,2,5,1,4;12,2,1,1,2;6,3,1,2,4;7,3,1,1,3;11,3,1,1,2;12,3,1,1,4;13,3,1,1,2;5,4,1,1,2;12,4,1,1,2;13,4,1,5,4;5,5,1,2,4;6,5,1,2,2;14,5,1,2,2;5,7,2,1,3;14,7,1,1,1;5,8,1,1,2;6,8,2,2,4;12,8,1,1,3;5,9,1,1,3;8,9,1,2,3;9,9,2,1,2;11,9,2,1,4;13,9,1,1,1;2,10,2,1,4;4,10,1,1,3;5,10,1,1,4;6,10,1,1,3;7,10,1,1,2;9,10,2,1,4;11,10,1,1,2;1,11,1,1,1;2,11,3,1,4;5,11,1,1,3;2,12,1,1,2;3,12,3,1,4;3,13,1,1,2;4,13,2,1,4;4,14,1,1,1",
target="7,0,2,1,1;7,1,2,1,3;6,2,1,1,1;7,2,2,1,4;9,2,1,1,1;4,3,1,1,1;5,3,6,1,4;11,3,1,1,1;3,4,1,1,1;4,4,1,1,4;5,4,1,1,3;7,4,2,1,3;10,4,1,1,3;11,4,1,1,4;12,4,1,1,1;3,5,1,2,4;4,5,1,1,3;11,5,1,1,3;12,5,1,2,4;2,6,1,1,1;7,6,2,1,1;13,6,1,1,1;0,7,1,2,1;1,7,1,2,3;2,7,2,2,4;4,7,1,2,3;6,7,1,2,1;7,7,2,2,4;9,7,1,2,1;11,7,1,2,3;12,7,2,2,4;14,7,1,2,3;15,7,1,2,1;2,9,1,1,1;3,9,1,2,4;7,9,2,1,1;12,9,1,2,4;13,9,1,1,1;4,10,1,1,3;11,10,1,1,3;3,11,1,1,1;4,11,1,1,4;5,11,1,1,3;7,11,2,1,3;10,11,1,1,3;11,11,1,1,4;12,11,1,1,1;4,12,1,1,1;5,12,6,1,4;11,12,1,1,1;6,13,1,1,1;7,13,2,1,4;9,13,1,1,1;7,14,2,1,3;7,15,2,1,1",
bow="7,1,2,1,2;7,2,1,1,3;8,2,2,1,4;10,2,1,1,1;7,3,2,1,2;9,3,1,1,3;10,3,1,1,4;7,4,1,3,2;8,4,1,3,1;10,4,2,1,3;10,5,1,1,1;11,5,1,1,4;12,5,1,1,1;11,6,2,1,4;13,6,1,1,1;2,7,5,2,3;7,7,1,2,4;8,7,3,2,3;11,7,3,2,4;14,7,1,2,2;7,9,1,3,2;8,9,1,3,1;11,9,2,1,4;13,9,1,1,1;10,10,1,1,1;11,10,1,1,4;12,10,1,1,1;10,11,2,1,3;7,12,2,1,2;9,12,1,1,3;10,12,1,1,4;7,13,1,1,3;8,13,2,1,4;10,13,1,1,1;7,14,2,1,2",
egg="7,1,2,1,2;6,2,1,1,3;7,2,2,1,4;9,2,1,1,3;4,3,1,1,1;5,3,2,1,4;7,3,2,1,1;9,3,2,1,4;11,3,1,1,1;4,4,2,1,3;10,4,2,1,3;3,5,1,1,1;4,5,1,1,4;5,5,1,1,1;10,5,1,1,1;11,5,1,1,4;12,5,1,1,1;3,6,2,1,3;11,6,2,1,3;3,7,1,4,4;4,7,1,1,2;6,7,1,1,2;9,7,1,1,2;11,7,1,1,2;12,7,1,4,4;2,8,1,1,1;4,8,1,1,1;5,8,2,1,4;7,8,2,1,2;9,8,2,1,4;11,8,1,1,1;13,8,1,1,1;4,9,1,1,3;5,9,1,1,1;7,9,2,1,3;10,9,1,1,1;11,9,1,1,3;4,10,1,1,2;11,10,1,1,2;3,11,1,1,3;4,11,1,1,4;5,11,1,1,1;10,11,1,1,1;11,11,1,1,4;12,11,1,1,3;4,12,1,1,3;5,12,1,1,4;6,12,1,1,3;9,12,1,1,3;10,12,1,1,4;11,12,1,1,3;5,13,1,1,1;6,13,4,1,4;10,13,1,1,1;7,14,2,1,2",
mask="7,3,2,1,1;1,4,1,1,1;2,4,1,1,2;3,4,2,1,3;5,4,6,1,4;11,4,2,1,3;13,4,1,1,2;14,4,1,1,1;1,5,1,2,2;2,5,1,5,4;3,5,1,1,3;4,5,2,1,2;6,5,4,1,1;10,5,2,1,2;12,5,1,1,3;13,5,1,5,4;14,5,1,2,2;4,6,1,1,1;5,6,1,1,2;10,6,1,1,2;11,6,1,1,1;1,7,1,1,1;4,7,2,1,4;6,7,1,1,1;9,7,1,1,1;10,7,2,1,4;14,7,1,1,1;3,8,1,1,1;4,8,1,1,2;5,8,1,1,3;7,8,2,1,1;10,8,1,1,3;11,8,1,1,2;12,8,1,1,1;3,9,1,2,3;4,9,1,1,1;6,9,1,1,2;7,9,2,1,4;9,9,1,1,2;11,9,1,1,1;12,9,1,2,3;2,10,1,1,1;4,10,1,1,4;5,10,1,2,3;6,10,1,1,4;7,10,2,1,2;9,10,1,1,4;10,10,1,2,3;11,10,1,1,4;13,10,1,1,1;4,11,1,1,2;6,11,1,1,2;9,11,1,1,2;11,11,1,1,2",
paw="5,2,1,1,1;6,2,1,1,2;9,2,1,1,2;10,2,1,1,1;4,3,1,2,1;5,3,2,2,4;7,3,2,2,3;9,3,2,2,4;11,3,1,2,1;3,5,1,1,1;5,5,1,1,1;6,5,1,1,2;9,5,1,1,2;10,5,1,1,1;12,5,1,1,1;2,6,1,1,3;3,6,2,1,4;11,6,2,1,4;13,6,1,1,3;2,7,3,1,4;11,7,3,1,4;2,8,1,1,1;3,8,1,1,3;4,8,1,1,2;6,8,1,1,1;7,8,2,1,3;9,8,1,1,1;11,8,1,1,2;12,8,1,1,3;13,8,1,1,1;5,9,1,1,1;6,9,4,1,4;10,9,1,1,1;4,10,1,1,1;5,10,6,3,4;11,10,1,1,1;4,11,1,1,2;11,11,1,1,2;4,12,1,1,1;11,12,1,1,1;5,13,1,1,1;6,13,1,1,2;7,13,2,1,1;9,13,1,1,2;10,13,1,1,1",
wizard="7,1,2,1,3;7,2,2,2,4;6,3,1,1,2;9,3,1,1,2;6,4,1,3,4;7,4,2,1,2;9,4,1,3,4;5,5,1,1,1;7,5,2,1,1;10,5,1,1,1;5,6,1,1,3;7,6,2,1,3;10,6,1,1,3;5,7,1,2,4;6,7,4,1,2;10,7,1,2,4;4,8,1,1,2;11,8,1,1,2;1,9,1,1,1;2,9,2,1,2;4,9,8,1,4;12,9,2,1,2;14,9,1,1,1;1,10,1,1,3;2,10,12,1,4;14,10,1,1,3;2,11,2,1,1;4,11,2,1,3;6,11,4,1,1;10,11,2,1,3;12,11,2,1,1;4,12,1,1,2;5,12,1,1,4;6,12,1,1,1;9,12,1,1,1;10,12,1,1,4;11,12,1,1,2;5,13,1,1,3;6,13,1,1,4;7,13,2,2,3;9,13,1,1,4;10,13,1,1,3;6,14,1,1,2;9,14,1,1,2",
bolt="9,1,1,1,1;8,2,1,1,3;7,3,1,1,2;8,3,1,1,4;6,4,1,1,1;7,4,1,1,4;8,4,1,2,3;6,5,2,1,4;5,6,1,1,3;6,6,3,1,4;9,6,3,1,2;12,6,1,1,1;4,7,1,1,2;5,7,6,1,4;11,7,1,1,3;3,8,1,1,1;4,8,7,1,4;11,8,1,1,1;3,9,4,1,1;7,9,3,1,4;10,9,1,1,1;7,10,2,1,4;9,10,1,1,2;6,11,1,1,1;7,11,1,1,4;8,11,1,1,2;6,12,1,1,2;7,12,1,1,3;6,13,1,1,3;6,14,1,1,1",
orb="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,1;5,2,6,1,4;11,2,1,1,1;3,3,1,1,2;4,3,1,1,4;5,3,1,1,3;6,3,2,1,1;10,3,1,1,3;11,3,1,1,4;12,3,1,1,2;3,4,1,2,4;4,4,2,1,2;6,4,2,1,4;8,4,1,1,1;11,4,1,1,2;12,4,1,2,4;2,5,1,1,2;4,5,1,1,1;5,5,1,2,4;6,5,1,1,2;13,5,1,1,2;2,6,2,2,3;4,6,1,1,2;12,6,2,2,3;5,7,1,1,1;2,8,1,1,2;3,8,1,2,4;12,8,1,2,4;13,8,1,1,2;2,9,1,1,1;4,9,1,1,1;11,9,1,1,1;13,9,1,1,1;3,10,1,1,3;4,10,1,1,4;5,10,1,1,1;10,10,1,1,1;11,10,1,1,4;12,10,1,1,3;4,11,1,1,3;5,11,1,1,4;6,11,1,2,3;7,11,2,1,2;9,11,1,2,3;10,11,1,1,4;11,11,1,1,3;5,12,1,1,2;7,12,2,1,4;10,12,1,1,2;4,13,8,1,4;4,14,8,1,2",
gem="4,2,1,1,3;5,2,6,1,4;11,2,1,1,3;3,3,1,1,3;4,3,2,1,4;6,3,4,1,2;10,3,2,1,4;12,3,1,1,3;2,4,1,1,2;3,4,1,1,4;4,4,1,1,1;5,4,1,1,3;10,4,1,1,3;11,4,1,1,1;12,4,1,1,4;13,4,1,1,2;1,5,1,1,2;2,5,1,1,4;3,5,1,1,2;5,5,2,1,2;9,5,2,1,2;12,5,1,1,2;13,5,1,1,4;14,5,1,1,2;1,6,14,1,4;1,7,1,1,2;2,7,1,1,4;3,7,1,1,2;6,7,1,1,3;9,7,1,1,3;12,7,1,1,2;13,7,1,1,4;14,7,1,1,2;2,8,1,1,2;3,8,1,1,4;4,8,1,1,1;6,8,1,1,2;7,8,2,1,1;9,8,1,1,2;11,8,1,1,1;12,8,1,1,4;13,8,1,1,2;3,9,1,1,2;4,9,1,1,4;5,9,1,1,1;6,9,4,1,2;10,9,1,1,1;11,9,1,1,4;12,9,1,1,2;4,10,1,1,3;5,10,1,2,4;6,10,1,1,1;7,10,2,1,3;9,10,1,1,1;10,10,1,2,4;11,10,1,1,3;6,11,1,1,3;7,11,2,1,4;9,11,1,1,3;5,12,1,1,1;6,12,4,1,4;10,12,1,1,1;6,13,1,1,2;7,13,2,1,4;9,13,1,1,2;7,14,2,1,2",
up="7,2,2,1,3;6,3,1,1,3;7,3,2,1,4;9,3,1,1,3;5,4,1,1,3;6,4,1,1,4;7,4,2,1,2;9,4,1,1,4;10,4,1,1,3;4,5,1,1,3;5,5,1,1,4;6,5,1,1,2;9,5,1,1,2;10,5,1,1,4;11,5,1,1,3;3,6,1,1,3;4,6,1,1,4;5,6,1,1,2;10,6,1,1,2;11,6,1,1,4;12,6,1,1,3;2,7,1,1,3;3,7,1,1,4;4,7,1,1,2;6,7,1,1,1;7,7,2,1,4;9,7,1,1,1;11,7,1,1,2;12,7,1,1,4;13,7,1,1,3;2,8,1,1,1;3,8,1,1,2;5,8,1,1,1;6,8,4,1,4;10,8,1,1,1;12,8,1,1,2;13,8,1,1,1;4,9,1,1,1;5,9,2,1,4;7,9,2,1,2;9,9,2,1,4;11,9,1,1,1;3,10,1,1,1;4,10,2,1,4;6,10,1,1,2;9,10,1,1,2;10,10,2,1,4;12,10,1,1,1;2,11,1,1,1;3,11,2,1,4;5,11,1,1,2;10,11,1,1,2;11,11,2,1,4;13,11,1,1,1;2,12,1,1,3;3,12,1,1,4;4,12,1,1,2;11,12,1,1,2;12,12,1,1,4;13,12,1,1,3;3,13,1,1,1;12,13,1,1,1",
hammer="7,2,1,1,1;8,2,1,1,4;9,2,1,1,2;6,3,1,1,2;7,3,3,1,4;10,3,1,1,2;6,4,5,1,4;11,4,1,1,2;6,5,1,2,2;7,5,5,1,4;12,5,1,1,2;7,6,6,1,4;13,6,1,1,2;5,7,1,1,1;6,7,2,1,4;8,7,1,1,2;9,7,5,1,4;5,8,2,1,4;7,8,1,1,2;9,8,1,1,2;10,8,3,1,4;13,8,1,1,1;4,9,1,1,3;5,9,1,1,4;6,9,1,1,3;10,9,1,1,2;11,9,1,1,4;12,9,1,1,2;3,10,1,1,2;4,10,2,1,4;2,11,1,1,1;3,11,2,1,4;5,11,1,1,1;2,12,1,1,3;3,12,1,1,4;4,12,1,1,2;2,13,1,1,4;3,13,1,1,3",
sword="12,2,1,1,3;13,2,1,1,4;11,3,1,1,3;12,3,1,1,4;13,3,1,1,3;10,4,1,1,3;11,4,1,1,4;12,4,1,1,3;9,5,1,1,3;10,5,1,1,4;11,5,1,1,3;8,6,1,1,3;9,6,1,1,4;10,6,1,1,3;3,7,1,1,1;7,7,1,1,3;8,7,1,1,4;9,7,1,1,3;3,8,1,1,4;4,8,1,1,2;6,8,1,1,3;7,8,1,1,4;8,8,1,1,3;3,9,1,1,2;4,9,3,1,4;7,9,1,1,3;4,10,1,1,3;5,10,2,1,4;3,11,1,1,2;4,11,1,1,4;5,11,1,1,3;6,11,1,1,4;7,11,1,1,2;2,12,1,1,2;3,12,1,1,4;4,12,1,1,2;6,12,1,1,2;7,12,1,1,4;8,12,1,1,1;1,13,1,1,2;2,13,1,1,4;3,13,1,1,2;2,14,1,1,2",
swords="2,2,1,1,3;3,2,1,1,2;12,2,1,1,2;13,2,1,1,3;2,3,1,1,2;3,3,1,1,4;4,3,1,1,2;11,3,1,1,2;12,3,1,1,4;13,3,1,1,2;3,4,1,1,2;4,4,1,1,4;5,4,1,1,2;10,4,1,1,2;11,4,1,1,4;12,4,1,1,2;4,5,1,1,2;5,5,1,1,4;6,5,1,1,2;9,5,1,1,2;10,5,1,1,4;11,5,1,1,2;5,6,1,1,2;6,6,1,1,4;7,6,2,1,2;9,6,1,1,4;10,6,1,1,2;6,7,1,2,2;7,7,2,2,4;9,7,1,2,2;2,9,1,2,2;3,9,1,1,1;5,9,1,1,2;6,9,1,1,4;7,9,2,1,2;9,9,1,1,4;10,9,1,1,2;12,9,1,1,1;13,9,1,2,2;3,10,1,1,4;4,10,1,1,2;5,10,1,1,4;6,10,1,1,2;9,10,1,1,2;10,10,1,1,4;11,10,1,1,2;12,10,1,1,4;3,11,1,1,3;4,11,1,1,4;5,11,1,1,2;10,11,1,1,2;11,11,1,1,4;12,11,1,1,3;2,12,2,2,4;4,12,1,1,3;5,12,1,1,4;6,12,1,1,1;9,12,1,1,1;10,12,1,1,4;11,12,1,1,3;12,12,2,2,4;1,13,1,1,1;5,13,2,1,2;9,13,2,1,2;14,13,1,1,1;2,14,1,1,1;13,14,1,1,1",
bag="6,2,1,1,2;7,2,2,1,3;9,2,1,1,2;5,3,1,1,2;6,3,1,1,4;7,3,2,1,2;9,3,1,1,4;10,3,1,1,2;4,4,1,1,1;5,4,1,1,4;6,4,1,1,1;9,4,1,1,1;10,4,1,1,4;11,4,1,1,1;2,5,1,2,2;3,5,10,1,4;13,5,1,2,2;3,6,1,1,3;4,6,8,1,1;12,6,1,1,3;2,7,2,1,3;12,7,2,1,3;2,8,1,1,3;3,8,1,3,2;5,8,1,1,2;6,8,4,1,4;10,8,1,1,2;12,8,1,3,2;13,8,1,1,3;2,9,1,4,4;5,9,1,1,1;6,9,4,1,2;10,9,1,1,1;13,9,1,4,4;3,11,1,2,1;12,11,1,2,1;1,12,1,2,1;14,12,1,2,1;2,13,12,1,4;2,14,12,1,1",
cube="7,1,2,1,2;5,2,1,1,2;6,2,4,1,4;10,2,1,1,2;3,3,1,1,2;4,3,2,1,4;6,3,1,1,2;9,3,1,1,2;10,3,2,1,4;12,3,1,1,2;2,4,2,2,4;4,4,1,3,2;11,4,1,3,2;12,4,2,2,4;1,5,1,6,1;14,5,1,6,1;2,6,1,5,4;5,6,1,1,4;6,6,1,1,2;9,6,1,1,2;10,6,1,1,4;13,6,1,5,4;5,7,1,1,1;6,7,4,1,3;10,7,1,1,1;7,8,2,4,2;2,11,2,1,4;4,11,1,1,2;11,11,1,1,2;12,11,2,1,4;3,12,1,1,2;4,12,2,1,4;6,12,4,1,2;10,12,2,1,4;12,12,1,1,2;5,13,1,1,2;6,13,4,1,4;10,13,1,1,2;7,14,2,1,2",
run="9,1,1,1,1;10,1,1,1,2;8,2,1,2,1;9,2,2,2,4;11,2,1,2,3;7,4,1,1,1;9,4,2,1,2;5,5,1,1,2;6,5,4,1,4;4,6,1,1,2;5,6,1,1,4;6,6,2,1,2;8,6,2,1,4;10,6,1,1,2;4,7,1,1,3;5,7,1,1,2;7,7,1,2,4;8,7,1,1,3;9,7,1,1,1;10,7,1,1,4;11,7,2,2,3;13,7,1,2,2;6,8,1,1,2;10,8,1,1,2;6,9,2,1,4;8,9,1,1,2;5,10,1,1,3;6,10,1,1,4;7,10,1,1,2;8,10,2,1,4;10,10,1,1,1;2,11,1,1,1;3,11,2,1,2;5,11,1,1,4;6,11,1,1,1;8,11,1,1,1;9,11,1,2,4;1,12,1,1,1;2,12,2,1,4;4,12,1,1,3;5,12,1,1,2;8,12,1,1,2;8,13,2,1,3;8,14,1,1,3;9,14,1,1,2",
person="7,1,2,1,2;5,2,1,1,2;6,2,4,1,4;10,2,1,1,2;5,3,1,4,4;6,3,1,1,2;9,3,1,1,2;10,3,1,4,4;4,4,1,1,2;11,4,1,1,2;4,5,1,1,1;11,5,1,1,1;6,6,1,1,2;9,6,1,1,2;5,7,1,1,1;6,7,4,1,4;10,7,1,1,1;6,8,1,1,1;7,8,2,1,3;9,8,1,1,1;4,9,1,1,1;5,9,6,1,4;11,9,1,1,1;3,10,1,1,2;4,10,1,1,4;5,10,1,1,3;10,10,1,1,3;11,10,1,1,4;12,10,1,1,2;3,11,1,2,4;4,11,1,1,2;11,11,1,1,2;12,11,1,2,4;2,12,1,1,2;13,12,1,1,2;2,13,2,1,2;12,13,2,1,2",
shirt="5,1,1,1,1;10,1,1,1,1;4,2,1,1,3;5,2,1,1,4;6,2,1,1,2;9,2,1,1,2;10,2,1,1,4;11,2,1,1,3;2,3,1,1,2;3,3,2,1,4;5,3,1,1,2;6,3,1,1,4;7,3,2,2,3;9,3,1,1,4;10,3,1,1,2;11,3,2,1,4;13,3,1,1,2;1,4,2,1,4;3,4,1,1,2;6,4,1,1,2;9,4,1,1,2;12,4,1,1,2;13,4,2,1,4;1,5,2,1,3;13,5,2,1,3;1,6,1,1,1;2,6,1,1,4;3,6,1,1,1;4,6,1,1,2;5,6,1,1,1;10,6,1,1,1;11,6,1,1,2;12,6,1,1,1;13,6,1,1,4;14,6,1,1,1;2,7,1,1,3;3,7,2,1,4;5,7,1,6,2;10,7,1,6,2;11,7,2,1,4;13,7,1,1,3;2,8,1,1,1;3,8,1,1,2;4,8,1,5,4;11,8,1,5,4;12,8,1,1,2;13,8,1,1,1;4,13,8,1,4;4,14,8,1,1",
party="7,2,2,1,1;7,3,2,1,2;7,4,2,2,4;6,5,1,1,2;9,5,1,1,2;2,6,1,1,2;3,6,3,1,3;6,6,4,1,4;10,6,3,1,3;13,6,1,1,2;3,7,1,1,3;4,7,8,1,4;12,7,1,1,3;4,8,1,1,2;5,8,6,1,4;11,8,1,1,2;5,9,1,1,3;6,9,4,1,4;10,9,1,1,3;5,10,6,1,4;4,11,1,1,1;5,11,2,1,4;7,11,2,1,2;9,11,2,1,4;11,11,1,1,1;4,12,1,1,2;5,12,1,1,3;6,12,1,1,1;9,12,1,1,1;10,12,1,1,3;11,12,1,1,2;4,13,1,1,1;11,13,1,1,1",
robot="7,1,2,1,2;6,2,1,1,1;7,2,2,1,4;9,2,1,1,1;7,3,2,2,3;2,5,12,1,4;2,6,1,7,4;3,6,1,2,2;4,6,8,1,1;12,6,1,2,2;13,6,1,7,4;5,7,1,1,2;6,7,1,1,1;9,7,1,1,1;10,7,1,1,2;3,8,2,1,2;5,8,2,1,4;9,8,2,1,4;11,8,2,1,2;3,9,1,3,2;5,9,1,1,3;6,9,1,1,2;9,9,1,1,2;10,9,1,1,3;12,9,1,3,2;5,10,1,2,1;6,10,4,2,2;10,10,1,2,1;3,12,1,1,3;4,12,8,1,2;12,12,1,1,3;2,13,1,1,3;3,13,10,1,4;13,13,1,1,3",
toolbox="5,2,6,1,2;5,3,6,1,4;5,4,1,2,4;6,4,1,1,1;9,4,1,1,1;10,4,1,2,4;1,5,1,1,2;2,5,3,1,3;6,5,4,1,3;11,5,3,1,3;14,5,1,1,2;1,6,1,1,3;2,6,1,1,4;3,6,10,1,3;13,6,1,1,4;14,6,1,1,3;1,7,2,2,3;7,7,2,1,2;13,7,2,2,3;3,8,4,1,1;7,8,2,1,3;9,8,4,1,1;1,9,1,1,3;2,9,1,1,4;3,9,4,1,3;7,9,2,1,4;9,9,4,1,3;13,9,1,1,4;14,9,1,1,3;1,10,2,2,3;7,10,2,1,3;13,10,2,2,3;1,12,1,1,3;2,12,1,1,4;3,12,10,1,2;13,12,1,1,4;14,12,1,1,3;1,13,1,1,2;2,13,12,1,4;14,13,1,1,2",
server="1,2,1,5,1;2,2,12,1,4;14,2,1,5,1;2,3,1,3,4;3,3,10,1,2;13,3,1,3,4;4,4,1,1,3;5,4,1,1,4;4,5,1,1,2;5,5,1,1,3;2,6,12,1,4;2,7,12,2,2;1,9,1,5,1;2,9,12,1,4;14,9,1,5,1;2,10,1,3,4;4,10,1,1,2;5,10,1,1,3;13,10,1,3,4;4,11,1,1,3;5,11,1,1,4;3,12,10,1,2;2,13,12,1,4",
gamepad="4,3,8,1,1;3,4,1,1,3;4,4,8,1,4;12,4,1,1,3;1,5,1,1,1;2,5,1,1,3;3,5,1,1,4;4,5,2,1,2;11,5,1,1,1;12,5,1,1,4;13,5,1,1,3;14,5,1,1,1;1,6,2,1,3;3,6,1,1,1;4,6,1,1,2;5,6,1,1,4;6,6,1,1,1;10,6,1,1,3;11,6,1,1,2;13,6,2,1,3;1,7,1,5,4;2,7,1,2,2;3,7,1,1,3;4,7,3,1,4;7,7,1,1,1;9,7,1,1,1;10,7,2,1,4;13,7,1,2,2;14,7,1,5,4;4,8,1,1,2;5,8,1,3,4;10,8,1,2,2;11,8,1,1,1;0,9,1,2,1;2,9,1,1,1;4,9,1,1,1;6,9,4,2,3;13,9,1,1,1;15,9,1,2,1;4,10,1,1,3;10,10,1,1,4;11,10,1,1,3;0,11,1,1,2;2,11,1,1,2;3,11,1,1,3;4,11,1,1,4;5,11,1,1,1;10,11,1,1,1;11,11,1,1,4;12,11,1,1,3;13,11,1,1,2;15,11,1,1,2;1,12,1,1,2;2,12,2,1,4;4,12,1,1,1;11,12,1,1,1;12,12,2,1,4;14,12,1,1,2",
info="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,2;5,2,6,1,4;11,2,1,1,2;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;10,3,1,1,2;11,3,1,1,4;12,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,1,1;7,4,2,1,3;11,4,1,1,1;12,4,1,1,4;13,4,1,1,2;2,5,1,6,4;3,5,1,1,2;7,5,2,1,4;12,5,1,1,2;13,5,1,6,4;1,6,1,1,1;14,6,1,1,1;1,7,1,2,2;7,7,2,5,3;14,7,1,2,2;1,9,1,1,1;14,9,1,1,1;3,10,1,1,2;12,10,1,1,2;2,11,1,1,2;3,11,1,1,4;4,11,1,1,1;11,11,1,1,1;12,11,1,1,4;13,11,1,1,2;3,12,1,1,2;4,12,1,1,4;5,12,1,1,2;10,12,1,1,2;11,12,1,1,4;12,12,1,1,2;4,13,1,1,2;5,13,6,1,4;11,13,1,1,2;6,14,1,1,1;7,14,2,1,2;9,14,1,1,1",
grid="2,2,1,1,1;3,2,4,1,2;9,2,4,1,2;13,2,1,1,1;2,3,1,4,2;3,3,4,4,4;9,3,4,4,4;13,3,1,4,2;2,9,1,4,2;3,9,4,4,4;9,9,4,4,4;13,9,1,4,2;2,13,1,1,1;3,13,4,1,2;9,13,4,1,2;13,13,1,1,1",
trash="6,1,4,1,1;5,2,1,1,1;6,2,4,1,4;10,2,1,1,1;2,3,3,1,1;5,3,1,1,2;6,3,1,1,4;7,3,2,1,1;9,3,1,1,4;10,3,1,1,2;11,3,3,1,1;1,4,1,1,1;2,4,12,1,4;14,4,1,1,1;3,5,1,3,2;4,5,1,1,3;11,5,1,1,3;12,5,1,3,2;4,6,1,7,4;6,6,1,1,2;9,6,1,1,2;11,6,1,7,4;6,7,1,3,3;7,7,2,4,1;9,7,1,3,3;3,8,1,3,1;12,8,1,3,1;5,10,1,1,1;6,10,1,1,2;9,10,1,1,2;10,10,1,1,1;5,11,2,1,1;9,11,2,1,1;5,12,1,1,2;10,12,1,1,2;4,13,8,1,4;4,14,8,1,1",
shield="6,1,1,1,2;7,1,2,1,4;9,1,1,1,2;3,2,1,1,2;4,2,1,2,3;5,2,2,1,4;7,2,2,1,2;9,2,2,1,4;11,2,1,2,3;12,2,1,1,2;2,3,1,3,3;3,3,1,1,4;5,3,1,1,1;10,3,1,1,1;12,3,1,1,4;13,3,1,3,3;3,4,1,2,2;12,4,1,2,2;10,5,1,1,2;2,6,2,1,3;9,6,1,1,3;10,6,1,1,4;12,6,2,1,3;2,7,1,2,2;3,7,1,1,3;5,7,1,1,4;6,7,1,1,2;8,7,1,1,2;9,7,1,1,4;10,7,1,1,1;12,7,1,1,3;13,7,1,2,2;3,8,1,2,4;5,8,1,1,2;6,8,1,1,4;7,8,1,1,3;8,8,1,1,4;9,8,1,1,1;12,8,1,2,4;2,9,1,1,1;4,9,1,1,2;6,9,1,1,2;7,9,1,1,4;8,9,1,1,2;11,9,1,1,2;13,9,1,1,1;3,10,1,1,1;4,10,1,1,4;5,10,1,1,2;7,10,1,1,1;10,10,1,1,2;11,10,1,1,4;12,10,1,1,1;4,11,1,1,2;5,11,1,1,4;6,11,1,1,2;9,11,1,1,2;10,11,1,1,4;11,11,1,1,2;5,12,1,1,2;6,12,1,1,4;7,12,2,1,1;9,12,1,1,4;10,12,1,1,2;6,13,1,1,2;7,13,2,1,4;9,13,1,1,2;7,14,2,1,3",
trophy="4,1,8,1,1;2,2,1,1,1;3,2,10,1,4;13,2,1,1,1;2,3,1,3,4;3,3,2,1,3;5,3,1,1,2;10,3,1,1,2;11,3,2,1,3;13,3,1,3,4;1,4,1,2,1;4,4,2,1,3;10,4,2,1,3;14,4,1,2,1;3,5,1,1,1;4,5,1,1,2;5,5,1,2,3;10,5,1,2,3;11,5,1,1,2;12,5,1,1,1;2,6,1,1,3;3,6,2,1,4;11,6,2,1,4;13,6,1,1,3;3,7,1,1,2;4,7,1,1,3;5,7,1,1,4;6,7,1,1,3;9,7,1,1,3;10,7,1,1,4;11,7,1,1,3;12,7,1,1,2;5,8,1,1,1;6,8,4,1,4;10,8,1,1,1;7,9,2,1,4;7,10,2,3,3;5,12,2,1,1;9,12,2,1,1;4,13,8,1,4;4,14,1,1,1;5,14,6,1,2;11,14,1,1,1",
clock="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,2;5,2,6,1,4;11,2,1,1,2;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;10,3,1,1,2;11,3,1,1,4;12,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,1,1;7,4,2,4,3;11,4,1,1,1;12,4,1,1,4;13,4,1,1,2;2,5,1,6,4;3,5,1,1,2;12,5,1,1,2;13,5,1,6,4;1,6,1,1,1;14,6,1,1,1;1,7,1,2,2;14,7,1,2,2;7,8,1,1,2;8,8,2,1,4;10,8,1,1,1;1,9,1,1,1;9,9,1,1,3;10,9,1,1,4;11,9,1,1,1;14,9,1,1,1;3,10,1,1,2;10,10,1,1,1;12,10,1,1,2;2,11,1,1,2;3,11,1,1,4;4,11,1,1,1;11,11,1,1,1;12,11,1,1,4;13,11,1,1,2;3,12,1,1,2;4,12,1,1,4;5,12,1,1,2;10,12,1,1,2;11,12,1,1,4;12,12,1,1,2;4,13,1,1,2;5,13,6,1,4;11,13,1,1,2;6,14,1,1,1;7,14,2,1,2;9,14,1,1,1",
palette="6,1,1,1,1;7,1,2,1,2;9,1,1,1,1;4,2,1,1,2;5,2,6,1,4;11,2,1,1,2;3,3,1,1,2;4,3,1,1,4;5,3,1,1,2;8,3,1,1,1;10,3,1,1,2;11,3,1,1,4;12,3,1,1,2;2,4,1,1,2;3,4,1,1,4;4,4,1,2,1;7,4,1,1,3;8,4,1,2,4;9,4,1,1,2;11,4,1,1,1;12,4,1,1,4;13,4,1,1,2;2,5,1,6,4;3,5,1,1,2;5,5,1,1,3;6,5,1,1,1;7,5,1,1,2;9,5,1,1,1;12,5,1,1,2;13,5,1,6,4;1,6,1,1,1;4,6,1,1,3;5,6,1,1,4;6,6,1,1,2;10,6,1,2,3;11,6,1,2,4;12,6,1,2,1;14,6,1,1,1;1,7,1,2,2;5,7,1,1,2;14,7,1,2,2;1,9,1,1,1;5,9,1,1,2;6,9,2,3,4;14,9,1,1,1;3,10,1,1,2;5,10,1,1,3;8,10,1,1,2;12,10,1,1,2;2,11,1,1,2;3,11,1,1,4;4,11,1,1,1;5,11,1,2,2;11,11,1,1,1;12,11,1,1,4;13,11,1,1,2;3,12,1,1,2;4,12,1,1,4;6,12,1,1,1;10,12,1,1,2;11,12,1,1,4;12,12,1,1,2;4,13,1,1,2;5,13,6,1,4;11,13,1,1,2;6,14,1,1,1;7,14,2,1,2;9,14,1,1,1",
discord="4,2,1,1,2;5,2,1,1,3;7,2,2,1,1;10,2,1,1,3;11,2,1,1,2;2,3,1,1,2;3,3,10,1,4;13,3,1,1,2;2,4,12,2,4;1,5,1,1,2;14,5,1,1,2;1,6,14,1,4;0,7,1,1,1;1,7,3,3,4;4,7,1,1,2;6,7,1,1,2;7,7,2,3,4;9,7,1,1,2;11,7,1,1,2;12,7,3,3,4;15,7,1,1,1;0,8,1,2,2;6,8,1,1,1;9,8,1,1,1;15,8,1,1,2;4,9,1,1,2;6,9,1,1,2;9,9,1,1,2;11,9,1,1,2;15,9,1,3,3;0,10,1,2,3;1,10,14,1,4;1,11,3,1,4;4,11,1,2,3;5,11,6,1,4;11,11,1,2,3;12,11,3,1,4;1,12,1,1,2;2,12,2,1,4;6,12,4,1,2;12,12,2,1,4;14,12,1,1,2;3,13,2,1,2;11,13,2,1,2",
durian="7,0,2,1,4;6,1,1,1,4;7,1,1,1,3;8,1,1,1,2;3,2,1,1,4;6,2,3,1,4;11,2,1,1,4;2,3,2,1,4;5,3,5,1,4;11,3,2,1,4;3,4,9,1,4;1,5,4,1,4;5,5,1,1,3;6,5,3,1,4;9,5,1,1,3;10,5,4,1,4;2,6,11,1,4;0,7,3,1,4;3,7,1,1,3;4,7,3,1,4;7,7,1,1,3;8,7,3,1,4;11,7,1,1,3;12,7,3,1,4;1,8,13,1,4;0,9,3,1,4;3,9,1,1,3;4,9,3,1,4;7,9,1,1,3;8,9,3,1,4;11,9,1,1,3;12,9,3,1,4;2,10,11,1,4;1,11,4,1,4;5,11,1,1,3;6,11,3,1,4;9,11,1,1,3;10,11,4,1,4;3,12,9,1,4;2,13,2,1,4;5,13,5,1,4;11,13,2,1,4;3,14,1,1,4;6,14,3,1,4;11,14,1,1,4;7,15,2,1,4",
palm="4,0,2,1,4;9,0,2,1,4;2,1,5,1,4;8,1,5,1,4;1,2,2,1,4;3,2,1,1,3;6,2,3,1,4;11,2,1,1,3;12,2,2,1,4;1,3,1,1,4;5,3,5,1,4;13,3,1,1,4;3,4,3,1,4;7,4,1,1,4;9,4,3,1,4;2,5,2,1,4;7,5,1,1,4;11,5,2,1,4;6,6,3,1,4;6,7,1,1,4;7,7,1,1,3;8,7,1,1,4;7,8,3,1,4;7,9,1,1,4;8,9,1,1,3;9,9,1,1,4;6,10,3,1,4;6,11,1,1,4;7,11,1,1,3;8,11,1,1,4;6,12,3,1,4;5,13,5,1,4;4,14,2,1,4;6,14,3,1,3;9,14,2,1,4;3,15,9,1,4",
latex_steal="6,0,4,1,4;4,1,2,1,4;6,1,4,1,3;10,1,2,1,4;3,2,2,1,4;11,2,2,1,4;3,3,10,1,4;3,4,1,1,4;4,4,1,1,3;5,4,6,1,4;11,4,1,1,3;12,4,1,1,4;3,5,1,1,4;5,5,6,1,4;12,5,1,1,4;3,6,1,1,4;6,6,4,1,4;12,6,1,1,4;4,7,8,1,4;5,8,2,1,4;7,8,2,1,3;9,8,2,1,4;13,8,1,1,4;6,9,4,1,4;12,9,2,1,4;12,10,1,1,4;13,10,1,1,3;14,10,1,1,4;11,11,5,1,4;11,12,2,1,4;13,12,1,1,3;14,12,2,1,4;12,13,3,1,4;13,14,1,1,4",
fishing="6,2,4,1,4;4,3,3,1,4;7,3,2,1,3;9,3,3,1,4;14,3,1,1,4;3,4,12,1,4;2,5,2,1,4;5,5,10,1,4;1,6,11,1,4;12,6,1,1,3;13,6,2,1,4;1,7,13,1,4;2,8,13,1,4;3,9,12,1,4;4,10,3,1,4;7,10,2,1,3;9,10,3,1,4;14,10,1,1,4;6,11,4,1,4",
sell_tag="7,0,7,1,4;6,1,3,1,4;9,1,3,1,3;12,1,3,1,4;5,2,3,1,4;10,2,2,1,4;13,2,2,1,4;4,3,3,1,4;10,3,2,1,4;13,3,2,1,4;3,4,3,1,4;13,4,2,1,4;2,5,3,1,4;6,5,3,1,4;12,5,2,1,4;1,6,3,1,4;5,6,2,1,4;7,6,1,1,3;8,6,2,1,4;11,6,2,1,4;1,7,2,1,4;5,7,2,1,4;8,7,4,1,4;2,8,2,1,4;6,8,3,1,4;10,8,2,1,4;3,9,2,1,4;9,9,2,1,4;4,10,2,1,4;8,10,2,1,4;5,11,4,1,4;6,12,2,1,4",
upgrade_up="7,0,2,1,4;6,1,4,1,4;5,2,6,1,4;4,3,3,1,4;9,3,3,1,4;3,4,3,1,4;10,4,3,1,4;2,5,3,1,4;7,5,2,1,4;11,5,3,1,4;6,6,4,1,4;5,7,6,1,4;4,8,3,1,4;9,8,3,1,4;3,9,3,1,4;10,9,3,1,4;2,10,3,1,4;7,10,2,1,4;11,10,3,1,4;6,11,4,1,4;6,12,4,1,4;6,13,4,1,4;6,14,4,1,4",
rod_up="12,0,1,1,4;11,1,3,1,4;6,2,3,1,4;12,2,1,1,4;5,3,2,1,4;8,3,2,1,4;4,4,2,1,4;9,4,1,1,4;3,5,2,1,4;9,5,1,1,4;2,6,2,1,4;9,6,1,1,4;2,7,2,1,4;9,7,1,1,4;2,8,2,1,4;9,8,1,1,4;2,9,2,1,4;9,9,1,1,4;12,9,1,1,4;2,10,2,1,4;9,10,1,1,4;11,10,3,1,4;2,11,2,1,4;9,11,1,1,4;12,11,1,1,4;1,12,4,1,4;9,12,1,1,4;1,13,4,1,4;8,13,3,1,4;2,14,2,1,4;9,14,1,1,4",
raft_up="7,0,1,1,4;7,1,2,1,4;7,2,3,1,4;7,3,4,1,4;7,4,5,1,4;7,5,6,1,4;7,6,7,1,4;7,7,1,1,4;1,8,14,1,4;2,9,2,1,4;4,9,1,1,3;5,9,6,1,4;11,9,1,1,3;12,9,2,1,4;3,10,10,1,4;1,12,2,1,4;5,12,2,1,4;9,12,2,1,4;13,12,2,1,4;0,13,1,1,4;3,13,2,1,4;7,13,2,1,4;11,13,2,1,4;15,13,1,1,4",
rubber_tap="2,0,3,1,4;2,1,1,1,4;3,1,1,1,3;4,1,2,1,4;2,2,2,1,4;4,2,1,1,3;5,2,2,1,4;11,2,2,1,4;2,3,3,1,4;5,3,1,1,3;6,3,2,1,4;10,3,3,1,4;2,4,2,1,4;6,4,6,1,4;2,5,2,1,4;7,5,4,1,4;2,6,2,1,4;6,6,2,1,4;10,6,2,1,4;2,7,2,1,4;5,7,2,1,4;11,7,2,1,4;2,8,4,1,4;12,8,1,1,4;2,9,3,1,4;8,9,2,1,4;2,10,2,1,4;7,10,4,1,4;2,11,2,1,4;7,11,2,1,4;9,11,1,1,3;10,11,1,1,4;2,12,2,1,4;8,12,2,1,4;2,13,3,1,4;1,14,5,1,4",
crab="2,0,2,1,4;12,0,2,1,4;1,1,2,1,4;4,1,1,1,4;11,1,1,1,4;13,1,2,1,4;1,2,2,1,4;5,2,1,1,4;10,2,1,1,4;13,2,2,1,4;2,3,3,1,4;7,3,2,1,4;11,3,3,1,4;3,4,1,1,4;6,4,1,1,4;9,4,1,1,4;12,4,1,1,4;3,5,10,1,4;2,6,4,1,4;6,6,1,1,3;7,6,2,1,4;9,6,1,1,3;10,6,4,1,4;1,7,14,1,4;1,8,1,1,4;3,8,10,1,4;14,8,1,1,4;0,9,1,1,4;3,9,10,1,4;15,9,1,1,4;1,10,1,1,4;4,10,8,1,4;14,10,1,1,4;0,11,1,1,4;3,11,1,1,4;5,11,2,1,4;9,11,2,1,4;12,11,1,1,4;15,11,1,1,4;3,12,1,1,4;12,12,1,1,4;2,13,1,1,4;13,13,1,1,4",
egg_steal="6,0,4,1,4;4,1,2,1,4;6,1,4,1,3;10,1,2,1,4;3,2,1,1,4;4,2,8,1,3;12,2,1,1,4;2,3,1,1,4;3,3,10,1,3;13,3,1,1,4;2,4,1,1,4;3,4,10,1,3;13,4,1,1,4;1,5,14,1,4;1,6,2,1,4;3,6,2,1,1;5,6,2,1,4;7,6,2,1,3;9,6,2,1,4;11,6,2,1,1;13,6,2,1,4;1,7,14,1,4;1,8,1,1,4;2,8,12,1,3;14,8,1,1,4;1,9,1,1,4;2,9,2,1,3;4,9,1,1,4;5,9,6,1,3;11,9,1,1,4;12,9,2,1,3;14,9,1,1,4;1,10,1,1,4;2,10,3,1,3;5,10,2,1,4;7,10,2,1,3;9,10,2,1,4;11,10,3,1,3;14,10,1,1,4;2,11,1,1,4;3,11,4,1,3;7,11,2,1,4;9,11,4,1,3;13,11,1,1,4;2,12,1,1,4;3,12,10,1,3;13,12,1,1,4;3,13,2,1,4;5,13,6,1,3;11,13,2,1,4;5,14,6,1,4",
sword_egg="13,0,3,1,4;6,1,3,1,4;12,1,3,1,4;4,2,2,1,4;6,2,3,1,3;9,2,1,1,4;11,2,2,1,4;3,3,1,1,4;4,3,5,1,3;9,3,2,1,4;11,3,1,1,3;12,3,1,1,4;2,4,1,1,4;3,4,5,1,3;8,4,2,1,4;10,4,2,1,3;12,4,1,1,4;2,5,1,1,4;3,5,4,1,3;7,5,2,1,4;9,5,3,1,3;12,5,1,1,4;1,6,1,1,4;2,6,4,1,3;6,6,2,1,4;8,6,4,1,3;12,6,1,1,4;1,7,1,1,4;2,7,3,1,3;5,7,2,1,4;7,7,5,1,3;12,7,1,1,4;1,8,1,1,4;2,8,2,1,3;4,8,2,1,4;6,8,6,1,3;12,8,1,1,4;1,9,4,1,4;5,9,7,1,3;12,9,1,1,4;2,10,3,1,4;5,10,6,1,3;11,10,1,1,4;1,11,3,1,4;5,11,1,1,4;6,11,4,1,3;10,11,1,1,4;0,12,3,1,4;6,12,4,1,4;0,13,2,1,4;3,13,1,1,4;0,14,1,1,4",
egg_pet="4,1,2,1,4;10,1,2,1,4;3,2,1,1,4;4,2,2,1,3;6,2,4,1,4;10,2,2,1,3;12,2,1,1,4;3,3,1,1,4;4,3,8,1,3;12,3,1,1,4;3,4,1,1,4;4,4,1,1,3;5,4,1,1,4;6,4,4,1,3;10,4,1,1,4;11,4,1,1,3;12,4,1,1,4;3,5,1,1,4;4,5,3,1,3;7,5,2,1,2;9,5,3,1,3;12,5,1,1,4;2,6,1,1,4;3,6,10,1,3;13,6,1,1,4;2,7,2,1,4;4,7,1,1,3;5,7,1,1,4;6,7,1,1,3;7,7,2,1,4;9,7,1,1,3;10,7,1,1,4;11,7,1,1,3;12,7,2,1,4;1,8,1,1,4;2,8,1,1,3;3,8,2,1,4;5,8,1,1,3;6,8,1,1,4;7,8,2,1,3;9,8,1,1,4;10,8,1,1,3;11,8,2,1,4;13,8,1,1,3;14,8,1,1,4;1,9,1,1,4;2,9,3,1,3;5,9,2,1,4;7,9,2,1,3;9,9,2,1,4;11,9,3,1,3;14,9,1,1,4;1,10,1,1,4;2,10,12,1,3;14,10,1,1,4;2,11,1,1,4;3,11,10,1,3;13,11,1,1,4;2,12,1,1,4;3,12,10,1,3;13,12,1,1,4;3,13,2,1,4;5,13,6,1,3;11,13,2,1,4;5,14,6,1,4",
blade_train="1,0,3,1,4;12,0,3,1,4;1,1,1,1,4;2,1,1,1,3;3,1,2,1,4;11,1,2,1,4;13,1,1,1,3;14,1,1,1,4;2,2,2,1,4;4,2,1,1,3;5,2,1,1,4;10,2,1,1,4;11,2,1,1,3;12,2,2,1,4;3,3,2,1,4;5,3,1,1,3;6,3,1,1,4;9,3,1,1,4;10,3,1,1,3;11,3,2,1,4;4,4,2,1,4;6,4,1,1,3;7,4,2,1,4;9,4,1,1,3;10,4,2,1,4;5,5,2,1,4;7,5,2,1,3;9,5,2,1,4;6,6,4,1,4;5,7,2,1,4;7,7,2,1,3;9,7,2,1,4;4,8,2,1,4;6,8,1,1,3;7,8,2,1,4;9,8,1,1,3;10,8,2,1,4;3,9,2,1,4;5,9,1,1,3;6,9,1,1,4;9,9,1,1,4;10,9,1,1,3;11,9,2,1,4;1,10,4,1,4;11,10,4,1,4;2,11,2,1,4;12,11,2,1,4;1,12,1,1,4;2,12,1,1,3;3,12,1,1,4;12,12,1,1,4;13,12,1,1,3;14,12,1,1,4;0,13,2,1,4;14,13,2,1,4",
knight_helm="6,0,4,1,4;5,1,1,1,4;6,1,4,1,3;10,1,1,1,4;3,2,10,1,4;2,3,1,1,4;3,3,10,1,3;13,3,1,1,4;2,4,1,1,4;3,4,10,1,3;13,4,1,1,4;1,5,1,1,4;2,5,12,1,3;14,5,1,1,4;1,6,1,1,4;2,6,1,1,3;3,6,11,1,4;14,6,1,1,3;15,6,1,1,4;1,7,1,1,4;2,7,1,1,3;3,7,1,1,4;4,7,3,1,1;7,7,2,1,4;9,7,3,1,1;12,7,1,1,4;13,7,1,1,3;14,7,1,1,4;1,8,1,1,4;2,8,1,1,3;3,8,4,1,4;7,8,2,1,3;9,8,4,1,4;13,8,1,1,3;14,8,1,1,4;1,9,1,1,4;2,9,4,1,3;6,9,1,1,4;7,9,2,1,3;9,9,1,1,4;10,9,4,1,3;14,9,1,1,4;2,10,1,1,4;3,10,3,1,3;6,10,1,1,4;7,10,2,1,3;9,10,1,1,4;10,10,3,1,3;13,10,1,1,4;2,11,1,1,4;3,11,3,1,3;6,11,1,1,4;7,11,2,1,3;9,11,1,1,4;10,11,3,1,3;13,11,1,1,4;3,12,1,1,4;4,12,2,1,3;6,12,1,1,4;7,12,2,1,3;9,12,1,1,4;10,12,2,1,3;12,12,1,1,4;4,13,2,1,4;6,13,4,1,3;10,13,2,1,4;6,14,4,1,4",
egg_summon="2,0,1,1,4;13,0,1,1,4;1,1,3,1,4;6,1,4,1,4;12,1,3,1,4;2,2,1,1,4;4,2,2,1,4;6,2,4,1,3;10,2,2,1,4;13,2,1,1,4;3,3,1,1,4;4,3,8,1,3;12,3,1,1,4;2,4,1,1,4;3,4,4,1,3;7,4,2,1,4;9,4,4,1,3;13,4,1,1,4;2,5,1,1,4;3,5,3,1,3;6,5,4,1,4;10,5,3,1,3;13,5,1,1,4;1,6,1,1,4;2,6,3,1,3;5,6,2,1,4;7,6,2,1,3;9,6,2,1,4;11,6,3,1,3;14,6,1,1,4;1,7,1,1,4;2,7,4,1,3;6,7,4,1,4;10,7,4,1,3;14,7,1,1,4;1,8,1,1,4;2,8,5,1,3;7,8,2,1,4;9,8,5,1,3;14,8,1,1,4;1,9,1,1,4;2,9,12,1,3;14,9,1,1,4;2,10,1,1,4;3,10,10,1,3;13,10,1,1,4;2,11,1,1,4;3,11,10,1,3;13,11,1,1,4;1,12,1,1,4;3,12,2,1,4;5,12,6,1,3;11,12,2,1,4;14,12,1,1,4;0,13,3,1,4;5,13,6,1,4;13,13,3,1,4;1,14,1,1,4;14,14,1,1,4",
slash_bolt="9,0,5,1,4;8,1,2,1,4;10,1,2,1,3;12,1,1,1,4;7,2,2,1,4;9,2,2,1,3;11,2,1,1,4;6,3,2,1,4;8,3,2,1,3;10,3,1,1,4;5,4,2,1,4;7,4,2,1,3;9,4,1,1,4;4,5,2,1,4;6,5,2,1,3;8,5,6,1,4;3,6,2,1,4;5,6,7,1,3;12,6,2,1,4;8,7,2,1,4;10,7,2,1,3;12,7,1,1,4;7,8,2,1,4;9,8,2,1,3;11,8,1,1,4;6,9,2,1,4;8,9,2,1,3;10,9,1,1,4;5,10,2,1,4;7,10,2,1,3;9,10,1,1,4;4,11,2,1,4;6,11,2,1,3;8,11,1,1,4;3,12,2,1,4;5,12,2,1,3;7,12,1,1,4;2,13,3,1,4;5,13,1,1,3;6,13,1,1,4;2,14,3,1,4",
rune_crystal="7,0,2,1,4;6,1,1,1,4;7,1,2,1,3;9,1,1,1,4;5,2,1,1,4;6,2,4,1,3;10,2,1,1,4;4,3,1,1,4;5,3,2,1,3;7,3,2,1,4;9,3,2,1,3;11,3,1,1,4;3,4,1,1,4;4,4,2,1,3;6,4,1,1,4;7,4,2,1,3;9,4,1,1,4;10,4,2,1,3;12,4,1,1,4;2,5,1,1,4;3,5,2,1,3;5,5,1,1,4;6,5,4,1,3;10,5,1,1,4;11,5,2,1,3;13,5,1,1,4;1,6,1,1,4;2,6,2,1,3;4,6,1,1,4;5,6,2,1,3;7,6,2,1,4;9,6,2,1,3;11,6,1,1,4;12,6,2,1,3;14,6,1,1,4;1,7,1,1,4;2,7,2,1,3;4,7,1,1,4;5,7,2,1,3;7,7,2,1,4;9,7,2,1,3;11,7,1,1,4;12,7,2,1,3;14,7,1,1,4;2,8,1,1,4;3,8,2,1,3;5,8,1,1,4;6,8,4,1,3;10,8,1,1,4;11,8,2,1,3;13,8,1,1,4;3,9,1,1,4;4,9,2,1,3;6,9,1,1,4;7,9,2,1,3;9,9,1,1,4;10,9,2,1,3;12,9,1,1,4;4,10,1,1,4;5,10,2,1,3;7,10,2,1,4;9,10,2,1,3;11,10,1,1,4;5,11,1,1,4;6,11,4,1,3;10,11,1,1,4;6,12,1,1,4;7,12,2,1,3;9,12,1,1,4;7,13,2,1,4",
dungeon_arch="4,0,8,1,4;2,1,2,1,4;4,1,8,1,3;12,1,2,1,4;1,2,1,1,4;2,2,2,1,3;4,2,8,1,4;12,2,2,1,3;14,2,1,1,4;1,3,1,1,4;2,3,1,1,3;3,3,1,1,4;6,3,1,1,4;9,3,1,1,4;12,3,1,1,4;13,3,1,1,3;14,3,1,1,4;1,4,1,1,4;2,4,1,1,3;3,4,1,1,4;6,4,1,1,4;9,4,1,1,4;12,4,1,1,4;13,4,1,1,3;14,4,1,1,4;1,5,1,1,4;2,5,1,1,3;3,5,12,1,4;1,6,1,1,4;2,6,1,1,3;3,6,1,1,4;6,6,1,1,4;9,6,1,1,4;12,6,1,1,4;13,6,1,1,3;14,6,1,1,4;1,7,1,1,4;2,7,1,1,3;3,7,1,1,4;6,7,1,1,4;9,7,1,1,4;12,7,1,1,4;13,7,1,1,3;14,7,1,1,4;1,8,1,1,4;2,8,1,1,3;3,8,1,1,4;6,8,1,1,4;9,8,1,1,4;12,8,1,1,4;13,8,1,1,3;14,8,1,1,4;1,9,1,1,4;2,9,1,1,3;3,9,12,1,4;1,10,1,1,4;2,10,1,1,3;3,10,1,1,4;6,10,1,1,4;9,10,1,1,4;12,10,1,1,4;13,10,1,1,3;14,10,1,1,4;1,11,1,1,4;2,11,1,1,3;3,11,1,1,4;6,11,1,1,4;9,11,1,1,4;12,11,1,1,4;13,11,1,1,3;14,11,1,1,4;1,12,1,1,4;2,12,1,1,3;3,12,1,1,4;6,12,1,1,4;9,12,1,1,4;12,12,1,1,4;13,12,1,1,3;14,12,1,1,4;0,13,16,1,4;0,14,16,1,4",
event_crown="7,1,2,1,4;2,2,1,1,4;6,2,1,1,4;7,2,2,1,3;9,2,1,1,4;13,2,1,1,4;1,3,3,1,4;6,3,1,1,4;7,3,2,1,3;9,3,1,1,4;12,3,3,1,4;1,4,1,1,4;2,4,1,1,3;3,4,1,1,4;5,4,1,1,4;6,4,4,1,3;10,4,1,1,4;12,4,1,1,4;13,4,1,1,3;14,4,1,1,4;1,5,1,1,4;2,5,1,1,3;3,5,2,1,4;5,5,6,1,3;11,5,2,1,4;13,5,1,1,3;14,5,1,1,4;1,6,1,1,4;2,6,12,1,3;14,6,1,1,4;1,7,1,1,4;2,7,2,1,3;4,7,1,1,4;5,7,2,1,3;7,7,2,1,4;9,7,2,1,3;11,7,1,1,4;12,7,2,1,3;14,7,1,1,4;1,8,1,1,4;2,8,12,1,3;14,8,1,1,4;2,9,1,1,4;3,9,10,1,3;13,9,1,1,4;2,10,12,1,4;2,11,1,1,4;3,11,10,1,3;13,11,1,1,4;2,12,12,1,4",
swing_trail="8,0,6,1,4;5,1,3,1,4;8,1,5,1,3;13,1,2,1,4;3,2,2,1,4;5,2,4,1,3;9,2,3,1,4;12,2,2,1,3;14,2,1,1,4;2,3,1,1,4;3,3,3,1,3;6,3,2,1,4;12,3,2,1,4;1,4,1,1,4;2,4,2,1,3;4,4,2,1,4;1,5,1,1,4;2,5,1,1,3;3,5,1,1,4;10,5,3,1,4;0,6,1,1,4;1,6,1,1,3;2,6,1,1,4;9,6,1,1,4;10,6,2,1,3;12,6,1,1,4;0,7,1,1,4;1,7,1,1,3;2,7,1,1,4;8,7,1,1,4;9,7,2,1,3;11,7,1,1,4;0,8,1,1,4;1,8,1,1,3;2,8,1,1,4;7,8,1,1,4;8,8,2,1,3;10,8,1,1,4;1,9,1,1,4;2,9,1,1,3;3,9,1,1,4;6,9,1,1,4;7,9,2,1,3;9,9,1,1,4;1,10,1,1,4;2,10,2,1,3;4,10,2,1,4;6,10,2,1,3;8,10,1,1,4;2,11,1,1,4;3,11,3,1,3;6,11,2,1,4;3,12,4,1,4;2,13,2,1,4;5,13,1,1,4;1,14,2,1,4",
egg_codex="2,0,11,1,4;1,1,1,1,4;2,1,11,1,3;13,1,1,1,4;1,2,1,1,4;2,2,1,1,3;3,2,9,1,4;12,2,1,1,3;13,2,1,1,4;1,3,1,1,4;2,3,1,1,3;3,3,1,1,4;6,3,3,1,4;11,3,1,1,4;12,3,1,1,3;13,3,1,1,4;1,4,1,1,4;2,4,1,1,3;3,4,1,1,4;5,4,1,1,4;6,4,3,1,3;9,4,1,1,4;11,4,1,1,4;12,4,1,1,3;13,4,1,1,4;1,5,1,1,4;2,5,1,1,3;3,5,2,1,4;5,5,5,1,3;10,5,2,1,4;12,5,1,1,3;13,5,1,1,4;1,6,1,1,4;2,6,1,1,3;3,6,2,1,4;5,6,5,1,3;10,6,2,1,4;12,6,1,1,3;13,6,1,1,4;1,7,1,1,4;2,7,1,1,3;3,7,2,1,4;5,7,5,1,3;10,7,2,1,4;12,7,1,1,3;13,7,1,1,4;1,8,1,1,4;2,8,1,1,3;3,8,1,1,4;5,8,1,1,4;6,8,3,1,3;9,8,1,1,4;11,8,1,1,4;12,8,1,1,3;13,8,1,1,4;1,9,1,1,4;2,9,1,1,3;3,9,1,1,4;6,9,3,1,4;11,9,1,1,4;12,9,1,1,3;13,9,1,1,4;1,10,1,1,4;2,10,1,1,3;3,10,9,1,4;12,10,1,1,3;13,10,1,1,4;1,11,1,1,4;2,11,11,1,3;13,11,1,1,4;1,12,1,1,4;2,12,1,1,3;3,12,11,1,4;1,13,1,1,4;2,13,11,1,3;13,13,1,1,4;2,14,11,1,4",
},
[18]={
dumbbell="2,6,2,6,4;4,4,2,10,4;6,8,6,2,3;12,4,2,10,4;14,6,2,6,4;1,8,1,2,2;16,8,1,2,2",
film="2,3,14,1,4;2,14,14,1,4;2,3,1,12,4;15,3,1,12,4;4,3,1,1,2;7,3,1,1,2;10,3,1,1,2;13,3,1,1,2;4,14,1,1,2;7,14,1,1,2;10,14,1,1,2;13,14,1,1,2;7,6,1,6,4;8,7,1,4,4;9,8,1,2,4;10,8,1,2,2",
home="8,2,2,1,3;6,3,1,1,1;7,3,4,1,4;11,3,1,1,1;5,4,1,1,1;6,4,2,1,4;8,4,2,1,1;10,4,2,1,4;12,4,1,1,1;4,5,1,1,2;5,5,1,1,4;6,5,1,1,3;11,5,1,1,3;12,5,1,1,4;13,5,1,1,2;3,6,1,1,2;4,6,1,1,4;5,6,1,1,3;12,6,1,1,3;13,6,1,1,4;14,6,1,1,2;2,7,1,1,2;3,7,1,1,4;4,7,1,2,3;13,7,1,2,3;14,7,1,1,4;15,7,1,1,2;1,8,1,1,2;2,8,2,1,4;14,8,2,1,4;16,8,1,1,2;2,9,1,1,1;3,9,2,5,3;13,9,2,5,3;15,9,1,1,1;7,10,4,1,4;7,11,1,4,4;8,11,2,1,3;10,11,1,4,4;8,12,2,2,2;3,14,1,2,3;4,14,1,1,4;5,14,2,1,2;8,14,2,1,3;11,14,2,1,2;13,14,1,1,4;14,14,1,2,3;4,15,10,1,4",
gear="8,1,2,3,4;7,2,1,2,1;10,2,1,2,1;3,3,2,1,4;5,3,1,1,1;12,3,1,1,1;13,3,2,1,4;3,4,3,1,4;6,4,1,1,2;7,4,4,1,4;11,4,1,1,2;12,4,3,1,4;3,5,1,1,1;4,5,10,1,4;14,5,1,1,1;4,6,1,1,2;5,6,2,1,4;7,6,1,1,2;10,6,1,1,2;11,6,2,1,4;13,6,1,1,2;2,7,2,1,1;4,7,2,1,4;6,7,1,1,2;11,7,1,1,2;12,7,2,1,4;14,7,2,1,1;1,8,5,2,4;12,8,5,2,4;2,10,2,1,1;4,10,2,1,4;6,10,1,1,2;11,10,1,1,2;12,10,2,1,4;14,10,2,1,1;4,11,1,1,2;5,11,2,1,4;7,11,1,1,2;10,11,1,1,2;11,11,2,1,4;13,11,1,1,2;3,12,1,1,1;4,12,10,1,4;14,12,1,1,1;3,13,3,1,4;6,13,1,1,2;7,13,4,1,4;11,13,1,1,2;12,13,3,1,4;3,14,2,1,4;5,14,1,1,1;7,14,1,2,1;8,14,2,3,4;10,14,1,2,1;12,14,1,1,1;13,14,2,1,4",
bell="7,2,1,1,1;8,2,2,1,2;10,2,1,1,1;6,3,1,1,3;7,3,4,1,4;11,3,1,1,3;5,4,2,1,4;7,4,1,1,2;10,4,1,1,2;11,4,2,1,4;4,5,1,1,2;5,5,1,1,4;6,5,1,1,1;11,5,1,1,1;12,5,1,1,4;13,5,1,1,2;4,6,1,6,4;5,6,1,6,2;12,6,1,6,2;13,6,1,6,4;3,11,1,1,1;14,11,1,1,1;3,12,2,1,4;5,12,8,1,1;13,12,2,1,4;2,13,1,1,2;3,13,12,1,4;15,13,1,1,2;3,14,5,1,1;8,14,2,1,2;10,14,5,1,1;7,15,1,1,1;8,15,2,2,4;10,15,1,1,1",
chat="3,2,12,1,1;2,3,14,1,4;2,4,1,8,4;3,4,1,7,2;4,4,10,1,1;14,4,1,7,2;15,4,1,8,4;5,7,1,1,1;6,7,1,1,3;8,7,2,1,2;11,7,1,1,3;12,7,1,1,1;5,8,1,1,2;6,8,1,1,4;8,8,2,1,3;11,8,1,1,4;12,8,1,1,2;3,11,1,1,3;4,11,1,1,2;7,11,1,1,1;8,11,6,1,2;14,11,1,1,3;2,12,3,1,4;5,12,1,1,1;6,12,1,1,2;7,12,9,1,4;3,13,1,3,1;4,13,1,1,4;5,13,1,1,3;6,13,1,1,4;7,13,1,1,2;4,14,2,1,4;6,14,1,1,2;4,15,1,1,4;5,15,1,1,2",
list="3,3,1,1,2;4,3,1,1,1;7,3,9,1,1;2,4,1,1,2;3,4,1,1,4;4,4,1,1,2;6,4,1,1,2;7,4,9,1,4;3,5,1,1,2;4,5,1,1,1;7,5,9,1,1;2,8,1,2,1;3,8,1,2,4;4,8,1,2,2;6,8,1,2,1;7,8,9,2,3;3,12,1,1,2;4,12,1,1,1;7,12,9,1,1;2,13,1,1,2;3,13,1,1,4;4,13,1,1,2;6,13,1,1,2;7,13,9,1,4;3,14,1,1,2;4,14,1,1,1;7,14,9,1,1",
spark="13,1,2,1,1;13,2,2,1,2;7,3,1,1,1;11,3,1,2,1;12,3,1,2,2;13,3,1,1,4;14,3,1,1,3;15,3,1,2,2;16,3,1,2,1;7,4,1,1,3;13,4,2,1,4;7,5,1,3,4;8,5,1,1,1;13,5,2,1,2;6,6,1,1,1;8,6,1,1,2;13,6,2,1,1;6,7,1,1,2;8,7,1,1,3;5,8,1,1,1;6,8,3,1,4;9,8,1,1,2;1,9,1,1,1;2,9,1,1,2;3,9,1,1,3;4,9,8,1,4;12,9,1,2,2;13,9,1,1,1;2,10,1,1,1;3,10,1,1,2;4,10,1,1,3;5,10,6,1,4;11,10,1,1,3;6,11,1,1,3;7,11,2,1,4;9,11,1,1,1;6,12,1,1,2;7,12,1,3,4;8,12,1,1,3;6,13,1,1,1;8,13,1,1,2;8,14,1,1,1;7,15,1,1,2",
dice="2,2,1,1,1;3,2,12,1,2;15,2,1,1,1;2,3,1,12,2;3,3,12,1,4;15,3,1,12,2;3,4,1,10,4;14,4,1,10,4;5,5,1,1,2;6,5,1,1,4;7,5,1,1,1;5,6,2,1,4;7,6,1,1,2;5,7,1,1,1;6,7,1,1,2;8,8,2,2,4;11,10,1,1,2;12,10,1,1,1;10,11,1,1,2;11,11,2,1,4;10,12,1,1,1;11,12,1,1,4;12,12,1,1,2;3,14,12,1,4;2,15,1,1,1;3,15,12,1,2;15,15,1,1,1",
cart="1,2,3,1,2;4,2,1,1,1;1,3,1,1,3;2,3,3,1,4;3,4,1,1,2;4,4,1,1,4;5,4,11,1,1;3,5,1,1,1;4,5,12,1,4;16,5,1,1,2;4,6,1,1,4;5,6,1,1,3;6,6,8,1,1;14,6,1,1,3;15,6,1,1,4;4,7,2,1,3;14,7,1,3,4;15,7,1,1,3;4,8,1,1,2;5,8,1,3,4;13,8,1,1,1;15,8,1,1,2;4,9,1,1,1;6,9,1,1,1;13,9,1,1,2;6,10,1,1,3;7,10,6,1,2;13,10,1,1,4;14,10,1,1,2;5,11,1,1,3;6,11,8,1,4;14,11,1,1,1;5,13,1,1,1;6,13,1,1,4;7,13,1,1,3;11,13,1,1,2;12,13,1,1,4;13,13,1,1,2;5,14,1,1,3;6,14,2,1,4;8,14,1,1,1;11,14,3,1,4;5,15,1,1,2;6,15,1,1,4;7,15,1,1,3;11,15,1,1,2;12,15,1,1,4;13,15,1,1,3",
coin="8,1,2,1,1;5,2,1,1,1;6,2,1,1,3;7,2,4,1,4;11,2,1,1,3;12,2,1,1,1;4,3,1,1,2;5,3,2,1,4;7,3,1,1,2;8,3,2,1,1;10,3,1,1,2;11,3,2,1,4;13,3,1,1,2;3,4,1,1,2;4,4,1,1,4;5,4,1,1,2;12,4,1,1,2;13,4,1,1,4;14,4,1,1,2;2,5,1,1,1;3,5,1,2,4;4,5,1,1,2;8,5,2,1,3;13,5,1,1,2;14,5,1,2,4;15,5,1,1,1;2,6,1,1,3;7,6,5,1,4;15,6,1,1,3;2,7,1,4,4;3,7,1,1,2;6,7,1,1,1;7,7,3,2,4;10,7,2,1,2;14,7,1,1,2;15,7,1,4,4;1,8,1,2,1;3,8,1,2,1;6,8,1,1,2;10,8,1,1,3;11,8,1,1,1;14,8,1,2,1;16,8,1,2,1;6,9,1,1,1;7,9,1,1,3;8,9,3,2,4;11,9,1,2,2;3,10,1,1,2;6,10,2,1,2;14,10,1,1,2;2,11,1,1,3;3,11,1,2,4;6,11,5,1,4;11,11,1,1,1;14,11,1,2,4;15,11,1,1,3;2,12,1,1,1;4,12,1,1,2;8,12,2,1,3;13,12,1,1,2;15,12,1,1,1;3,13,1,1,2;4,13,1,1,4;5,13,1,1,2;12,13,1,1,2;13,13,1,1,4;14,13,1,1,2;4,14,1,1,2;5,14,2,1,4;7,14,1,1,2;8,14,2,1,1;10,14,1,1,2;11,14,2,1,4;13,14,1,1,2;5,15,1,1,1;6,15,1,1,3;7,15,4,1,4;11,15,1,1,3;12,15,1,1,1;8,16,2,1,1",
gift="5,2,1,1,3;6,2,2,1,4;8,2,2,1,2;10,2,2,1,4;12,2,1,1,3;4,3,1,2,2;5,3,1,1,4;6,3,1,1,1;7,3,1,1,2;8,3,2,3,4;10,3,1,1,2;11,3,1,1,1;12,3,1,1,4;13,3,1,2,2;5,4,1,1,3;12,4,1,1,3;2,5,2,1,2;4,5,1,1,3;5,5,1,1,4;6,5,1,1,2;7,5,1,1,3;10,5,1,1,3;11,5,1,1,2;12,5,1,1,4;13,5,1,1,3;14,5,2,1,2;2,6,14,1,4;2,7,1,1,4;3,7,1,1,2;8,7,2,1,3;14,7,1,1,2;15,7,1,1,4;2,8,2,1,4;4,8,4,1,3;8,8,2,2,4;10,8,4,1,3;14,8,2,1,4;2,9,1,1,3;3,9,2,1,4;5,9,3,1,3;10,9,3,1,3;13,9,2,1,4;15,9,1,1,3;3,10,2,4,3;8,10,2,4,3;13,10,2,4,3;3,14,1,2,3;4,14,1,1,4;5,14,3,1,2;8,14,2,1,4;10,14,3,1,2;13,14,1,1,4;14,14,1,2,3;4,15,10,1,4",
ticket="1,4,1,1,1;2,4,14,1,3;16,4,1,1,1;1,5,1,3,2;2,5,1,3,4;3,5,12,1,3;15,5,1,3,4;16,5,1,3,2;10,6,1,6,1;11,6,1,1,2;3,7,1,1,1;11,7,1,4,3;14,7,1,1,1;2,8,1,2,3;3,8,1,2,4;14,8,1,2,4;15,8,1,2,3;1,10,1,3,2;2,10,1,3,4;3,10,1,1,1;14,10,1,1,1;15,10,1,3,4;16,10,1,3,2;11,11,1,1,2;3,12,12,1,3;1,13,1,1,1;2,13,14,1,3;16,13,1,1,1",
scroll="4,1,10,1,2;3,2,1,14,1;4,2,10,1,4;14,2,1,14,1;4,3,1,12,4;5,3,1,5,1;12,3,1,5,1;13,3,1,12,4;6,5,6,1,2;6,6,6,1,4;5,8,8,1,1;5,9,1,4,1;6,9,6,1,4;12,9,1,6,1;7,10,4,1,1;7,11,3,1,1;6,12,4,1,4;10,12,1,1,1;5,13,5,1,1;5,14,1,1,1;4,15,10,1,4;4,16,10,1,2",
book="1,2,1,1,1;2,2,5,1,2;11,2,5,1,2;16,2,1,1,1;1,3,1,11,2;2,3,6,1,4;8,3,2,1,1;10,3,6,1,4;16,3,1,11,2;2,4,1,9,4;6,4,1,1,1;7,4,1,1,3;8,4,2,1,4;10,4,1,1,3;11,4,1,1,1;15,4,1,9,4;8,5,2,9,3;3,12,4,1,1;11,12,4,1,1;2,13,5,1,4;7,13,1,1,2;10,13,1,1,2;11,13,5,1,4;2,14,4,1,1;6,14,1,1,2;7,14,4,1,4;11,14,1,1,2;12,14,4,1,1;7,15,1,1,1;8,15,2,1,4;10,15,1,1,1",
castle="2,2,1,1,1;3,2,3,1,2;7,2,4,1,2;12,2,3,1,2;15,2,1,1,1;2,3,1,13,2;3,3,3,1,4;6,3,1,2,1;7,3,1,1,3;8,3,2,1,4;10,3,1,1,3;11,3,1,2,1;12,3,3,1,4;15,3,1,13,2;3,4,1,11,4;4,4,1,2,1;5,4,1,1,4;7,4,4,1,3;12,4,1,1,4;13,4,1,2,1;14,4,1,11,4;5,5,3,1,4;8,5,2,1,3;10,5,3,1,4;5,6,3,1,2;8,6,2,1,1;10,6,3,1,2;8,9,2,1,2;7,10,1,1,3;8,10,2,1,4;10,10,1,1,3;6,11,1,3,2;7,11,1,4,4;8,11,2,1,2;10,11,1,4,4;11,11,1,3,2;8,12,2,2,1;4,14,2,1,2;6,14,1,1,3;8,14,2,1,2;11,14,1,1,3;12,14,2,1,2;3,15,12,1,4",
flag="3,1,2,1,1;3,2,2,1,3;5,2,1,1,1;3,3,1,7,3;4,3,4,1,4;8,3,2,1,3;10,3,2,1,2;12,3,1,1,1;4,4,10,1,4;14,4,1,1,2;4,5,9,1,4;13,5,1,1,1;4,6,8,2,4;12,6,1,1,1;12,7,1,1,2;4,8,9,1,4;13,8,1,1,2;4,9,10,1,4;14,9,1,1,2;3,10,2,6,3;3,16,2,1,1",
skull="6,1,1,1,1;7,1,1,1,2;8,1,2,1,3;10,1,1,1,2;11,1,1,1,1;5,2,1,1,3;6,2,6,1,4;12,2,1,1,3;4,3,1,1,3;5,3,1,1,4;6,3,1,1,2;11,3,1,1,2;12,3,1,1,4;13,3,1,1,3;3,4,1,1,2;4,4,1,1,4;5,4,1,1,2;12,4,1,1,2;13,4,1,1,4;14,4,1,1,2;3,5,1,6,4;4,5,1,1,2;13,5,1,1,2;14,5,1,6,4;2,6,1,4,2;6,6,1,1,2;7,6,1,1,1;10,6,1,1,1;11,6,1,1,2;15,6,1,4,2;5,7,3,2,4;10,7,3,2,4;8,8,2,1,1;4,9,2,1,1;6,9,1,1,3;7,9,1,1,2;10,9,1,1,2;11,9,1,1,3;12,9,2,1,1;4,10,1,1,3;13,10,1,1,3;3,11,1,1,2;4,11,2,1,4;6,11,1,1,1;11,11,1,1,1;12,11,2,1,4;14,11,1,1,2;4,12,1,1,1;5,12,1,3,4;6,12,1,2,2;8,12,2,1,1;11,12,1,2,2;12,12,1,3,4;13,12,1,1,1;8,13,2,1,2;6,14,1,1,3;7,14,1,1,2;8,14,2,1,3;10,14,1,1,2;11,14,1,1,3;5,15,8,1,4",
ghost="6,2,1,1,2;7,2,4,1,4;11,2,1,1,2;4,3,1,1,1;5,3,2,1,4;7,3,1,1,3;8,3,2,1,2;10,3,1,1,3;11,3,2,1,4;13,3,1,1,1;4,4,2,1,4;6,4,1,1,1;11,4,1,1,1;12,4,2,1,4;3,5,1,1,2;4,5,1,1,4;5,5,1,1,1;12,5,1,1,1;13,5,1,1,4;14,5,1,1,2;3,6,1,8,4;4,6,1,2,2;13,6,1,2,2;14,6,1,8,4;6,7,2,2,4;10,7,2,2,4;2,8,1,7,1;4,8,2,1,1;8,8,2,1,1;12,8,2,1,1;15,8,1,7,1;4,9,1,4,1;6,9,2,1,1;10,9,2,1,1;13,9,1,4,1;4,13,1,1,2;5,13,1,1,4;6,13,1,1,3;8,13,2,1,2;11,13,1,1,3;12,13,1,1,4;13,13,1,1,2;3,14,2,1,4;5,14,1,1,3;6,14,6,1,4;12,14,1,1,3;13,14,2,1,4;3,15,1,1,4;4,15,1,1,2;6,15,1,1,1;7,15,1,1,4;8,15,2,1,2;10,15,1,1,4;11,15,1,1,1;13,15,1,1,2;14,15,1,1,4",
search="5,2,1,1,2;6,2,3,1,3;9,2,1,1,2;4,3,1,1,3;5,3,2,1,4;7,3,2,1,3;9,3,2,1,4;11,3,1,1,1;3,4,1,1,3;4,4,1,1,4;5,4,1,1,2;9,4,1,1,1;10,4,1,1,3;11,4,1,2,4;2,5,1,1,2;3,5,1,2,4;4,5,1,1,2;12,5,1,1,2;2,6,1,1,3;11,6,1,3,2;12,6,1,3,4;2,7,2,2,3;2,9,1,1,2;3,9,1,2,4;4,9,1,1,1;11,9,1,2,4;12,9,1,1,3;4,10,1,1,3;10,10,1,1,2;12,10,1,1,2;3,11,1,1,1;4,11,2,1,4;6,11,3,1,2;9,11,4,1,4;13,11,1,1,1;5,12,1,1,2;6,12,3,1,4;9,12,1,1,3;10,12,1,1,2;11,12,3,1,4;14,12,1,1,1;11,13,1,1,1;12,13,3,1,4;15,13,1,1,1;12,14,1,1,1;13,14,3,1,4;13,15,1,1,1;14,15,2,1,4;16,15,1,1,1;15,16,1,1,1",
portal="8,1,2,1,1;5,2,1,1,1;6,2,1,1,3;7,2,4,1,4;11,2,1,1,3;12,2,1,1,1;4,3,1,1,2;5,3,2,1,4;7,3,1,1,2;8,3,2,1,1;10,3,1,1,2;11,3,2,1,4;3,4,1,1,2;4,4,1,1,4;5,4,1,1,2;2,5,1,1,1;3,5,1,2,4;4,5,1,1,2;6,5,1,1,1;7,5,1,1,3;8,5,2,1,4;10,5,1,1,3;11,5,1,1,1;2,6,1,1,3;5,6,1,1,1;6,6,2,1,4;8,6,2,1,2;10,6,2,1,4;12,6,1,1,1;2,7,1,4,4;3,7,1,1,2;5,7,1,1,3;6,7,1,1,4;7,7,1,1,1;10,7,1,1,1;11,7,1,1,4;12,7,1,1,3;1,8,1,2,1;3,8,1,2,1;5,8,2,1,2;8,8,2,2,3;11,8,1,2,2;12,8,1,2,4;3,10,1,1,2;10,10,1,1,1;11,10,1,1,4;12,10,1,1,3;14,10,2,1,1;2,11,1,1,3;3,11,1,2,4;6,11,1,1,1;7,11,1,1,4;8,11,2,1,2;10,11,2,1,4;12,11,1,1,1;14,11,1,2,4;15,11,1,1,3;2,12,1,1,1;4,12,1,1,2;7,12,1,1,3;8,12,2,1,4;10,12,1,1,3;11,12,1,1,1;13,12,1,1,2;15,12,1,1,1;3,13,1,1,2;4,13,1,1,4;5,13,1,1,2;12,13,1,1,2;13,13,1,1,4;14,13,1,1,2;4,14,1,1,2;5,14,2,1,4;7,14,1,1,2;8,14,2,1,1;10,14,1,1,2;11,14,2,1,4;13,14,1,1,2;5,15,1,1,1;6,15,1,1,3;7,15,4,1,4;11,15,1,1,3;12,15,1,1,1;8,16,2,1,1",
globe="7,1,4,1,1;5,2,1,1,2;6,2,6,1,4;12,2,1,1,2;4,3,1,1,3;5,3,1,1,4;6,3,1,1,3;7,3,1,2,4;8,3,2,1,3;10,3,1,2,4;11,3,1,1,3;12,3,1,1,4;13,3,1,1,3;3,4,1,1,3;4,4,1,1,4;5,4,2,1,2;11,4,2,1,2;13,4,1,1,4;14,4,1,1,3;2,5,1,1,2;3,5,1,1,4;4,5,1,1,2;5,5,1,1,1;6,5,1,1,4;7,5,1,1,1;10,5,1,1,1;11,5,1,1,4;12,5,1,1,1;13,5,1,1,2;14,5,1,1,4;15,5,1,1,2;2,6,1,6,4;3,6,1,1,3;5,6,1,2,2;6,6,1,2,3;11,6,1,2,3;12,6,1,2,2;14,6,1,1,3;15,6,1,6,4;1,7,1,4,1;3,7,1,1,2;14,7,1,1,2;16,7,1,4,1;3,8,2,2,2;5,8,1,2,3;6,8,1,2,4;7,8,4,2,2;11,8,1,2,4;12,8,1,2,3;13,8,2,2,2;3,10,1,1,2;5,10,1,2,2;6,10,1,2,3;11,10,1,2,3;12,10,1,2,2;14,10,1,1,2;3,11,1,1,3;14,11,1,1,3;2,12,1,1,2;3,12,1,1,4;4,12,1,1,2;5,12,1,1,1;6,12,1,1,4;7,12,1,1,1;10,12,1,1,1;11,12,1,1,4;12,12,1,1,1;13,12,1,1,2;14,12,1,1,4;15,12,1,1,2;3,13,1,1,3;4,13,1,1,4;5,13,2,1,2;7,13,1,2,4;10,13,1,2,4;11,13,2,1,2;13,13,1,1,4;14,13,1,1,3;4,14,1,1,3;5,14,1,1,4;6,14,1,1,3;8,14,2,1,3;11,14,1,1,3;12,14,1,1,4;13,14,1,1,3;5,15,1,1,2;6,15,6,1,4;12,15,1,1,2;7,16,4,1,1",
map="4,2,1,1,1;5,2,1,1,2;6,2,1,1,4;7,2,1,1,3;8,2,1,1,2;13,2,1,1,1;14,2,1,1,2;15,2,1,1,4;16,2,1,12,2;2,3,1,1,2;3,3,1,2,3;4,3,6,1,4;10,3,2,1,2;12,3,1,2,3;13,3,3,1,4;1,4,1,12,2;2,4,1,10,4;4,4,1,1,2;6,4,1,9,3;7,4,2,1,1;9,4,1,1,2;10,4,2,1,4;13,4,1,1,2;15,4,1,10,4;7,5,1,8,1;10,5,1,8,1;11,5,1,9,3;4,13,1,1,2;5,13,1,2,3;6,13,2,1,4;8,13,1,1,2;9,13,2,1,1;13,13,1,1,2;14,13,1,2,3;2,14,3,1,4;6,14,2,1,2;8,14,6,1,4;15,14,1,1,2;2,15,1,1,4;3,15,1,1,2;4,15,1,1,1;9,15,1,1,2;10,15,1,1,3;11,15,1,1,4;12,15,1,1,2;13,15,1,1,1",
eye="8,3,2,1,1;5,4,1,1,2;6,4,1,2,3;7,4,4,1,4;11,4,1,2,3;12,4,1,1,2;3,5,1,1,1;4,5,2,1,4;7,5,1,1,2;8,5,2,1,1;10,5,1,1,2;12,5,2,1,4;14,5,1,1,1;3,6,2,1,4;8,6,2,1,2;13,6,2,1,4;2,7,1,1,3;3,7,1,1,4;4,7,1,1,1;7,7,4,4,4;13,7,1,1,1;14,7,1,1,4;15,7,1,1,3;1,8,1,2,3;2,8,1,2,4;3,8,1,2,1;6,8,1,2,2;11,8,1,2,2;14,8,1,2,1;15,8,1,2,4;16,8,1,2,3;2,10,1,1,3;3,10,1,1,4;4,10,1,1,1;13,10,1,1,1;14,10,1,1,4;15,10,1,1,3;3,11,2,1,4;8,11,2,1,2;13,11,2,1,4;3,12,1,1,1;4,12,2,1,4;6,12,1,2,3;7,12,1,1,2;8,12,2,1,1;10,12,1,1,2;11,12,1,2,3;12,12,2,1,4;14,12,1,1,1;5,13,1,1,2;7,13,4,1,4;12,13,1,1,2;8,14,2,1,1",
rocket="8,1,2,1,1;8,2,2,2,4;7,3,1,1,2;10,3,1,1,2;7,4,1,2,4;8,4,2,1,2;10,4,1,2,4;6,5,1,1,2;11,5,1,1,2;5,6,1,1,1;6,6,1,3,4;7,6,4,1,2;11,6,1,3,4;12,6,1,1,1;5,7,1,2,2;7,7,1,1,1;8,7,2,1,4;10,7,1,1,1;12,7,1,2,2;8,8,2,1,3;5,9,2,2,4;11,9,2,2,4;4,10,1,1,3;13,10,1,1,3;3,11,1,1,2;4,11,1,1,4;5,11,1,1,3;6,11,6,1,4;12,11,1,1,3;13,11,1,1,4;14,11,1,1,2;2,12,1,3,1;3,12,4,1,4;7,12,4,1,2;11,12,4,1,4;15,12,1,3,1;3,13,2,1,4;5,13,1,1,3;8,13,2,3,3;12,13,1,1,3;13,13,2,1,4;3,14,1,1,4;4,14,1,1,2;13,14,1,1,2;14,14,1,1,4;8,16,2,1,1",
hook="10,1,1,1,1;8,2,1,1,1;9,2,3,1,4;8,3,1,1,3;9,3,1,1,2;11,3,1,1,3;12,3,1,2,2;8,4,1,1,2;9,4,1,2,3;10,4,1,1,1;11,4,1,1,4;10,5,1,8,4;11,5,1,1,2;9,6,1,7,2;3,9,1,2,3;4,9,1,1,4;5,9,1,1,2;4,10,2,1,4;6,10,1,1,2;3,11,2,1,3;5,11,1,1,2;6,11,1,1,1;3,12,1,1,2;4,12,1,2,4;3,13,1,1,1;5,13,1,1,2;8,13,1,1,1;9,13,1,1,4;10,13,1,1,2;4,14,1,1,2;5,14,4,1,4;9,14,1,1,3;5,15,1,1,1;6,15,3,1,2",
sail="8,1,2,1,1;8,2,2,1,3;8,3,1,8,3;9,3,1,2,4;10,4,1,1,3;9,5,2,1,4;11,5,1,1,1;9,6,3,2,4;12,7,1,1,3;9,8,4,1,4;13,8,1,1,1;9,9,5,1,4;9,10,1,1,4;10,10,4,1,3;14,10,1,1,2;2,11,6,1,1;8,11,2,1,3;10,11,6,1,1;2,12,14,1,4;2,13,1,1,2;3,13,1,1,4;4,13,1,1,3;5,13,8,1,1;13,13,1,1,3;14,13,1,1,4;15,13,1,1,2;3,14,1,1,2;4,14,1,1,4;5,14,8,1,2;13,14,1,1,4;14,14,1,1,2;4,15,1,1,3;5,15,8,1,4;13,15,1,1,3",
fruit="11,1,1,1,2;12,1,1,1,1;9,2,1,1,3;10,2,2,1,4;12,2,1,1,3;8,3,1,2,2;9,3,1,3,4;10,3,1,1,2;11,3,1,1,1;6,5,2,1,1;8,5,1,1,3;10,5,2,1,1;4,6,1,1,2;5,6,8,1,4;13,6,1,1,2;3,7,1,1,3;4,7,1,1,4;5,7,1,1,2;6,7,1,1,1;7,7,4,1,4;11,7,1,1,1;12,7,1,1,2;13,7,1,1,4;14,7,1,1,3;2,8,1,1,2;3,8,1,2,4;4,8,1,1,2;6,8,1,1,2;7,8,1,1,4;8,8,2,1,2;10,8,1,1,4;11,8,1,1,2;13,8,1,1,2;14,8,1,2,4;15,8,1,1,2;2,9,1,1,3;6,9,2,1,3;10,9,2,1,3;15,9,1,1,3;2,10,1,1,4;3,10,1,1,3;6,10,1,1,4;7,10,1,1,2;10,10,1,1,2;11,10,1,1,4;14,10,1,1,3;15,10,1,1,4;2,11,2,1,3;6,11,2,1,3;10,11,2,1,3;14,11,2,1,3;2,12,1,1,2;3,12,1,1,4;4,12,1,1,1;6,12,1,1,2;7,12,1,1,4;8,12,2,1,1;10,12,1,1,4;11,12,1,1,2;13,12,1,1,1;14,12,1,1,4;15,12,1,1,2;3,13,2,1,4;5,13,1,1,2;7,13,4,1,4;12,13,1,1,2;13,13,2,1,4;3,14,1,1,1;4,14,1,1,3;5,14,8,1,4;13,14,1,1,3;14,14,1,1,1;5,15,1,1,1;6,15,2,1,2;8,15,2,1,1;10,15,2,1,2;12,15,1,1,1",
meat="10,1,2,1,1;8,2,1,1,2;9,2,4,1,4;13,2,1,1,2;7,3,1,1,3;8,3,1,1,4;9,3,1,1,2;10,3,2,1,1;12,3,1,1,2;13,3,1,1,4;14,3,1,1,3;6,4,1,1,2;7,4,1,1,4;8,4,1,1,1;13,4,1,1,2;14,4,1,1,4;15,4,1,1,2;6,5,1,4,4;7,5,1,1,2;14,5,1,1,2;15,5,1,4,4;5,6,1,2,1;7,6,1,2,1;14,6,1,2,1;16,6,1,2,1;7,8,1,1,2;14,8,1,1,2;6,9,1,1,2;7,9,1,1,4;8,9,1,1,3;13,9,1,1,1;14,9,1,1,4;15,9,1,1,2;5,10,1,1,1;6,10,3,1,4;9,10,1,1,2;10,10,2,1,1;12,10,1,1,2;13,10,1,1,4;14,10,1,1,3;2,11,1,1,2;3,11,1,1,3;4,11,1,1,2;5,11,3,1,4;8,11,1,1,2;9,11,4,1,4;13,11,1,1,2;2,12,5,1,4;7,12,1,1,1;10,12,2,1,1;2,13,4,1,4;6,13,1,1,2;3,14,1,1,2;4,14,2,2,4;6,14,1,1,3;6,15,1,1,2",
target="8,0,2,1,1;8,1,2,2,3;6,3,1,1,2;7,3,4,1,4;11,3,1,1,2;4,4,1,1,1;5,4,2,1,4;7,4,1,1,2;8,4,2,1,4;10,4,1,1,2;11,4,2,1,4;13,4,1,1,1;4,5,1,2,4;5,5,1,1,3;8,5,2,1,2;12,5,1,1,3;13,5,1,2,4;3,6,1,1,2;14,6,1,1,2;3,7,1,1,4;4,7,1,1,2;8,7,2,1,2;13,7,1,1,2;14,7,1,1,4;0,8,1,2,1;1,8,2,2,3;3,8,2,2,4;5,8,1,2,2;7,8,1,2,2;8,8,2,2,4;10,8,1,2,2;12,8,1,2,2;13,8,2,2,4;15,8,2,2,3;17,8,1,2,1;3,10,1,1,4;4,10,1,1,2;8,10,2,1,2;13,10,1,1,2;14,10,1,1,4;3,11,1,1,2;4,11,1,2,4;13,11,1,2,4;14,11,1,1,2;5,12,1,1,3;8,12,2,1,2;12,12,1,1,3;4,13,1,1,1;5,13,2,1,4;7,13,1,1,2;8,13,2,1,4;10,13,1,1,2;11,13,2,1,4;13,13,1,1,1;6,14,1,1,2;7,14,4,1,4;11,14,1,1,2;8,15,2,2,3;8,17,2,1,1",
bow="8,1,1,1,2;9,1,1,1,1;8,2,2,1,4;10,2,1,1,3;8,3,1,5,3;9,3,1,1,2;10,3,2,1,4;12,3,1,1,1;9,4,2,1,1;11,4,1,1,4;12,4,1,1,3;9,5,1,3,1;11,5,1,1,1;12,5,1,1,4;13,5,1,1,2;12,6,1,1,3;13,6,1,1,4;12,7,1,1,2;13,7,2,1,4;15,7,1,1,1;2,8,6,2,3;8,8,1,2,4;9,8,4,2,3;13,8,3,2,4;16,8,1,2,1;8,10,1,5,3;9,10,1,3,1;12,10,1,1,2;13,10,2,1,4;15,10,1,1,1;12,11,1,1,3;13,11,1,1,4;11,12,1,1,1;12,12,1,1,4;13,12,1,1,2;9,13,2,1,1;11,13,1,1,4;12,13,1,1,3;9,14,1,1,2;10,14,2,1,4;12,14,1,1,1;8,15,2,1,4;10,15,1,1,3;8,16,1,1,2;9,16,1,1,1",
egg="8,1,2,1,1;7,2,1,1,2;8,2,2,1,4;10,2,1,1,2;5,3,1,1,1;6,3,2,1,4;8,3,2,1,2;10,3,2,1,4;12,3,1,1,1;5,4,2,1,4;7,4,1,1,1;10,4,1,1,1;11,4,2,1,4;4,5,1,1,2;5,5,1,1,4;6,5,1,1,1;11,5,1,1,1;12,5,1,1,4;13,5,1,1,2;4,6,1,2,4;5,6,1,1,3;12,6,1,1,3;13,6,1,2,4;3,7,1,1,2;5,7,1,1,1;12,7,1,1,1;14,7,1,1,2;3,8,2,1,4;6,8,2,1,1;10,8,2,1,1;13,8,2,1,4;3,9,1,1,4;4,9,2,1,2;6,9,2,1,4;8,9,2,1,2;10,9,2,1,4;12,9,2,1,2;14,9,1,1,4;3,10,1,1,3;4,10,1,3,4;5,10,1,1,3;6,10,2,1,1;8,10,2,1,4;10,10,2,1,1;12,10,1,1,3;13,10,1,3,4;14,10,1,1,3;3,11,1,2,2;14,11,1,2,2;5,12,1,1,1;12,12,1,1,1;4,13,2,1,4;6,13,1,1,2;11,13,1,1,2;12,13,2,1,4;5,14,1,1,2;6,14,2,1,4;8,14,2,1,2;10,14,2,1,4;12,14,1,1,2;7,15,1,1,3;8,15,2,1,4;10,15,1,1,3;8,16,2,1,1",
mask="4,4,2,1,1;6,4,2,1,2;8,4,2,2,3;10,4,2,1,2;12,4,2,1,1;1,5,1,1,1;2,5,6,1,4;10,5,6,1,4;16,5,1,1,1;1,6,1,1,2;2,6,1,4,4;3,6,1,1,2;4,6,2,1,1;12,6,2,1,1;14,6,1,1,2;15,6,1,4,4;16,6,1,1,2;1,7,1,1,1;3,7,1,1,1;5,7,2,1,2;11,7,2,1,2;14,7,1,1,1;16,7,1,1,1;3,8,2,1,2;5,8,2,1,4;11,8,2,1,4;13,8,2,1,2;3,9,1,1,3;5,9,1,1,3;6,9,1,1,2;8,9,2,1,1;11,9,1,1,2;12,9,1,1,3;14,9,1,1,3;2,10,1,1,3;3,10,1,1,4;4,10,1,1,1;7,10,1,1,2;8,10,2,1,4;10,10,1,1,2;13,10,1,1,1;14,10,1,1,4;15,10,1,1,3;2,11,1,1,1;3,11,2,1,4;5,11,1,1,3;6,11,1,1,2;7,11,1,1,4;8,11,2,1,3;10,11,1,1,4;11,11,1,1,2;12,11,1,1,3;13,11,2,1,4;15,11,1,1,1;4,12,1,1,2;5,12,2,1,4;7,12,1,1,2;10,12,1,1,2;11,12,2,1,4;13,12,1,1,2;6,13,1,1,1;11,13,1,1,1",
paw="5,3,1,1,1;6,3,2,3,4;8,3,2,1,1;10,3,2,3,4;12,3,1,1,1;5,4,1,1,3;8,4,2,1,3;12,4,1,1,3;5,5,1,1,1;8,5,2,1,1;12,5,1,1,1;3,6,2,1,2;13,6,2,1,2;2,7,1,2,2;3,7,2,2,4;5,7,1,1,2;12,7,1,1,2;13,7,2,2,4;15,7,1,2,2;5,8,1,1,3;12,8,1,1,3;3,9,2,1,3;5,9,1,1,1;7,9,1,1,1;8,9,2,1,4;10,9,1,1,1;12,9,1,1,1;13,9,2,1,3;6,10,1,1,1;7,10,4,1,4;11,10,1,1,1;5,11,1,1,2;6,11,6,1,4;12,11,1,1,2;5,12,8,1,4;5,13,1,2,3;6,13,6,1,4;12,13,1,2,3;6,14,2,1,4;8,14,2,1,3;10,14,2,1,4;7,15,1,1,1;10,15,1,1,1",
wizard="8,1,2,1,2;8,2,2,2,4;7,3,1,1,2;10,3,1,1,2;7,4,1,3,4;8,4,2,1,3;10,4,1,3,4;6,5,1,1,1;8,5,2,1,2;11,5,1,1,1;6,6,1,1,3;8,6,2,1,1;11,6,1,1,3;6,7,1,2,4;7,7,1,1,3;8,7,2,1,4;10,7,1,1,3;11,7,1,2,4;5,8,1,1,2;8,8,2,1,2;12,8,1,1,2;5,9,1,1,4;6,9,1,1,3;11,9,1,1,3;12,9,1,1,4;2,10,2,1,1;4,10,1,1,2;5,10,8,1,4;13,10,1,1,2;14,10,2,1,1;1,11,1,1,2;2,11,14,1,4;16,11,1,1,2;1,12,1,1,1;2,12,3,1,2;5,12,1,1,3;6,12,6,1,2;12,12,1,1,3;13,12,3,1,2;16,12,1,1,1;5,13,1,1,4;6,13,1,1,2;11,13,1,1,2;12,13,1,1,4;5,14,1,1,3;6,14,1,1,4;7,14,1,1,2;10,14,1,1,2;11,14,1,1,4;12,14,1,1,3;6,15,1,1,3;7,15,4,1,4;11,15,1,1,3;7,16,1,1,1;8,16,2,1,2;10,16,1,1,1",
bolt="9,2,1,1,2;10,2,1,1,1;8,3,1,1,1;9,3,1,1,4;8,4,2,2,4;7,5,1,1,3;6,6,1,1,2;7,6,2,1,4;9,6,1,1,3;5,7,1,1,1;6,7,4,1,4;10,7,4,1,3;5,8,8,1,4;13,8,1,1,2;4,9,1,1,3;5,9,7,1,4;12,9,1,1,2;4,10,4,1,1;8,10,3,1,4;11,10,1,1,3;8,11,2,2,4;10,11,1,1,3;7,12,1,2,2;10,12,1,1,1;8,13,1,1,4;9,13,1,1,1;7,14,1,2,3;8,14,1,1,2",
orb="7,1,4,1,1;5,2,1,1,1;6,2,6,1,4;12,2,1,1,1;4,3,1,1,2;5,3,2,1,4;7,3,1,2,2;8,3,2,1,1;10,3,1,1,2;11,3,2,1,4;13,3,1,1,2;3,4,1,1,1;4,4,1,1,4;5,4,1,1,2;8,4,1,2,3;12,4,1,1,2;13,4,1,1,4;14,4,1,1,1;3,5,2,1,4;6,5,2,1,4;13,5,2,1,4;2,6,1,1,1;3,6,1,5,4;4,6,2,1,2;6,6,1,1,4;7,6,1,1,1;13,6,1,1,2;14,6,1,5,4;15,6,1,1,1;2,7,1,2,2;5,7,1,1,4;6,7,1,1,2;15,7,1,2,2;5,8,1,1,1;2,9,1,1,1;4,9,1,1,1;13,9,1,1,1;15,9,1,1,1;4,10,1,1,3;13,10,1,1,3;3,11,1,1,2;4,11,1,1,4;5,11,1,1,2;12,11,1,1,2;13,11,1,1,4;14,11,1,1,2;4,12,1,1,2;5,12,1,1,4;6,12,1,1,3;7,12,1,1,1;10,12,1,1,1;11,12,1,1,3;12,12,1,1,4;13,12,1,1,2;5,13,1,1,2;6,13,6,1,4;12,13,1,1,2;5,14,2,1,2;7,14,4,1,4;11,14,2,1,2;4,15,1,1,2;5,15,8,1,4;13,15,1,1,2;5,16,8,1,2",
gem="4,2,1,1,1;5,2,8,1,2;13,2,1,1,1;4,3,1,1,3;5,3,8,1,4;13,3,1,1,3;3,4,1,1,3;4,4,1,1,4;5,4,1,1,3;6,4,1,1,2;11,4,1,1,2;12,4,1,1,3;13,4,1,1,4;14,4,1,1,3;2,5,1,1,3;3,5,1,1,4;4,5,1,1,2;6,5,1,1,4;11,5,1,1,4;13,5,1,1,2;14,5,1,1,4;15,5,1,1,3;1,6,1,1,2;2,6,1,1,4;3,6,1,1,2;4,6,2,1,1;6,6,1,1,3;7,6,1,1,2;8,6,2,1,1;10,6,1,1,2;11,6,1,1,3;12,6,2,1,1;14,6,1,1,2;15,6,1,1,4;16,6,1,1,2;1,7,2,1,4;3,7,4,1,3;7,7,1,2,4;8,7,2,1,3;10,7,1,2,4;11,7,4,1,3;15,7,2,1,4;1,8,1,1,1;2,8,1,1,4;3,8,1,1,3;14,8,1,1,3;15,8,1,1,4;16,8,1,1,1;2,9,1,1,1;3,9,1,1,4;4,9,1,1,3;7,9,1,1,3;8,9,2,1,1;10,9,1,1,3;13,9,1,1,3;14,9,1,1,4;15,9,1,1,1;3,10,1,1,2;4,10,1,1,4;5,10,1,1,2;7,10,4,1,2;12,10,1,1,2;13,10,1,1,4;14,10,1,1,2;4,11,1,1,2;5,11,1,1,4;6,11,2,1,2;8,11,2,1,3;10,11,2,1,2;12,11,1,1,4;13,11,1,1,2;5,12,1,1,3;6,12,1,1,4;7,12,1,1,2;8,12,2,1,4;10,12,1,1,2;11,12,1,1,4;12,12,1,1,3;6,13,1,1,3;7,13,4,2,4;11,13,1,1,3;7,15,1,1,1;8,15,2,1,4;10,15,1,1,1;8,16,2,1,1",
up="8,2,2,1,2;7,3,1,1,3;8,3,2,1,4;10,3,1,1,3;6,4,1,1,3;7,4,4,1,4;11,4,1,1,3;5,5,1,1,3;6,5,2,1,4;8,5,2,1,1;10,5,2,1,4;12,5,1,1,3;4,6,1,1,3;5,6,2,1,4;7,6,1,1,1;10,6,1,1,1;11,6,2,1,4;13,6,1,1,3;3,7,1,1,3;4,7,2,1,4;6,7,1,1,1;8,7,2,1,1;11,7,1,1,1;12,7,2,1,4;14,7,1,1,3;2,8,1,1,1;3,8,2,1,4;5,8,1,1,1;7,8,1,1,2;8,8,2,1,4;10,8,1,1,2;12,8,1,1,1;13,8,2,1,4;15,8,1,1,1;3,9,1,1,2;4,9,1,1,1;6,9,1,1,2;7,9,4,1,4;11,9,1,1,2;13,9,1,1,1;14,9,1,1,2;5,10,1,1,2;6,10,2,1,4;8,10,2,1,2;10,10,2,1,4;12,10,1,1,2;4,11,1,1,2;5,11,2,1,4;7,11,1,1,2;10,11,1,1,2;11,11,2,1,4;13,11,1,1,2;3,12,1,1,2;4,12,2,1,4;6,12,1,1,2;11,12,1,1,2;12,12,2,1,4;14,12,1,1,2;2,13,1,1,1;3,13,2,1,4;5,13,1,1,2;12,13,1,1,2;13,13,2,1,4;15,13,1,1,1;3,14,1,1,4;4,14,1,1,2;13,14,1,1,2;14,14,1,1,4",
hammer="9,2,1,1,3;10,2,1,1,2;7,3,1,1,1;8,3,3,1,4;11,3,1,1,2;6,4,1,2,1;7,4,5,1,4;12,4,1,1,2;7,5,6,1,4;13,5,1,1,2;7,6,1,1,1;8,6,6,1,4;14,6,1,1,2;7,7,1,1,3;8,7,7,1,4;15,7,1,1,2;6,8,1,1,2;7,8,2,1,4;9,8,1,1,1;10,8,5,1,4;15,8,1,1,3;5,9,1,1,1;6,9,2,1,4;8,9,1,1,2;10,9,1,1,1;11,9,4,1,4;5,10,2,2,4;7,10,1,1,3;11,10,1,1,1;12,10,2,1,4;14,10,1,1,1;4,11,1,1,3;12,11,2,1,1;3,12,1,1,2;4,12,2,1,4;6,12,1,1,1;2,13,1,1,1;3,13,2,1,4;5,13,1,1,2;2,14,2,1,4;4,14,1,1,3;2,15,1,1,2;3,15,1,1,4",
sword="13,2,1,1,1;14,2,1,1,4;15,2,1,1,2;12,3,1,1,1;13,3,3,1,4;11,4,1,1,1;12,4,3,1,4;15,4,1,1,1;10,5,1,1,1;11,5,3,1,4;14,5,1,1,1;9,6,1,1,1;10,6,3,1,4;13,6,1,1,1;8,7,1,1,1;9,7,3,1,4;12,7,1,1,1;7,8,1,1,1;8,8,3,1,4;11,8,1,1,1;3,9,1,1,3;4,9,1,1,4;5,9,2,1,1;7,9,3,1,4;10,9,1,1,1;4,10,1,1,3;5,10,4,1,4;9,10,1,1,1;5,11,3,2,4;8,11,1,2,1;4,12,1,1,3;3,13,1,1,3;4,13,1,1,4;5,13,1,1,3;7,13,1,1,3;8,13,1,1,4;2,14,1,1,3;3,14,1,1,4;4,14,1,1,3;8,14,1,1,3;1,15,1,1,1;2,15,1,1,4;3,15,1,1,3;2,16,1,1,1",
swords="2,2,1,1,1;3,2,1,1,2;14,2,1,1,2;15,2,1,1,1;2,3,1,1,2;3,3,1,1,4;4,3,1,1,2;13,3,1,1,2;14,3,1,1,4;15,3,1,1,2;3,4,1,1,2;4,4,1,1,4;5,4,1,1,2;12,4,1,1,2;13,4,1,1,4;14,4,1,1,2;4,5,1,1,2;5,5,1,1,4;6,5,1,1,2;11,5,1,1,2;12,5,1,1,4;13,5,1,1,2;5,6,1,1,2;6,6,1,1,4;7,6,1,1,2;10,6,1,1,2;11,6,1,1,4;12,6,1,1,2;6,7,1,1,2;7,7,1,1,4;8,7,2,1,2;10,7,1,1,4;11,7,1,1,2;7,8,1,2,2;8,8,2,2,4;10,8,1,2,2;2,10,2,1,1;6,10,1,1,2;7,10,1,1,4;8,10,2,1,2;10,10,1,1,4;11,10,1,1,2;14,10,2,1,1;2,11,1,1,2;3,11,1,1,4;4,11,2,1,2;6,11,1,1,4;7,11,1,1,2;10,11,1,1,2;11,11,1,1,4;12,11,2,1,2;14,11,1,1,4;15,11,1,1,2;3,12,1,2,2;4,12,2,2,4;6,12,1,2,2;11,12,1,2,2;12,12,2,2,4;14,12,1,2,2;2,13,1,1,1;15,13,1,1,1;2,14,2,1,4;4,14,2,1,2;6,14,1,1,4;7,14,1,2,1;10,14,1,2,1;11,14,1,1,4;12,14,2,1,2;14,14,2,1,4;2,15,1,1,3;3,15,1,1,4;4,15,1,1,1;6,15,1,1,2;11,15,1,1,2;13,15,1,1,1;14,15,1,1,4;15,15,1,1,3",
bag="7,2,1,1,1;8,2,2,1,2;10,2,1,1,1;6,3,1,1,2;7,3,4,1,4;11,3,1,1,2;5,4,1,1,2;6,4,1,1,4;7,4,1,1,2;10,4,1,1,2;11,4,1,1,4;12,4,1,1,2;3,5,2,1,2;5,5,2,1,4;7,5,4,1,2;11,5,2,1,4;13,5,2,1,2;2,6,1,2,1;3,6,12,1,4;15,6,1,2,1;3,7,1,4,4;4,7,1,2,1;13,7,1,2,1;14,7,1,4,4;2,8,1,3,2;15,8,1,3,2;6,9,6,1,3;6,10,1,1,2;7,10,4,1,3;11,10,1,1,2;2,11,2,2,3;14,11,2,2,3;2,13,1,2,4;3,13,1,2,3;14,13,1,2,3;15,13,1,2,4;4,14,10,1,2;2,15,14,1,4",
cube="8,1,2,1,2;6,2,1,1,1;7,2,1,1,3;8,2,2,1,4;10,2,1,1,3;11,2,1,1,1;4,3,1,1,1;5,3,1,1,3;6,3,2,1,4;8,3,2,1,2;10,3,2,1,4;12,3,1,1,3;13,3,1,1,1;2,4,1,1,1;3,4,1,1,3;4,4,2,1,4;6,4,1,1,2;11,4,1,1,2;12,4,2,1,4;14,4,1,1,3;15,4,1,1,1;2,5,2,1,4;4,5,1,1,2;13,5,1,1,2;14,5,2,1,4;2,6,3,1,4;5,6,1,1,2;12,6,1,1,2;13,6,3,1,4;2,7,1,5,4;3,7,1,5,2;4,7,1,1,1;5,7,1,1,3;6,7,1,1,4;7,7,1,1,2;10,7,1,1,2;11,7,1,1,4;12,7,1,1,3;13,7,1,1,1;14,7,1,5,2;15,7,1,5,4;6,8,1,1,1;7,8,1,1,3;8,8,2,1,4;10,8,1,1,3;11,8,1,1,1;8,9,2,5,2;2,12,2,1,4;4,12,1,1,2;13,12,1,1,2;14,12,2,1,4;2,13,1,1,1;3,13,1,1,3;4,13,2,1,4;6,13,1,1,2;11,13,1,1,2;12,13,2,1,4;14,13,1,1,3;15,13,1,1,1;4,14,1,1,1;5,14,1,1,3;6,14,2,1,4;8,14,2,1,3;10,14,2,1,4;12,14,1,1,3;13,14,1,1,1;6,15,1,1,1;7,15,1,1,3;8,15,2,1,4;10,15,1,1,3;11,15,1,1,1;8,16,2,1,2",
run="11,1,1,1,1;10,2,3,2,4;9,3,1,1,1;13,3,1,1,1;10,4,1,1,3;11,4,1,1,4;12,4,1,1,3;7,5,4,1,2;11,5,1,1,1;6,6,1,1,3;7,6,4,1,4;11,6,1,1,2;5,7,2,1,4;7,7,2,1,1;9,7,3,1,4;4,8,1,1,1;5,8,1,1,3;6,8,1,1,1;8,8,1,2,4;9,8,1,1,3;11,8,2,1,4;13,8,2,1,3;15,8,1,2,1;7,9,1,1,3;9,9,1,1,1;11,9,1,1,2;12,9,3,1,3;6,10,1,1,1;7,10,2,1,4;9,10,1,1,2;6,11,2,1,4;8,11,1,1,3;9,11,2,1,4;11,11,1,1,1;5,12,1,1,2;6,12,1,1,4;7,12,1,1,1;9,12,1,2,1;10,12,1,3,4;11,12,1,1,2;2,13,1,2,3;3,13,3,1,4;6,13,1,1,3;11,13,1,1,1;3,14,2,1,2;5,14,1,1,1;9,14,1,1,2;9,15,2,1,3;9,16,1,1,3;10,16,1,1,2",
person="8,1,2,1,1;6,2,1,1,1;7,2,4,1,4;11,2,1,1,1;5,3,1,1,1;6,3,1,2,4;7,3,1,1,3;8,3,2,1,1;10,3,1,1,3;11,3,1,2,4;12,3,1,1,1;5,4,1,1,3;12,4,1,1,3;5,5,2,1,3;11,5,2,1,3;5,6,1,1,3;6,6,1,2,4;11,6,1,2,4;12,6,1,1,3;5,7,1,1,1;7,7,1,1,3;8,7,2,1,1;10,7,1,1,3;12,7,1,1,1;6,8,1,1,2;7,8,4,1,4;11,8,1,1,2;7,9,1,1,2;8,9,2,1,3;10,9,1,1,2;5,10,1,1,2;6,10,6,1,4;12,10,1,1,2;4,11,1,1,2;5,11,1,1,4;6,11,1,1,3;7,11,1,1,2;8,11,2,1,1;10,11,1,1,2;11,11,1,1,3;12,11,1,1,4;13,11,1,1,2;3,12,1,1,2;4,12,1,1,4;5,12,1,1,2;12,12,1,1,2;13,12,1,1,4;14,12,1,1,2;3,13,1,2,4;4,13,1,1,3;13,13,1,1,3;14,13,1,2,4;2,14,1,1,2;4,14,1,1,1;13,14,1,1,1;15,14,1,1,2;3,15,1,1,2;14,15,1,1,2",
shirt="5,2,1,1,3;6,2,1,1,4;7,2,1,1,1;10,2,1,1,1;11,2,1,1,4;12,2,1,1,3;3,3,1,1,2;4,3,3,1,4;7,3,1,1,3;8,3,2,1,1;10,3,1,1,3;11,3,3,1,4;14,3,1,1,2;1,4,1,1,1;2,4,2,1,4;4,4,1,1,3;6,4,1,1,1;7,4,4,1,4;11,4,1,1,1;13,4,1,1,3;14,4,2,1,4;16,4,1,1,1;1,5,2,1,4;3,5,1,2,1;7,5,4,1,1;14,5,1,2,1;15,5,2,1,4;1,6,1,1,2;2,6,1,2,4;15,6,1,2,4;16,6,1,1,2;3,7,1,1,3;4,7,1,1,1;5,7,1,1,2;12,7,1,1,2;13,7,1,1,1;14,7,1,1,3;2,8,1,1,2;3,8,3,1,4;6,8,1,6,1;11,8,1,6,1;12,8,3,1,4;15,8,1,1,2;3,9,1,1,3;4,9,1,1,2;5,9,1,6,4;12,9,1,6,4;13,9,1,1,2;14,9,1,1,3;4,10,1,6,1;13,10,1,6,1;6,14,6,1,2;5,15,8,1,4",
party="8,3,2,1,2;8,4,2,3,4;7,5,1,1,1;10,5,1,1,1;7,6,1,1,3;10,6,1,1,3;2,7,1,1,1;3,7,1,1,3;4,7,10,2,4;14,7,1,1,3;15,7,1,1,1;3,8,1,1,2;14,8,1,1,2;4,9,1,1,1;5,9,8,1,4;13,9,1,1,1;6,10,6,3,4;5,11,1,1,1;12,11,1,1,1;5,12,1,1,2;12,12,1,1,2;5,13,1,2,3;6,13,1,1,4;7,13,1,1,2;10,13,1,1,2;11,13,1,1,4;12,13,1,2,3;6,14,1,1,1;11,14,1,1,1",
robot="8,1,2,1,2;7,2,1,1,1;8,2,2,2,4;10,2,1,1,1;8,4,2,1,3;2,5,1,1,1;3,5,5,1,2;8,5,2,1,4;10,5,5,1,2;15,5,1,1,1;2,6,1,9,2;3,6,12,1,4;15,6,1,9,2;3,7,1,7,4;14,7,1,7,4;5,8,1,1,1;6,8,1,1,2;7,8,1,1,1;10,8,1,1,1;11,8,1,1,2;12,8,1,1,1;5,9,1,1,3;6,9,1,2,4;7,9,1,1,3;10,9,1,1,3;11,9,1,2,4;12,9,1,1,3;5,10,1,1,2;7,10,1,1,2;10,10,1,1,2;12,10,1,1,2;6,12,1,1,3;7,12,4,1,4;11,12,1,1,3;3,14,12,1,4;2,15,1,1,1;3,15,12,1,2;15,15,1,1,1",
toolbox="6,2,6,1,1;5,3,1,3,2;6,3,6,1,4;12,3,1,3,2;6,4,1,2,4;7,4,4,1,1;11,4,1,2,4;1,6,1,9,2;2,6,14,1,4;16,6,1,9,2;2,7,1,3,4;3,7,12,1,2;15,7,1,3,4;8,8,2,1,3;3,9,5,1,1;8,9,2,1,4;10,9,5,1,1;2,10,14,1,4;2,11,1,3,4;8,11,2,1,4;15,11,1,3,4;8,12,2,1,1;2,14,14,1,4;1,15,1,1,1;2,15,14,1,2;16,15,1,1,1",
server="2,2,14,1,2;2,3,14,1,4;2,4,1,3,4;3,4,1,3,2;5,4,2,1,2;14,4,1,3,2;15,4,1,3,4;4,5,1,1,1;5,5,2,1,4;5,6,1,1,2;6,6,1,1,1;2,7,14,1,4;2,8,14,2,2;2,10,14,1,4;2,11,1,3,4;3,11,1,3,2;5,11,1,1,2;6,11,1,1,1;14,11,1,3,2;15,11,1,3,4;4,12,1,1,1;5,12,2,1,4;5,13,2,1,2;2,14,14,1,4;2,15,14,1,2",
gamepad="4,4,1,1,2;5,4,8,2,3;13,4,1,1,2;3,5,1,1,3;4,5,1,1,4;13,5,1,1,4;14,5,1,1,3;1,6,1,1,1;2,6,2,1,4;4,6,1,2,2;5,6,1,1,3;6,6,1,1,2;13,6,1,1,2;14,6,2,1,4;16,6,1,1,1;1,7,1,1,2;2,7,1,1,4;3,7,1,1,1;5,7,1,1,4;6,7,1,1,3;7,7,1,1,2;11,7,1,1,3;12,7,1,1,4;14,7,1,1,1;15,7,1,1,4;16,7,1,1,2;1,8,2,1,3;3,8,1,1,2;4,8,4,1,4;11,8,2,1,4;13,8,1,1,2;15,8,2,1,3;1,9,1,4,4;2,9,1,1,3;5,9,1,1,4;6,9,1,1,2;11,9,1,1,1;12,9,1,1,2;15,9,1,1,3;16,9,1,4,4;2,10,1,3,2;5,10,1,1,2;6,10,1,1,3;7,10,5,1,2;15,10,1,3,2;0,11,1,3,1;5,11,1,1,3;6,11,6,1,4;12,11,1,1,3;17,11,1,3,1;4,12,1,1,3;5,12,1,1,4;6,12,1,1,2;11,12,1,1,2;12,12,1,1,4;13,12,1,1,3;1,13,4,1,4;5,13,1,1,1;12,13,1,1,1;13,13,4,1,4;2,14,1,1,2;3,14,1,1,3;4,14,1,1,1;13,14,1,1,1;14,14,1,1,3;15,14,1,1,2",
info="7,1,4,1,1;5,2,1,1,2;6,2,6,1,4;12,2,1,1,2;4,3,1,1,3;5,3,1,1,4;6,3,1,1,3;7,3,1,1,2;8,3,2,2,1;10,3,1,1,2;11,3,1,1,3;12,3,1,1,4;13,3,1,1,3;3,4,1,1,3;4,4,1,1,4;5,4,1,1,2;12,4,1,1,2;13,4,1,1,4;14,4,1,1,3;2,5,1,1,2;3,5,1,1,4;4,5,1,1,2;8,5,2,1,4;13,5,1,1,2;14,5,1,1,4;15,5,1,1,2;2,6,1,6,4;3,6,1,1,3;8,6,2,1,3;14,6,1,1,3;15,6,1,6,4;1,7,1,4,1;3,7,1,1,2;14,7,1,1,2;16,7,1,4,1;3,8,1,2,1;8,8,2,5,4;14,8,1,2,1;3,10,1,1,2;14,10,1,1,2;3,11,1,1,3;14,11,1,1,3;2,12,1,1,2;3,12,1,1,4;4,12,1,1,2;13,12,1,1,2;14,12,1,1,4;15,12,1,1,2;3,13,1,1,3;4,13,1,1,4;5,13,1,1,2;8,13,2,2,1;12,13,1,1,2;13,13,1,1,4;14,13,1,1,3;4,14,1,1,3;5,14,1,1,4;6,14,1,1,3;7,14,1,1,2;10,14,1,1,2;11,14,1,1,3;12,14,1,1,4;13,14,1,1,3;5,15,1,1,2;6,15,6,1,4;12,15,1,1,2;7,16,4,1,1",
grid="3,2,5,1,1;10,2,5,1,1;2,3,1,5,1;3,3,5,5,4;10,3,5,5,4;15,3,1,5,1;2,10,1,5,1;3,10,5,5,4;10,10,5,5,4;15,10,1,5,1;3,15,5,1,1;10,15,5,1,1",
trash="6,2,1,1,2;7,2,4,1,4;11,2,1,1,2;6,3,1,1,3;7,3,1,1,4;8,3,2,1,2;10,3,1,1,4;11,3,1,1,3;2,4,4,1,3;6,4,2,1,4;8,4,2,1,3;10,4,2,1,4;12,4,4,1,3;2,5,2,1,3;4,5,1,5,4;5,5,8,1,3;13,5,1,5,4;14,5,2,1,3;5,6,1,3,2;12,6,1,3,2;7,7,1,1,3;10,7,1,1,3;7,8,1,3,4;8,8,2,5,1;10,8,1,3,4;5,9,1,1,3;12,9,1,1,3;4,10,2,2,3;12,10,2,2,3;7,11,1,2,3;10,11,1,2,3;4,12,1,3,2;5,12,1,3,4;12,12,1,3,4;13,12,1,3,2;6,14,6,1,2;4,15,1,1,1;5,15,8,1,4;13,15,1,1,1",
shield="7,1,1,1,2;8,1,2,1,4;10,1,1,1,2;4,2,1,1,1;5,2,1,1,3;6,2,2,1,4;8,2,2,1,3;10,2,2,1,4;12,2,1,1,3;13,2,1,1,1;2,3,1,1,1;3,3,3,1,4;6,3,1,1,2;7,3,1,1,1;10,3,1,1,1;11,3,1,1,2;12,3,3,1,4;15,3,1,1,1;2,4,1,3,2;3,4,1,6,4;4,4,1,1,2;13,4,1,1,2;14,4,1,6,4;15,4,1,3,2;11,6,1,1,3;12,6,1,1,2;2,7,1,3,1;4,7,1,3,1;6,7,1,1,1;10,7,1,1,3;11,7,1,1,4;12,7,2,1,1;15,7,1,3,1;5,8,1,1,2;6,8,1,1,4;7,8,1,1,2;9,8,1,1,2;10,8,1,1,4;11,8,1,1,2;13,8,1,2,1;6,9,1,1,3;7,9,1,1,4;8,9,1,1,2;9,9,1,1,4;10,9,1,1,2;3,10,1,1,3;4,10,1,1,4;5,10,1,1,1;7,10,1,1,3;8,10,1,1,4;9,10,1,1,2;12,10,1,1,1;13,10,1,1,4;14,10,1,1,3;4,11,2,1,4;8,11,1,1,2;12,11,2,1,4;4,12,1,1,1;5,12,1,1,4;6,12,1,1,3;11,12,1,1,3;12,12,1,1,4;13,12,1,1,1;5,13,1,1,2;6,13,1,1,4;7,13,1,1,2;10,13,1,1,2;11,13,1,1,4;12,13,1,1,2;6,14,1,1,2;7,14,1,1,4;8,14,2,1,2;10,14,1,1,4;11,14,1,1,2;7,15,1,1,2;8,15,2,1,4;10,15,1,1,2;8,16,2,1,3",
trophy="3,2,1,1,1;4,2,1,1,3;5,2,8,1,4;13,2,1,1,3;14,2,1,1,1;2,3,1,1,2;3,3,3,1,4;6,3,6,1,2;12,3,3,1,4;15,3,1,1,2;2,4,1,2,4;3,4,1,1,3;4,4,1,1,1;5,4,1,3,4;6,4,1,1,1;11,4,1,1,1;12,4,1,3,4;13,4,1,1,1;14,4,1,1,3;15,4,1,2,4;3,5,1,1,2;6,5,1,3,2;11,5,1,3,2;14,5,1,1,2;2,6,2,1,4;14,6,2,1,4;2,7,1,1,1;3,7,3,1,4;12,7,3,1,4;15,7,1,1,1;3,8,1,1,1;4,8,1,1,2;5,8,2,1,4;7,8,1,1,3;10,8,1,1,3;11,8,2,1,4;13,8,1,1,2;14,8,1,1,1;6,9,1,1,2;7,9,4,1,4;11,9,1,1,2;7,10,1,1,1;8,10,2,1,4;10,10,1,1,1;8,11,2,3,3;4,14,1,1,1;5,14,3,1,2;8,14,2,1,4;10,14,3,1,2;13,14,1,1,1;4,15,1,1,2;5,15,8,1,4;13,15,1,1,2;5,16,8,1,1",
clock="7,1,4,1,1;5,2,1,1,2;6,2,6,1,4;12,2,1,1,2;4,3,1,1,3;5,3,1,1,4;6,3,1,1,3;7,3,1,1,2;8,3,2,2,1;10,3,1,1,2;11,3,1,1,3;12,3,1,1,4;13,3,1,1,3;3,4,1,1,3;4,4,1,1,4;5,4,1,1,2;12,4,1,1,2;13,4,1,1,4;14,4,1,1,3;2,5,1,1,2;3,5,1,1,4;4,5,1,1,2;8,5,2,4,3;13,5,1,1,2;14,5,1,1,4;15,5,1,1,2;2,6,1,6,4;3,6,1,1,3;14,6,1,1,3;15,6,1,6,4;1,7,1,4,1;3,7,1,1,2;14,7,1,1,2;16,7,1,4,1;3,8,1,2,1;14,8,1,2,1;8,9,1,1,2;9,9,2,1,4;11,9,1,1,1;3,10,1,1,2;9,10,1,1,1;10,10,1,1,3;11,10,1,1,4;12,10,1,1,2;14,10,1,1,2;3,11,1,1,3;11,11,1,1,2;12,11,1,1,1;14,11,1,1,3;2,12,1,1,2;3,12,1,1,4;4,12,1,1,2;13,12,1,1,2;14,12,1,1,4;15,12,1,1,2;3,13,1,1,3;4,13,1,1,4;5,13,1,1,2;12,13,1,1,2;13,13,1,1,4;14,13,1,1,3;4,14,1,1,3;5,14,1,1,4;6,14,1,1,3;7,14,1,1,2;8,14,2,1,1;10,14,1,1,2;11,14,1,1,3;12,14,1,1,4;13,14,1,1,3;5,15,1,1,2;6,15,6,1,4;12,15,1,1,2;7,16,4,1,1",
palette="7,1,4,1,1;5,2,1,1,2;6,2,6,1,4;12,2,1,1,2;4,3,1,1,3;5,3,1,1,4;6,3,1,1,3;7,3,1,1,2;8,3,2,1,1;10,3,1,1,2;11,3,1,1,3;12,3,1,1,4;13,3,1,1,3;3,4,1,1,3;4,4,1,1,4;5,4,1,1,2;8,4,1,1,2;9,4,1,1,3;10,4,1,1,1;12,4,1,1,2;13,4,1,1,4;14,4,1,1,3;2,5,1,1,2;3,5,1,1,4;4,5,1,1,2;8,5,1,1,3;9,5,1,1,4;10,5,1,1,3;13,5,1,1,2;14,5,1,1,4;15,5,1,1,2;2,6,1,6,4;3,6,1,1,3;5,6,1,1,3;6,6,1,1,4;8,6,1,1,1;9,6,1,1,2;10,6,1,1,1;12,6,1,1,1;14,6,1,1,3;15,6,1,6,4;1,7,1,4,1;3,7,1,1,2;5,7,2,1,4;7,7,1,1,1;11,7,1,2,2;12,7,1,2,4;13,7,1,2,3;14,7,1,1,2;16,7,1,4,1;3,8,1,2,1;5,8,1,1,1;6,8,1,1,2;14,8,1,2,1;12,9,1,1,1;3,10,1,1,2;6,10,1,1,2;7,10,1,1,4;8,10,1,1,3;14,10,1,1,2;3,11,1,1,3;6,11,3,2,4;9,11,1,2,2;14,11,1,1,3;2,12,1,1,2;3,12,1,1,4;4,12,1,1,2;13,12,1,1,2;14,12,1,1,4;15,12,1,1,2;3,13,1,1,3;4,13,1,1,4;5,13,1,1,2;6,13,1,1,1;7,13,1,1,3;8,13,1,1,2;12,13,1,1,2;13,13,1,1,4;14,13,1,1,3;4,14,1,1,3;5,14,1,1,4;6,14,1,1,3;7,14,1,1,2;8,14,2,1,1;10,14,1,1,2;11,14,1,1,3;12,14,1,1,4;13,14,1,1,3;5,15,1,1,2;6,15,6,1,4;12,15,1,1,2;7,16,4,1,1",
discord="5,2,1,1,1;6,2,1,1,2;11,2,1,1,2;12,2,1,1,1;3,3,1,1,2;4,3,3,1,4;7,3,4,1,3;11,3,3,1,4;14,3,1,1,2;2,4,1,1,2;3,4,12,1,4;15,4,1,1,2;2,5,14,2,4;1,6,1,1,2;16,6,1,1,2;1,7,16,1,4;0,8,1,1,1;1,8,4,1,4;7,8,1,1,3;8,8,2,3,4;10,8,1,1,3;13,8,4,1,4;17,8,1,1,1;0,9,1,2,2;1,9,3,2,4;4,9,1,1,2;7,9,1,1,1;10,9,1,1,1;13,9,1,1,2;14,9,3,2,4;17,9,1,2,2;4,10,1,1,3;7,10,1,1,2;10,10,1,1,2;13,10,1,1,3;0,11,1,1,3;1,11,4,1,4;5,11,1,1,3;6,11,1,1,2;7,11,4,1,4;11,11,2,1,3;13,11,4,1,4;17,11,1,1,3;0,12,1,1,2;1,12,16,1,4;17,12,1,1,2;0,13,1,1,1;1,13,3,1,4;4,13,1,1,3;5,13,1,2,2;6,13,1,1,3;7,13,4,1,4;11,13,1,1,3;12,13,1,2,2;13,13,1,1,3;14,13,3,1,4;17,13,1,1,1;2,14,1,1,2;3,14,2,1,4;13,14,2,1,4;15,14,1,1,2;4,15,1,1,2;13,15,1,1,2",
durian="8,1,2,1,4;7,2,1,1,4;8,2,1,1,3;9,2,1,1,2;4,3,1,1,4;7,3,3,1,4;12,3,1,1,4;3,4,2,1,4;6,4,5,1,4;12,4,2,1,4;4,5,9,1,4;2,6,4,1,4;6,6,1,1,3;7,6,3,1,4;10,6,1,1,3;11,6,4,1,4;3,7,11,1,4;1,8,3,1,4;4,8,1,1,3;5,8,3,1,4;8,8,1,1,3;9,8,3,1,4;12,8,1,1,3;13,8,3,1,4;2,9,13,1,4;1,10,3,1,4;4,10,1,1,3;5,10,3,1,4;8,10,1,1,3;9,10,3,1,4;12,10,1,1,3;13,10,3,1,4;3,11,11,1,4;2,12,4,1,4;6,12,1,1,3;7,12,3,1,4;10,12,1,1,3;11,12,4,1,4;4,13,9,1,4;3,14,2,1,4;6,14,5,1,4;12,14,2,1,4;4,15,1,1,4;7,15,3,1,4;12,15,1,1,4;8,16,2,1,4",
palm="5,1,2,1,4;10,1,2,1,4;3,2,5,1,4;9,2,5,1,4;2,3,2,1,4;4,3,1,1,3;7,3,3,1,4;12,3,1,1,3;13,3,2,1,4;2,4,1,1,4;6,4,5,1,4;14,4,1,1,4;4,5,3,1,4;8,5,1,1,4;10,5,3,1,4;3,6,2,1,4;8,6,1,1,4;12,6,2,1,4;7,7,3,1,4;7,8,1,1,4;8,8,1,1,3;9,8,1,1,4;8,9,3,1,4;8,10,1,1,4;9,10,1,1,3;10,10,1,1,4;7,11,3,1,4;7,12,1,1,4;8,12,1,1,3;9,12,1,1,4;7,13,3,1,4;6,14,5,1,4;5,15,2,1,4;7,15,3,1,3;10,15,2,1,4;4,16,9,1,4",
latex_steal="7,1,4,1,4;5,2,2,1,4;7,2,4,1,3;11,2,2,1,4;4,3,2,1,4;12,3,2,1,4;4,4,10,1,4;4,5,1,1,4;5,5,1,1,3;6,5,6,1,4;12,5,1,1,3;13,5,1,1,4;4,6,1,1,4;6,6,6,1,4;13,6,1,1,4;4,7,1,1,4;7,7,4,1,4;13,7,1,1,4;5,8,8,1,4;6,9,2,1,4;8,9,2,1,3;10,9,2,1,4;14,9,1,1,4;7,10,4,1,4;13,10,2,1,4;13,11,1,1,4;14,11,1,1,3;15,11,1,1,4;12,12,5,1,4;12,13,2,1,4;14,13,1,1,3;15,13,2,1,4;13,14,3,1,4;14,15,1,1,4",
fishing="7,3,4,1,4;5,4,3,1,4;8,4,2,1,3;10,4,3,1,4;15,4,1,1,4;4,5,12,1,4;3,6,2,1,4;6,6,10,1,4;2,7,11,1,4;13,7,1,1,3;14,7,2,1,4;2,8,13,1,4;3,9,13,1,4;4,10,12,1,4;5,11,3,1,4;8,11,2,1,3;10,11,3,1,4;15,11,1,1,4;7,12,4,1,4",
sell_tag="8,1,7,1,4;7,2,3,1,4;10,2,3,1,3;13,2,3,1,4;6,3,3,1,4;11,3,2,1,4;14,3,2,1,4;5,4,3,1,4;11,4,2,1,4;14,4,2,1,4;4,5,3,1,4;14,5,2,1,4;3,6,3,1,4;7,6,3,1,4;13,6,2,1,4;2,7,3,1,4;6,7,2,1,4;8,7,1,1,3;9,7,2,1,4;12,7,2,1,4;2,8,2,1,4;6,8,2,1,4;9,8,4,1,4;3,9,2,1,4;7,9,3,1,4;11,9,2,1,4;4,10,2,1,4;10,10,2,1,4;5,11,2,1,4;9,11,2,1,4;6,12,4,1,4;7,13,2,1,4",
upgrade_up="8,1,2,1,4;7,2,4,1,4;6,3,6,1,4;5,4,3,1,4;10,4,3,1,4;4,5,3,1,4;11,5,3,1,4;3,6,3,1,4;8,6,2,1,4;12,6,3,1,4;7,7,4,1,4;6,8,6,1,4;5,9,3,1,4;10,9,3,1,4;4,10,3,1,4;11,10,3,1,4;3,11,3,1,4;8,11,2,1,4;12,11,3,1,4;7,12,4,1,4;7,13,4,1,4;7,14,4,1,4;7,15,4,1,4",
rod_up="13,1,1,1,4;12,2,3,1,4;7,3,3,1,4;13,3,1,1,4;6,4,2,1,4;9,4,2,1,4;5,5,2,1,4;10,5,1,1,4;4,6,2,1,4;10,6,1,1,4;3,7,2,1,4;10,7,1,1,4;3,8,2,1,4;10,8,1,1,4;3,9,2,1,4;10,9,1,1,4;3,10,2,1,4;10,10,1,1,4;13,10,1,1,4;3,11,2,1,4;10,11,1,1,4;12,11,3,1,4;3,12,2,1,4;10,12,1,1,4;13,12,1,1,4;2,13,4,1,4;10,13,1,1,4;2,14,4,1,4;9,14,3,1,4;3,15,2,1,4;10,15,1,1,4",
raft_up="8,1,1,1,4;8,2,2,1,4;8,3,3,1,4;8,4,4,1,4;8,5,5,1,4;8,6,6,1,4;8,7,7,1,4;8,8,1,1,4;2,9,14,1,4;3,10,2,1,4;5,10,1,1,3;6,10,6,1,4;12,10,1,1,3;13,10,2,1,4;4,11,10,1,4;2,13,2,1,4;6,13,2,1,4;10,13,2,1,4;14,13,2,1,4;1,14,1,1,4;4,14,2,1,4;8,14,2,1,4;12,14,2,1,4;16,14,1,1,4",
rubber_tap="3,1,3,1,4;3,2,1,1,4;4,2,1,1,3;5,2,2,1,4;3,3,2,1,4;5,3,1,1,3;6,3,2,1,4;12,3,2,1,4;3,4,3,1,4;6,4,1,1,3;7,4,2,1,4;11,4,3,1,4;3,5,2,1,4;7,5,6,1,4;3,6,2,1,4;8,6,4,1,4;3,7,2,1,4;7,7,2,1,4;11,7,2,1,4;3,8,2,1,4;6,8,2,1,4;12,8,2,1,4;3,9,4,1,4;13,9,1,1,4;3,10,3,1,4;9,10,2,1,4;3,11,2,1,4;8,11,4,1,4;3,12,2,1,4;8,12,2,1,4;10,12,1,1,3;11,12,1,1,4;3,13,2,1,4;9,13,2,1,4;3,14,3,1,4;2,15,5,1,4",
crab="3,1,2,1,4;13,1,2,1,4;2,2,2,1,4;5,2,1,1,4;12,2,1,1,4;14,2,2,1,4;2,3,2,1,4;6,3,1,1,4;11,3,1,1,4;14,3,2,1,4;3,4,3,1,4;8,4,2,1,4;12,4,3,1,4;4,5,1,1,4;7,5,1,1,4;10,5,1,1,4;13,5,1,1,4;4,6,10,1,4;3,7,4,1,4;7,7,1,1,3;8,7,2,1,4;10,7,1,1,3;11,7,4,1,4;2,8,14,1,4;2,9,1,1,4;4,9,10,1,4;15,9,1,1,4;1,10,1,1,4;4,10,10,1,4;16,10,1,1,4;2,11,1,1,4;5,11,8,1,4;15,11,1,1,4;1,12,1,1,4;4,12,1,1,4;6,12,2,1,4;10,12,2,1,4;13,12,1,1,4;16,12,1,1,4;4,13,1,1,4;13,13,1,1,4;3,14,1,1,4;14,14,1,1,4",
egg_steal="7,1,4,1,4;5,2,2,1,4;7,2,4,1,3;11,2,2,1,4;4,3,1,1,4;5,3,8,1,3;13,3,1,1,4;3,4,1,1,4;4,4,10,1,3;14,4,1,1,4;3,5,1,1,4;4,5,10,1,3;14,5,1,1,4;2,6,14,1,4;2,7,2,1,4;4,7,2,1,1;6,7,2,1,4;8,7,2,1,3;10,7,2,1,4;12,7,2,1,1;14,7,2,1,4;2,8,14,1,4;2,9,1,1,4;3,9,12,1,3;15,9,1,1,4;2,10,1,1,4;3,10,2,1,3;5,10,1,1,4;6,10,6,1,3;12,10,1,1,4;13,10,2,1,3;15,10,1,1,4;2,11,1,1,4;3,11,3,1,3;6,11,2,1,4;8,11,2,1,3;10,11,2,1,4;12,11,3,1,3;15,11,1,1,4;3,12,1,1,4;4,12,4,1,3;8,12,2,1,4;10,12,4,1,3;14,12,1,1,4;3,13,1,1,4;4,13,10,1,3;14,13,1,1,4;4,14,2,1,4;6,14,6,1,3;12,14,2,1,4;6,15,6,1,4",
sword_egg="14,1,3,1,4;7,2,3,1,4;13,2,3,1,4;5,3,2,1,4;7,3,3,1,3;10,3,1,1,4;12,3,2,1,4;4,4,1,1,4;5,4,5,1,3;10,4,2,1,4;12,4,1,1,3;13,4,1,1,4;3,5,1,1,4;4,5,5,1,3;9,5,2,1,4;11,5,2,1,3;13,5,1,1,4;3,6,1,1,4;4,6,4,1,3;8,6,2,1,4;10,6,3,1,3;13,6,1,1,4;2,7,1,1,4;3,7,4,1,3;7,7,2,1,4;9,7,4,1,3;13,7,1,1,4;2,8,1,1,4;3,8,3,1,3;6,8,2,1,4;8,8,5,1,3;13,8,1,1,4;2,9,1,1,4;3,9,2,1,3;5,9,2,1,4;7,9,6,1,3;13,9,1,1,4;2,10,4,1,4;6,10,7,1,3;13,10,1,1,4;3,11,3,1,4;6,11,6,1,3;12,11,1,1,4;2,12,3,1,4;6,12,1,1,4;7,12,4,1,3;11,12,1,1,4;1,13,3,1,4;7,13,4,1,4;1,14,2,1,4;4,14,1,1,4;1,15,1,1,4",
egg_pet="5,2,2,1,4;11,2,2,1,4;4,3,1,1,4;5,3,2,1,3;7,3,4,1,4;11,3,2,1,3;13,3,1,1,4;4,4,1,1,4;5,4,8,1,3;13,4,1,1,4;4,5,1,1,4;5,5,1,1,3;6,5,1,1,4;7,5,4,1,3;11,5,1,1,4;12,5,1,1,3;13,5,1,1,4;4,6,1,1,4;5,6,3,1,3;8,6,2,1,2;10,6,3,1,3;13,6,1,1,4;3,7,1,1,4;4,7,10,1,3;14,7,1,1,4;3,8,2,1,4;5,8,1,1,3;6,8,1,1,4;7,8,1,1,3;8,8,2,1,4;10,8,1,1,3;11,8,1,1,4;12,8,1,1,3;13,8,2,1,4;2,9,1,1,4;3,9,1,1,3;4,9,2,1,4;6,9,1,1,3;7,9,1,1,4;8,9,2,1,3;10,9,1,1,4;11,9,1,1,3;12,9,2,1,4;14,9,1,1,3;15,9,1,1,4;2,10,1,1,4;3,10,3,1,3;6,10,2,1,4;8,10,2,1,3;10,10,2,1,4;12,10,3,1,3;15,10,1,1,4;2,11,1,1,4;3,11,12,1,3;15,11,1,1,4;3,12,1,1,4;4,12,10,1,3;14,12,1,1,4;3,13,1,1,4;4,13,10,1,3;14,13,1,1,4;4,14,2,1,4;6,14,6,1,3;12,14,2,1,4;6,15,6,1,4",
blade_train="2,1,3,1,4;13,1,3,1,4;2,2,1,1,4;3,2,1,1,3;4,2,2,1,4;12,2,2,1,4;14,2,1,1,3;15,2,1,1,4;3,3,2,1,4;5,3,1,1,3;6,3,1,1,4;11,3,1,1,4;12,3,1,1,3;13,3,2,1,4;4,4,2,1,4;6,4,1,1,3;7,4,1,1,4;10,4,1,1,4;11,4,1,1,3;12,4,2,1,4;5,5,2,1,4;7,5,1,1,3;8,5,2,1,4;10,5,1,1,3;11,5,2,1,4;6,6,2,1,4;8,6,2,1,3;10,6,2,1,4;7,7,4,1,4;6,8,2,1,4;8,8,2,1,3;10,8,2,1,4;5,9,2,1,4;7,9,1,1,3;8,9,2,1,4;10,9,1,1,3;11,9,2,1,4;4,10,2,1,4;6,10,1,1,3;7,10,1,1,4;10,10,1,1,4;11,10,1,1,3;12,10,2,1,4;2,11,4,1,4;12,11,4,1,4;3,12,2,1,4;13,12,2,1,4;2,13,1,1,4;3,13,1,1,3;4,13,1,1,4;13,13,1,1,4;14,13,1,1,3;15,13,1,1,4;1,14,2,1,4;15,14,2,1,4",
knight_helm="7,1,4,1,4;6,2,1,1,4;7,2,4,1,3;11,2,1,1,4;4,3,10,1,4;3,4,1,1,4;4,4,10,1,3;14,4,1,1,4;3,5,1,1,4;4,5,10,1,3;14,5,1,1,4;2,6,1,1,4;3,6,12,1,3;15,6,1,1,4;2,7,1,1,4;3,7,1,1,3;4,7,11,1,4;15,7,1,1,3;16,7,1,1,4;2,8,1,1,4;3,8,1,1,3;4,8,1,1,4;5,8,3,1,1;8,8,2,1,4;10,8,3,1,1;13,8,1,1,4;14,8,1,1,3;15,8,1,1,4;2,9,1,1,4;3,9,1,1,3;4,9,4,1,4;8,9,2,1,3;10,9,4,1,4;14,9,1,1,3;15,9,1,1,4;2,10,1,1,4;3,10,4,1,3;7,10,1,1,4;8,10,2,1,3;10,10,1,1,4;11,10,4,1,3;15,10,1,1,4;3,11,1,1,4;4,11,3,1,3;7,11,1,1,4;8,11,2,1,3;10,11,1,1,4;11,11,3,1,3;14,11,1,1,4;3,12,1,1,4;4,12,3,1,3;7,12,1,1,4;8,12,2,1,3;10,12,1,1,4;11,12,3,1,3;14,12,1,1,4;4,13,1,1,4;5,13,2,1,3;7,13,1,1,4;8,13,2,1,3;10,13,1,1,4;11,13,2,1,3;13,13,1,1,4;5,14,2,1,4;7,14,4,1,3;11,14,2,1,4;7,15,4,1,4",
egg_summon="3,1,1,1,4;14,1,1,1,4;2,2,3,1,4;7,2,4,1,4;13,2,3,1,4;3,3,1,1,4;5,3,2,1,4;7,3,4,1,3;11,3,2,1,4;14,3,1,1,4;4,4,1,1,4;5,4,8,1,3;13,4,1,1,4;3,5,1,1,4;4,5,4,1,3;8,5,2,1,4;10,5,4,1,3;14,5,1,1,4;3,6,1,1,4;4,6,3,1,3;7,6,4,1,4;11,6,3,1,3;14,6,1,1,4;2,7,1,1,4;3,7,3,1,3;6,7,2,1,4;8,7,2,1,3;10,7,2,1,4;12,7,3,1,3;15,7,1,1,4;2,8,1,1,4;3,8,4,1,3;7,8,4,1,4;11,8,4,1,3;15,8,1,1,4;2,9,1,1,4;3,9,5,1,3;8,9,2,1,4;10,9,5,1,3;15,9,1,1,4;2,10,1,1,4;3,10,12,1,3;15,10,1,1,4;3,11,1,1,4;4,11,10,1,3;14,11,1,1,4;3,12,1,1,4;4,12,10,1,3;14,12,1,1,4;2,13,1,1,4;4,13,2,1,4;6,13,6,1,3;12,13,2,1,4;15,13,1,1,4;1,14,3,1,4;6,14,6,1,4;14,14,3,1,4;2,15,1,1,4;15,15,1,1,4",
slash_bolt="10,1,5,1,4;9,2,2,1,4;11,2,2,1,3;13,2,1,1,4;8,3,2,1,4;10,3,2,1,3;12,3,1,1,4;7,4,2,1,4;9,4,2,1,3;11,4,1,1,4;6,5,2,1,4;8,5,2,1,3;10,5,1,1,4;5,6,2,1,4;7,6,2,1,3;9,6,6,1,4;4,7,2,1,4;6,7,7,1,3;13,7,2,1,4;9,8,2,1,4;11,8,2,1,3;13,8,1,1,4;8,9,2,1,4;10,9,2,1,3;12,9,1,1,4;7,10,2,1,4;9,10,2,1,3;11,10,1,1,4;6,11,2,1,4;8,11,2,1,3;10,11,1,1,4;5,12,2,1,4;7,12,2,1,3;9,12,1,1,4;4,13,2,1,4;6,13,2,1,3;8,13,1,1,4;3,14,3,1,4;6,14,1,1,3;7,14,1,1,4;3,15,3,1,4",
rune_crystal="8,1,2,1,4;7,2,1,1,4;8,2,2,1,3;10,2,1,1,4;6,3,1,1,4;7,3,4,1,3;11,3,1,1,4;5,4,1,1,4;6,4,2,1,3;8,4,2,1,4;10,4,2,1,3;12,4,1,1,4;4,5,1,1,4;5,5,2,1,3;7,5,1,1,4;8,5,2,1,3;10,5,1,1,4;11,5,2,1,3;13,5,1,1,4;3,6,1,1,4;4,6,2,1,3;6,6,1,1,4;7,6,4,1,3;11,6,1,1,4;12,6,2,1,3;14,6,1,1,4;2,7,1,1,4;3,7,2,1,3;5,7,1,1,4;6,7,2,1,3;8,7,2,1,4;10,7,2,1,3;12,7,1,1,4;13,7,2,1,3;15,7,1,1,4;2,8,1,1,4;3,8,2,1,3;5,8,1,1,4;6,8,2,1,3;8,8,2,1,4;10,8,2,1,3;12,8,1,1,4;13,8,2,1,3;15,8,1,1,4;3,9,1,1,4;4,9,2,1,3;6,9,1,1,4;7,9,4,1,3;11,9,1,1,4;12,9,2,1,3;14,9,1,1,4;4,10,1,1,4;5,10,2,1,3;7,10,1,1,4;8,10,2,1,3;10,10,1,1,4;11,10,2,1,3;13,10,1,1,4;5,11,1,1,4;6,11,2,1,3;8,11,2,1,4;10,11,2,1,3;12,11,1,1,4;6,12,1,1,4;7,12,4,1,3;11,12,1,1,4;7,13,1,1,4;8,13,2,1,3;10,13,1,1,4;8,14,2,1,4",
dungeon_arch="5,1,8,1,4;3,2,2,1,4;5,2,8,1,3;13,2,2,1,4;2,3,1,1,4;3,3,2,1,3;5,3,8,1,4;13,3,2,1,3;15,3,1,1,4;2,4,1,1,4;3,4,1,1,3;4,4,1,1,4;7,4,1,1,4;10,4,1,1,4;13,4,1,1,4;14,4,1,1,3;15,4,1,1,4;2,5,1,1,4;3,5,1,1,3;4,5,1,1,4;7,5,1,1,4;10,5,1,1,4;13,5,1,1,4;14,5,1,1,3;15,5,1,1,4;2,6,1,1,4;3,6,1,1,3;4,6,12,1,4;2,7,1,1,4;3,7,1,1,3;4,7,1,1,4;7,7,1,1,4;10,7,1,1,4;13,7,1,1,4;14,7,1,1,3;15,7,1,1,4;2,8,1,1,4;3,8,1,1,3;4,8,1,1,4;7,8,1,1,4;10,8,1,1,4;13,8,1,1,4;14,8,1,1,3;15,8,1,1,4;2,9,1,1,4;3,9,1,1,3;4,9,1,1,4;7,9,1,1,4;10,9,1,1,4;13,9,1,1,4;14,9,1,1,3;15,9,1,1,4;2,10,1,1,4;3,10,1,1,3;4,10,12,1,4;2,11,1,1,4;3,11,1,1,3;4,11,1,1,4;7,11,1,1,4;10,11,1,1,4;13,11,1,1,4;14,11,1,1,3;15,11,1,1,4;2,12,1,1,4;3,12,1,1,3;4,12,1,1,4;7,12,1,1,4;10,12,1,1,4;13,12,1,1,4;14,12,1,1,3;15,12,1,1,4;2,13,1,1,4;3,13,1,1,3;4,13,1,1,4;7,13,1,1,4;10,13,1,1,4;13,13,1,1,4;14,13,1,1,3;15,13,1,1,4;1,14,16,1,4;1,15,16,1,4",
event_crown="8,2,2,1,4;3,3,1,1,4;7,3,1,1,4;8,3,2,1,3;10,3,1,1,4;14,3,1,1,4;2,4,3,1,4;7,4,1,1,4;8,4,2,1,3;10,4,1,1,4;13,4,3,1,4;2,5,1,1,4;3,5,1,1,3;4,5,1,1,4;6,5,1,1,4;7,5,4,1,3;11,5,1,1,4;13,5,1,1,4;14,5,1,1,3;15,5,1,1,4;2,6,1,1,4;3,6,1,1,3;4,6,2,1,4;6,6,6,1,3;12,6,2,1,4;14,6,1,1,3;15,6,1,1,4;2,7,1,1,4;3,7,12,1,3;15,7,1,1,4;2,8,1,1,4;3,8,2,1,3;5,8,1,1,4;6,8,2,1,3;8,8,2,1,4;10,8,2,1,3;12,8,1,1,4;13,8,2,1,3;15,8,1,1,4;2,9,1,1,4;3,9,12,1,3;15,9,1,1,4;3,10,1,1,4;4,10,10,1,3;14,10,1,1,4;3,11,12,1,4;3,12,1,1,4;4,12,10,1,3;14,12,1,1,4;3,13,12,1,4",
swing_trail="9,1,6,1,4;6,2,3,1,4;9,2,5,1,3;14,2,2,1,4;4,3,2,1,4;6,3,4,1,3;10,3,3,1,4;13,3,2,1,3;15,3,1,1,4;3,4,1,1,4;4,4,3,1,3;7,4,2,1,4;13,4,2,1,4;2,5,1,1,4;3,5,2,1,3;5,5,2,1,4;2,6,1,1,4;3,6,1,1,3;4,6,1,1,4;11,6,3,1,4;1,7,1,1,4;2,7,1,1,3;3,7,1,1,4;10,7,1,1,4;11,7,2,1,3;13,7,1,1,4;1,8,1,1,4;2,8,1,1,3;3,8,1,1,4;9,8,1,1,4;10,8,2,1,3;12,8,1,1,4;1,9,1,1,4;2,9,1,1,3;3,9,1,1,4;8,9,1,1,4;9,9,2,1,3;11,9,1,1,4;2,10,1,1,4;3,10,1,1,3;4,10,1,1,4;7,10,1,1,4;8,10,2,1,3;10,10,1,1,4;2,11,1,1,4;3,11,2,1,3;5,11,2,1,4;7,11,2,1,3;9,11,1,1,4;3,12,1,1,4;4,12,3,1,3;7,12,2,1,4;4,13,4,1,4;3,14,2,1,4;6,14,1,1,4;2,15,2,1,4",
egg_codex="3,1,11,1,4;2,2,1,1,4;3,2,11,1,3;14,2,1,1,4;2,3,1,1,4;3,3,1,1,3;4,3,9,1,4;13,3,1,1,3;14,3,1,1,4;2,4,1,1,4;3,4,1,1,3;4,4,1,1,4;7,4,3,1,4;12,4,1,1,4;13,4,1,1,3;14,4,1,1,4;2,5,1,1,4;3,5,1,1,3;4,5,1,1,4;6,5,1,1,4;7,5,3,1,3;10,5,1,1,4;12,5,1,1,4;13,5,1,1,3;14,5,1,1,4;2,6,1,1,4;3,6,1,1,3;4,6,2,1,4;6,6,5,1,3;11,6,2,1,4;13,6,1,1,3;14,6,1,1,4;2,7,1,1,4;3,7,1,1,3;4,7,2,1,4;6,7,5,1,3;11,7,2,1,4;13,7,1,1,3;14,7,1,1,4;2,8,1,1,4;3,8,1,1,3;4,8,2,1,4;6,8,5,1,3;11,8,2,1,4;13,8,1,1,3;14,8,1,1,4;2,9,1,1,4;3,9,1,1,3;4,9,1,1,4;6,9,1,1,4;7,9,3,1,3;10,9,1,1,4;12,9,1,1,4;13,9,1,1,3;14,9,1,1,4;2,10,1,1,4;3,10,1,1,3;4,10,1,1,4;7,10,3,1,4;12,10,1,1,4;13,10,1,1,3;14,10,1,1,4;2,11,1,1,4;3,11,1,1,3;4,11,9,1,4;13,11,1,1,3;14,11,1,1,4;2,12,1,1,4;3,12,11,1,3;14,12,1,1,4;2,13,1,1,4;3,13,1,1,3;4,13,11,1,4;2,14,1,1,4;3,14,11,1,3;14,14,1,1,4;3,15,11,1,4",
},
}
    -- First match wins, so narrow words sit above broad ones.
    local rules={
        {"\224\184\130\224\185\130\224\184\161\224\184\162\224\184\162\224\184\178\224\184\135","latex_steal"},{"\224\184\129\224\184\163\224\184\181\224\184\148\224\184\162\224\184\178\224\184\135","rubber_tap"},{"\224\184\130\224\185\130\224\184\161\224\184\162\224\184\155\224\184\185","crab"},
        {"\224\184\151\224\184\184\224\185\128\224\184\163\224\184\181\224\184\162\224\184\153","durian"},{"\224\184\155\224\184\178\224\184\165\224\185\140\224\184\161","palm"},
        {"\224\184\173\224\184\177\224\184\158\224\185\128\224\184\129\224\184\163\224\184\148\224\185\128\224\184\154\224\185\135\224\184\148","rod_up"},{"\224\184\173\224\184\177\224\184\158\224\185\128\224\184\129\224\184\163\224\184\148\224\185\129\224\184\158","raft_up"},{"\224\184\173\224\184\177\224\184\158\224\185\128\224\184\129\224\184\163\224\184\148","upgrade_up"},
        {"auto sell","sell_tag"},{"\224\184\149\224\184\129\224\184\155\224\184\165\224\184\178","fishing"},
        {"swords vs eggs","sword_egg"},{"egg_steal","egg_steal"},{"blade_train","blade_train"},
        {"knight_helm","knight_helm"},{"egg_summon","egg_summon"},{"slash_bolt","slash_bolt"},
        {"rune_crystal","rune_crystal"},{"dungeon_arch","dungeon_arch"},{"event_crown","event_crown"},
        {"swing_trail","swing_trail"},{"egg_codex","egg_codex"},
        {"studio","home"},{"home","home"},{"train","dumbbell"},{"animation","film"},{"setting","gear"},{"config","gear"},{"\224\184\149\224\184\177\224\185\137\224\184\135\224\184\132\224\185\136\224\184\178","gear"},
        {"webhook","bell"},{"discord","discord"},{"community","discord"},{"log","list"},{"diagnostic","list"},{"session","clock"},
        {"summon","spark"},{"reroll","dice"},{"dice","dice"},{"roll","dice"},
        {"shop","cart"},{"store","cart"},{"merchant","cart"},{"\224\184\163\224\185\137\224\184\178\224\184\153","cart"},{"sell","coin"},{"\224\184\130\224\184\178\224\184\162","coin"},
        {"reward","gift"},{"claim","gift"},{"gift","gift"},{"code","ticket"},
        {"quest","scroll"},{"story","book"},{"index","book"},
        {"raid","castle"},{"dungeon","castle"},{"tower","castle"},{"stage","flag"},{"\224\185\128\224\184\163\224\184\148","castle"},
        {"boss","skull"},{"\224\184\154\224\184\173\224\184\170","skull"},{"enemy","ghost"},{"mob","ghost"},{"scanner","search"},
        {"teleport","portal"},{"portal","portal"},{"travel","portal"},{"island","map"},{"world","globe"},
        {"esp","eye"},{"visual","eye"},{"performance","rocket"},
        {"fish","hook"},{"sea","sail"},{"fruit","fruit"},{"food","meat"},{"throw","target"},{"aim","target"},{"snipe","target"},{"hunt","bow"},
        {"egg","egg"},{"steal","mask"},{"pet","paw"},{"animal","paw"},{"\224\184\170\224\184\177\224\184\149\224\184\167\224\185\140","paw"},{"unit","wizard"},
        {"abilit","bolt"},{"skill","bolt"},{"haki","bolt"},{"enchant","orb"},{"loot","gem"},{"chest","gem"},
        {"upgrade","up"},{"craft","hammer"},{"fuse","hammer"},{"gear","sword"},{"sword","sword"},{"equip","bag"},{"item","bag"},{"inventory","bag"},{"material","cube"},
        {"movement","run"},{"player","person"},{"event","party"},{"\224\184\173\224\184\181\224\185\128\224\184\167\224\184\153\224\184\149\224\185\140","party"},
        {"farm","swords"},{"combat","swords"},{"match","swords"},{"\224\184\159\224\184\178\224\184\163\224\185\140\224\184\161","swords"},{"auto","robot"},{"misc","toolbox"},{"server","server"},{"game","gamepad"},{"info","info"},
    }
    -- Stock renderer artwork, keyed by asset id, for icons that carry no title.
    local stock={
        ["115261723592673"]="swords",["103242000057395"]="bag",["85395556694556"]="person",["128930190321067"]="gear",
        ["73370190905782"]="target",["125680982680567"]="robot",["73140481876812"]="grid",["118778023445223"]="eye",
        ["128276310382500"]="palette",["88317151770145"]="portal",["82073762701825"]="skull",["91128039959175"]="trophy",
        ["115510229149037"]="bolt",["103754599886158"]="shirt",["126009970699961"]="info",["92469146308685"]="map",
        ["86887238587096"]="sail",["100508200656394"]="hook",["104852286401290"]="cart",["104847115168721"]="hammer",
        ["105103561540296"]="gem",["107513319675112"]="clock",["122593296716664"]="rocket",["112013913867836"]="shield",
        ["111224331956669"]="flag",["121101341112942"]="paw",["129603974151631"]="spark",["113583683190843"]="discord",
        ["107271966094468"]="trash",
    }
    local function iconFor(text)
        local name=tostring(text or ""):gsub("<[^>]*>",""):lower()
        for _,rule in ipairs(rules) do if name:find(rule[1],1,true) then return rule[2] end end
        return nil
    end
    local function stockFor(image)
        local id=tostring(image):match("^rbxassetid://(%d+)$")
        return id and stock[id] or nil
    end
    local undo,links,done={},{},{}
    local screens = {}
    local alive,pending=true,false
    local function make(class,props,parent)
        local item=Instance.new(class)
        for key,value in pairs(props) do item[key]=value end
        item.Parent=parent
        undo[#undo+1]=function() item:Destroy() end
        return item
    end
    local function set(item,key,value)
        local before=item[key]
        item[key]=value
        undo[#undo+1]=function() item[key]=before end
    end

    local function glyph(icon,key,size)
        if done[icon] or not key then return end
        local data=glyphData[size] and glyphData[size][key]
        if not data then return end
        done[icon]=true
        set(icon,"Image","")
        pcall(function()
            for _,child in ipairs(icon:GetChildren()) do
                if child.Name=="NCGlyph" then
                    pcall(function() child:Destroy() end)
                end
            end
        end)
        local holder=make("Frame",{Name="NCGlyph",BackgroundTransparency=1,BorderSizePixel=0,AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(size,size),ZIndex=icon.ZIndex+1},icon)
        holder:SetAttribute("Icon",key)
        pcall(function() holder:SetAttribute("NCNeuOwner",true) end)
        pcall(function()
            links[#links+1]=icon.ChildAdded:Connect(function(child)
                if alive and child.Name=="NCGlyph" and child~=holder and child:GetAttribute("NCNeuOwner")~=true then
                    pcall(function() child:Destroy() end)
                end
            end)
        end)
        local parts={}
        for x,y,w,h,a in data:gmatch("(%d+),(%d+),(%d+),(%d+),(%d+)") do
            local part=make("Frame",{Name="P",BorderSizePixel=0,Position=UDim2.fromOffset(tonumber(x),tonumber(y)),
                Size=UDim2.fromOffset(tonumber(w),tonumber(h)),ZIndex=holder.ZIndex},holder)
            parts[#parts+1]={part,tonumber(a)/4}
        end
        -- Follow the renderer's own hover, fade and theme changes on the host image.
        local function paint()
            if not alive then return end
            local color,fade=icon.ImageColor3,icon.ImageTransparency or 0
            for _,entry in ipairs(parts) do
                entry[1].BackgroundColor3=color
                entry[1].BackgroundTransparency=1-entry[2]*(1-fade)
            end
        end
        links[#links+1]=icon:GetPropertyChangedSignal("ImageColor3"):Connect(paint)
        links[#links+1]=icon:GetPropertyChangedSignal("ImageTransparency"):Connect(paint)
        paint()
    end
    local function gameArt(image)
        image=tostring(image)
        return image:find("rbxthumb",1,true)~=nil or image:find("type=GameIcon",1,true)~=nil
    end
    local function titled(icon,text,size)
        if gameArt(icon.Image) then return end
        glyph(icon,iconFor(text) or stockFor(icon.Image) or "grid",size)
    end
    -- Live Discord card fed by the NullCore bot through the community endpoint.
    local COMMUNITY="https://devil-nc-community.devilhub.workers.dev/community.json"
    local INVITE="https://discord.gg/GDY87PYt9n"
    local DOTS={online=Color3.fromRGB(35,196,96),idle=Color3.fromRGB(240,178,50),dnd=Color3.fromRGB(242,63,66)}
    local cards={}
    local function commas(n)
        local text=tostring(math.floor(tonumber(n) or 0))
        local changed=1
        while changed>0 do text,changed=text:gsub("^(%d+)(%d%d%d)","%1,%2") end
        return text
    end
    local custom=host.getcustomasset or host.getsynasset or getcustomasset or getsynasset
    local write=host.writefile or writefile
    local exists=host.isfile or isfile
    local assets={}
    local function artwork(kind,entry)
        if not entry or type(custom)~="function" or type(write)~="function" then return nil end
        local file="nc_community_"..kind.."_"..tostring(entry.v):gsub("%W","")..".png"
        if assets[file] then return assets[file] end
        local ok,asset=pcall(function()
            if not (type(exists)=="function" and exists(file)) then
                local body=game:HttpGet(entry.url)
                assert(type(body)=="string" and body:sub(2,4)=="PNG","not an image")
                write(file,body)
            end
            return custom(file)
        end)
        if ok then assets[file]=asset;return asset end
        return nil
    end
    local function label(parent,name,text,x,y,w,h,size,color)
        return make("TextLabel",{Name=name,BackgroundTransparency=1,Position=UDim2.fromOffset(x,y),Size=UDim2.new(w<=0 and 1 or 0,w,0,h),
            Font=Enum.Font.GothamBold,Text=text,TextSize=size,TextColor3=color,TextXAlignment=Enum.TextXAlignment.Left,
            TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=8},parent)
    end
    local function round(item,radius) make("UICorner",{CornerRadius=UDim.new(radius==nil and 1 or 0,radius or 0)},item) end
    local function box(parent,name,x,y,w,h,color,radius,class)
        local item=make(class or "Frame",{Name=name,BorderSizePixel=0,BackgroundColor3=color,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),ZIndex=7},parent)
        round(item,radius)
        return item
    end
    local function show(image,asset) if asset then image.Image=asset;image.BackgroundTransparency=1 end end
    local function paint(card,data)
        if type(data)~="table" or type(data.name)~="string" then
            card.online.Text="\226\128\148 Online";card.members.Text="\226\128\148 Members"
            return
        end
        card.name.Text=data.name
        card.online.Text=commas(data.online).." Online"..(data.stale and " (\224\185\128\224\184\129\224\185\136\224\184\178)" or "")
        card.members.Text=commas(data.members).." Members"
        local list=type(data.avatars)=="table" and data.avatars or {}
        for index,slot in ipairs(card.slots) do
            local entry=list[index]
            slot.face.Visible=entry~=nil
            if entry then
                slot.dot.BackgroundColor3=DOTS[entry.status] or DOTS.online
                local asset=artwork("a"..index,entry)
                if alive then show(slot.face,asset) end
            end
        end
        local shownCount=math.min(#list,#card.slots)
        local rest=math.max(0,(tonumber(data.online) or 0)-shownCount)
        card.more.Visible=rest>0
        card.more.Position=UDim2.fromOffset(10+shownCount*21+8,157)
        card.more.Text="+"..commas(rest)
        local icon,banner=artwork("icon",data.icon),artwork("banner",data.banner)
        if not alive then return end
        show(card.icon,icon);card.initials.Visible=icon==nil
        show(card.banner,banner);card.title.Visible=banner==nil
    end
    local latest=nil
    local function refresh()
        local ok,data=pcall(function()
            return game:GetService("HttpService"):JSONDecode(game:HttpGet(COMMUNITY))
        end)
        if not alive then return end
        if ok and type(data)=="table" and type(data.name)=="string" and type(data.online)=="number" and type(data.members)=="number" then latest=data elseif latest then latest.stale=true end
        for _,card in ipairs(cards) do pcall(paint,card,latest) end
    end
    local polling=false
    local function poll()
        if polling then return end
        polling=true
        task.spawn(function()
            local function tick()
                if not alive then return end
                refresh()
                task.delay(120,function() task.spawn(tick) end)
            end
            tick()
        end)
    end
    local function copyButtons(container)
        for _,node in ipairs(container:GetDescendants()) do
            if (node:IsA("TextLabel") or node:IsA("TextButton")) and node.Text=="Copy Discord Invite" then
                local top=node
                while top.Parent and top.Parent~=container do top=top.Parent end
                if top.Parent==container and not done[top] then done[top]=true;set(top,"Visible",false) end
            end
        end
    end
    local function dedupCommunity(container)
        local kept
        for _,child in ipairs(container:GetChildren()) do
            if child.Name=="NCCommunity" then
                if child:GetAttribute("NCNeuOwner")==true and not kept then
                    kept=child
                end
            end
        end
        if kept then
            for _,child in ipairs(container:GetChildren()) do
                if child.Name=="NCCommunity" and child~=kept then
                    pcall(function() child:Destroy() end)
                end
            end
        end
        return kept
    end
    local function community(section)
        local title,container=section:FindFirstChild("Title"),section:FindFirstChild("Components")
        if not title or not container then return end
        local name=tostring(title.Text):lower()
        if not (name:find("community",1,true) and name:find("discord",1,true)) then return end
        local existing=dedupCommunity(container)
        if done[container] then return end
        -- Mark ready only after the card is mounted.
        links[#links+1]=container.ChildAdded:Connect(function(child)
            if alive and child.Name=="NCCommunity" and child:GetAttribute("NCNeuOwner")~=true then
                task.defer(function()
                    if alive and child.Parent==container then dedupCommunity(container) end
                end)
            end
        end)
        if existing then done[container]=true;return end
        local holder=make("Frame",{Name="NCCommunity",BackgroundTransparency=1,LayoutOrder=0,Size=UDim2.new(1,0,0,236),ZIndex=6},nil)
        pcall(function() holder:SetAttribute("NCNeuOwner",true) end)
        local panel=box(holder,"Panel",0,0,0,236,Color3.fromRGB(34,39,49),12)
        panel.AnchorPoint=Vector2.new(0.5,0);panel.Position=UDim2.fromScale(0.5,0);panel.Size=UDim2.new(1,0,0,236)
        make("UISizeConstraint",{MaxSize=Vector2.new(340,236)},panel)
        local pStroke=make("UIStroke",{Name="NCNeuStroke",ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(255,255,255),Thickness=1.2,Transparency=0.32},panel)
        local pGrad=make("UIGradient",{Name="NCNeuGrad",Rotation=135,Color=ColorSequence.new(Color3.fromRGB(86,98,122),Color3.fromRGB(14,17,24))},pStroke)
        local pSurf=make("UIGradient",{Name="NCNeuSurface",Rotation=135,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(220,226,236))},panel)

        local card={}
        card.banner=box(panel,"Banner",0,0,0,0,Color3.fromRGB(44,40,92),8,"ImageLabel")
        card.banner.Position=UDim2.fromOffset(8,8);card.banner.Size=UDim2.new(1,-16,0,92);card.banner.ScaleType=Enum.ScaleType.Crop
        card.title=label(card.banner,"Fallback","NULL CORE HUB",0,0,0,92,20,Color3.fromRGB(255,255,255))
        card.title.TextXAlignment=Enum.TextXAlignment.Center
        card.icon=box(panel,"ServerIcon",10,108,40,40,Color3.fromRGB(60,64,86),10,"ImageLabel")
        card.initials=label(card.icon,"Initials","NC",0,0,0,40,14,Color3.fromRGB(255,255,255))
        card.initials.TextXAlignment=Enum.TextXAlignment.Center
        card.name=label(panel,"ServerName","Null Core",58,108,-66,20,15,Color3.fromRGB(255,255,255))
        box(panel,"OnlineDot",58,135,8,8,DOTS.online)
        card.online=label(panel,"Online","\226\128\166 Online",70,131,84,16,11,Color3.fromRGB(181,186,200))
        box(panel,"MemberDot",160,135,8,8,Color3.fromRGB(128,132,142))
        card.members=label(panel,"Members","\226\128\166 Members",172,131,100,16,11,Color3.fromRGB(181,186,200))
        card.slots={}
        for index=1,8 do
            local face=box(panel,"Avatar"..index,10+(index-1)*21,155,26,26,Color3.fromRGB(88,101,242),nil,"ImageLabel")
            face.ZIndex=7+index;face.Visible=false
            make("UICorner",{CornerRadius=UDim.new(1,0)},face)
            local dot=box(face,"Status",18,18,9,9,DOTS.online)
            dot.ZIndex=face.ZIndex+1
            card.slots[index]={face=face,dot=dot}
        end
        card.more=label(panel,"More","",190,157,52,22,11,Color3.fromRGB(220,222,232))
        card.more.BackgroundTransparency=0;card.more.BackgroundColor3=Color3.fromRGB(52,54,70);card.more.Visible=false
        card.more.TextXAlignment=Enum.TextXAlignment.Center;round(card.more,11)
        local join=box(panel,"Join",0,0,0,0,Color3.fromRGB(88,101,242),8,"TextButton")
        join.Position=UDim2.fromOffset(8,191);join.Size=UDim2.new(1,-16,0,36);join.Text="";join.AutoButtonColor=true
        local center=make("Frame",{Name="Center",BackgroundTransparency=1,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(112,20),ZIndex=8},join)
        local mark=make("ImageLabel",{Name="Mark",BackgroundTransparency=1,Image="",ImageColor3=Color3.fromRGB(255,255,255),Position=UDim2.fromOffset(0,1),Size=UDim2.fromOffset(18,18),ZIndex=8},center)
        glyph(mark,"discord",18)
        local caption=label(center,"Caption","Join server",24,0,96,20,13,Color3.fromRGB(255,255,255))
        links[#links+1]=join.Activated:Connect(function()
            local copy=host.setclipboard or setclipboard or host.toclipboard or toclipboard
            local copied=type(copy)=="function" and pcall(copy,INVITE)
            caption.Text=copied and "\224\184\132\224\184\177\224\184\148\224\184\165\224\184\173\224\184\129\224\184\165\224\184\180\224\184\135\224\184\129\224\185\140\224\185\129\224\184\165\224\185\137\224\184\167" or "GDY87PYt9n"
            task.delay(2,function() if alive then caption.Text="Join server" end end)
        end)
        cards[#cards+1]=card
        holder.Parent=container
        done[container]=true
        pcall(paint,card,nil)
        if latest then task.spawn(function() pcall(paint,card,latest) end) end
        poll()
    end
    local function tabIcons(list)
        local icons,labels={},{}
        for _,node in ipairs(list:GetChildren()) do
            if node.Name=="Icon" and node:IsA("ImageLabel") then icons[#icons+1]=node
            elseif node.Name=="Label" and node:IsA("TextLabel") then labels[#labels+1]=node end
        end
        for _,icon in ipairs(icons) do
            -- a tab that names its own glyph (attribute NCIcon) is never guessed from its row: rows of folded tabs keep stale positions
            local named=icon:GetAttribute("NCIcon")
            if type(named)=="string" and glyphData[18][named] then
                glyph(icon,named,18)
            else
                for _,label in ipairs(labels) do
                    if math.abs(label.Position.Y.Offset-icon.Position.Y.Offset)<=3 then titled(icon,label.Text,18);break end
                end
            end
        end
    end

    local function isR1n(gui)
        if gui~=hub.Gui and gui~=hub.FloatingGui then return false end
        return gui:IsA("ScreenGui") and (gui:GetAttribute("NullCoreRenderer")=="R1n" or gui.Name=="LowyxProjectUI" or gui:FindFirstChild("FloatingToggle")~=nil)
    end
    local pendingNodes={}
    local function decorateNode(node,gui)
        if not node or not node.Parent then return end
        if node.Name=="Section" and node:IsA("Frame") then
            local icon,title=node:FindFirstChild("Icon"),node:FindFirstChild("Title")
            if icon and title and icon:IsA("ImageLabel") then titled(icon,title.Text,16) end
            community(node)
        elseif node:IsA("ImageLabel") or node:IsA("ImageButton") then
            local key=stockFor(node.Image)
            if key then glyph(node,key,node.Size.X.Offset>=18 and 18 or 16) end
            local parent=node.Parent
            if node.Name=="Icon" and parent and parent.Name=="TabList" then
                tabIcons(parent)
            elseif node.Name=="Icon" and parent and parent.Name=="Section" then
                local title=parent:FindFirstChild("Title")
                if title then titled(node,title.Text,16) end
            end
        elseif node.Name=="TabList" and gui then
            tabIcons(node)
        end
    end
    local function decorate(gui)
        local window=gui:FindFirstChild("Window")
        if not window then return end
        local list=window:FindFirstChild("TabList")
        if list then tabIcons(list) end
        for _,node in ipairs(gui:GetDescendants()) do
            if node.Name=="Section" and node:IsA("Frame") then
                local icon,title=node:FindFirstChild("Icon"),node:FindFirstChild("Title")
                if icon and title and icon:IsA("ImageLabel") then titled(icon,title.Text,16) end
                community(node)
            elseif node:IsA("ImageLabel") or node:IsA("ImageButton") then
                local key=stockFor(node.Image)
                if key then glyph(node,key,node.Size.X.Offset>=18 and 18 or 16) end
            end
        end
    end
    local ownScreens={}
    if hub.Gui then ownScreens[#ownScreens+1]=hub.Gui end
    if hub.FloatingGui and hub.FloatingGui~=hub.Gui then ownScreens[#ownScreens+1]=hub.FloatingGui end
    local cancel
    local function flushPending()
        pending=false
        if not alive then return end
        local batch=pendingNodes
        pendingNodes={}
        for i=1,#batch do
            local item=batch[i]
            if item then pcall(decorateNode,item[1],item[2]) end
        end
    end
    local function scan()
        if not alive then return end
        for _,gui in ipairs(ownScreens) do
            pcall(function()
                if gui and gui.Parent and isR1n(gui) then
                    if not screens[gui] then
                        screens[gui]=true
                        links[#links+1]=gui.Destroying:Connect(function()
                            screens[gui]=nil
                            if next(screens)==nil then cancel() end
                        end)
                        links[#links+1]=gui.DescendantAdded:Connect(function(node)
                            if not alive then return end
                            pendingNodes[#pendingNodes+1]={node,gui}
                            if not pending then
                                pending=true
                                task.delay(0.15,flushPending)
                            end
                        end)
                    end
                    decorate(gui)
                end
            end)
        end
    end
    cancel=function()
        if not alive then return end
        alive=false
        table.clear(pendingNodes)
        for _,link in ipairs(links) do pcall(function() link:Disconnect() end) end
        for index=#undo,1,-1 do pcall(undo[index]) end
        table.clear(links);table.clear(undo);table.clear(screens);table.clear(done);table.clear(cards)
        if shared.NullCoreUiPolishCancel==cancel then shared.NullCoreUiPolishCancel=nil end
    end
    shared.NullCoreUiPolishCancel=cancel
    scan()
    return {Destroy=cancel,Map=mapName,Rescan=scan}
end
end)()
    local state,host={},{}
    for _,install in ipairs({installGuiStudio,installUiPolish}) do
        local ok,err=pcall(install,state,host,game,task,{n=0})
        if not ok then warn("[NC HUB GUI] "..tostring(err)) end
    end
    if state.NullCoreGuiStudioLastError then warn("[NC HUB GUI] "..state.NullCoreGuiStudioLastError) end
    return function()
        if state.NullCoreUiPolishCancel then pcall(state.NullCoreUiPolishCancel) end
        if state.NullCoreGuiStudioCancel then pcall(state.NullCoreGuiStudioCancel) end
    end
end

local function createStudio(hub, player, gameName)
    local page=hub:AddTab({Id="Studio",Title="Studio",Icon="dashboard",Order=-100})
    local overview=page:AddSection({Name="Game Overview",Column=1})
    local host=overview:AddCustom({Height=122,Boxed=false})
    hub.MountGameHero(host,{
        gameName=gameName,universeId=game.GameId,placeId=game.PlaceId,
        getModeBadge=function() return "ONLINE" end,
        getSubLine=function() return player.DisplayName end,
        getStatsText=function() return "Place "..tostring(game.PlaceId) end,
    })
    local games=page:AddSection({Name="Supported Games",Column=2})
    hub.MountSupportedGames(games:AddCustom({Height=108,Boxed=false}),game.GameId)
    local actions = page:AddSection({Name="Server & Quick Actions",Column=2})
    return actions, overview:AddParagraph({Name="Current Server",Description=""})
end

local function mountServerActions(hub, player, quick, serverInfo, gameName)
    local teleport = game:GetService("TeleportService")
    local http = game:GetService("HttpService")
    local players = game:GetService("Players")
    local pending
    local lastAction = "Ready"

    local function active()
        return hub.Gui.Parent ~= nil and not hub.NativeWindow._destroyed
    end
    local function refreshServer()
        if active() then
            serverInfo:SetDescription(string.format("%d/%d players  \226\128\162  %s", #players:GetPlayers(), players.MaxPlayers, lastAction))
        end
    end
    local function finish(request, message)
        if pending ~= request then return end
        pending = nil
        if not active() then return end
        lastAction = message
        refreshServer()
        hub:Notify({Text=message})
    end
    local function watch(signal, callback)
        table.insert(hub.NativeWindow._connections, signal:Connect(callback))
    end
    watch(players.PlayerAdded, refreshServer)
    watch(players.PlayerRemoving, function() task.defer(refreshServer) end)
    refreshServer()

    local function jobId(value)
        if type(value) ~= "string" or #value > 128 then return nil end
        local id = value:match("^%s*([%x%-]+)%s*$")
        if not id or #id ~= 36 or id == "00000000-0000-0000-0000-000000000000" then return nil end
        local a,b,c,d,e = id:match("^(%x+)%-(%x+)%-(%x+)%-(%x+)%-(%x+)$")
        if a and #a == 8 and #b == 4 and #c == 4 and #d == 4 and #e == 12 then return id:lower() end
        return nil
    end
    local function findServer(request)
        local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=10"):format(game.PlaceId)
        local cursor = ""
        for _ = 1, 4 do
            local ok, page = pcall(function()
                local body = game:HttpGet(url .. cursor)
                if type(body) ~= "string" or #body > 1048576 then return nil end
                return http:JSONDecode(body)
            end)
            if pending ~= request or not active() then return nil, "Cancelled" end
            if not ok or type(page) ~= "table" or type(page.data) ~= "table" then
                return nil, "Server list unavailable"
            end
            local choices = {}
            for i = 1, math.min(#page.data, 10) do
                local row = page.data[i]
                local id = type(row) == "table" and jobId(row.id)
                if id and id ~= game.JobId:lower() and type(row.playing) == "number"
                    and type(row.maxPlayers) == "number" and row.playing >= 0 and row.playing < row.maxPlayers then
                    table.insert(choices, id)
                end
            end
            if #choices > 0 then return choices[math.random(#choices)] end
            local nextPage = page.nextPageCursor
            if type(nextPage) ~= "string" or nextPage == "" or #nextPage > 2048 then break end
            local nextCursor = "&cursor=" .. http:UrlEncode(nextPage)
            if cursor == nextCursor then break end
            cursor = nextCursor
        end
        return nil, "No other open server found"
    end

    watch(teleport.TeleportInitFailed, function(who, result, _, placeId, options)
        local request = pending
        if not request or not request.target or who ~= player or placeId ~= game.PlaceId then return end
        local failedId = options and options.ServerInstanceId
        if failedId and failedId ~= "" and failedId:lower() ~= request.target then return end
        finish(request, "Teleport failed \226\128\162 " .. result.Name)
    end)
    local function transfer(mode, value)
        if not active() then return end
        if pending then hub:Notify({Text="A server request is already in progress"}) return end
        local target = jobId(value)
        if mode ~= "hop" and not target then
            hub:Notify({Text=mode == "rejoin" and "Current Job ID unavailable" or "Enter a valid Job ID"})
            return
        end
        local request = {}
        pending = request
        task.delay(25, function()
            if pending == request then finish(request, "Server request timed out") end
        end)
        if mode == "hop" then
            lastAction = "Finding a public server\226\128\166"
            refreshServer()
            local reason
            target, reason = findServer(request)
            if not target then finish(request, reason) return end
        end
        if not active() or pending ~= request then return end
        request.target = target
        lastAction = mode == "rejoin" and "Rejoining\226\128\166" or "Joining server\226\128\166"
        refreshServer()
        local ok, err = pcall(function()
            teleport:TeleportToPlaceInstance(game.PlaceId, target, player)
        end)
        if not ok then
            warn("[NC HUB] Teleport failed", err)
            finish(request, "Teleport could not start")
        end
    end

    local function copy(label, text)
        if not text then hub:Notify({Text=label .. " unavailable"}) return end
        local writer = setclipboard or toclipboard
        if type(writer) == "function" then
            local ok, result = pcall(writer, text)
            if ok and result ~= false then hub:Notify({Text=label .. " copied"}) return end
        end
        print("[NC HUB] " .. label .. "\n" .. text)
        hub:Notify({Text="Clipboard unavailable \226\128\162 " .. label .. " printed to console"})
    end
    quick:AddButton({Name="Rejoin Server",Callback=function() transfer("rejoin", game.JobId) end})
    quick:AddButton({Name="Server Hop",Callback=function() transfer("hop") end})
    quick:AddButton({Name="Copy Diagnostic Report",Callback=function()
        local size = hub.Gui.AbsoluteSize
        local lines = {
            "NC HUB / " .. gameName, os.date("!%Y-%m-%d %H:%M:%S UTC"),
            string.format("Place %d | Version %d | Universe %d", game.PlaceId, game.PlaceVersion, game.GameId),
            string.format("Players %d/%d | UI %dx%d", #players:GetPlayers(), players.MaxPlayers, size.X, size.Y),
            "Server action: " .. lastAction,
        }
        if hub.DiagnosticProvider then
            local ok, extra = pcall(hub.DiagnosticProvider)
            if ok and type(extra) == "string" and extra ~= "" then
                table.insert(lines, extra)
            elseif not ok then
                table.insert(lines, "Map diagnostics unavailable")
            end
        end
        hub:CopyDiagnostic(table.concat(lines, "\n"))
    end})
    quick:AddButton({Name="Copy Job ID",Callback=function() copy("Job ID", jobId(game.JobId)) end})
    local destination = quick:AddInput({Name="Job ID",Default="",Placeholder="Paste Job ID\226\128\166"})
    quick:AddButton({Name="Join Job ID",Callback=function()
        transfer("join", destination.Native.TextBox.Text)
    end})
end

function NCHub.new(options)
    options = table.clone(options or {})
    local player = game:GetService("Players").LocalPlayer
    assert(player, "NCHub.new requires a client")
    local name = options.GameName or game.Name
    assert(type(name) == "string" and name ~= "", "GameName must be a non-empty string")
    options.GameName = name
    options.Description = options.Description or options.Subtitle or name
    local hub = createRenderer(options.UsePlayerGui == true)
    hub:CreateWindow(options)
    local quick, serverInfo = createStudio(hub, player, name)
    mountServerActions(hub, player, quick, serverInfo, name)

    function hub:MountCategories(tab, entries)
        local nativeEntries = {}
        for i, entry in ipairs(entries) do
            local section = entry[2].Native
            assert(section and section.Tab == tab.Native, "Category section belongs to another tab")
            nativeEntries[i] = {entry[1], section, caption=entry.caption,
                icon=entry.icon or "Scroll", width=entry.width or 96}
        end
        self.NativeWindow:MountCategories(tab.Native, nativeEntries)
    end

    local unmount = mountAppearance(hub, name)
    hub.Gui.Destroying:Connect(unmount)
    return hub
end

return NCHub

end)()
local hub=NCHub.new({GameName="Mine a Mountain 2",Description="Null Core \194\183 Mountain",
    GuiName="NCHubMountain2",UsePlayerGui=true,SaveSettings=false})
-- CrystalConfig.Rarities 165053-165063, low to high.
local tiers={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Celestial","Divine","Eternal","Secret"}
local autoZone="Highest Free Zone"
-- CrystalConfig.Mutations and ParseMutations, dump lines 165073 and 165143.
local mutationOptions={"Normal","Frost","Fire","Molten","Tidal","Verdant","Arcane","Gilded","Voltaic","Onyx","Aurora","Radiant","Starfall","Void"}
local cfg={mode="Rare Hunt",zone=autoZone,selected={table.unpack(tiers,3)},mutations={},radius=75,threshold=100,reserve=0,returnTrip=true}
local function selected(part)
    if not table.find(cfg.selected,part:GetAttribute("Rarity")) then return false end
    if #cfg.mutations==0 then return true end
    local value=part:GetAttribute("Mutations")
    if type(value)~="string" or not value:find("[^,%s]") then
        return table.find(cfg.mutations,"Normal")~=nil
    end
    for name in value:gmatch("[^,%s]+") do
        if table.find(cfg.mutations,name) then return true end
    end
    return false
end
local function selectionText()
    return #cfg.selected>0 and table.concat(cfg.selected,", ") or "None"
end
local farm=hub:AddTab({Id="farm",Title="Farm",Icon="swords"})
local mining=farm:AddSection({Name="Mining",Column=1})
local live=farm:AddSection({Name="Expedition",Column=2})
local sellTab=hub:AddTab({Id="sell",Title="Sell",Icon="storefront"})
local market=sellTab:AddSection({Name="Crystal Trader",Column=1})
local earnings=sellTab:AddSection({Name="Sales",Column=2})
local upgrades=hub:AddTab({Id="upgrades",Title="Upgrades",Icon="build"})
local shop=upgrades:AddSection({Name="Coin Upgrades",Column=1})
local gear=upgrades:AddSection({Name="Equipment",Column=2})
local running,focused=true,true
local route,trip,target,held,holdUntil
local cooldown=setmetatable({},{__mode="k"})
local stats={sales=0,value=0,upgrades=0}
local function stopWalk()
    local old=route
    route=nil
    if old and old.h.Parent then old.h:Move(Vector3.zero) end
end
local function release()
    local p=held
    held=nil
    if p then pcall(p.InputHoldEnd,p) end
end
local mineConfig,pickController,pickConfig
local gondolaController,gondolaConfig
local hunt={}
local lastLayout
local stationStops={}
local zoneIndices={}
local activeOre
local function stopOre()
    if activeOre then
        activeOre=nil
        pcall(pickController.AutoMine,pickController,nil)
    end
end
local function stopDigging()
    hunt.lastHit=nil
    if hunt.aiming and pickController then
        hunt.aiming=false
        pcall(pickController.TrailerHold,pickController,false)
        pcall(pickController.TrailerAim,pickController,nil)
    end
end
local function stopAction(keepDestination)
    stopOre()
    stopDigging()
    if not keepDestination then hunt={} end
    release()
    stopWalk()
    target=nil
end
local function toggle(section,key,title)
    section:AddToggle({Id=key,Name=title,Default=cfg[key]==true,Callback=function(on)
        cfg[key]=on==true
        if not on then
            if key=="sell" then trip=nil stopAction()
            elseif key=="mine" or (key=="returnTrip" and trip and trip.back) then
                if trip and trip.back then trip=nil end
                stopAction()
            end
        end
    end})
end
local function slider(section,key,title,low,high)
    section:AddSlider({Id=key,Name=title,Min=low,Max=high,Step=1,Default=cfg[key],
        Callback=function(v) cfg[key]=math.clamp(tonumber(v) or cfg[key],low,high) end})
end
local function line(section,name,text)
    return section:AddParagraph({Name=name,Description=text or "Off"})
end
local previous,displayed={},{}
local function report(row,s)
    if running then previous[row]=s end
end
-- A renderer error should never cancel an action or end either worker.
local uiError,lastError
local function render()
    for row,s in pairs(previous) do
        if displayed[row]~=s then
            local ok,err=pcall(function() row:SetDescription(s) end)
            if ok then displayed[row]=s else uiError=tostring(err) end
        end
    end
end

toggle(mining,"mine","Auto Mine")
mining:AddDropdown({Id="mineMode",Name="Mining Mode",Options={"Rare Hunt","Crystals + Terrain","Crystals Only","Terrain Only"},
    Default=cfg.mode,Callback=function(v) cfg.mode=v if not trip then stopAction() end end})
local zoneMenu=mining:AddDropdown({Id="farmZone",Name="Gondola Zone (Rare Hunt)",Options={autoZone},
    Default=autoZone,Callback=function(value)
        if cfg.zone==value then return end
        cfg.zone=value
        if not hunt.ride and not trip then stopAction() end
    end})
mining:AddDropdown({Id="rarities",Name="Target Rarities (Rare Hunt)",Options=tiers,Multi=true,
    Default=table.clone(cfg.selected),Placeholder="Select rarities",Callback=function(values)
        local list={}
        for _,name in ipairs(tiers) do
            if table.find(values,name) then table.insert(list,name) end
        end
        cfg.selected=list
        if cfg.mode=="Rare Hunt" and not trip then stopAction(true) end
    end})
mining:AddDropdown({Id="mutations",Name="Target Mutations (Rare Hunt)",Options=mutationOptions,Multi=true,
    Default={},Placeholder="Any mutation",Callback=function(values)
        cfg.mutations=table.clone(values)
        if cfg.mode=="Rare Hunt" and not trip then stopAction(true) end
    end})
slider(mining,"radius","Crystal Search Radius (studs)",10,250)
line(mining,"Rare Hunt","Dig until a selected crystal appears. Mine the highest selected rarity first, then collect and resume digging.")
local activity=line(live,"Activity","Loading game data")
local bag=line(live,"Backpack","Waiting for capacity")
local balance=line(live,"Coins","\226\128\148")
local current=line(live,"Pickaxe","\226\128\148")
toggle(market,"sell","Auto Sell")
slider(market,"threshold","Sell at Capacity (%)",1,100)
toggle(market,"returnTrip","Walk Back After Sale")
line(market,"Sell All","Sells the entire sellable backpack through the trader. Favorites stay protected by the game.")
local saleStatus=line(earnings,"Trader")
local income=line(earnings,"Session Sales","0 sales")
toggle(shop,"pick","Auto Upgrade Pickaxe")
toggle(shop,"carry","Auto Upgrade Carry Weight")
toggle(shop,"warmth","Auto Upgrade Warmth")
slider(shop,"reserve","Keep Coins",0,100000)
line(shop,"Purchase Order","Buys one affordable upgrade at a time, cheapest first. Pickaxes follow shop order. No Robux purchases.")
local levels=line(gear,"Levels","\226\128\148")
local nextItem=line(gear,"Next Upgrade")
local purchase=line(gear,"Last Action","No upgrades yet")
hub:SelectTab("farm")
hub.DiagnosticProvider=function()
    local summary=table.concat({"Mountain M8 / PlayerGui", "Mine="..tostring(cfg.mine).." / "..cfg.mode.." / "..selectionText(),
        "Mutations: "..(#cfg.mutations>0 and table.concat(cfg.mutations,", ") or "Any"),
        "Gondola zone: "..cfg.zone,
        previous[activity] or "-",previous[bag] or "-",previous[saleStatus] or "-",
        previous[levels] or "-",previous[purchase] or "-", "Last error: "..(lastError or "-"),
        "UI error: "..(uiError or "-")},"\n")
    return (summary:gsub("\226\128\162","/"):gsub("\226\128\148","-"))
end

local links={}
local function bind(signal,fn) table.insert(links,signal:Connect(fn)) end
local function shutdown()
    if not running then return end
    running=false
    stopAction()
    for _,link in ipairs(links) do link:Disconnect() end
end
bind(hub.Gui.Destroying,shutdown)
bind(input.WindowFocusReleased,function() focused=false stopAction() end)
bind(input.WindowFocused,function() focused=true end)
bind(player.CharacterRemoving,function() trip=nil stopAction() end)
local function ready()
    return running and focused and not menu.MenuIsOpen and not input:GetFocusedTextBox()
        and not player:GetAttribute("OnGondola") and not player:GetAttribute("IsFreezing")
end
local function attr(name) return player:GetAttribute(name) end
local function number(x) return type(x)=="number" and x>=0 and x<math.huge end
local crystals,shopConfig,hud
local function remote(name)
    local r=child(child(storage,"Remotes"),name)
    if r and r:IsA("RemoteFunction") then return r end
end

-- Only one route owns MoveTo. Ignore results of paths computed before a target change.
local function walk(h,here,goal,key,now)
    local r=route
    local distance=(goal-here).Magnitude
    if not r or r.key~=key or r.h~=h or (r.goal-goal).Magnitude>5 then
        stopWalk()
        r={key=key,h=h,goal=goal,best=distance,progress=now,nextMove=0,replan=now+0.9}
        route=r
    end
    if distance<r.best-1 then r.best=distance r.progress=now end
    if now-r.progress>10 then stopWalk() return false end
    if now>=r.replan and not r.busy and (not r.points or now-r.progress>2) then
        r.replan=now+3
        r.busy=true
        task.spawn(function()
            local ok,points=pcall(function()
                local path=paths:CreatePath({WaypointSpacing=5})
                path:ComputeAsync(here,goal)
                if path.Status==Enum.PathStatus.Success then return path:GetWaypoints() end
            end)
            if route==r then
                r.busy=false
                if ok and points then r.points=points r.index=2 r.nextMove=0 end
            end
        end)
    end
    local point=r.points and r.points[r.index]
    while point and (point.Position-here).Magnitude<3.5 do
        r.index+=1
        point=r.points[r.index]
        r.nextMove=0
    end
    if now>=r.nextMove then
        r.nextMove=now+0.65
        if point and point.Action==Enum.PathWaypointAction.Jump then h.Jump=true end
        h:MoveTo(point and point.Position or goal)
    end
    return true
end

local function pickaxe(char)
    for _,container in ipairs({char,player:FindFirstChildOfClass("Backpack")}) do
        for _,t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and t:GetAttribute("PickaxeId")~=nil then return t end
        end
    end
end
local function usable(part,folder,now)
    if not part or not folder or part.Parent~=folder or not part:IsA("BasePart")
        or part:GetAttribute("Collected") or part:GetAttribute("Frozen") or (cooldown[part] or 0)>now then return end
    local id,t=part:GetAttribute("MinerId"),part:GetAttribute("MinerT")
    if type(id)=="number" and id~=player.UserId and type(t)=="number" and not part:GetAttribute("Broken")
        and workspace:GetServerTimeNow()-t<3 then return end
    local p=child(part,"CollectPrompt")
    if not p or not p:IsA("ProximityPrompt") or not p.Enabled then return end
    local kg=part:GetAttribute("WeightKg")
    if not number(kg) then return end
    return p,crystals.PickupFor(player,kg)
end
-- AimInput.Point and PickaxeController.findHit, dump lines 164103 and 94293.
local function aimedTerrain(char)
    local camera,head=workspace.CurrentCamera,child(char,"Head")
    if not camera or not head then return false end
    local centered=(camera.CFrame.Position-camera.Focus.Position).Magnitude<1.5
        or input:GetLastInputType().Name:find("Gamepad")
    local point=centered and camera.ViewportSize/2 or input:GetMouseLocation()
    local ray=camera:ViewportPointToRay(point.X,point.Y)
    local filter=RaycastParams.new()
    filter.FilterType=Enum.RaycastFilterType.Exclude
    local ignore={char}
    for _,name in ipairs({"Crystals","DroppedCrystals","PickaxeVFX"}) do
        local folder=child(workspace,name)
        if folder then table.insert(ignore,folder) end
    end
    filter.FilterDescendantsInstances=ignore
    local hit=workspace:Raycast(ray.Origin,ray.Direction*300,filter)
    local delta=(hit and hit.Position or ray.Origin+ray.Direction*60)-head.Position
    if not hit or delta.Magnitude>11 then
        if delta.Magnitude<0.001 then return false end
        hit=workspace:Raycast(head.Position,delta.Unit*11,filter)
    end
    return hit and hit.Instance==workspace.Terrain and hit.Material~=Enum.Material.Water
end
local nextScan,nextSwing,autoSince=0,0,nil
local attempts=setmetatable({},{__mode="k"})
-- TopHUDController.destination 127595, mountain survey 130211, Mining.Zone 170751.
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function exitPosition(stop)
    local exit=stop and stop.exit
    if type(exit)~="table" then return end
    for i=1,3 do
        if type(exit[i])~="number" or not (math.abs(exit[i])<1e5) then return end
    end
    return Vector3.new(exit[1],exit[2],exit[3])
end
-- GondolaController reads Layout and uses the same ride function for Ride and TrailerRide.
local function freeStop(stops,coldLimit,margin,requestedIndex)
    local index,bestAltitude
    for i,stop in ipairs(stops) do
        if (not requestedIndex or i==requestedIndex) and type(stop)=="table"
            and not stop.town and stop.price==0 and number(stop.alt)
            and stop.alt+margin<=coldLimit and (not bestAltitude or stop.alt>bestAltitude) then
            index,bestAltitude=i,stop.alt
        end
    end
    return index
end

local function refreshZones()
    local gondola=child(workspace,"Gondola")
    local layout=gondola and gondola:GetAttribute("Layout")
    if type(layout)~="string" or layout=="" or layout==lastLayout then return end
    local ok,decoded=pcall(http.JSONDecode,http,layout)
    if not ok or type(decoded)~="table" or type(decoded.stops)~="table" then return end
    local options,indices={autoZone},{}
    for i,stop in ipairs(decoded.stops) do
        if type(stop)=="table" and not stop.town and number(stop.alt) then
            local label=string.format("%s [%d]",tostring(stop.name or "Zone"),i)
            table.insert(options,label)
            indices[label]=i
        end
    end
    stationStops,zoneIndices,lastLayout=decoded.stops,indices,layout
    if cfg.zone~=autoZone and not indices[cfg.zone] then cfg.zone=autoZone end
    zoneMenu:SetOptions(options)
    zoneMenu:Set(cfg.zone,true)
end

local function boardGondola(here,now)
    if hunt.ride then
        if now<hunt.ride.retryAt then return "Waiting for gondola departure" end
        hunt.ride=nil
    end
    if hunt.rideUnavailable then return end
    if not gondolaController or not gondolaConfig then return "Waiting for gondola controls" end
    if #stationStops==0 then return "Waiting for gondola stops" end
    local cold=attr("ColdLimit")
    if not number(cold) then cold=workspace:GetAttribute("ColdZoneStart") end
    if not number(cold) then cold=150 end -- GondolaController.coldLimit fallback.
    local requestedIndex=zoneIndices[cfg.zone]
    local index=freeStop(stationStops,cold,gondolaConfig.FREEZE_MARGIN,requestedIndex)
    if not index then
        if cfg.zone~=autoZone then return "Selected zone needs more Warmth or a paid ride" end
        hunt.rideUnavailable=true
        return
    end
    local destination=exitPosition(stationStops[index])
    if not destination then return "Waiting for gondola exit coordinates" end
    if (hunt.rideAttempts or 0)>=3 then
        return "Ride not confirmed after 3 attempts - toggle Auto Mine to retry"
    end
    stopDigging()
    stopWalk()
    hunt.rideAttempts=(hunt.rideAttempts or 0)+1
    hunt.ride={index=index,exit=destination,retryAt=now+8}
    gondolaController:TrailerRide(index)
    return "Boarding free gondola - "..tostring(stationStops[index].name or "Zone")
end

local function entry(h,here,now)
    if not mineConfig then return "Waiting for Shared.Mining" end
    local zone=mineConfig.Zone
    local top=workspace:GetAttribute("MountainTopPos") or zone.center
    local radius=zone.radius
    local delta=flat(top-here)
    if not (radius>4 and delta.Magnitude<1e5) then return "Waiting for mountain layout" end
    if hunt.top~=top then
        stopDigging()
        stopWalk()
        hunt={top=top}
    end
    local outside=flat(here-zone.center).Magnitude>radius-4
    local gondola=child(workspace,"Gondola")
    local town=child(gondola,"TownStation")
    local board=town and town:FindFirstChild("Board",true)
    local atStation=board and board:IsA("BasePart") and (here-board.Position).Magnitude<=18
    local requestedIndex=zoneIndices[cfg.zone]
    local destination=exitPosition(stationStops[requestedIndex])
    if destination and (here-destination).Magnitude<=20 then hunt.arrived=true end
    if atStation and not hunt.arrived then
        local status=boardGondola(here,now)
        if status then return status end
    end
    if not outside and (hunt.arrived or (cfg.zone==autoZone and mineConfig.InZone(here))) then
        hunt.arrived=true
        hunt.warp=nil
        hunt.goal=nil
        return
    end
    stopDigging()
    if cfg.zone~=autoZone and not hunt.arrived then
        if not board or not board:IsA("BasePart") then return "Waiting for gondola station" end
        if not hunt.warp and hud and type(hud.Teleport)=="function" then
            stopWalk()
            hunt.warp=now
            hud:Teleport("Gondola")
            return "Warping to gondola station"
        end
        if hunt.warp and now-hunt.warp<1.4 then return "Arriving at station" end
        if walk(h,here,board.Position,board,now) then return "Walking to gondola station" end
        return "Gondola station path blocked"
    end
    if outside and not hunt.warp and board and board:IsA("BasePart")
        and flat(here-board.Position).Magnitude>15 and flat(board.Position-top).Magnitude<delta.Magnitude
        and hud and type(hud.Teleport)=="function" then
        stopWalk()
        hunt.warp=now
        hud:Teleport("Gondola")
        return "Warping to gondola station"
    end
    if hunt.warp and now-hunt.warp<1.4 then return "Arriving at station" end
    if delta.Magnitude<1 then return "Waiting for mineable ground" end
    if not hunt.goal or flat(here-hunt.goal).Magnitude<4 then
        local distance=math.clamp(flat(here-zone.center).Magnitude-radius+14,12,55)
        local ahead=here+delta.Unit*distance
        local filter=RaycastParams.new()
        filter.FilterType=Enum.RaycastFilterType.Include
        filter.FilterDescendantsInstances={workspace.Terrain}
        local floor=workspace:Raycast(ahead+Vector3.new(0,65,0),Vector3.new(0,-130,0),filter)
        hunt.goal=floor and floor.Position or ahead
    end
    if not walk(h,here,hunt.goal,"mountain",now) then
        hunt.goal=nil
        return "Replanning mountain approach"
    end
    return "Walking to mining zone"
end

local function grade(part)
    return table.find(tiers,part:GetAttribute("Rarity")) or 0
end

-- PickaxeController 95792-95807. Use the game's own aim, swing cooldown and hit checks.
local function excavate(char,h,here,tool,now)
    local head=child(char,"Head")
    if not head or not pickController or not pickConfig then return "Waiting for pickaxe controls" end
    local data=pickConfig.Get(tool:GetAttribute("PickaxeId"),player)
    if not data or not number(data.power) then return "Waiting for pickaxe stats" end
    local delta=flat(hunt.top-here)
    local forward=delta.Magnitude>1 and delta.Unit or Vector3.new(0,0,-1)
    local side=Vector3.new(-forward.Z,0,forward.X)
    local filter=RaycastParams.new()
    filter.FilterType=Enum.RaycastFilterType.Exclude
    local ignored={char}
    for _,name in ipairs({"Crystals","DroppedCrystals","PickaxeVFX"}) do
        local folder=child(workspace,name)
        if folder then table.insert(ignored,folder) end
    end
    filter.FilterDescendantsInstances=ignored
    local offset=hunt.offset or 0
    local angles={0,0.55,-0.55,1,-1}
    local hit
    for i=1,#angles do
        local dir=(forward+side*angles[(offset+i-1)%#angles+1]-Vector3.new(0,0.66,0)).Unit
        local result=workspace:Raycast(head.Position,dir*10,filter)
        if result and result.Instance==workspace.Terrain and result.Material~=Enum.Material.Water
            and mineConfig.InZone(result.Position) then
            local key=mineConfig.KeyAt(result.Position,result.Normal,result.Material)
            if mineConfig.CanBreak(key,data.power) then hit=result break end
        end
    end
    if not hit then
        stopDigging()
        local ahead=here+forward*6
        if not mineConfig.InZone(ahead) then stopWalk() return "No diggable surface in range" end
        if not walk(h,here,ahead,"explore",now) then return "Blocked - check pickaxe power" end
        return "Looking for diggable ground"
    end
    stopWalk()
    if not hunt.lastHit or (hunt.lastHit-hit.Position).Magnitude>1.5 then
        hunt.lastHit,hunt.progress=hit.Position,now
    elseif now-hunt.progress>6 then
        hunt.offset=(offset+1)%#angles
        hunt.progress=now
        stopDigging()
        return "Changing dig direction"
    end
    hunt.aiming=true
    pickController:TrailerAim(hit.Position)
    pickController:TrailerHold(true)
    return "Digging for "..selectionText()
end

local function mine(char,h,here,now)
    if not cfg.mine then return "Idle" end
    local rare=cfg.mode=="Rare Hunt"
    if rare and #cfg.selected==0 then return "Select target rarities first" end
    local folder=child(workspace,"Crystals")
    if activeOre then
        local ore=activeOre.part
        local hp=ore:GetAttribute("HP")
        local miner=ore:GetAttribute("MinerId")
        local minedAt=ore:GetAttribute("MinerT")
        local occupied=type(miner)=="number" and miner~=player.UserId and number(minedAt)
            and workspace:GetServerTimeNow()-minedAt<3
        if not folder or ore.Parent~=folder or not selected(ore) or ore:GetAttribute("Collected")
            or ore:GetAttribute("Frozen") or occupied or (ore.Position-here).Magnitude>cfg.radius then
            stopOre()
            target=nil
        elseif ore:GetAttribute("Broken") or hp==0 then
            stopOre()
            nextScan=0
        elseif now-activeOre.progress>8 then
            stopOre()
            cooldown[ore]=now+12
            target=nil
        else
            if hp~=activeOre.hp then activeOre.hp=hp activeOre.progress=now end
            return "Mining "..ore:GetAttribute("Rarity").." \226\128\162 HP "..tostring(hp)
        end
    end
    if held then
        if now>=holdUntil or not held.Parent or not held.Enabled or not target or not target.Parent
            or target:GetAttribute("Frozen") or target:GetAttribute("Collected")
            or (target.Position-here).Magnitude>held.MaxActivationDistance then
            release()
            if target then
                attempts[target]=(attempts[target] or 0)+1
                cooldown[target]=now+(attempts[target]>=3 and 15 or 1.2)
                if attempts[target]>=3 then attempts[target]=0 end
            end
            target=nil
        end
        return "Collecting crystal"
    end
    if attr("AutoMining") then
        stopDigging()
        stopWalk()
        autoSince=autoSince or now
        return now-autoSince>15 and "Waiting for game mining to finish" or "Mining crystal"
    end
    autoSince=nil
    if rare then
        local travel=entry(h,here,now)
        if travel then return travel end
    end
    local tool=pickaxe(char)
    if not tool then stopWalk() return "Waiting for pickaxe" end
    if tool.Parent~=char then h:EquipTool(tool) return "Equipping pickaxe" end
    local p,fit=usable(target,folder,now)
    if not p or fit~="ok" or (rare and not selected(target)) or (target.Position-here).Magnitude>cfg.radius then
        if target then stopWalk() end
        target,p=nil,nil
    end
    if cfg.mode~="Terrain Only" and not target and folder and now>=nextScan then
        nextScan=now+0.45
        local best,rank=cfg.radius,-1
        local noRoom=false
        for _,part in ipairs(folder:GetChildren()) do
            if part:IsA("BasePart") then
                local gap=(part.Position-here).Magnitude
                local tier=rare and grade(part) or 0
                if gap<=cfg.radius and (not rare or selected(part)) and (tier>rank or tier==rank and gap<=best) then
                    local prompt,reason=usable(part,folder,now)
                    if prompt and reason=="ok" then
                        best,target,p,rank=gap,part,prompt,tier
                    elseif reason=="noRoom" then noRoom=true end
                end
            end
        end
        if not target and noRoom and cfg.sell and (attr("CarriedKg") or 0)>0 then
            return "Not enough room",true
        end
    end
    if target and p then
        stopDigging()
        local gap=(target.Position-here).Magnitude
        local label=target:GetAttribute("Rarity") or "crystal"
        if gap>p.MaxActivationDistance then
            if not walk(h,here,target.Position,target,now) then cooldown[target]=now+20 target=nil end
            return string.format("Approaching %s \226\128\162 %.0f studs",label,gap)
        end
        stopWalk()
        -- PickaxeController.AutoMine (95799) stops on break. CollectPrompt handles the drop.
        local hp=target:GetAttribute("HP")
        if rare and number(hp) and hp>0 and not target:GetAttribute("Broken")
            and pickController and type(pickController.AutoMine)=="function" then
            activeOre={part=target,hp=hp,progress=now}
            pickController:AutoMine(target)
            return "Mining "..label
        end
        if not number(p.HoldDuration) or p.HoldDuration>15 then return "Waiting for prompt" end
        held,holdUntil=p,now+p.HoldDuration+0.08
        p:InputHoldBegin()
        return "Collecting "..label
    end
    if rare then return excavate(char,h,here,tool,now) end
    stopWalk()
    if cfg.mode=="Crystals Only" then return "Looking for nearby crystals" end
    if input:GetLastInputType()==Enum.UserInputType.Touch then return "Terrain needs mouse \226\128\162 use Crystals Only" end
    if not aimedTerrain(char) then
        return "Aim at terrain within 11 studs"
    end
    if now>=nextSwing and tool.Enabled then
        nextSwing=now+0.25
        tool:Activate()
        tool:Deactivate()
    end
    return "Digging aimed terrain"
end
local function beginSale(here)
    stopAction()
    trip={origin=cfg.mine and here or nil,attempts=0,nextTry=0}
end
local function handleTrip(char,h,here,now,kg)
    local job=trip
    if job.back then
        if not cfg.mine or not cfg.returnTrip or (job.origin-here).Magnitude<=6 then
            stopWalk()
            trip=nil
            return "Sale trip complete"
        end
        if not walk(h,here,job.origin,job,now) then
            trip=nil
            return "Return route blocked"
        end
        return "Returning to mining area"
    end
    if job.waitKg then
        if kg~=job.waitKg or now>=job.deadline then
            if job.origin and cfg.returnTrip and cfg.mine and cfg.mode~="Rare Hunt" then job.back=true else trip=nil end
        end
        return "Confirming backpack"
    end
    if kg<=0 then stopWalk() trip=nil return "Backpack empty" end
    if job.blockedKg then
        if kg~=job.blockedKg or attr("SellableValue")~=job.blockedValue then trip=nil end
        return "No sellable crystals"
    end
    if now<job.nextTry then return "Waiting for trader" end
    local trader=child(child(child(workspace,"Map"),"SellSection"),"Trader")
    local root=child(trader,"HumanoidRootPart")
    local prompt=child(child(root,"TalkAttachment"),"TalkPrompt")
    local range=prompt and prompt.MaxActivationDistance or 8
    if not root or (root.Position-here).Magnitude>math.clamp(range,4,9) then
        if hud and type(hud.Teleport)=="function" and job.attempts<2 then
            job.attempts+=1
            job.nextTry=now+2.5
            stopWalk()
            hud:Teleport("Sell")
        elseif root then
            if not walk(h,here,root.Position,trader,now) then job.nextTry=now+6 end
        else
            return "Waiting for trader to load"
        end
        return "Going to crystal trader"
    end
    stopWalk()
    local r=remote("SellCrystals")
    if not r then return "SellCrystals unavailable" end
    if not ready() or not cfg.sell or player.Character~=char then return "Paused" end
    job.nextTry=now+5
    local ok,result=pcall(r.InvokeServer,r,"sell")
    if not running then return "Stopped" end
    if ok and type(result)=="table" and result.ok then
        stats.sales+=1
        stats.value+=tonumber(result.value) or 0
        report(income,string.format("%d sales \226\128\162 %s coins",stats.sales,tostring(stats.value)))
        report(saleStatus,"Sold \226\128\162 +"..tostring(result.value or 0))
        job.waitKg,job.deadline=kg,os.clock()+3
        return "Sale confirmed"
    end
    local reason=ok and type(result)=="table" and result.reason or "No confirmation"
    if reason=="favorites" or reason=="empty" or reason=="nothing" then
        job.blockedKg,job.blockedValue=kg,attr("SellableValue")
    end
    report(saleStatus,"Trader \226\128\162 "..tostring(reason))
    return "Sale not confirmed"
end

-- Pickaxes.Order contains the progression items. ShopConfig also appends the Titan pass.
local function pickPlan(catalog,ownedText,equipped)
    if type(ownedText)~="string" or type(equipped)~="string" or equipped=="Titan" then return end
    local owned,highest,current={},0,nil
    for id in ownedText:gmatch("[^,]+") do owned[id]=true end
    for i,item in ipairs(catalog) do
        if item.id==equipped then current=i end
        if item.id~="Titan" and owned[item.id] then highest=i end
    end
    if not current then return end
    if highest>current then
        return {key="pick",command="equip",arg=catalog[highest].id,cost=0}
    end
    local nextPick=catalog[current+1]
    if nextPick and nextPick.id~="Titan" and type(nextPick.id)=="string" and number(nextPick.price) and nextPick.price>0 then
        return {key="pick",command="buy",arg=nextPick.id,cost=nextPick.price}
    end
end
local function gearPlan(key,id,level,info)
    if number(level) and level>=1 and level%1==0 and info and type(info.cost)=="function"
        and (not info.max or level<info.max) then
        local price=info.cost(level)
        if number(price) and price>0 then
            return {key=key,command="upgrade",arg=id..":1",cost=price,level=level,attribute=id.."Level"}
        end
    end
end
local pending,blocked=nil,{}
local function confirmed(plan)
    if plan.command=="equip" then return attr("EquippedPickaxe")==plan.arg end
    if plan.command=="buy" then
        return table.find(string.split(attr("OwnedPickaxes") or "",","),plan.arg)~=nil
    end
    return (attr(plan.attribute) or 0)>plan.level
end
local function upgradeStep()
    local coins,carry,warmth=attr("Coins"),attr("CarryLevel"),attr("WarmthLevel")
    report(levels,string.format("Carry %s \226\128\162 Warmth %s",tostring(carry or "\226\128\148"),tostring(warmth or "\226\128\148")))
    local now=os.clock()
    if pending then
        if confirmed(pending) then
            stats.upgrades+=1
            blocked[pending.key]=nil
            report(purchase,"Confirmed \226\128\162 "..pending.arg)
            pending=nil
        elseif now<pending.deadline then return
        else
            blocked[pending.key]=now+12
            report(purchase,"No change confirmed \226\128\162 "..pending.arg)
            pending=nil
        end
    end
    if not (cfg.pick or cfg.carry or cfg.warmth) then report(nextItem,"Off") return end
    if not ready() or not shopConfig or not number(coins) then report(nextItem,"Waiting for shop data") return end
    if trip or held or attr("AutoMining") then report(nextItem,"Waiting for current action") return end
    local best
    local function consider(plan)
        if plan and (blocked[plan.key] or 0)<=now and (not best or plan.cost<best.cost) then best=plan end
    end
    if cfg.pick then consider(pickPlan(shopConfig.Pickaxes,attr("OwnedPickaxes"),attr("EquippedPickaxe"))) end
    if cfg.carry then consider(gearPlan("carry","Carry",carry,shopConfig.Carry)) end
    if cfg.warmth then consider(gearPlan("warmth","Warmth",warmth,shopConfig.Warmth)) end
    if not best then report(nextItem,"Maxed, unavailable or cooling down") return end
    report(nextItem,best.arg.." \226\128\162 "..tostring(best.cost).." coins")
    if best.cost>0 and coins-best.cost<cfg.reserve then return end
    local r=remote("Shop")
    if not r then report(purchase,"Shop unavailable") return end
    if not cfg[best.key] or not ready() then return end
    blocked[best.key]=now+5
    local ok,accepted,reason=pcall(r.InvokeServer,r,best.command,best.arg)
    if ok and accepted==true then
        best.deadline=os.clock()+5
        pending=best
        report(purchase,"Checking \226\128\162 "..best.arg)
    else
        blocked[best.key]=os.clock()+12
        report(purchase,best.arg.." \226\128\162 "..tostring(ok and reason or "No confirmation"))
    end
end

local function tick()
    local char=player.Character
    local root=child(char,"HumanoidRootPart")
    local h=char and char:FindFirstChildOfClass("Humanoid")
    if hunt.ride and root and h and h.Health>0 then
        if attr("OnGondola")==true or (gondolaController and gondolaController:Riding()) then
            hunt.ride.started=true
            return "Riding gondola to mining zone"
        end
        if (root.Position-hunt.ride.exit).Magnitude<=20 then
            local requestedIndex=zoneIndices[cfg.zone]
            hunt.arrived=cfg.zone==autoZone or requestedIndex==hunt.ride.index
            hunt.ride=nil
            hunt.rideAttempts=nil
        elseif hunt.ride.started and os.clock()>=hunt.ride.retryAt then
            hunt.ride=nil
        end
    end
    if not ready() or not root or not h or h.Health<=0 or h.SeatPart or root.Anchored then
        stopAction()
        return "Paused"
    end
    if not crystals then return "Waiting for CrystalConfig" end
    local kg,capacity=attr("CarriedKg") or 0,crystals.CapacityOf(player)
    if not number(kg) or not capacity or capacity<=0 then return "Waiting for backpack" end
    report(bag,string.format("%.1f / %.1f kg",kg,capacity))
    report(balance,tostring(attr("Coins") or 0))
    report(current,tostring(attr("EquippedPickaxe") or "\226\128\148"))
    local here=root.Position
    if not trip then
        if not cfg.sell then report(saleStatus,"Off")
        elseif kg>0 and kg+1e-6>=capacity*cfg.threshold/100 then beginSale(here)
        else report(saleStatus,"Waiting for "..cfg.threshold.."% capacity") end
    end
    if trip then return handleTrip(char,h,here,os.clock(),kg) end
    if kg+1e-6>=capacity then stopAction() return "Backpack full" end
    local message,noRoom=mine(char,h,here,os.clock())
    if noRoom then beginSale(here) end
    return message
end

local function worker(fn,row,delay)
    task.spawn(function()
        while running do
            local ok,message=xpcall(fn,function(err)
                local lineNo=debug and debug.info and debug.info(2,"l")
                return tostring(err)..(lineNo and " (line "..lineNo..")" or "")
            end)
            if not ok then
                lastError=tostring(message)
                if row==activity then pcall(stopAction) end
            end
            if message then report(row,tostring(message)) end
            task.wait(ok and delay or 2)
        end
    end)
end
task.spawn(function()
    while running and not crystals do
        crystals=module(storage:FindFirstChild("Shared"),"CrystalConfig")
        if not crystals then task.wait(2) end
    end
end)
task.spawn(function()
    while running and not shopConfig do
        shopConfig=module(storage:FindFirstChild("Shop"),"ShopConfig")
        if not shopConfig then task.wait(2) end
    end
end)
task.spawn(function()
    while running and not hud do
        hud=module(child(child(child(player,"PlayerScripts"),"ClientBootstrap"),"Controllers"),"TopHUDController")
        if not hud then task.wait(3) end
    end
end)
task.spawn(function()
    while running do
        render()
        pcall(refreshZones)
        task.wait(0.25)
    end
end)
task.spawn(function()
    while running and not (pickController and mineConfig and pickConfig) do
        local shared=child(storage,"Shared")
        mineConfig=mineConfig or module(shared,"Mining")
        pickConfig=pickConfig or module(shared,"Pickaxes")
        local controllers=child(child(child(player,"PlayerScripts"),"ClientBootstrap"),"Controllers")
        pickController=pickController or module(controllers,"PickaxeController")
        if not (pickController and mineConfig and pickConfig) then task.wait(3) end
    end
end)
task.spawn(function()
    while running and not (gondolaController and gondolaConfig) do
        local controllers=child(child(child(player,"PlayerScripts"),"ClientBootstrap"),"Controllers")
        local controller=gondolaController or module(controllers,"GondolaController")
        local config=gondolaConfig or module(child(storage,"Shared"),"GondolaConfig")
        if controller and type(controller.TrailerRide)=="function" and type(controller.Riding)=="function" then
            gondolaController=controller
        end
        if config and number(config.FREEZE_MARGIN) then gondolaConfig=config end
        if not (gondolaController and gondolaConfig) then task.wait(3) end
    end
end)
worker(tick,activity,0.06)
worker(upgradeStep,purchase,0.9)


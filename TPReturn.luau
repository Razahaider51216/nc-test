-- ClientRuntimeV9 Run_20261222_223837_1. Client scripts only. No server build ID.
local Build = {
    place = 86473586185495,
    curtainLimit = 52, -- 0036 FruitRun.home, studs along curtain
    gateDistance = 6, -- extra walking distance inside the lobby
    returnDistance = 24, -- fruit return landing on the forest side, in studs
    bagWait = 4, -- uncalibrated replication timeout
    inset = 4, -- uncalibrated lobby margin in studs
    streamWait = 2, hold = 1.2, -- native-southerner jump / World.teleport

    reach = 12, cooldown = 0.35, -- 0732 Trees
    fruitEgg = { -- 0716 Fruits.Level -> Eggs.Zone, checked against 0732 Trees.Zones.Fruit
        ["Apple"]="Orchard",
        ["Banana"]="Seaside",
        ["Strawberry"]="Petal",
        ["Grapes"]="Vineyard",
        ["Blackberry"]="Thornwood",
        ["Pear"]="Sakura",
        ["Mango"]="LostIdol",
        ["Pepper"]="Canyon",
        ["Pineapple"]="Lagoon",
        ["Watermelon"]="Harvest",
        ["Dragonfruit"]="Dragonfire",
        ["Golden Apple"]="Sanctum",
        ["Golden Pepper"]="Cloudspire",
        ["Starfruit"]="Starfall",
        ["Durian"]="Imperial",
        ["Crystal Pomegranate"]="Crystal",
        ["Spirit Plum"]="Spirit",
        ["Storm Cherry"]="Thunder",
        ["Coral Kiwi"]="Coral",
        ["Ember Fig"]="Ember",
        ["Frost Peach"]="Glacier",
        ["Star Coconut"]="Nova",
        ["Brass Acorn"]="Steam",
        ["Neon Avocado"]="Neon",
        ["Iron Pinecone"]="Mecha",
        ["Plasma Lemon"]="Cyber",
        ["Zero-G Melon"]="Orbit",
        ["Quantum Berry"]="Quantum",
    },
    eggTier = { -- 0716 Config.Eggs: Key -> From
        Orchard="Common",
        Seaside="Uncommon",
        Petal="Uncommon",
        Vineyard="Rare",
        Thornwood="Rare",
        Sakura="Epic",
        LostIdol="Epic",
        Canyon="Legendary",
        Lagoon="Legendary",
        Harvest="Mythic",
        Dragonfire="Mythic",
        Sanctum="Secret",
        Cloudspire="Secret",
        Starfall="Supreme",
        Imperial="Celestial",
        Crystal="Celestial",
        Spirit="Celestial",
        Thunder="Celestial",
        Coral="Celestial",
        Ember="Celestial",
        Glacier="Celestial",
        Nova="Celestial",
        Steam="Celestial",
        Neon="Celestial",
        Mecha="Celestial",
        Cyber="Celestial",
        Orbit="Celestial",
        Quantum="Celestial",
    },
    zones = { -- 0732 Trees.Zones, indexed by 0111 ZoneBanner.Zone
        "Apple Orchard",
        "Banana Beach",
        "Strawberry Garden",
        "Grape Vineyard",
        "Bramble Woods",
        "Zen Garden",
        "Mango Jungle",
        "Pepper Canyon",
        "Pineapple Island",
        "Watermelon Farm",
        "Dragon Volcano",
        "Golden Temple",
        "Sky Kingdom",
        "Starfall Orchard",
        "Celestial Palace",
        "Crystal Roots",
        "Spirit Forest",
        "Thunder Peaks",
        "Abyssal Reef",
        "Ember Wastes",
        "Frozen Throne",
        "Cosmic Gate",
        "Steam Factory",
        "Neon City",
        "Mecha Fortress",
        "Cyber Lab",
        "Orbital Station",
        "Quantum Core",
    },
    tiers = {"All","Common","Uncommon","Rare","Epic","Legendary","Mythic","Secret","Supreme","Celestial","Cosmic"},
    mutations = {"All","Normal","Shiny","Wet","Bloom","Electric","Chocolate","Gold","Toxic","Candy Cane","Diamond","Rainbow","Volcanic","Dark Matter","Frozen","Void","Astral","Nebula","Divine","Glitched","Chestnut"}, -- 0716 Config
    free = {{70,170,245},{240,95,80}}, -- 0751 Config
}
local function selection(values)
    local result=table.clone(values)
    if result[#result]=="All" then return {"All"} end
    local all=table.find(result,"All")
    if all then table.remove(result,all) end
    if #result==0 then return {"All"} end
    return result
end
local function includes(values,value)
    if type(values)=="string" then return values=="All" or values==value end
    return values[1]=="All" or table.find(values,value)~=nil
end

local function matchesFruit(name,mutation,wanted,status)
    if wanted[1]~="All" then
        local key=Build.fruitEgg[name]
        if not key or not includes(wanted,Build.eggTier[key]) then return false end
    end
    if status[1]=="All" then return true end
    if type(mutation)~="string" or #mutation>512 then return false end
    if mutation=="" then mutation="Normal" end
    for part in string.gmatch(mutation,"[^+]+") do
        if includes(status,part) then return true end
    end
    return false
end
local function freePop(label, price, colorIndex)
    if price or not Build.free[colorIndex] then return false end
    local n = tonumber(string.match(label:gsub("×","x"), "^x(%d+%.?%d*)$"))
    return n ~= nil and ((colorIndex == 1 and n >= 1.5 and n <= 2.5) or (colorIndex == 2 and n == 5))
end

-- CLIENT
assert(game.PlaceId == Build.place, "NC HUB: unsupported PlaceId")
local player = game:GetService("Players").LocalPlayer
local gui = player:WaitForChild("PlayerGui",15)
local input = game:GetService("UserInputService")
local tags = game:GetService("CollectionService")
local menu = game:GetService("GuiService")
local function child(obj,name)
    return obj and obj:FindFirstChild(name)
end
assert(gui and child(game:GetService("ReplicatedStorage"),"EggGame"), "EggGame unavailable")
-- Native Southerner GUI • Main/native-southerner.lua
local hub = (function()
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

local LOGO_URL = "https://devil-hub.dev/null-core.png"
local LOGO_FILE = "NullCore_Logo_20261130.png"
local LOGO_VERSION = "null-core-20261130"
local LOGO_BYTES = 221166
local LOGO_MAGIC = "\137PNG\r\n\26\n"
local logoFetching = false
local logoListeners = {}

local function isUsableLocalAsset(value)
    return type(value) == "string" and value ~= "" and not value:match("^https?://")
end

local function isValidLogoBytes(bytes)
    return type(bytes) == "string" and #bytes == LOGO_BYTES and bytes:sub(1, 8) == LOGO_MAGIC
end

local function fetchLogoBytes(env)
    local okGet, res = pcall(function() return game:HttpGet(LOGO_URL) end)
    if okGet and isValidLogoBytes(res) then return res end
    local reqFn = (type(env) == "table" and (env.request or env.http_request or env.httprequest))
        or request or http_request or httprequest
    if not reqFn and type(env) == "table" then
        for _, ns in ipairs({ "http", "syn", "fluxus" }) do
            local tbl = env[ns]
            if type(tbl) == "table" and type(tbl.request) == "function" then reqFn = tbl.request break end
        end
    end
    if type(reqFn) == "function" then
        local okReq, resp = pcall(reqFn, { Url = LOGO_URL, Method = "GET" })
        if okReq and type(resp) == "table" then
            local body = resp.Body or resp.body or resp.ResponseBody
            if isValidLogoBytes(body) then return body end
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
        if type(checker) == "function" then
            local okEx, exists = pcall(checker, LOGO_FILE)
            assert(okEx and exists, "Cached logo missing")
        end
        local bytes = reader(LOGO_FILE)
        assert(isValidLogoBytes(bytes), "Cached logo invalid")
        local value = custom(LOGO_FILE)
        assert(isUsableLocalAsset(value), "Invalid custom asset")
        return value
    end)
    if ok and isUsableLocalAsset(asset) then
        if type(env) == "table" then
            env.NullCoreLogoAsset = asset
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

function Library.new(config)
    config = type(config) == "table" and config or {}
    local self = setmetatable({}, Library)
    self._connections = {}
    self._destroyed = false
    self.Notifications = {}
    self._notificationId = 0

    local guiParent = nil
    if type(gethui) == "function" then
        local okHui, hui = pcall(gethui)
        if okHui and hui then guiParent = hui end
    end
    if not guiParent then
        guiParent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    for _, prevName in ipairs({ "NullCoreR1n", "NullCoreCrusadersR1n", "LowyxProjectUI", "NullCoreFloat" }) do
        local previous = guiParent:FindFirstChild(prevName)
        if previous then previous:Destroy() end
    end

    local screenGui = make("ScreenGui", {
        Name = "LowyxProjectUI",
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
        Name = "NullCoreFloat",
        DisplayOrder = 1000000,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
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
        Color = Color3.fromRGB(70, 210, 245),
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
        TextColor3 = Color3.fromRGB(104, 210, 255),
        TextSize = 11,
        Visible = true,
        ZIndex = 102,
    }, floatingButton)
    applyLogoToTarget(ncLogo, ncFloatingFallback)
    -- Pill content, left to right: logo, status line, blue dot, FPS / ping.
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
        BackgroundColor3 = Color3.fromRGB(56, 170, 255),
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
        Text = "-- FPS · --ms",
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
        Color = Color3.fromRGB(70, 210, 245),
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
        Position = UDim2.fromOffset(159, 38),
        Size = UDim2.fromOffset(623, 473),
        ZIndex = 1,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, content)

    local topbar = make("Frame", {
        Name = "Topbar",
        Active = true,
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(782, 38),
        ZIndex = 2,
    }, panel)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, topbar)

    local searchContainer = make("Frame", {
        Name = "SearchContainer",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.68,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.fromOffset(8, 46),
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
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 8),
    }, searchBar)

    -- Profile card: pinned to the bottom of the sidebar, below the scrollable tab list. Shows the player's
    -- avatar with an online dot, their username, the host executor (identifyexecutor is the standard UNC
    -- function; absence just shows "Unknown Executor") and, when a map reports one, the Free/Premium tier.
    local profileCard = make("Frame", {
        Name = "ProfileCard",
        BackgroundColor3 = Color3.fromRGB(26, 26, 26),
        BackgroundTransparency = 0.45,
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
        Transparency = 0.55,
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
        BackgroundColor3 = Color3.fromRGB(35, 209, 96),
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
        BackgroundColor3 = Color3.fromRGB(111, 213, 255),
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
        TextColor3 = Color3.fromRGB(111, 213, 255),
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
    }, profileTier)
    -- tier -> {color, pill width, icon}. Same colors and icons the ACX header badge used.
    local PROFILE_TIERS = {
        FREE = {Color3.fromRGB(111, 213, 255), 58, "rbxassetid://112013913867836"},
        PREMIUM = {Color3.fromRGB(255, 210, 100), 84, "rbxassetid://105103561540296"},
        VERIFYING = {Color3.fromRGB(160, 170, 185), 76, ""},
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
        Position = UDim2.fromOffset(0, 78),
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
        Position = UDim2.fromOffset(12, 7),
        ScaleType = Enum.ScaleType.Fit,
        Size = UDim2.fromOffset(24, 24),
        ZIndex = 5,
    }, topbar)
    make("UICorner", {CornerRadius = UDim.new(0, 5)}, headerLogo)
    local headerFallback = make("TextLabel", {
        Name = "NCHeaderLogoFallback",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Font = Enum.Font.GothamBold,
        Text = "NC",
        TextColor3 = Color3.fromRGB(104, 210, 255),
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
        Position = UDim2.fromOffset(44, 7),
        Size = UDim2.fromOffset(490, 24),
        Text = tostring(config.Title or "NC HUB"),
        TextColor3 = COLORS.Title,
        TextSize = 18,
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
        Size = UDim2.new(1, -104, 1, 0),
        ZIndex = 4,
    }, topbar)

    local function fitScale()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
        local fits = math.min(viewport.X * 0.9 / 782, viewport.Y * 0.85 / 511)
        return math.clamp(fits, 0.1, 2)
    end
    self.Scale = fitScale()
    self._scaled = {}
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
    local DRAG_BLUE = Color3.fromRGB(150, 210, 255)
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
                delta = type(delta) == "number" and delta or 0
                frames += 1
                frameTime += delta
                if frameTime >= 0.5 then
                    pillStats.Text = string.format("%d FPS · %sms", math.floor(frames / frameTime + 0.5), readPing())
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
                Color = Color3.fromRGB(70, 210, 245),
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

    table.insert(self._connections, icons.Discord.Activated:Connect(function()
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
    end))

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
        for object in pairs(self._scaled) do
            if object.Parent then
                object.Scale = scale
            else
                self._scaled[object] = nil
            end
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
        BackgroundTransparency = 1,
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
        Position = UDim2.fromOffset(2, 5),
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
        Position = UDim2.fromOffset(26, 1),
        Size = UDim2.fromOffset(width - 27, 24),
        Text = tostring(config.Title or "Section"),
        TextColor3 = Color3.fromRGB(176, 176, 176),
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
        Padding = UDim.new(0, 8),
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
    local spacing = math.max(0, visibleCount - 1) * 8
    section.ComponentsHeight = total
    section.Container.Size = UDim2.fromOffset(width, total + spacing)
    section.Height = 30 + total + spacing
    if not section._animatingZero then
        section.Frame.Size = UDim2.fromOffset(width, section.Height)
    end
end

function Library:_CreateComponentBox(section, height, name)
    height = math.clamp(tonumber(height) or 36, 34, 140)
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
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, card)
    local stroke = make("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color3.fromRGB(38, 38, 38),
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

    local card, stroke = self:_CreateComponentBox(section, 36, "Toggle")

    local title = make("TextLabel", {
        Name = "Title",
        BackgroundTransparency = 1,
        FontFace = Font.new(
            "rbxasset://fonts/families/Roboto.json",
            Enum.FontWeight.Medium,
            Enum.FontStyle.Normal
        ),
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -70, 0, 20),
        Text = tostring(config.Title or config.Text or "Toggle"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
    }, card)

    local offColor = Color3.fromRGB(82, 82, 82)
    local onColor = Color3.fromRGB(72, 168, 98)
    local track = make("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = offColor,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(38, 20),
        ZIndex = 6,
    }, card)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, track)

    local knob = make("Frame", {
        Name = "Knob",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(14, 14),
        ZIndex = 7,
    }, track)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
    local knobShadow = make("UIShadow", {
        Name = "UIShadow",
        BlurRadius = UDim.new(0, 6),
        Color = Color3.new(0, 0, 0),
        Enabled = true,
        Inset = false,
        Mode = "Shape",
        Offset = UDim2.fromOffset(1, 1),
        ShowBehindParent = true,
        Spread = UDim2.fromOffset(0, 0),
        Transparency = 0.72,
        ZIndex = -1,
    }, knob)

    local knobCenter = make("Frame", {
        Name = "Center",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(6, 6),
        ZIndex = 8,
    }, knob)
    make("UICorner", {CornerRadius = UDim.new(0, 2)}, knobCenter)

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
        Knob = knob,
        KnobCenter = knobCenter,
        KnobShadow = knobShadow,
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
        table.insert(self._tweens, tween(knob, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
            Position = value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
        }))
        table.insert(self._tweens, tween(knobCenter, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, {
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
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
    local card, stroke = self:_CreateComponentBox(section, 36, "Slider")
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
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.fromOffset(126, 20),
        Text = tostring(config.Title or config.Text or "Slider"),
        TextColor3 = Color3.fromRGB(190, 190, 190),
        TextSize = 14,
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
        Position = UDim2.new(0, 166, 0.5, 0),
        Size = UDim2.fromOffset(82, 10),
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
        Position = UDim2.fromOffset(246, 7),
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
        Size = UDim2.fromOffset(5, 18),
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
        Position = UDim2.fromOffset(158, 0),
        Size = UDim2.fromOffset(96, 36),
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

function Library:CreateDropdown(section, config)
    assert(type(section) == "table" and section.Container, "CreateDropdown expects a section component")
    assert(type(config) == "table", "CreateDropdown expects a configuration table")
    assert(not self._destroyed, "Cannot create a dropdown after the UI is destroyed")

    local window = self
    local multi = config.Multi == true
    local ROW, MAX_LIST = 29, 232
    local card, stroke = self:_CreateComponentBox(section, 36, "Dropdown")

    local title = make("TextLabel", {
        Name = "Title", BackgroundTransparency = 1, FontFace = regularFont(Enum.FontWeight.Medium),
        Position = UDim2.fromOffset(12, 8), Size = UDim2.fromOffset(112, 20),
        Text = tostring(config.Title or config.Text or "Dropdown"),
        TextColor3 = Color3.fromRGB(190, 190, 190), TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 7,
    }, card)
    local summary = make("TextLabel", {
        Name = "Summary", BackgroundTransparency = 1, FontFace = regularFont(),
        Position = UDim2.fromOffset(126, 8), Size = UDim2.fromOffset(132, 20),
        Text = "None", TextColor3 = Color3.fromRGB(122, 122, 122), TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 7,
    }, card)
    local arrow = make("Frame", {
        Name = "Arrow", BackgroundTransparency = 1,
        Position = UDim2.fromOffset(264, 11), Size = UDim2.fromOffset(14, 14), ZIndex = 7,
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
        Size = UDim2.fromOffset(292, 0), Visible = false, ZIndex = 100,
    }, self.ScreenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, popup)
    self._scaled[make("UIScale", {Scale = self.Scale}, popup)] = true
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
        Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(280, 26), Text = "",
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
        Callback = config.Callback, Placeholder = config.Placeholder, _popupGeneration = 0,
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

    function component:SetOptions(options)
        rebuild(options)
        for index = #selected, 1, -1 do
            if not lookup[selected[index]] then table.remove(selected, index) end
        end
        for _, name in ipairs(selected) do paintRow(name) end
        updateSummary()
        if self.Open then
            popup.Size = UDim2.fromOffset(292, popupHeight)
        end
    end
    component.Refresh = component.SetOptions

    local function popupPosition(gap)
        local absolute = card.AbsolutePosition
        local y = absolute.Y + card.AbsoluteSize.Y + (gap or 6)
        local camera = workspace.CurrentCamera
        local viewportHeight = camera and camera.ViewportSize.Y or 10000
        local scaledHeight = popupHeight * window.Scale
        if y + scaledHeight > viewportHeight then y = absolute.Y - scaledHeight - (gap or 6) end
        return UDim2.fromOffset(absolute.X, y)
    end

    function component:SetOpen(open)
        open = open == true
        if self.Open == open then return end
        self.Open = open
        self._popupGeneration += 1
        local generation = self._popupGeneration
        if open then
            search.Text = ""
            applyFilter()
            popup.Visible = true
            popup.Position = popupPosition(2)
            popup.Size = UDim2.fromOffset(292, 0)
            popup.BackgroundTransparency = 1
            tween(popup, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {
                Position = popupPosition(6), Size = UDim2.fromOffset(292, popupHeight), BackgroundTransparency = 0,
            })
            tween(popupStroke, 0.24, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = 0.55})
            tween(popupShadow, 0.28, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, {Transparency = 0.5})
            tween(arrow, 0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Rotation = 180})
            return
        end
        search:ReleaseFocus()
        tween(popup, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In, {
            Position = popupPosition(2), Size = UDim2.fromOffset(292, 0), BackgroundTransparency = 1,
        })
        tween(popupStroke, 0.18, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {Transparency = 1})
        tween(popupShadow, 0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In, {Transparency = 1})
        tween(arrow, 0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, {Rotation = 0})
        task.delay(0.24, function()
            if not window._destroyed and component._popupGeneration == generation and not component.Open then
                popup.Visible = false
            end
        end)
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
    table.insert(self._connections, UserInputService.InputBegan:Connect(function(input)
        if not component.Open then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local point = Vector2.new(input.Position.X, input.Position.Y)
        if not pointInside(card, point) and not pointInside(popup, point) then component:SetOpen(false) end
    end))
    table.insert(self._connections, card:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
        if component.Open then popup.Position = popupPosition(6) end
    end))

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
        self._ncFloatingStroke.Color = minimized and Color3.fromRGB(85, 85, 85) or Color3.fromRGB(70, 210, 245)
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

getgenv().LowyxUILibrary = Library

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
    {"summon", "star"}, {"reroll", "star"}, {"event", "star"}, {"อีเวนต์", "star"}, {"halloween", "star"}, {"hell", "star"},
    {"reward", "trophy"}, {"premium", "trophy"}, {"progress", "trophy"},
    {"shop", "storefront"}, {"store", "storefront"}, {"ร้าน", "storefront"},
    {"sell", "diamond"}, {"ขาย", "diamond"}, {"chest", "diamond"},
    {"enchant", "bolt"}, {"fighting", "bolt"}, {"webhook", "bolt"}, {"haki", "bolt"}, {"skill", "bolt"},
    {"gear", "build"}, {"sword", "build"}, {"fuse", "build"}, {"ผสม", "build"}, {"misc", "build"}, {"advanced", "build"}, {"craft", "build"},
    {"dungeon", "shield"}, {"raid", "shield"}, {"tower", "shield"}, {"เรด", "shield"},
    {"aim", "target"}, {"combat", "swords"}, {"auto break", "swords"}, {"farm", "swords"}, {"match", "swords"}, {"ฟาร์ม", "swords"},
    {"kill", "skull"}, {"boss", "skull"}, {"mob", "skull"}, {"บอส", "skull"},
    {"esp", "visibility"}, {"visual", "visibility"}, {"performance", "speed"},
    {"teleport", "travel_explore"}, {"portal", "travel_explore"}, {"island", "map"}, {"stage", "map"}, {"sea", "sailing"}, {"fish", "phishing"},
    {"quest", "inventory_2"}, {"story", "flag"}, {"fruit", "inventory_2"}, {"item", "inventory_2"}, {"inventory", "inventory_2"}, {"material", "inventory_2"}, {"egg", "inventory_2"},
    {"player", "person"}, {"movement", "person"}, {"equipment", "apparel"},
    {"pet", "pets"}, {"unit", "pets"}, {"สัตว์", "pets"},
    {"dice", "smart_toy"}, {"roll", "smart_toy"}, {"kaitun", "smart_toy"}, {"automation", "smart_toy"},
    {"log", "timer"}, {"diagnostic", "timer"}, {"session", "timer"},
    {"discord", "info"}, {"community", "info"},
    {"setting", "settings"}, {"config", "settings"}, {"ตั้งค่า", "settings"},
}
local function legacyIcon(title, requested)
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
            Title = title,
            SearchPlaceholder = "Search",
            DiscordLink = options.DiscordLink or "https://discord.gg/GDY87PYt9n",
            ToggleKey = options.ToggleKey,
        })
        local description = options.Description or options.Subtitle
        window.Title.RichText = true
        window.Title.TextXAlignment = Enum.TextXAlignment.Left
        window.Title.Position = UDim2.fromOffset(44, 7)
        window.Title.Size = UDim2.fromOffset(490, 24)
        window.Title.Text = description and description ~= ""
            and (title .. '  <font color="#7a8899" size="13">' .. tostring(description) .. "</font>") or title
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

    local environment = getgenv()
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
        { Name = "Anime Crusaders", Short = "Crusaders", UniverseId = 7660436108, PlaceId = 107573139811370 },
        { Name = "Break & Steal Egg", Short = "Break Egg", UniverseId = 10765288803, PlaceId = 114326934417838 },
        { Name = "Vox Seas", Short = "Vox Seas", UniverseId = 7174773198, PlaceId = 104067066727140 },
        { Name = "Anime Dice", Short = "Anime Dice", UniverseId = 10708913337, PlaceId = 113290951185459 },
        { Name = "Throw Food", Short = "Throw Food", UniverseId = 10766972131, PlaceId = 120219252362013 },
        { Name = "Anime Pixel Legends", Short = "Pixel Legends", UniverseId = 10774764208, PlaceId = 127888232241302 },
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
        tStroke.Color = Color3.fromRGB(70, 210, 245)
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
        modeBadge.TextColor3 = Color3.fromRGB(120, 220, 255)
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
            stroke.Color = isCurrent and Color3.fromRGB(70, 210, 245) or Color3.fromRGB(45, 45, 52)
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
        options.DiscordLink = "https://discord.gg/GDY87PYt9n"
        options.Title = "NC HUB"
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

    -- Expose verified Null Core logo resolver (https://devil-hub.dev/null-core.png, 221166B).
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
                getSubLine = function() return "Null Core HUB · R1n UI" end,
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
            getSubLine = function() return "Null Core HUB · R1n UI" end,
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


end)()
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
        return math.max(want,0.4)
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
        -- the grip: a diagonal arrow in the bottom-right corner
        local grip=exempt(make("TextButton",{Name="NCResize",Active=true,AutoButtonColor=false,BackgroundTransparency=1,BorderSizePixel=0,Text="",
            AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,0,1,0),Size=UDim2.fromOffset(30,30),ZIndex=40},panel))
        local back=exempt(make("Frame",{Name="Back",AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=Color3.fromRGB(255,255,255),BackgroundTransparency=1,BorderSizePixel=0,
            Position=UDim2.new(0.5,-2,0.5,-2),Size=UDim2.fromOffset(22,22),ZIndex=41},grip))
        corner(back,6)
        local icon=exempt(make("Frame",{Name="Arrow",AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,BorderSizePixel=0,
            Position=UDim2.new(0.5,-2,0.5,-2),Size=UDim2.fromOffset(12,12),ZIndex=42},grip))
        local resting=Color3.fromRGB(150,150,150)
        local parts={}
        for _,segment in ipairs({{1,1,11,11},{11,11,5,11},{11,11,11,5}}) do
            parts[#parts+1]=exempt(line(icon,segment[1],segment[2],segment[3],segment[4],1,1.6,resting))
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
        local fill=Color3.fromRGB(62,72,96)
        local function paint()
            if selection:GetAttribute("NCNeuOwned") then return end
            if selection.BackgroundColor3~=fill then selection.BackgroundColor3=fill end
            if selection.BackgroundTransparency>0.3 then selection.BackgroundTransparency=0.3 end
        end
        local stroke=exempt(make("UIStroke",{Name="NCTabStroke",ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(120,160,220),Thickness=1,Transparency=0.4},selection))
        local bar=exempt(make("Frame",{Name="NCTabBar",AnchorPoint=Vector2.new(0,0.5),BackgroundColor3=Color3.fromRGB(70,210,245),BorderSizePixel=0,
            Position=UDim2.new(0,0,0.5,0),Size=UDim2.fromOffset(3,18),ZIndex=selection.ZIndex+1},selection))
        corner(bar,2)
        local was={color=selection.BackgroundColor3,alpha=selection.BackgroundTransparency}
        link(selection:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function() if alive then paint() end end))
        link(selection:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() if alive then paint() end end))
        paint()
        boosted[selection]={undo=function()
            pcall(function() stroke:Destroy();bar:Destroy() end)
            pcall(function() selection.BackgroundColor3=was.color;selection.BackgroundTransparency=was.alpha end)
        end}
    end

    ---------------------------------------------------------------- profile card: Free / Premium for maps whose bootstrap badge is not mounted
    local TIERS={
        FREE={color=Color3.fromRGB(111,213,255),width=58,icon="rbxassetid://112013913867836"},
        PREMIUM={color=Color3.fromRGB(255,210,100),width=84,icon="rbxassetid://105103561540296"},
    }
    local tiered=weak()
    local function tier(gui)
        local features=host.DevilPrivateFeatures
        local premium=type(features)=="table" and features.premium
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
            if text=="settings" or text=="setting" or text=="ตั้งค่า" or text=="config" then exact=exact or index end
            if not best and (string.find(text,"setting",1,true) or string.find(text,"ตั้งค่า",1,true) or string.find(text,"config",1,true)) then best=index end
        end
        -- a map without Settings keeps its options under System
        local system,systemExact
        for index,node in ipairs(labels) do
            local text=string.lower(node.Text or "")
            if text=="system" or text=="ระบบ" then systemExact=systemExact or index end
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
    local roots={hub.Gui.Parent}
    if hub.FloatingGui and hub.FloatingGui.Parent~=hub.Gui.Parent then
        table.insert(roots,hub.FloatingGui.Parent)
    end
    local function discover()
        for _,root in ipairs(roots) do
            pcall(function()
                for _,gui in ipairs(root:GetChildren()) do
                    if isR1n(gui) then adopt(gui) end
                end
            end)
        end
    end
    local function ensure()
        for gui in pairs(screens) do
            attempts[gui]=(attempts[gui] or 0)+1
            pcall(chrome,gui)
            pcall(studio,gui)
            pcall(resizer,gui)
            pcall(boost,gui)
            pcall(tier,gui)
        end
    end
    if not isDefault() then engineOn=true end
    discover()
    ensure()
    local sweep=0
    link(RunService.Heartbeat:Connect(function(delta)
        if not alive then return end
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
        sweep+=math.clamp(tonumber(delta) or 0,0,0.25)
        if sweep>=0.5 then
            sweep=0
            discover()
            ensure()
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
-- Round white ball switches, custom drawn icons and a slow snow background for the shared R1n renderer.
-- GUI only: never calls a callback, never changes a config value.
return function(shared,host,game,task,result)
    if type(shared.NullCoreUiPolishCancel)=="function" then pcall(shared.NullCoreUiPolishCancel) end
    local maps={
        [7660436108]="Anime CrusadersX",[10776692342]="Snipe For Animals",
        [10778033190]="Anime Champions X",[10765288803]="Break and Steal an Egg",
        [10766972131]="Throw Food For Animals",[7174773198]="Vox Seas",
        [10708913337]="Anime Dice",[10769401924]="Lumi RPG Farm",
        [10774764208]="Anime Pixel Legends",
        [10780708770]="Saimai Town",
        [10775400864]="Native Southerner",
        [10773622411]="Swords vs Eggs",
        [10775368313]="The Pran",
        [10080731946]="CRV9",
        [4777817887]="Blade Ball",
        [9408815683]="Anime 2D Battle",
    }
    local mapName="EggGame"
    if not mapName then return end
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
        {"ขโมยยาง","latex_steal"},{"กรีดยาง","rubber_tap"},{"ขโมยปู","crab"},
        {"ทุเรียน","durian"},{"ปาล์ม","palm"},
        {"อัพเกรดเบ็ด","rod_up"},{"อัพเกรดแพ","raft_up"},{"อัพเกรด","upgrade_up"},
        {"auto sell","sell_tag"},{"ตกปลา","fishing"},
        {"swords vs eggs","sword_egg"},{"egg_steal","egg_steal"},{"blade_train","blade_train"},
        {"knight_helm","knight_helm"},{"egg_summon","egg_summon"},{"slash_bolt","slash_bolt"},
        {"rune_crystal","rune_crystal"},{"dungeon_arch","dungeon_arch"},{"event_crown","event_crown"},
        {"swing_trail","swing_trail"},{"egg_codex","egg_codex"},
        {"studio","home"},{"home","home"},{"train","dumbbell"},{"animation","film"},{"setting","gear"},{"config","gear"},{"ตั้งค่า","gear"},
        {"webhook","bell"},{"discord","discord"},{"community","discord"},{"log","list"},{"diagnostic","list"},{"session","clock"},
        {"summon","spark"},{"reroll","dice"},{"dice","dice"},{"roll","dice"},
        {"shop","cart"},{"store","cart"},{"merchant","cart"},{"ร้าน","cart"},{"sell","coin"},{"ขาย","coin"},
        {"reward","gift"},{"claim","gift"},{"gift","gift"},{"code","ticket"},
        {"quest","scroll"},{"story","book"},{"index","book"},
        {"raid","castle"},{"dungeon","castle"},{"tower","castle"},{"stage","flag"},{"เรด","castle"},
        {"boss","skull"},{"บอส","skull"},{"enemy","ghost"},{"mob","ghost"},{"scanner","search"},
        {"teleport","portal"},{"portal","portal"},{"travel","portal"},{"island","map"},{"world","globe"},
        {"esp","eye"},{"visual","eye"},{"performance","rocket"},
        {"fish","hook"},{"sea","sail"},{"fruit","fruit"},{"food","meat"},{"throw","target"},{"aim","target"},{"snipe","target"},{"hunt","bow"},
        {"egg","egg"},{"steal","mask"},{"pet","paw"},{"animal","paw"},{"สัตว์","paw"},{"unit","wizard"},
        {"abilit","bolt"},{"skill","bolt"},{"haki","bolt"},{"enchant","orb"},{"loot","gem"},{"chest","gem"},
        {"upgrade","up"},{"craft","hammer"},{"fuse","hammer"},{"gear","sword"},{"sword","sword"},{"equip","bag"},{"item","bag"},{"inventory","bag"},{"material","cube"},
        {"movement","run"},{"player","person"},{"event","party"},{"อีเวนต์","party"},
        {"farm","swords"},{"combat","swords"},{"match","swords"},{"ฟาร์ม","swords"},{"auto","robot"},{"misc","toolbox"},{"server","server"},{"game","gamepad"},{"info","info"},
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
    local flakes,layers,snowed={},{},{}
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
    local function switch(track)
        local knob,card=track:FindFirstChild("Knob"),track.Parent
        if done[track] or not knob or not card or not card:FindFirstChild("Button") then return end
        done[track]=true
        set(knob,"Visible",false)
        local ball=make("Frame",{Name="NCBall",AnchorPoint=Vector2.new(0,0.5),Size=UDim2.fromOffset(16,16),
            BackgroundColor3=Color3.fromRGB(246,249,255),BorderSizePixel=0,ZIndex=9},track)
        make("UICorner",{CornerRadius=UDim.new(1,0)},ball)
        make("UIGradient",{Rotation=135,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(198,207,222))},ball)
        make("UIStroke",{Color=Color3.fromRGB(12,15,21),Thickness=1,Transparency=0.68},ball)
        -- Inset Neumorphic toggle groove.
        local tStroke=track:FindFirstChildOfClass("UIStroke")
        if tStroke then
            set(tStroke,"Color",Color3.fromRGB(255,255,255))
            set(tStroke,"Transparency",0.35)
            set(tStroke,"Thickness",1)
            if not tStroke:FindFirstChild("NCNeuGrad") then
                make("UIGradient",{Name="NCNeuGrad",Rotation=135,Color=ColorSequence.new(Color3.fromRGB(14,17,24),Color3.fromRGB(76,88,110))},tStroke)
            end
        end
        if not track:FindFirstChild("NCNeuSurface") then
            make("UIGradient",{Name="NCNeuSurface",Rotation=135,Color=ColorSequence.new(Color3.fromRGB(214,221,232),Color3.fromRGB(242,246,252))},track)
        end
        -- The renderer already tweens its hidden knob from 3 to 18; the ball rides that tween.
        local function slide()
            if not alive then return end
            ball.Position=UDim2.new(0,2+18*math.clamp((knob.Position.X.Offset-3)/15,0,1),0.5,0)
        end
        links[#links+1]=knob:GetPropertyChangedSignal("Position"):Connect(slide)
        slide()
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
            card.online.Text="— Online";card.members.Text="— Members"
            return
        end
        card.name.Text=data.name
        card.online.Text=commas(data.online).." Online"..(data.stale and " (เก่า)" or "")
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
        -- Register Discord card with the active Dark/Light engine so Light mode never leaves it dark.
        task.defer(function()
            if not alive or not panel.Parent then return end
            pcall(function()
                if currentMode=="light" then
                    panel.BackgroundColor3=Color3.fromRGB(239,243,249)
                    pGrad.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(168,180,198))
                    pSurf.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(232,238,246))
                end
            end)
        end)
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
        card.online=label(panel,"Online","… Online",70,131,84,16,11,Color3.fromRGB(181,186,200))
        box(panel,"MemberDot",160,135,8,8,Color3.fromRGB(128,132,142))
        card.members=label(panel,"Members","… Members",172,131,100,16,11,Color3.fromRGB(181,186,200))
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
            caption.Text=copied and "คัดลอกลิงก์แล้ว" or "GDY87PYt9n"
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
    -- Backgrounds only: ZIndex 0 keeps every flake under the siblings that hold controls.
    local function snow(surface,count)
        local kept
        for _,child in ipairs(surface:GetChildren()) do
            if child.Name=="NCSnow" then
                if child:GetAttribute("NCNeuOwner")==true and not kept then kept=child
                else pcall(function() child:Destroy() end) end
            end
        end
        if snowed[surface] or kept then return end
        snowed[surface]=true
        local layer=make("Frame",{Name="NCSnow",Active=false,BackgroundTransparency=1,BorderSizePixel=0,
            ClipsDescendants=true,Size=UDim2.fromScale(1,1),ZIndex=0},surface)
        pcall(function() layer:SetAttribute("NCNeuOwner",true) end)
        links[#links+1]=surface.ChildAdded:Connect(function(child)
            if alive and child.Name=="NCSnow" and child:GetAttribute("NCNeuOwner")~=true then
                task.defer(function()
                    if alive and child.Parent==surface then pcall(function() child:Destroy() end) end
                end)
            end
        end)
        layers[#layers+1]=layer
        local random=Random.new(count*7919)
        for _=1,count do
            local size=random:NextInteger(2,4)
            local flake=make("Frame",{Name="Flake",Active=false,BorderSizePixel=0,BackgroundColor3=Color3.fromRGB(205,228,255),
                BackgroundTransparency=random:NextNumber(0.68,0.88),Size=UDim2.fromOffset(size,size),ZIndex=0},layer)
            make("UICorner",{CornerRadius=UDim.new(1,0)},flake)
            local item={frame=flake,layer=layer,x=random:NextNumber(),y=random:NextNumber(),
                speed=random:NextNumber(0.028,0.06),sway=random:NextNumber(0.004,0.014),phase=random:NextNumber(0,6.283)}
            flake.Position=UDim2.fromScale(item.x,item.y)
            flakes[#flakes+1]=item
        end
    end
    -- AAA+ Dual-Mode Neumorphism (Dark default / Soft gray-white).
    -- Replaces GuiStudio's theme grid with a sleek 2-option (ดำ / ขาวเทา) switcher across maps.
    local NEU_DIR="NullCoreUI"
    local NEU_FILE=NEU_DIR.."/neu-theme.txt"
    local NEU_LEGACY="NullCoreSlash/neu-theme.txt"
    local PALETTES={
        dark={
            window=Color3.fromRGB(24,29,39),
            topbar=Color3.fromRGB(26,31,42),
            sidebar=Color3.fromRGB(19,23,32),
            section=Color3.fromRGB(30,36,48),
            card=Color3.fromRGB(38,45,60),
            well=Color3.fromRGB(17,21,29),
            pill=Color3.fromRGB(28,34,46),
            surfWinTop=Color3.fromRGB(255,255,255), surfWinBot=Color3.fromRGB(214,224,240),
            surfSecTop=Color3.fromRGB(255,255,255), surfSecBot=Color3.fromRGB(202,213,230),
            surfCardTop=Color3.fromRGB(255,255,255), surfCardBot=Color3.fromRGB(218,227,242),
            surfInTop=Color3.fromRGB(206,215,228), surfInBot=Color3.fromRGB(248,250,255),
            strokeHi=Color3.fromRGB(118,138,174), strokeLo=Color3.fromRGB(8,10,16),
            inHi=Color3.fromRGB(9,12,18), inLo=Color3.fromRGB(90,108,138),
            accent1=Color3.fromRGB(64,162,255), accent2=Color3.fromRGB(118,232,255),
            accentBorder1=Color3.fromRGB(124,230,255), accentBorder2=Color3.fromRGB(52,136,232),
            sheen=Color3.fromRGB(202,226,255), sheenAlpha=0.62,
            divider=Color3.fromRGB(126,196,255), dividerAlpha=0.72,
            ambient=Color3.fromRGB(5,8,13), ambientAlpha=0.68,
            shadow=Color3.fromRGB(7,10,15), shadowAlpha=0.38,
            text=Color3.fromRGB(238,243,251), muted=Color3.fromRGB(172,185,208),
            dim=Color3.fromRGB(128,142,166), icon=Color3.fromRGB(214,224,240),
            tileOff=Color3.fromRGB(30,36,48), tileOn=Color3.fromRGB(40,50,68),
            ballTop=Color3.fromRGB(255,255,255), ballBot=Color3.fromRGB(194,206,226),
            flake=Color3.fromRGB(205,228,255), flakeAlpha=0.78,
            tabFill=Color3.fromRGB(44,58,84), tabAlpha=0.22, tabBar=Color3.fromRGB(78,208,255),
            chevron=Color3.fromRGB(196,208,228),
            checkBorder=Color3.fromRGB(124,142,172), checkFill=Color3.fromRGB(96,205,255),
            scroll=Color3.fromRGB(94,110,138), rowHover=Color3.fromRGB(48,58,78),
            richPrimary="#eef3fb", richMuted="#aebcd2",
            logoFallback=Color3.fromRGB(114,208,250),
            tierPrem=Color3.fromRGB(255,210,100), tierFree=Color3.fromRGB(118,212,252),
        },
        light={
            window=Color3.fromRGB(204,212,222),
            topbar=Color3.fromRGB(211,218,228),
            sidebar=Color3.fromRGB(190,199,212),
            section=Color3.fromRGB(217,223,232),
            card=Color3.fromRGB(224,230,238),
            well=Color3.fromRGB(182,191,204),
            pill=Color3.fromRGB(220,226,235),
            surfWinTop=Color3.fromRGB(248,250,253), surfWinBot=Color3.fromRGB(218,225,234),
            surfSecTop=Color3.fromRGB(248,250,253), surfSecBot=Color3.fromRGB(214,221,232),
            surfCardTop=Color3.fromRGB(248,250,253), surfCardBot=Color3.fromRGB(220,226,236),
            surfInTop=Color3.fromRGB(212,219,230), surfInBot=Color3.fromRGB(244,247,252),
            strokeHi=Color3.fromRGB(240,244,250), strokeLo=Color3.fromRGB(134,146,166),
            inHi=Color3.fromRGB(128,140,160), inLo=Color3.fromRGB(242,246,251),
            accent1=Color3.fromRGB(37,99,235), accent2=Color3.fromRGB(14,165,233),
            accentBorder1=Color3.fromRGB(59,130,246), accentBorder2=Color3.fromRGB(14,165,233),
            sheen=Color3.fromRGB(245,248,252), sheenAlpha=0.58,
            divider=Color3.fromRGB(136,150,172), dividerAlpha=0.62,
            ambient=Color3.fromRGB(78,90,110), ambientAlpha=0.72,
            shadow=Color3.fromRGB(96,108,128), shadowAlpha=0.52,
            text=Color3.fromRGB(20,26,36), muted=Color3.fromRGB(56,68,86),
            dim=Color3.fromRGB(84,98,120), icon=Color3.fromRGB(34,44,60),
            tileOff=Color3.fromRGB(210,217,228), tileOn=Color3.fromRGB(228,234,242),
            ballTop=Color3.fromRGB(252,253,255), ballBot=Color3.fromRGB(208,216,228),
            flake=Color3.fromRGB(108,136,184), flakeAlpha=0.84,
            tabFill=Color3.fromRGB(198,214,234), tabAlpha=0.06, tabBar=Color3.fromRGB(37,99,235),
            chevron=Color3.fromRGB(40,52,72),
            checkBorder=Color3.fromRGB(86,102,126), checkFill=Color3.fromRGB(37,99,235),
            scroll=Color3.fromRGB(122,138,162), rowHover=Color3.fromRGB(198,210,226),
            richPrimary="#141a24", richMuted="#384456",
            logoFallback=Color3.fromRGB(37,99,235),
            tierPrem=Color3.fromRGB(161,98,7), tierFree=Color3.fromRGB(2,132,199),
        },
    }
    local currentMode="dark"
    pcall(function()
        local rf,isf=host.readfile or readfile,host.isfile or isfile
        if type(rf)=="function" and type(isf)=="function" then
            local path=isf(NEU_FILE) and NEU_FILE or (isf(NEU_LEGACY) and NEU_LEGACY or nil)
            if path then
                local saved=tostring(rf(path) or ""):gsub("%s+","")
                if saved=="light" or saved=="dark" then currentMode=saved end
            end
        end
    end)
    local function saveMode(mode)
        pcall(function()
            local wf,mf,isf=host.writefile or writefile,host.makefolder or makefolder,host.isfolder or isfolder
            if type(wf)~="function" then return end
            if type(mf)=="function" and type(isf)=="function" and not isf(NEU_DIR) then mf(NEU_DIR) end
            wf(NEU_FILE,mode)
        end)
    end
    local function P() return PALETTES[currentMode] or PALETTES.dark end

    local neuDone=setmetatable({},{__mode="k"})
    local regSurface,regStroke,regSheen,regDivider,regFill,regText,regIcon,regTile,regShadow={},{},{},{},{},{},{},{},{}
    local regLineIcon,regTabSel,regPopup,regRich,regTier,regPillDot={},{},{},{},{},{}
    local richWriting=setmetatable({},{__mode="k"})
    local bgGuarding=setmetatable({},{__mode="k"})
    local function remapRichText(raw,mode)
        if type(raw)~="string" or mode~="light" then return raw end
        local p=P()
        return (raw:gsub("color%s*=%s*[\"']#(%x%x%x%x%x%x)[\"']",function(hex)
            local r=tonumber(hex:sub(1,2),16)/255
            local g=tonumber(hex:sub(3,4),16)/255
            local b=tonumber(hex:sub(5,6),16)/255
            local sat=math.max(r,g,b)-math.min(r,g,b)
            local lum=r*0.299+g*0.587+b*0.114
            if sat<0.22 then
                if lum>0.68 then return 'color="'..p.richPrimary..'"'
                elseif lum>0.46 then return 'color="'..p.richMuted..'"' end
            elseif lum>0.62 then
                -- Keep semantic hues legible on soft gray-white (soften overly bright greens/yellows/cyans).
                if r>0.8 and g>0.65 and b<0.5 then return 'color="#a16207"'
                elseif b>0.8 and g>0.7 and r<0.55 then return 'color="#0369a1"'
                elseif g>0.75 and r<0.55 and b<0.6 then return 'color="#15803d"' end
            end
            return 'color="#'..hex..'"'
        end))
    end
    local function paintRich(rec)
        local node=rec[1]
        if not node or not node.Parent then return end
        local p=P()
        -- Unwrapped text segments inside a RichText label inherit node.TextColor3 (fixes white "NC HUB" in Light mode).
        pcall(function()
            local c=node.TextColor3
            local sat=math.max(c.R,c.G,c.B)-math.min(c.R,c.G,c.B)
            if sat<0.18 then node.TextColor3=p.text end
        end)
        local out=remapRichText(rec[2],currentMode)
        if node.Text~=out then
            richWriting[node]=true
            pcall(function() node.Text=out end)
            richWriting[node]=nil
        end
    end
    local function registerRich(node)
        if not node or not node:IsA("TextLabel") then return end
        local rec={node,node.Text}
        regRich[#regRich+1]=rec
        links[#links+1]=node:GetPropertyChangedSignal("Text"):Connect(function()
            if not alive or richWriting[node] then return end
            rec[2]=node.Text
            if currentMode=="light" then paintRich(rec) end
        end)
        if currentMode=="light" then paintRich(rec) end
    end
    local function paintPopup(popup)
        if not popup or not popup.Parent then return end
        local p=P()
        pcall(function()
            popup.BackgroundColor3=p.section
            local opts=popup:FindFirstChild("Options")
            if opts and opts:IsA("ScrollingFrame") then
                opts.ScrollBarImageColor3=p.scroll
                for _,row in ipairs(opts:GetChildren()) do
                    if row.Name=="Option" and row:IsA("TextButton") then
                        row.BackgroundColor3=p.rowHover
                        local lbl=row:FindFirstChild("Label")
                        if lbl and lbl:IsA("TextLabel") then lbl.TextColor3=p.text end
                        for _,ch in ipairs(row:GetChildren()) do
                            if ch:IsA("Frame") then
                                local st=ch:FindFirstChildOfClass("UIStroke")
                                if st then st.Color=p.checkBorder end
                                local inner=ch:FindFirstChildOfClass("Frame")
                                if inner then inner.BackgroundColor3=p.checkFill end
                            end
                        end
                    end
                end
            end
            local srch=popup:FindFirstChild("Search")
            if srch and srch:IsA("TextBox") then
                srch.BackgroundColor3=p.well
                srch.TextColor3=p.text
                srch.PlaceholderColor3=p.dim
            end
        end)
    end
    local function paintTabSel(sel)
        if not sel or not sel.Parent then return end
        local p=P()
        pcall(function()
            sel:SetAttribute("NCNeuOwned",true)
            local fill=sel:FindFirstChild("NCTabNeuFill")
            if not fill then
                fill=make("Frame",{Name="NCTabNeuFill",Active=false,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=math.max((sel.ZIndex or 1),1)},sel)
                make("UICorner",{CornerRadius=UDim.new(0,10)},fill)
            end
            fill.BackgroundColor3=p.tabFill
            fill.BackgroundTransparency=currentMode=="light" and 0.04 or 0.12
            sel.BackgroundColor3=p.tabFill
            sel.BackgroundTransparency=p.tabAlpha
            local bar=sel:FindFirstChild("NCTabBar")
            if bar and bar:IsA("Frame") then
                bar.BackgroundColor3=p.tabBar
                bar.ZIndex=math.max((fill.ZIndex or 1)+1,2)
            end
            local st=sel:FindFirstChild("NCTabStroke") or sel:FindFirstChildOfClass("UIStroke")
            if st then
                local gr=st:FindFirstChild("NCNeuGrad")
                if gr then gr.Color=ColorSequence.new(p.accentBorder1,p.accentBorder2) end
                st.Transparency=currentMode=="light" and 0.16 or 0.28
            end
        end)
    end
    local function guardBg(target,tier)
        if bgGuarding[target] then return end
        bgGuarding[target]=true
        links[#links+1]=target:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
            if not alive or bgGuarding[target]=="write" then return end
            local p=P()
            local want=tier=="section" and p.section or (tier=="well" and p.well or (tier=="window" and p.window or p.card))
            local cur=target.BackgroundColor3
            if math.abs(cur.R-want.R)>0.02 or math.abs(cur.G-want.G)>0.02 or math.abs(cur.B-want.B)>0.02 then
                bgGuarding[target]="write"
                pcall(function() target.BackgroundColor3=want end)
                bgGuarding[target]=true
            end
        end)
    end
    local function neuRadius(target,px)
        local corner=target:FindFirstChildOfClass("UICorner")
        if corner then set(corner,"CornerRadius",UDim.new(0,px)) end
    end
    local function paintSurface(rec)
        local target,grad,inset,tier=rec[1],rec[2],rec[3],rec[4]
        local p=P()
        if not target or not target.Parent then return end
        local bg=tier=="window" and p.window or (tier=="topbar" and p.topbar or (tier=="sidebar" and p.sidebar or (tier=="section" and p.section or (tier=="well" and p.well or (tier=="pill" and p.pill or p.card)))))
        if not rec[5] then
            local wasGuarded=bgGuarding[target]
            if wasGuarded then bgGuarding[target]="write" end
            pcall(function() target.BackgroundColor3=bg end)
            if wasGuarded then bgGuarding[target]=true end
        end
        if grad and grad.Parent then
            local t,b
            if inset then t,b=p.surfInTop,p.surfInBot
            elseif tier=="window" or tier=="topbar" then t,b=p.surfWinTop,p.surfWinBot
            elseif tier=="section" then t,b=p.surfSecTop,p.surfSecBot
            else t,b=p.surfCardTop,p.surfCardBot end
            pcall(function() grad.Color=ColorSequence.new(t,b) end)
        end
    end
    local function neuSurface(target,inset,tier,keepBg)
        local grad=target:FindFirstChild("NCNeuSurface")
        if not grad then
            grad=make("UIGradient",{Name="NCNeuSurface",Rotation=135,Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(220,228,240))},target)
        end
        local rec={target,grad,inset==true,tier or "card",keepBg==true}
        regSurface[#regSurface+1]=rec
        paintSurface(rec)
    end
    local function paintStroke(rec)
        local stroke,grad,inset,accent,baseAlpha=rec[1],rec[2],rec[3],rec[4],rec[5]
        local p=P()
        if not stroke or not stroke.Parent then return end
        pcall(function()
            stroke.Color=Color3.fromRGB(255,255,255)
            stroke.Transparency=currentMode=="light" and math.max(baseAlpha-0.12,0.08) or baseAlpha
        end)
        if grad and grad.Parent then
            local c1,c2
            if accent then c1,c2=p.accentBorder1,p.accentBorder2
            elseif inset then c1,c2=p.inHi,p.inLo
            else c1,c2=p.strokeHi,p.strokeLo end
            pcall(function() grad.Color=ColorSequence.new(c1,c2) end)
        end
    end
    local function neuStroke(target,inset,thickness,transparency,accent)
        local stroke=target:FindFirstChildOfClass("UIStroke")
        if not stroke then
            stroke=make("UIStroke",{Name="NCNeuStroke",ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(255,255,255),Thickness=thickness or 1,Transparency=transparency or 0.28},target)
        else
            set(stroke,"Color",Color3.fromRGB(255,255,255))
            set(stroke,"Thickness",thickness or 1)
            set(stroke,"Transparency",transparency or 0.28)
        end
        local grad=stroke:FindFirstChild("NCNeuGrad")
        if not grad then
            grad=make("UIGradient",{Name="NCNeuGrad",Rotation=135,Color=ColorSequence.new(Color3.fromRGB(118,138,174),Color3.fromRGB(8,10,16))},stroke)
        end
        local rec={stroke,grad,inset==true,accent==true,transparency or 0.28}
        regStroke[#regStroke+1]=rec
        paintStroke(rec)
        return stroke,rec
    end
    local function neuSheen(target,edge,insetPx,z)
        local name=edge=="bottom" and "NCNeuDivider" or "NCNeuSheen"
        if target:FindFirstChild(name) then return end
        local p=P()
        local pad=insetPx or 14
        local line=make("Frame",{
            Name=name,Active=false,BorderSizePixel=0,
            BackgroundColor3=edge=="bottom" and p.divider or p.sheen,
            BackgroundTransparency=edge=="bottom" and p.dividerAlpha or p.sheenAlpha,
            AnchorPoint=edge=="bottom" and Vector2.new(0.5,1) or Vector2.new(0.5,0),
            Position=edge=="bottom" and UDim2.new(0.5,0,1,0) or UDim2.new(0.5,0,0,0),
            Size=UDim2.new(1,-pad*2,0,1),
            ZIndex=z or ((target.ZIndex or 2)+2),
        },target)
        make("UIGradient",{
            Transparency=NumberSequence.new({
                NumberSequenceKeypoint.new(0,1),
                NumberSequenceKeypoint.new(0.2,0.12),
                NumberSequenceKeypoint.new(0.5,0),
                NumberSequenceKeypoint.new(0.8,0.12),
                NumberSequenceKeypoint.new(1,1),
            }),
        },line)
        if edge=="bottom" then regDivider[#regDivider+1]=line else regSheen[#regSheen+1]=line end
    end
    local function neuSlider(track)
        local fill=track:FindFirstChild("Fill")
        if not fill or neuDone[track] then return end
        neuDone[track]=true
        local p=P()
        neuSurface(track,true,"well")
        neuStroke(track,true,1,0.26)
        set(fill,"BackgroundColor3",Color3.fromRGB(255,255,255))
        local fGrad=fill:FindFirstChild("NCNeuFillGrad")
        if not fGrad then
            fGrad=make("UIGradient",{Name="NCNeuFillGrad",Rotation=0,Color=ColorSequence.new(p.accent1,p.accent2)},fill)
        end
        -- Reuse GuiStudio's own Knob if present; otherwise mount a glowing porcelain thumb.
        local oldKnob=track:FindFirstChild("Knob")
        local thumb
        if oldKnob then
            set(oldKnob,"BackgroundColor3",Color3.fromRGB(250,252,255))
            local kGrad=oldKnob:FindFirstChild("NCNeuBallGrad")
            if not kGrad then kGrad=make("UIGradient",{Name="NCNeuBallGrad",Rotation=135,Color=ColorSequence.new(p.ballTop,p.ballBot)},oldKnob) end
            local kStroke=oldKnob:FindFirstChildOfClass("UIStroke")
            if kStroke then set(kStroke,"Color",p.accentBorder1); set(kStroke,"Thickness",1.3); set(kStroke,"Transparency",0.18) end
            thumb={oldKnob,kGrad,kStroke}
        elseif not track:FindFirstChild("NCSliderThumb") then
            local node=make("Frame",{
                Name="NCSliderThumb",Active=false,BorderSizePixel=0,
                AnchorPoint=Vector2.new(0.5,0.5),
                Position=UDim2.new(math.clamp(fill.Size.X.Scale or 0,0,1),0,0.5,0),
                Size=UDim2.fromOffset(14,14),
                BackgroundColor3=Color3.fromRGB(248,251,255),
                ZIndex=(fill.ZIndex or 7)+2,
            },track)
            make("UICorner",{CornerRadius=UDim.new(1,0)},node)
            local kGrad=make("UIGradient",{Name="NCNeuBallGrad",Rotation=135,Color=ColorSequence.new(p.ballTop,p.ballBot)},node)
            local kStroke=make("UIStroke",{Color=p.accentBorder1,Thickness=1.3,Transparency=0.18},node)
            local function syncThumb()
                if not alive then return end
                node.Position=UDim2.new(math.clamp(fill.Size.X.Scale or 0,0,1),0,0.5,0)
            end
            links[#links+1]=fill:GetPropertyChangedSignal("Size"):Connect(syncThumb)
            syncThumb()
            thumb={node,kGrad,kStroke}
        end
        regFill[#regFill+1]={fGrad,thumb}
    end
    local function neuWindowShadow(gui,window)
        if neuDone[window] then return end
        neuDone[window]=true
        local p=P()
        neuRadius(window,18)
        neuSurface(window,false,"window")
        neuStroke(window,false,1.5,0.18)
        neuSheen(window,"top",26,10)
        local ambient=make("Frame",{
            Name="NCNeuAmbient",Active=false,BorderSizePixel=0,
            BackgroundColor3=p.ambient,BackgroundTransparency=p.ambientAlpha,
            AnchorPoint=window.AnchorPoint,Position=window.Position,Size=window.Size,
            Visible=window.Visible,ZIndex=math.max((window.ZIndex or 2)-2,0),
        },gui)
        make("UICorner",{CornerRadius=UDim.new(0,24)},ambient)
        local shadow=make("Frame",{
            Name="NCNeuShadow",Active=false,BorderSizePixel=0,
            BackgroundColor3=p.shadow,BackgroundTransparency=p.shadowAlpha,
            AnchorPoint=window.AnchorPoint,Position=window.Position,Size=window.Size,
            Visible=window.Visible,ZIndex=math.max((window.ZIndex or 2)-1,0),
        },gui)
        make("UICorner",{CornerRadius=UDim.new(0,20)},shadow)
        regShadow[#regShadow+1]={ambient,shadow}
        local function sync()
            if not alive then return end
            ambient.AnchorPoint=window.AnchorPoint
            ambient.Size=window.Size+UDim2.fromOffset(26,26)
            ambient.Position=window.Position+UDim2.fromOffset(7,13)
            ambient.Visible=window.Visible
            shadow.AnchorPoint=window.AnchorPoint
            shadow.Size=window.Size+UDim2.fromOffset(10,10)
            shadow.Position=window.Position+UDim2.fromOffset(3,6)
            shadow.Visible=window.Visible
        end
        links[#links+1]=window:GetPropertyChangedSignal("Position"):Connect(sync)
        links[#links+1]=window:GetPropertyChangedSignal("Size"):Connect(sync)
        links[#links+1]=window:GetPropertyChangedSignal("Visible"):Connect(sync)
        links[#links+1]=window:GetPropertyChangedSignal("AnchorPoint"):Connect(sync)
        sync()
    end
    local function paintTiles()
        local p=P()
        for _,t in ipairs(regTile) do
            local active=t.mode==currentMode
            pcall(function()
                t.btn.BackgroundColor3=active and p.tileOn or p.tileOff
                t.stroke.Thickness=active and 1.6 or 1
                t.stroke.Transparency=active and 0.08 or (currentMode=="light" and 0.25 or 0.38)
                t.grad.Color=active and ColorSequence.new(p.accentBorder1,p.accentBorder2) or ColorSequence.new(p.strokeHi,p.strokeLo)
                t.label.TextColor3=active and p.text or p.muted
                t.dot.BackgroundColor3=active and p.accent2 or p.dim
                t.dot.BackgroundTransparency=active and 0 or 0.55
            end)
        end
    end
    local screens={}
    local regTextDone=setmetatable({},{__mode="k"})
    local function skipLightText(node)
        local cur=node
        while cur do
            local n=cur.Name
            if n=="Preview" or n=="Banner" or n=="Join" or n=="More" or n=="Initials" or n=="ProfileTier" or n=="ActiveDot" or n=="NCNeuThemeRow" or n=="NCHeaderLogoFallback" or n=="DropdownPopup" then return true end
            cur=cur.Parent
        end
        return false
    end
    local function skipBgNode(node)
        local n=node.Name
        if n=="ActiveDot" or n=="OnlineDot" or n=="MemberDot" or n=="Status" or n=="Fill" or n=="Knob"
            or n=="NCBall" or n=="NCSliderThumb" or n=="NCTabBar" or n=="NCNeuSheen" or n=="NCNeuDivider"
            or n=="NCNeuShadow" or n=="NCNeuAmbient" or n=="Flake" or n=="Preview" or n=="ProfileTier"
            or n=="Join" or n=="Banner" or n=="ServerIcon" or n=="NCGlyph" or n=="P" or n=="NCSnow"
            or n=="TabSelection" or n=="NCTabNeuFill" or n=="DropdownPopup" or n=="Option"
            or n=="NCCollapse" or n=="NCCollapseBack" or n=="NCResize" or n=="Back" or n=="Arrow"
            or n=="NCPillDot" or n=="NCPillChevron"
            or n=="Dot" or n=="Glyph" or n=="Stroke"
            or string.sub(n,1,6)=="Avatar" or string.sub(n,1,11)=="NCNeuTheme_" or n=="NCNeuThemeRow" then
            return true
        end
        local cur=node.Parent
        while cur do
            local cn=cur.Name
            if cn=="Preview" or cn=="NCGlyph" or cn=="NCNeuThemeRow" or cn=="NCCollapse" or cn=="NCResize" or cn=="Arrow" or cn=="DropdownPopup" or cn=="NCPillChevron" then return true end
            cur=cur.Parent
        end
        return false
    end
    local function inCommunity(node)
        local cur=node
        while cur do
            if cur.Name=="NCCommunity" then return true end
            cur=cur.Parent
        end
        return false
    end
    local function applyMode(mode)
        if mode~="dark" and mode~="light" then return end
        currentMode=mode
        saveMode(mode)
        local p=P()
        for _,rec in ipairs(regSurface) do paintSurface(rec) end
        for _,rec in ipairs(regStroke) do paintStroke(rec) end
        for _,line in ipairs(regSheen) do
            if line and line.Parent then pcall(function() line.BackgroundColor3=p.sheen; line.BackgroundTransparency=p.sheenAlpha end) end
        end
        for _,line in ipairs(regDivider) do
            if line and line.Parent then pcall(function() line.BackgroundColor3=p.divider; line.BackgroundTransparency=p.dividerAlpha end) end
        end
        for _,sh in ipairs(regShadow) do
            if sh[1] and sh[1].Parent then pcall(function() sh[1].BackgroundColor3=p.ambient; sh[1].BackgroundTransparency=p.ambientAlpha end) end
            if sh[2] and sh[2].Parent then pcall(function() sh[2].BackgroundColor3=p.shadow; sh[2].BackgroundTransparency=p.shadowAlpha end) end
        end
        for _,fl in ipairs(regFill) do
            if fl[1] and fl[1].Parent then pcall(function() fl[1].Color=ColorSequence.new(p.accent1,p.accent2) end) end
            local th=fl[2]
            if th then
                if th[2] and th[2].Parent then pcall(function() th[2].Color=ColorSequence.new(p.ballTop,p.ballBot) end) end
                if th[3] and th[3].Parent then pcall(function() th[3].Color=p.accentBorder1 end) end
            end
        end
        for _,rec in ipairs(regText) do
            local node,role=rec[1],rec[2]
            if node and node.Parent and not skipLightText(node) then
                pcall(function()
                    if node:IsA("TextBox") then node.PlaceholderColor3=p.dim end
                    node.TextColor3=role=="muted" and p.muted or (role=="dim" and p.dim or p.text)
                end)
            end
        end
        for _,icon in ipairs(regIcon) do
            if icon and icon.Parent then pcall(function() icon.ImageColor3=p.icon end) end
        end
        for _,line in ipairs(regLineIcon) do
            if line and line.Parent then pcall(function() line.BackgroundColor3=p.chevron end) end
        end
        for _,sel in ipairs(regTabSel) do paintTabSel(sel) end
        for _,popup in ipairs(regPopup) do paintPopup(popup) end
        for _,rec in ipairs(regRich) do paintRich(rec) end
        for _,t in ipairs(regTier) do
            if t and t.Parent then
                pcall(function()
                    local lbl=t:FindFirstChild("TierText")
                    local ic=t:FindFirstChild("TierIcon")
                    local name=lbl and tostring(lbl.Text or ""):upper() or ""
                    local col=name:find("PREM",1,true) and p.tierPrem or (name:find("FREE",1,true) and p.tierFree or nil)
                    if col then
                        if lbl then lbl.TextColor3=col end
                        if ic then ic.ImageColor3=col end
                    end
                end)
            end
        end
        for _,dot in ipairs(regPillDot) do
            if dot and dot.Parent then pcall(function() dot.BackgroundColor3=currentMode=="light" and p.accent1 or p.accent2 end) end
        end
        for gui in pairs(screens) do
            if gui and gui.Parent then
                pcall(function()
                    local fb=gui:FindFirstChild("NCHeaderLogoFallback",true)
                    if fb and fb:IsA("TextLabel") then fb.TextColor3=p.logoFallback end
                    local pfb=gui:FindFirstChild("NCFloatingLogoFallback",true)
                    if pfb and pfb:IsA("TextLabel") then pfb.TextColor3=p.logoFallback end
                end)
            end
        end
        for _,item in ipairs(flakes) do
            if item.frame and item.frame.Parent then
                pcall(function() item.frame.BackgroundColor3=p.flake; item.frame.BackgroundTransparency=p.flakeAlpha end)
            end
        end
        -- Universal sweep over every open R1n screen so NO card/button/backdrop on any tab
        -- (Studio, Steal, Main subtabs, ProfileCard, Discord card) ever stays dark in Light mode or vice versa.
        for gui in pairs(screens) do
            if gui and gui.Parent then
                pcall(function()
                    for _,d in ipairs(gui:GetDescendants()) do
                        if (d:IsA("Frame") or d:IsA("TextButton") or d:IsA("ScrollingFrame")) and d.BackgroundTransparency<0.85 and not skipBgNode(d) and (not d:FindFirstChild("NCNeuSurface") or (d.Name=="Panel" and d.Parent and d.Parent.Name=="NCCommunity")) then
                            local bg=d.BackgroundColor3
                            local sat=math.max(bg.R,bg.G,bg.B)-math.min(bg.R,bg.G,bg.B)
                            if sat<0.18 then
                                if d.Name=="Content" or d.Name=="Window" or d:IsA("ScrollingFrame") then
                                    d.BackgroundColor3=p.window
                                elseif d.Name=="Sidebar" then
                                    d.BackgroundColor3=p.sidebar
                                elseif d.Name=="Section" or d.Name=="Panel" then
                                    d.BackgroundColor3=p.section
                                elseif d.Name=="Track" or d.Name=="SearchContainer" then
                                    d.BackgroundColor3=p.well
                                else
                                    d.BackgroundColor3=p.card
                                end
                            end
                        end
                        if (d:IsA("TextButton") or d:IsA("TextLabel") or d:IsA("TextBox")) and not skipLightText(d) and not regTextDone[d] and not d.RichText and d.Text~="" then
                            local c=d.TextColor3
                            local sat=math.max(c.R,c.G,c.B)-math.min(c.R,c.G,c.B)
                            if sat<0.18 then
                                local lum=c.R*0.299+c.G*0.587+c.B*0.114
                                d.TextColor3=lum<0.55 and p.dim or (lum<0.78 and p.muted or p.text)
                                if d:IsA("TextBox") then d.PlaceholderColor3=p.dim end
                            end
                        end
                    end
                end)
            end
        end
        paintTiles()
    end
    -- Replace GuiStudio's theme tiles with a sleek 2-option (ดำ / ขาวเทา) AAA+ switcher.
    -- Handles varying Interface tab/card heights across maps (Settings, System, or Studio tab).
    local function neuThemePicker(studioRoot)
        local themeCard=studioRoot:FindFirstChild("Theme")
        if not themeCard or neuDone[themeCard] then return end
        neuDone[themeCard]=true
        local origH=themeCard.Size.Y.Offset
        if not origH or origH<=0 then origH=150 end
        local targetH=92
        local delta=math.max(origH-targetH,0)
        local newH=delta>0 and math.max(origH-delta,targetH) or origH
        local themeY=themeCard.Position.Y.Offset or 0
        set(themeCard,"Size",UDim2.fromOffset(themeCard.Size.X.Offset,newH))
        if delta>0 then
            set(studioRoot,"Size",UDim2.fromOffset(studioRoot.Size.X.Offset,math.max((studioRoot.Size.Y.Offset or 360)-delta,180)))
        end
        for _,child in ipairs(themeCard:GetChildren()) do
            if child:IsA("TextButton") and string.sub(child.Name,1,6)=="Theme_" then
                set(child,"Visible",false)
            end
        end
        if delta>0 then
            for _,sib in ipairs(studioRoot:GetChildren()) do
                if sib~=themeCard and sib.Name~="Title" and sib:IsA("GuiObject") and (sib.Position.Y.Offset or 0)>themeY+10 then
                    set(sib,"Position",UDim2.fromOffset(sib.Position.X.Offset,sib.Position.Y.Offset-delta))
                end
            end
        end
        neuRadius(themeCard,14)
        neuSurface(themeCard,false,"section")
        neuStroke(themeCard,false,1.2,0.22)
        neuSheen(themeCard,"top",16,(themeCard.ZIndex or 4)+2)

        local w=themeCard.Size.X.Offset>0 and themeCard.Size.X.Offset or 292
        local gap=10
        local cellW=math.floor((w-24-gap)/2)
        local opts={
            {mode="dark",title="ดำ · Dark",win=Color3.fromRGB(22,27,36),side=Color3.fromRGB(16,20,28),card=Color3.fromRGB(38,46,62),accent=Color3.fromRGB(92,208,255),line=Color3.fromRGB(228,236,248)},
            {mode="light",title="ขาวเทา",win=Color3.fromRGB(204,212,222),side=Color3.fromRGB(186,196,210),card=Color3.fromRGB(224,230,238),accent=Color3.fromRGB(37,99,235),line=Color3.fromRGB(20,26,36)},
        }
        local holder=make("Frame",{Name="NCNeuThemeRow",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(12,30),Size=UDim2.fromOffset(w-24,52),ZIndex=6},themeCard)
        for i,opt in ipairs(opts) do
            local btn=make("TextButton",{
                Name="NCNeuTheme_"..opt.mode,AutoButtonColor=false,Active=true,Text="",
                BackgroundColor3=P().tileOff,BorderSizePixel=0,
                Position=UDim2.fromOffset((i-1)*(cellW+gap),0),Size=UDim2.fromOffset(cellW,52),ZIndex=7,
            },holder)
            make("UICorner",{CornerRadius=UDim.new(0,11)},btn)
            local st=make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(255,255,255),Thickness=1.2,Transparency=0.25},btn)
            local gr=make("UIGradient",{Rotation=135,Color=ColorSequence.new(P().strokeHi,P().strokeLo)},st)
            local mini=make("Frame",{Name="Preview",BackgroundColor3=opt.win,BorderSizePixel=0,Position=UDim2.fromOffset(8,9),Size=UDim2.fromOffset(44,34),ClipsDescendants=true,ZIndex=8},btn)
            make("UICorner",{CornerRadius=UDim.new(0,6)},mini)
            make("UIStroke",{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.72},mini)
            make("Frame",{BackgroundColor3=opt.side,BorderSizePixel=0,Size=UDim2.fromOffset(12,34),ZIndex=9},mini)
            make("Frame",{BackgroundColor3=opt.card,BorderSizePixel=0,Position=UDim2.fromOffset(15,5),Size=UDim2.fromOffset(25,8),ZIndex=9},mini)
            make("Frame",{BackgroundColor3=opt.line,BorderSizePixel=0,Position=UDim2.fromOffset(17,8),Size=UDim2.fromOffset(13,2),ZIndex=10},mini)
            make("Frame",{BackgroundColor3=opt.card,BorderSizePixel=0,Position=UDim2.fromOffset(15,16),Size=UDim2.fromOffset(25,7),ZIndex=9},mini)
            make("Frame",{BackgroundColor3=opt.accent,BorderSizePixel=0,Position=UDim2.fromOffset(15,26),Size=UDim2.fromOffset(18,4),ZIndex=9},mini)
            local lbl=make("TextLabel",{
                BackgroundTransparency=1,Position=UDim2.fromOffset(58,0),Size=UDim2.fromOffset(cellW-74,52),
                Font=Enum.Font.GothamBold,Text=opt.title,TextSize=11,TextColor3=P().text,
                TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=8,
            },btn)
            local dot=make("Frame",{Name="ActiveDot",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-9,0.5,0),Size=UDim2.fromOffset(8,8),BackgroundColor3=P().accent2,BorderSizePixel=0,ZIndex=9},btn)
            make("UICorner",{CornerRadius=UDim.new(1,0)},dot)
            regTile[#regTile+1]={mode=opt.mode,btn=btn,stroke=st,grad=gr,label=lbl,dot=dot}
            links[#links+1]=btn.Activated:Connect(function()
                applyMode(opt.mode)
            end)
        end
        paintTiles()
    end
    local function neuSearch(container)
        if neuDone[container] then return end
        neuDone[container]=true
        neuRadius(container,11)
        set(container,"BackgroundTransparency",0.04)
        neuSurface(container,true,"well")
        local st=neuStroke(container,true,1.1,0.28)
        local box=container:FindFirstChild("Search")
        if box and box:IsA("TextBox") then
            pcall(function()
                links[#links+1]=box.Focused:Connect(function()
                    if not alive then return end
                    local p=P()
                    st.Transparency=0.06
                    local g=st:FindFirstChild("NCNeuGrad")
                    if g then g.Color=ColorSequence.new(p.accentBorder1,p.accentBorder2) end
                end)
                links[#links+1]=box.FocusLost:Connect(function()
                    if not alive then return end
                    local p=P()
                    st.Transparency=currentMode=="light" and 0.18 or 0.28
                    local g=st:FindFirstChild("NCNeuGrad")
                    if g then g.Color=ColorSequence.new(p.inHi,p.inLo) end
                end)
            end)
        end
    end
    local function neuNode(node)
        if neuDone[node] or inCommunity(node) then return end
        if node.Name=="GuiStudio" and node:IsA("Frame") then
            neuThemePicker(node)
            return
        elseif node.Name=="Content" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,14)
            neuSurface(node,false,"window")
        elseif node.Name=="ProfileCard" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,12)
            neuSurface(node,false,"card")
            neuStroke(node,false,1.1,0.28)
            neuSheen(node,"top",12,(node.ZIndex or 4)+2)
        elseif node.Name=="Section" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,14)
            neuSurface(node,false,"section")
            neuStroke(node,false,1.25,0.22)
            neuSheen(node,"top",16,(node.ZIndex or 3)+2)
        elseif node.Name=="Sidebar" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,15)
            neuSurface(node,true,"sidebar")
            neuStroke(node,true,1.1,0.34)
        elseif node.Name=="Topbar" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,14)
            neuSurface(node,false,"topbar")
            neuSheen(node,"bottom",18,(node.ZIndex or 2)+2)
        elseif node.Name=="SearchContainer" and node:IsA("Frame") then
            neuSearch(node)
        elseif node.Name=="FloatingButton" and (node:IsA("TextButton") or node:IsA("ImageButton") or node:IsA("Frame")) then
            neuDone[node]=true
            neuSurface(node,false,"pill")
            neuStroke(node,false,1.6,0.12,true)
            neuSheen(node,"top",14,(node.ZIndex or 5)+2)
        elseif node:IsA("TextBox") then
            neuDone[node]=true
            regTextDone[node]=true
            regText[#regText+1]={node,"primary"}
            if node.BackgroundTransparency<0.85 then
                neuRadius(node,10)
                neuSurface(node,true,"well")
                neuStroke(node,true,1.05,0.28)
            end
        elseif node.Name=="DropdownPopup" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,12)
            neuSurface(node,false,"section")
            neuStroke(node,false,1.25,0.22)
            regPopup[#regPopup+1]=node
            paintPopup(node)
            local opts=node:FindFirstChild("Options")
            if opts then
                links[#links+1]=opts.ChildAdded:Connect(function()
                    if alive then task.defer(function() if alive then paintPopup(node) end end) end
                end)
            end
        elseif node.Name=="Dropdown" and node:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node,11)
            neuSurface(node,false,"card")
            neuStroke(node,false,1.1,0.26)
            neuSheen(node,"top",14,(node.ZIndex or 4)+2)
            guardBg(node,"card")
            local summary=node:FindFirstChild("Summary")
            if summary and summary:IsA("TextLabel") then
                neuDone[summary]=true
                regTextDone[summary]=true
                regText[#regText+1]={summary,"muted"}
                pcall(function() summary.TextColor3=P().muted end)
            end
            local arrow=node:FindFirstChild("Arrow")
            if arrow then
                for _,bar in ipairs(arrow:GetChildren()) do
                    if bar:IsA("Frame") then
                        regLineIcon[#regLineIcon+1]=bar
                        pcall(function() bar.BackgroundColor3=P().chevron end)
                    end
                end
            end
        elseif (node.Name=="NCCollapse" or node.Name=="NCResize") and node:IsA("GuiObject") then
            neuDone[node]=true
            for _,ch in ipairs(node:GetDescendants()) do
                if ch:IsA("Frame") and ch.Name=="Stroke" then
                    regLineIcon[#regLineIcon+1]=ch
                    pcall(function() ch.BackgroundColor3=P().chevron end)
                end
            end
        elseif node.Name=="TabSelection" and node:IsA("Frame") then
            neuDone[node]=true
            regTabSel[#regTabSel+1]=node
            paintTabSel(node)
        elseif node.Name=="ProfileTier" and node:IsA("Frame") then
            neuDone[node]=true
            regTier[#regTier+1]=node
        elseif node.Name=="NCHeaderLogoFallback" and node:IsA("TextLabel") then
            neuDone[node]=true
            pcall(function() node.TextColor3=P().logoFallback end)
        elseif node.Name=="MenuChevron" and node:IsA("TextLabel") then
            neuDone[node]=true;regTextDone[node]=true
            regText[#regText+1]={node,"muted"}
            pcall(function() node.TextColor3=P().textMuted end)
        elseif (node:IsA("Frame") or (node:IsA("TextButton") and node.BackgroundTransparency<0.85)) and (node.Name=="Card" or node.Name=="Opacity" or node.Name=="Font Size" or node.Name=="Window Size" or node.Name=="Reset Interface" or node.Name=="Toggle" or node.Name=="Slider" or node.Name=="Input" or node.Name=="Button" or node.Name=="Paragraph" or node.Name=="Comment" or node.Name=="LargeText" or node.Name=="Keybind") then
            neuDone[node]=true
            neuRadius(node,11)
            neuSurface(node,false,"card")
            neuStroke(node,false,1.1,0.28)
            neuSheen(node,"top",14,(node.ZIndex or 4)+2)
            if node.Name=="Toggle" or node.Name=="Slider" or node.Name=="Input" or node.Name=="Button" then
                guardBg(node,"card")
            end
        elseif node:IsA("TextButton") and node.Name=="Button" and node.Parent and node.Parent:IsA("Frame") and node.Parent.Name=="Button" then
            -- Inner transparent TextButton inside renderer's rounded Button card: NEVER add a second border!
            neuDone[node]=true
            regTextDone[node]=true
            regText[#regText+1]={node,"primary"}
            pcall(function() node.TextColor3=P().text end)
        elseif node:IsA("TextButton") and node.Name=="Button" and node.BackgroundTransparency>=0.85 then
            neuDone[node]=true
            if node.Text~="" then
                regTextDone[node]=true
                regText[#regText+1]={node,"primary"}
                pcall(function() node.TextColor3=P().text end)
            end
        elseif node:IsA("TextButton") and node.Name=="Button" and node.Parent and node.Parent:IsA("Frame") and node.Parent.Name=="Components" then
            neuDone[node]=true
            neuRadius(node,11)
            neuSurface(node,false,"card")
            neuStroke(node,false,1.1,0.26)
            neuSheen(node,"top",14,(node.ZIndex or 4)+2)
        elseif node.Name=="NCTabBar" and node:IsA("Frame") and node.Parent and node.Parent:IsA("Frame") then
            neuDone[node]=true
            neuRadius(node.Parent,10)
            neuStroke(node.Parent,false,1.15,0.28,true)
        elseif node:IsA("TextLabel") then
            neuDone[node]=true
            if node.RichText then
                registerRich(node)
            else
                local c=node.TextColor3
                local lum=c.R*0.299+c.G*0.587+c.B*0.114
                -- Only track neutral text (preserve semantic red/green/yellow/cyan/gold text).
                local sat=math.max(c.R,c.G,c.B)-math.min(c.R,c.G,c.B)
                if sat<0.18 then
                    regTextDone[node]=true
                    regText[#regText+1]={node,lum<0.55 and "dim" or (lum<0.78 and "muted" or "primary")}
                end
            end
        elseif node:IsA("ImageLabel") and node.Name=="Icon" then
            neuDone[node]=true
            regIcon[#regIcon+1]=node
        end
    end
    local function decoratePill(gui)
        local pill=gui:FindFirstChild("FloatingToggle")
        if not pill or neuDone[pill] then return end
        neuDone[pill]=true
        local p=P()
        neuRadius(pill,11)
        neuSurface(pill,false,"pill")
        neuStroke(pill,false,1.35,0.18,true)
        neuSheen(pill,"top",12,(pill.ZIndex or 100)+3)
        local status=pill:FindFirstChild("NCPillStatus")
        if status and status:IsA("TextLabel") then
            regTextDone[status]=true
            regText[#regText+1]={status,"primary"}
            pcall(function() status.TextColor3=p.text end)
        end
        local stats=pill:FindFirstChild("NCPillStats")
        if stats and stats:IsA("TextLabel") then
            regTextDone[stats]=true
            regText[#regText+1]={stats,"muted"}
            pcall(function() stats.TextColor3=p.muted end)
        end
        local dot=pill:FindFirstChild("NCPillDot")
        if dot and dot:IsA("Frame") then
            regPillDot[#regPillDot+1]=dot
            pcall(function() dot.BackgroundColor3=currentMode=="light" and p.accent1 or p.accent2 end)
        end
        local pfb=pill:FindFirstChild("NCFloatingLogoFallback")
        if pfb and pfb:IsA("TextLabel") then
            pcall(function() pfb.TextColor3=p.logoFallback end)
        end
        local chev=pill:FindFirstChild("NCPillChevron")
        if chev and chev:IsA("GuiObject") then
            neuRadius(chev,10)
            neuSurface(chev,false,"pill")
            neuStroke(chev,false,1.25,0.2,true)
            for _,bar in ipairs(chev:GetDescendants()) do
                if bar:IsA("Frame") and bar.BackgroundTransparency<0.85 then
                    regLineIcon[#regLineIcon+1]=bar
                    pcall(function() bar.BackgroundColor3=p.chevron end)
                end
            end
        end
    end
    local function isR1n(gui)
        if gui~=hub.Gui and gui~=hub.FloatingGui then return false end
        return gui:IsA("ScreenGui") and (gui:GetAttribute("NullCoreRenderer")=="R1n" or gui.Name=="LowyxProjectUI" or gui:FindFirstChild("FloatingToggle")~=nil)
    end
    local function decorate(gui)
        pcall(function() gui:SetAttribute("NCNeuPolish",true) end)
        if gui:FindFirstChild("FloatingToggle") then decoratePill(gui) end
        local window=gui:FindFirstChild("Window")
        if not window then return end
        neuWindowShadow(gui,window)
        local content,sidebar=window:FindFirstChild("Content"),window:FindFirstChild("Sidebar")
        if content then snow(content,22); neuNode(content) end
        if sidebar then snow(sidebar,6); neuNode(sidebar) end
        local list=window:FindFirstChild("TabList")
        if list then tabIcons(list) end
        for _,node in ipairs(gui:GetDescendants()) do
            if node.Name=="Track" and node:IsA("Frame") then
                -- Check Fill FIRST so GuiStudio sliders (which have both Fill and Knob) get the AAA+ slider style.
                if node:FindFirstChild("Fill") then neuSlider(node)
                elseif node:FindFirstChild("Knob") then switch(node) end
            elseif node.Name=="Section" and node:IsA("Frame") then
                local icon,title=node:FindFirstChild("Icon"),node:FindFirstChild("Title")
                if icon and title and icon:IsA("ImageLabel") then titled(icon,title.Text,16) end
                community(node)
                neuNode(node)
            else
                neuNode(node)
            end
        end
        if currentMode=="light" then applyMode("light") end
        -- Whatever stock artwork is left (top bar, dialogs, tier badge) gets the same set.
        for _,node in ipairs(gui:GetDescendants()) do
            if node:IsA("ImageLabel") or node:IsA("ImageButton") then
                local key=stockFor(node.Image)
                if key then glyph(node,key,node.Size.X.Offset>=18 and 18 or 16) end
            end
        end
    end
    local roots={hub.Gui.Parent}
    if hub.FloatingGui and hub.FloatingGui.Parent~=hub.Gui.Parent then
        table.insert(roots,hub.FloatingGui.Parent)
    end
    local cancel
    local function scan()
        if not alive then return end
        for _,root in ipairs(roots) do
            pcall(function()
                local list=root:GetDescendants()
                list[#list+1]=root
                for _,gui in ipairs(list) do
                    if isR1n(gui) then
                        if not screens[gui] then
                            screens[gui]=true
                            links[#links+1]=gui.Destroying:Connect(function()
                                screens[gui]=nil
                                if next(screens)==nil then cancel() end
                            end)
                        end
                        decorate(gui)
                    end
                end
            end)
        end
    end
    cancel=function()
        if not alive then return end
        alive=false
        for _,link in ipairs(links) do pcall(function() link:Disconnect() end) end
        for index=#undo,1,-1 do pcall(undo[index]) end
        table.clear(links);table.clear(undo);table.clear(flakes);table.clear(layers);table.clear(screens);table.clear(done);table.clear(snowed);table.clear(cards);table.clear(neuDone)
        table.clear(regSurface);table.clear(regStroke);table.clear(regSheen);table.clear(regDivider);table.clear(regFill);table.clear(regText);table.clear(regIcon);table.clear(regTile);table.clear(regShadow)
        table.clear(regLineIcon);table.clear(regTabSel);table.clear(regPopup);table.clear(regRich);table.clear(regTier);table.clear(regPillDot)
        if shared.NullCoreUiPolishCancel==cancel then shared.NullCoreUiPolishCancel=nil end
    end
    shared.NullCoreUiPolishCancel=cancel
    for _,root in ipairs(roots) do
        pcall(function()
            links[#links+1]=root.DescendantAdded:Connect(function(node)
                if not alive or pending then return end
                -- Our own screens only; the game's HUD churn is ignored.
                local screen=node
                while screen and not screen:IsA("ScreenGui") do screen=screen.Parent end
                if screen and isR1n(screen) then
                    pending=true
                    task.delay(0.2,function() pending=false;scan() end)
                end
            end)
        end)
    end
    local elapsed,clock=0,0
    local function shown(layer)
        local node=layer
        while node and not node:IsA("ScreenGui") do
            if node.Visible==false then return false end
            node=node.Parent
        end
        return node~=nil and node.Enabled~=false
    end
    links[#links+1]=game:GetService("RunService").Heartbeat:Connect(function(delta)
        if not alive then return end
        elapsed+=math.clamp(tonumber(delta) or 0,0,0.1)
        if elapsed<1/30 then return end
        local step=elapsed
        elapsed=0;clock+=step
        local visible={}
        for _,layer in ipairs(layers) do visible[layer]=shown(layer) end
        for _,item in ipairs(flakes) do
            if visible[item.layer] then
                item.y+=item.speed*step
                if item.y>1.02 then item.y=-0.02 end
                item.frame.Position=UDim2.fromScale(item.x+math.sin(clock*0.8+item.phase)*item.sway,item.y)
            end
        end
    end)
    scan()
    return {Destroy=cancel,Map=mapName,Rescan=scan}
end
end)()
hub:CreateWindow({Title="NC HUB",Description="Null Core · EggGame",GuiName="NullCoreR1n",SaveSettings=false})
local function createStudio()
    local page=hub:AddTab({Id="Studio",Title="Studio",Icon="dashboard",Order=-100})
    local overview=page:AddSection({Name="Game Overview",Column=1})
    local host=overview:AddCustom({Height=122,Boxed=false})
    hub.MountGameHero(host,{
        gameName="EggGame",universeId=game.GameId,placeId=game.PlaceId,
        getModeBadge=function() return "ONLINE" end,
        getSubLine=function() return player.DisplayName end,
        getStatsText=function() return "Place "..tostring(game.PlaceId) end,
    })
    local games=page:AddSection({Name="Supported Games",Column=2})
    hub.MountSupportedGames(games:AddCustom({Height=108,Boxed=false}),game.GameId)
end
createStudio()
local tab = hub:AddTab({Title="Farm",Id="farm",Icon="swords"})
local farm = tab:AddSection({Name="Trees & training",Column=1})
local fruitPanel = tab:AddSection({Name="Ground fruit",Column=2})
local opt = {tier={"All"},mutation={"All"},zone=0,patrol=1}
local training,farmEntry
local cancelFilterPickup
function Build.beginZone(n)
    opt.patrol,opt.emptySince,opt.visited=n,nil,{}
    opt.lastTree,opt.lastPos=nil,nil
end
local function resetEntry(start)
    if farmEntry and farmEntry.connection then farmEntry.connection:Disconnect() end
    farmEntry=start and {attempts=0,nextTry=0} or nil
end
local function setOption(key,value)
    local wasFarming=opt.chop or opt.fruit
    local wasTraining=opt.train
    opt[key]=value==true
    if key=="special" and cancelFilterPickup then cancelFilterPickup() end
    if key=="chop" or key=="fruit" or key=="train" then opt.walk=false end
    if key=="chop" then Build.beginZone(1) end
    if key=="train" then training=opt.train and {} or nil end
    if opt.train or not (opt.chop or opt.fruit or opt.walk) then
        resetEntry(false)
    elseif (not wasFarming and not opt.walk) or wasTraining then
        resetEntry(true)
    end
end
local function toggle(section,key,name,default)
    opt[key]=default==true
    section:AddToggle({Id=key,Name=name,Default=opt[key],Callback=function(value) setOption(key,value) end})
end
local zoneNames={"All zones"}
for i,name in ipairs(Build.zones) do
    table.insert(zoneNames,string.format("%02d • %s",i,name))
end
farm:AddDropdown({Id="farmZone",Name="Farm zone",Options=zoneNames,Default=zoneNames[1],Callback=function(v)
    local index=table.find(zoneNames,v)
    if index and opt.zone~=index-1 then
        opt.zone=index-1
        Build.beginZone(1)
        opt.walk=opt.zone>0 and not (opt.train or opt.chop or opt.fruit)
        if cancelFilterPickup then cancelFilterPickup() end
        resetEntry(not opt.train and (opt.walk or opt.chop or opt.fruit))
    end
end})
toggle(farm,"chop","Auto chop")
toggle(farm,"fruit","Collect ground fruit")
toggle(farm,"instant","Instant pickup • ground fruit",true)
toggle(farm,"safe","Auto TP when carrying",true)
farm:AddSlider({Id="returnDistance",Name="Fruit TP • distance from curtain (studs)",
    Min=12,Max=48,Step=2,Default=Build.returnDistance,Callback=function(value)
        Build.returnDistance=math.clamp(tonumber(value) or 24,12,48)
    end})
toggle(farm,"respawn","Respawn after fruit delivery",true)
toggle(farm,"train","Auto training • Base + Walk")
toggle(farm,"pop","Tap free multipliers while training",true)
local function fruitFilter(key,title,values)
    local control
    control=fruitPanel:AddDropdown({Id=key,Name=title,Options=values,Default=opt[key],Multi=true,Callback=function(v)
        opt[key]=selection(v)
        if cancelFilterPickup then cancelFilterPickup() end
        if control and #v~=#opt[key] then control:SetValue(opt[key],true) end
    end})
end

fruitFilter("tier","Egg tier",Build.tiers)
fruitFilter("mutation","Mutation",Build.mutations)
toggle(fruitPanel,"special","Only fruit marked 1000%")

local fruitInfo=fruitPanel:AddParagraph({Name="Ground fruit matches",Description="Off"})

farm:AddButton({Name="TP to safe zone now",Callback=function() opt.tpNow=true end})
local tpStatus=farm:AddParagraph({Name="Travel • v14",Description="Ready"})
local bagStatus=farm:AddParagraph({Name="Fruit bag",Description="Waiting for fruit"})
local status=fruitPanel:AddParagraph({Name="Activity",Description="Idle"})
local pops=fruitPanel:AddParagraph({Name="Train pops",Description="Off"})
hub:SelectTab("farm")
local function mountAppearance()
    local state,host={},{}
    for _,install in ipairs({installGuiStudio,installUiPolish}) do
        local ok,err=pcall(install,state,host,game,task,{n=0})
        if not ok then warn("[EggGame GUI] "..tostring(err)) end
    end
    if state.NullCoreGuiStudioLastError then warn("[EggGame GUI] "..state.NullCoreGuiStudioLastError) end
    return function()
        if state.NullCoreUiPolishCancel then pcall(state.NullCoreUiPolishCancel) end
        if state.NullCoreGuiStudioCancel then pcall(state.NullCoreGuiStudioCancel) end
    end
end
local unmountAppearance=mountAppearance()
local last={}
local function report(handle,msg)
    if last[handle]~=msg then handle:SetDescription(msg) last[handle]=msg end
end
local focused=true
local held,releaseAt,moving,virtual
local route
local trip,delivery,respawn
local function moveTo(h,pos)
    moving=h
    h:MoveTo(pos)
end
local nextHit,nextPickup=0,0
local function release()
    local p=held
    held=nil
    if p then pcall(function() p:InputHoldEnd() end) end
end
function Build.clearPass(r)
    if not r or not r.pass then return end
    for _,links in pairs(r.pass) do
        for _,link in ipairs(links) do link:Destroy() end
    end
    r.pass=nil
end
local function stopWalk()
    Build.clearPass(route)
    route=nil

    if moving and moving.Parent then moving:Move(Vector3.zero) end
    moving=nil
end
local function stop()
    release()
    stopWalk()
end
local connections={}
local function bind(signal,callback)
    table.insert(connections,signal:Connect(callback))
end
bind(input.WindowFocusReleased,function() focused=false stop() end)
bind(input.WindowFocused,function() focused=true end)
bind(player.CharacterRemoving,function()
    delivery=nil
    trip=nil
    opt.tpNow=false
    training=opt.train and {} or nil
    resetEntry(not opt.train and (opt.chop or opt.fruit or opt.walk))
    stop()
end)

local function ready()
    return focused and not menu.MenuIsOpen and not input:GetFocusedTextBox() and hub.Gui.Parent
end
local function freeButton(pop)
    local button=child(pop,"Button")
    local body=child(button,"Body")
    local disc=child(body,"Disc")
    local label=child(disc,"Times")
    if pop.Name~="Pop" or not label or not label:IsA("TextLabel") or not button:IsA("TextButton")
        or not (pop.Visible and button.Visible and button.Active and body.Visible and disc.Visible and label.Visible) then return end
    for i,rgb in ipairs(Build.free) do
        if disc.BackgroundColor3==Color3.fromRGB(table.unpack(rgb)) and freePop(label.Text,pop:FindFirstChild("Price",true),i) then
            return button,label.Text
        end
    end
end
local tapped=setmetatable({},{__mode="k"})
local clickResult,showUntil="",0
local function unobstructed(button,point)
    for _,hit in ipairs(gui:GetGuiObjectsAtPosition(point.X,point.Y)) do
        if hit==button or hit:IsDescendantOf(button) then return true end
        if hit.Active or hit:IsA("GuiButton") then return false end
    end
    return false
end
local function getDevice()
    if not virtual then
        local ok,v=pcall(function()
            local device=input:CreateVirtualInput()
            if not device then error("VirtualInput unavailable") end
            local supported=pcall(function() device.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets end)
            if not supported then error("Unsupported VirtualInput.ScreenInsets") end
            return device
        end)
        if not ok or not v then
            return nil,tostring(v)
        end
        virtual=v
    end
    return virtual
end

-- 0733 Zones.isPvP, isLobby and plotAt use the oriented horizontal footprint.
local function contains(part,p)
    if not part or not part:IsA("BasePart") then return false end
    local q=part.CFrame:PointToObjectSpace(p)
    return math.abs(q.X)<=part.Size.X/2 and math.abs(q.Z)<=part.Size.Z/2
end
local function inParts(folder,name,p)
    if not folder then return false end
    for i,item in ipairs(folder:GetChildren()) do
        if i>2048 then return true end
        if contains(child(item,name),p) then return true end
    end
    return false
end
local function inTrees(p)
    return inParts(child(child(workspace,"Lobby"),"TreeZones"),"Ground",p)
end
local function landingHeight(char,h,root)
    local height=h.HipHeight+root.Size.Y/2
    if h.RigType==Enum.HumanoidRigType.R6 then
        local leg=child(char,"Left Leg")
        height+=leg and leg.Size.Y or root.Size.Y
    end
    return height+0.2
end
local function jumpTo(h,root,goal)
    root.CFrame=CFrame.new(goal)*root.CFrame.Rotation
    root.AssemblyLinearVelocity=Vector3.zero
    root.AssemblyAngularVelocity=Vector3.zero
    h:MoveTo(goal)
    h:Move(Vector3.zero)
end
local function tap()
    if not opt.pop then return "Off" end
    if player:GetAttribute("Training")~=true then return "Waiting for training" end
    if player:GetAttribute("SettingTrainPops")==false and (player:GetAttribute("TrainingLevel") or 0)>=10 then return "Train pops disabled in game" end
    local screen=child(gui,"TrainPops")
    if not screen or not screen.Enabled then return "Waiting for TrainPops" end
    if os.clock()<showUntil then return clickResult end
    local device,err=getDevice()
    if not device then return err end
    local reason="Waiting for free pop"
    for i,pop in ipairs(screen:GetChildren()) do
        if i>40 then break end
        local b,text=freeButton(pop)
        if b and b.AbsoluteSize.X>20 then
            local attempt=tapped[b]
            if not attempt then
                attempt={tries=0,nextTry=0}
                tapped[b]=attempt
                b.Activated:Once(function()
                    attempt.done=true
                    clickResult="Activated "..text
                    showUntil=os.clock()+0.6
                end)
            end
            if attempt.done then continue end
            if attempt.tries>=3 then reason="No activation • "..text continue end
            if os.clock()<attempt.nextTry then reason="Checking "..text continue end
            local point=b.AbsolutePosition+b.AbsoluteSize/2
            reason="Covered • "..text
            if unobstructed(b,point) and ready() and freeButton(pop)==b and not input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                local function send(down) virtual:SendMouseButton(point,Enum.UserInputType.MouseButton1,down,1) end
                attempt.nextTry=os.clock()+0.45
                attempt.tries+=1
                local ok,err=pcall(function()
                    virtual:SendMousePosition(point)
                    send(true)
                end)
                if not ok then
                    clickResult="Click blocked • "..tostring(err)
                    showUntil=os.clock()+1
                    return clickResult
                end
                if not pcall(send,false) then
                    pcall(send,false)
                    opt.pop=false
                    return "Mouse release failed"
                end
                return attempt.done and clickResult or "Checking "..text
            end
        end
    end
    return reason
end

local function plan(r,here)
    local path
    local ok,points=pcall(function()
        path=game:GetService("PathfindingService"):CreatePath({AgentCanJump=true,WaypointSpacing=4})
        if r.via then
            path:ComputeAsync(here,r.via)
            if path.Status==Enum.PathStatus.Success then
                local first=path:GetWaypoints()
                if #first>0 and route==r then
                    path:ComputeAsync(first[#first].Position,r.goal)
                    if path.Status==Enum.PathStatus.Success then
                        for _,wp in ipairs(path:GetWaypoints()) do table.insert(first,wp) end
                        return first
                    end
                end
            end
        end
        if route~=r then return end
        path:ComputeAsync(here,r.goal)
        if path.Status==Enum.PathStatus.Success then return path:GetWaypoints() end
    end)
    if path then path:Destroy() end
    if route~=r then return end
    r.pending=false
    r.progress=os.clock()
    if ok and points and #points>0 and #points<=1024 then
        r.points=points
    else
        r.retry=r.progress+2
    end
end
-- 0812 ControlModule passes world space movement to Player:Move.
-- 0839 Animate handles the running blend from actual humanoid speed.
local flat=Vector3.new(1,0,1)
local function farmDirection(r,here,now,dt)
    local goalDelta=(r.goal-here)*flat
    local goalGap=vector.magnitude(goalDelta)
    local step=math.max(0,r.h.WalkSpeed*math.min(dt,0.1))
    local point=r.points and r.points[r.index]
    while point do
        local delta=point.Position-here
        local gap=vector.magnitude(delta*flat)
        local jump=point.Action==Enum.PathWaypointAction.Jump
        local last=r.index==#r.points
        local radius=last and 0.5 or math.clamp(1+step,1.25,2.5)
        local nextPoint=r.points[r.index+1]
        if not jump and nextPoint and nextPoint.Action~=Enum.PathWaypointAction.Jump and gap<6 then
            local onward=(nextPoint.Position-point.Position)*flat
            local length=vector.magnitude(onward)
            if length>0 and vector.dot(delta*flat,onward)>gap*length*0.99 then radius=6 end
        end
        if jump and r.jumped~=r.index and gap<5 then
            r.h.Jump=true
            r.jumped=r.index
        end
        if gap>radius or (math.abs(delta.Y)>5 and gap>0.1) then
            if gap<r.best-0.25 then r.progress=now r.best=gap end
            return delta*flat/math.max(gap,step,0.01)
        end
        r.index+=1
        r.progress=now
        r.best=math.huge
        point=r.points[r.index]
    end
    if goalGap<0.45 then return Vector3.zero end
    if goalGap<r.best-0.25 then r.progress=now r.best=goalGap end
    return goalDelta/math.max(goalGap,step,0.01)
end
-- Pair only this avatar with nearby fixed obstacles, without changing map collision flags.
function Build.passObstacles(r,char,root,now)
    if r.nextScan and now<r.nextScan then return end
    r.nextScan=now+0.075
    local delta=(r.goal-root.Position)*flat
    local gap=vector.magnitude(delta)
    if gap<0.45 then Build.clearPass(r) return end
    local direction=delta/gap
    local ahead=math.min(gap,math.clamp(r.h.WalkSpeed*0.15+3,5,16))
    local center=root.Position+direction*(ahead/2)
    local query=OverlapParams.new()
    query.FilterType=Enum.RaycastFilterType.Exclude
    local curtain=child(child(workspace,"Lobby"),"ForestCurtain")
    query.FilterDescendantsInstances=curtain and {char,curtain} or {char}
    query.RespectCanCollide=true
    local box=CFrame.lookAt(center,center+direction)
    local nearby=workspace:GetPartBoundsInBox(box,Vector3.new(6,4,ahead+6),query)
    local active={}
    local feet=root.Position.Y-landingHeight(char,r.h,root)+0.2
    r.pass=r.pass or {}
    for _,part in ipairs(nearby) do
        if not part.Anchored or not part.CanCollide or part:IsA("Terrain") or part.Name=="Ground"
            or part.Name=="Plate" or part.Name=="Baseplate" or part.Name=="Floor" then continue end
        local cf,size=part.CFrame,part.Size
        local top=part.Position.Y+0.5*(math.abs(cf.RightVector.Y)*size.X
            +math.abs(cf.UpVector.Y)*size.Y+math.abs(cf.LookVector.Y)*size.Z)
        if top<=feet+0.8 then continue end
        active[part]=true
        if not r.pass[part] then
            local links={}
            r.pass[part]=links
            for _,body in ipairs(char:GetChildren()) do
                if body:IsA("BasePart") then
                    local link=Instance.new("NoCollisionConstraint")
                    table.insert(links,link)
                    link.Part0,link.Part1=body,part
                    link.Parent=body
                end
            end
        end
    end
    for part,links in pairs(r.pass) do
        if not active[part] then
            for _,link in ipairs(links) do link:Destroy() end
            r.pass[part]=nil
        end
    end
end
local function runFarm(dt)
    local r=route
    if not r or not r.farm then return end
    local char=player.Character
    local root=child(char,"HumanoidRootPart")
    local h=r.h
    if not ready() or not root or h.Parent~=char or h.Health<=0 or h.SeatPart or root.Anchored
        or opt.train or opt.tpNow or opt.zone~=r.zone or not opt[r.farm]
        or not r.target:IsDescendantOf(workspace) or player:GetAttribute("CarriedFruit")~=nil
        or player:GetAttribute("CarriedGift")~=nil then stopWalk() return end
    local now=os.clock()
    if now-r.updated>0.55 then stopWalk() return end
    if r.pending then return end
    if not r.passFailed then
        local ok,err=pcall(Build.passObstacles,r,char,root,now)
        if not ok then
            Build.clearPass(r)
            r.passFailed=true
            warn("[TPReturn] Farm collision: "..tostring(err))
        end
    end
    local direction=farmDirection(r,root.Position,now,dt)
    if not (vector.magnitude(direction)<=1.001) then stopWalk() return end
    moving=h
    player:Move(direction,false)
end
local runService=game:GetService("RunService")
local runName="NCFarm_"..game:GetService("HttpService"):GenerateGUID(false)
local function frame(dt)
    if not route or not route.farm then return end
    local ok,err=pcall(runFarm,dt)
    if not ok then stopWalk() warn(err) end
end
runService:BindToRenderStep(runName,Enum.RenderPriority.Last.Value+1,frame)
local function travel(h,here,target,pos,offset,msg,mode)
    if not pos or not (vector.magnitude(pos)<1e6) then stopWalk() return "Invalid target" end

    local now=os.clock()
    local r=route
    -- Keep a direct fallback while it is still making progress.
    if mode and r and r.retry and now>=r.retry and now-r.progress<0.5 then
        r.retry=now+0.5
    end
    if not r or r.target~=target or r.h~=h or r.farm~=mode or r.zone~=opt.zone or vector.magnitude(pos-r.pos)>4
        or (r.pending and now-r.progress>6) or (r.retry and now>=r.retry)
        or (r.points and now-r.progress>1.6) then
        local retry=0
        if r and r.target==target and r.h==h and vector.magnitude(pos-r.pos)<=4 then
            retry=(r.attempt+1)%5
        end
        stopWalk()
        local delta=(pos-here)*Vector3.new(1,0,1)
        local distance=vector.magnitude(delta)
        local goal=pos
        if distance>offset and offset>0 then goal=pos-delta*(offset/distance) end
        r={target=target,h=h,pos=pos,goal=goal,pending=true,index=1,progress=now,best=math.huge,attempt=retry}
        if retry>0 and distance>1 then
            local side=Vector3.new(-delta.Z,0,delta.X)/distance
            r.via=here+side*({6,-6,11,-11})[retry]
        end
        r.farm=mode
        r.zone=opt.zone
        r.updated=now
        route=r
        if mode and retry==0 and math.abs(goal.Y-here.Y)<=8 then
            -- Try a direct run first. Replan along waypoints if progress stalls.
            r.pending=false
            r.points={}
        else
            task.spawn(plan,r,here)
        end
    end
    r.updated=now
    if r.pending then return "Planning • "..msg end
    if mode then return msg end
    if r.retry then
        moveTo(h,pos)
        return msg.." • direct fallback"
    end
    local point=r.points[r.index]
    while point do
        local delta=point.Position-here
        local gap=vector.magnitude(delta*Vector3.new(1,0,1))
        if gap>2 or math.abs(delta.Y)>5 then
            if gap<r.best-0.5 then r.best=gap r.progress=now end
            if point.Action==Enum.PathWaypointAction.Jump and r.jumped~=r.index then
                h.Jump=true
                r.jumped=r.index
            end
            moveTo(h,point.Position)
            return msg
        end
        r.index+=1
        r.best=math.huge
        r.progress=now
        point=r.points[r.index]
    end
    moveTo(h,pos)
    return msg
end
local function promptPos(prompt)
    local parent=prompt.Parent
    if parent:IsA("Attachment") then return parent.WorldPosition end
    if parent:IsA("BasePart") or parent:IsA("Model") then return parent:GetPivot().Position end
end
function Build.zoneNumber(zone)
    local n=tonumber((zone:GetAttribute("Zone"))) or tonumber((zone:GetAttribute("ZoneId")))
        or tonumber(zone.Name) or tonumber((zone.Name:lower():match("^zone[%s_%-]*(%d+)$")))
        or table.find(Build.zones,zone.Name)
    if n and Build.zones[n] then return n end
end
local function farmGround(id,here)
    local folder=child(child(workspace,"Lobby"),"TreeZones")
    if not folder then return end
    local best,dist,step,delta=nil,math.huge,nil,math.huge
    for _,zone in ipairs(folder:GetChildren()) do
        local ground=zone:FindFirstChild("Ground",true)
        if not ground or not ground:IsA("BasePart") then continue end
        local n=Build.zoneNumber(zone) or Build.zoneNumber(ground)
        if n and (id==0 or n==id) then
            local gap=vector.magnitude((ground.Position-here)*flat)
            if gap<dist then best,dist=ground,gap end
        elseif n and math.abs(n-id)<delta then
            step,delta=ground,math.abs(n-id)
        end
    end
    -- While a distant zone streams in, walk via the closest loaded zone number.
    return best,step
end
local function inFarmZone(id,ground,pos)
    return id==0 or contains(ground,pos)
end
-- 0086 QuestGuide.readSources associates ground models by pivot within one stud.
local guideRaw,guideIndex
local function groundIndex()
    local trees=child(child(game:GetService("ReplicatedStorage"),"EggGame"),"Trees")
    local raw=trees and trees:GetAttribute("GuideGroundFruits")
    if raw==guideRaw then return guideIndex end
    guideRaw,guideIndex=raw,nil
    if type(raw)~="string" or #raw==0 or #raw>1048576 then return end
    local http=game:GetService("HttpService")
    local ok,rows=pcall(http.JSONDecode,http,raw)
    if not ok or type(rows)~="table" or #rows>4096 then return end
    local index={}
    for _,row in ipairs(rows) do
        if type(row)=="table" and type(row[1])=="number" and type(row[5])=="string"
            and type(row[2])=="number" and type(row[3])=="number" and type(row[4])=="number" then
            local pos=Vector3.new(row[2],row[3],row[4])
            if vector.magnitude(pos)<1e6 then
                local cell=math.floor(pos.X)
                index[cell]=index[cell] or {}
                table.insert(index[cell],{pos=pos,name=row[5],mutation=type(row[6])=="string" and row[6] or "Normal"})
            end
        end
    end
    guideIndex=index
    return index
end
function Build.marked(text)
    if type(text)~="string" then return false end
    local plain=text:gsub("<[^>]->",""):gsub("(%d),(%d%d%d)","%1%2")
    for number in plain:gmatch("([%d%.]+)%s*%%") do
        if tonumber(number)==1000 then return true end
    end
    return false
end
function Build.specialFruit(item)
    if Build.marked(item.Name) or Build.marked(item:GetAttribute("Fruit"))
        or Build.marked(item:GetAttribute("Mutation")) then return true end
    for _,v in ipairs(item:GetDescendants()) do
        if v:IsA("TextLabel") or v:IsA("TextButton") then
            if v.Visible and Build.marked(v.Text) then return true end
        elseif v:IsA("ProximityPrompt") and (Build.marked(v.ObjectText) or Build.marked(v.ActionText)) then
            return true
        end
    end
    return false
end
local function allowedFruit(item,index)
    if not item:IsA("Model") then return false end
    local owner=item:GetAttribute("OnlyFor")
    if owner~=nil and owner~=player.UserId then return false end
    if opt.special and not Build.specialFruit(item) then return false end
    if opt.tier[1]=="All" and opt.mutation[1]=="All" then return true end
    local name=item:GetAttribute("Fruit")
    local mutation=item:GetAttribute("Mutation")
    if type(name)~="string" then name=nil end
    if type(mutation)~="string" then mutation=nil end
    if index then
        local pos=item:GetPivot().Position
        if not (vector.magnitude(pos)<1e6) then return false end
        local cell=math.floor(pos.X)
        for x=cell-1,cell+1 do
            local bucket=index[x]
            if bucket then
                for _,row in ipairs(bucket) do
                    if vector.magnitude(pos-row.pos)<1 then
                        if (name and name~=row.name) or (mutation and mutation~=row.mutation) then return false end
                        name,mutation=row.name,row.mutation
                    end
                end
            end
        end
    end
    return matchesFruit(name,mutation,opt.tier,opt.mutation)
end
local function filterIndex()
    if opt.tier[1]~="All" or opt.mutation[1]~="All" then return groundIndex() end
end
local function findFruitPrompt(folder,here,ground)
    if not folder then
        report(fruitInfo,"Waiting for GroundFruits")
        return
    end
    local best,dist,chosen=nil,math.huge,nil
    local index=filterIndex()
    local available=0
    for _,item in ipairs(folder:GetChildren()) do
        if not allowedFruit(item,index) then continue end
        local p=item:FindFirstChildWhichIsA("ProximityPrompt",true)
        if not p or p.Name=="StealPrompt" or p.Name=="EggPrompt" then continue end
        if not p.Enabled then continue end
        local pos=promptPos(p)
        local zone=opt.chop and opt.zone==0 and opt.patrol or opt.zone
        if pos and inFarmZone(zone,ground,pos) then
            available+=1
            local gap=vector.magnitude(pos-here)
            if gap<dist then best,dist,chosen=p,gap,item end
        end
    end
    report(fruitInfo,tostring(available).." ready in selected zone")
    return best,dist,chosen
end
local function axeSwing(char,h)
    local tool=char:FindFirstChildOfClass("Tool")
    if not tool or not tags:HasTag(tool,"EggGameAxe") then
        local bag=player:FindFirstChildOfClass("Backpack")
        if bag then
            for i,t in ipairs(bag:GetChildren()) do
                if i>512 then break end
                if t:IsA("Tool") and tags:HasTag(t,"EggGameAxe") then h:EquipTool(t) return "Equipping axe" end
            end
        end
        return "Axe missing"
    end
    if tool.Enabled and os.clock()>=nextHit and ready() and player.Character==char and h.Health>0 then
        nextHit=os.clock()+Build.cooldown+0.03
        tool:Activate()
        tool:Deactivate()
    end
    return "Swing"
end
-- 0036 FruitRun uses ForestCurtain and exit from PvP. 0733 Zones uses local X/Z.
local function inLobby(zones,p)
    return zones.isLobby(p) and not zones.isPvP(p) and not zones.isSafe(p)
end
local function landingPoint(center,curtain,here,valid)
    local delta=(center-curtain)*Vector3.new(1,0,1)
    local length=vector.magnitude(delta)
    if not (length>0.01 and length<1e6) then return end
    local inward=delta/length
    local side=Vector3.new(-inward.Z,0,inward.X)
    local along=math.clamp(vector.dot(here-curtain,side),-Build.curtainLimit,Build.curtainLimit)
    for _,depth in ipairs({1,2,3,4}) do
        local base=curtain+inward*math.min(length,depth*Build.inset)
        for _,shift in ipairs({along,0}) do
            local p=base+side*shift
            if vector.magnitude(p)<1e6 and valid(p) then return p end
        end
    end
end
local function endTrip(message)
    opt.tpNow=false
    trip={message=message}
    return message
end
local function returnTP(char,h,root,here,approach)
    if opt.tpNow and trip and trip.message then trip=nil end
    if trip and trip.message then return trip.message end
    local lobby=child(workspace,"Lobby")
    local plate=child(lobby,"Plate")
    local curtain=child(lobby,"ForestCurtain")
    if not plate or not plate:IsA("BasePart") then return "TP • missing Lobby.Plate" end
    local zones={
        isLobby=function(p) return contains(plate,p) end,
        isPvP=inTrees,
        isSafe=function(p) return inParts(child(workspace,"Plots"),"Plate",p) end,
    }
    if not ready() or player.Character~=char or h.Health<=0 or root.Parent~=char then return "TP paused" end
    local now=os.clock()
    if trip and trip.landed then
        if now<trip.landed+Build.hold then return "TP • checking arrival" end
        if inLobby(zones,here) then return endTrip("In lobby") end
        return endTrip("TP did not hold • stopped")
    end
    if inLobby(zones,here) or (not opt.tpNow and zones.isSafe(here)) then
        return endTrip("Already in lobby or plot")
    end
    if root.Anchored or h.SeatPart then return "TP • waiting for free character" end
    if not trip then
        local function valid(p) return inLobby(zones,p) end
        local point=approach
        if not point and curtain and curtain:IsA("Model") then
            point=landingPoint(plate.Position,curtain:GetPivot().Position,here,valid)
        end
        if not point then
            local q=plate.CFrame:PointToObjectSpace(here)
            local x=math.max(0,plate.Size.X/2-Build.inset)
            local z=math.max(0,plate.Size.Z/2-Build.inset)
            for _,scale in ipairs({1,0.9,0.75,0.5,0}) do
                local p=plate.CFrame:PointToWorldSpace(Vector3.new(
                    math.clamp(q.X,-x,x)*scale,0,math.clamp(q.Z,-z,z)*scale))
                if vector.magnitude(p)<1e6 and valid(p) then point=p break end
            end
        end
        if not point then return endTrip("TP • no valid lobby landing") end
        local t={point=point,approach=approach~=nil,deadline=now+Build.streamWait,root=root}
        trip=t
        task.spawn(function()
            pcall(function() player:RequestStreamAroundAsync(point,Build.streamWait) end)
            t.streamed=true
        end)
        return "TP • loading lobby"
    end
    local t=trip
    if not t.streamed and now<t.deadline then return "TP • loading lobby" end
    local function validLanding(p)
        if t.approach then return inTrees(p) and not zones.isLobby(p) and not zones.isSafe(p) end
        return inLobby(zones,p)
    end
    if root~=t.root or not validLanding(t.point) then return endTrip("TP • destination changed") end
    local query=RaycastParams.new()
    query.FilterType=Enum.RaycastFilterType.Exclude
    query.FilterDescendantsInstances={char,curtain}
    query.RespectCanCollide=true
    local origin=Vector3.new(t.point.X,plate.Position.Y+plate.Size.Y/2+12,t.point.Z)
    local hit=workspace:Raycast(origin,Vector3.new(0,-32,0),query)
    local floor
    if hit and hit.Normal.Y>=0.7 and hit.Material~=Enum.Material.Water then
        floor=hit.Position
    elseif not t.approach and not hit and plate.CanCollide and plate.CFrame.UpVector.Y>0.99 then
        floor=Vector3.new(t.point.X,plate.Position.Y+plate.Size.Y/2,t.point.Z)
    else
        return endTrip("TP • no walkable floor")
    end
    local goal=floor+Vector3.new(0,landingHeight(char,h,root),0)
    if not (vector.magnitude(goal)<1e6) or not validLanding(goal) then return endTrip("TP • invalid ground") end
    if not opt.tpNow and not (opt.safe and (player:GetAttribute("CarriedFruit")~=nil
        or player:GetAttribute("CarriedGift")~=nil)) then return endTrip("TP cancelled") end
    -- native-southerner.jump: clear momentum and the previous WalkToPoint.
    t.landed=now
    jumpTo(h,root,goal)
    return t.approach and "TP • approaching curtain" or "TP • checking arrival"
end
-- 0168 TravelButtons + Theme.chunky: Travel.Buttons.{Base,Trees}.Button.
local function pressTravel(e)
    local label=e and "Farm" or "Base"
    local screen=child(gui,"Travel")
    local buttons=child(screen,"Buttons")
    local base=child(buttons,e and "Trees" or "Base")
    local b=child(base,"Button")
    if e and e.button~=b then
        if e.connection then e.connection:Disconnect() e.connection=nil end
        e.button=b
        if b and b:IsA("GuiButton") then
            e.connection=b.Activated:Connect(function()
                if farmEntry==e then e.activated=os.clock() end
            end)
        end
    end
    if not b or not b:IsA("GuiButton") or not screen.Enabled or not buttons.Visible or not base.Visible
        or not b.Visible or not b.Active or not b.Interactable or b.AbsoluteSize.X<=0 or b.AbsoluteSize.Y<=0 then
        return false,label.." unavailable"
    end
    local point=b.AbsolutePosition+b.AbsoluteSize/2
    local mouse=Enum.UserInputType.MouseButton1
    if not unobstructed(b,point) then return false,label.." covered" end
    local device,err=getDevice()
    if not device then return false,err end
    if not ready() or input:IsMouseButtonPressed(mouse) then return false,"Waiting for input" end
    local pressed=false
    local ok,problem=pcall(function()
        device:SendMousePosition(point)
        if e and (farmEntry~=e or e.activated or opt.train or not (opt.chop or opt.fruit or opt.walk)) then return end
        if not e and not opt.train then return end
        if not ready() or input:IsMouseButtonPressed(mouse) or not b.Parent
            or not buttons.Visible or not base.Visible or not b.Visible or not unobstructed(b,point) then return end
        pressed=true
        device:SendMouseButton(point,mouse,true,1)
    end)
    if pressed then
        local function up() device:SendMouseButton(point,mouse,false,1) end
        if not pcall(up) and not pcall(up) then return false,"Mouse release failed" end
    end
    if not ok then return false,tostring(problem) end
    return pressed,"Waiting for "..label
end
local function startFarm(e,here)
    if inTrees(here) then
        resetEntry(false)
        report(tpStatus,"Farm • in tree zone")
        return
    end
    stop()
    local now=os.clock()
    e.origin=e.origin or here
    if e.activated then
        -- The map can land just outside TreeZones.Ground at the entrance.
        if now-e.activated>=0.35 and vector.magnitude(here-e.origin)>3 then
            resetEntry(false)
            report(tpStatus,"Farm • arrived")
            return
        end
        if now-e.activated<4 then return "Farm • waiting for arrival" end
        resetEntry(false)
        report(tpStatus,"Farm activated • walking to targets")
        return
    end
    if now<e.nextTry then return e.message end
    e.started=e.started or now
    if e.attempts>=2 or now-e.started>=5 then
        resetEntry(false)
        report(tpStatus,"Farm • walking to zone")
        return
    end
    local sent,reason=pressTravel(e)
    if sent then
        e.attempts+=1
        e.nextTry=now+2
        e.message="Farm • waiting for activation"
    else
        e.nextTry=now+0.5
        e.message="Farm • "..tostring(reason)
    end
    return e.message
end
local function trainAtBase(char,h,root,plot)
    release()
    local here=root.Position
    local active=player:GetAttribute("Training")==true
    if not training then training={} end
    local t=training
    if active or contains(child(plot,"Plate"),here) then t.walk=true end
    if not t.walk then
        stopWalk()
        local now=os.clock()
        if t.pressed then
            if now-t.pressed<4 then return "Training • waiting for Base" end
            t.walk=true
            report(tpStatus,"Base not confirmed • walking")
        elseif not t.exited and inTrees(here) then
            t.exited=true
            t.leaving=now
            return "Training • leaving PvP for Base"
        else
            t.started=t.started or now
            local sent,reason=pressTravel(nil)
            if sent then
                t.pressed=now
                report(tpStatus,"Training • Base clicked")
                return "Training • waiting for Base"
            end
            if now-t.started<3 then return "Training • "..reason end
            t.walk=true
            report(tpStatus,reason.." • walking")
        end
    end
    if not active then
        local zone=child(child(plot,"Base"),"Training")
        local spot=child(zone,"TrainingSpot") or child(zone,"TrainingLog")
        if not spot then stopWalk() return "Waiting for training spot" end
        local pos=spot:GetPivot().Position
        if vector.magnitude((here-pos)*Vector3.new(1,0,1))>2 then
            return travel(h,here,spot,pos,0,"Walking to training")
        end
    end
    stopWalk()
    return (active and "Training • " or "Waiting for training • ")..axeSwing(char,h)
end
local quickAttempt
cancelFilterPickup=function()
    if held then release() nextPickup=0 end
    quickAttempt=nil
    if route and route.farm=="fruit" then stopWalk() end
end
local function pickup(p,d)
    local now=os.clock()
    local duration=p.HoldDuration
    if held then return "Holding • "..p.ActionText end
    if not (duration>=0 and duration<=30 and d>=0 and d<=p.MaxActivationDistance)
        or not p.Parent or not p.Enabled or not ready() then return "Pickup paused" end
    if now<nextPickup then return "Waiting • "..p.ActionText end
    local attempt=quickAttempt
    if opt.instant and (not attempt or attempt.prompt~=p or now-attempt.time>=duration+2) then
        local action=p.ActionText
        quickAttempt={prompt=p,time=now}
        nextPickup=now+0.13
        local ok,err=pcall(function()
            if duration>0 then p.HoldDuration=0 end
            if p.Parent and p.Enabled and ready() and p.ActionText==action then
                held=p
                releaseAt=now
                p:InputHoldBegin()
            end
        end)
        release()
        if duration>0 and p.Parent and p.HoldDuration==0 then p.HoldDuration=duration end
        if not ok then return "Pickup error • "..tostring(err) end
        return "Instant • "..action
    end
    if opt.instant and attempt and attempt.prompt==p and now-attempt.time<0.65 then
        return "Checking pickup • "..p.ActionText
    end
    held=p
    releaseAt=now+duration+0.08
    nextPickup=releaseAt+0.45
    p:InputHoldBegin()
    return "Holding • "..p.ActionText
end
-- 0086 QuestGuide.readBag counts matching Tools in both containers.
local function fruitCount(char,key)
    local bag=player:FindFirstChildOfClass("Backpack")
    if not bag then return nil end
    local count=0
    for _,container in ipairs({char,bag}) do
        for i,item in ipairs(container:GetChildren()) do
            if i>2048 then return nil end
            if item:IsA("Tool") and item:GetAttribute("Fruit")==key then count+=1 end
        end
    end
    return count
end
local function gatePoints(plate,curtain,blocker)
    local gate=blocker and blocker.Position or curtain:GetPivot().Position
    local toward=(plate.Position-gate)*Vector3.new(1,0,1)
    local length=vector.magnitude(toward)
    if not (length>0.1 and length<1e6) then return end
    local inward=toward/length
    local origin=Vector3.new(gate.X,plate.Position.Y+plate.Size.Y/2,gate.Z)
    local function safe(p)
        return contains(plate,p) and not inTrees(p) and not inParts(child(workspace,"Plots"),"Plate",p)
    end
    local goal=landingPoint(plate.Position,origin,origin,safe)
    if not goal then
        for distance=20,math.min(length,96),4 do
            local p=origin+inward*distance
            if safe(p) then goal=p break end
        end
    end
    if not goal then return nil,nil,origin end
    local deeper=goal+inward*Build.gateDistance
    if safe(deeper) then goal=deeper end
    -- Prefer the requested clearance. Never land in a plot or inside the lobby.
    local function approachAt(distance)
        local p=origin-inward*distance
        if inTrees(p) and not contains(plate,p) and not inParts(child(workspace,"Plots"),"Plate",p) then
            return p
        end
    end
    for distance=Build.returnDistance,48,2 do
        local p=approachAt(distance)
        if p then return goal,p,origin end
    end
    for distance=Build.returnDistance-2,12,-2 do
        local p=approachAt(distance)
        if p then return goal,p,origin end
    end
    return goal,nil,origin
end
-- Keep a position only. The streamed model itself may disappear in distant zones.
function Build.rememberGate()
    local lobby=child(workspace,"Lobby")
    local curtain=child(lobby,"ForestCurtain")
    local blocker=child(curtain,"Blocker")
    if blocker and blocker:IsA("BasePart") then
        Build.lastGate=blocker.Position
    elseif curtain and curtain:IsA("Model") and curtain:FindFirstChildWhichIsA("BasePart",true) then
        Build.lastGate=curtain:GetPivot().Position
    end
    return Build.lastGate
end
function Build.requestGate(d,point)
    local now=os.clock()
    d.loadingSince=d.loadingSince or now
    if d.loading or now<(d.nextLoad or 0) then return end
    d.loading=true
    d.nextLoad=now+Build.streamWait+1
    task.spawn(function()
        pcall(function() player:RequestStreamAroundAsync(point,Build.streamWait) end)
        d.loading=false
    end)
end
local function deliverFruit(d,char,h,root,here)
    release()
    local lobby=child(workspace,"Lobby")
    local plate=child(lobby,"Plate")
    local curtain=child(lobby,"ForestCurtain")
    local blocker=child(curtain,"Blocker")
    if root.Anchored or h.SeatPart then stopWalk() return "Fruit • waiting for character" end
    if blocker and not blocker:IsA("BasePart") then blocker=nil end
    if not plate or not plate:IsA("BasePart") or not curtain or not curtain:IsA("Model")
        or not (blocker or curtain:FindFirstChildWhichIsA("BasePart",true)) then
        local point=Build.lastGate or (plate and plate:IsA("BasePart") and plate.Position) or Vector3.zero
        Build.requestGate(d,point)
        if os.clock()-d.loadingSince>=Build.streamWait then
            local first,step=farmGround(1,here)
            local toward=Build.lastGate or (first or step) and (first or step).Position
            if toward and vector.magnitude((toward-here)*flat)>12 then
                return travel(h,here,workspace,toward,10,"Fruit • loading gate while walking")
            end
        end
        stopWalk()
        return "Fruit • streaming lobby gate"
    end
    if not d.goal then
        d.goal,d.approach,d.gate=gatePoints(plate,curtain,blocker)
        if not d.goal or (not d.approach and vector.magnitude((d.gate-here)*flat)>Build.returnDistance+2) then
            Build.requestGate(d,d.gate or plate.Position)
            if os.clock()-d.loadingSince<Build.streamWait then
                d.goal=nil
                stopWalk()
                return "Fruit • loading forest entrance"
            end
            if not d.goal then
                if d.gate and vector.magnitude((d.gate-here)*flat)>10 then
                    return travel(h,here,curtain,d.gate,7,"Fruit • approaching entrance")
                end
                stopWalk()
                return "Fruit • no valid lobby floor near entrance"
            end
        end
    end
    if not d.walk then
        stopWalk()
        if trip and trip.approach and trip.landed then
            if os.clock()-trip.landed<Build.hold then return "Fruit • checking TP landing" end
            local errorXZ=vector.magnitude((here-trip.point)*flat)
            if errorXZ>6 and inTrees(here) then
                d.notice="TP moved • walking from current position"
            end
        elseif d.approach and inTrees(here) and not (trip and trip.message) then
            local clearance=vector.magnitude((d.approach-d.gate)*flat)
            local gapToGate=vector.magnitude((here-d.gate)*flat)
            if gapToGate>clearance+2 and vector.magnitude((here-d.approach)*flat)>3 then
                local msg=returnTP(char,h,root,here,d.approach)
                return msg.." • "..math.round(clearance).." studs"
            end
        end
        d.walk=true
        trip=nil
        opt.tpNow=false
    end
    if blocker and blocker.CanCollide and not (contains(plate,here) and not inTrees(here)) then
        local gateGap=vector.magnitude((d.gate-here)*flat)
        if gateGap>9 then
            return travel(h,here,blocker,d.gate,7,"Fruit • approaching closed curtain")
        end
        stopWalk()
        return "Fruit • at gate, waiting for curtain to open"
    end
    local gap=vector.magnitude((d.goal-here)*Vector3.new(1,0,1))
    if gap>1.5 then
        return travel(h,here,plate,d.goal,0,d.notice or "Walking fruit through curtain")
    end
    stopWalk()
    d.waiting=d.waiting or os.clock()
    if os.clock()-d.waiting>Build.bagWait then
        if not d.extended then
            d.extended=true
            local delta=(plate.Position-d.goal)*Vector3.new(1,0,1)
            local distance=vector.magnitude(delta)
            if distance>Build.gateDistance then
                local nextPoint=d.goal+delta*(Build.gateDistance/distance)
                if contains(plate,nextPoint) and not inTrees(nextPoint)
                    and not inParts(child(workspace,"Plots"),"Plate",nextPoint) then
                    d.goal=nextPoint
                    d.waiting=nil
                    return "Still carrying • walking farther into lobby"
                end
            end
        end
        return "Still carrying • delivery not confirmed"
    end
    return "Fruit • waiting for carry to clear"
end
local function checkDelivery(d,char)
    local now=os.clock()
    d.ended=d.ended or now
    local after=fruitCount(char,d.key)
    if d.before and after and after>d.before then
        return true,string.format("%s • %d → %d",d.key,d.before,after),true
    end
    if now-d.ended>=Build.bagWait then return true,d.key.." • bag increase not confirmed" end
    return false,"Checking bag • "..d.key
end
local function resetAfterFruit(char,h,root,plot)
    if not opt.respawn or not ready() or player.Character~=char or root.Parent~=char
        or h.Parent~=char or h.Health<=0 or player:GetAttribute("CarriedFruit")~=nil
        or player:GetAttribute("CarriedGift")~=nil then return end
    local here=root.Position
    if inTrees(here) or not (contains(child(child(workspace,"Lobby"),"Plate"),here)
        or contains(child(plot,"Plate"),here)) then return end
    stop()
    resetEntry(false)
    respawn={previous=char,started=os.clock()}
    local ok,err=pcall(function() h.Health=0 end)
    if not ok then
        respawn=nil
        return "Reset failed • "..tostring(err)
    end
    return "Fruit received • waiting for respawn"
end
local function waitForRespawn(char,h,root)
    if not respawn then return end
    if char==respawn.previous then
        if h and h.Health>0 and os.clock()-respawn.started>=5 then
            respawn=nil
            return "Reset not confirmed • resuming"
        end
        return "Waiting for respawn"
    end
    if not char or not root or not h or h.Health<=0 or root.Anchored
        or not char:IsDescendantOf(workspace) or not player:FindFirstChildOfClass("Backpack") or not ready() then
        return "Waiting for new character"
    end
    respawn=nil
    quickAttempt=nil
    nextHit,nextPickup=0,0
    resetEntry(not opt.train and (opt.chop or opt.fruit or opt.walk))
    return "Respawned • resuming"
end
local function tickFarm()
    Build.rememberGate()
    local char=player.Character
    local root=child(char,"HumanoidRootPart")
    local h=char and char:FindFirstChildOfClass("Humanoid")
    if respawn then
        local message=waitForRespawn(char,h,root)
        report(tpStatus,message)
        return message
    end
    if not ready() or not root or not h or h.Health<=0 then
        stop()
        return not focused and "Paused • window inactive" or menu.MenuIsOpen and "Paused • menu open"
            or input:GetFocusedTextBox() and "Paused • text input" or "Paused • waiting for character"
    end
    local here=root.Position
    local id=player:GetAttribute("PlotId")
    local plot=id and child(child(workspace,"Plots"),"Plot"..id)
    local fruit=player:GetAttribute("CarriedFruit")
    local carrying=fruit~=nil or player:GetAttribute("CarriedGift")~=nil
    if delivery and fruit~=delivery.key then
        stop()
        trip=nil
        opt.tpNow=false
        local done,message,received=checkDelivery(delivery,char)
        report(bagStatus,message)
        if done or fruit~=nil then delivery=nil end
        if received and not carrying then
            local resetStatus=resetAfterFruit(char,h,root,plot)
            if resetStatus then
                report(tpStatus,resetStatus)
                return resetStatus
            end
        end
        if fruit==nil then return message end
    end
    if delivery and not opt.safe and not opt.tpNow and not delivery.manual then
        delivery=nil
        trip=nil
        stop()
        report(bagStatus,"Auto return off")
    end
    if type(fruit)=="string" and (opt.safe or opt.tpNow or (delivery and delivery.manual)) then
        if not delivery or opt.tpNow and delivery.walk then
            trip=nil
            delivery={key=fruit,before=fruitCount(char,fruit),manual=opt.tpNow}
            report(bagStatus,"Carrying • "..fruit)
        end
        local message=deliverFruit(delivery,char,h,root,here)
        report(tpStatus,message)
        return message
    end
    if training and training.leaving and not carrying and not opt.tpNow then
        stop()
        if inTrees(here) and os.clock()-training.leaving<5 and not (trip and trip.message) then
            return "Training • "..returnTP(char,h,root,here)
        end
        training.leaving=nil
        trip=nil
    end
    if trip and not carrying and not opt.tpNow then
        trip=nil
        stop()
        return "Carry ended"
    end
    if opt.tpNow or (opt.safe and carrying) then
        stop()
        local msg=returnTP(char,h,root,here)
        report(tpStatus,msg)
        return msg
    end

    if carrying then stop() return "Carrying • Auto TP off" end
    if opt.train then return trainAtBase(char,h,root,plot) end
    if farmEntry then
        local message=startFarm(farmEntry,here)
        if message then report(tpStatus,message) return message end
    end
    local p,d,fruitItem
    if not opt.fruit then report(fruitInfo,"Off") end

    local ground,step
    local patrol=opt.chop and opt.zone==0
    local zone=patrol and opt.patrol or opt.zone
    if opt.chop or opt.fruit or opt.walk then
        ground,step=farmGround(zone,here)
        if zone~=0 and not ground then
            if step and vector.magnitude((step.Position-here)*flat)>4 then
                return travel(h,here,step,step.Position,0,"Loading • "..zoneNames[zone+1],
                    opt.chop and "chop" or opt.fruit and "fruit" or "walk")
            end
            stop()
            if patrol then
                opt.emptySince=opt.emptySince or os.clock()
                if os.clock()-opt.emptySince>=Build.streamWait then
                    Build.beginZone(zone%#Build.zones+1)
                end
            end
            return "Waiting for zone • "..zoneNames[zone+1]
        end
        if opt.walk then
            if not contains(ground,here) then
                return travel(h,here,ground,ground.Position,0,"Running to "..zoneNames[zone+1],"walk")
            end
            opt.walk=false
            stop()
            return "Arrived • "..zoneNames[zone+1]
        end
    end
    if opt.fruit then p,d,fruitItem=findFruitPrompt(child(workspace,"GroundFruits"),here,ground) end
    if not p or not opt.instant then quickAttempt=nil end
    if held and (held~=p or os.clock()>=releaseAt or d>held.MaxActivationDistance) then release() end
    if p then
        if d>p.MaxActivationDistance*0.9 then return travel(h,here,p,promptPos(p),p.MaxActivationDistance*0.45,"Approaching "..p.Name,"fruit") end
        stopWalk()
        if fruitItem and (not opt.fruit or fruitItem.Parent~=child(workspace,"GroundFruits")
            or not p:IsDescendantOf(fruitItem) or not allowedFruit(fruitItem,filterIndex())) then
            release()
            return "Fruit filter changed"
        end
        return pickup(p,d)
    end
    if opt.chop then
        local best,dist=nil,math.huge
        local lastTree=opt.lastTree
        if patrol and lastTree and (not lastTree.Parent or lastTree:GetAttribute("State")~="Standing"
            or (lastTree:GetAttribute("Health") or 1)<=0) then
            opt.visited[opt.lastPos]=true
            opt.lastTree,opt.lastPos=nil,nil
        end
        for _,tree in ipairs(tags:GetTagged("FruitTree")) do
            if tree:IsDescendantOf(workspace) and tree:IsA("Model") and tree:GetAttribute("State")=="Standing"
                and (tree:GetAttribute("Health") or 1)>0 then
                local pos=tree:GetPivot().Position
                if not inFarmZone(zone,ground,pos) then continue end
                if patrol and opt.visited[pos] then continue end
                local gap=vector.magnitude((pos-here)*Vector3.new(1,0,1))-math.clamp(tree:GetAttribute("TrunkRadius") or 0,0,100)
                if gap<dist then best,dist=tree,gap end
            end
        end
        if best then
            opt.emptySince=nil
            if patrol then opt.lastTree=best opt.lastPos=best:GetPivot().Position end
            if dist>Build.reach-1 then
                local radius=math.clamp(best:GetAttribute("TrunkRadius") or 0,0,100)
                return travel(h,here,best,best:GetPivot().Position,radius+Build.reach*0.6,"Approaching "..best.Name,"chop")
            end
            stopWalk()
            return "Chop • "..axeSwing(char,h)
        end
    end
    if ground and (opt.chop or opt.fruit) then
        local label=zoneNames[zone+1]
        if not contains(ground,here) and (zone~=0 or not inTrees(here)) then
            opt.emptySince=nil
            return travel(h,here,ground,ground.Position,0,"Running to "..label,opt.chop and "chop" or "fruit")
        end
        stopWalk()
        if patrol then
            opt.emptySince=opt.emptySince or os.clock()
            if os.clock()-opt.emptySince>=Build.streamWait then
                Build.beginZone(zone%#Build.zones+1)
                return "Next zone • "..zoneNames[opt.patrol+1]
            end
        end
        return "Waiting for targets • "..label
    end
    stopWalk()
    return "Idle"
end
local running=true
local function shutdown()
    if not running then return end
    running=false
    respawn=nil
    resetEntry(false)
    runService:UnbindFromRenderStep(runName)
    unmountAppearance()
    stop()
    for _,c in ipairs(connections) do c:Disconnect() end
end
bind(hub.Gui.Destroying,shutdown)
task.spawn(function()
    while running and hub.Gui.Parent do
        local ok,msg=pcall(tickFarm)
        if not ok then
            stop()
            if last[status]~=tostring(msg) then warn("[TPReturn v14] "..tostring(msg)) end
        end
        report(status,tostring(msg))
        if not respawn and ready() then
            local success,result=pcall(tap)
            report(pops,success and result or tostring(result))
        end
        task.wait(0.13)
    end
    shutdown()
end)

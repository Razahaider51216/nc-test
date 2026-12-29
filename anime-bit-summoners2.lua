local ncTier = tostring(rawget(_G, "LRM_KeyTier") or LRM_KeyTier or ""):lower()
local DevilPrivateFeatures = { premium = (ncTier == "" or ncTier == "premium") }
do
	local _te = (type(getgenv) == "function" and getgenv()) or _G
	pcall(function() _te.DevilPrivateFeatures = DevilPrivateFeatures end)
	pcall(function() _G.DevilPrivateFeatures = DevilPrivateFeatures end)
end
-- [NC_FLOW_PRESENCE_BEGIN]
do
	local _ncEnv = (type(getgenv) == "function" and getgenv()) or _G
	local _ncFlowKey = type(_ncEnv.__NC_FLOW_KEY) == "string" and _ncEnv.__NC_FLOW_KEY or nil
	pcall(function() _ncEnv.__NC_FLOW_KEY = nil end)
	local _ncSeq = (tonumber(_ncEnv.__NC_PRESENCE_SEQ) or 0) + 1
	_ncEnv.__NC_PRESENCE_SEQ = _ncSeq
	if type(_ncEnv.__NC_PRESENCE_STOP) == "function" then
		pcall(_ncEnv.__NC_PRESENCE_STOP)
	end
	if type(task) == "table" and type(task.spawn) == "function" then
		task.spawn(function()
			local okSvc, HttpService, Players = pcall(function()
				return game:GetService("HttpService"), game:GetService("Players")
			end)
			if not okSvc or not HttpService or not Players then return end
			local reqFn = (type(request) == "function" and request)
				or (type(http_request) == "function" and http_request)
				or (type(http) == "table" and type(http.request) == "function" and http.request)
				or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
			if type(reqFn) ~= "function" then return end

			local lp = Players.LocalPlayer
			local waitStart = os.clock()
			while not lp and (os.clock() - waitStart) < 15 do
				task.wait(0.25)
				lp = Players.LocalPlayer
			end
			if not lp or _ncEnv.__NC_PRESENCE_SEQ ~= _ncSeq then return end

			local ENDPOINT = "https://devil-hub.dev/api/runtime/presence"
			local function postJson(payload)
				local okEnc, body = pcall(function() return HttpService:JSONEncode(payload) end)
				if not okEnc or type(body) ~= "string" then return nil end
				local okReq, res = pcall(reqFn, {
					Url = ENDPOINT,
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json", ["Accept"] = "application/json" },
					Body = body,
				})
				if not okReq or type(res) ~= "table" then return nil end
				local code = tonumber(res.StatusCode or res.Status) or 0
				if code < 200 or code >= 300 then return nil, code end
				local raw = res.Body or res.body
				if type(raw) ~= "string" or raw == "" then return nil, code end
				local okDec, data = pcall(function() return HttpService:JSONDecode(raw) end)
				if okDec and type(data) == "table" then return data, code end
				return nil, code
			end

			local token = nil
			local intervalSec = 15
			local retries = { 0, 3, 8, 15 }
			for _, delaySec in ipairs(retries) do
				if _ncEnv.__NC_PRESENCE_SEQ ~= _ncSeq then return end
				if delaySec > 0 then task.wait(delaySec) end
				if _ncEnv.__NC_PRESENCE_SEQ ~= _ncSeq then return end
				local data = postJson({
					action = "flow_start",
					gameId = tonumber(game.GameId) or 0,
					placeId = tonumber(game.PlaceId) or 0,
					playerId = tostring(lp.UserId),
					jobId = tostring(game.JobId or ""),
					key = _ncFlowKey,
				})
				if type(data) == "table" and type(data.token) == "string" and data.token ~= "" then
					token = data.token
					local ms = tonumber(data.intervalMs)
					if ms and ms >= 5000 and ms <= 60000 then intervalSec = ms / 1000 end
					break
				end
			end
			_ncFlowKey = nil
			if not token or _ncEnv.__NC_PRESENCE_SEQ ~= _ncSeq then return end

			local active = true
			local leaveConn = nil
			local function stopPresence()
				if not active then return end
				active = false
				if leaveConn then pcall(function() leaveConn:Disconnect() end) leaveConn = nil end
				local tok = token
				token = nil
				if tok then
					task.spawn(function()
						postJson({ token = tok, state = "offline" })
					end)
				end
			end
			_ncEnv.__NC_PRESENCE_STOP = stopPresence
			pcall(function()
				leaveConn = Players.PlayerRemoving:Connect(function(plr)
					if plr == lp then stopPresence() end
				end)
			end)

			local fails = 0
			while active and _ncEnv.__NC_PRESENCE_SEQ == _ncSeq do
				task.wait(intervalSec)
				if not active or _ncEnv.__NC_PRESENCE_SEQ ~= _ncSeq or not token then break end
				local data, code = postJson({ token = token, state = "online" })
				if type(data) == "table" and data.ok then
					fails = 0
					if type(data.token) == "string" and data.token ~= "" then token = data.token end
					local ms = tonumber(data.intervalMs)
					if ms and ms >= 5000 and ms <= 60000 then intervalSec = ms / 1000 end
				elseif code == 403 then
					active = false
					break
				else
					fails += 1
					if fails >= 10 then active = false break end
				end
			end
			if leaveConn then pcall(function() leaveConn:Disconnect() end) end
		end)
	end
end
-- [NC_FLOW_PRESENCE_END]
-- Null Core Anime Bit Summoners MAIN (PlaceId 87434180582990, UniverseId 10784927734)
do
	local env = (type(getgenv) == "function" and getgenv()) or _G
	if type(shared._ncAbsShutdown) == "function" then
		pcall(shared._ncAbsShutdown)
	end
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local token = {}
	env.NC_ABS_BOOT = token
	local function await(seconds, check)
		local deadline = os.clock() + seconds
		while not check() do
			if os.clock() > deadline then
				return false
			end
			task.wait(0.25)
		end
		return true
	end
	await(120, function()
		local ok, loaded = pcall(function() return game:IsLoaded() end)
		return not ok or loaded ~= false
	end)
	await(60, function() return Players.LocalPlayer ~= nil end)
	local here = await(game.PlaceId == 87434180582990 and 90 or 15, function()
		local sh = ReplicatedStorage:FindFirstChild("Shared")
		local rm = ReplicatedStorage:FindFirstChild("Remotes")
		return sh ~= nil and rm ~= nil and rm:FindFirstChild("Request") ~= nil and rm:FindFirstChild("Push") ~= nil
	end)
	if not here then
		warn("[NC HUB] Anime Bit Summoners not detected (ReplicatedStorage.Remotes.Request/Push missing). PlaceId=" .. tostring(game.PlaceId))
		pcall(function()
			game:GetService("StarterGui"):SetCore("SendNotification", { Title = "NC HUB", Text = "ไม่พบเกม Anime Bit Summoners (Remotes) - ไม่ได้โหลด", Duration = 8 })
		end)
		return nil
	end
	if env.NC_ABS_BOOT ~= token then
		return nil
	end
end
-- NC HUB UI from GUI/NCHub.luau. Each map keeps its own Studio actions.
local Renderer = (function()
local function createRenderer()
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
local LOGO_FILE = "NC_Crest_5536fc8a.png"
local LOGO_CACHE_FILES = {
    "NC_Crest_5536fc8a.png",
}
local LOGO_VERSION = "nc-crest-5536fc8a"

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
            env.NullCoreCrest5536fc8a = asset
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
                env.NullCoreCrest5536fc8a = asset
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
    if type(gethui) == "function" then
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
        Text = "-- FPS | --ms",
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
        Size = UDim2.fromOffset(159, 316),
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
                    pillStats.Text = string.format("%d FPS | %sms", math.floor(frames / frameTime + 0.5), readPing())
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
        local hintDown = buildHint("ScrollHintDown", UDim2.fromOffset(56, 378), true)
        local hintUp = buildHint("ScrollHintUp", UDim2.fromOffset(56, 60), false)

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
        title.Text = "UTF-8 report  |  Ctrl+C / Copy"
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
                local height = options.Height or 108
                api.NativeWindow:_ResizeComponent(self.Native, native.Card, height)
                -- A custom card holds the caller's own controls, not text: a text refresh (the language switch rewrites every
                -- paragraph body) must not shrink it back to a one line paragraph, so its text setters do nothing.
                local function keep() return native end
                native.SetDescription, native.SetTitle, native.SetValue = keep, keep, keep
                native.Card:GetPropertyChangedSignal("Size"):Connect(function()
                    if native.Card.Size.Y.Offset ~= height then
                        api.NativeWindow:_ResizeComponent(self.Native, native.Card, height)
                    end
                end)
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
                getSubLine = function() return "Null Core HUB | R1n UI" end,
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
            getSubLine = function() return "Null Core HUB | R1n UI" end,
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
        self.GameName = options.GameName or game.Name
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

local hub = createRenderer()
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
    local settled=false
    local function getOwnScreens()
        local list={}
        if hub.Gui then list[#list+1]=hub.Gui end
        if hub.FloatingGui and hub.FloatingGui~=hub.Gui then list[#list+1]=hub.FloatingGui end
        return list
    end
    local function discover()
        for _,gui in ipairs(getOwnScreens()) do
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
    local mapName = hub.GameName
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
            card.online.Text="- Online";card.members.Text="- Members"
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
        card.online=label(panel,"Online","... Online",70,131,84,16,11,Color3.fromRGB(181,186,200))
        box(panel,"MemberDot",160,135,8,8,Color3.fromRGB(128,132,142))
        card.members=label(panel,"Members","... Members",172,131,100,16,11,Color3.fromRGB(181,186,200))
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
    local function getOwnScreens()
        local list={}
        if hub.Gui then list[#list+1]=hub.Gui end
        if hub.FloatingGui and hub.FloatingGui~=hub.Gui then list[#list+1]=hub.FloatingGui end
        return list
    end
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
        for _,gui in ipairs(getOwnScreens()) do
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
hub.InstallGuiStudio = installGuiStudio
hub.InstallUiPolish = installUiPolish
return hub
end)()
local StudioTab = (function()
-- Studio tab with live GameHeroCard + 5 Supported Games strip + server actions.
local M={}
M.ResolveDevilLogo = Renderer.ResolveNullCoreLogo
function M.ResolveGameIcon(universeId,placeId)
    local gid=type(game.GameId)=="number" and game.GameId or 0
    local uid=tonumber(universeId) or (gid>0 and gid or 0)
    if uid>0 then return "rbxthumb://type=GameIcon&id="..tostring(uid).."&w=150&h=150" end
    local pid=tonumber(placeId) or (type(game.PlaceId)=="number" and game.PlaceId or 0)
    return "rbxthumb://type=Asset&id="..tostring(pid).."&w=150&h=150"
end
local function customHost(sec,height,boxed)
    if type(sec.AddCustom)=="function" then
        return sec:AddCustom({Height=height,Boxed=boxed})
    end
    return sec.Body
end
function M.Mount(window,options)
    local tab=window:AddTab({Id="Studio",Title="Studio",Icon="dashboard",Order=-100})
    local overview=tab:AddSection({Name="Game Overview",Column=1})
    local heroHost=customHost(overview,122,false)
    local heroRef
    if type(window.MountGameHero)=="function" then
        heroRef=window.MountGameHero(heroHost,options)
    else
        local card=Instance.new("Frame");card.Name="GameHeroCard";card.Size=UDim2.new(1,0,0,118);card.Parent=heroHost
        local thumb=Instance.new("ImageLabel");thumb.Name="GameThumbnail";thumb.Image=M.ResolveGameIcon(options.universeId,options.placeId);thumb.Parent=card
    end
    local mode=overview:AddParagraph({Name=options.gameName or "Anime Crusaders",Description=""})
    local stats=overview:AddParagraph({Name="Player Statistics",Description=""})
    local server=overview:AddParagraph({Name="Current Server",Description=""})

    local gamesSec=tab:AddSection({Name="Supported Games",Column=2})
    local gamesHost=customHost(gamesSec,108,false)
    if type(window.MountSupportedGames)=="function" then
        window.MountSupportedGames(gamesHost,options.universeId or game.GameId)
    end

    local quick=tab:AddSection({Name="Server & Quick Actions",Column=2})
    quick:AddButton({Name="Rejoin Server",Callback=options.onRejoin})
    quick:AddButton({Name="Server Hop",Callback=options.onServerHop})
    quick:AddButton({Name="Copy Diagnostic Report",Callback=options.onCopyReport})
    quick:AddButton({Name="Copy Job ID",Callback=function()
        if type(setclipboard)=="function" then setclipboard(tostring(game.JobId)) end
        window:Notify({Title="Copy Job ID",Description=tostring(game.JobId)})
    end})
    quick:AddInput({Name="Job ID",Default=options.defaultJobId or "",Placeholder="Paste JobId...",Callback=options.onJobIdChanged})
    quick:AddButton({Name="Join Job ID",Callback=options.onJoinJobId})

    local social=window:AddTab({Id="NCDiscord",Title="Discord & Community",Icon="discord",FullWidth=true,Order=910})
    local community=social:AddSection({Name="Discord & Community",Column=1})
    local function copy(name,url)
        community:AddButton({Name=name,Callback=function()
            if type(setclipboard)=="function" then setclipboard(url) end
            window:Notify({Title=name,Description=url})
        end})
    end
    copy("Copy Discord Invite",options.discordUrl or "https://discord.gg/GDY87PYt9n")
    copy("Buy Premium","https://devil-hub.dev/buy")
    copy("Copy Website",options.websiteUrl or "https://devil-hub.dev")
    community:AddParagraph({Name="About",Description=options.aboutText or ""})

    local last={}
    local function set(handle,index,text)
        text=tostring(text or "")
        if last[index]~=text then last[index]=text;handle:SetDescription(text) end
    end
    local function refresh()
        if heroRef and type(heroRef.Refresh)=="function" then heroRef.Refresh() end
        set(mode,1,(options.getModeBadge and options.getModeBadge() or "").." | "..(options.getSubLine and options.getSubLine() or ""))
        set(stats,2,options.getStatsText and options.getStatsText() or "")
        local players=game:GetService("Players")
        local okP,pCount=pcall(function() return #players:GetPlayers() end)
        set(server,3,string.format("Online: %d/%d | Place %s",okP and pCount or 1,tonumber(players.MaxPlayers) or 0,tostring(game.PlaceId)))
    end
    refresh()
    return {tab=tab,refresh=refresh}
end
return M


end)()
local installUiPolish = Renderer.InstallUiPolish

---------------------------------------------------------------- Spellex / External Config, Power Ladder, Auto Trade Helpers
local function applyExternalABSConfig(env, cfg, ctx)
    local ext = (type(env) == "table" and env.ABS_CONFIG) or rawget(_G, "ABS_CONFIG")
    if type(ext) ~= "table" then
        return false, {}
    end
    -- Consume once so re-running plain loadstring() in the same Roblox session does not re-apply stale PERF.NO_3D
    if type(env) == "table" and env.ABS_CONFIG == ext then
        env.ABS_CONFIG = nil
    end
    if rawget(_G, "ABS_CONFIG") == ext then
        rawset(_G, "ABS_CONFIG", nil)
    end
    local meta = {
        autoRedeemCodes = false,
        syncGameSettings = false,
        hideGui = false,
        isExternal = true,
    }
    local function pickBool(targetKey, ...)
        for i = 1, select("#", ...) do
            local k = select(i, ...)
            if type(ext[k]) == "boolean" then
                cfg[targetKey] = ext[k]
                return true
            end
        end
        return false
    end
    local function pickNum(targetKey, minV, maxV, ...)
        for i = 1, select("#", ...) do
            local k = select(i, ...)
            local n = tonumber(ext[k])
            if n ~= nil then
                n = math.floor(n)
                if minV then n = math.max(minV, n) end
                if maxV then n = math.min(maxV, n) end
                cfg[targetKey] = n
                return true
            end
        end
        return false
    end
    local function pickStr(targetKey, ...)
        for i = 1, select("#", ...) do
            local k = select(i, ...)
            if type(ext[k]) == "string" then
                cfg[targetKey] = ext[k]
                return true
            end
        end
        return false
    end
    local function joinList(val)
        if type(val) == "string" then return val end
        if type(val) == "table" then
            local out = {}
            for _, item in ipairs(val) do
                local s = tostring(item or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if s ~= "" then out[#out + 1] = s end
            end
            return table.concat(out, ", ")
        end
        return nil
    end

    -- Multi-instance profile
    pickBool("useSharedConfig", "USE_SHARED_CONFIG")
    pickStr("profileName", "PROFILE_NAME")

    -- Farm & speed
    pickBool("autoFarm", "AUTO_FARM")
    if type(ext.FARM_MODE) == "string" then
        local fm = ext.FARM_MODE:gsub("^%s+", ""):gsub("%s+$", "")
        local fmLow = fm:lower()
        if fmLow == "story" then cfg.farmMode = "Story"
        elseif fmLow == "story replay" or fmLow == "storyreplay" or fmLow == "replay" then cfg.farmMode = "Story Replay"
        elseif fmLow == "raid" then cfg.farmMode = "Raid"
        elseif fmLow == "world boss" or fmLow == "worldboss" or fmLow == "wb" then cfg.farmMode = "World Boss"
        elseif fmLow == "infinite" or fmLow == "inf" then cfg.farmMode = "Infinite"
        end
    end
    if ext.STORY_STAGE ~= nil and ctx.resolveStoryLabel then
        local resolved = ctx.resolveStoryLabel(ext.STORY_STAGE)
        if resolved then cfg.storyStage = resolved end
    end
    if ext.RAID_BOSS ~= nil and ctx.resolveRaidLabel then
        local resolved = ctx.resolveRaidLabel(ext.RAID_BOSS)
        if resolved then cfg.raidBoss = resolved end
    end
    if type(ext.RAID_DIFF) == "string" and ctx.resolveRaidDiff then
        local resolved = ctx.resolveRaidDiff(ext.RAID_DIFF)
        if resolved then cfg.raidDiff = resolved end
    end
    pickBool("worldBossPriority", "WORLD_BOSS_PRIORITY")
    pickBool("keepAutoBattle", "KEEP_AUTO_BATTLE")
    pickBool("speed3x", "SPEED_3X", "MAX_SPEED")
    if cfg.speed3x then
        cfg.battleSpeed = 3
    else
        pickNum("battleSpeed", 1, 3, "BATTLE_SPEED")
    end

    -- Power progression ladder
    pickBool("powerProgression", "POWER_PROGRESSION")
    pickBool("powerAutoScale", "POWER_AUTO_SCALE")
    if tonumber(ext.POWER_RATIO) ~= nil then
        local pr = tonumber(ext.POWER_RATIO)
        if pr <= 10 then
            cfg.powerRatioPct = math.clamp(math.floor(pr * 100 + 0.5), 80, 250)
        else
            cfg.powerRatioPct = math.clamp(math.floor(pr + 0.5), 80, 250)
        end
    end
    if type(ext.POWER_STEPS) == "table" then
        local steps = {}
        for _, raw in ipairs(ext.POWER_STEPS) do
            if type(raw) == "table" and tonumber(raw.minPower or raw.power) then
                steps[#steps + 1] = {
                    minPower = math.max(0, math.floor(tonumber(raw.minPower or raw.power) or 0)),
                    mode = tostring(raw.mode or raw.farmMode or "Infinite"),
                    stage = raw.stage or raw.storyStage,
                    raidBoss = raw.raidBoss or raw.boss,
                    raidDiff = raw.raidDiff or raw.diff,
                }
            end
        end
        cfg.powerSteps = steps
    end

    -- Summon & pets
    pickBool("autoFreePull", "AUTO_FREE_PULL")
    pickBool("autoSummon", "AUTO_SUMMON")
    if type(ext.BANNER) == "string" and ext.BANNER ~= "" then
        local want = ext.BANNER:lower()
        if ctx.bannerOptions then
            for _, b in ipairs(ctx.bannerOptions) do
                if b:lower() == want then cfg.summonBanner = b; break end
            end
        else
            cfg.summonBanner = ext.BANNER
        end
    end
    if ext.PULL_COUNT ~= nil then
        local pc = tostring(math.floor(tonumber(ext.PULL_COUNT) or 10))
        if pc == "1" or pc == "10" or pc == "100" then
            cfg.summonCount = pc
        end
    end
    pickNum("gemReserve", 0, 50000000, "GEM_RESERVE", "ROLL_KEEP")
    pickBool("autoHatchPets", "AUTO_HATCH_PETS", "AUTO_PET")

    -- Guild & arena
    pickBool("autoGuildCheck", "AUTO_GUILD_CHECK", "GUILD_CLAIMS")
    pickBool("autoGuildBoss", "AUTO_GUILD_BOSS", "GUILD_BOSS")
    pickBool("autoArena", "AUTO_ARENA")
    pickBool("autoArenaClaim", "AUTO_ARENA_CLAIM")

    -- Rewards & codes
    if ext.CLAIMS == true then
        for _, rk in ipairs({
            "autoQuickLoot", "autoDailyLogin", "autoShopDaily", "autoDailyTasks",
            "autoWeeklyQuests", "autoFeats", "autoPassClaim", "autoClaimMail",
        }) do
            cfg[rk] = true
        end
    end
    pickBool("autoQuickLoot", "AUTO_QUICK_LOOT")
    pickBool("autoDailyLogin", "AUTO_DAILY_LOGIN")
    pickBool("autoShopDaily", "AUTO_SHOP_DAILY")
    pickBool("autoDailyTasks", "AUTO_DAILY_TASKS")
    pickBool("autoWeeklyQuests", "AUTO_WEEKLY_QUESTS")
    pickBool("autoFeats", "AUTO_FEATS")
    pickBool("autoPassClaim", "AUTO_PASS_CLAIM")
    pickBool("autoClaimMail", "AUTO_CLAIM_MAIL")
    local codeStr = joinList(ext.CODES)
    if codeStr and codeStr ~= "" then
        cfg.promoCodes = codeStr
        meta.autoRedeemCodes = true
    end

    -- Gear & sell
    pickBool("autoEquipTeam", "AUTO_EQUIP_TEAM", "AUTO_GEAR")
    pickBool("autoEnhanceGear", "AUTO_ENHANCE_GEAR", "GEAR_UPGRADE")
    pickNum("enhanceMaxLevel", 1, 50, "ENHANCE_MAX_LEVEL")
    pickNum("oreReserve", 0, 1000000, "ORE_RESERVE")
    pickNum("goldReserve", 0, 100000000, "GOLD_RESERVE")
    pickBool("autoSellGear", "AUTO_SELL_GEAR")
    pickBool("autoSalvageGear", "AUTO_SALVAGE_GEAR")
    pickBool("autoSellPets", "AUTO_SELL_PETS")
    pickBool("autoSellHeroes", "AUTO_SELL_HEROES")
    if type(ext.SELL_RARITIES) == "table" and ctx.normalizeTier then
        local out, seen = {}, {}
        for _, rv in ipairs(ext.SELL_RARITIES) do
            local k = ctx.normalizeTier(rv)
            if k and not seen[k] then
                seen[k] = true
                out[#out + 1] = (ctx.tierLabelByKey and ctx.tierLabelByKey[k]) or k
            end
        end
        if #out > 0 then cfg.sellRarities = out end
    end

    -- Auto trade
    local mainJoined = joinList(ext.TRADE_MAIN)
    if mainJoined ~= nil then
        cfg.tradeMain = mainJoined
        if mainJoined ~= "" and ext.TRADE_ENABLED ~= false then
            cfg.tradeEnabled = true
        end
    end
    pickBool("tradeEnabled", "TRADE_ENABLED")
    if type(ext.TRADE_MODE) == "string" then
        local tm = ext.TRADE_MODE:lower()
        if tm == "send" or tm == "sender" or tm == "alt" then cfg.tradeMode = "Send"
        elseif tm == "receive" or tm == "receiver" or tm == "main" then cfg.tradeMode = "Receive"
        else cfg.tradeMode = "Auto" end
    end
    pickBool("tradeAllowAll", "TRADE_ALLOW_ALL")
    local senderJoined = joinList(ext.TRADE_SENDERS)
    if senderJoined ~= nil then cfg.tradeSenders = senderJoined end
    pickBool("tradeHeroes", "TRADE_HEROES")
    if ext.TRADE_HERO_MIN ~= nil and ctx.normalizeTier then
        local tk = ctx.normalizeTier(ext.TRADE_HERO_MIN)
        if tk then cfg.tradeHeroMin = (ctx.tierLabelByKey and ctx.tierLabelByKey[tk]) or tk end
    end
    pickBool("tradeGear", "TRADE_GEAR")
    if ext.TRADE_GEAR_MIN ~= nil and ctx.normalizeTier then
        local tk = ctx.normalizeTier(ext.TRADE_GEAR_MIN)
        if tk then cfg.tradeGearMin = (ctx.tierLabelByKey and ctx.tierLabelByKey[tk]) or tk end
    end
    pickBool("tradePets", "TRADE_PETS")
    if ext.TRADE_PET_MIN ~= nil and ctx.normalizeTier then
        local tk = ctx.normalizeTier(ext.TRADE_PET_MIN)
        if tk then cfg.tradePetMin = (ctx.tierLabelByKey and ctx.tierLabelByKey[tk]) or tk end
    end
    pickBool("tradeMaterials", "TRADE_MATERIALS", "TRADE_ITEMS")
    pickNum("tradeMatMin", 1, 1000000, "TRADE_MAT_MIN")
    pickBool("tradeGems", "TRADE_GEMS", "GEM_SEND")
    pickNum("tradeGemsKeep", 0, 100000000, "TRADE_GEMS_KEEP", "GEM_SEND_KEEP")
    pickNum("tradeGemsMin", 1, 100000000, "TRADE_GEMS_MIN", "GEM_SEND_MIN")
    pickNum("tradeInterval", 5, 3600, "TRADE_INTERVAL")
    pickBool("tradeTrustPeers", "TRADE_TRUST_PEERS", "TRADE_ACCEPT_SAME_SCRIPT")
    pickBool("tradePeersOnly", "TRADE_PEERS_ONLY")

    -- Pick exact units by name (e.g. specific Secrets): TRADE_HEROES_PICK = { "Unit Name", "another-id" }
    local heroPickJoined = joinList(ext.TRADE_HEROES_PICK or ext.TRADE_HERO_PICK or ext.TRADE_UNITS)
    if heroPickJoined ~= nil then
        cfg.tradeHeroNames = heroPickJoined
        cfg.tradeHeroPick = {}
    end
    pickBool("tradeHeroPickOnly", "TRADE_HEROES_PICK_ONLY", "TRADE_HERO_PICK_ONLY")
    local petPickJoined = joinList(ext.TRADE_PETS_PICK or ext.TRADE_PET_PICK)
    if petPickJoined ~= nil then
        cfg.tradePetNames = petPickJoined
        cfg.tradePetPick = {}
    end
    pickBool("tradePetPickOnly", "TRADE_PETS_PICK_ONLY", "TRADE_PET_PICK_ONLY")

    -- Discord log webhook
    pickStr("logWebhook", "LOG_WEBHOOK", "DISCORD_WEBHOOK", "WEBHOOK")
    pickStr("logMention", "LOG_MENTION", "DISCORD_MENTION")
    pickBool("logEnabled", "LOG_ENABLED", "DISCORD_LOG")
    pickBool("logTrade", "LOG_TRADE")
    pickBool("logTradeItems", "LOG_TRADE_ITEMS")
    pickBool("logPeers", "LOG_PEERS")
    pickBool("logSession", "LOG_SESSION")
    pickBool("logErrors", "LOG_ERRORS")
    if type(ext.LOG) == "table" then
        local lg = ext.LOG
        if type(lg.WEBHOOK) == "string" then cfg.logWebhook = lg.WEBHOOK end
        if type(lg.URL) == "string" then cfg.logWebhook = lg.URL end
        if type(lg.MENTION) == "string" then cfg.logMention = lg.MENTION end
        if type(lg.ENABLED) == "boolean" then cfg.logEnabled = lg.ENABLED end
        if type(lg.TRADE) == "boolean" then cfg.logTrade = lg.TRADE end
        if type(lg.ITEMS) == "boolean" then cfg.logTradeItems = lg.ITEMS end
        if type(lg.PEERS) == "boolean" then cfg.logPeers = lg.PEERS end
        if type(lg.SESSION) == "boolean" then cfg.logSession = lg.SESSION end
        if type(lg.ERRORS) == "boolean" then cfg.logErrors = lg.ERRORS end
    end
    if tostring(cfg.logWebhook or "") ~= "" and ext.LOG_ENABLED ~= false
        and not (type(ext.LOG) == "table" and ext.LOG.ENABLED == false) then
        cfg.logEnabled = true
    end

    -- Performance & Spellex headless controls
    if type(ext.PERF) == "table" then
        if type(ext.PERF.NO_3D) == "boolean" then cfg.blackScreen = ext.PERF.NO_3D end
        if type(ext.PERF.HIDE_GUI) == "boolean" and ext.PERF.HIDE_GUI then meta.hideGui = true end
        if tonumber(ext.PERF.FPS_CAP) ~= nil then
            cfg.fpsCap = math.clamp(math.floor(tonumber(ext.PERF.FPS_CAP) or 0), 0, 120)
        end
    end
    pickBool("blackScreen", "BLACK_SCREEN")
    pickNum("fpsCap", 0, 120, "FPS_CAP")
    if ext.HIDE_GUI == true or ext.HUD == false then meta.hideGui = true end
    pickBool("antiAfk", "ANTI_AFK")
    pickBool("autoRejoinKick", "AUTO_REJOIN_KICK")

    if type(ext.GAME_SETTINGS) == "table" then
        local gs = ext.GAME_SETTINGS
        if type(gs.AUTO_NEXT) == "boolean" then cfg.gameAutoNext = gs.AUTO_NEXT end
        if type(gs.AUTO_LEVEL) == "boolean" then cfg.gameAutoLevel = gs.AUTO_LEVEL end
        if type(gs.AUTO_EQUIP) == "boolean" then cfg.gameAutoEquip = gs.AUTO_EQUIP end
        if type(gs.AUTO_LOOT) == "boolean" then cfg.gameAutoLoot = gs.AUTO_LOOT end
        if type(gs.CALM) == "boolean" then cfg.gameCalm = gs.CALM end
        if type(gs.NO_ATOMIC) == "boolean" then cfg.gameNoAtomic = gs.NO_ATOMIC end
        if type(gs.MUTE_MUSIC) == "boolean" then cfg.gameMuteMusic = gs.MUTE_MUSIC end
        if tonumber(gs.RESET_FLOOR) ~= nil then cfg.gameResetFloor = math.max(0, math.floor(tonumber(gs.RESET_FLOOR) or 0)) end
        meta.syncGameSettings = true
    end

    return true, meta
end

local function createABSPowerLadder(ctx)
    local cfg, st, mods = ctx.cfg, ctx.st, ctx.mods
    local lastPowerAt = -1e9
    local lastTargetKey = ""
    local lastEvaluatedPower = -1
    local cachedPower = 0
    local recCache = nil

    local function readTeamPower(force)
        local p = st.profile
        if not p then return 0 end
        local PG = mods.PowerGuide
        if PG and type(PG.team) == "function" then
            local ok, v = pcall(PG.team, p)
            ctx.restoreIdent()
            if ok and tonumber(v) and tonumber(v) > 0 then
                cachedPower = math.floor(tonumber(v))
                st.teamPower = cachedPower
                return cachedPower
            end
        end
        local now = os.clock()
        if force or now - lastPowerAt >= 10 then
            lastPowerAt = now
            local r = ctx.req("teamPower")
            local rv = r and r.ok and tonumber(r.power or r.teamPower or r.value) or nil
            if rv and rv > 0 then
                cachedPower = math.floor(rv)
                st.teamPower = cachedPower
            end
        end
        return cachedPower
    end

    local function normalizeMode(raw)
        local s = tostring(raw or "Infinite"):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if s == "story" then return "Story"
        elseif s == "story replay" or s == "storyreplay" or s == "replay" then return "Story Replay"
        elseif s == "raid" then return "Raid"
        elseif s == "world boss" or s == "worldboss" or s == "wb" then return "World Boss"
        else return "Infinite" end
    end

    local function evaluateCustomSteps(power)
        local raw = type(cfg.powerSteps) == "table" and cfg.powerSteps or {}
        if #raw == 0 then return nil, nil end
        local sorted = {}
        for _, step in ipairs(raw) do
            if type(step) == "table" and tonumber(step.minPower) then
                sorted[#sorted + 1] = step
            end
        end
        table.sort(sorted, function(a, b)
            return (tonumber(a.minPower) or 0) < (tonumber(b.minPower) or 0)
        end)
        local chosen, nextStep = nil, nil
        for _, step in ipairs(sorted) do
            if power >= (tonumber(step.minPower) or 0) then
                chosen = step
            elseif not nextStep then
                nextStep = step
            end
        end
        if not chosen then return nil, nextStep end
        local mode = normalizeMode(chosen.mode)
        local out = { mode = mode, minPower = tonumber(chosen.minPower) or 0 }
        if mode == "Story" or mode == "Story Replay" then
            out.storyStage = ctx.resolveStoryLabel(chosen.stage) or cfg.storyStage
        elseif mode == "Raid" then
            out.raidBoss = ctx.resolveRaidLabel(chosen.raidBoss) or cfg.raidBoss
            out.raidDiff = ctx.resolveRaidDiff(chosen.raidDiff) or cfg.raidDiff
        end
        return out, nextStep
    end

    local function ensureRecCache()
        if recCache then return recCache end
        local PG = mods.PowerGuide
        if not PG then return nil end
        local cache = { raids = {}, stories = {} }
        local n = 0
        if type(PG.raid) == "function" and mods.Content and type(mods.Content.raids) == "table" then
            local diffs = (mods.Raids and type(mods.Raids.Order) == "table" and mods.Raids.Order) or ctx.raidDiffs
            for _, raid in ipairs(mods.Content.raids) do
                for _, diff in ipairs(diffs) do
                    local okR, rec = pcall(PG.raid, raid, diff)
                    ctx.restoreIdent()
                    rec = okR and tonumber(rec) or nil
                    if rec and rec > 0 then
                        cache.raids[#cache.raids + 1] = {
                            raidBoss = ctx.resolveRaidLabel(raid.id) or tostring(raid.name or raid.id),
                            raidDiff = diff,
                            label = tostring(raid.name or raid.id) .. " [" .. tostring(diff) .. "]",
                            rec = rec,
                        }
                    end
                    n += 1
                    if n % 10 == 0 then task.wait() end
                end
            end
        end
        if type(PG.story) == "function" and mods.Story and type(mods.Story.stages) == "table" then
            for i, entry in ipairs(mods.Story.stages) do
                local idx = entry.index or i
                local okS, rec = pcall(PG.story, idx)
                ctx.restoreIdent()
                rec = okS and tonumber(rec) or nil
                if rec and rec > 0 then
                    cache.stories[#cache.stories + 1] = {
                        storyStage = ctx.resolveStoryLabel(idx) or tostring(idx),
                        label = "Story #" .. tostring(idx),
                        rec = rec,
                    }
                end
                n += 1
                if n % 10 == 0 then task.wait() end
            end
        end
        recCache = cache
        return recCache
    end

    local function evaluateAutoScale(power)
        local cache = ensureRecCache()
        if not cache then return nil, nil end
        local ratio = math.clamp((tonumber(cfg.powerRatioPct) or 115) / 100, 0.8, 2.5)
        local bestRaid, bestRaidRec, nextTarget = nil, -1, nil
        for _, entry in ipairs(cache.raids) do
            local need = math.ceil(entry.rec * ratio)
            if power >= need then
                if entry.rec > bestRaidRec then
                    bestRaidRec = entry.rec
                    bestRaid = {
                        mode = "Raid",
                        raidBoss = entry.raidBoss,
                        raidDiff = entry.raidDiff,
                        rec = entry.rec,
                        minPower = need,
                    }
                end
            elseif not nextTarget or need < nextTarget.minPower then
                nextTarget = {
                    mode = "Raid",
                    label = entry.label,
                    minPower = need,
                }
            end
        end
        if bestRaid then
            return bestRaid, nextTarget
        end
        local bestStory, bestStoryRec = nil, -1
        for _, entry in ipairs(cache.stories) do
            local need = math.ceil(entry.rec * ratio)
            if power >= need then
                if entry.rec > bestStoryRec then
                    bestStoryRec = entry.rec
                    bestStory = {
                        mode = "Story Replay",
                        storyStage = entry.storyStage,
                        rec = entry.rec,
                        minPower = need,
                    }
                end
            elseif not nextTarget or need < nextTarget.minPower then
                nextTarget = {
                    mode = "Story",
                    label = entry.label,
                    minPower = need,
                }
            end
        end
        return bestStory, nextTarget
    end

    local function targetKeyOf(t)
        if not t then return "" end
        return tostring(t.mode) .. "|" .. tostring(t.storyStage or "") .. "|" .. tostring(t.raidBoss or "") .. "|" .. tostring(t.raidDiff or "")
    end

    local function targetDesc(t)
        if not t then return "None" end
        if t.mode == "Raid" then
            return string.format("Raid: %s [%s]", tostring(t.raidBoss), tostring(t.raidDiff))
        elseif t.mode == "Story" or t.mode == "Story Replay" then
            return string.format("%s: %s", t.mode, tostring(t.storyStage))
        end
        return tostring(t.mode)
    end

    local function step(forceSwitch)
        if not st.profile then return end
        local power = readTeamPower(forceSwitch == true)
        if not cfg.powerProgression and not forceSwitch then
            st.powerStatus = string.format("Power: %s | Auto Move OFF", ctx.fmtNum(power))
            return
        end
        if not forceSwitch and power == lastEvaluatedPower and lastTargetKey ~= "" then
            return
        end
        lastEvaluatedPower = power
        local chosen, nextStep
        if type(cfg.powerSteps) == "table" and #cfg.powerSteps > 0 then
            chosen, nextStep = evaluateCustomSteps(power)
        elseif cfg.powerAutoScale then
            chosen, nextStep = evaluateAutoScale(power)
        else
            st.powerStatus = string.format("Power: %s | Set POWER_STEPS or Auto Scale", ctx.fmtNum(power))
            return
        end
        if not chosen then
            local nxt = nextStep and string.format(" | Next %s @ %s", tostring(nextStep.label or nextStep.mode), ctx.fmtNum(nextStep.minPower or 0)) or ""
            st.powerStatus = string.format("Power: %s | Waiting%s", ctx.fmtNum(power), nxt)
            return
        end
        local nextInfo = nextStep and string.format(" | Next @ %s", ctx.fmtNum(nextStep.minPower or 0)) or " | MAX"
        st.powerStatus = string.format("Power: %s | -> %s%s", ctx.fmtNum(power), targetDesc(chosen), nextInfo)

        local key = targetKeyOf(chosen)
        if key ~= lastTargetKey or forceSwitch then
            local changed = (key ~= lastTargetKey)
            lastTargetKey = key
            cfg.farmMode = chosen.mode
            if chosen.storyStage then cfg.storyStage = chosen.storyStage end
            if chosen.raidBoss then cfg.raidBoss = chosen.raidBoss end
            if chosen.raidDiff then cfg.raidDiff = chosen.raidDiff end
            ctx.syncControls()
            ctx.saveSoon()
            if cfg.autoFarm and not (cfg.worldBossPriority and st.wbOpen) and (changed or forceSwitch) then
                ctx.req("farmStop")
                task.wait(0.25)
                ctx.startPrimaryFarm()
            end
        end
    end

    return {
        step = step,
        getPower = function() return cachedPower end,
    }
end

---------------------------------------------------------------- Discord webhook logger
local function createNCWebhook(ctx)
    local cfg, st = ctx.cfg, ctx.st
    local HttpService = ctx.HttpService
    local queue, sending = {}, false
    local lastKey, lastKeyAt = "", 0
    local failCount = 0

    local LEVEL_COLOR = {
        info  = 3447003,
        good  = 3066993,
        trade = 10181046,
        warn  = 16098851,
        bad   = 15158332,
    }

    local function httpFn()
        local env = ctx.env
        local f = (type(env) == "table" and (env.request or env.http_request))
            or rawget(_G, "request") or rawget(_G, "http_request")
        if type(f) == "function" then return f end
        for _, name in ipairs({ "syn", "http", "fluxus", "krnl", "delta", "codex", "wave", "solara", "xeno" }) do
            local tbl = rawget(_G, name)
            if type(tbl) == "table" and type(tbl.request) == "function" then
                return tbl.request
            end
        end
        return nil
    end

    local function webhookUrl()
        local u = tostring(cfg.logWebhook or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if u:match("^https://discord%.com/api/webhooks/")
            or u:match("^https://discordapp%.com/api/webhooks/")
            or u:match("^https://ptb%.discord%.com/api/webhooks/")
            or u:match("^https://canary%.discord%.com/api/webhooks/") then
            return u
        end
        return nil
    end

    local function post(embeds)
        local target = webhookUrl()
        local f = httpFn()
        if not target then
            st.logStatus = "Bad / empty webhook URL"
            return false
        end
        if not f then
            st.logStatus = "Executor lacks request()"
            return false
        end
        local mention = tostring(cfg.logMention or ""):gsub("^%s+", ""):gsub("%s+$", "")
        local body
        local okE = pcall(function()
            body = HttpService:JSONEncode({
                username = "NC HUB",
                content = (mention ~= "" and mention) or nil,
                embeds = embeds,
            })
        end)
        if not okE or type(body) ~= "string" then return false end
        local okR, res = pcall(f, {
            Url = target,
            Method = "POST",
            Headers = { ["Content-Type"] = "application/json" },
            Body = body,
        })
        if not okR then
            st.logStatus = "HTTP err: " .. tostring(res):sub(1, 60)
            return false
        end
        local code = tonumber(type(res) == "table" and (res.StatusCode or res.status_code)) or 0
        if code == 0 and type(res) == "table" and (res.Success == true or res.success == true) then
            st.logStatus = string.format("OK (%d sent)", st.logSent)
            return true
        end
        if code == 429 then
            task.wait(3)
            return false
        end
        if code >= 200 and code < 300 then
            st.logStatus = string.format("OK (%d sent)", st.logSent)
            return true
        end
        st.logStatus = "Webhook HTTP " .. tostring(code)
        return false
    end

    local function pump()
        if sending then return end
        sending = true
        task.spawn(function()
            while #queue > 0 do
                if not webhookUrl() then table.clear(queue) break end
                local batch = {}
                while #queue > 0 and #batch < 10 do
                    batch[#batch + 1] = table.remove(queue, 1)
                end
                if post(batch) then
                    failCount = 0
                else
                    failCount += 1
                end
                if failCount >= 3 then
                    st.logStatus = (st.logStatus or "") .. " | queue dropped"
                    table.clear(queue)
                    break
                end
                task.wait(2.2)
            end
            sending = false
        end)
    end

    local function stamp()
        local ok, iso = pcall(function() return DateTime.now():ToIsoDate() end)
        return ok and iso or nil
    end

    local function send(level, title, desc, fields)
        if cfg.logEnabled ~= true then return end
        if not webhookUrl() then return end
        local key = tostring(title) .. "|" .. tostring(desc)
        local now = os.clock()
        if key == lastKey and now - lastKeyAt < 5 then return end
        lastKey, lastKeyAt = key, now
        local embed = {
            title = tostring(title or "NC HUB"):sub(1, 250),
            description = (desc ~= nil and tostring(desc):sub(1, 1800)) or nil,
            color = LEVEL_COLOR[level] or LEVEL_COLOR.info,
            timestamp = stamp(),
            footer = {
                text = string.format("%s | @%s (%d) | job %s",
                    tostring(ctx.gameName or "NC HUB"),
                    tostring(ctx.playerName and ctx.playerName() or "?"),
                    tonumber(ctx.userId) or 0,
                    tostring(game.JobId):sub(1, 8)),
            },
        }
        if type(fields) == "table" and #fields > 0 then
            embed.fields = fields
        end
        if #queue >= 40 then table.remove(queue, 1) end
        queue[#queue + 1] = embed
        st.logSent += 1
        pump()
    end

    local function event(flagKey, level, title, desc, fields)
        if flagKey and cfg[flagKey] ~= true then return end
        send(level, title, desc, fields)
    end

    return {
        send = send,
        event = event,
        ready = function() return webhookUrl() ~= nil and httpFn() ~= nil end,
        test = function()
            local saved = cfg.logEnabled
            cfg.logEnabled = true
            lastKey = ""
            send("info", "Webhook Test", "NC HUB connected. Logging is live.", {
                { name = "Account", value = string.format("@%s (%d)", tostring(ctx.playerName and ctx.playerName() or "?"), tonumber(ctx.userId) or 0), inline = true },
                { name = "Place", value = tostring(game.PlaceId), inline = true },
            })
            cfg.logEnabled = saved
        end,
    }
end

---------------------------------------------------------------- same-script peer link (multi-instance handshake)
local function createNCPeerLink(ctx)
    local cfg, st = ctx.cfg, ctx.st
    local HttpService = ctx.HttpService
    local DIR = tostring(ctx.dir) .. "/peers"
    local selfFile = DIR .. "/" .. tostring(ctx.userId) .. ".json"
    local FRESH = 90
    local cache, cacheAt = {}, 0

    local function fsReady()
        return type(writefile) == "function" and type(readfile) == "function" and type(listfiles) == "function"
    end

    local function beat()
        if not fsReady() then
            st.peerStatus = "No filesystem API"
            return
        end
        if ctx.ensureFolder then ctx.ensureFolder(DIR) end
        local payload
        local ok = pcall(function()
            payload = HttpService:JSONEncode({
                script = "NCHUB-ABS",
                name = tostring(ctx.playerName and ctx.playerName() or ""),
                display = tostring(ctx.playerDisplay and ctx.playerDisplay() or ""),
                userId = tonumber(ctx.userId) or 0,
                placeId = game.PlaceId,
                jobId = tostring(game.JobId),
                role = tostring(cfg.tradeMode or "Auto"),
                main = tostring(cfg.tradeMain or ""),
                at = os.time(),
            })
        end)
        if ok and type(payload) == "string" then
            pcall(writefile, selfFile, payload)
        end
    end

    local function scan(force)
        if not fsReady() then return {} end
        local now = os.clock()
        if not force and now - cacheAt < 5 then return cache end
        cacheAt = now
        local out = {}
        local okL, files = pcall(listfiles, DIR)
        if okL and type(files) == "table" then
            local nowT = os.time()
            for _, path in ipairs(files) do
                if tostring(path):sub(-5) == ".json" then
                    local okR, raw = pcall(readfile, path)
                    if okR and type(raw) == "string" and raw ~= "" then
                        local okD, data = pcall(function() return HttpService:JSONDecode(raw) end)
                        if okD and type(data) == "table" and data.script == "NCHUB-ABS" then
                            local age = nowT - (tonumber(data.at) or 0)
                            if age <= FRESH and tonumber(data.userId) ~= tonumber(ctx.userId) then
                                data.sameServer = (tostring(data.jobId) == tostring(game.JobId))
                                local n1 = tostring(data.name or ""):lower()
                                local n2 = tostring(data.display or ""):lower()
                                if n1 ~= "" then out[n1] = data end
                                if n2 ~= "" then out[n2] = data end
                            end
                        end
                    end
                end
            end
        end
        cache = out
        local live, here = 0, 0
        local seen = {}
        for _, d in pairs(out) do
            if not seen[d.userId] then
                seen[d.userId] = true
                live += 1
                if d.sameServer then here += 1 end
            end
        end
        st.peerStatus = string.format("Peers: %d (%d in this server)", live, here)
        return out
    end

    local function isPeer(name, requireSameServer)
        local key = tostring(name or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if key == "" then return false end
        local peers = scan(false)
        local hit = peers[key]
        if not hit then
            peers = scan(true)
            hit = peers[key]
        end
        if not hit then return false end
        if requireSameServer and not hit.sameServer then return false end
        return true, hit
    end

    local function listNames()
        local peers = scan(true)
        local names, seen = {}, {}
        for _, d in pairs(peers) do
            local n = tostring(d.name or "")
            if n ~= "" and not seen[n] then
                seen[n] = true
                names[#names + 1] = string.format("%s%s [%s]", n, d.sameServer and " *" or "", tostring(d.role or "?"))
            end
        end
        table.sort(names)
        return names
    end

    local function clear()
        if type(delfile) == "function" then pcall(delfile, selfFile) end
    end

    return {
        beat = beat,
        scan = scan,
        isPeer = isPeer,
        listNames = listNames,
        clear = clear,
    }
end

local function createABSTradeController(ctx)
    local cfg, st, mods = ctx.cfg, ctx.st, ctx.mods
    local hook = ctx.hook
    local peers = ctx.peers
    local Players = ctx.Players
    local player = ctx.player
    local openTrade = nil
    local openAt = 0
    local lastAttemptAt = 0
    local busy = false
    local lastOfferDesc = ""

    local function parseNames(raw)
        local out = {}
        for tok in tostring(raw or ""):gmatch("[^,;\n]+") do
            local clean = tok:gsub("^%s+", ""):gsub("%s+$", ""):lower()
            if clean ~= "" then out[clean] = true end
        end
        return out
    end

    local function isSelfInList(nameSet)
        if not player then return false end
        local n1 = tostring(player.Name or ""):lower()
        local n2 = tostring(player.DisplayName or ""):lower()
        return nameSet[n1] == true or nameSet[n2] == true
    end

    local function getRole()
        local mode = tostring(cfg.tradeMode or "Auto")
        if mode == "Receive" then return "receive" end
        if mode == "Send" then return "send" end
        local mains = parseNames(cfg.tradeMain)
        if isSelfInList(mains) then return "receive" end
        if next(mains) ~= nil then return "send" end
        -- Auto + no main set: if a same-script peer names us as its main, act as receiver
        if cfg.tradeTrustPeers == true and peers then
            local fresh = peers.scan(false)
            for _, d in pairs(fresh) do
                if d.sameServer and isSelfInList(parseNames(d.main)) then
                    return "receive"
                end
            end
        end
        return "none"
    end

    local function findMainPlayer()
        local mains = parseNames(cfg.tradeMain)
        if next(mains) ~= nil then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= player then
                    local n1 = tostring(plr.Name or ""):lower()
                    local n2 = tostring(plr.DisplayName or ""):lower()
                    if mains[n1] or mains[n2] then
                        return plr
                    end
                end
            end
            return nil
        end
        -- No main set: fall back to a same-script peer in this server that is acting as receiver
        if cfg.tradeTrustPeers == true and peers then
            local fresh = peers.scan(false)
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= player then
                    local d = fresh[tostring(plr.Name or ""):lower()] or fresh[tostring(plr.DisplayName or ""):lower()]
                    if d and d.sameServer then
                        local role = tostring(d.role or "Auto")
                        local selfIsMain = isSelfInList(parseNames(d.main))
                        if role == "Receive" or selfIsMain then
                            return plr
                        end
                    end
                end
            end
        end
        return nil
    end

    local function tierRank(raw)
        if type(ctx.tierRank) == "function" then return ctx.tierRank(raw) end
        local key = ctx.normalizeTier(raw)
        if not key then return 99 end
        local ti = mods.Config and mods.Config.TierIndex
        if type(ti) == "table" and tonumber(ti[key]) then
            return tonumber(ti[key])
        end
        local fallback = { Common = 1, Epic = 2, Legendary = 3, Mythic = 4, Transcendent = 5, Secret = 6, Supreme = 7 }
        return fallback[key] or 99
    end

    -- Build an id-set out of a multi-dropdown selection + a free-text name list
    local function pickSet(list, extraRaw, idByLabel, idByName)
        local out = {}
        local function add(label)
            label = tostring(label or ""):gsub("^%s+", ""):gsub("%s+$", "")
            if label == "" then return end
            local id = (idByLabel and idByLabel[label])
                or (idByName and idByName[label:lower()])
            if id then
                out[id] = true
            else
                -- treat raw text as a direct content id so unknown/new units still work
                out[label] = true
            end
        end
        if type(list) == "table" then
            for k, v in pairs(list) do
                if type(k) == "number" then add(v)
                elseif v == true then add(k) end
            end
        end
        for tok in tostring(extraRaw or ""):gmatch("[^,;\n]+") do
            add(tok)
        end
        return out, next(out) ~= nil
    end

    local function sideOf(tr)
        if type(tr) ~= "table" or not player then return nil, nil end
        local uid = player.UserId
        if tr.a and tr.a.user == uid then return tr.a, tr.b end
        if tr.b and tr.b.user == uid then return tr.b, tr.a end
        return nil, nil
    end

    local function canCheckItem(p, ref)
        local Items = mods.Items
        if not Items or type(Items.check) ~= "function" then return true end
        local ok, pass = pcall(Items.check, p, ref, nil)
        ctx.restoreIdent()
        return ok and pass == true
    end

    local function gatherRefs(p)
        local maxSlots = (mods.Config and mods.Config.Trading and tonumber(mods.Config.Trading.MaxItemsPerSide)) or 8
        local refs = {}
        local labels = {}
        local scanned = 0
        local function yieldCheck()
            scanned += 1
            if scanned % 25 == 0 then task.wait() end
        end
        local function pushRef(ref, label)
            if #refs >= maxSlots then return false end
            if canCheckItem(p, ref) then
                refs[#refs + 1] = ref
                labels[#labels + 1] = tostring(label or ref.kind or "item")
            end
            return #refs < maxSlots
        end

        local heroPick, hasHeroPick = pickSet(cfg.tradeHeroPick, cfg.tradeHeroNames, ctx.heroIdByLabel, ctx.heroIdByName)
        local petPick, hasPetPick = pickSet(cfg.tradePetPick, cfg.tradePetNames, ctx.petIdByLabel, ctx.petIdByName)
        local heroOnlyPick = hasHeroPick and (cfg.tradeHeroPickOnly == true or cfg.tradeHeroes ~= true)
        local petOnlyPick = hasPetPick and (cfg.tradePetPickOnly == true or cfg.tradePets ~= true)

        local teamSet = {}
        if type(p.team) == "table" then
            for _, uid in pairs(p.team) do
                if type(uid) == "string" then teamSet[uid] = true end
            end
        end

        if (cfg.tradeHeroes or hasHeroPick) and type(p.heroes) == "table" then
            local minR = tierRank(cfg.tradeHeroMin)
            for uid, h in pairs(p.heroes) do
                if #refs >= maxSlots then break end
                yieldCheck()
                if type(h) == "table" and h.locked ~= true and h.bound ~= true and not teamSet[uid] then
                    local hid = tostring(h.id or "")
                    local def = mods.Content and mods.Content.heroById and mods.Content.heroById[h.id]
                    local picked = heroPick[hid] == true
                    local tierOk = (def ~= nil) and tierRank(def.rarity) >= minR
                    if picked or (not heroOnlyPick and cfg.tradeHeroes and tierOk) then
                        local label = (ctx.heroLabelById and ctx.heroLabelById[hid])
                            or (def and tostring(def.name or hid))
                            or hid
                        pushRef({ kind = "hero", uid = uid }, label)
                    end
                end
            end
        end

        if cfg.tradeGear and type(p.gear) == "table" and #refs < maxSlots then
            local minR = tierRank(cfg.tradeGearMin)
            for uid, g in pairs(p.gear) do
                if #refs >= maxSlots then break end
                yieldCheck()
                if type(g) == "table" and g.locked ~= true and g.bound ~= true and g.wornBy == nil then
                    if tierRank(g.tier) >= minR then
                        pushRef({ kind = "gear", uid = uid }, string.format("%s (%s)", tostring(g.id or g.slot or "gear"), tostring(g.tier or "?")))
                    end
                end
            end
        end

        if (cfg.tradePets or hasPetPick) and type(p.pets) == "table" and #refs < maxSlots then
            local minR = tierRank(cfg.tradePetMin)
            for uid, pet in pairs(p.pets) do
                if #refs >= maxSlots then break end
                yieldCheck()
                if type(pet) == "table" and pet.locked ~= true and pet.bound ~= true then
                    local pid = tostring(pet.id or "")
                    local def = mods.Content and mods.Content.petById and mods.Content.petById[pet.id]
                    local picked = petPick[pid] == true
                    local tierOk = (def ~= nil) and tierRank(def.rarity) >= minR
                    if picked or (not petOnlyPick and cfg.tradePets and tierOk) then
                        local label = (ctx.petLabelById and ctx.petLabelById[pid])
                            or (def and tostring(def.name or pid))
                            or pid
                        pushRef({ kind = "pet", uid = uid }, label)
                    end
                end
            end
        end

        if cfg.tradeMaterials and type(p.materials) == "table" and #refs < maxSlots then
            local minMat = math.max(1, math.floor(tonumber(cfg.tradeMatMin) or 1))
            for key, amount in pairs(p.materials) do
                if #refs >= maxSlots then break end
                local n = math.floor(tonumber(amount) or 0)
                if n >= minMat and type(key) == "string" then
                    pushRef({ kind = "material", key = key, n = n }, string.format("%s x%d", key, n))
                end
            end
        end

        local gemAmt = 0
        if cfg.tradeGems then
            local have = tonumber(p.gems or (p.currencies and p.currencies.gems)) or 0
            local keep = math.max(0, math.floor(tonumber(cfg.tradeGemsKeep) or 0))
            local minSend = math.max(1, math.floor(tonumber(cfg.tradeGemsMin) or 1000))
            local rawSend = math.floor(have - keep)
            if rawSend >= minSend then
                local Trade = mods.Trade
                if Trade and type(Trade.gemRoom) == "function" then
                    local okG, room = pcall(Trade.gemRoom, p, nil, os.time())
                    ctx.restoreIdent()
                    if okG and tonumber(room) and tonumber(room) > 0 then
                        rawSend = math.min(rawSend, math.floor(tonumber(room)))
                    else
                        rawSend = 0
                    end
                end
                local gemMin = (mods.Config and mods.Config.Trading and tonumber(mods.Config.Trading.GemMinimum)) or 1
                if rawSend >= math.max(minSend, gemMin) then
                    gemAmt = rawSend
                end
            end
        end

        return refs, gemAmt, labels
    end

    local function onPush(event, data)
        if event == "tradeRequest" and type(data) == "table" then
            if not cfg.tradeEnabled then return end
            local role = getRole()
            if role ~= "receive" then return end
            local senderName = tostring(data.name or ""):lower()
            local allowed = cfg.tradeAllowAll == true
            local via = allowed and "accept-any" or nil

            -- Same-script handshake: any client running this hub (fresh heartbeat) is trusted
            if not allowed and cfg.tradeTrustPeers == true and peers then
                local okPeer = peers.isPeer(senderName, true)
                if okPeer then
                    allowed = true
                    via = "same-script peer"
                end
            end

            if not allowed then
                local senders = parseNames(cfg.tradeSenders)
                if next(senders) ~= nil then
                    allowed = senders[senderName] == true
                    via = allowed and "sender list" or nil
                elseif cfg.tradePeersOnly ~= true then
                    allowed = true
                    via = "open (no sender list)"
                end
            end

            if allowed then
                task.spawn(function()
                    local r = ctx.req("tradeRespond", true)
                    st.tradeStatus = (r and r.ok) and ("Accepted invite from " .. tostring(data.name or "?") .. " [" .. tostring(via) .. "]")
                        or ("Respond err: " .. tostring(r and r.err or "?"))
                    if hook then
                        hook.event("logTrade", "trade", "Trade Invite Accepted", string.format("From **%s** via `%s`", tostring(data.name or "?"), tostring(via)))
                    end
                end)
            else
                task.spawn(function() ctx.req("tradeRespond", false) end)
                st.tradeStatus = "Declined unknown sender: " .. tostring(data.name or "?")
                if hook then
                    hook.event("logTrade", "warn", "Trade Invite Declined", "Unknown sender: **" .. tostring(data.name or "?") .. "**")
                end
            end
        elseif event == "trade" and type(data) == "table" then
            if data.state == "open" then
                if not openTrade then openAt = os.clock() end
                openTrade = data
            else
                if data.state == "done" or data.state == "completed" then
                    st.tradesDone += 1
                    st.tradeStatus = "Trade done (#" .. tostring(st.tradesDone) .. ")"
                    if hook then
                        local fields = { { name = "Total Trades", value = tostring(st.tradesDone), inline = true } }
                        if cfg.logTradeItems == true and lastOfferDesc ~= "" then
                            fields[#fields + 1] = { name = "Sent", value = lastOfferDesc:sub(1, 1000), inline = false }
                        end
                        hook.event("logTrade", "good", "Trade Completed", "Role: `" .. tostring(getRole()) .. "`", fields)
                    end
                    lastOfferDesc = ""
                else
                    st.tradeStatus = "Trade " .. tostring(data.state or "closed") .. (data.reason and (": " .. tostring(data.reason)) or "")
                    if hook then
                        hook.event("logTrade", "warn", "Trade Closed", st.tradeStatus)
                    end
                end
                openTrade = nil
                openAt = 0
            end
        elseif event == "tradeDeclined" then
            st.tradeStatus = "Partner declined trade"
            if hook then hook.event("logTrade", "warn", "Trade Declined", "Partner declined the trade") end
            openTrade = nil
            openAt = 0
        end
    end

    local function step(force)
        if not cfg.tradeEnabled then
            st.tradeStatus = "OFF"
            return
        end
        if busy or not st.profile then return end
        local role = getRole()
        if role == "none" then
            st.tradeStatus = "Set Main Username (TRADE_MAIN)"
            return
        end

        -- Timeout stuck open trades
        if openTrade and openAt > 0 and os.clock() - openAt > 45 then
            ctx.req("tradeCancel")
            openTrade = nil
            openAt = 0
            st.tradeStatus = "Cancelled timed-out trade"
            return
        end

        -- Receiver logic: wait for partner items/gems then accept
        if role == "receive" then
            if openTrade and openTrade.state == "open" then
                local me, them = sideOf(openTrade)
                if me and them then
                    if cfg.tradePeersOnly == true and peers then
                        local pl = Players:GetPlayerByUserId(tonumber(them.user) or 0)
                        local pname = tostring(them.name or (pl and pl.Name) or "")
                        if pname == "" or not peers.isPeer(pname, true) then
                            ctx.req("tradeCancel")
                            openTrade = nil
                            openAt = 0
                            st.tradeStatus = "Peers-only: cancelled trade with " .. (pname ~= "" and pname or "unknown")
                            if hook then hook.event("logTrade", "warn", "Trade Cancelled", "Peers-only mode: partner `" .. pname .. "` is not running this script") end
                            return
                        end
                    end
                    local themHas = (type(them.items) == "table" and #them.items > 0) or ((tonumber(them.gems) or 0) > 0)
                    if themHas and not me.accepted then
                        local r = ctx.req("tradeAccept", openTrade.version)
                        st.tradeStatus = (r and r.ok) and "Receiver accepted offer" or ("Accept err: " .. tostring(r and r.err or "?"))
                        if hook and r and r.ok then
                            local inc = {}
                            if type(them.items) == "table" then
                                for _, it in ipairs(them.items) do
                                    local kind = tostring(type(it) == "table" and (it.kind or it.type) or "item")
                                    local idv = tostring(type(it) == "table" and (it.id or it.key or it.uid) or "?")
                                    local lbl = (kind == "hero" and ctx.heroLabelById and ctx.heroLabelById[idv])
                                        or (kind == "pet" and ctx.petLabelById and ctx.petLabelById[idv])
                                        or (kind .. " " .. idv)
                                    inc[#inc + 1] = lbl
                                end
                            end
                            if (tonumber(them.gems) or 0) > 0 then inc[#inc + 1] = tostring(math.floor(tonumber(them.gems))) .. " gems" end
                            hook.event("logTradeItems", "trade", "Incoming Offer Accepted",
                                (#inc > 0) and ("• " .. table.concat(inc, "\n• ")) or "(no detail)")
                        end
                    elseif not themHas then
                        st.tradeStatus = "Waiting partner offer..."
                    end
                end
            else
                st.tradeStatus = "Receiver ready (listening)"
            end
            return
        end

        -- Sender logic
        busy = true
        local okS, errS = pcall(function()
            if not (openTrade and openTrade.state == "open") then
                local interval = math.max(5, tonumber(cfg.tradeInterval) or 20)
                if not force and os.clock() - lastAttemptAt < interval then
                    return
                end
                local targetCheck = findMainPlayer()
                if not targetCheck then
                    st.tradeStatus = "Main not in server: " .. tostring(cfg.tradeMain)
                    return
                end
            end
            local p = ctx.refreshProfile() or st.profile
            if not p then return end
            local Trade = mods.Trade
            if Trade and type(Trade.canTrade) == "function" then
                local okC, can, reason = pcall(Trade.canTrade, p)
                ctx.restoreIdent()
                if okC and can == false then
                    st.tradeStatus = "Locked: " .. tostring(reason or "cannot trade")
                    return
                end
            end

            if openTrade and openTrade.state == "open" then
                local me = sideOf(openTrade)
                if me and not me.accepted then
                    local refs, gemAmt, labels = gatherRefs(p)
                    if type(labels) == "table" and #labels > 0 then
                        lastOfferDesc = "• " .. table.concat(labels, "\n• ")
                        if gemAmt > 0 then lastOfferDesc = lastOfferDesc .. string.format("\n• %d gems", gemAmt) end
                    elseif gemAmt > 0 then
                        lastOfferDesc = string.format("• %d gems", gemAmt)
                    end
                    local added = 0
                    if type(me.items) == "table" and #me.items == 0 then
                        for _, ref in ipairs(refs) do
                            local r = ctx.req("tradeAdd", ref)
                            if r and r.ok then added += 1 end
                            task.wait(0.2)
                        end
                    end
                    if gemAmt > 0 and (tonumber(me.gems) or 0) == 0 then
                        ctx.req("tradeGems", gemAmt)
                        task.wait(0.2)
                    end
                    local trNow = openTrade
                    if trNow and trNow.state == "open" then
                        local meNow = sideOf(trNow)
                        local hasOffer = (meNow and type(meNow.items) == "table" and #meNow.items > 0) or (meNow and (tonumber(meNow.gems) or 0) > 0) or added > 0 or gemAmt > 0
                        if hasOffer then
                            local r = ctx.req("tradeAccept", trNow.version)
                            st.tradeStatus = (r and r.ok) and "Sent offer & accepted" or ("Accept err: " .. tostring(r and r.err or "?"))
                            if hook and r and r.ok then
                                hook.event("logTradeItems", "trade", "Offer Sent", lastOfferDesc ~= "" and lastOfferDesc or "(empty)")
                            end
                        else
                            ctx.req("tradeCancel")
                            openTrade = nil
                            st.tradeStatus = "Nothing matching filters to send"
                        end
                    end
                end
                return
            end

            local target = findMainPlayer()
            if not target then
                st.tradeStatus = "Main not in server: " .. tostring(cfg.tradeMain)
                return
            end
            local refs, gemAmt = gatherRefs(p)
            if #refs == 0 and gemAmt == 0 then
                st.tradeStatus = "Waiting for tradeable items"
                return
            end
            lastAttemptAt = os.clock()
            local r = ctx.req("tradeRequest", target.UserId)
            st.tradeStatus = (r and r.ok) and ("Requested trade -> " .. target.Name) or ("Req err: " .. tostring(r and r.err or "?"))
        end)
        if not okS then
            st.tradeStatus = "Trade err: " .. tostring(errS)
        end
        busy = false
    end

    local function cancel()
        if openTrade then
            ctx.req("tradeCancel")
            openTrade = nil
            openAt = 0
        end
    end

    return {
        onPush = onPush,
        step = step,
        cancel = cancel,
    }
end

---------------------------------------------------------------- Anime Bit Summoners System
-- PlaceId: 87434180582990 | UniverseId: 10784927734
-- Verified from ScriptIndex_87434180582990.json & RemoteDump_87434180582990.txt
local function runABSSystem(Renderer, StudioTab, installUiPolish, env)
    local GAME_NAME = "Anime Bit Summoners"
    local PLACE_ID = 87434180582990
    local CFG_DIR = "NCHUB/anime-bit-summoners"
    local SHARED_FILE = CFG_DIR .. "/shared_default.json"

    local Players = game:GetService("Players")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local HttpService = game:GetService("HttpService")
    local RunService = game:GetService("RunService")
    local TeleportService = game:GetService("TeleportService")
    local GuiService = game:GetService("GuiService")
    local VirtualUser = nil
    pcall(function() VirtualUser = game:GetService("VirtualUser") end)
    local VirtualInputManager = nil
    pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

    local player = Players.LocalPlayer
    local userId = tonumber(player and player.UserId) or 0
    local userFile = CFG_DIR .. "/user_" .. tostring(userId) .. ".json"

    ---------------------------------------------------------------- thread-identity isolation
    local _setId = (type(env) == "table" and (env.setthreadidentity or env.setidentity or env.setthreadcontext))
        or rawget(_G, "setthreadidentity") or rawget(_G, "setidentity") or rawget(_G, "setthreadcontext")
    local _getId = (type(env) == "table" and (env.getthreadidentity or env.getidentity or env.getthreadcontext))
        or rawget(_G, "getthreadidentity") or rawget(_G, "getidentity") or rawget(_G, "getthreadcontext")
    local _origId = 8
    if type(_getId) == "function" then
        local okI, curI = pcall(_getId)
        if okI and type(curI) == "number" and curI >= 6 then
            _origId = curI
        end
    end
    local function restoreIdent()
        if type(_setId) == "function" then
            pcall(_setId, _origId)
        end
    end
    local function isolatedRequire(node)
        if not node then return nil end
        local packed
        local co = coroutine.create(function()
            packed = table.pack(pcall(require, node))
        end)
        local resumed = coroutine.resume(co)
        restoreIdent()
        if resumed and packed and packed[1] and type(packed[2]) == "table" then
            return packed[2]
        end
        return nil
    end

    ---------------------------------------------------------------- game modules & remotes
    local Shared = ReplicatedStorage:FindFirstChild("Shared")
    local Systems = Shared and Shared:FindFirstChild("Systems")
    local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local Request = Remotes and Remotes:FindFirstChild("Request")
    local Push = Remotes and Remotes:FindFirstChild("Push")

    local Config = isolatedRequire(Shared and Shared:FindFirstChild("Config"))
    local Content = isolatedRequire(Shared and Shared:FindFirstChild("Content"))
    local Story = isolatedRequire(Systems and Systems:FindFirstChild("Story"))
    local Raids = isolatedRequire(Systems and Systems:FindFirstChild("Raids"))
    local Daily = isolatedRequire(Systems and Systems:FindFirstChild("Daily"))
    local Quests = isolatedRequire(Systems and Systems:FindFirstChild("Quests"))
    local Profile = isolatedRequire(Systems and Systems:FindFirstChild("Profile"))
    local InventorySale = isolatedRequire(Systems and Systems:FindFirstChild("InventorySale"))
    local AutoSalvage = isolatedRequire(Systems and Systems:FindFirstChild("AutoSalvage"))
    local Shop = isolatedRequire(Systems and Systems:FindFirstChild("Shop"))
    local extraMods = {
        Config = Config,
        Content = Content,
        Story = Story,
        Raids = Raids,
        PowerGuide = isolatedRequire(Systems and Systems:FindFirstChild("PowerGuide")),
        Trade = isolatedRequire(Systems and Systems:FindFirstChild("Trade")),
        Items = isolatedRequire(Systems and Systems:FindFirstChild("Items")),
    }
    local psClient = player and player:FindFirstChild("PlayerScripts")
    psClient = psClient and psClient:FindFirstChild("Client")
    local bvLegacyMod = psClient and psClient:FindFirstChild("Battle")
    bvLegacyMod = bvLegacyMod and bvLegacyMod:FindFirstChild("BattleView")
    local bvRefinedMod = psClient and psClient:FindFirstChild("Refined")
    bvRefinedMod = bvRefinedMod and bvRefinedMod:FindFirstChild("Battle")
    bvRefinedMod = bvRefinedMod and bvRefinedMod:FindFirstChild("BattleView")
    local BattleViewLegacy = isolatedRequire(bvLegacyMod)
    local BattleViewRefined = isolatedRequire(bvRefinedMod)

    local function fmtNum(n)
        n = math.floor(tonumber(n) or 0)
        if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
        if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
        if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
        return tostring(n)
    end

    local function safeName(s)
        local clean = tostring(s or "Default"):gsub("[^%w_%-]", "_")
        if clean == "" then clean = "Default" end
        return clean:sub(1, 32)
    end

    local function profileFile(name)
        return CFG_DIR .. "/profile_" .. safeName(name) .. ".json"
    end

    ---------------------------------------------------------------- defaults (all auto OFF on first run)
    local DEFAULTS = {
        useSharedConfig = false,
        profileName = "Default",

        autoFarm = false,
        farmMode = "Infinite",
        storyStage = "",
        raidBoss = "",
        raidDiff = "Normal",
        worldBossPriority = false,
        keepAutoBattle = false,
        battleSpeed = 2,
        speed3x = false,
        autoUlt = false,
        powerProgression = false,
        powerAutoScale = true,
        powerRatioPct = 115,
        powerSteps = {},

        autoGuildCheck = false,
        autoGuildBoss = false,
        autoArena = false,
        autoArenaClaim = false,

        autoFreePull = false,
        autoSummon = false,
        summonBanner = "standard",
        summonCount = "10",
        gemReserve = 0,
        autoHatchPets = false,

        autoQuickLoot = false,
        autoDailyLogin = false,
        autoShopDaily = false,
        autoDailyTasks = false,
        autoWeeklyQuests = false,
        autoFeats = false,
        autoPassClaim = false,
        autoClaimMail = false,
        promoCodes = "",

        autoEquipTeam = false,
        autoEnhanceGear = false,
        enhanceMaxLevel = 20,
        oreReserve = 0,
        goldReserve = 0,
        autoSellGear = false,
        autoSalvageGear = false,
        autoSellPets = false,
        autoSellHeroes = false,
        sellRarities = { "Common (R)", "Epic (SR)" },

        tradeEnabled = false,
        tradeMode = "Auto",
        tradeMain = "",
        tradeAllowAll = false,
        tradeSenders = "",
        tradeHeroes = false,
        tradeHeroMin = "Secret (XR)",
        tradeGear = false,
        tradeGearMin = "Mythic (UR)",
        tradePets = false,
        tradePetMin = "Mythic (UR)",
        tradeMaterials = false,
        tradeMatMin = 1,
        tradeGems = false,
        tradeGemsKeep = 0,
        tradeGemsMin = 1000,
        tradeInterval = 20,
        tradeTrustPeers = true,
        tradePeersOnly = false,
        tradeHeroPick = {},
        tradeHeroNames = "",
        tradeHeroPickOnly = false,
        tradePetPick = {},
        tradePetNames = "",
        tradePetPickOnly = false,

        logEnabled = false,
        logWebhook = "",
        logMention = "",
        logTrade = true,
        logTradeItems = true,
        logPeers = false,
        logSession = true,
        logErrors = true,

        blackScreen = false,
        fpsCap = 0,
        saverFps = 15,
        saverHideUi = true,
        blackScreenKey = "F7",
        antiAfk = true,
        autoRejoinKick = false,

        gameAutoNext = false,
        gameAutoLevel = false,
        gameAutoEquip = false,
        gameAutoLoot = false,
        gameCalm = false,
        gameNoAtomic = false,
        gameMuteMusic = false,
        gameResetFloor = 0,
    }

    local function cloneVal(v)
        if type(v) ~= "table" then return v end
        local out = {}
        for k, item in pairs(v) do
            out[k] = cloneVal(item)
        end
        return out
    end

    local function ensureFolder(path)
        if type(isfolder) ~= "function" or type(makefolder) ~= "function" then return false end
        local cur = ""
        for part in path:gmatch("[^/]+") do
            cur = cur == "" and part or (cur .. "/" .. part)
            local okE, exists = pcall(isfolder, cur)
            if not (okE and exists) then
                pcall(makefolder, cur)
            end
        end
        local okDone, exists = pcall(isfolder, path)
        return okDone and exists
    end

    local function readJson(path)
        if type(readfile) ~= "function" then return nil end
        if type(isfile) == "function" then
            local okE, exists = pcall(isfile, path)
            if not (okE and exists) then return nil end
        end
        local okR, raw = pcall(readfile, path)
        if not okR or type(raw) ~= "string" or raw == "" then return nil end
        local okD, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if okD and type(data) == "table" then return data end
        return nil
    end

    local function writeJson(path, tbl)
        if type(writefile) ~= "function" then return false end
        ensureFolder(CFG_DIR)
        local okE, body = pcall(function() return HttpService:JSONEncode(tbl) end)
        if not okE or type(body) ~= "string" then return false end
        local okW = pcall(writefile, path, body)
        return okW
    end

    local cfg = cloneVal(DEFAULTS)
    local function mergeIntoCfg(data)
        if type(data) ~= "table" then return end
        for k, def in pairs(DEFAULTS) do
            local val = data[k]
            if val ~= nil and type(val) == type(def) then
                cfg[k] = cloneVal(val)
            end
        end
    end

    -- Multi-instance load: per-account file takes priority unless useSharedConfig is toggled on
    local initialUserCfg = readJson(userFile)
    if initialUserCfg then
        if initialUserCfg.useSharedConfig == true then
            mergeIntoCfg(readJson(SHARED_FILE))
            cfg.useSharedConfig = true
            if type(initialUserCfg.profileName) == "string" then
                cfg.profileName = initialUserCfg.profileName
            end
        else
            mergeIntoCfg(initialUserCfg)
        end
    end
    -- Never boot into a trapped black screen / FPS cap from saved JSON on normal desktop runs;
    -- Spellex headless runs re-enable PERF via getgenv().ABS_CONFIG right after this.
    cfg.blackScreen = false
    cfg.fpsCap = 0

    local function activeConfigPath()
        return cfg.useSharedConfig and SHARED_FILE or userFile
    end

    local savePending = false
    local extOnlyPerf = false
    local function saveNow(pathOverride)
        savePending = false
        if not pathOverride and extOnlyPerf then
            return false
        end
        local path = pathOverride or activeConfigPath()
        local ok = writeJson(path, cfg)
        if cfg.useSharedConfig and not pathOverride then
            -- Keep a lightweight pointer on the per-account file so next boot knows shared mode is active
            writeJson(userFile, { useSharedConfig = true, profileName = cfg.profileName })
        end
        return ok
    end

    local function saveSoon()
        if savePending then return end
        savePending = true
        task.delay(1.2, function()
            if savePending then
                saveNow()
            end
        end)
    end

    ---------------------------------------------------------------- state & hub handle
    local tierStr = (type(env) == "table" and env.DevilPrivateFeatures and env.DevilPrivateFeatures.premium) and "PREMIUM"
        or (rawget(_G, "LRM_KeyTier") and tostring(rawget(_G, "LRM_KeyTier")):upper())
        or "STANDALONE"

    local hub = {
        alive = true,
        cfg = cfg,
        state = {
            profile = nil,
            farm = nil,
            inBattle = false,
            battleMode = "",
            serverSpeed = nil,
            speedStatus = "Idle",
            teamPower = 0,
            powerStatus = "Idle",
            tradeStatus = "OFF",
            tradesDone = 0,
            peerStatus = "Peers: 0",
            logStatus = "OFF",
            logSent = 0,
            wbOpen = false,
            wbBoss = "-",
            wbStatus = "Idle",
            farmStatus = "Idle",
            guildStatus = "Idle",
            arenaStatus = "Idle",
            summonStatus = "Idle",
            rewardsStatus = "Idle",
            gearStatus = "Idle",
            multiStatus = "Idle",
            afkNudges = 0,
            lastError = "",
            runs = 0,
            wins = 0,
            lastReqAt = 0,
            backoffUntil = 0,
        },
        conns = {},
        controls = {},
        window = nil,
        studio = nil,
        coverGui = nil,
        fpsCapped = false,
        renderOff = false,
    }
    local st = hub.state

    local function bindConn(signal, fn)
        if not signal then return nil end
        local ok, c = pcall(function() return signal:Connect(fn) end)
        if ok and c then
            hub.conns[#hub.conns + 1] = c
            return c
        end
        return nil
    end

    local function notify(title, desc, dur)
        if hub.window then
            pcall(hub.window.Notify, hub.window, {
                Title = tostring(title or "NC HUB"),
                Description = tostring(desc or ""),
                Duration = tonumber(dur) or 3.5,
            })
        end
    end

    local function req(action, ...)
        if not Request or not hub.alive then
            return { ok = false, err = "Remote unavailable" }
        end
        if os.clock() < st.backoffUntil then
            return { ok = false, err = "backoff" }
        end
        local gap = os.clock() - st.lastReqAt
        if gap < 0.12 then
            task.wait(0.12 - gap)
        end
        st.lastReqAt = os.clock()
        local ok, res = pcall(Request.InvokeServer, Request, action, ...)
        if not ok then
            st.lastError = tostring(res):sub(1, 90)
            return { ok = false, err = st.lastError }
        end
        if type(res) == "table" and res.ok == false then
            local e = tostring(res.err or "")
            if e:lower():find("slow down", 1, true) then
                st.backoffUntil = os.clock() + 1.5
            end
        end
        return type(res) == "table" and res or { ok = false, err = "bad reply" }
    end

    ---------------------------------------------------------------- catalog helpers
    local storyOptions, storyMap = {}, {}
    if Story and type(Story.stages) == "table" then
        for i, entry in ipairs(Story.stages) do
            local rName = (entry.region and entry.region.name) or ("World " .. tostring(entry.world or 1))
            local sNum = (entry.stage and entry.stage.num) or i
            local label = string.format("%03d | %s #%s", entry.index or i, tostring(rName), tostring(sNum))
            storyOptions[#storyOptions + 1] = label
            storyMap[label] = entry.index or i
        end
    end
    if #storyOptions == 0 then
        storyOptions[1] = "1 | Stage 1"
        storyMap[storyOptions[1]] = 1
    end
    if cfg.storyStage == "" or not storyMap[cfg.storyStage] then
        cfg.storyStage = storyOptions[1]
    end

    local raidOptions, raidMap = {}, {}
    if Content and type(Content.raids) == "table" then
        for _, r in ipairs(Content.raids) do
            local label = tostring(r.name or r.id)
            raidOptions[#raidOptions + 1] = label
            raidMap[label] = r.id
        end
    end
    if #raidOptions == 0 then
        raidOptions[1] = "None"
    end
    if cfg.raidBoss == "" or not raidMap[cfg.raidBoss] then
        cfg.raidBoss = raidOptions[1]
    end

    local raidDiffs = (Raids and type(Raids.Order) == "table" and Raids.Order) or { "Normal", "Hard", "Nightmare", "Unreal" }

    local bannerOptions = {}
    if Content and type(Content.banners) == "table" then
        for _, b in ipairs(Content.banners) do
            if type(b) == "table" and type(b.id) == "string" then
                bannerOptions[#bannerOptions + 1] = b.id
            end
        end
    end
    if #bannerOptions == 0 then bannerOptions[1] = "standard" end
    if not table.find(bannerOptions, cfg.summonBanner) then
        cfg.summonBanner = bannerOptions[1]
    end

    local rawTiers = (Config and type(Config.Tiers) == "table" and Config.Tiers)
        or { "Common", "Epic", "Legendary", "Mythic", "Transcendent", "Secret" }
    local tierLetters = (Config and type(Config.TierLetter) == "table" and Config.TierLetter)
        or { Common = "R", Epic = "SR", Legendary = "SSR", Mythic = "UR", Transcendent = "LR", Secret = "XR", Supreme = "SC" }
    local tierOptions = {}
    local tierLabelByKey = {}
    local tierKeyByToken = {}
    for _, tKey in ipairs(rawTiers) do
        local ks = tostring(tKey)
        local letter = tierLetters[ks]
        local label = letter and (ks .. " (" .. tostring(letter) .. ")") or ks
        tierOptions[#tierOptions + 1] = label
        tierLabelByKey[ks] = label
        tierKeyByToken[ks:lower()] = ks
        tierKeyByToken[label:lower()] = ks
        if letter then
            tierKeyByToken[tostring(letter):lower()] = ks
        end
    end
    tierKeyByToken["supreme"] = "Supreme"
    tierKeyByToken["supreme (sc)"] = "Supreme"
    tierKeyByToken["sc"] = "Supreme"

    local function normalizeTier(raw)
        local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" then return nil end
        local hit = tierKeyByToken[s:lower()]
        if hit then return hit end
        local head = s:match("^([^(]+)")
        if head then
            head = head:gsub("^%s+", ""):gsub("%s+$", ""):lower()
            if tierKeyByToken[head] then return tierKeyByToken[head] end
        end
        return nil
    end

    local function tierRankOf(raw)
        local key = normalizeTier(raw)
        if not key then return 99 end
        local ti = Config and Config.TierIndex
        if type(ti) == "table" and tonumber(ti[key]) then
            return tonumber(ti[key])
        end
        local fb = { Common = 1, Epic = 2, Legendary = 3, Mythic = 4, Transcendent = 5, Secret = 6, Supreme = 7 }
        return fb[key] or 99
    end

    ---------------------------------------------------------------- unit catalogs (trade picker: pick exact units)
    local function buildUnitCatalog(byId, arr)
        local src = {}
        if type(byId) == "table" then
            for id, def in pairs(byId) do
                if type(def) == "table" then src[#src + 1] = { id = tostring(id), def = def } end
            end
        end
        if #src == 0 and type(arr) == "table" then
            for _, def in ipairs(arr) do
                if type(def) == "table" and def.id ~= nil then src[#src + 1] = { id = tostring(def.id), def = def } end
            end
        end
        table.sort(src, function(a, b)
            local ra, rb = tierRankOf(a.def.rarity), tierRankOf(b.def.rarity)
            if ra ~= rb then return ra > rb end
            return tostring(a.def.name or a.id):lower() < tostring(b.def.name or b.id):lower()
        end)
        local options, idByLabel, labelById, idByName = {}, {}, {}, {}
        local used = {}
        for _, e in ipairs(src) do
            local key = normalizeTier(e.def.rarity)
            local letter = key and tierLetters[key]
            local base = tostring(e.def.name or e.id)
            local label = letter and (base .. " (" .. tostring(letter) .. ")") or base
            if used[label] then
                label = label .. " #" .. e.id
            end
            used[label] = true
            options[#options + 1] = label
            idByLabel[label] = e.id
            labelById[e.id] = label
            idByName[base:lower()] = e.id
            idByName[label:lower()] = e.id
            idByName[e.id:lower()] = e.id
        end
        return options, idByLabel, labelById, idByName
    end

    local heroOptions, heroIdByLabel, heroLabelById, heroIdByName =
        buildUnitCatalog(Content and Content.heroById, Content and (Content.heroes or Content.units))
    local petOptions, petIdByLabel, petLabelById, petIdByName =
        buildUnitCatalog(Content and Content.petById, Content and Content.pets)
    if #heroOptions == 0 then heroOptions[1] = "(no hero catalog)" end
    if #petOptions == 0 then petOptions[1] = "(no pet catalog)" end

    -- Normalize any legacy saved sellRarities (e.g. "Common" -> "Common (R)")
    if type(cfg.sellRarities) == "table" then
        local normList, seen = {}, {}
        for _, rv in ipairs(cfg.sellRarities) do
            local key = normalizeTier(rv)
            if key and not seen[key] then
                seen[key] = true
                normList[#normList + 1] = tierLabelByKey[key] or key
            end
        end
        if #normList > 0 then
            cfg.sellRarities = normList
        end
    end

    -- Helper resolvers for Story / Raid / Difficulty labels (used by Spellex config & Power Ladder)
    local function resolveStoryLabel(raw)
        if raw == nil then return nil end
        local n = tonumber(raw)
        if n then
            for lbl, idx in pairs(storyMap) do
                if idx == math.floor(n) then return lbl end
            end
        end
        local s = tostring(raw):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" then return nil end
        for _, lbl in ipairs(storyOptions) do
            if lbl:lower() == s or lbl:lower():find(s, 1, true) then return lbl end
        end
        return nil
    end
    local function resolveRaidLabel(raw)
        if raw == nil then return nil end
        local s = tostring(raw):lower():gsub("^%s+", ""):gsub("%s+$", "")
        if s == "" then return nil end
        for lbl, rid in pairs(raidMap) do
            if lbl:lower() == s or tostring(rid):lower() == s or lbl:lower():find(s, 1, true) then
                return lbl
            end
        end
        return nil
    end
    local function resolveRaidDiff(raw)
        if raw == nil then return nil end
        local s = tostring(raw):lower():gsub("^%s+", ""):gsub("%s+$", "")
        for _, d in ipairs(raidDiffs) do
            if tostring(d):lower() == s then return d end
        end
        return nil
    end

    local extActive, extMeta = applyExternalABSConfig(env, cfg, {
        resolveStoryLabel = resolveStoryLabel,
        resolveRaidLabel = resolveRaidLabel,
        resolveRaidDiff = resolveRaidDiff,
        bannerOptions = bannerOptions,
        normalizeTier = normalizeTier,
        tierLabelByKey = tierLabelByKey,
    })
    if extActive and extMeta and extMeta.isExternal then
        extOnlyPerf = true
    end

    ---------------------------------------------------------------- control sync
    local function regControl(key, handle)
        hub.controls[key] = handle
        return handle
    end

    local function syncControls()
        for key, h in pairs(hub.controls) do
            if cfg[key] ~= nil and h and type(h.SetValue) == "function" then
                pcall(function() h:SetValue(cfg[key], true) end)
            end
        end
    end

    local function setField(key, value)
        if extOnlyPerf and key ~= "blackScreen" and key ~= "fpsCap" then
            extOnlyPerf = false
        end
        cfg[key] = value
        saveSoon()
    end

    ---------------------------------------------------------------- performance / black screen / survival
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")

    -- Session rewards, mirrored from Client.FarmRecap.settle (Push "battleResult"): rewards.rewards holds
    -- gold / gems / heroXp, material counts, mailed, salvagedOre and medals; rewards.gear the dropped
    -- pieces ({tier, salvaged}); rewards.scrollXp adds hero XP. Guild boss results are skipped like the game.
    local REWARD_KEYS = { "candyCane", "ascensionStone", "raidCore", "traitCrystal", "enhanceOre", "capsuleToken",
        "enhanceScroll", "fineScroll", "royalScroll", "petFood", "petFish", "petRoast", "petFeast" }
    -- Client.Rewards MAT_NAME / ResultArt colours
    local REWARD_NAME = {
        gold = "Gold", gems = "Gems", heroXp = "Hero XP", ascensionStone = "Asc. Stone", traitCrystal = "Shards",
        capsuleToken = "Pet egg", enhanceOre = "Ore", fineScroll = "Fine scroll", royalScroll = "Royal scroll",
        enhanceScroll = "Basic XP scroll", raidCore = "Raid core", petFood = "Pet kibble", petFish = "Pet fish",
        petRoast = "Pet roast", petFeast = "Pet feast", candyCane = "Candy cane", medals = "Medals", gear = "Gear",
    }
    local REWARD_COLOR = {
        gold = Color3.fromHex("ffe08b"), gems = Color3.fromHex("a9dcff"), heroXp = Color3.fromHex("b5d6ff"),
        enhanceOre = Color3.fromHex("dfe6ff"), ascensionStone = Color3.fromHex("b6f7d8"),
        traitCrystal = Color3.fromHex("ffb8dc"), raidCore = Color3.fromHex("ffb3a6"), candyCane = Color3.fromHex("ffb3b8"),
    }
    -- Client.Refined.Battle.RaidLoot tier colours / order
    local GEAR_TIERS = { "Secret", "Transcendent", "Mythic", "Legendary", "Epic", "Common" }
    local GEAR_COLOR = {
        Common = Color3.fromHex("58a6ff"), Epic = Color3.fromHex("b06cff"), Legendary = Color3.fromHex("ffc23c"),
        Mythic = Color3.fromHex("ff5a5e"), Transcendent = Color3.fromHex("ff7ae0"), Secret = Color3.fromHex("ffffff"),
    }

    local function newRecap()
        return {
            since = os.clock(), battles = 0, wins = 0, losses = 0, bossRuns = 0, floors = 0, damage = 0,
            gold = 0, gems = 0, heroXp = 0, items = {}, gear = 0, gearTier = {}, salvaged = 0, mailed = 0, medals = 0,
            startGems = nil, startGold = nil,
        }
    end
    local function num(v)
        v = tonumber(v)
        if v == nil or v ~= v or v == math.huge or v == -math.huge then return 0 end
        return v
    end
    local function addBattleRewards(recap, data)
        if type(data) ~= "table" or data.mode == "guildboss" then return false end
        local rewards = data.rewards
        if type(rewards) ~= "table" or rewards.ok ~= true then return false end
        local got = type(rewards.rewards) == "table" and rewards.rewards or {}
        local result = type(data.result) == "table" and data.result or {}
        recap.battles += 1
        recap.gold += num(got.gold)
        recap.gems += num(got.gems)
        recap.heroXp += num(got.heroXp) + num(rewards.scrollXp)
        recap.mailed += num(got.mailed)
        for _, key in ipairs(REWARD_KEYS) do
            local total = num(got[key])
            if key == "enhanceOre" then total += num(got.salvagedOre) end
            if total > 0 then recap.items[key] = (recap.items[key] or 0) + total end
        end
        if type(got.medals) == "table" then
            for _ in pairs(got.medals) do recap.medals += 1 end
        end
        if type(rewards.gear) == "table" then
            for _, piece in ipairs(rewards.gear) do
                recap.gear += 1
                if type(piece) == "table" and piece.salvaged then
                    recap.salvaged += 1
                else
                    local tier = type(piece) == "table" and tostring(piece.tier or "?") or "?"
                    recap.gearTier[tier] = (recap.gearTier[tier] or 0) + 1
                end
            end
        end
        if data.mode == "infinite" then
            recap.floors += num(result.waves)
        elseif result.reason ~= "retreat" then
            if data.mode == "worldboss" then
                recap.bossRuns += 1
                recap.damage += num(rewards.damage)
            elseif result.win then
                recap.wins += 1
            else
                recap.losses += 1
            end
        end
        return true
    end
    local recap = newRecap()
    hub.recap = recap

    local function profileGems()
        local p = st.profile
        return tonumber(p and (p.gems or (p.currencies and p.currencies.gems)))
    end
    local function profileGold()
        local p = st.profile
        return tonumber(p and (p.gold or (p.currencies and p.currencies.gold)))
    end

    local SAVER_KEYS = { "F6", "F7", "F8", "F9", "F10", "RightShift", "End", "Delete" }
    local function saverKeyName()
        local k = tostring(cfg.blackScreenKey or "F7")
        if not table.find(SAVER_KEYS, k) then return "F7" end -- Enum.KeyCode[bad] throws, so only listed keys are used
        return k
    end

    -- The game draws nearly everything as pixel GUI, so hiding its ScreenGuis is what actually saves CPU/GPU
    -- while 3D is off. Each screen remembers the Enabled value the game last wanted and gets it back.
    local saver = { gui = nil, hidden = {}, wanted = {}, conns = {}, setting = false, fps = 0, refresh = nil }
    local function isOwnGui(sg)
        if sg == hub.coverGui then return true end
        local w = hub.window
        if w and (sg == w.Gui or sg == w.FloatingGui) then return true end
        local name = sg.Name
        return name:sub(1, 2) == "NC" or name:find("NullCore", 1, true) ~= nil or name:find("Devil", 1, true) ~= nil
    end
    local function hideScreen(sg)
        if not sg:IsA("ScreenGui") or isOwnGui(sg) or saver.hidden[sg] then return end
        saver.hidden[sg] = true
        saver.wanted[sg] = sg.Enabled
        saver.setting = true
        pcall(function() sg.Enabled = false end)
        saver.setting = false
        saver.conns[#saver.conns + 1] = sg:GetPropertyChangedSignal("Enabled"):Connect(function()
            if saver.setting or not saver.hidden[sg] then return end
            saver.wanted[sg] = sg.Enabled -- the game switched screens: keep its wish, stay hidden
            if sg.Enabled then
                task.defer(function()
                    if saver.hidden[sg] then
                        saver.setting = true
                        pcall(function() sg.Enabled = false end)
                        saver.setting = false
                    end
                end)
            end
        end)
    end
    local function hideGameUi()
        local pg = player and player:FindFirstChildOfClass("PlayerGui")
        if not pg then return end
        for _, child in ipairs(pg:GetChildren()) do hideScreen(child) end
        saver.conns[#saver.conns + 1] = pg.ChildAdded:Connect(function(child)
            task.defer(function()
                if saver.gui and child.Parent == pg then hideScreen(child) end
            end)
        end)
    end
    local function restoreGameUi()
        for _, c in ipairs(saver.conns) do pcall(function() c:Disconnect() end) end
        table.clear(saver.conns)
        for sg in pairs(saver.hidden) do
            local want = saver.wanted[sg]
            if sg.Parent and want ~= nil then
                saver.setting = true
                pcall(function() sg.Enabled = want end)
                saver.setting = false
            end
        end
        table.clear(saver.hidden)
        table.clear(saver.wanted)
    end

    local function tween(o, t, goal, style)
        local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal)
        tw:Play()
        return tw
    end
    local function make(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local function clockText(sec)
        sec = math.max(0, math.floor(sec))
        return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec / 60) % 60, sec % 60)
    end

    local INK, MUTED, LINE = Color3.fromRGB(236, 236, 242), Color3.fromRGB(128, 128, 140), Color3.fromRGB(40, 40, 48)
    local CARD, TILE, ACCENT = Color3.fromRGB(14, 14, 18), Color3.fromRGB(22, 22, 28), Color3.fromRGB(110, 170, 255)
    local GOOD, BAD = Color3.fromRGB(90, 220, 150), Color3.fromRGB(255, 110, 110)

    local function buildSaverGui(parent)
        local sg = make("ScreenGui", {
            Name = "NCABSBlackScreen", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 2147483645,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        }, nil)
        local bg = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, sg)
        make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, bg) -- swallows clicks

        local card = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53), Size = UDim2.fromOffset(500, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = CARD, BorderSizePixel = 0, BackgroundTransparency = 1,
        }, bg)
        make("UICorner", { CornerRadius = UDim.new(0, 14) }, card)
        local cardStroke = make("UIStroke", { Color = LINE, Thickness = 1, Transparency = 1 }, card)
        make("UIPadding", { PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 18), PaddingLeft = UDim.new(0, 20),
            PaddingRight = UDim.new(0, 20) }, card)
        make("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, card)
        local scale = make("UIScale", { Scale = 0.94 }, card)

        local function label(parentFrame, props)
            props.BackgroundTransparency = 1
            props.Font = props.Font or Enum.Font.GothamMedium
            props.TextColor3 = props.TextColor3 or INK
            props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
            props.TextTruncate = props.TextTruncate or Enum.TextTruncate.AtEnd
            return make("TextLabel", props, parentFrame)
        end

        -- header: live dot, title, uptime
        local head = make("Frame", { LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1 }, card)
        local ring = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(7, 15), Size = UDim2.fromOffset(10, 10),
            BackgroundColor3 = GOOD, BackgroundTransparency = 0.5, BorderSizePixel = 0 }, head)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
        local dot = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(7, 15), Size = UDim2.fromOffset(10, 10),
            BackgroundColor3 = GOOD, BorderSizePixel = 0 }, head)
        make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
        label(head, { Position = UDim2.fromOffset(22, 0), Size = UDim2.new(1, -130, 0, 18), Text = "SAVER MODE",
            Font = Enum.Font.GothamBlack, TextSize = 17 })
        label(head, { Position = UDim2.fromOffset(22, 17), Size = UDim2.new(1, -130, 0, 13), Text = "NC HUB  •  " .. GAME_NAME,
            TextColor3 = MUTED, TextSize = 11 })
        local uptime = label(head, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(110, 18),
            Text = "00:00:00", Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Right })
        label(head, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 17), Size = UDim2.fromOffset(110, 13),
            Text = "SESSION", TextColor3 = MUTED, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right })

        -- saver chips
        local chipRow = make("Frame", { LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, card)
        make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, chipRow)
        local chips = {}
        local function chip(order)
            local box = make("Frame", { LayoutOrder = order, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22),
                BackgroundColor3 = TILE, BorderSizePixel = 0 }, chipRow)
            make("UICorner", { CornerRadius = UDim.new(0, 11) }, box)
            make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, box)
            local stroke = make("UIStroke", { Color = LINE, Transparency = 0.2 }, box)
            local t = label(box, { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), Text = "", TextSize = 11,
                Font = Enum.Font.GothamBold, TextTruncate = Enum.TextTruncate.None })
            chips[#chips + 1] = { text = t, stroke = stroke }
            return chips[#chips]
        end
        local chip3d, chipFps, chipUi, chipLive = chip(1), chip(2), chip(3), chip(4)

        -- status rows
        local statusBox = make("Frame", { LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = TILE, BorderSizePixel = 0 }, card)
        make("UICorner", { CornerRadius = UDim.new(0, 10) }, statusBox)
        make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12) }, statusBox)
        make("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, statusBox)
        local rows = {}
        local function row(order, name)
            local r = make("Frame", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1 }, statusBox)
            label(r, { Size = UDim2.fromOffset(96, 16), Text = name, TextColor3 = MUTED, TextSize = 12 })
            rows[name] = label(r, { Position = UDim2.fromOffset(100, 0), Size = UDim2.new(1, -100, 0, 16), Text = "-",
                TextSize = 12, Font = Enum.Font.GothamBold })
        end
        row(1, "Farm"); row(2, "Mode"); row(3, "Battles"); row(4, "World Boss"); row(5, "Balance")

        -- rewards
        local rewardHead = make("Frame", { LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1 }, card)
        label(rewardHead, { Size = UDim2.new(1, -90, 1, 0), Text = "REWARDS EARNED", Font = Enum.Font.GothamBlack, TextSize = 12,
            TextColor3 = ACCENT })
        local reset = make("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(78, 18),
            BackgroundColor3 = TILE, BorderSizePixel = 0, Text = "RESET", Font = Enum.Font.GothamBold, TextSize = 10,
            TextColor3 = MUTED, AutoButtonColor = false }, rewardHead)
        make("UICorner", { CornerRadius = UDim.new(0, 9) }, reset)
        local grid = make("Frame", { LayoutOrder = 5, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1 }, card)
        make("UIGridLayout", { CellSize = UDim2.new(1 / 3, -6, 0, 50), CellPadding = UDim2.fromOffset(9, 8),
            SortOrder = Enum.SortOrder.LayoutOrder }, grid)
        local empty = label(card, { LayoutOrder = 6, Size = UDim2.new(1, 0, 0, 16), Text = "Waiting for the first battle result...",
            TextColor3 = MUTED, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center })

        -- footer: exit hint + button
        local foot = make("Frame", { LayoutOrder = 7, Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1 }, card)
        local hint = label(foot, { Size = UDim2.new(1, -130, 1, 0), Text = "", TextColor3 = MUTED, TextSize = 11, TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None })
        local exit = make("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(120, 32),
            BackgroundColor3 = ACCENT, BorderSizePixel = 0, Text = "", AutoButtonColor = false }, foot)
        make("UICorner", { CornerRadius = UDim.new(0, 10) }, exit)
        make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 210)) }, exit)
        local exitText = label(exit, { Size = UDim2.fromScale(1, 1), Text = "", Font = Enum.Font.GothamBlack, TextSize = 12,
            TextColor3 = Color3.fromRGB(10, 14, 24), TextXAlignment = Enum.TextXAlignment.Center })

        -- tiles: created on first non-zero value, count up when they change
        local tiles = {}
        local function tile(key, order, color)
            local t = tiles[key]
            if t then return t end
            local box = make("Frame", { LayoutOrder = order, BackgroundColor3 = TILE, BorderSizePixel = 0, BackgroundTransparency = 1 }, grid)
            make("UICorner", { CornerRadius = UDim.new(0, 10) }, box)
            local stroke = make("UIStroke", { Color = color, Transparency = 1, Thickness = 1 }, box)
            local bar = make("Frame", { Position = UDim2.fromOffset(0, 10), Size = UDim2.new(0, 3, 1, -20), BackgroundColor3 = color,
                BorderSizePixel = 0 }, box)
            make("UICorner", { CornerRadius = UDim.new(0, 2) }, bar)
            local name = label(box, { Position = UDim2.fromOffset(12, 7), Size = UDim2.new(1, -16, 0, 13), Text = REWARD_NAME[key] or key,
                TextColor3 = MUTED, TextSize = 11 })
            local value = label(box, { Position = UDim2.fromOffset(12, 21), Size = UDim2.new(1, -16, 0, 20), Text = "+0",
                Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = color })
            local counter = make("NumberValue", { Value = 0 }, box)
            local tileScale = make("UIScale", { Scale = 0.85 }, box)
            counter.Changed:Connect(function(v) value.Text = "+" .. fmtNum(v) end)
            tween(box, 0.35, { BackgroundTransparency = 0 })
            tween(tileScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
            t = { box = box, stroke = stroke, name = name, value = value, counter = counter, shown = 0 }
            tiles[key] = t
            return t
        end
        local function setTile(key, order, color, amount, sub)
            if amount <= 0 and not sub then return false end
            local t = tile(key, order, color)
            if sub then t.name.Text = (REWARD_NAME[key] or key) .. "  " .. sub end
            if amount ~= t.shown then
                local grew = amount > t.shown
                t.shown = amount
                tween(t.counter, 0.6, { Value = amount }, Enum.EasingStyle.Quad)
                if grew then
                    t.stroke.Transparency = 0
                    tween(t.stroke, 0.9, { Transparency = 1 }, Enum.EasingStyle.Sine)
                end
            end
            return true
        end

        local api = { gui = sg }
        function api.update(fps)
            local now = os.clock()
            uptime.Text = clockText(now - recap.since)
            local cap = hub.saverCap or 0
            chip3d.text.Text = hub.renderOff and "3D OFF" or "3D ON"
            chip3d.text.TextColor3 = hub.renderOff and GOOD or BAD
            chipFps.text.Text = string.format("FPS %d%s", math.floor(fps + 0.5), cap > 0 and (" / CAP " .. cap) or "")
            chipFps.text.TextColor3 = INK
            chipUi.text.Text = next(saver.hidden) and "GAME UI HIDDEN" or "GAME UI SHOWN"
            chipUi.text.TextColor3 = next(saver.hidden) and GOOD or MUTED
            local farmOn = st.farm and st.farm.active == true
            chipLive.text.Text = farmOn and "FARMING" or (cfg.autoFarm and "WAITING" or "IDLE")
            chipLive.text.TextColor3 = farmOn and GOOD or MUTED

            rows.Farm.Text = tostring(st.farmStatus or "-")
            rows.Mode.Text = string.format("%s%s", tostring(cfg.farmMode or "-"),
                st.inBattle and ("  •  in battle (" .. tostring(st.battleMode) .. ")") or "")
            rows.Battles.Text = string.format("%d  •  W %d  L %d%s%s", recap.battles, recap.wins, recap.losses,
                recap.bossRuns > 0 and ("  •  Boss " .. recap.bossRuns) or "",
                recap.floors > 0 and ("  •  Floors " .. recap.floors) or "")
            rows["World Boss"].Text = tostring(st.wbStatus or "-")
            local gems, gold = profileGems(), profileGold()
            if gems and recap.startGems == nil then recap.startGems = gems end
            if gold and recap.startGold == nil then recap.startGold = gold end
            if gems or gold then
                local dg, dd = (gems or 0) - (recap.startGems or gems or 0), (gold or 0) - (recap.startGold or gold or 0)
                rows.Balance.Text = string.format("Gems %s (%s%s)  •  Gold %s (%s%s)", fmtNum(gems or 0), dg >= 0 and "+" or "-",
                    fmtNum(math.abs(dg)), fmtNum(gold or 0), dd >= 0 and "+" or "-", fmtNum(math.abs(dd)))
            else
                rows.Balance.Text = "waiting for profile"
            end

            local any = false
            any = setTile("gems", 1, REWARD_COLOR.gems, recap.gems) or any
            any = setTile("gold", 2, REWARD_COLOR.gold, recap.gold) or any
            any = setTile("heroXp", 3, REWARD_COLOR.heroXp, recap.heroXp) or any
            if recap.gear > 0 then
                local parts = {}
                for _, tier in ipairs(GEAR_TIERS) do
                    local n = recap.gearTier[tier]
                    if n then parts[#parts + 1] = tier:sub(1, 1) .. n end
                end
                if recap.salvaged > 0 then parts[#parts + 1] = "S" .. recap.salvaged end
                local best = ACCENT
                for _, tier in ipairs(GEAR_TIERS) do
                    if recap.gearTier[tier] then best = GEAR_COLOR[tier] break end
                end
                any = setTile("gear", 4, best, recap.gear, table.concat(parts, " ")) or any
            end
            for i, key in ipairs(REWARD_KEYS) do
                any = setTile(key, 10 + i, REWARD_COLOR[key] or Color3.fromRGB(200, 200, 214), recap.items[key] or 0) or any
            end
            any = setTile("medals", 40, Color3.fromRGB(255, 215, 90), recap.medals) or any
            empty.Visible = not any

            local key = saverKeyName()
            hint.Text = string.format("Press %s or Exit to close • กด %s หรือปุ่ม Exit เพื่อปิดจอดำ", key, key)
            exitText.Text = "EXIT  [" .. key .. "]"
        end
        function api.reset()
            for _, t in pairs(tiles) do pcall(function() t.box:Destroy() end) end
            table.clear(tiles)
        end
        api.exit = exit
        api.resetButton = reset

        -- entrance + idle pulse (two looping tweens only: the screen stays cheap)
        tween(card, 0.4, { BackgroundTransparency = 0 })
        tween(cardStroke, 0.4, { Transparency = 0 })
        tween(scale, 0.55, { Scale = 1 }, Enum.EasingStyle.Back)
        TweenService:Create(ring, TweenInfo.new(1.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1),
            { Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1 }):Play()
        exit.MouseEnter:Connect(function() tween(exit, 0.15, { Size = UDim2.fromOffset(126, 34) }) end)
        exit.MouseLeave:Connect(function() tween(exit, 0.15, { Size = UDim2.fromOffset(120, 32) }) end)

        sg.Parent = parent
        return api
    end

    local function destroyCover()
        if saver.refresh then
            task.cancel(saver.refresh)
            saver.refresh = nil
        end
        if saver.fpsConn then
            saver.fpsConn:Disconnect()
            saver.fpsConn = nil
        end
        restoreGameUi()
        saver.gui = nil
        if hub.coverGui then
            pcall(function() hub.coverGui:Destroy() end)
            hub.coverGui = nil
        end
    end

    local function raiseOwnGui()
        if hub.window and hub.window.Gui then
            pcall(function() hub.window.Gui.DisplayOrder = 2147483646 end)
        end
        if hub.window and hub.window.FloatingGui then
            pcall(function() hub.window.FloatingGui.DisplayOrder = 2147483646 end)
        end
    end

    local applyPerf
    local function setBlackScreen(on)
        cfg.blackScreen = on == true
        saveSoon()
        local h = hub.controls and hub.controls.blackScreen
        if h and type(h.SetValue) == "function" then
            pcall(function() h:SetValue(cfg.blackScreen, true) end)
        end
        applyPerf()
    end

    applyPerf = function()
        if not hub.alive then return end
        if cfg.blackScreen then
            if not hub.coverGui then
                local parent = nil
                if type(gethui) == "function" then
                    local okH, h = pcall(gethui)
                    if okH and typeof(h) == "Instance" then parent = h end
                end
                if not parent then
                    parent = player and player:FindFirstChildOfClass("PlayerGui")
                end
                if parent then
                    local okB, api = pcall(buildSaverGui, parent)
                    if okB and api then
                        saver.gui = api
                        hub.coverGui = api.gui
                        api.exit.Activated:Connect(function() setBlackScreen(false) end)
                        api.resetButton.Activated:Connect(function()
                            recap = newRecap()
                            hub.recap = recap
                            api.reset()
                        end)
                        local frames, window0 = 0, os.clock()
                        saver.fpsConn = RunService.Heartbeat:Connect(function()
                            frames += 1
                            local dt = os.clock() - window0
                            if dt >= 1 then
                                saver.fps, frames, window0 = frames / dt, 0, os.clock()
                            end
                        end)
                        saver.refresh = task.spawn(function()
                            while hub.alive and saver.gui == api do
                                pcall(api.update, saver.fps)
                                task.wait(1)
                            end
                        end)
                        notify("Saver Mode ON", string.format("จอดำ + ลด CPU ทำงานแล้ว • กด %s เพื่อปิดจอดำ", saverKeyName()), 6)
                    else
                        st.lastError = "Saver GUI: " .. tostring(api):sub(1, 80)
                    end
                end
            end
            if cfg.saverHideUi then
                if not next(saver.hidden) then hideGameUi() end
            elseif next(saver.hidden) then
                restoreGameUi()
            end
            if not hub.renderOff then
                hub.renderOff = pcall(function() RunService:Set3dRenderingEnabled(false) end)
            end
            raiseOwnGui()
        else
            local wasOn = hub.coverGui ~= nil
            hub.renderOff = false
            pcall(function() RunService:Set3dRenderingEnabled(true) end)
            destroyCover()
            if wasOn then notify("Saver Mode OFF", "กลับสู่หน้าจอปกติแล้ว", 3) end
        end

        local cap = math.floor(tonumber(cfg.fpsCap) or 0)
        if cfg.blackScreen then
            local saverCap = math.clamp(math.floor(tonumber(cfg.saverFps) or 15), 5, 60)
            cap = cap > 0 and math.min(cap, saverCap) or saverCap
        end
        hub.saverCap = cap
        if type(setfpscap) == "function" then
            if cap > 0 then
                hub.fpsCapped = pcall(setfpscap, cap)
            else
                hub.fpsCapped = false
                pcall(setfpscap, 0)
            end
        end
    end

    -- Saver hotkey toggles the black screen both ways (ignored while typing in a TextBox)
    bindConn(UserInputService.InputBegan, function(input, processed)
        if processed or not hub.alive then return end
        if input.KeyCode == Enum.KeyCode[saverKeyName()] then
            setBlackScreen(not cfg.blackScreen)
        end
    end)

    local function syncGameSettings()
        local pairsToSend = {
            { "autoNext", cfg.gameAutoNext == true },
            { "autoLevel", cfg.gameAutoLevel == true },
            { "autoEquip", cfg.gameAutoEquip == true },
            { "autoLoot", cfg.gameAutoLoot == true },
            { "calm", cfg.gameCalm == true },
            { "atomicScene", not (cfg.gameNoAtomic == true) },
            { "music", not (cfg.gameMuteMusic == true) },
            { "resetFloor", math.max(0, math.floor(tonumber(cfg.gameResetFloor) or 0)) },
        }
        local sent = 0
        for _, item in ipairs(pairsToSend) do
            local r = req("setting", item[1], item[2])
            if r and r.ok then sent += 1 end
            task.wait(0.15)
        end
        st.multiStatus = "Synced " .. sent .. "/8 game settings"
        notify("Game Settings", st.multiStatus, 3)
    end

    ---------------------------------------------------------------- 3x Speed hooks & controller
    local speedCtl = {
        activeBattle = nil,
        origMaxSpeed = nil,
        bvHooks = {},
    }
    local function want3x()
        return hub.alive and (cfg.speed3x == true or (tonumber(cfg.battleSpeed) or 1) >= 3)
    end
    local function desiredSpeed()
        if cfg.speed3x == true then return 3 end
        return math.clamp(math.floor(tonumber(cfg.battleSpeed) or 1), 1, 3)
    end
    local function patchBattleView(mod)
        if type(mod) ~= "table" then return end
        local rec = { mod = mod, origBegin = mod.begin, origSetSpeed = mod.setSpeed }
        speedCtl.bvHooks[#speedCtl.bvHooks + 1] = rec
        if type(rec.origBegin) == "function" then
            mod.begin = function(self, ...)
                speedCtl.activeBattle = self
                local res = rec.origBegin(self, ...)
                if want3x() and type(self) == "table" then
                    self.speed = 3
                    if type(self.effects) == "table" then self.effects.battleSpeed = 3 end
                end
                return res
            end
        end
        if type(rec.origSetSpeed) == "function" then
            mod.setSpeed = function(self, spd, ...)
                speedCtl.activeBattle = self
                local target = want3x() and 3 or spd
                local res = rec.origSetSpeed(self, target, ...)
                if type(self) == "table" then
                    st.serverSpeed = tonumber(self.speed) or st.serverSpeed
                    if want3x() then
                        self.speed = 3
                        if type(self.effects) == "table" then self.effects.battleSpeed = 3 end
                    end
                end
                return res
            end
        end
    end
    if Shop and type(Shop.maxSpeed) == "function" then
        speedCtl.origMaxSpeed = Shop.maxSpeed
        Shop.maxSpeed = function(...)
            if want3x() then return 3 end
            return speedCtl.origMaxSpeed(...)
        end
    end
    patchBattleView(BattleViewLegacy)
    patchBattleView(BattleViewRefined)

    local function applyBattleSpeed()
        local desired = desiredSpeed()
        local b = speedCtl.activeBattle
        if type(b) == "table" then
            b.speed = desired
            if type(b.effects) == "table" then b.effects.battleSpeed = desired end
        end
        st.speedStatus = "Applying " .. tostring(desired) .. "x..."
        task.spawn(function()
            local action = (st.battleMode == "coop") and "coopSpeed" or "battleSpeed"
            local r = req(action, desired)
            if type(b) == "table" then
                b.speed = desired
                if type(b.effects) == "table" then b.effects.battleSpeed = desired end
            end
            local srv = r and r.ok and tonumber(r.speed) or nil
            if srv then
                st.serverSpeed = srv
                if srv >= desired then
                    st.speedStatus = string.format("Server: %dx | Client: %dx", srv, desired)
                else
                    st.speedStatus = string.format("Server: %dx (pass cap) | Client: %dx", srv, desired)
                end
            else
                st.speedStatus = string.format("Client Playback: %dx", desired)
            end
        end)
    end
    local function restoreSpeedHooks()
        if Shop and speedCtl.origMaxSpeed then
            pcall(function() Shop.maxSpeed = speedCtl.origMaxSpeed end)
            speedCtl.origMaxSpeed = nil
        end
        for _, rec in ipairs(speedCtl.bvHooks) do
            if rec.mod then
                if rec.origBegin then pcall(function() rec.mod.begin = rec.origBegin end) end
                if rec.origSetSpeed then pcall(function() rec.mod.setSpeed = rec.origSetSpeed end) end
            end
        end
        table.clear(speedCtl.bvHooks)
        speedCtl.activeBattle = nil
    end

    ---------------------------------------------------------------- Push listener
    if Push then
        bindConn(Push.OnClientEvent, function(event, data)
            if not hub.alive then return end
            if event == "profile" and type(data) == "table" then
                st.profile = data
            elseif event == "farmState" and type(data) == "table" then
                st.farm = data
            elseif event == "battle" and type(data) == "table" then
                st.inBattle = true
                st.battleMode = tostring(data.mode or "")
                st.runs += 1
                if cfg.keepAutoBattle then
                    task.spawn(function() req("battleAuto", true) end)
                end
                if cfg.speed3x or (cfg.battleSpeed and cfg.battleSpeed > 1) then
                    applyBattleSpeed()
                end
            elseif event == "battleResult" and type(data) == "table" then
                st.inBattle = false
                pcall(addBattleRewards, recap, data)
                if data.won == true or data.victory == true then
                    st.wins += 1
                end
            elseif event == "killLoot" and type(data) == "table" and st.profile and type(st.profile.materials) == "table" then
                if data.traitCrystal ~= nil then st.profile.materials.traitCrystal = data.traitCrystal end
                if data.enhanceOre ~= nil then st.profile.materials.enhanceOre = data.enhanceOre end
                if data.ascensionStone ~= nil then st.profile.materials.ascensionStone = data.ascensionStone end
                if data.capsuleToken ~= nil then st.profile.materials.capsuleToken = data.capsuleToken end
            elseif (event == "trade" or event == "tradeRequest" or event == "tradeDeclined") and hub.tradeCtl then
                hub.tradeCtl.onPush(event, data)
            end
        end)
    end

    -- Anti-AFK (multi-layer: disable external Idled hooks + Idled listener + 4m proactive pulse) & Auto-Rejoin on kick
    local afkOwnConn = nil
    local function disableExternalIdleHooks()
        if not player or not cfg.antiAfk then return end
        local getConns = (type(env) == "table" and (env.getconnections or env.get_signal_cons))
            or rawget(_G, "getconnections") or rawget(_G, "get_signal_cons")
        if type(getConns) ~= "function" then return end
        local okC, list = pcall(getConns, player.Idled)
        if not okC or type(list) ~= "table" then return end
        for _, c in ipairs(list) do
            if c and c ~= afkOwnConn then
                pcall(function()
                    if type(c.Disable) == "function" then
                        c:Disable()
                    elseif type(c.Disconnect) == "function" then
                        c:Disconnect()
                    end
                end)
            end
        end
    end

    local function nudgeAntiAfk()
        if not hub.alive or not cfg.antiAfk then return end
        disableExternalIdleHooks()
        local nudged = false
        if VirtualUser then
            local okV = pcall(function()
                local cam = workspace and workspace.CurrentCamera
                local cf = (cam and cam.CFrame) or CFrame.new()
                VirtualUser:CaptureController()
                VirtualUser:Button2Down(Vector2.new(0, 0), cf)
                task.wait(0.1)
                VirtualUser:Button2Up(Vector2.new(0, 0), cf)
                VirtualUser:ClickButton2(Vector2.new(0, 0))
            end)
            if okV then nudged = true end
        end
        if not nudged and VirtualInputManager then
            local okI = pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Unknown, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Unknown, false, game)
            end)
            if okI then nudged = true end
        end
        if nudged then
            st.afkNudges = (tonumber(st.afkNudges) or 0) + 1
            if st.multiStatus == "Idle" or tostring(st.multiStatus):sub(1, 8) == "Anti-AFK" then
                st.multiStatus = "Anti-AFK active (" .. tostring(st.afkNudges) .. ")"
            end
        end
    end

    if player then
        afkOwnConn = bindConn(player.Idled, function()
            if hub.alive and cfg.antiAfk then
                task.spawn(nudgeAntiAfk)
            end
        end)
        if cfg.antiAfk then
            disableExternalIdleHooks()
        end
    end

    local rejoinQueued = false
    bindConn(GuiService.ErrorMessageChanged, function(msg)
        if not hub.alive or not cfg.autoRejoinKick or rejoinQueued then return end
        if type(msg) == "string" and msg ~= "" then
            rejoinQueued = true
            st.multiStatus = "Disconnected - rejoining in 5s"
            task.delay(5, function()
                rejoinQueued = false
                if hub.alive and cfg.autoRejoinKick and player then
                    pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
                end
            end)
        end
    end)

    ---------------------------------------------------------------- farm payload builder
    local function buildFarmPayload(modeOverride)
        local m = modeOverride or cfg.farmMode
        local payload = {
            level = cfg.gameAutoLevel == true,
            equip = cfg.gameAutoEquip == true,
            loot = cfg.gameAutoLoot == true,
        }
        if m == "World Boss" or m == "worldboss" then
            payload.mode = "worldboss"
        elseif m == "Story" then
            payload.mode = "story"
            payload.index = storyMap[cfg.storyStage] or 1
            payload.replay = false
        elseif m == "Story Replay" then
            payload.mode = "story"
            payload.index = storyMap[cfg.storyStage] or 1
            payload.replay = true
        elseif m == "Raid" then
            local rid = raidMap[cfg.raidBoss]
            if not rid then return nil end
            payload.mode = "raid"
            payload.raidId = rid
            payload.diff = cfg.raidDiff
        else
            payload.mode = "infinite"
        end
        return payload
    end

    local function startPrimaryFarm()
        local payload = buildFarmPayload()
        if not payload then
            st.farmStatus = "Select a valid Raid boss"
            return false
        end
        local res = req("farmStart", payload)
        if res and res.ok then
            st.farm = res.state or { active = true, mode = payload.mode }
            st.farmStatus = "Farming " .. tostring(payload.mode)
            return true
        end
        st.farmStatus = "farmStart failed: " .. tostring(res and res.err or "?")
        return false
    end

    local function stopFarm()
        local res = req("farmStop")
        if res and res.ok then
            st.farm = { active = false }
            st.farmStatus = "Stopped"
            return true
        end
        st.farmStatus = "farmStop failed: " .. tostring(res and res.err or "?")
        return false
    end

    ---------------------------------------------------------------- profile / currency helpers
    local function curGems()
        local p = st.profile
        return tonumber(p and (p.gems or (p.currencies and p.currencies.gems))) or 0
    end
    local function curGold()
        local p = st.profile
        return tonumber(p and (p.gold or (p.currencies and p.currencies.gold))) or 0
    end
    local function curMat(k)
        local p = st.profile
        return tonumber(p and p.materials and p.materials[k]) or 0
    end

    ---------------------------------------------------------------- background workers
    local function startLoop(interval, fn, initialDelay)
        task.spawn(function()
            -- Stagger per-account & per-worker startup so clients don't hit RPCs on the exact same frame
            task.wait((tonumber(initialDelay) or 0.5) + ((userId % 7) * 0.25))
            while hub.alive do
                local ok, err = pcall(fn)
                if not ok then
                    st.lastError = tostring(err):sub(1, 90)
                end
                task.wait(interval)
            end
        end)
    end

    -- Anti-AFK 4m proactive pulse (registered here: startLoop must exist before its first call)
    startLoop(240, function()
        if cfg.antiAfk then
            nudgeAntiAfk()
        end
    end)

    -- 1. Profile bootstrap & fallback refresh
    local function refreshProfile()
        local res = req("getProfile")
        if res and res.ok and type(res.profile) == "table" then
            st.profile = res.profile
            return st.profile
        end
        return st.profile
    end
    startLoop(30, function()
        if not st.profile then
            local p = refreshProfile()
            if p and (cfg.speed3x or (tonumber(cfg.battleSpeed) or 1) > 1) then
                applyBattleSpeed()
            end
        end
    end, 0.5)

    -- 2. Main Farm & World Boss worker
    local lastWbCheck = 0
    startLoop(4, function()
        if not st.profile then return end
        local now = os.clock()
        if (cfg.worldBossPriority or not st.wbBoss or st.wbBoss == "-") and now - lastWbCheck >= 20 then
            lastWbCheck = now
            local wb = req("worldBoss")
            if wb and wb.ok then
                st.wbOpen = (wb.open == true)
                st.wbBoss = tostring((wb.open and wb.boss) or wb.nextBoss or "-")
                st.wbStatus = st.wbOpen and ("OPEN: " .. st.wbBoss) or ("Next: " .. st.wbBoss)
            end
        end

        if not cfg.autoFarm then
            return
        end

        local farmActive = st.farm and st.farm.active == true
        local curMode = st.farm and st.farm.mode or ""

        if cfg.worldBossPriority and st.wbOpen then
            if not (farmActive and curMode == "worldboss") then
                local r = req("farmStart", buildFarmPayload("worldboss"))
                if r and r.ok then
                    st.farm = r.state or { active = true, mode = "worldboss" }
                    st.farmStatus = "World Boss Priority: " .. st.wbBoss
                end
            end
            return
        end

        local want = buildFarmPayload()
        if not want then
            st.farmStatus = "No valid farm target"
            return
        end
        if not farmActive or curMode ~= want.mode then
            startPrimaryFarm()
        else
            st.farmStatus = string.format("Running %s | Wins=%d", tostring(curMode), st.wins)
        end
    end)

    -- 3. Guild & Arena worker
    startLoop(18, function()
        if not st.profile then return end
        if cfg.autoGuildCheck or cfg.autoGuildBoss then
            local g = req("guild", "view", {})
            if g and g.ok and g.guild then
                local acted = false
                if cfg.autoGuildCheck and not g.checked then
                    local rc = req("guild", "check", { version = g.guild.version })
                    if rc and rc.ok then
                        st.guildStatus = "Checked in"
                        acted = true
                    end
                end
                if cfg.autoGuildBoss and (tonumber(g.guild.hp) or 0) > 0 then
                    local used = tonumber(g.used) or 0
                    if used < 3 then
                        local rs = req("guild", "strike", { version = g.guild.version })
                        if rs and rs.ok then
                            st.guildStatus = "Struck boss (" .. tostring(used + 1) .. "/3)"
                            acted = true
                        end
                    else
                        st.guildStatus = "No hits left (3/3)"
                    end
                end
                if not acted then
                    st.guildStatus = "Guild ready"
                end
            else
                st.guildStatus = "Not in guild / unavailable"
            end
        end

        if cfg.autoArena or cfg.autoArenaClaim then
            local b = req("arenaBoard")
            if b and b.ok then
                if cfg.autoArenaClaim then
                    req("arenaClaim")
                end
                if cfg.autoArena and type(b.rows) == "table" and #b.rows > 0 then
                    local pick = b.rows[1]
                    local targetId = pick and (pick.id or pick.userId)
                    if targetId ~= nil then
                        local f = req("arenaFight", targetId)
                        if f and f.ok then
                            st.arenaStatus = "Fought arena target"
                        else
                            st.arenaStatus = "Arena wait: " .. tostring(f and f.err or "?")
                        end
                    end
                else
                    st.arenaStatus = "Board checked"
                end
            end
        end
    end)

    -- 4. Summon & Pet Hatch worker
    startLoop(4, function()
        local p = st.profile
        if not p then return end
        if cfg.autoFreePull then
            local r = req("freePull")
            if r and r.ok then
                st.summonStatus = "Claimed free pull"
            end
        end
        if cfg.autoSummon then
            local gems = curGems()
            local reserve = math.max(0, tonumber(cfg.gemReserve) or 0)
            local count = tonumber(cfg.summonCount) or 10
            if count ~= 1 and count ~= 10 and count ~= 100 then count = 10 end
            if gems > reserve then
                local r = req("summon", cfg.summonBanner, count)
                if r and r.ok then
                    st.summonStatus = string.format("Summoned x%d (%s)", count, cfg.summonBanner)
                elseif r and (r.err or r.msg) then
                    st.summonStatus = tostring(r.err or r.msg)
                end
            else
                st.summonStatus = "Gems at reserve (" .. fmtNum(gems) .. ")"
            end
        end
        if cfg.autoHatchPets then
            local tokens = curMat("capsuleToken")
            local hasRoom = true
            if Profile and type(Profile.hasRoom) == "function" then
                local okR, rm = pcall(Profile.hasRoom, p, "pets")
                if okR then hasRoom = (rm == true) end
            end
            if tokens >= 1 and hasRoom then
                local r = req("capsule")
                if r and r.ok then
                    st.summonStatus = "Hatched pet egg"
                end
            elseif tokens < 1 then
                st.summonStatus = "No pet eggs left"
            else
                st.summonStatus = "Pet storage full"
            end
        end
    end)

    -- 5. Rewards worker
    startLoop(15, function()
        local p = st.profile
        if not p then return end
        local claimed = 0
        if cfg.autoQuickLoot then
            local r = req("quickLoot")
            if r and r.ok then claimed += 1 end
        end
        if cfg.autoDailyLogin then
            local now = os.time()
            local ready = true
            if Daily and type(Daily.rewardReady) == "function" then
                local okR, v = pcall(Daily.rewardReady, { login = p.login }, now)
                if okR then ready = (v == true) end
            end
            if ready then
                local r = req("dailyClaim")
                if r and r.ok then claimed += 1 end
            end
        end
        if cfg.autoShopDaily then
            local r = req("shopClaimDaily")
            if r and r.ok then claimed += 1 end
        end
        if cfg.autoDailyTasks then
            local r = req("taskClaimAll")
            if r and r.ok then claimed += 1 end
        end
        if cfg.autoWeeklyQuests then
            local r = req("questClaim", "week", "all")
            if r and r.ok then claimed += 1 end
        end
        if cfg.autoFeats then
            local r = req("questClaim", "feat", "all")
            if r and r.ok then claimed += 1 end
        end
        if cfg.autoPassClaim then
            local r = req("passClaim", "all", 0)
            if r and r.ok then claimed += 1 end
        end
        if cfg.autoClaimMail and type(p.mail) == "table" and next(p.mail) ~= nil then
            local r = req("claimMail")
            if r and r.ok and (tonumber(r.claimed) or 0) > 0 then claimed += 1 end
        end
        if claimed > 0 then
            st.rewardsStatus = "Claimed " .. claimed .. " reward batch(es)"
        end
    end)

    -- 6. Gear Upgrade & Auto Sell / Salvage workers
    local function getPickedTiers()
        local picked = {}
        for _, rName in ipairs(cfg.sellRarities or {}) do
            local k = normalizeTier(rName)
            if k then picked[k] = true end
        end
        return picked
    end

    local function itemRawTier(kind, item)
        if type(item) ~= "table" then return nil end
        if kind == "gear" then
            return item.tier
        elseif kind == "heroes" then
            local def = Content and Content.heroById and Content.heroById[item.id]
            return def and def.rarity or nil
        elseif kind == "pets" then
            local def = Content and Content.petById and Content.petById[item.id]
            return def and def.rarity or nil
        end
        return nil
    end

    local sellNeedsRefresh = false
    local function sellByRarity(kind)
        local p = st.profile
        if not p or type(p[kind]) ~= "table" or not InventorySale or type(InventorySale.quote) ~= "function" then
            return 0, 0, "InventorySale unavailable"
        end
        local picked = getPickedTiers()
        if next(picked) == nil then
            return 0, 0, "No rarity selected"
        end
        local totalCount, totalGoldEarned = 0, 0
        for _batch = 1, 10 do
            local uids, totalGold, scanned = {}, 0, 0
            for uid, item in pairs(p[kind]) do
                scanned += 1
                if scanned % 25 == 0 then task.wait() end
                if type(item) == "table" and item.locked ~= true and item.bound ~= true and item.wornBy == nil then
                    local rawT = itemRawTier(kind, item)
                    local preTier = rawT and normalizeTier(rawT) or nil
                    if preTier and picked[preTier] then
                        local okQ, quote = pcall(InventorySale.quote, p, kind, uid)
                        restoreIdent()
                        if okQ and type(quote) == "number" and quote > 0 then
                            uids[#uids + 1] = uid
                            totalGold += quote
                            if #uids >= 100 then break end
                        end
                    end
                end
            end
            if #uids == 0 then break end
            local res = req("sellInventory", kind, uids, totalGold)
            if res and res.ok then
                for _, uid in ipairs(uids) do
                    p[kind][uid] = nil
                end
                totalCount += tonumber(res.count) or #uids
                totalGoldEarned += tonumber(res.gold) or totalGold
                if #uids < 100 then break end
                task.wait(0.25)
            else
                sellNeedsRefresh = true
                return totalCount, totalGoldEarned, tostring((res and (res.err or res.msg)) or "Sell refused")
            end
        end
        return totalCount, totalGoldEarned, nil
    end

    local function salvageGearByRarity()
        local p = st.profile
        if not p or type(p.gear) ~= "table" then
            return 0, 0, "No gear data"
        end
        local picked = getPickedTiers()
        if next(picked) == nil then
            return 0, 0, "No rarity selected"
        end
        local totalCount, totalOre = 0, 0
        for _batch = 1, 10 do
            local uids, scanned = {}, 0
            for uid, item in pairs(p.gear) do
                scanned += 1
                if scanned % 25 == 0 then task.wait() end
                if type(item) == "table" and item.locked ~= true and item.wornBy == nil then
                    local normTier = normalizeTier(item.tier)
                    if normTier and picked[normTier] then
                        uids[#uids + 1] = uid
                        if #uids >= 100 then break end
                    end
                end
            end
            if #uids == 0 then break end
            local res = req("salvage", uids)
            if res and res.ok then
                for _, uid in ipairs(uids) do
                    p.gear[uid] = nil
                end
                totalCount += tonumber(res.count) or #uids
                totalOre += tonumber(res.ore) or 0
                if #uids < 100 then break end
                task.wait(0.25)
            else
                sellNeedsRefresh = true
                return totalCount, totalOre, tostring((res and (res.err or res.msg)) or "Salvage refused")
            end
        end
        return totalCount, totalOre, nil
    end

    local sellBusy = false
    local function runSellPass(manual)
        if sellBusy then return end
        sellBusy = true
        local okPass, errPass = pcall(function()
            if not (cfg.autoSellGear or cfg.autoSalvageGear or cfg.autoSellPets or cfg.autoSellHeroes) then
                if manual then
                    st.gearStatus = "Enable Auto Sell Gear/Pets/Heroes or Auto Salvage first"
                end
                return
            end
            if manual or not st.profile or sellNeedsRefresh then
                sellNeedsRefresh = false
                refreshProfile()
            end
            local soldN, goldSum, salvN, oreSum = 0, 0, 0, 0
            local lastErr = nil
            if cfg.autoSalvageGear or (manual and cfg.autoSalvageGear) then
                local c, o, e = salvageGearByRarity()
                salvN += c; oreSum += o
                if e then lastErr = e end
            elseif cfg.autoSellGear then
                local c, g, e = sellByRarity("gear")
                soldN += c; goldSum += g
                if e then lastErr = e end
            end
            if cfg.autoSellPets then
                local c, g, e = sellByRarity("pets")
                soldN += c; goldSum += g
                if e then lastErr = e end
            end
            if cfg.autoSellHeroes then
                local c, g, e = sellByRarity("heroes")
                soldN += c; goldSum += g
                if e then lastErr = e end
            end
            if soldN > 0 or salvN > 0 then
                local parts = {}
                if soldN > 0 then parts[#parts + 1] = string.format("Sold %d (+%s gold)", soldN, fmtNum(goldSum)) end
                if salvN > 0 then parts[#parts + 1] = string.format("Salvaged %d (+%s ore)", salvN, fmtNum(oreSum)) end
                st.gearStatus = table.concat(parts, " | ")
            elseif lastErr then
                st.gearStatus = "Sell err: " .. lastErr
            elseif manual then
                st.gearStatus = "Nothing sellable for selected rarities"
            end
        end)
        if not okPass then
            st.gearStatus = "Sell err: " .. tostring(errPass)
        end
        sellBusy = false
    end

    startLoop(12, function()
        if not st.profile then return end
        if cfg.autoSellGear or cfg.autoSalvageGear or cfg.autoSellPets or cfg.autoSellHeroes then
            runSellPass(false)
        end
    end, 6)

    local gearBusy = false
    local function runGearUpgradePass(manual)
        if gearBusy then return end
        gearBusy = true
        local okPass, errPass = pcall(function()
            if manual or not st.profile then
                refreshProfile()
            end
            local p = st.profile
            if not p then return end
            local notes = {}
            if cfg.autoEquipTeam and type(p.team) == "table" then
                local okN, totalN, errMsg = 0, 0, nil
                for _, heroUid in pairs(p.team) do
                    if type(heroUid) == "string" and heroUid ~= "" then
                        totalN += 1
                        local r = req("autoEquip", heroUid)
                        if r and r.ok then
                            okN += 1
                        elseif r and (r.err or r.msg) then
                            errMsg = tostring(r.err or r.msg)
                        end
                    end
                end
                if okN > 0 then
                    notes[#notes + 1] = string.format("Equipped best gear (%d/%d)", okN, totalN)
                elseif errMsg then
                    notes[#notes + 1] = "Equip err: " .. errMsg
                elseif manual and totalN > 0 then
                    notes[#notes + 1] = "Equip no change"
                end
            end
            if cfg.autoEnhanceGear and type(p.gear) == "table" and Profile and type(Profile.gearLevel) == "function" then
                local maxLv = math.max(1, math.floor(tonumber(cfg.enhanceMaxLevel) or 20))
                local oreRes = tonumber(cfg.oreReserve) or 0
                local goldRes = tonumber(cfg.goldReserve) or 0
                if curMat("enhanceOre") > oreRes and curGold() > goldRes then
                    local teamSet = {}
                    if type(p.team) == "table" then
                        for _, heroUid in pairs(p.team) do
                            if type(heroUid) == "string" and heroUid ~= "" then
                                teamSet[heroUid] = true
                            end
                        end
                    end
                    local chosenUid, chosenItem, chosenLv, scannedG = nil, nil, nil, 0
                    for uid, gItem in pairs(p.gear) do
                        scannedG += 1
                        if scannedG % 30 == 0 then task.wait() end
                        if type(gItem) == "table" and gItem.wornBy ~= nil and teamSet[gItem.wornBy] then
                            local okL, lv = pcall(Profile.gearLevel, gItem)
                            restoreIdent()
                            local nlv = okL and tonumber(lv) or nil
                            if nlv and nlv < maxLv then
                                chosenUid, chosenItem, chosenLv = uid, gItem, nlv
                                break
                            end
                        end
                    end
                    if not chosenUid then
                        scannedG = 0
                        for uid, gItem in pairs(p.gear) do
                            scannedG += 1
                            if scannedG % 30 == 0 then task.wait() end
                            if type(gItem) == "table" and gItem.locked ~= true then
                                local okL, lv = pcall(Profile.gearLevel, gItem)
                                restoreIdent()
                                local nlv = okL and tonumber(lv) or nil
                                if nlv and nlv < maxLv then
                                    chosenUid, chosenItem, chosenLv = uid, gItem, nlv
                                    break
                                end
                            end
                        end
                    end
                    if chosenUid then
                        local r = req("enhance", chosenUid, chosenLv)
                        if r and r.ok then
                            local newLv = chosenLv + 1
                            chosenItem.enhance = newLv
                            notes[#notes + 1] = "Enhanced gear +" .. tostring(newLv)
                        else
                            notes[#notes + 1] = "Enhance err: " .. tostring((r and (r.err or r.msg)) or "failed")
                        end
                    elseif manual then
                        notes[#notes + 1] = "No gear below +" .. tostring(maxLv)
                    end
                elseif manual then
                    notes[#notes + 1] = "Enhance waiting ore/gold"
                end
            end
            if #notes > 0 then
                st.gearStatus = table.concat(notes, " | ")
            end
        end)
        if not okPass then
            st.gearStatus = "Gear err: " .. tostring(errPass)
        end
        gearBusy = false
    end

    startLoop(10, function()
        if not st.profile then return end
        if cfg.autoEquipTeam or cfg.autoEnhanceGear then
            runGearUpgradePass(false)
        end
    end, 7.5)

    hub.powerLadder = createABSPowerLadder({
        cfg = cfg,
        st = st,
        mods = extraMods,
        raidDiffs = raidDiffs,
        req = req,
        restoreIdent = restoreIdent,
        resolveStoryLabel = resolveStoryLabel,
        resolveRaidLabel = resolveRaidLabel,
        resolveRaidDiff = resolveRaidDiff,
        fmtNum = fmtNum,
        syncControls = syncControls,
        saveSoon = saveSoon,
        startPrimaryFarm = startPrimaryFarm,
    })
    local function playerName() return tostring(player and player.Name or "?") end
    local function playerDisplay() return tostring(player and player.DisplayName or "") end

    hub.hook = createNCWebhook({
        cfg = cfg,
        st = st,
        env = env,
        HttpService = HttpService,
        gameName = GAME_NAME,
        userId = userId,
        playerName = playerName,
    })
    hub.peers = createNCPeerLink({
        cfg = cfg,
        st = st,
        HttpService = HttpService,
        dir = CFG_DIR,
        userId = userId,
        playerName = playerName,
        playerDisplay = playerDisplay,
        ensureFolder = ensureFolder,
    })

    hub.tradeCtl = createABSTradeController({
        cfg = cfg,
        st = st,
        mods = extraMods,
        Players = Players,
        player = player,
        req = req,
        restoreIdent = restoreIdent,
        normalizeTier = normalizeTier,
        tierRank = tierRankOf,
        refreshProfile = refreshProfile,
        hook = hub.hook,
        peers = hub.peers,
        heroIdByLabel = heroIdByLabel,
        heroLabelById = heroLabelById,
        heroIdByName = heroIdByName,
        petIdByLabel = petIdByLabel,
        petLabelById = petLabelById,
        petIdByName = petIdByName,
    })

    startLoop(10, function()
        if hub.powerLadder then hub.powerLadder.step(false) end
    end, 4.5)
    startLoop(3, function()
        if hub.tradeCtl then hub.tradeCtl.step(false) end
    end, 9)

    -- Same-script peer heartbeat (multi-instance handshake, filesystem based)
    startLoop(15, function()
        if not hub.peers then return end
        local before = st.peerStatus
        hub.peers.beat()
        hub.peers.scan(true)
        if hub.hook and cfg.logPeers == true and st.peerStatus ~= before then
            hub.hook.event("logPeers", "info", "Peer Link", st.peerStatus)
        end
    end, 1)

    -- Session open log + error watcher
    task.delay(3, function()
        if not hub.alive or not hub.hook then return end
        hub.hook.event("logSession", "info", "Hub Started", string.format(
            "**%s**\nRole: `%s` | Main: `%s`\nTrade: `%s` | Peers trusted: `%s`",
            GAME_NAME,
            tostring(cfg.tradeMode),
            tostring(cfg.tradeMain ~= "" and cfg.tradeMain or "-"),
            cfg.tradeEnabled and "ON" or "OFF",
            tostring(cfg.tradeTrustPeers == true)
        ), {
            { name = "Account", value = string.format("@%s (%d)", playerName(), userId), inline = true },
            { name = "Job", value = tostring(game.JobId):sub(1, 12), inline = true },
        })
    end)
    do
        local lastLoggedErr = ""
        startLoop(10, function()
            if not hub.hook then return end
            local e = tostring(st.lastError or "")
            if e ~= "" and e ~= lastLoggedErr then
                lastLoggedErr = e
                hub.hook.event("logErrors", "bad", "Error", "```" .. e:sub(1, 400) .. "```")
            end
        end, 12)
    end

    ---------------------------------------------------------------- GUI window & Studio tab
    restoreIdent()
    local logo = (StudioTab and StudioTab.ResolveDevilLogo and StudioTab.ResolveDevilLogo(env))
        or (Renderer and Renderer.ResolveNullCoreLogo and Renderer.ResolveNullCoreLogo(env)) or ""
    local window = Renderer:CreateWindow({
        Title = "NC HUB",
        GameName = GAME_NAME,
        Description = "Null Core | " .. GAME_NAME .. " (v3.1)",
        Icon = logo,
        GuiName = "NullCoreR1n",
        SettingsFile = CFG_DIR .. "/window_" .. tostring(userId) .. ".json",
        SaveSettings = false,
    })
    hub.window = window

    local targetJobId = ""
    local function doRejoin()
        saveNow()
        pcall(function()
            if player then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
            end
        end)
    end
    local function doServerHop()
        task.spawn(function()
            saveNow()
            local ok, data = pcall(function()
                local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
                return HttpService:JSONDecode(game:HttpGet(url))
            end)
            if ok and type(data) == "table" and type(data.data) == "table" then
                for _, srv in ipairs(data.data) do
                    if type(srv.id) == "string" and srv.id ~= game.JobId and (tonumber(srv.playing) or 0) < (tonumber(srv.maxPlayers) or 0) then
                        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, player) end)
                        return
                    end
                end
            end
            notify("Server Hop", "No open server found", 3)
        end)
    end

    if StudioTab and type(StudioTab.Mount) == "function" then
        hub.studio = StudioTab.Mount(window, {
            gameName = GAME_NAME,
            universeId = game.GameId,
            placeId = game.PlaceId,
            discordUrl = "https://discord.gg/GDY87PYt9n",
            websiteUrl = "https://devil-hub.dev",
            aboutText = "NC HUB | Null Core | Anime Bit Summoners (Multi-Instance Ready)",
            getModeBadge = function() return tierStr end,
            getSubLine = function()
                return string.format("@%s (%d)", player and player.Name or "Player", userId)
            end,
            getStatsText = function()
                local bestFloor = st.profile and st.profile.infinite and st.profile.infinite.best or 0
                return string.format("Gems: %s | Gold: %s | Inf Best: %s | Wins: %d", fmtNum(curGems()), fmtNum(curGold()), tostring(bestFloor), st.wins)
            end,
            onRejoin = doRejoin,
            onServerHop = doServerHop,
            onCopyReport = function()
                local rep = string.format(
                    "NC HUB | %s\nPlaceId=%s JobId=%s\nUser=%s (%d) Tier=%s\nFarm=%s | WB=%s | Guild=%s\nPower=%s | Trade=%s\nArena=%s | Summon=%s | Rewards=%s\nGear=%s | LastErr=%s",
                    GAME_NAME, tostring(game.PlaceId), tostring(game.JobId),
                    player and player.Name or "?", userId, tierStr,
                    st.farmStatus, st.wbStatus, st.guildStatus,
                    st.powerStatus, st.tradeStatus,
                    st.arenaStatus, st.summonStatus, st.rewardsStatus, st.gearStatus, st.lastError
                )
                window:CopyDiagnostic(rep)
            end,
            defaultJobId = "",
            onJobIdChanged = function(v) targetJobId = tostring(v or ""):gsub("^%s+", ""):gsub("%s+$", "") end,
            onJoinJobId = function()
                if targetJobId ~= "" then
                    saveNow()
                    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, targetJobId, player) end)
                else
                    notify("Join Job ID", "Paste a Job ID first", 3)
                end
            end,
        })
    end

    ---------------------------------------------------------------- modular tab builders
    local statusLabels = {}

    local function mountFarmTab()
        local tab = window:AddTab({ Id = "ABS_Farm", Title = "Farm", Icon = "sword", Order = 10 })
        local main = tab:AddSection({ Name = "Auto Farm", Column = 1 })
        statusLabels.farm = main:AddParagraph({ Name = "Farm Status", Description = st.farmStatus })
        regControl("autoFarm", main:AddToggle({
            Name = "Auto Farm (Master)",
            Default = cfg.autoFarm,
            Callback = function(v)
                setField("autoFarm", v == true)
                if v then startPrimaryFarm() else stopFarm() end
            end,
        }))
        regControl("farmMode", main:AddDropdown({
            Name = "Farm Mode",
            Options = { "Infinite", "Story", "Story Replay", "Raid", "World Boss" },
            Default = cfg.farmMode,
            Callback = function(v) setField("farmMode", v) end,
        }))
        regControl("storyStage", main:AddDropdown({
            Name = "Story Stage",
            Options = storyOptions,
            Default = cfg.storyStage,
            Callback = function(v) setField("storyStage", v) end,
        }))
        regControl("raidBoss", main:AddDropdown({
            Name = "Raid Boss",
            Options = raidOptions,
            Default = cfg.raidBoss,
            Callback = function(v) setField("raidBoss", v) end,
        }))
        regControl("raidDiff", main:AddDropdown({
            Name = "Raid Difficulty",
            Options = raidDiffs,
            Default = cfg.raidDiff,
            Callback = function(v) setField("raidDiff", v) end,
        }))

        local battle = tab:AddSection({ Name = "Battle Control", Column = 2 })
        statusLabels.speed = battle:AddParagraph({ Name = "Speed Status", Description = st.speedStatus })
        regControl("keepAutoBattle", battle:AddToggle({
            Name = "Keep Auto Battle On",
            Default = cfg.keepAutoBattle,
            Callback = function(v)
                setField("keepAutoBattle", v == true)
                if v then task.spawn(function() req("battleAuto", true) end) end
            end,
        }))
        regControl("speed3x", battle:AddToggle({
            Name = "3x Speed (Unlock + Force)",
            Default = cfg.speed3x,
            Callback = function(v)
                local on = (v == true)
                setField("speed3x", on)
                if on then
                    setField("battleSpeed", 3)
                    if hub.controls.battleSpeed and type(hub.controls.battleSpeed.SetValue) == "function" then
                        pcall(function() hub.controls.battleSpeed:SetValue(3, true) end)
                    end
                end
                applyBattleSpeed()
            end,
        }))
        regControl("battleSpeed", battle:AddSlider({
            Name = "Battle Speed",
            Min = 1, Max = 3, Default = math.clamp(math.floor(tonumber(cfg.battleSpeed) or 1), 1, 3), Increment = 1, Rounding = 0,
            Callback = function(v)
                local spd = math.clamp(math.floor(tonumber(v) or 1), 1, 3)
                setField("battleSpeed", spd)
                if spd < 3 and cfg.speed3x then
                    setField("speed3x", false)
                    if hub.controls.speed3x and type(hub.controls.speed3x.SetValue) == "function" then
                        pcall(function() hub.controls.speed3x:SetValue(false, true) end)
                    end
                end
                applyBattleSpeed()
            end,
        }))
        battle:AddButton({ Name = "Start Selected Mode Now", Callback = function() startPrimaryFarm() end })
        battle:AddButton({
            Name = "Fight Once (Direct)",
            Callback = function()
                local payload = buildFarmPayload()
                if not payload then return end
                local r
                if payload.mode == "story" then
                    r = req("battleStart", "story", payload.index)
                elseif payload.mode == "raid" then
                    r = req("battleStart", "raid", payload.raidId, payload.diff)
                elseif payload.mode == "worldboss" then
                    r = req("battleStart", "worldboss")
                else
                    r = req("battleStart", "infinite")
                end
                st.farmStatus = (r and r.ok) and ("Started " .. payload.mode) or ("battleStart failed: " .. tostring(r and r.err or "?"))
            end,
        })
        battle:AddButton({ Name = "Stop Auto Farm", Callback = function() setField("autoFarm", false); syncControls(); stopFarm() end })
        battle:AddButton({ Name = "Retreat Current Fight", Callback = function() req("battleRetreat") end })

        local pw = tab:AddSection({ Name = "Power Progression", Column = 1 })
        statusLabels.power = pw:AddParagraph({ Name = "Power Status", Description = st.powerStatus })
        regControl("powerProgression", pw:AddToggle({
            Name = "Power Progression (Auto Move)",
            Default = cfg.powerProgression,
            Callback = function(v)
                setField("powerProgression", v == true)
                if v and hub.powerLadder then task.spawn(function() hub.powerLadder.step(true) end) end
            end,
        }))
        regControl("powerAutoScale", pw:AddToggle({
            Name = "Auto Scale by Recommended Power",
            Default = cfg.powerAutoScale,
            Callback = function(v) setField("powerAutoScale", v == true) end,
        }))
        regControl("powerRatioPct", pw:AddSlider({
            Name = "Power Ratio (%)",
            Min = 80, Max = 250, Default = math.clamp(math.floor(tonumber(cfg.powerRatioPct) or 115), 80, 250), Increment = 5, Rounding = 0,
            Callback = function(v) setField("powerRatioPct", math.clamp(math.floor(tonumber(v) or 115), 80, 250)) end,
        }))
        pw:AddButton({
            Name = "Check & Move Dungeon Now",
            Callback = function()
                if hub.powerLadder then task.spawn(function() hub.powerLadder.step(true) end) end
            end,
        })
    end

    local function mountBossTab()
        local tab = window:AddTab({ Id = "ABS_Boss", Title = "Boss & Arena", Icon = "crown", Order = 20 })
        local wb = tab:AddSection({ Name = "World Boss", Column = 1 })
        statusLabels.wb = wb:AddParagraph({ Name = "World Boss Status", Description = st.wbStatus })
        regControl("worldBossPriority", wb:AddToggle({
            Name = "World Boss Priority",
            Default = cfg.worldBossPriority,
            Callback = function(v) setField("worldBossPriority", v == true) end,
        }))
        wb:AddButton({
            Name = "Check & Join World Boss",
            Callback = function()
                local r = req("worldBoss")
                if r and r.ok then
                    st.wbOpen = (r.open == true)
                    st.wbBoss = tostring((r.open and r.boss) or r.nextBoss or "-")
                    st.wbStatus = st.wbOpen and ("OPEN: " .. st.wbBoss) or ("Next: " .. st.wbBoss)
                    if st.wbOpen then req("farmStart", buildFarmPayload("worldboss")) end
                end
            end,
        })

        local gSec = tab:AddSection({ Name = "Guild & Arena", Column = 2 })
        statusLabels.guild = gSec:AddParagraph({ Name = "Guild Status", Description = st.guildStatus })
        regControl("autoGuildCheck", gSec:AddToggle({
            Name = "Auto Guild Check-In",
            Default = cfg.autoGuildCheck,
            Callback = function(v) setField("autoGuildCheck", v == true) end,
        }))
        regControl("autoGuildBoss", gSec:AddToggle({
            Name = "Auto Guild Boss (3/day)",
            Default = cfg.autoGuildBoss,
            Callback = function(v) setField("autoGuildBoss", v == true) end,
        }))
        statusLabels.arena = gSec:AddParagraph({ Name = "Arena Status", Description = st.arenaStatus })
        regControl("autoArenaClaim", gSec:AddToggle({
            Name = "Auto Claim Arena Rewards",
            Default = cfg.autoArenaClaim,
            Callback = function(v) setField("autoArenaClaim", v == true) end,
        }))
        regControl("autoArena", gSec:AddToggle({
            Name = "Auto Fight Arena",
            Default = cfg.autoArena,
            Callback = function(v) setField("autoArena", v == true) end,
        }))
    end

    local function mountSummonTab()
        local tab = window:AddTab({ Id = "ABS_Summon", Title = "Summon & Pets", Icon = "sparkles", Order = 30 })
        local sum = tab:AddSection({ Name = "Hero Summon", Column = 1 })
        statusLabels.summon = sum:AddParagraph({ Name = "Summon Status", Description = st.summonStatus })
        regControl("autoFreePull", sum:AddToggle({
            Name = "Auto Free Pull",
            Default = cfg.autoFreePull,
            Callback = function(v) setField("autoFreePull", v == true) end,
        }))
        regControl("autoSummon", sum:AddToggle({
            Name = "Auto Gem Summon",
            Default = cfg.autoSummon,
            Callback = function(v) setField("autoSummon", v == true) end,
        }))
        regControl("summonBanner", sum:AddDropdown({
            Name = "Banner",
            Options = bannerOptions,
            Default = cfg.summonBanner,
            Callback = function(v) setField("summonBanner", v) end,
        }))
        regControl("summonCount", sum:AddDropdown({
            Name = "Pull Count",
            Options = { "1", "10", "100" },
            Default = cfg.summonCount,
            Callback = function(v) setField("summonCount", tostring(v)) end,
        }))
        regControl("gemReserve", sum:AddSlider({
            Name = "Gem Reserve",
            Min = 0, Max = 500000, Default = cfg.gemReserve, Increment = 1000, Rounding = 0,
            Callback = function(v) setField("gemReserve", math.floor(tonumber(v) or 0)) end,
        }))

        local pet = tab:AddSection({ Name = "Pets", Column = 2 })
        statusLabels.pets = pet:AddParagraph({ Name = "Pet Eggs", Description = "Checking..." })
        regControl("autoHatchPets", pet:AddToggle({
            Name = "Auto Hatch Pet Eggs",
            Default = cfg.autoHatchPets,
            Callback = function(v) setField("autoHatchPets", v == true) end,
        }))
    end

    local function mountRewardsTab()
        local tab = window:AddTab({ Id = "ABS_Rewards", Title = "Rewards", Icon = "gift", Order = 40 })
        local rw = tab:AddSection({ Name = "Auto Claim", Column = 1 })
        statusLabels.rewards = rw:AddParagraph({ Name = "Rewards Status", Description = st.rewardsStatus })
        regControl("autoQuickLoot", rw:AddToggle({ Name = "Auto Quick Loot", Default = cfg.autoQuickLoot, Callback = function(v) setField("autoQuickLoot", v == true) end }))
        regControl("autoDailyLogin", rw:AddToggle({ Name = "Auto Daily Login", Default = cfg.autoDailyLogin, Callback = function(v) setField("autoDailyLogin", v == true) end }))
        regControl("autoShopDaily", rw:AddToggle({ Name = "Auto Monthly Daily Gems", Default = cfg.autoShopDaily, Callback = function(v) setField("autoShopDaily", v == true) end }))
        regControl("autoDailyTasks", rw:AddToggle({ Name = "Auto Daily Tasks", Default = cfg.autoDailyTasks, Callback = function(v) setField("autoDailyTasks", v == true) end }))
        regControl("autoWeeklyQuests", rw:AddToggle({ Name = "Auto Weekly Quests", Default = cfg.autoWeeklyQuests, Callback = function(v) setField("autoWeeklyQuests", v == true) end }))
        regControl("autoFeats", rw:AddToggle({ Name = "Auto Feats", Default = cfg.autoFeats, Callback = function(v) setField("autoFeats", v == true) end }))
        regControl("autoPassClaim", rw:AddToggle({ Name = "Auto Season Pass", Default = cfg.autoPassClaim, Callback = function(v) setField("autoPassClaim", v == true) end }))
        regControl("autoClaimMail", rw:AddToggle({ Name = "Auto Claim Mail", Default = cfg.autoClaimMail, Callback = function(v) setField("autoClaimMail", v == true) end }))

        local cd = tab:AddSection({ Name = "Promo Codes", Column = 2 })
        regControl("promoCodes", cd:AddInput({
            Name = "Codes (comma separated)",
            Default = cfg.promoCodes,
            Placeholder = "CODE1, CODE2",
            Callback = function(v) setField("promoCodes", tostring(v or "")) end,
        }))
        cd:AddButton({
            Name = "Redeem Entered Codes",
            Callback = function()
                task.spawn(function()
                    local okCount = 0
                    for code in tostring(cfg.promoCodes or ""):gmatch("[^,;%s]+") do
                        local r = req("code", code)
                        if r and r.ok then okCount += 1 end
                        task.wait(0.35)
                    end
                    notify("Codes", "Redeemed " .. okCount .. " code(s)", 3)
                end)
            end,
        })
    end

    local function mountGearTab()
        local tab = window:AddTab({ Id = "ABS_Gear", Title = "Gear & Sell", Icon = "shield", Order = 50 })
        local gr = tab:AddSection({ Name = "Gear Upgrade", Column = 1 })
        statusLabels.gear = gr:AddParagraph({ Name = "Gear Status", Description = st.gearStatus })
        regControl("autoEquipTeam", gr:AddToggle({
            Name = "Auto Equip Team Gear",
            Default = cfg.autoEquipTeam,
            Callback = function(v)
                local on = (v == true)
                setField("autoEquipTeam", on)
                if on then task.spawn(function() runGearUpgradePass(true) end) end
            end,
        }))
        regControl("autoEnhanceGear", gr:AddToggle({
            Name = "Auto Enhance Gear",
            Default = cfg.autoEnhanceGear,
            Callback = function(v)
                local on = (v == true)
                setField("autoEnhanceGear", on)
                if on then task.spawn(function() runGearUpgradePass(true) end) end
            end,
        }))
        regControl("enhanceMaxLevel", gr:AddSlider({ Name = "Max Enhance Level", Min = 1, Max = 50, Default = cfg.enhanceMaxLevel, Increment = 1, Rounding = 0, Callback = function(v) setField("enhanceMaxLevel", math.floor(tonumber(v) or 20)) end }))
        regControl("oreReserve", gr:AddSlider({ Name = "Enhance Ore Reserve", Min = 0, Max = 50000, Default = cfg.oreReserve, Increment = 100, Rounding = 0, Callback = function(v) setField("oreReserve", math.floor(tonumber(v) or 0)) end }))
        regControl("goldReserve", gr:AddSlider({ Name = "Gold Reserve", Min = 0, Max = 1000000, Default = cfg.goldReserve, Increment = 10000, Rounding = 0, Callback = function(v) setField("goldReserve", math.floor(tonumber(v) or 0)) end }))

        local sl = tab:AddSection({ Name = "Auto Sell & Salvage", Column = 2 })
        regControl("sellRarities", sl:AddDropdown({
            Name = "Sell Rarities",
            Options = tierOptions,
            Default = cfg.sellRarities,
            Multi = true,
            Callback = function(v)
                local list = {}
                if type(v) == "table" then
                    for k, item in pairs(v) do
                        if type(k) == "number" then list[#list + 1] = tostring(item)
                        elseif item == true then list[#list + 1] = tostring(k) end
                    end
                end
                setField("sellRarities", list)
            end,
        }))
        regControl("autoSellGear", sl:AddToggle({ Name = "Auto Sell Gear", Default = cfg.autoSellGear, Callback = function(v) setField("autoSellGear", v == true) end }))
        regControl("autoSalvageGear", sl:AddToggle({ Name = "Auto Salvage Gear (Ore)", Default = cfg.autoSalvageGear, Callback = function(v) setField("autoSalvageGear", v == true) end }))
        regControl("autoSellPets", sl:AddToggle({ Name = "Auto Sell Pets", Default = cfg.autoSellPets, Callback = function(v) setField("autoSellPets", v == true) end }))
        regControl("autoSellHeroes", sl:AddToggle({ Name = "Auto Sell Heroes", Default = cfg.autoSellHeroes, Callback = function(v) setField("autoSellHeroes", v == true) end }))
        sl:AddButton({
            Name = "Sell / Salvage Selected Now",
            Callback = function()
                task.spawn(function() runSellPass(true) end)
            end,
        })
        sl:AddButton({
            Name = "Sync Native Auto-Salvage Mask",
            Callback = function()
                if not AutoSalvage or type(AutoSalvage.bit) ~= "function" then
                    notify("Auto-Salvage", "Module unavailable", 3)
                    return
                end
                local picked = getPickedTiers()
                local mask = 0
                for idx, rName in ipairs(AutoSalvage.rarities or {}) do
                    local key = normalizeTier(rName)
                    if key and picked[key] then
                        mask = bit32.bor(mask, AutoSalvage.bit("gear", idx, 1))
                    end
                end
                local res = req("autoSalvage", "gear", mask, AutoSalvage.version)
                notify("Auto-Salvage", res and res.ok and "Synced gear mask" or "Failed to sync", 3)
            end,
        })
    end

    local function mountTradeTab()
        local tab = window:AddTab({ Id = "ABS_Trade", Title = "Trade", Icon = "users", Order = 55 })
        local tr = tab:AddSection({ Name = "Auto Trade", Column = 1 })
        statusLabels.trade = tr:AddParagraph({ Name = "Trade Status", Description = st.tradeStatus })
        regControl("tradeEnabled", tr:AddToggle({
            Name = "Enable Auto Trade",
            Default = cfg.tradeEnabled,
            Callback = function(v)
                setField("tradeEnabled", v == true)
                if not v and hub.tradeCtl then task.spawn(hub.tradeCtl.cancel) end
            end,
        }))
        regControl("tradeMode", tr:AddDropdown({
            Name = "Trade Role",
            Options = { "Auto", "Send", "Receive" },
            Default = cfg.tradeMode,
            Callback = function(v) setField("tradeMode", tostring(v)) end,
        }))
        regControl("tradeMain", tr:AddInput({
            Name = "Main Username(s) (comma sep)",
            Default = cfg.tradeMain,
            Placeholder = "MainAcc1, MainAcc2",
            Callback = function(v) setField("tradeMain", tostring(v or "")) end,
        }))
        regControl("tradeAllowAll", tr:AddToggle({
            Name = "Receiver: Accept Any Player",
            Default = cfg.tradeAllowAll,
            Callback = function(v) setField("tradeAllowAll", v == true) end,
        }))
        regControl("tradeSenders", tr:AddInput({
            Name = "Receiver: Allowed Senders",
            Default = cfg.tradeSenders,
            Placeholder = "Alt1, Alt2 (empty = any)",
            Callback = function(v) setField("tradeSenders", tostring(v or "")) end,
        }))
        regControl("tradeTrustPeers", tr:AddToggle({
            Name = "Auto-Accept Clients Running This Script",
            Default = cfg.tradeTrustPeers,
            Callback = function(v) setField("tradeTrustPeers", v == true) end,
        }))
        regControl("tradePeersOnly", tr:AddToggle({
            Name = "Peers Only (reject everyone else)",
            Default = cfg.tradePeersOnly,
            Callback = function(v) setField("tradePeersOnly", v == true) end,
        }))
        statusLabels.peers = tr:AddParagraph({ Name = "Peer Link", Description = st.peerStatus })
        tr:AddButton({
            Name = "Refresh Peers",
            Callback = function()
                task.spawn(function()
                    if not hub.peers then return end
                    hub.peers.beat()
                    local names = hub.peers.listNames()
                    notify("Peer Link", (#names > 0) and table.concat(names, "\n") or "No other clients detected", 5)
                end)
            end,
        })
        regControl("tradeInterval", tr:AddSlider({
            Name = "Trade Interval (sec)",
            Min = 5, Max = 300, Default = math.clamp(math.floor(tonumber(cfg.tradeInterval) or 20), 5, 300), Increment = 5, Rounding = 0,
            Callback = function(v) setField("tradeInterval", math.clamp(math.floor(tonumber(v) or 20), 5, 300)) end,
        }))
        tr:AddButton({
            Name = "Trade Now",
            Callback = function()
                if hub.tradeCtl then task.spawn(function() hub.tradeCtl.step(true) end) end
            end,
        })

        local tf = tab:AddSection({ Name = "Trade Filters", Column = 2 })
        regControl("tradeHeroes", tf:AddToggle({ Name = "Send Heroes", Default = cfg.tradeHeroes, Callback = function(v) setField("tradeHeroes", v == true) end }))
        regControl("tradeHeroMin", tf:AddDropdown({ Name = "Min Hero Rarity", Options = tierOptions, Default = cfg.tradeHeroMin, Callback = function(v) setField("tradeHeroMin", tostring(v)) end }))
        regControl("tradeHeroPick", tf:AddDropdown({
            Name = "Pick Heroes (exact units)",
            Options = heroOptions,
            Default = cfg.tradeHeroPick,
            Multi = true,
            Callback = function(v)
                local list = {}
                if type(v) == "table" then
                    for k, item in pairs(v) do
                        if type(k) == "number" then list[#list + 1] = tostring(item)
                        elseif item == true then list[#list + 1] = tostring(k) end
                    end
                end
                setField("tradeHeroPick", list)
            end,
        }))
        regControl("tradeHeroNames", tf:AddInput({
            Name = "Extra Hero Names/IDs",
            Default = cfg.tradeHeroNames,
            Placeholder = "Secret Unit A, Secret Unit B",
            Callback = function(v) setField("tradeHeroNames", tostring(v or "")) end,
        }))
        regControl("tradeHeroPickOnly", tf:AddToggle({
            Name = "Heroes: Picked Only (ignore rarity)",
            Default = cfg.tradeHeroPickOnly,
            Callback = function(v) setField("tradeHeroPickOnly", v == true) end,
        }))
        regControl("tradeGear", tf:AddToggle({ Name = "Send Gear", Default = cfg.tradeGear, Callback = function(v) setField("tradeGear", v == true) end }))
        regControl("tradeGearMin", tf:AddDropdown({ Name = "Min Gear Rarity", Options = tierOptions, Default = cfg.tradeGearMin, Callback = function(v) setField("tradeGearMin", tostring(v)) end }))
        regControl("tradePets", tf:AddToggle({ Name = "Send Pets", Default = cfg.tradePets, Callback = function(v) setField("tradePets", v == true) end }))
        regControl("tradePetMin", tf:AddDropdown({ Name = "Min Pet Rarity", Options = tierOptions, Default = cfg.tradePetMin, Callback = function(v) setField("tradePetMin", tostring(v)) end }))
        regControl("tradePetPick", tf:AddDropdown({
            Name = "Pick Pets (exact)",
            Options = petOptions,
            Default = cfg.tradePetPick,
            Multi = true,
            Callback = function(v)
                local list = {}
                if type(v) == "table" then
                    for k, item in pairs(v) do
                        if type(k) == "number" then list[#list + 1] = tostring(item)
                        elseif item == true then list[#list + 1] = tostring(k) end
                    end
                end
                setField("tradePetPick", list)
            end,
        }))
        regControl("tradePetNames", tf:AddInput({
            Name = "Extra Pet Names/IDs",
            Default = cfg.tradePetNames,
            Placeholder = "Pet A, Pet B",
            Callback = function(v) setField("tradePetNames", tostring(v or "")) end,
        }))
        regControl("tradePetPickOnly", tf:AddToggle({
            Name = "Pets: Picked Only (ignore rarity)",
            Default = cfg.tradePetPickOnly,
            Callback = function(v) setField("tradePetPickOnly", v == true) end,
        }))
        regControl("tradeMaterials", tf:AddToggle({ Name = "Send Materials", Default = cfg.tradeMaterials, Callback = function(v) setField("tradeMaterials", v == true) end }))
        regControl("tradeMatMin", tf:AddSlider({ Name = "Min Material Stack", Min = 1, Max = 500, Default = math.clamp(math.floor(tonumber(cfg.tradeMatMin) or 1), 1, 500), Increment = 1, Rounding = 0, Callback = function(v) setField("tradeMatMin", math.max(1, math.floor(tonumber(v) or 1))) end }))
        regControl("tradeGems", tf:AddToggle({ Name = "Send Gems", Default = cfg.tradeGems, Callback = function(v) setField("tradeGems", v == true) end }))
        regControl("tradeGemsKeep", tf:AddSlider({ Name = "Keep Gems", Min = 0, Max = 500000, Default = math.max(0, math.floor(tonumber(cfg.tradeGemsKeep) or 0)), Increment = 1000, Rounding = 0, Callback = function(v) setField("tradeGemsKeep", math.max(0, math.floor(tonumber(v) or 0))) end }))
        regControl("tradeGemsMin", tf:AddSlider({ Name = "Min Gems To Send", Min = 100, Max = 1000000, Default = math.max(100, math.floor(tonumber(cfg.tradeGemsMin) or 1000)), Increment = 500, Rounding = 0, Callback = function(v) setField("tradeGemsMin", math.max(100, math.floor(tonumber(v) or 1000))) end }))
    end

    local function mountLogsTab()
        local tab = window:AddTab({ Id = "ABS_Logs", Title = "Logs", Icon = "bell", Order = 58 })
        local lg = tab:AddSection({ Name = "Discord Webhook", Column = 1 })
        statusLabels.logs = lg:AddParagraph({ Name = "Webhook Status", Description = st.logStatus })
        regControl("logEnabled", lg:AddToggle({
            Name = "Enable Discord Logging",
            Default = cfg.logEnabled,
            Callback = function(v) setField("logEnabled", v == true); st.logStatus = (v == true) and "Armed" or "OFF" end,
        }))
        regControl("logWebhook", lg:AddInput({
            Name = "Webhook URL",
            Default = cfg.logWebhook,
            Placeholder = "https://discord.com/api/webhooks/...",
            Callback = function(v) setField("logWebhook", tostring(v or ""):gsub("%s+", "")) end,
        }))
        regControl("logMention", lg:AddInput({
            Name = "Mention (optional)",
            Default = cfg.logMention,
            Placeholder = "<@123456789> or <@&roleid>",
            Callback = function(v) setField("logMention", tostring(v or "")) end,
        }))
        lg:AddButton({
            Name = "Send Test Message",
            Callback = function()
                task.spawn(function()
                    if not hub.hook then return end
                    if not hub.hook.ready() then
                        notify("Webhook", "Bad URL or executor has no request()", 4)
                        return
                    end
                    hub.hook.test()
                    notify("Webhook", "Test queued", 3)
                end)
            end,
        })

        local lf = tab:AddSection({ Name = "Log Events", Column = 2 })
        regControl("logTrade", lf:AddToggle({ Name = "Trade Events", Default = cfg.logTrade, Callback = function(v) setField("logTrade", v == true) end }))
        regControl("logTradeItems", lf:AddToggle({ Name = "Trade Item Details", Default = cfg.logTradeItems, Callback = function(v) setField("logTradeItems", v == true) end }))
        regControl("logPeers", lf:AddToggle({ Name = "Peer Link Changes", Default = cfg.logPeers, Callback = function(v) setField("logPeers", v == true) end }))
        regControl("logSession", lf:AddToggle({ Name = "Session Start / Stop", Default = cfg.logSession, Callback = function(v) setField("logSession", v == true) end }))
        regControl("logErrors", lf:AddToggle({ Name = "Errors", Default = cfg.logErrors, Callback = function(v) setField("logErrors", v == true) end }))
        lf:AddButton({
            Name = "Push Status Snapshot",
            Callback = function()
                task.spawn(function()
                    if not hub.hook then return end
                    hub.hook.send("info", "Status Snapshot", string.format(
                        "Farm: `%s`\nTrade: `%s`\nPower: `%s`\n%s",
                        tostring(st.farmStatus), tostring(st.tradeStatus), tostring(st.powerStatus), tostring(st.peerStatus)), {
                        { name = "Gems", value = fmtNum(curGems()), inline = true },
                        { name = "Gold", value = fmtNum(curGold()), inline = true },
                        { name = "Trades", value = tostring(st.tradesDone), inline = true },
                    })
                end)
            end,
        })
    end

    local function mountMultiTab()
        local tab = window:AddTab({ Id = "ABS_Multi", Title = "Multi & Config", Icon = "users", Order = 60 })
        local cf = tab:AddSection({ Name = "Multi-Instance Config", Column = 1 })
        statusLabels.multi = cf:AddParagraph({
            Name = "Account Config",
            Description = string.format("@%s (%d)\nFile: %s", player and player.Name or "?", userId, activeConfigPath()),
        })
        regControl("useSharedConfig", cf:AddToggle({
            Name = "Use Shared Config (All Clients)",
            Default = cfg.useSharedConfig,
            Callback = function(v)
                cfg.useSharedConfig = (v == true)
                if cfg.useSharedConfig then
                    local sh = readJson(SHARED_FILE)
                    if sh then mergeIntoCfg(sh); cfg.useSharedConfig = true; syncControls() end
                else
                    local uc = readJson(userFile)
                    if uc then mergeIntoCfg(uc); cfg.useSharedConfig = false; syncControls() end
                end
                saveNow()
                applyPerf()
            end,
        }))
        regControl("profileName", cf:AddInput({
            Name = "Profile Name",
            Default = cfg.profileName,
            Placeholder = "Default / Main / Alt1",
            Callback = function(v) setField("profileName", safeName(v)) end,
        }))
        cf:AddButton({ Name = "Save Profile", Callback = function() local ok = saveNow(profileFile(cfg.profileName)); notify("Config", ok and ("Saved " .. cfg.profileName) or "Save failed", 3) end })
        cf:AddButton({ Name = "Load Profile", Callback = function()
            local d = readJson(profileFile(cfg.profileName))
            if d then mergeIntoCfg(d); syncControls(); saveNow(); applyPerf(); notify("Config", "Loaded " .. cfg.profileName, 3)
            else notify("Config", "Profile not found", 3) end
        end })
        cf:AddButton({ Name = "Save As Shared Default", Callback = function() local ok = saveNow(SHARED_FILE); notify("Config", ok and "Saved shared_default.json" or "Save failed", 3) end })
        cf:AddButton({ Name = "Load Shared Default", Callback = function()
            local d = readJson(SHARED_FILE)
            if d then mergeIntoCfg(d); syncControls(); saveNow(); applyPerf(); notify("Config", "Loaded shared_default.json", 3)
            else notify("Config", "No shared_default.json yet", 3) end
        end })
        cf:AddButton({ Name = "Reset To Defaults", Callback = function()
            for k, v in pairs(DEFAULTS) do cfg[k] = cloneVal(v) end
            syncControls(); saveNow(); applyPerf(); notify("Config", "Reset all settings to OFF/default", 3)
        end })

        local pf = tab:AddSection({ Name = "Low CPU & Survival", Column = 2 })
        pf:AddButton({
            Name = "Apply Multi-Acc Low CPU Preset",
            Callback = function()
                cfg.blackScreen = true
                cfg.fpsCap = 15
                cfg.antiAfk = true
                cfg.autoRejoinKick = true
                cfg.gameCalm = true
                cfg.gameNoAtomic = true
                cfg.gameMuteMusic = true
                syncControls()
                saveNow()
                applyPerf()
                task.spawn(syncGameSettings)
            end,
        })
        regControl("blackScreen", pf:AddToggle({ Name = "Black Screen • Saver Mode (3D Off + Rewards)", Default = cfg.blackScreen, Callback = function(v) setField("blackScreen", v == true); applyPerf() end }))
        regControl("saverHideUi", pf:AddToggle({ Name = "Saver: Hide Game UI (less CPU)", Default = cfg.saverHideUi, Callback = function(v) setField("saverHideUi", v == true); applyPerf() end }))
        regControl("saverFps", pf:AddSlider({ Name = "Saver: FPS While Black Screen", Min = 5, Max = 60, Default = math.clamp(math.floor(tonumber(cfg.saverFps) or 15), 5, 60), Increment = 5, Rounding = 0, Callback = function(v) setField("saverFps", math.clamp(math.floor(tonumber(v) or 15), 5, 60)); applyPerf() end }))
        regControl("blackScreenKey", pf:AddDropdown({ Name = "Saver: Toggle Key", Options = SAVER_KEYS, Default = saverKeyName(), Callback = function(v) setField("blackScreenKey", tostring(v)); notify("Saver Key", "กด " .. saverKeyName() .. " เพื่อเปิด/ปิดจอดำ", 3) end }))
        regControl("fpsCap", pf:AddSlider({ Name = "FPS Cap (0 = Off)", Min = 0, Max = 120, Default = cfg.fpsCap, Increment = 5, Rounding = 0, Callback = function(v) setField("fpsCap", math.floor(tonumber(v) or 0)); applyPerf() end }))
        regControl("antiAfk", pf:AddToggle({ Name = "Anti-AFK", Default = cfg.antiAfk, Callback = function(v)
            setField("antiAfk", v == true)
            if v == true then
                task.spawn(nudgeAntiAfk)
            end
        end }))
        regControl("autoRejoinKick", pf:AddToggle({ Name = "Auto Rejoin on Kick", Default = cfg.autoRejoinKick, Callback = function(v) setField("autoRejoinKick", v == true) end }))
        regControl("gameAutoNext", pf:AddToggle({ Name = "Game: Auto Next Story", Default = cfg.gameAutoNext, Callback = function(v) setField("gameAutoNext", v == true) end }))
        regControl("gameAutoLevel", pf:AddToggle({ Name = "Game: Auto Level", Default = cfg.gameAutoLevel, Callback = function(v) setField("gameAutoLevel", v == true) end }))
        regControl("gameAutoEquip", pf:AddToggle({ Name = "Game: Auto Equip", Default = cfg.gameAutoEquip, Callback = function(v) setField("gameAutoEquip", v == true) end }))
        regControl("gameAutoLoot", pf:AddToggle({ Name = "Game: Auto Loot (15m)", Default = cfg.gameAutoLoot, Callback = function(v) setField("gameAutoLoot", v == true) end }))
        regControl("gameCalm", pf:AddToggle({ Name = "Game: Calm Effects", Default = cfg.gameCalm, Callback = function(v) setField("gameCalm", v == true) end }))
        regControl("gameNoAtomic", pf:AddToggle({ Name = "Game: Disable Atomic Cutscene", Default = cfg.gameNoAtomic, Callback = function(v) setField("gameNoAtomic", v == true) end }))
        regControl("gameMuteMusic", pf:AddToggle({ Name = "Game: Mute Music", Default = cfg.gameMuteMusic, Callback = function(v) setField("gameMuteMusic", v == true) end }))
        regControl("gameResetFloor", pf:AddSlider({ Name = "Game: Infinite Reset Floor", Min = 0, Max = 500, Default = cfg.gameResetFloor, Increment = 10, Rounding = 0, Callback = function(v) setField("gameResetFloor", math.floor(tonumber(v) or 0)) end }))
        pf:AddButton({ Name = "Sync Game Settings Now", Callback = function() task.spawn(syncGameSettings) end })
    end

    local function mountSettingsTab()
        local tab = window:AddTab({ Id = "Settings", Title = "Settings", Icon = "settings", Order = 900 })
        local sec = tab:AddSection({ Name = "Hub Controls", Column = 2 })
        sec:AddButton({ Name = "Rejoin Server", Callback = doRejoin })
        sec:AddButton({ Name = "Unload Hub", Callback = function() hub.Destroy() end })
    end

    mountFarmTab()
    mountBossTab()
    mountSummonTab()
    mountRewardsTab()
    mountGearTab()
    mountTradeTab()
    mountLogsTab()
    mountMultiTab()
    mountSettingsTab()

    ---------------------------------------------------------------- status ticker
    startLoop(1.5, function()
        if statusLabels.farm then pcall(function() statusLabels.farm:SetDescription(st.farmStatus) end) end
        if statusLabels.speed then pcall(function() statusLabels.speed:SetDescription(st.speedStatus) end) end
        if statusLabels.power then pcall(function() statusLabels.power:SetDescription(st.powerStatus) end) end
        if statusLabels.wb then pcall(function() statusLabels.wb:SetDescription(st.wbStatus) end) end
        if statusLabels.guild then pcall(function() statusLabels.guild:SetDescription(st.guildStatus) end) end
        if statusLabels.arena then pcall(function() statusLabels.arena:SetDescription(st.arenaStatus) end) end
        if statusLabels.summon then pcall(function() statusLabels.summon:SetDescription(st.summonStatus) end) end
        if statusLabels.pets then
            local petCount = 0
            if st.profile and type(st.profile.pets) == "table" then
                for _ in pairs(st.profile.pets) do petCount += 1 end
            end
            pcall(function() statusLabels.pets:SetDescription(string.format("Eggs: %d | Pets: %d", curMat("capsuleToken"), petCount)) end)
        end
        if statusLabels.rewards then pcall(function() statusLabels.rewards:SetDescription(st.rewardsStatus) end) end
        if statusLabels.gear then pcall(function() statusLabels.gear:SetDescription(st.gearStatus) end) end
        if statusLabels.trade then pcall(function() statusLabels.trade:SetDescription(st.tradeStatus) end) end
        if statusLabels.peers then pcall(function() statusLabels.peers:SetDescription(st.peerStatus) end) end
        if statusLabels.logs then
            pcall(function()
                statusLabels.logs:SetDescription(string.format("%s | queued/sent: %d", tostring(st.logStatus), st.logSent))
            end)
        end
        if statusLabels.multi then
            pcall(function()
                statusLabels.multi:SetDescription(string.format("@%s (%d)\nMode: %s | File: %s\n%s",
                    player and player.Name or "?", userId,
                    cfg.useSharedConfig and "SHARED" or "PER-ACCOUNT",
                    activeConfigPath(), st.multiStatus))
            end)
        end
        if hub.studio and type(hub.studio.refresh) == "function" then
            pcall(hub.studio.refresh)
        end
    end, 1.5)

    ---------------------------------------------------------------- shutdown & cleanup
    function hub.Destroy()
        if not hub.alive then return end
        hub.alive = false
        restoreSpeedHooks()
        if hub.tradeCtl and type(hub.tradeCtl.cancel) == "function" then
            pcall(hub.tradeCtl.cancel)
        end
        if hub.hook then
            pcall(function()
                hub.hook.event("logSession", "warn", "Hub Stopped", string.format("Trades this session: %d", st.tradesDone))
            end)
        end
        if hub.peers then pcall(hub.peers.clear) end
        saveNow()
        for _, c in ipairs(hub.conns) do
            pcall(function() c:Disconnect() end)
        end
        table.clear(hub.conns)
        hub.renderOff = false
        pcall(function() RunService:Set3dRenderingEnabled(true) end)
        hub.fpsCapped = false
        if type(setfpscap) == "function" then
            pcall(setfpscap, 0)
        end
        destroyCover()
        if shared._ncAbsShutdown == hub.Destroy then
            shared._ncAbsShutdown = nil
        end
        if hub.window then
            pcall(function() hub.window:Destroy() end)
        end
        if type(env) == "table" and env.NC_ABS == hub then
            env.NC_ABS = nil
        end
    end

    shared._ncAbsShutdown = hub.Destroy
    if window.Gui and window.Gui.Destroying then
        bindConn(window.Gui.Destroying, function()
            if hub.alive then hub.Destroy() end
        end)
    end

    -- Apply saved performance settings + external ABS_CONFIG startup actions + mount GUI Studio & UiPolish
    applyPerf()
    if cfg.speed3x == true or (tonumber(cfg.battleSpeed) or 1) > 1 then
        applyBattleSpeed()
    end
    if extActive and type(extMeta) == "table" then
        if extMeta.syncGameSettings then
            task.delay(2.5, function()
                if hub.alive then syncGameSettings() end
            end)
        end
        if extMeta.autoRedeemCodes and tostring(cfg.promoCodes or "") ~= "" then
            task.delay(4, function()
                if not hub.alive then return end
                for code in tostring(cfg.promoCodes):gmatch("[^,;%s]+") do
                    req("code", code)
                    task.wait(0.35)
                end
            end)
        end
        if extMeta.hideGui then
            task.delay(0.5, function()
                if hub.alive and window and type(window.SetMinimized) == "function" then
                    pcall(function() window:SetMinimized(true) end)
                end
            end)
        end
    end
    restoreIdent()
    do
        local _ncGuiStudio = Renderer.InstallGuiStudio
        if type(_ncGuiStudio) == "function" then
            pcall(_ncGuiStudio, shared, env, game, task, { n = 0 })
        end
    end
    if type(installUiPolish) == "function" then
        pcall(installUiPolish, shared, env, game, task, { n = 0 })
    end

    env.NC_ABS = hub
    notify(GAME_NAME, "Loaded v3.2 (Safe Display + No-Lag)" .. (extActive and " [ABS_CONFIG]" or ""), 4)
    return hub
end

local _absEnv = (type(getgenv) == "function" and getgenv()) or _G
local _absOk, _absErr = xpcall(runABSSystem, function(e)
    return tostring(e) .. "\n" .. debug.traceback()
end, Renderer, StudioTab, installUiPolish, _absEnv)
if not _absOk then
    warn("[NC HUB] boot failed: " .. tostring(_absErr))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "NC HUB boot error", Text = tostring(_absErr):sub(1, 180), Duration = 15 })
    end)
end

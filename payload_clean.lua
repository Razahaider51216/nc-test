-- This file was protected using Luraph Obfuscator v14.9 [https://lura.ph/]

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local localPlayer = Players.LocalPlayer
local UserInputService, CoreGui, RunService, v, tbl, tbl2, tbl3, tbl4, v2, tbl5, tbl6, tbl7, str, fn, tbl8, fn2, fn3, fn4, tbl9, fn5
local fn6, fn7, tbl10, tbl11, tbl12, fn8, fn9, tbl13

do
    if not localPlayer then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        localPlayer = Players.LocalPlayer
    end

    if getgenv and getgenv().__NCORE_HUB_UNLOAD then
        pcall(getgenv().__NCORE_HUB_UNLOAD)
    end

    UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    CoreGui = game:GetService("CoreGui")
    RunService = game:GetService("RunService")
    local TeleportService = game:GetService("TeleportService")
    local Lighting = game:GetService("Lighting")
    local v3 = loadstring
    v = v3 or load

    tbl = {
        Root = "Ncore_service",
        Configs = "Ncore_service",
        UI = "Ncore_service",
        Dumps = "Ncore_service",
        Scripts = "Ncore_service",
        Client = "Ncore_service",
        Remotes = "Ncore_service",
        Maps = "Ncore_service",
        Full = "Ncore_service",
    }

    tbl2 = {
        bg0 = Color3.fromRGB(13, 13, 13),
        bg1 = Color3.fromRGB(19, 19, 19),
        bg2 = Color3.fromRGB(33, 33, 33),
        bg3 = Color3.fromRGB(43, 43, 43),
        line = Color3.fromRGB(30, 30, 33),
        line2 = Color3.fromRGB(48, 48, 54),
        text = Color3.fromRGB(222, 222, 228),
        dim = Color3.fromRGB(150, 150, 160),
        faint = Color3.fromRGB(92, 92, 102),
        accent = Color3.fromRGB(56, 189, 248),
        accent2 = Color3.fromRGB(14, 165, 233),
        good = Color3.fromRGB(70, 210, 120),
        warn = Color3.fromRGB(251, 191, 36),
        bad = Color3.fromRGB(255, 95, 87),
    }

    tbl3 = {
        tween = function(arg, arg2, arg3, arg4, arg5)
            local ok, result = pcall(function()
                local create = TweenService.Create
                local tweenInfo = TweenInfo.new
                local n = arg2 or 0.25
                local quint = arg4 or Enum.EasingStyle.Quint
                local out = arg5 or Enum.EasingDirection.Out
                return create(TweenService, arg, tweenInfo(n, quint, out), arg3)
            end)

            if ok and result then
                result:Play()
            end

            return result
        end,
        guiParent = function()
            local ok, result = pcall(function()
                local v4 = gethui
                local hui = v4 and gethui()
                return hui
            end)

            if ok and result then
                return result
            end
            return CoreGui
        end,
        clipboard = function(arg)
            pcall(function()
                if setclipboard then
                    setclipboard(tostring(arg))
                end
            end)
        end,
        ensureFolder = function(arg)
            local v4 = tostring
            local str2 = arg or ""
            local str3 = v4(str2):gsub("\\", "/")
            local str4 = ""

            for match in str3:gmatch("[^/]+") do
                local str5 = str4 == "" and match or str4 .. "/" .. match
                str4 = str5
                local flag = false

                if type(isfolder) == "function" then
                    pcall(function()
                        local flag2 = isfolder(str4) == true
                        flag = flag2
                    end)
                end

                if not flag and type(makefolder) == "function" then
                    pcall(makefolder, str4)
                end
            end

            if type(isfolder) == "function" then
                local ok, result = pcall(isfolder, str3)
                local flag = ok and result == true
                return flag
            end

            local flag = type(makefolder) == "function"
            return flag
        end,
        write = function(arg, arg2)
            if type(writefile) == "function" then
                return pcall(writefile, arg, arg2)
            end
            return false, "nowrite"
        end,
        safeName = function(arg)
            local v4 = tostring
            local str2 = arg or "Object"
            local str3 = v4(str2):gsub("[<>:\"/\\|%?%*]", "_"):gsub("%c", "_")
            local str4 = str3

            if str3 == "" then
                str4 = "Object"
            end

            return str4
        end,
        request = function(arg, arg2)
            local v4 = nil
            local flag = false
            local v5 = syn
            local request_ = v5 and syn.request or request or http_request

            if not request_ then
                local v6 = fluxus
                request_ = v6 and fluxus.request
            end

            if not request_ then
                local v6 = http
                request_ = v6 and http.request
            end

            task.spawn(function()
                if request_ then
                    local ok, result = pcall(request_, {Url = arg, Method = "GET"})

                    if ok and type(result) == "table" then
                        local body = result.Body
                        local body2 = body or result.body
                        v4 = body2
                    end
                end

                if not v4 then
                    local ok, result = pcall(function()
                        return game:HttpGet(arg, true)
                    end)

                    if ok then
                        v4 = result
                    end
                end

                flag = true
            end)

            local now = os.clock()

            while not flag do
                local n = os.clock() - now
                local n2 = arg2 or 5
                if n >= n2 then
                    break
                end
                task.wait(0.05)
            end

            return v4
        end,
        fmtTime = function(arg)
            local n = math.floor(arg)
            return string.format("%02d:%02d:%02d", math.floor(n / 3600), math.floor(n / 60) % 60, n % 60)
        end,
        commas = function(arg)
            local v4 = tostring
            local floor = math.floor
            local num = tonumber(arg)
            local n = num or 0
            return v4(floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
        end,
        hrp = function()
            local character = localPlayer.Character
            local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
            return humanoidRootPart
        end,
        humanoid = function()
            local character = localPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            return humanoid
        end,
    }

    do
        local NC_LOGO_URLS = {
            "https://cdn.discordapp.com/icons/1568945564933030019/5536fc8ac4f292febac5bd02ba19207e.png?size=256",
        }
        local NC_LOGO_CACHE = {
            "NC_Crest_5536fc8a.png",
        }
        local NC_LOGO_FILE = "NC_Crest_5536fc8a.png"
        local NC_PNG_MAGIC = "\137PNG\r\n\26\n"
        local ncLogoFetching = false
        local ncLogoWaiters = {}
        local ncLogoCallbacks = {}

        local function isPng(bytes)
            return type(bytes) == "string" and #bytes >= 1024 and bytes:sub(1, 8) == NC_PNG_MAGIC
        end

        local function getEnv()
            return (type(getgenv) == "function" and getgenv()) or nil
        end

        local function getAssetFn()
            local genv = getEnv()
            local fn = (genv and (genv.getcustomasset or genv.getsynasset or genv.get_custom_asset))
                or getcustomasset or getsynasset or get_custom_asset
            return fn
        end

        -- what getcustomasset returns differs per executor (not always "rbxasset://..."): accept any local asset id,
        -- same rule as GUI/NCHub.luau isUsableLocalAsset; only a web URL is unusable in an ImageLabel
        local function isUsableAsset(value)
            return type(value) == "string" and value ~= "" and not value:match("^https?://")
        end

        tbl3.ncLogoSync = function()
            local genv = getEnv()
            if genv then
                local existing = genv.NullCoreCrest5536fc8a
                if isUsableAsset(existing) then
                    return existing
                end
            end

            local assetFn = getAssetFn()
            if type(assetFn) == "function" and type(isfile) == "function" then
                for _, path in ipairs(NC_LOGO_CACHE) do
                    local okExists, exists = pcall(isfile, path)
                    if okExists and exists then
                        local valid = true
                        if type(readfile) == "function" then
                            local okRead, bytes = pcall(readfile, path)
                            if okRead and not isPng(bytes) then
                                valid = false
                            end
                        end
                        if valid then
                            local okUri, uri = pcall(assetFn, path)
                            if okUri and isUsableAsset(uri) then
                                if genv then
                                    genv.NullCoreCrest5536fc8a = uri
                                end
                                return uri
                            end
                        end
                    end
                end
            end

            return nil
        end

        tbl3.ncLogo = function()
            return tbl3.ncLogoSync() or NC_LOGO_URLS[1]
        end

        local function fetchNewLogoAsync()
            if ncLogoFetching then
                return
            end
            ncLogoFetching = true

            task.spawn(function()
                local resolved = nil
                local assetFn = getAssetFn()
                if type(assetFn) == "function" and type(writefile) == "function" then
                    for _, url in ipairs(NC_LOGO_URLS) do
                        local bytes = tbl3.request(url, 8)
                        if isPng(bytes) then
                            local okWrite = pcall(writefile, NC_LOGO_FILE, bytes)
                            if okWrite then
                                local okUri, uri = pcall(assetFn, NC_LOGO_FILE)
                                if okUri and isUsableAsset(uri) then
                                    resolved = uri
                                    break
                                end
                            end
                        end
                    end
                end

                local genv = getEnv()
                if resolved and genv then
                    genv.NullCoreCrest5536fc8a = resolved
                end

                local waiters = ncLogoWaiters
                ncLogoWaiters = {}
                local callbacks = ncLogoCallbacks
                ncLogoCallbacks = {}
                ncLogoFetching = false

                if resolved then
                    for _, target in ipairs(waiters) do
                        if target and target.Parent then
                            pcall(function()
                                target.Image = resolved
                            end)
                        end
                    end
                    for _, cb in ipairs(callbacks) do
                        pcall(cb, resolved)
                    end
                end
            end)
        end

        -- run cb(asset) now if the crest is cached, otherwise once the download finishes
        tbl3.onNcLogo = function(cb)
            local cached = tbl3.ncLogoSync()
            if cached then
                pcall(cb, cached)
                return
            end
            table.insert(ncLogoCallbacks, cb)
            fetchNewLogoAsync()
        end

        tbl3.applyNcLogo = function(img)
            if typeof(img) ~= "Instance" then
                return
            end
            local cached = tbl3.ncLogoSync()
            if cached then
                pcall(function()
                    img.Image = cached
                end)
                return
            end

            table.insert(ncLogoWaiters, img)
            fetchNewLogoAsync()
        end

        task.spawn(function()
            if not tbl3.ncLogoSync() then
                fetchNewLogoAsync()
            end
        end)
    end

    tbl4 = {conns = {}, cleanup = {}}

    tbl4.add = function(arg)
        table.insert(tbl4.conns, arg)
        return arg
    end

    tbl4.onUnload = function(arg)
        table.insert(tbl4.cleanup, arg)
    end

    tbl3.ensureFolder(tbl.Root)

    pcall(function()
        if not isfolder or not isfolder("Ncore_service/Configs") or not listfiles or not readfile or not writefile then
            return
        end

        for i, v4 in ipairs(listfiles("Ncore_service/Configs")) do
            local match = tostring(v4):gsub("\\", "/"):match("([^/]+)$")
            local match2 = match and match:match("^(.*)%.json$")

            if match2 then
                local str2 = match2 == "autoload" and "Ncore_service/Config_autoload.json" or "Ncore_service/Config_" .. match2 .. ".json"

                if not isfile(str2) then
                    pcall(function()
                        writefile(str2, readfile(v4))
                    end)
                end
            end
        end
    end);

    (function()
        if not getgenv then
            return
        end
        local genv = getgenv()
        genv.__NcoreAvatarWatch = nil
        local Players2 = game:GetService("Players")
        local tbl15 = {}
        local tbl16 = {}
        local tbl17 = {}

        local function fn15(arg)
            return "rbxthumb://type=AvatarHeadShot&id=" .. arg .. "&w=150&h=150"
        end

        local function fn16(arg)
            if tbl16[arg] then
                return
            end
            tbl16[arg] = true

            task.spawn(function()
                for i = 1, 15 do
                    local ok, result, result2 = pcall(function()
                        return Players2:GetUserThumbnailAsync(arg, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                    end)

                    if ok and result2 and type(result) == "string" and result ~= "" then
                        tbl15[arg] = result
                        break
                    end
                    task.wait(1)
                end

                local v4 = tbl15[arg]
                local v5 = v4 or fn15(arg)
                tbl15[arg] = v5

                pcall(function()
                    game:GetService("ContentProvider"):PreloadAsync({tbl15[arg]})
                end)

                local v6 = ipairs
                local v7 = tbl17[arg]
                local tbl18 = v7 or {}

                for k, v8 in v6(tbl18) do
                    if v8.Parent then
                        v8.Image = ""
                        task.wait()
                        v8.Image = tbl15[arg]
                    end
                end

                tbl17[arg] = nil
            end)
        end

        genv.__NcoreThumb = function(arg, arg2)
            local num = tonumber(arg)
            local n = num or 0
            local v4 = n
            if tbl15[v4] then
                return tbl15[v4]
            end

            if arg2 then
                local v5 = tbl17[v4]
                local tbl18 = v5 or {}
                tbl17[v4] = tbl18
                table.insert(tbl17[v4], arg2)
            end

            fn16(v4)
            return fn15(v4)
        end

        genv.__NcoreAvatar = function(arg)
            local localPlayer2 = Players2.LocalPlayer
            if not localPlayer2 or typeof(arg) ~= "Instance" then
                return
            end
            arg.Image = genv.__NcoreThumb(localPlayer2.UserId, arg)
            local screenGui = arg:FindFirstAncestorOfClass("ScreenGui")

            if screenGui and not genv.__NcoreAvatarWatch then
                genv.__NcoreAvatarWatch = true

                screenGui.DescendantAdded:Connect(function(descendant)
                    if descendant:IsA("ImageLabel") and (descendant.Image == "" or descendant.Image == fn15(localPlayer2.UserId)) then
                        task.defer(function()
                            if descendant.Size.X.Offset == 52 and descendant.Size.Y.Offset == 52 then
                                descendant.Image = genv.__NcoreThumb(localPlayer2.UserId, descendant)
                            end
                        end)
                    end
                end)
            end
        end

        if Players2.LocalPlayer then
            fn16(Players2.LocalPlayer.UserId)
        end
    end)()

    local function fn15(arg)
        if type(arg) ~= "string" then
            return arg
        end
        local str2, v4 = arg:gsub("ThumbnailSize%s*%.%s*Size48x48%s*%)%s*end%s*%)%s*if%s+[%w_]+%s+and%s+[%w_]+%s+then%s+([%w_]+)%s*%.%s*Image%s*=%s*[%w_]+%s+end", "ThumbnailSize.Size48x48)end)if getgenv and getgenv().__NcoreAvatar then pcall(getgenv().__NcoreAvatar,%1) end")
        local str3, v5 = str2:gsub("Image%s*=%s*([%w_]+)%s+and%s+%1%s*%.%s*Image%s+or%s*''", "Image=(getgenv and getgenv().__NcoreThumb and getgenv().__NcoreThumb(game:GetService('Players').LocalPlayer.UserId)) or (%1 and %1.Image) or ''")
        local str4, v6 = str3:gsub("Image%s*=%s*'rbxthumb://type=AvatarHeadShot&id='%s*%.%.%s*([%w_]+)%s*%.%s*UserId%s*%.%.%s*'&w=48&h=48'", "Image=(getgenv and getgenv().__NcoreThumb and getgenv().__NcoreThumb(%1.UserId)) or ('rbxthumb://type=AvatarHeadShot&id='..%1.UserId..'&w=150&h=150')")

        if getgenv and v4 + v5 + v6 > 0 then
            getgenv().__NcoreAvatarPatched = true
        end

        local brandPatches = {
            { 'cfg.Short or"Valen"', 'cfg.Short or"Ncore"' },
            { 'cfg.Title or"VALEN HUB"', 'cfg.Title or"NC HUB"' },
            { 'Accent=Color3.fromRGB(180,78,255),Accent2=Color3.fromRGB(240,90,255),AccentDim=Color3.fromRGB(92,30,150)', 'Accent=Color3.fromRGB(56,189,248),Accent2=Color3.fromRGB(125,211,252),AccentDim=Color3.fromRGB(14,116,144)' },
            { 'Valen={Accent=Color3.fromRGB(180,78,255)}', 'Ncore={Accent=Color3.fromRGB(56,189,248)}' },
            { 'ValenUI', 'NcoreUI' },
            { 'local CFG_META="__valen"', 'local CFG_META="__ncore"' },
            { '"VALEN-"..Base64Encode', '"NCORE-"..Base64Encode' },
            { '"^VALEN%-(.+)$"', '"^NCORE%-(.+)$"' },
        }
        for _, pair in ipairs(brandPatches) do
            local pos = 1
            while true do
                local s, e = string.find(str4, pair[1], pos, true)
                if not s then
                    break
                end
                str4 = str4:sub(1, s - 1) .. pair[2] .. str4:sub(e + 1)
                pos = s + #pair[2]
            end
        end

        return str4
    end

    local function fn16(arg)
        local str2 = arg
        if type(arg) ~= "string" then
            return arg
        end

        local tbl15 = {
            {
                "TextTruncate=Enum.TextTruncate.AtEnd,Visible=not bI})local bY=M('ScrollingFrame',",
                "TextTruncate=Enum.TextTruncate.AtEnd,Visible=true})local bY=M('ScrollingFrame',",
            },
            {
                "ScrollingEnabled=false,Visible=bI,Parent=bU}",
                "ScrollingEnabled=false,Visible=false,Parent=bU}",
            },
            {
                "local function b_()if not bI then return end",
                "local function b_()if not bI then return end do local b0=bM() bX.Text=(#b0==0 and 'None') or (#b0==#bH and 'All') or (#b0==1 and tostring(b0[1])) or (tostring(b0[1])..'  +'..(#b0-1)) return end",
            },
        }

        for i, v4 in ipairs(tbl15) do
            local v5, v6 = string.find(arg, v4[1], 1, true)
            if not v5 or string.find(arg, v4[1], v6 + 1, true) then
                return arg
            end
        end

        for i, v4 in ipairs(tbl15) do
            local v5, v6 = string.find(str2, v4[1], 1, true)
            str2 = str2:sub(1, v5 - 1) .. v4[2] .. str2:sub(v6 + 1)
        end

        return str2
    end

    local tbl15 = {
        "https://raw.githubusercontent.com/f1475236-oss/UI-by-valen_vct/refs/heads/main/UI%20by%20valen_vct",
        "https://ui.f1475236.workers.dev/",
    }

    v2 = nil

    for i = 1, 4 do
        local v4 = tbl15[(i - 1) % #tbl15 + 1]

        local ok, result = pcall(function()
            return v(fn16(fn15(game:HttpGet(v4))))()
        end)

        if ok and type(result) == "table" then
            v2 = result
            break
        end
        warn("[NC HUB] UI load failed (" .. i .. "): " .. tostring(result))
        task.wait(0.6)
    end

    if not v2 then
        error("NC HUB: UI failed to load")
    end

    tbl5 = {}
    local str2 = tbl.Configs .. "/Config_autoload.json"

    tbl6 = {
        selected = "Default",
        autoLoad = true,
        clean = function(arg)
            local v4 = tostring
            local str3 = arg or "Default"
            local match = v4(str3):gsub("[^%w%-%_ ]", ""):gsub("%s+", " "):match("^%s*(.-)%s*$")
            local str4 = match

            if match == "" then
                str4 = "Default"
            end

            return str4:sub(1, 48)
        end,
    }

    tbl6.path = function(arg)
        return tbl.Configs .. "/Config_" .. tbl6.clean(arg) .. ".json"
    end

    tbl6.writeMeta = function()
        tbl3.ensureFolder(tbl.Configs)
        local write = tbl3.write
        local jsonEncode = HttpService.JSONEncode
        local tbl16 = {Selected = tbl6.selected}
        local autoLoad = tbl6.autoLoad == true
        tbl16.AutoLoad = autoLoad
        write(str2, jsonEncode(HttpService, tbl16))
    end

    tbl6.readMeta = function()
        pcall(function()
            if not isfile or not readfile or not isfile(str2) then
                return
            end
            local data = HttpService:JSONDecode(readfile(str2))

            if type(data) == "table" then
                local clean = tbl6.clean
                local selected = data.Selected
                local selected2 = selected or tbl6.selected
                tbl6.selected = clean(selected2)
                local autoLoad = data.AutoLoad ~= false
                tbl6.autoLoad = autoLoad
            end
        end)
    end

    tbl6.save = function(arg)
        local clean = tbl6.clean
        local selected = arg or tbl6.selected
        local v4 = clean(selected)
        tbl6.selected = v4
        tbl3.ensureFolder(tbl.Configs)
        local v5 = tbl3.write(tbl6.path(v4), HttpService:JSONEncode(tbl5))
        tbl6.writeMeta()
        local flag = v5 == true
        return flag
    end

    tbl6.load = function(arg)
        local clean = tbl6.clean
        local selected = arg or tbl6.selected
        local v4 = clean(selected)
        local flag = false

        pcall(function()
            if not isfile or not readfile then
                return
            end
            local v5 = tbl6.path(v4)
            local v6 = v5

            if not isfile(v5) then
                local str3 = tbl.Root .. "/config.json"
                if v4 ~= "Default" or not isfile(str3) then
                    return
                end
                v6 = str3
            end

            local data = HttpService:JSONDecode(readfile(v6))

            if type(data) == "table" then
                for k, v7 in pairs(data) do
                    tbl5[k] = v7
                end

                flag = true
            end
        end)

        if flag then
            tbl6.selected = v4
            tbl6.writeMeta()
        end

        return flag
    end

    local n = 0

    tbl6.queue = function()
        n = n + 1
        local v4 = n

        task.delay(0.6, function()
            if v4 == n then
                tbl6.save()
            end
        end)
    end

    tbl6.readMeta()

    if tbl6.autoLoad then
        tbl6.load(tbl6.selected)
    end

    tbl7 = {
        EN = {
            ready = "Ready",
            loaded = "Loaded · Right Ctrl hides the window",
            grp_main = "Main",
            grp_tools = "Tools",
            grp_hub = "Hub",
            tab_home = "Home",
            tab_player = "Player",
            tab_explorer = "Explorer",
            tab_remotes = "Remotes",
            tab_dumper = "Dumper",
            tab_settings = "Settings",
            t_config = "Config",
            t_spy = "Remote Spy",
            t_script_dump = "Script Dump",
            t_client_dump = "Client Runtime",
            t_remote_dump = "Remote Dump",
            map = "Map",
            st_session = "Uptime",
            st_fps = "Frame rate",
            sec_community = "Community",
            st_players = "Players online",
            st_ping = "Ping",
            copy_join = "Copy Join Script",
            copy_join_n = "Join script copied",
            sec_movement = "Movement",
            fly = "Fly",
            fly_d = "Move keys + Space / Shift",
            fly_speed = "Fly Speed",
            speed = "Walk Speed",
            speed_d = "16 = normal",
            jump = "Jump Power",
            jump_d = "50 = normal",
            infjump = "Infinite Jump",
            infjump_d = "Jump again in mid-air",
            sec_character = "Character",
            noclip = "Noclip",
            noclip_d = "Walk through walls and objects",
            clicktp = "Ctrl + Click TP",
            clicktp_d = "Hold Ctrl and click to teleport",
            reset = "Reset Character",
            reset_n = "Character reset",
            sec_world = "World",
            fullbright = "Fullbright",
            fullbright_d = "Daylight, no fog, no shadows",
            fov = "Field of View",
            sec_session = "Session",
            afk = "Anti AFK",
            afk_d = "Stops the idle kick",
            spawn = "Respawn",
            spawn_d = "Where you appear after dying",
            sp_default = "Spawn Point",
            sp_last = "Last Spot",
            sp_safe = "Safe Zone",
            rejoin = "Rejoin Server",
            rejoin_n = "Rejoining server...",
            hop = "Server Hop",
            hop_n = "Looking for another server...",
            hop_fail = "No other server found",
            sec_dex = "Object Explorer",
            dex_open = "Show Window",
            dex_pick = "Pick",
            refresh = "Refresh",
            refreshed = "Refreshed",
            not_open = "Not open yet",
            dex_live = "Live Tree",
            sec_selection = "Selection",
            sel_hint = "Pick something in the world or click a row in the Explorer.",
            sel_need = "Select a part or model first",
            sec_watch = "Watch Log",
            dex_title = "Explorer",
            dex_search = "Search name or class",
            chip_all = "All",
            chip_parts = "Parts",
            chip_models = "Models",
            chip_scripts = "Scripts",
            chip_remotes = "Remotes",
            chip_gui = "GUI",
            dex_none = "Nothing selected",
            b_copy = "Copy",
            dex_t_props = "Properties",
            dex_t_attrs = "Attributes",
            dex_t_src = "Source",
            dex_t_log = "Log",
            dex_no_attr = "No attributes on this object",
            dex_no_src = "Select a script to read its source",
            dex_log_empty = "Watch an object or fire a remote to see events here",
            dex_decompiling = "Decompiling...",
            dex_src_none = "Source not available on this executor",
            dex_src_info = "%s lines · %s",
            dex_src_cut = "%s more lines not shown, use Save File",
            dex_scanning = "Scanning...",
            dex_results = "%s results",
            dex_nodes = "%s nodes",
            dex_watching = "watching %d",
            dex_set_fail = "Couldn't set: %s",
            dex_confirm = "Click again",
            dex_args = "ARGS",
            dex_keys = "↑↓ move  ·  ← → fold  ·  Ctrl+C path",
            dex_banner = "Click anything to select it  ·  Right mouse turns the camera  ·  Esc to cancel",
            b_copy_path = "Copy Path",
            b_tp = "Teleport",
            b_bring = "Bring",
            b_view = "View",
            b_hl = "Highlight",
            b_anchor = "Anchor",
            b_collide = "Collision",
            b_fire = "Fire",
            b_invoke = "Invoke",
            b_watch = "Watch",
            b_clone = "Clone",
            b_delete = "Delete",
            m_copy_name = "Copy Name",
            m_copy_props = "Copy Properties",
            m_copy_children = "Copy Children",
            m_scale_up = "Scale ×2",
            m_scale_down = "Scale ÷2",
            m_rotate = "Rotate 90°",
            m_color = "Random Color",
            m_expand = "Expand Children",
            m_collapse = "Collapse All",
            m_to_workspace = "Move to Workspace",
            r_done = "Done",
            r_err = "Error",
            r_copied = "Copied",
            r_deleted = "Deleted",
            r_cloned = "Cloned",
            r_tp = "Teleported",
            r_view = "Camera on object",
            r_unview = "Camera back",
            r_hl = "Highlighted",
            r_unhl = "Highlight removed",
            r_fired = "Fired",
            r_invoked = "Invoked",
            r_watch = "Watching",
            r_unwatch = "Stopped watching",
            r_moved = "Moved",
            r_anchored = "Anchored",
            r_unanchored = "Unanchored",
            r_col_on = "Collision on",
            r_col_off = "Collision off",
            r_scaled = "Scaled",
            r_rotated = "Rotated",
            r_colored = "Recolored",
            sec_spy = "Remote Spy",
            spy_captured = "Captured",
            spy_unavail = "Unavailable · this executor can't hook remotes",
            spy_toggle = "Record",
            st_rec = "REC · %d",
            sec_scope = "Recording Scope",
            sec_types = "Types",
            sec_areas = "Areas",
            c_Event = "RemoteEvent",
            c_Unreliable = "UnreliableRemoteEvent",
            c_Function = "RemoteFunction",
            c_Incoming = "OnClientEvent",
            c_BindEvent = "BindableEvent",
            c_BindFunction = "BindableFunction",
            Workspace = "Workspace",
            Players = "Players",
            ReplicatedStorage = "ReplicatedStorage",
            ReplicatedFirst = "ReplicatedFirst",
            StarterGui = "StarterGui",
            StarterPlayer = "StarterPlayer",
            Lighting = "Lighting",
            SoundService = "SoundService",
            Chat = "Chat",
            Other = "Other",
            all_on = "Enable All",
            all_off = "Disable All",
            sec_filter = "Filters",
            ign = "Ignore",
            ph_names = "Name1, Name2",
            only = "Only",
            maxlogs = "Log Limit",
            remote_name = "File Name",
            save_file = "Save File",
            spy_copy = "Copy as Script",
            clear = "Clear",
            no_data = "No data yet",
            saved_to = "Saved: %s",
            save_fail = "Save failed: %s",
            sec_dump_set = "Dump Settings",
            dump_mode = "Mode",
            dump_mode_d = "Choose the output format",
            mode_source = "Source Only",
            mode_full = "Full Save",
            mode_decomp = "Decompile Scripts",
            sec_files = "File names",
            main_name = "Main File",
            script_name = "Script File",
            client_name = "Client File",
            sec_roots = "Dump Roots",
            dump_sel = "Dump Selected",
            no_root = "No dump root selected",
            dumping = "Dumping...",
            dump_ok = "Dump complete",
            dump_fail = "Failed: %s",
            no_ssi = "Full-game save is not supported here",
            err_folder = "Can't create folder %s",
            err_nowrite = "This executor has no writefile",
            err_files = "Some files could not be written",
            dump_all = "Dump Whole Game",
            dumping_all = "Dumping everything...",
            dump_all_ok = "Full dump complete",
            map_fmt = "Format",
            dump_map = "Dump Map",
            map_dumping = "Dumping map...",
            map_saved = "Place saved: %s",
            map_none = "No map file was created: %s",
            map_txt_ok = "Dump complete: %s",
            map_txt_nf = "File was written but not found",
            sec_scripts = "Scripts",
            script_status = "Script Dump Status",
            LocalScript = "LocalScript",
            ModuleScript = "ModuleScript",
            dump_scripts = "Dump Scripts",
            dump_client = "Dump Client Runtime",
            st_script = "Found %d · Readable %d · Unavailable %d",
            st_client = "Client %d · Readable %d · Unavailable %d",
            st_failed = "Failed: %s",
            remote_dump_status = "Remote Dump Status",
            RemoteEvent = "RemoteEvent",
            RemoteFunction = "RemoteFunction",
            dump_remotes = "Dump Remotes",
            st_remotes = "Remotes %d · %s",
            found_remotes = "Found %d remotes",
            lang = "Language",
            lang_n = "Language: English",
            sec_interface = "Interface",
            ui_scale = "UI Scale",
            layout = "Tab Menu",
            lay_side = "Side",
            lay_top = "Top",
            kb_list = "Keybind List",
            panic = "Hide Key",
            sec_config = "Config System",
            cfg_saved = "Config",
            cfg_name = "Name",
            cfg_auto = "Auto Load",
            cfg_save = "Save Config",
            cfg_load = "Load Config",
            cfg_refresh = "Refresh List",
            cfg_delete = "Delete Config",
            cfg_saved_n = "Saved %s",
            cfg_save_fail = "Couldn't save the config",
            cfg_loaded_n = "Loaded %s",
            cfg_notfound = "Config %s not found",
            cfg_list_n = "List updated",
            cfg_nodel = "The Default config can't be deleted",
            cfg_deleted = "Deleted %s",
            cfg_del_fail = "Couldn't delete the config",
            cfg_del_q = "Delete \"%s\"? This can't be undone.",
            cancel = "Cancel",
            sec_status = "Status",
            spy_rate = "Per second",
            spy_out = "Outgoing",
            spy_in = "Incoming",
            spy_traffic = "Traffic",
            spy_store = "Storage",
            sec_feed = "Live Feed",
            dex_more = "More",
            dex_children = "%d children",
            tab_search = "Script Search",
            st_game = "Game",
            st_exec = "Executor",
            help = "How to use",
            got_it = "Got it",
            sec_about = "About",
            copy_dc = "Copy Discord Invite",
            sec_index = "Index",
            ix_scripts = "Scripts indexed",
            ix_lines = "Lines",
            ix_progress = "Progress",
            ix_modules = "Include ModuleScripts",
            ix_cache = "Save index for this map",
            ix_build = "Build Index",
            ix_clear = "Clear Index",
            ix_done = "Indexed %d scripts · %d failed",
            ix_busy = "Already indexing",
            ix_nodec = "This executor has no decompile",
            ix_started = "Indexing scripts...",
            sec_options = "Options",
            ix_case = "Match case",
            ix_word = "Whole word",
            sec_find = "Find",
            ix_query = "Search for",
            ix_matches = "Matches",
            ix_results = "Results",
            ix_none = "No results",
            ix_line = "line %d",
            ix_preview = "Preview",
            ix_preview_c = "Search, then pick a result to see the code around it.",
            ix_empty_q = "Type something to search",
            ix_need = "Build the index first (left card)",
            ix_nohit = "Nothing found for \"%s\"",
            ix_search = "Search",
            ix_open = "Open in Explorer",
            ix_copy = "Copy Line",
            ix_pick = "Pick a result first",
            ix_gone = "That script no longer exists",
            sec_quick = "Quick Actions",
            q_explorer = "Open Explorer",
            q_spy = "Record Remotes",
            q_map = "Dump Map (.rbxl)",
            sec_exec = "Executor Support",
            ex_ok = "Supported",
            ex_no = "Missing",
            ex_sum = "%d of %d features available",
            sec_hidden = "Hidden Instances",
            nil_total = "Nil instances",
            nil_scripts = "Scripts",
            nil_remotes = "Remotes",
            nil_scan = "Scan",
            nil_save = "Save List",
            nil_na = "This executor has no getnilinstances",
            nil_done = "Found %d hidden instances",
            sec_extra = "Extra Dumps",
            dump_gui = "Dump GUI",
            dump_nil = "Dump Nil Instances",
            dump_progress = "Progress",
            con_title = "Console",
            con_recv = "%d received",
            con_empty = "Turn on SPY and play. Remotes show up here.",
            con_from = "from",
            r_replayed = "Replayed",
            r_blocked = "Ignored from now on",
            no_caller = "No calling script captured",
            h_dex_t = "Object Explorer",
            h_dex_c = "Show Window opens the Explorer. Pick lets you click anything in the world to jump to it.\n\nIn the window: click a row to select it, click the arrow (or double-click) to open it, right-click for every action. Properties update live; click a value, type, press Enter to change it.\n\nLive Tree refreshes the list every 1.5s. Turn it off in huge games if it feels heavy.",
            h_watch_t = "Watch Log",
            h_watch_c = "Select an object in the Explorer and press Watch (under More if it is not on the bar). Every property change on it shows up here with the new value.\n\nFire and Invoke results from the Explorer land here too. Press Watch again to stop.",
            h_spy_t = "Remote Spy",
            h_spy_c = "Turn on Record, then play normally. Every remote the game sends is counted here in real time.\n\nCaptured = total recorded. Per second = current traffic. Storage = calls kept for Save / Copy (limit is in Filters).\n\nRecording runs off the game thread, so busy games do not freeze. Use Recording Scope to choose which kinds and which parts of the game to record.",
            h_feed_t = "Live Feed",
            h_feed_c = "Shows the newest calls as they happen: time, method, remote name and arguments. Green = from the server, yellow = Bindable.\n\nSave File writes every stored call as a ready-to-run script into Ncore_service. Copy as Script puts the same thing on your clipboard.",
            h_filter_t = "Filters",
            h_filter_c = "Ignore: remote names to skip, comma separated (good for spammy ones like movement).\nOnly: record just these names. Leave empty for everything.\nFile Name: the name Save File uses.\nLog Limit: how many calls to keep. Counting continues past it.",
            h_dumpset_t = "Dump Settings",
            h_dumpset_c = "Mode\n• Source Only: rebuilds the selected roots as a Lua script, without script code.\n• Decompile Scripts: the same, plus decompiled script sources.\n• Full Save: uses the executor saveinstance (biggest, slowest).\n\nEach kind of dump uses its own file name. Everything goes into the Ncore_service folder (one folder, no subfolders). .rbxl files go to the executor workspace root.",
            h_roots_t = "Dump Roots",
            h_roots_c = "Turn on the parts of the game to include. Dump Selected, Dump Scripts and Dump Remotes all use these switches.\n\nDump Whole Game ignores them and saves everything with saveinstance, giving an .rbxl you can open in Studio.",
            h_index_t = "Index",
            h_index_c = "Searching needs an index first. Build Index decompiles every script your client can see, one per frame so the game keeps running. Big games can take a minute or two.\n\nSave index for this map keeps it in a file, so next time it loads instantly. Server scripts cannot be indexed: their code never reaches your client.",
            h_search_t = "Find",
            h_search_c = "Type a word (a remote name, \"Damage\", an attribute) and press Search. Results show the script, line number and the line itself.\n\nPick a result to preview the lines around it. Open in Explorer jumps straight to that line in the Source tab.\n\nMatch case and Whole word (in Options) narrow the results.",
            h_config_t = "Config System",
            h_config_c = "Saves every hub setting under a name.\n\nType a name and press Save. Pick a config and press Load to switch. Auto Load loads the selected config each time the hub starts. Default cannot be deleted.",
        },
        TH = {
            ready = "พร้อมใช้งาน",
            loaded = "โหลดเสร็จ · กด Ctrl ขวาเพื่อซ่อนหน้าต่าง",
            grp_main = "หลัก",
            grp_tools = "เครื่องมือ",
            grp_hub = "ฮับ",
            tab_home = "หน้าแรก",
            tab_player = "ผู้เล่น",
            tab_explorer = "เอ็กซ์พลอเรอร์",
            tab_remotes = "รีโมท",
            tab_dumper = "ดัมพ์",
            tab_settings = "ตั้งค่า",
            t_config = "คอนฟิก",
            t_spy = "สอดแนมรีโมท",
            t_script_dump = "ดัมพ์สคริปต์",
            t_client_dump = "สคริปต์ฝั่งผู้เล่น",
            t_remote_dump = "ดัมพ์รีโมท",
            map = "แผนที่",
            st_session = "เวลาใช้งาน",
            st_fps = "เฟรมเรต",
            sec_community = "คอมมูนิตี้",
            st_players = "ผู้เล่นในเซิร์ฟ",
            st_ping = "ปิง",
            copy_join = "คัดลอกสคริปต์เข้าเซิร์ฟนี้",
            copy_join_n = "คัดลอกสคริปต์เข้าเซิร์ฟแล้ว",
            sec_movement = "การเคลื่อนที่",
            fly = "บิน",
            fly_d = "ปุ่มเดิน + เว้นวรรค / ชิฟต์",
            fly_speed = "ความเร็วบิน",
            speed = "ความเร็วเดิน",
            speed_d = "16 = ปกติ",
            jump = "แรงกระโดด",
            jump_d = "50 = ปกติ",
            infjump = "กระโดดไม่จำกัด",
            infjump_d = "กระโดดซ้ำกลางอากาศได้",
            sec_character = "ตัวละคร",
            noclip = "ทะลุกำแพง",
            noclip_d = "เดินทะลุกำแพงและวัตถุ",
            clicktp = "Ctrl + คลิกวาร์ป",
            clicktp_d = "กด Ctrl ค้างแล้วคลิกเพื่อวาร์ป",
            reset = "รีเซ็ตตัวละคร",
            reset_n = "รีเซ็ตตัวละครแล้ว",
            sec_world = "โลก",
            fullbright = "สว่างเต็มที่",
            fullbright_d = "กลางวัน ไม่มีหมอก ไม่มีเงา",
            fov = "มุมมองกล้อง",
            sec_session = "เซสชัน",
            afk = "กันหลุด AFK",
            afk_d = "ป้องกันการถูกเตะเมื่อไม่ได้ขยับ",
            spawn = "จุดเกิด",
            spawn_d = "ตำแหน่งหลังตาย",
            sp_default = "จุดเกิดปกติ",
            sp_last = "จุดล่าสุด",
            sp_safe = "โซนปลอดภัย",
            rejoin = "เข้าเซิร์ฟเวอร์ใหม่",
            rejoin_n = "กำลังเข้าเซิร์ฟเวอร์ใหม่...",
            hop = "ย้ายเซิร์ฟเวอร์",
            hop_n = "กำลังหาเซิร์ฟเวอร์อื่น...",
            hop_fail = "ไม่พบเซิร์ฟเวอร์อื่น",
            sec_dex = "ตัวสำรวจวัตถุ",
            dex_open = "แสดงหน้าต่าง",
            dex_pick = "เลือกในเกม",
            refresh = "รีเฟรช",
            refreshed = "รีเฟรชแล้ว",
            not_open = "ยังไม่ได้เปิด",
            dex_live = "อัปเดตสด",
            sec_selection = "สิ่งที่เลือก",
            sel_hint = "เลือกวัตถุในเกม หรือคลิกแถวในเอ็กซ์พลอเรอร์",
            sel_need = "เลือกพาร์ทหรือโมเดลก่อน",
            sec_watch = "บันทึกการเฝ้าดู",
            dex_title = "เอ็กซ์พลอเรอร์",
            dex_search = "ค้นหาชื่อหรือคลาส",
            chip_all = "ทั้งหมด",
            chip_parts = "พาร์ท",
            chip_models = "โมเดล",
            chip_scripts = "สคริปต์",
            chip_remotes = "รีโมท",
            chip_gui = "GUI",
            dex_none = "ยังไม่ได้เลือก",
            b_copy = "คัดลอก",
            dex_t_props = "คุณสมบัติ",
            dex_t_attrs = "แอตทริบิวต์",
            dex_t_src = "ซอร์ส",
            dex_t_log = "บันทึก",
            dex_no_attr = "วัตถุนี้ไม่มีแอตทริบิวต์",
            dex_no_src = "เลือกสคริปต์เพื่ออ่านซอร์ส",
            dex_log_empty = "เฝ้าดูวัตถุหรือยิงรีโมทเพื่อดูเหตุการณ์ที่นี่",
            dex_decompiling = "กำลังถอดรหัส...",
            dex_src_none = "ตัวรันนี้อ่านซอร์สไม่ได้",
            dex_src_info = "%s บรรทัด · %s",
            dex_src_cut = "ยังมีอีก %s บรรทัด ใช้บันทึกไฟล์เพื่อดูทั้งหมด",
            dex_scanning = "กำลังค้นหา...",
            dex_results = "%s รายการ",
            dex_nodes = "%s รายการ",
            dex_watching = "กำลังเฝ้าดู %d",
            dex_set_fail = "ตั้งค่าไม่ได้: %s",
            dex_confirm = "กดอีกครั้ง",
            dex_args = "อาร์กิวเมนต์",
            dex_keys = "↑↓ เลื่อน  ·  ← → ย่อ/ขยาย  ·  Ctrl+C พาธ",
            dex_banner = "คลิกวัตถุเพื่อเลือก  ·  คลิกขวาค้างหมุนกล้อง  ·  Esc ยกเลิก",
            b_copy_path = "คัดลอกพาธ",
            b_tp = "วาร์ป",
            b_bring = "ดึงมาหา",
            b_view = "ดูวัตถุ",
            b_hl = "ไฮไลต์",
            b_anchor = "ตรึง",
            b_collide = "การชน",
            b_fire = "ยิง",
            b_invoke = "เรียก",
            b_watch = "เฝ้าดู",
            b_clone = "โคลน",
            b_delete = "ลบ",
            m_copy_name = "คัดลอกชื่อ",
            m_copy_props = "คัดลอกคุณสมบัติ",
            m_copy_children = "คัดลอกรายการลูก",
            m_scale_up = "ขยาย ×2",
            m_scale_down = "ย่อ ÷2",
            m_rotate = "หมุน 90°",
            m_color = "สุ่มสี",
            m_expand = "กางลูกทั้งหมด",
            m_collapse = "ยุบทั้งหมด",
            m_to_workspace = "ย้ายไปเวิร์กสเปซ",
            r_done = "เสร็จแล้ว",
            r_err = "ผิดพลาด",
            r_copied = "คัดลอกแล้ว",
            r_deleted = "ลบแล้ว",
            r_cloned = "โคลนแล้ว",
            r_tp = "วาร์ปแล้ว",
            r_view = "กล้องจับที่วัตถุ",
            r_unview = "กล้องกลับมาที่ตัวละคร",
            r_hl = "ไฮไลต์แล้ว",
            r_unhl = "ลบไฮไลต์แล้ว",
            r_fired = "ยิงแล้ว",
            r_invoked = "เรียกแล้ว",
            r_watch = "กำลังเฝ้าดู",
            r_unwatch = "เลิกเฝ้าดู",
            r_moved = "ย้ายแล้ว",
            r_anchored = "ตรึงแล้ว",
            r_unanchored = "ปลดตรึงแล้ว",
            r_col_on = "เปิดการชน",
            r_col_off = "ปิดการชน",
            r_scaled = "ปรับขนาดแล้ว",
            r_rotated = "หมุนแล้ว",
            r_colored = "เปลี่ยนสีแล้ว",
            sec_spy = "สอดแนมรีโมท",
            spy_captured = "บันทึกแล้ว",
            spy_unavail = "ใช้ไม่ได้ · ตัวรันนี้ดักรีโมทไม่ได้",
            spy_toggle = "อัดรีโมท",
            st_rec = "กำลังบันทึก · %d",
            sec_scope = "ขอบเขตการบันทึก",
            sec_types = "ประเภท",
            sec_areas = "พื้นที่",
            c_Event = "RemoteEvent",
            c_Unreliable = "UnreliableRemoteEvent",
            c_Function = "RemoteFunction",
            c_Incoming = "OnClientEvent",
            c_BindEvent = "BindableEvent",
            c_BindFunction = "BindableFunction",
            Workspace = "Workspace",
            Players = "Players",
            ReplicatedStorage = "ReplicatedStorage",
            ReplicatedFirst = "ReplicatedFirst",
            StarterGui = "StarterGui",
            StarterPlayer = "StarterPlayer",
            Lighting = "Lighting",
            SoundService = "SoundService",
            Chat = "Chat",
            Other = "อื่น ๆ",
            all_on = "เปิดทั้งหมด",
            all_off = "ปิดทั้งหมด",
            sec_filter = "ตัวกรอง",
            ign = "ข้ามชื่อ",
            ph_names = "ชื่อ1, ชื่อ2",
            only = "เฉพาะชื่อ",
            maxlogs = "จำกัดบันทึก",
            remote_name = "ชื่อไฟล์",
            save_file = "บันทึกไฟล์",
            spy_copy = "คัดลอกเป็นสคริปต์",
            clear = "ล้าง",
            no_data = "ยังไม่มีข้อมูล",
            saved_to = "บันทึกแล้ว: %s",
            save_fail = "บันทึกไม่สำเร็จ: %s",
            sec_dump_set = "ตั้งค่าการดัมพ์",
            dump_mode = "โหมด",
            dump_mode_d = "เลือกรูปแบบที่ต้องการ",
            mode_source = "เฉพาะโครงสร้าง",
            mode_full = "เซฟทั้งหมด",
            mode_decomp = "ถอดรหัสสคริปต์",
            sec_files = "ตั้งชื่อไฟล์",
            main_name = "ไฟล์หลัก",
            script_name = "ไฟล์สคริปต์",
            client_name = "ไฟล์ไคลเอนต์",
            sec_roots = "ส่วนที่จะดัมพ์",
            dump_sel = "ดัมพ์ที่เลือก",
            no_root = "ยังไม่ได้เลือกส่วนที่จะดัมพ์",
            dumping = "กำลังดัมพ์...",
            dump_ok = "ดัมพ์สำเร็จ",
            dump_fail = "ไม่สำเร็จ: %s",
            no_ssi = "ตัวรันนี้ไม่รองรับการบันทึกทั้งเกม",
            err_folder = "สร้างโฟลเดอร์ %s ไม่ได้",
            err_nowrite = "ตัวรันนี้ไม่มีคำสั่งเขียนไฟล์",
            err_files = "เขียนไฟล์ไม่ครบ",
            dump_all = "ดัมพ์ทั้งเกม",
            dumping_all = "กำลังดัมพ์ทั้งหมด...",
            dump_all_ok = "ดัมพ์ทั้งหมดสำเร็จ",
            map_fmt = "รูปแบบ",
            dump_map = "ดัมพ์แผนที่",
            map_dumping = "กำลังดัมพ์แผนที่...",
            map_saved = "บันทึกเพลสแล้ว: %s",
            map_none = "ไม่มีไฟล์แผนที่ถูกสร้าง: %s",
            map_txt_ok = "ดัมพ์เสร็จ: %s",
            map_txt_nf = "เขียนไฟล์แล้วแต่หาไฟล์ไม่เจอ",
            sec_scripts = "สคริปต์",
            script_status = "สถานะดัมพ์สคริปต์",
            LocalScript = "LocalScript",
            ModuleScript = "ModuleScript",
            dump_scripts = "เริ่มดัมพ์สคริปต์",
            dump_client = "ดัมพ์สคริปต์ฝั่งผู้เล่น",
            st_script = "พบ %d · อ่านได้ %d · อ่านไม่ได้ %d",
            st_client = "ฝั่งผู้เล่น %d · อ่านได้ %d · อ่านไม่ได้ %d",
            st_failed = "ล้มเหลว: %s",
            remote_dump_status = "สถานะดัมพ์รีโมท",
            RemoteEvent = "RemoteEvent",
            RemoteFunction = "RemoteFunction",
            dump_remotes = "เริ่มดัมพ์รีโมท",
            st_remotes = "รีโมท %d · %s",
            found_remotes = "พบรีโมท %d รายการ",
            lang = "ภาษา",
            lang_n = "ภาษา: ไทย",
            sec_interface = "หน้าจอ",
            ui_scale = "ขนาดหน้าจอ",
            layout = "เมนูแท็บ",
            lay_side = "ด้านข้าง",
            lay_top = "ด้านบน",
            kb_list = "รายการปุ่มลัด",
            panic = "ปุ่มซ่อน",
            sec_config = "ระบบคอนฟิก",
            cfg_saved = "คอนฟิก",
            cfg_name = "ชื่อ",
            cfg_auto = "โหลดอัตโนมัติ",
            cfg_save = "บันทึกคอนฟิก",
            cfg_load = "โหลดคอนฟิก",
            cfg_refresh = "รีเฟรชรายการ",
            cfg_delete = "ลบคอนฟิก",
            cfg_saved_n = "บันทึก %s แล้ว",
            cfg_save_fail = "บันทึกคอนฟิกไม่ได้",
            cfg_loaded_n = "โหลด %s แล้ว",
            cfg_notfound = "ไม่พบคอนฟิก %s",
            cfg_list_n = "อัปเดตรายการแล้ว",
            cfg_nodel = "ลบคอนฟิกเริ่มต้นไม่ได้",
            cfg_deleted = "ลบ %s แล้ว",
            cfg_del_fail = "ลบคอนฟิกไม่สำเร็จ",
            cfg_del_q = "ลบ \"%s\" ใช่ไหม? ย้อนกลับไม่ได้",
            cancel = "ยกเลิก",
            sec_status = "สถานะ",
            spy_rate = "ต่อวินาที",
            spy_out = "ขาออก",
            spy_in = "ขาเข้า",
            spy_traffic = "ปริมาณ",
            spy_store = "พื้นที่เก็บ",
            sec_feed = "ฟีดสด",
            dex_more = "เพิ่มเติม",
            dex_children = "ลูก %d",
            tab_search = "ค้นหาสคริปต์",
            st_game = "เกม",
            st_exec = "ตัวรัน",
            help = "วิธีใช้",
            got_it = "เข้าใจแล้ว",
            sec_about = "เกี่ยวกับ",
            copy_dc = "คัดลอกลิงก์ดิสคอร์ด",
            sec_index = "ดัชนี",
            ix_scripts = "สคริปต์ที่ถอดแล้ว",
            ix_lines = "บรรทัดทั้งหมด",
            ix_progress = "ความคืบหน้า",
            ix_modules = "รวม ModuleScript",
            ix_cache = "บันทึกดัชนีของแมพนี้",
            ix_build = "สร้างดัชนี",
            ix_clear = "ล้างดัชนี",
            ix_done = "ถอดแล้ว %d สคริปต์ · ไม่สำเร็จ %d",
            ix_busy = "กำลังสร้างดัชนีอยู่",
            ix_nodec = "ตัวรันนี้ไม่มี decompile",
            ix_started = "กำลังถอดรหัสสคริปต์...",
            sec_options = "ตัวเลือก",
            ix_case = "ตรงตัวพิมพ์",
            ix_word = "ทั้งคำ",
            sec_find = "ค้นหาโค้ด",
            ix_query = "คำค้น",
            ix_matches = "ผลที่เจอ",
            ix_results = "ผลลัพธ์",
            ix_none = "ไม่มีผล",
            ix_line = "บรรทัด %d",
            ix_preview = "ตัวอย่าง",
            ix_preview_c = "ค้นหา แล้วเลือกผลเพื่อดูโค้ดรอบ ๆ",
            ix_empty_q = "พิมพ์คำที่จะค้นก่อน",
            ix_need = "สร้างดัชนีก่อน (การ์ดซ้าย)",
            ix_nohit = "ไม่เจอ \"%s\"",
            ix_search = "ค้นหา",
            ix_open = "เปิดใน Explorer",
            ix_copy = "คัดลอกบรรทัด",
            ix_pick = "เลือกผลก่อน",
            ix_gone = "สคริปต์นั้นไม่อยู่แล้ว",
            sec_quick = "ทางลัด",
            q_explorer = "เปิด Explorer",
            q_spy = "อัดรีโมท",
            q_map = "ดัมพ์แผนที่ (.rbxl)",
            sec_exec = "ตัวรันรองรับ",
            ex_ok = "รองรับ",
            ex_no = "ไม่มี",
            ex_sum = "ใช้ได้ %d จาก %d ฟังก์ชัน",
            sec_hidden = "วัตถุที่ซ่อนอยู่",
            nil_total = "วัตถุ nil",
            nil_scripts = "สคริปต์",
            nil_remotes = "รีโมท",
            nil_scan = "สแกน",
            nil_save = "บันทึกรายการ",
            nil_na = "ตัวรันนี้ไม่มี getnilinstances",
            nil_done = "เจอวัตถุที่ซ่อน %d ชิ้น",
            sec_extra = "ดัมพ์เพิ่มเติม",
            dump_gui = "ดัมพ์ GUI",
            dump_nil = "ดัมพ์วัตถุ nil",
            dump_progress = "ความคืบหน้า",
            con_title = "คอนโซล",
            con_recv = "รับแล้ว %d",
            con_empty = "เปิด SPY แล้วเล่นเกม รีโมทจะขึ้นที่นี่",
            con_from = "จาก",
            r_replayed = "ยิงซ้ำแล้ว",
            r_blocked = "ข้ามรีโมทนี้แล้ว",
            no_caller = "ไม่พบสคริปต์ที่เรียก",
            h_dex_t = "ตัวสำรวจวัตถุ",
            h_dex_c = "แสดงหน้าต่าง = เปิด Explorer ส่วน Pick ใช้คลิกวัตถุในเกมเพื่อกระโดดไปหามันทันที\n\nในหน้าต่าง: คลิกแถวเพื่อเลือก กดลูกศร (หรือดับเบิลคลิก) เพื่อกางดูข้างใน คลิกขวาเพื่อดูคำสั่งทั้งหมด แท็บคุณสมบัติอัปเดตสด คลิกค่า พิมพ์ แล้วกด Enter เพื่อแก้\n\nอัปเดตสด จะรีเฟรชรายการทุก 1.5 วิ ถ้าเกมใหญ่แล้วรู้สึกหน่วงให้ปิดไว้",
            h_watch_t = "บันทึกการเฝ้าดู",
            h_watch_c = "เลือกวัตถุใน Explorer แล้วกด Watch (อยู่ใน More ถ้าไม่เห็นบนแถบ) ทุกครั้งที่คุณสมบัติของมันเปลี่ยน จะขึ้นที่นี่พร้อมค่าใหม่\n\nผลของ Fire / Invoke จาก Explorer ก็ขึ้นที่นี่ด้วย กด Watch อีกครั้งเพื่อหยุด",
            h_spy_t = "สอดแนมรีโมท",
            h_spy_c = "เปิด อัดรีโมท แล้วเล่นเกมตามปกติ ทุกรีโมทที่เกมส่งจะถูกนับที่นี่แบบเรียลไทม์\n\nบันทึกแล้ว = จำนวนทั้งหมด ต่อวินาที = ปริมาณตอนนี้ พื้นที่เก็บ = จำนวนที่เก็บไว้ใช้บันทึก/คัดลอก (ตั้งได้ในตัวกรอง)\n\nการอัดแยกจากเธรดของเกม เกมที่ยิงรีโมทเยอะก็ไม่ค้าง ใช้ ขอบเขตการบันทึก เพื่อเลือกประเภทและส่วนของเกมที่จะอัด",
            h_feed_t = "ฟีดสด",
            h_feed_c = "โชว์รีโมทล่าสุดที่เกิดขึ้น: เวลา เมธอด ชื่อรีโมท และอาร์กิวเมนต์ สีเขียว = ส่งมาจากเซิร์ฟ สีเหลือง = Bindable\n\nบันทึกไฟล์ จะเขียนทุกรายการเป็นสคริปต์พร้อมรันไว้ใน Ncore_service ส่วน คัดลอกเป็นสคริปต์ จะคัดลอกแบบเดียวกันลงคลิปบอร์ด",
            h_filter_t = "ตัวกรอง",
            h_filter_c = "ข้ามชื่อ: ชื่อรีโมทที่ไม่ต้องอัด คั่นด้วยจุลภาค (เหมาะกับตัวที่ยิงถี่ ๆ เช่นการเดิน)\nเฉพาะชื่อ: อัดแค่ชื่อเหล่านี้ เว้นว่าง = อัดทั้งหมด\nชื่อไฟล์: ชื่อที่ใช้ตอนบันทึกไฟล์\nจำกัดบันทึก: เก็บได้กี่รายการ ตัวนับยังเดินต่อแม้เต็ม",
            h_dumpset_t = "ตั้งค่าการดัมพ์",
            h_dumpset_c = "โหมด\n• เฉพาะโครงสร้าง: สร้างส่วนที่เลือกกลับมาเป็นสคริปต์ Lua ไม่มีโค้ดสคริปต์\n• ถอดรหัสสคริปต์: เหมือนข้างบน แต่ใส่ซอร์สสคริปต์ที่ถอดได้ด้วย\n• เซฟทั้งหมด: ใช้ saveinstance ของตัวรัน (ไฟล์ใหญ่สุด ช้าสุด)\n\nการดัมพ์แต่ละแบบใช้ชื่อไฟล์ของตัวเอง ทุกอย่างอยู่ในโฟลเดอร์ Ncore_service โฟลเดอร์เดียว ส่วนไฟล์ .rbxl อยู่หน้า workspace ของตัวรัน",
            h_roots_t = "ส่วนที่จะดัมพ์",
            h_roots_c = "เปิดส่วนของเกมที่จะดัมพ์ ปุ่ม ดัมพ์ที่เลือก / ดัมพ์สคริปต์ / ดัมพ์รีโมท ใช้สวิตช์ตรงนี้ทั้งหมด\n\nดัมพ์ทั้งเกม ไม่สนสวิตช์ จะเซฟทุกอย่างด้วย saveinstance ได้ไฟล์ .rbxl เปิดใน Studio ได้",
            h_index_t = "ดัชนี",
            h_index_c = "ก่อนค้นต้องสร้างดัชนีก่อน สร้างดัชนี จะถอดรหัสทุกสคริปต์ที่เครื่องเรามองเห็น ทีละตัวต่อเฟรม เกมเลยไม่ค้าง เกมใหญ่อาจใช้ 1-2 นาที\n\nบันทึกดัชนีของแมพนี้ จะเก็บไว้ในไฟล์ ครั้งหน้าโหลดทันที สคริปต์ฝั่งเซิร์ฟค้นไม่ได้ เพราะโค้ดไม่เคยถูกส่งมาที่เครื่องเรา",
            h_search_t = "ค้นหาโค้ด",
            h_search_c = "พิมพ์คำ (ชื่อรีโมท, \"Damage\", ชื่อ attribute) แล้วกด ค้นหา ผลจะบอกชื่อสคริปต์ เลขบรรทัด และบรรทัดนั้น\n\nเลือกผลเพื่อดูบรรทัดรอบ ๆ เปิดใน Explorer จะพาไปที่บรรทัดนั้นในแท็บซอร์สทันที\n\nตรงตัวพิมพ์ กับ ทั้งคำ (ในตัวเลือก) ช่วยกรองผลให้แคบลง",
            h_config_t = "ระบบคอนฟิก",
            h_config_c = "บันทึกค่าทุกอย่างในฮับเป็นคอนฟิกตามชื่อ\n\nพิมพ์ชื่อแล้วกดบันทึก เลือกคอนฟิกแล้วกดโหลดเพื่อสลับ โหลดอัตโนมัติ จะโหลดคอนฟิกที่เลือกทุกครั้งที่เปิดฮับ ลบ Default ไม่ได้",
        },
    }

    str = tbl5.Language == "TH" and "TH" or "EN"

    fn = function(arg, ...)
        local v4 = tbl7[str][arg]
        local v5 = v4 or tbl7.EN[arg]
        if v5 == nil then
            return tostring(arg)
        end

        if select("#", ...) > 0 then
            local ok, result = pcall(string.format, v5, ...)
            if ok then
                return result
            end
        end

        return v5
    end

    tbl8 = {hooks = {}, roots = {}, extra = {}}
    local tbl16 = {}
    local tbl17 = {}

    fn2 = function(arg)
        return tostring(arg):gsub("^%s+", ""):gsub("%s+$", "")
    end;

    (function()
        tbl16 = {}
        tbl17 = {}
        local v4, v5, v6 = ipairs({"EN", "TH"})
        local v7 = v6
        local v8 = v4
        local v9 = v5

        while true do
            local v10, v11 = v8(v9, v7)
            if v10 == nil then
                break
            end

            for k, v12 in pairs(tbl7[v11]) do
                if type(v12) == "string" and not v12:find("%", 1, true) then
                    if tbl16[v12] == nil then
                        tbl16[v12] = k
                    end

                    local v13 = string.upper(v12)

                    if tbl17[v13] == nil then
                        tbl17[v13] = k
                    end
                end
            end

            v7 = v10
        end
    end)()

    local obj = setmetatable({}, {__mode = "k"})

    local function fn17(arg, arg2)
        if type(arg) ~= "string" or arg == "" or arg:find("<", 1, true) then
            return nil
        end
        local match, v4, v5 = arg:match("^(%s*)(.-)(%s*)$")
        local v6 = tbl16[v4]
        local v7 = v6
        local flag = arg2 ~= nil and obj[arg2] == true

        if v6 then
            if v4 ~= string.lower(v4) and v4 == string.upper(v4) and fn(v6) ~= v4 then
                flag = true

                if arg2 then
                    obj[arg2] = true
                end
            end
        else
            local v8 = tbl17[v4]
            v7 = v8

            if v8 and v4 == string.upper(v4) then
                flag = true

                if arg2 then
                    obj[arg2] = true
                end
            else
                v7 = nil
            end
        end

        if not v7 then
            return nil
        end
        local v8 = fn(v7)
        local v9 = v8

        if flag then
            v9 = string.upper(v8)
        end

        if v9 == v4 then
            return nil
        end
        return match .. v9 .. v5
    end

    fn3 = function(arg)
        local v4 = arg

        if type(arg) == "table" then
            v4 = arg[1]
        end

        if v4 == nil then
            return nil
        end
        local v5 = fn2(v4)
        local v6 = tbl16[v5]
        local v7 = v6

        if not v6 then
            local v8 = string.upper(v5)
            v7 = tbl17[v8]
        end

        return v7
    end

    fn4 = function(arg)
        local flag = false

        pcall(function()
            for i, descendant in ipairs(arg:GetDescendants()) do
                if descendant:IsA("TextLabel") and descendant.Text == "NC HUB" then
                    flag = true
                    break
                end
            end
        end)

        return flag
    end

    local function fn18()
        local roots = {}

        for i, root in ipairs(tbl8.roots) do
            if root.Parent then
                roots[#roots + 1] = root
            end
        end

        tbl8.roots = roots

        if #roots == 0 then
            local tbl18 = {tbl3.guiParent(), CoreGui}

            pcall(function()
                table.insert(tbl18, localPlayer:FindFirstChildOfClass("PlayerGui"))
            end)

            local tbl19 = {}
            local v4, v5, v6 = ipairs(tbl18)
            local v7 = v6
            local v8 = v4
            local v9 = v5

            while true do
                local v10, v11 = v8(v9, v7)
                if v10 == nil then
                    break
                end
                v7 = v10

                if v11 and not tbl19[v11] then
                    tbl19[v11] = true

                    for i, child in ipairs(v11:GetChildren()) do
                        if (child:IsA("ScreenGui") or child:IsA("Folder")) and fn4(child) then
                            table.insert(tbl8.roots, child)
                        end
                    end

                    v7 = v10
                end
            end
        end

        local tbl18 = {}

        for i, root in ipairs(tbl8.roots) do
            tbl18[#tbl18 + 1] = root
        end

        for k, v4 in pairs(tbl8.extra) do
            if v4 and v4.Parent then
                tbl18[#tbl18 + 1] = v4
            end
        end

        return tbl18
    end

    tbl8.addRoot = function(arg)
        table.insert(tbl8.roots, arg)
    end

    tbl8.addExtra = function(arg, arg2)
        tbl8.extra[arg] = arg2
    end

    tbl8.onChange = function(arg)
        table.insert(tbl8.hooks, arg)
        return arg
    end

    local n2 = 0

    tbl8.apply = function(arg)
        n2 = n2 + 1
        local v4 = n2
        local language = arg == "TH" and "TH" or "EN"
        tbl5.Language = language
        local n3 = 0
        local v5, v6, v7 = ipairs(fn18())
        local v8 = v7
        local v9 = v5
        local v10 = v6

        while true do
            local v11, v12 = v9(v10, v8)
            if v11 == nil then
                break
            end
            v8 = v11

            local ok, result = pcall(function()
                return v12:GetDescendants()
            end)

            if not ok then
                continue
            end

            for i, v13 in ipairs(result) do
                if v4 ~= n2 then
                    return
                end

                if v13.Name ~= "_dyn" then
                    if not v13:IsA("TextLabel") and not v13:IsA("TextButton") then
                        if v13:IsA("TextBox") then
                            local v14 = fn17(v13.PlaceholderText)

                            if v14 then
                                pcall(function()
                                    v13.PlaceholderText = v14
                                end)
                            end
                        end
                    else
                        local v14 = fn17(v13.Text, v13)

                        if v14 then
                            pcall(function()
                                v13.Text = v14
                            end)
                        end
                    end
                end

                local n4 = n3 + 1
                n3 = n4

                if n4 % 300 == 0 then
                    task.wait()
                end
            end

            v8 = v11
        end

        for i, hook in ipairs(tbl8.hooks) do
            pcall(hook)
        end
    end

    local tbl18 = {}

    local function fn19(arg)
        if tbl18[arg] then
            pcall(function()
                tbl18[arg]:Disconnect()
            end)

            tbl18[arg] = nil
        end
    end

    tbl4.onUnload(function()
        for k in pairs(tbl18) do
            fn19(k)
        end
    end)

    local obj2 = setmetatable({}, {__mode = "k"})
    local tbl19 = nil

    tbl9 = {
        setFly = function(arg)
            fn19("fly")
            local v4 = tbl3.hrp()

            if v4 then
                for i, child in ipairs(v4:GetChildren()) do
                    if child.Name == "NcoreFlyVel" or child.Name == "NcoreFlyGyro" then
                        child:Destroy()
                    end
                end
            end

            local v5 = tbl3.humanoid()

            if not arg then
                if v5 then
                    pcall(function()
                        v5.PlatformStand = false
                    end)
                end

                return
            end

            if not v4 then
                return
            end
            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Name = "NcoreFlyVel"
            bodyVelocity.MaxForce = Vector3.new(1000000000, 1000000000, 1000000000)
            bodyVelocity.Velocity = Vector3.zero
            bodyVelocity.Parent = v4
            local bodyGyro = Instance.new("BodyGyro")
            bodyGyro.Name = "NcoreFlyGyro"
            bodyGyro.MaxTorque = Vector3.new(1000000000, 1000000000, 1000000000)
            bodyGyro.P = 10000
            bodyGyro.Parent = v4
            local vector = Vector3.zero

            tbl18.fly = RunService.RenderStepped:Connect(function(deltaTime)
                if not tbl5.Fly or not bodyVelocity.Parent then
                    return
                end
                local currentCamera = workspace.CurrentCamera
                local vector2 = Vector3.zero
                local n3 = vector2
                local keyCode = Enum.KeyCode

                if UserInputService:IsKeyDown(keyCode.W) then
                    n3 = vector2 + currentCamera.CFrame.LookVector
                end

                if UserInputService:IsKeyDown(keyCode.S) then
                    n3 = n3 - currentCamera.CFrame.LookVector
                end

                if UserInputService:IsKeyDown(keyCode.A) then
                    n3 = n3 - currentCamera.CFrame.RightVector
                end

                if UserInputService:IsKeyDown(keyCode.D) then
                    n3 = n3 + currentCamera.CFrame.RightVector
                end

                if UserInputService:IsKeyDown(keyCode.Space) then
                    n3 = n3 + Vector3.yAxis
                end

                if UserInputService:IsKeyDown(keyCode.LeftShift) then
                    n3 = n3 - Vector3.yAxis
                end

                local flag = n3.Magnitude > 0

                if flag then
                    local unit = n3.Unit
                    local num = tonumber(tbl5.FlySpeed)
                    local n4 = num or 60
                    flag = unit * n4
                end

                if not flag then
                    flag = Vector3.zero
                end

                vector = vector:Lerp(flag, 1 - math.exp(-12 * deltaTime))
                bodyVelocity.Velocity = vector
                bodyGyro.CFrame = currentCamera.CFrame
            end)
        end,
        setNoclip = function(arg)
            fn19("noclip")

            if arg then
                tbl18.noclip = RunService.Stepped:Connect(function()
                    local character = localPlayer.Character
                    if not character then
                        return
                    end

                    for i, descendant in ipairs(character:GetDescendants()) do
                        if descendant:IsA("BasePart") and descendant.CanCollide then
                            descendant.CanCollide = false
                            obj2[descendant] = true
                        end
                    end
                end)
            else
                for k in pairs(obj2) do
                    pcall(function()
                        if k.Parent then
                            k.CanCollide = true
                        end
                    end)
                end

                obj2 = setmetatable({}, {__mode = "k"})
            end
        end,
        setInfJump = function(arg)
            fn19("infjump")
            if not arg then
                return
            end

            tbl18.infjump = UserInputService.JumpRequest:Connect(function()
                local v4 = tbl3.humanoid()

                if v4 then
                    v4:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        end,
        setSpeed = function(arg)
            local v4 = tbl3.humanoid()

            if v4 then
                local num = tonumber(arg)
                local walkSpeed = num or 16
                v4.WalkSpeed = walkSpeed
            end
        end,
        setJump = function(arg)
            local v4 = tbl3.humanoid()

            if v4 then
                pcall(function()
                    v4.UseJumpPower = true
                end)

                local num = tonumber(arg)
                local jumpPower = num or 50
                v4.JumpPower = jumpPower
            end
        end,
        setClickTp = function(arg)
            fn19("clicktp")
            if not arg then
                return
            end
            local mouse = localPlayer:GetMouse()

            tbl18.clicktp = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                    return
                end

                if not UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and not UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                    return
                end
                local v4 = tbl3.hrp()

                if v4 and mouse.Hit then
                    v4.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0)) * v4.CFrame.Rotation
                end
            end)
        end,
        setFullbright = function(arg)
            fn19("bright")

            if arg then
                if not tbl19 then
                    tbl19 = {
                        Brightness = Lighting.Brightness,
                        ClockTime = Lighting.ClockTime,
                        FogEnd = Lighting.FogEnd,
                        GlobalShadows = Lighting.GlobalShadows,
                        Ambient = Lighting.Ambient,
                        OutdoorAmbient = Lighting.OutdoorAmbient,
                    }
                end

                local function fn20()
                    Lighting.Brightness = 2
                    Lighting.ClockTime = 14
                    Lighting.FogEnd = 100000
                    Lighting.GlobalShadows = false
                    Lighting.Ambient = Color3.fromRGB(178, 178, 178)
                    Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
                end

                pcall(fn20)
                local n3 = 0

                tbl18.bright = RunService.Heartbeat:Connect(function(deltaTime)
                    n3 = n3 + deltaTime

                    if n3 > 1 then
                        n3 = 0
                        pcall(fn20)
                    end
                end)
            elseif tbl19 then
                pcall(function()
                    for k, v4 in pairs(tbl19) do
                        Lighting[k] = v4
                    end
                end)

                tbl19 = nil
            end
        end,
        setFov = function(arg)
            fn19("fov")
            local num = tonumber(arg)
            local n3 = num or 70
            local v4 = n3

            if v4 == 70 then
                pcall(function()
                    workspace.CurrentCamera.FieldOfView = 70
                end)

                return
            end

            tbl18.fov = RunService.RenderStepped:Connect(function()
                local currentCamera = workspace.CurrentCamera

                if currentCamera and currentCamera.FieldOfView ~= v4 then
                    currentCamera.FieldOfView = v4
                end
            end)
        end,
        setAntiAfk = function(arg)
            fn19("afk")
            if not arg then
                return
            end
            local VirtualUser = game:GetService("VirtualUser")

            tbl18.afk = localPlayer.Idled:Connect(function()
                pcall(function()
                    VirtualUser:Button2Down(Vector2.zero, workspace.CurrentCamera.CFrame)
                    task.wait(1)
                    VirtualUser:Button2Up(Vector2.zero, workspace.CurrentCamera.CFrame)
                end)
            end)
        end,
        reset = function()
            local v4 = tbl3.humanoid()

            if v4 then
                v4.Health = 0
            else
                pcall(function()
                    localPlayer:LoadCharacter()
                end)
            end
        end,
        rejoin = function()
            if #Players:GetPlayers() <= 1 then
                TeleportService:Teleport(game.PlaceId, localPlayer)
            else
                TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
            end
        end,
        serverHop = function()
            local v4 = tbl3.request("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100", 6)

            local ok, result = pcall(function()
                return HttpService:JSONDecode(v4)
            end)

            if not ok or type(result) ~= "table" or type(result.data) ~= "table" then
                return false
            end
            local tbl20 = {}

            for i, v5 in ipairs(result.data) do
                if v5.id ~= game.JobId and tonumber(v5.playing) and tonumber(v5.maxPlayers) and v5.playing < v5.maxPlayers then
                    tbl20[#tbl20 + 1] = v5.id
                end
            end

            if #tbl20 == 0 then
                return false
            end
            TeleportService:TeleportToPlaceInstance(game.PlaceId, tbl20[math.random(1, #tbl20)], localPlayer)
            return true
        end,
    }

    local cFrame = nil

    local function fn20(arg)
        local humanoid = arg:WaitForChild("Humanoid", 10)
        if not humanoid then
            return
        end

        humanoid.Died:Connect(function()
            local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart")

            if humanoidRootPart then
                cFrame = humanoidRootPart.CFrame
            end
        end)
    end

    local function fn21()
        local spawnLocation = tbl5.SpawnLocation
        if spawnLocation == "Last Spot" and cFrame then
            return cFrame
        end

        if spawnLocation == "Safe Zone" then
            local v4 = nil

            for i, descendant in ipairs(workspace:GetDescendants()) do
                if descendant:IsA("SpawnLocation") and descendant.Enabled then
                    v4 = descendant
                    if descendant.Neutral or localPlayer.Team and descendant.TeamColor == localPlayer.TeamColor then
                        break
                    end
                end
            end

            if v4 then
                return v4.CFrame + Vector3.new(0, 4, 0)
            end
        end

        return nil
    end

    tbl9.applyAll = function()
        if tbl5.WalkSpeed and tbl5.WalkSpeed ~= 16 then
            tbl9.setSpeed(tbl5.WalkSpeed)
        end

        if tbl5.JumpPower and tbl5.JumpPower ~= 50 then
            tbl9.setJump(tbl5.JumpPower)
        end

        if tbl5.Noclip then
            tbl9.setNoclip(true)
        end

        if tbl5.Fly then
            tbl9.setFly(true)
        end

        if tbl5.InfJump then
            tbl9.setInfJump(true)
        end

        if tbl5.ClickTp then
            tbl9.setClickTp(true)
        end

        if tbl5.Fullbright then
            tbl9.setFullbright(true)
        end

        if tbl5.Fov and tbl5.Fov ~= 70 then
            tbl9.setFov(tbl5.Fov)
        end

        local setAntiAfk = tbl9.setAntiAfk
        local flag = tbl5.AntiAFK ~= false
        setAntiAfk(flag)
    end

    if localPlayer.Character then
        task.spawn(fn20, localPlayer.Character)
    end

    tbl4.add(localPlayer.CharacterAdded:Connect(function(character)
        task.spawn(fn20, character)
        local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 10)
        task.wait(0.4)
        local v4 = fn21()

        if humanoidRootPart and v4 then
            pcall(function()
                humanoidRootPart.CFrame = v4
            end)
        end

        if tbl5.WalkSpeed and tbl5.WalkSpeed ~= 16 then
            tbl9.setSpeed(tbl5.WalkSpeed)
        end

        if tbl5.JumpPower and tbl5.JumpPower ~= 50 then
            tbl9.setJump(tbl5.JumpPower)
        end

        if tbl5.Noclip then
            tbl9.setNoclip(true)
        end

        if tbl5.Fly then
            tbl9.setFly(true)
        end
    end))

    tbl4.onUnload(function()
        if tbl5.Fly then
            tbl9.setFly(false)
        end

        tbl9.setNoclip(false)
        tbl9.setFullbright(false)

        if tbl5.Fov and tbl5.Fov ~= 70 then
            tbl9.setFov(70)
        end
    end)

    local tbl20 = {
        [true] = setmetatable({}, {__mode = "k"}),
        [false] = setmetatable({}, {__mode = "k"}),
    }

    fn5 = function(arg, arg2)
        local flag = arg2 == true
        local v4 = tbl20[flag]
        if v4[arg] then
            return v4[arg]
        end
        local parent = arg

        while parent and parent.Parent ~= game do
            parent = parent.Parent
        end

        if not parent then
            local str3 = "game:FindFirstChild(" .. string.format("%q", arg.Name) .. ", true)"
            v4[arg] = str3
            return str3
        end

        local tbl21 = {}
        local parent2 = arg

        while parent2 and parent2 ~= parent do
            table.insert(tbl21, 1, parent2.Name)
            parent2 = parent2.Parent
        end

        local str3 = "game:GetService(" .. string.format("%q", parent.ClassName) .. ")"

        for i, v5 in ipairs(tbl21) do
            local str4 = flag and ":FindFirstChild(" .. string.format("%q", v5) .. ")" or ":WaitForChild(" .. string.format("%q", v5) .. ")"
            str3 = str3 .. str4
        end

        v4[arg] = str3
        return str3
    end

    fn6 = function(arg, arg2)
        local n3 = arg2 or 0
        local v4 = n3
        if n3 > 3 then
            return "\"...\""
        end
        local kind = typeof(arg)
        if kind == "nil" then
            return "nil"
        end

        if kind == "boolean" then
            return tostring(arg)
        end

        if kind == "number" then
            if arg ~= arg then
                return "0/0"
            end

            if arg == math.huge then
                return "math.huge"
            end

            if arg == -math.huge then
                return "-math.huge"
            end
            return tostring(arg)
        end

        if kind == "string" then
            return string.format("%q", arg)
        end

        if kind == "Instance" then
            return fn5(arg, false)
        end

        if kind == "Vector3" then
            return string.format("Vector3.new(%s, %s, %s)", arg.X, arg.Y, arg.Z)
        end

        if kind == "Vector2" then
            return string.format("Vector2.new(%s, %s)", arg.X, arg.Y)
        end

        if kind == "UDim2" then
            return string.format("UDim2.new(%s, %s, %s, %s)", arg.X.Scale, arg.X.Offset, arg.Y.Scale, arg.Y.Offset)
        end

        if kind == "CFrame" then
            return "CFrame.new(" .. table.concat({arg:GetComponents()}, ", ") .. ")"
        end

        if kind == "Color3" then
            return string.format("Color3.fromRGB(%d, %d, %d)", math.floor(arg.R * 255 + 0.5), math.floor(arg.G * 255 + 0.5), math.floor(arg.B * 255 + 0.5))
        end

        if kind == "EnumItem" then
            return tostring(arg)
        end

        if kind ~= "table" then
            return string.format("%q", tostring(arg))
        end
        local tbl21 = {}

        for k, v5 in pairs(arg) do
            table.insert(tbl21, "[" .. fn6(k, v4 + 1) .. "] = " .. fn6(v5, v4 + 1))
        end

        return "{" .. table.concat(tbl21, ", ") .. "}"
    end

    fn7 = function(arg)
        if not arg then
            return ""
        end
        local n3 = arg.n
        local n4 = n3 or #arg
        if n4 == 0 then
            return ""
        end
        local tbl21 = {}

        for i = 1, n4 do
            tbl21[i] = fn6(arg[i])
        end

        return table.concat(tbl21, ", ")
    end

    tbl10 = {
        "Event",
        "Unreliable",
        "Function",
        "Incoming",
        "BindEvent",
        "BindFunction",
    }

    local tbl21 = {
        Event = true,
        Unreliable = true,
        Function = true,
        Incoming = false,
        BindEvent = false,
        BindFunction = false,
    }

    tbl11 = {
        "Workspace",
        "ReplicatedStorage",
        "ReplicatedFirst",
        "Players",
        "Lighting",
        "SoundService",
        "Chat",
        "Other",
    }

    local tbl22 = {}

    for i, v4 in ipairs(tbl11) do
        tbl22[v4] = true
    end

    local tbl23 = {
        RemoteEvent = {"FireServer", "Event", "Out"},
        UnreliableRemoteEvent = {"FireServer", "Unreliable", "Out"},
        RemoteFunction = {"InvokeServer", "Function", "Out"},
        BindableEvent = {"Fire", "BindEvent", "Bind"},
        BindableFunction = {"Invoke", "BindFunction", "Bind"},
    }

    local tbl24 = {
        FireServer = "FireServer",
        fireServer = "FireServer",
        InvokeServer = "InvokeServer",
        invokeServer = "InvokeServer",
        Fire = "Fire",
        fire = "Fire",
        Invoke = "Invoke",
        invoke = "Invoke",
    }

    local tbl25 = {"OnClientEvent", "Incoming", "In"}

    tbl12 = {
        Recording = false,
        Dead = false,
        HookMethod = "none",
        Logs = {},
        Total = 0,
        Out = 0,
        In = 0,
        Bind = 0,
        Filtered = 0,
        Dropped = 0,
        Queue = {},
        QHead = 1,
        QTail = 0,
        Feed = {},
        FeedSeq = 0,
        Opts = {Types = {}, Areas = {}, Ignore = {}, Only = {}, Max = 5000},
        Conns = {},
        IncomingReady = false,
    }

    for i, v4 in ipairs(tbl10) do
        local v5 = tbl5["Spy_T_" .. v4]
        local v6 = v5

        if v5 == nil then
            v6 = tbl21[v4]
        end

        local types = tbl12.Opts.Types
        local flag = v6 == true
        types[v4] = flag
    end

    for i, v4 in ipairs(tbl11) do
        local areas = tbl12.Opts.Areas
        local flag = tbl5["Spy_A_" .. v4] ~= false
        areas[v4] = flag
    end

    local opts = tbl12.Opts
    local num = tonumber(tbl5.SpyMax)
    local max = num or 5000
    opts.Max = max

    fn8 = function(arg)
        local tbl26 = {}
        local v4 = tostring
        local str3 = arg or ""

        for match in v4(str3):gmatch("[^,]+") do
            local str4 = match:match("^%s*(.-)%s*$"):lower()

            if str4 ~= "" then
                tbl26[str4] = true
            end
        end

        return tbl26
    end

    tbl12.Opts.Ignore = fn8(tbl5.SpyIgnore)
    tbl12.Opts.Only = fn8(tbl5.SpyOnly)
    local obj3 = setmetatable({}, {__mode = "k"})

    local function fn22(arg)
        local v4 = obj3[arg]
        if v4 then
            return v4
        end
        local str3 = "Other"
        local parent = arg

        while parent and parent.Parent ~= game do
            if parent.Name == "DefaultChatSystemChatEvents" then
                str3 = "Chat"
                break
            end
            parent = parent.Parent
        end

        if str3 == "Other" and parent then
            local className = parent.ClassName

            if className ~= "Chat" and className ~= "TextChatService" then
                if tbl22[className] then
                    str3 = className
                end
            else
                str3 = "Chat"
            end
        end

        obj3[arg] = str3
        return str3
    end

    local function fn23(arg, arg2)
        local opts2 = tbl12.Opts
        if not opts2.Types[arg2] then
            return false
        end

        if not opts2.Areas[fn22(arg)] then
            return false
        end

        if next(opts2.Ignore) or next(opts2.Only) then
            local v4 = string.lower(arg.Name)
            if opts2.Ignore[v4] then
                return false
            end

            if next(opts2.Only) and not opts2.Only[v4] then
                return false
            end
        end

        return true
    end

    local function fn24(arg, arg2, arg3, arg4)
        if tbl12.QTail - tbl12.QHead + 1 >= 6000 then
            tbl12.Dropped = tbl12.Dropped + 1
            return
        end
        tbl12.QTail = tbl12.QTail + 1
        tbl12.Queue[tbl12.QTail] = {arg, arg2, arg3, arg4}
    end

    tbl12.Listeners = {}

    local function fn25(arg)
        local v4 = arg[1]
        local v5 = arg[2]
        local v6 = arg[3]
        local v7 = arg[4]
        if not fn23(v4, v5[2]) then
            tbl12.Filtered = tbl12.Filtered + 1
            return
        end
        tbl12.Total = tbl12.Total + 1
        local v8 = v5[3]

        if v8 == "Out" then
            tbl12.Out = tbl12.Out + 1
        elseif v8 == "In" then
            tbl12.In = tbl12.In + 1
        else
            tbl12.Bind = tbl12.Bind + 1
        end

        local tbl26 = {
            Method = v5[1],
            Dir = v8,
            Name = v4.Name,
            Class = v4.ClassName,
            Inst = v4,
            Args = v6,
            Caller = v7,
            Time = os.date("%H:%M:%S"),
        }

        if #tbl12.Logs < tbl12.Opts.Max then
            tbl12.Logs[#tbl12.Logs + 1] = tbl26
        end

        tbl12.FeedSeq = tbl12.FeedSeq + 1
        tbl26.Seq = tbl12.FeedSeq
        tbl12.Feed[#tbl12.Feed + 1] = tbl26

        if #tbl12.Feed > 16 then
            table.remove(tbl12.Feed, 1)
        end

        for i, listener in ipairs(tbl12.Listeners) do
            pcall(listener, tbl26)
        end
    end

    task.spawn(function()
        while not tbl12.Dead do
            if tbl12.QTail < tbl12.QHead then
                task.wait(tbl12.Recording and 0.08 or 0.4)
            else
                local n3 = 120
                while tbl12.QHead <= tbl12.QTail and n3 > 0 do
                    local v4 = tbl12.Queue[tbl12.QHead]
                    tbl12.Queue[tbl12.QHead] = nil
                    tbl12.QHead = tbl12.QHead + 1
                    n3 = n3 - 1
                    pcall(fn25, v4)
                end
                if tbl12.QTail < tbl12.QHead then
                    tbl12.QHead = 1
                    tbl12.QTail = 0
                end
                task.wait(0.05)
            end
        end
    end)

    fn9 = function()
        if tbl12.HookMethod == "none" then
            local v4 = newcclosure

            local fn26 = v4 or function(arg)
                return arg
            end

            local v5 = checkcaller

            local fn27 = v5 or function()
                return false
            end

            local fn28 = type(getcallingscript) == "function" and getcallingscript or function()
                return nil
            end

            local function fn29(arg)
                return fn26(function(arg2, ...)
                    if tbl12.Recording and not fn27() then
                        local v6 = tbl24[getnamecallmethod()]

                        if v6 and typeof(arg2) == "Instance" then
                            local v7 = tbl23[arg2.ClassName]

                            if v7 and v7[1] == v6 then
                                local ok, result = pcall(fn28)
                                local v8 = table.pack(...)
                                local flag = ok and typeof(result) == "Instance" and result or nil
                                fn24(arg2, v7, v8, flag)
                            end
                        end
                    end

                    return arg(arg2, ...)
                end)
            end

            local flag = false

            if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
                local okNative = false
                if type(v) == "function" then
                    local okC, chunk = pcall(v, [[
                        return function(hookMM, wrapC, isCaller, getNcm, getCaller, state, methodMap, classMap, enqueue)
                            local orig
                            orig = hookMM(game, "__namecall", wrapC(function(self, ...)
                                if state.Recording and not isCaller() then
                                    local m = methodMap[getNcm()]
                                    if m and typeof(self) == "Instance" then
                                        local info = classMap[self.ClassName]
                                        if info and info[1] == m then
                                            local ok, caller = pcall(getCaller)
                                            local c = (ok and typeof(caller) == "Instance") and caller or nil
                                            enqueue(self, info, table.pack(...), c)
                                        end
                                    end
                                end
                                return orig(self, ...)
                            end))
                            return orig ~= nil
                        end
                    ]])
                    if okC and type(chunk) == "function" then
                        local okM, maker = pcall(chunk)
                        if okM and type(maker) == "function" then
                            local okH, resH = pcall(maker, hookmetamethod, fn26, fn27, getnamecallmethod, fn28, tbl12, tbl24, tbl23, fn24)
                            if okH and resH then
                                okNative = true
                            end
                        end
                    end
                end

                if okNative or pcall(function()
                    local v6 = nil

                    v6 = hookmetamethod(game, "__namecall", fn29(function(...)
                        return v6(...)
                    end))
                end) then
                    tbl12.HookMethod = "hookmetamethod"
                    flag = true
                end
            end

            if not flag and type(getrawmetatable) == "function" and type(getnamecallmethod) == "function" and type(setreadonly) == "function" and pcall(function()
                local v6 = getrawmetatable(game)
                local namecall = v6.__namecall

                if not namecall then
                    error("no __namecall")
                end

                setreadonly(v6, false)
                v6.__namecall = fn29(namecall)
                setreadonly(v6, true)
            end) then
                tbl12.HookMethod = "getrawmetatable"
                flag = true
            end

            if not flag then
                tbl12.HookMethod = "unsupported"
            end

            return flag
        end

        local flag = tbl12.HookMethod ~= "unsupported"
        return flag
    end

    local function fn26(descendant)
        if tbl12.Conns[descendant] then
            return
        end

        if not descendant:IsA("RemoteEvent") and not descendant:IsA("UnreliableRemoteEvent") then
            return
        end

        local ok, result = pcall(function()
            return descendant.OnClientEvent:Connect(function(...)
                if tbl12.Recording and tbl12.Opts.Types.Incoming then
                    fn24(descendant, tbl25, table.pack(...))
                end
            end)
        end)

        if ok and result then
            tbl12.Conns[descendant] = result
        end
    end

    tbl12.setupIncoming = function()
        if tbl12.IncomingReady then
            return
        end
        tbl12.IncomingReady = true

        task.spawn(function()
            local n3 = 0

            local function fn27(arg)
                pcall(function()
                    for i, descendant in ipairs(arg:GetDescendants()) do
                        fn26(descendant)
                        n3 = n3 + 1

                        if n3 % 1500 == 0 then
                            task.wait()
                        end
                    end

                    tbl12.Conns[arg] = arg.DescendantAdded:Connect(fn26)
                end)
            end

            for i, v4 in ipairs({
                "ReplicatedStorage",
                "ReplicatedFirst",
                "Workspace",
                "Lighting",
                "SoundService",
                "Chat",
                "TextChatService",
            }) do
                local ok, result = pcall(function()
                    return game:GetService(v4)
                end)

                if ok and result then
                    fn27(result)
                end
            end

            fn27(localPlayer)
        end)
    end

    tbl12.setRecording = function(arg)
        local recording = arg == true
        tbl12.Recording = recording

        if tbl12.Recording then
            if tbl12.HookMethod == "none" then
                pcall(fn9)
            end

            if tbl12.Opts.Types.Incoming then
                tbl12.setupIncoming()
            end
        end

        if tbl12.onRecording then
            pcall(tbl12.onRecording, tbl12.Recording)
        end
    end

    tbl12.clear = function()
        tbl12.Logs = {}
        tbl12.Feed = {}
        tbl12.Queue = {}
        tbl12.QHead = 1
        tbl12.QTail = 0
        tbl12.Total = 0
        tbl12.Out = 0
        tbl12.In = 0
        tbl12.Bind = 0
        tbl12.Filtered = 0
        tbl12.Dropped = 0
    end

    tbl12.feedLine = function(arg)
        local str3 = ""

        pcall(function()
            str3 = fn7(arg.Args)
        end)

        str3 = str3:gsub("[\r\n]+", " ")

        if #str3 > 80 then
            str3 = str3:sub(1, 77) .. "..."
        end

        return arg.Method .. "  " .. arg.Name .. "(" .. str3 .. ")"
    end

    tbl12.generateScript = function()
        if #tbl12.Logs == 0 then
            return nil
        end

        local tbl26 = {
            "-- NC HUB Remote Spy | PlaceId " .. tostring(game.PlaceId) .. " | " .. #tbl12.Logs .. " entries",
            "",
        }

        for i, log in ipairs(tbl12.Logs) do
            local v4 = fn5(log.Inst, false)
            local v5 = fn7(log.Args)

            if log.Dir == "In" then
                tbl26[#tbl26 + 1] = ("-- [" .. log.Time .. "] OnClientEvent " .. v4 .. " (" .. v5 .. ")"):gsub("[\r\n]+", " ")
            else
                tbl26[#tbl26 + 1] = "-- [" .. log.Time .. "] " .. log.Class
                tbl26[#tbl26 + 1] = "local r" .. i .. " = " .. v4
                tbl26[#tbl26 + 1] = "r" .. i .. ":" .. log.Method .. "(" .. v5 .. ")"
                tbl26[#tbl26 + 1] = ""
            end

            if i % 500 == 0 then
                task.wait()
            end
        end

        return table.concat(tbl26, "\n")
    end

    tbl4.onUnload(function()
        tbl12.Recording = false
        tbl12.Dead = true

        for k, conn in pairs(tbl12.Conns) do
            pcall(function()
                conn:Disconnect()
            end)
        end
    end)

    local function fn27(arg)
        return string.format("%q", tostring(arg))
    end

    local function fn28(arg)
        return string.format("Color3.fromRGB(%d, %d, %d)", math.floor(arg.R * 255 + 0.5), math.floor(arg.G * 255 + 0.5), math.floor(arg.B * 255 + 0.5))
    end

    local function fn29(arg)
        return string.format("Vector3.new(%s, %s, %s)", arg.X, arg.Y, arg.Z)
    end

    local function fn30(arg)
        return string.format("UDim2.new(%s, %s, %s, %s)", arg.X.Scale, arg.X.Offset, arg.Y.Scale, arg.Y.Offset)
    end

    local function fn31(arg)
        local v4 = tostring
        local str3 = arg or "Object"
        local str4 = v4(str3):gsub("[<>:\"/\\|%?%*]", "_"):gsub("%c", "_")
        local str5 = str4

        if str4 == "" then
            str5 = "Object"
        end

        return str5
    end

    local obj4 = setmetatable({}, {__mode = "k"})

    local function fn32(arg)
        local v4 = obj4[arg]
        if v4 then
            return v4[1], v4[2]
        end

        if type(decompile) == "function" then
            local ok, result = pcall(decompile, arg)
            if ok and type(result) == "string" and result ~= "" then
                obj4[arg] = {result, "decompile"}
                return result, "decompile"
            end
        end

        local ok, result = pcall(function()
            return arg.Source
        end)

        if ok and type(result) == "string" and result ~= "" then
            return result, "source"
        end
        return nil, "unavailable"
    end

    local function fn33(arg, arg2)
        local tbl26 = {}
        local tbl27 = {}
        local v4, v5, v6 = ipairs(arg)
        local v7 = v6
        local v8 = v4
        local v9 = v5

        while true do
            local v10, v11 = v8(v9, v7)
            if v10 == nil then
                break
            end
            v7 = v10

            local ok, result = pcall(function()
                return v11:GetDescendants()
            end)

            if ok and type(result) == "table" then
                for i, v12 in ipairs(result) do
                    local flag = false

                    pcall(function()
                        flag = arg2(v12)
                    end)

                    if flag and not tbl27[v12] then
                        tbl27[v12] = true
                        table.insert(tbl26, v12)
                    end
                end

                v7 = v10
            end
        end

        table.sort(tbl26, function(arg3, arg4)
            local flag = tostring(arg3:GetFullName()) < tostring(arg4:GetFullName())
            return flag
        end)

        return tbl26
    end

    local function fn34(arg, arg2)
        return pcall(writefile, arg, arg2)
    end

    local function fn35(arg)
        local n3 = 0

        while arg:find("]" .. string.rep("=", n3) .. "]", 1, true) do
            n3 = n3 + 1
        end

        local str3 = string.rep("=", n3)
        return "[" .. str3 .. "[\n" .. arg .. "]" .. str3 .. "]"
    end

    local function fn36(arg, arg2)
        local tbl26 = {}

        local function fn37(arg3, arg4)
            tbl26[#tbl26 + 1] = arg3 .. " = " .. arg4
        end

        local function fn38(arg3, arg4)
            local ok, result = pcall(arg4)

            if ok and result ~= nil then
                fn37(arg3, result)
            end
        end

        pcall(function()
            if arg:IsA("BasePart") then
                fn37("Position", fn29(arg.Position))
                fn37("Size", fn29(arg.Size))
                fn37("Color", fn28(arg.Color))
                fn37("Material", "Enum.Material." .. arg.Material.Name)
                fn37("Transparency", tostring(arg.Transparency))
                fn37("Anchored", tostring(arg.Anchored))
                fn37("CanCollide", tostring(arg.CanCollide))
                fn37("Orientation", fn29(arg.Orientation))

                if arg:IsA("Part") and arg.Shape ~= Enum.PartType.Block then
                    fn37("Shape", "Enum.PartType." .. arg.Shape.Name)
                end

                if arg:IsA("MeshPart") then
                    fn37("MeshId", fn27(arg.MeshId))
                    fn37("TextureID", fn27(arg.TextureID))
                end
            elseif not arg:IsA("Decal") and not arg:IsA("Texture") then
                if not arg:IsA("PointLight") and not arg:IsA("SpotLight") and not arg:IsA("SurfaceLight") then
                    if arg:IsA("Model") then
                        if arg.PrimaryPart and arg2[arg.PrimaryPart] then
                            fn37("PrimaryPart", arg2[arg.PrimaryPart])
                        end
                    elseif arg:IsA("ValueBase") then
                        local value = arg.Value
                        local kind = typeof(value)

                        if kind == "string" then
                            fn37("Value", fn27(value))
                        elseif kind ~= "number" and kind ~= "boolean" then
                            if kind == "Color3" then
                                fn37("Value", fn28(value))
                            elseif kind == "Vector3" then
                                fn37("Value", fn29(value))
                            elseif kind == "CFrame" then
                                fn37("Value", fn6(value))
                            elseif kind == "BrickColor" then
                                fn37("Value", "BrickColor.new(" .. fn27(tostring(value)) .. ")")
                            elseif kind == "Instance" then
                                if arg2[value] then
                                    fn37("Value", arg2[value])
                                end
                            else
                                fn37("Value", fn27(tostring(value)))
                            end
                        else
                            fn37("Value", tostring(value))
                        end
                    elseif arg:IsA("ScreenGui") then
                        fn38("ResetOnSpawn", function()
                            return tostring(arg.ResetOnSpawn)
                        end)

                        fn38("ZIndexBehavior", function()
                            return "Enum.ZIndexBehavior." .. arg.ZIndexBehavior.Name
                        end)

                        fn38("DisplayOrder", function()
                            return tostring(arg.DisplayOrder)
                        end)
                    elseif arg:IsA("GuiObject") then
                        fn38("BackgroundColor3", function()
                            return fn28(arg.BackgroundColor3)
                        end)

                        fn38("BackgroundTransparency", function()
                            return tostring(arg.BackgroundTransparency)
                        end)

                        fn38("BorderSizePixel", function()
                            return tostring(arg.BorderSizePixel)
                        end)

                        fn38("Size", function()
                            return fn30(arg.Size)
                        end)

                        fn38("Position", function()
                            return fn30(arg.Position)
                        end)

                        fn38("Visible", function()
                            return tostring(arg.Visible)
                        end)

                        fn38("ZIndex", function()
                            return tostring(arg.ZIndex)
                        end)

                        fn38("LayoutOrder", function()
                            return tostring(arg.LayoutOrder)
                        end)

                        if not arg:IsA("TextLabel") and not arg:IsA("TextButton") and not arg:IsA("TextBox") then
                            if arg:IsA("ImageLabel") or arg:IsA("ImageButton") then
                                fn38("Image", function()
                                    return fn27(arg.Image)
                                end)

                                fn38("ImageColor3", function()
                                    return fn28(arg.ImageColor3)
                                end)
                            end
                        else
                            fn38("Text", function()
                                return fn27(arg.Text)
                            end)

                            fn38("TextColor3", function()
                                return fn28(arg.TextColor3)
                            end)

                            fn38("TextSize", function()
                                return tostring(arg.TextSize)
                            end)

                            fn38("Font", function()
                                return "Enum.Font." .. arg.Font.Name
                            end)
                        end
                    end
                else
                    fn37("Color", fn28(arg.Color))
                    fn37("Brightness", tostring(arg.Brightness))
                    fn37("Range", tostring(arg.Range))

                    if arg:IsA("SpotLight") or arg:IsA("SurfaceLight") then
                        fn37("Angle", tostring(arg.Angle))
                    end
                end
            else
                fn37("Texture", fn27(arg.Texture))
                fn37("Face", "Enum.NormalId." .. arg.Face.Name)
            end
        end)

        return tbl26
    end

    local tbl26 = {
        "https://codeberg.org/phoriah/UniversalSynSaveInstance/raw/branch/main/saveinstance.luau",
        "https://raw.githubusercontent.com/rbxlx/UniversalSynSaveInstance/main/saveinstance.luau",
        "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/saveinstance.luau",
    }

    local v4 = nil

    local function fn37()
        if v4 then
            return v4
        end

        for i, v5 in ipairs(tbl26) do
            local ok, result = pcall(function()
                local response = game:HttpGet(v5, true)

                if type(response) ~= "string" or #response < 2000 then
                    error("bad body")
                end

                return v(response, "saveinstance")()
            end)

            if ok and type(result) == "function" then
                v4 = result
                return result
            end
        end

        return nil
    end

    local function fn38(arg)
        for i, v5 in ipairs({".rbxl", ".rbxlx", ".rbxm", ".rbxmx"}) do
            local ok, result = pcall(function()
                local flag = type(isfile) == "function" and isfile(arg .. v5)
                return flag
            end)

            if ok and result then
                return arg .. v5
            end
        end

        if type(listfiles) == "function" then
            local ok, result = pcall(listfiles, "")

            if ok and type(result) == "table" then
                for i, v5 in ipairs(result) do
                    local match = tostring(v5):gsub("\\", "/"):match("([^/]+)$")
                    local str3 = match or ""
                    if str3:sub(1, #arg) == arg and (str3:match("%.rbxl$") or str3:match("%.rbxlx$")) then
                        return str3
                    end
                end
            end
        end

        return nil
    end

    local function fn39(arg, arg2)
        if type(writefile) ~= "function" then
            return false, fn("err_nowrite")
        end
        local str3 = fn31(arg):gsub("%.rbxlx?$", "")

        pcall(function()
            for i, v5 in ipairs({".rbxl", ".rbxlx"}) do
                if isfile(str3 .. v5) then
                    delfile(str3 .. v5)
                end
            end
        end)

        local tbl27 = {
            FilePath = str3,
            mode = "optimized",
            noscripts = true,
            ShowStatus = false,
            SavePlayers = false,
            AvoidFileOverwrite = false,
        }

        local v5 = pairs
        local tbl28 = arg2 or {}

        for k, v6 in v5(tbl28) do
            tbl27[k] = v6
        end

        local tbl29 = {}

        local function fn40(arg3, arg4, arg5)
            if type(arg3) == "function" then
                local ok, result = pcall(arg3, tbl27)
                if not ok then
                    table.insert(tbl29, arg4 .. ": " .. tostring(result))
                    return nil
                end

                for i = 1, arg5 * 4 do
                    local v6 = fn38(str3)
                    if v6 then
                        return v6
                    end
                    task.wait(0.25)
                end

                table.insert(tbl29, arg4 .. ": no file")
                return nil
            end

            table.insert(tbl29, arg4 .. " n/a")
            return nil
        end

        local ussi = fn40(fn37(), "USSI", 3)
        if ussi then
            return true, ussi
        end

        if type(saveinstance) == "function" then
            local v6 = fn40(saveinstance, "saveinstance", 90)
            if v6 then
                return true, v6
            end
        end

        return false, table.concat(tbl29, " | ")
    end

    tbl13 = {
        instanceScript = function(arg, arg2)
            local tbl27 = arg2 or {}
            local v5 = tbl27
            local tbl28 = {}
            local tbl29 = {}
            local n3 = 0
            tbl28[#tbl28 + 1] = "local _o = {}"
            tbl28[#tbl28 + 1] = "local function _new(class, name, parent)"
            tbl28[#tbl28 + 1] = "    local ok, obj = pcall(Instance.new, class)"
            tbl28[#tbl28 + 1] = "    if not ok then return nil end"
            tbl28[#tbl28 + 1] = "    obj.Name = name"
            tbl28[#tbl28 + 1] = "    obj.Parent = parent"
            tbl28[#tbl28 + 1] = "    return obj"
            tbl28[#tbl28 + 1] = "end"
            tbl28[#tbl28 + 1] = ""

            local function fn40(arg3)
                local isScript = arg3:IsA("Script")
                local isLocalScript = isScript or arg3:IsA("LocalScript") or arg3:IsA("ModuleScript")
                return isLocalScript
            end

            local function fn41(arg3, arg4)
                n3 = n3 + 1
                local str3 = "_o[" .. n3 .. "]"
                tbl29[arg3] = str3

                if not arg4 then
                    local v6 = tbl29[arg3.Parent]
                    local str4 = v6 or "nil"
                    tbl28[#tbl28 + 1] = str3 .. " = _new(" .. fn27(arg3.ClassName) .. ", " .. fn27(arg3.Name) .. ", " .. str4 .. ")"

                    for i, v7 in ipairs(fn36(arg3, tbl29)) do
                        tbl28[#tbl28 + 1] = "pcall(function() " .. str3 .. "." .. v7 .. " end)"
                    end

                    if v5.decompile and fn40(arg3) and type(decompile) == "function" then
                        local ok, result = pcall(decompile, arg3)

                        if ok and type(result) == "string" and result ~= "" then
                            tbl28[#tbl28 + 1] = "pcall(function() " .. str3 .. ".Source = " .. fn35(result) .. " end)"
                        end
                    end

                    return
                end

                local rootExpr = v5.rootExpr
                local v6 = rootExpr and v5.rootExpr(arg3)
                local n4 = #tbl28 + 1
                local str4 = v6 or "game:GetService(" .. fn27(arg3.ClassName) .. ")"
                tbl28[n4] = str3 .. " = " .. str4
            end

            local fn42

            fn42 = function(arg3)
                pcall(function()
                    local children = arg3:GetChildren()

                    table.sort(children, function(arg4, arg5)
                        local flag = arg4.Name < arg5.Name
                        return flag
                    end)

                    for i, child in ipairs(children) do
                        if not v5.skipScripts or not fn40(child) then
                            fn41(child, false)

                            if n3 % 300 == 0 then
                                task.wait()
                            end

                            fn42(child)
                        end
                    end
                end)
            end

            for i, v6 in ipairs(arg) do
                fn41(v6, true)
                fn42(v6)
            end

            tbl28[#tbl28 + 1] = ""
            tbl28[#tbl28 + 1] = "return _o"
            return table.concat(tbl28, "\n")
        end,
        scripts = function(arg, arg2)
            local tbl27 = arg2 or {}
            local v5 = tbl27
            local flag = v5.LocalScript ~= false
            local flag2 = v5.ModuleScript ~= false
            local fileName = v5.FileName
            local str3 = fileName or "ClientScripts"
            local v6 = fn31(str3)
            local str4 = v6

            if v6 == "" then
                str4 = "ClientScripts"
            end

            local v7 = fn33(arg, function(arg3)
                local isLocalScript = flag and arg3:IsA("LocalScript") or flag2 and arg3:IsA("ModuleScript") or v5.Script == true and arg3:IsA("Script")
                return isLocalScript
            end)

            if type(writefile) ~= "function" then
                return {
                    ok = false,
                    error = fn("err_nowrite"),
                    count = 0,
                    readable = 0,
                    unavailable = 0,
                }
            end

            if not tbl3.ensureFolder(tbl.Scripts) then
                return {
                    ok = false,
                    error = fn("err_folder", tbl.Scripts),
                    count = 0,
                    readable = 0,
                    unavailable = 0,
                }
            end

            local tbl28 = {}
            local tbl29 = {}
            local readable = 0
            local unavailable = 0

            for i, v8 in ipairs(v7) do
                if v5.onProgress then
                    pcall(v5.onProgress, i, #v7)
                end

                if i % 8 == 0 then
                    task.wait()
                end

                local v9, v10 = fn32(v8)
                local v11 = fn5(v8, true)
                table.insert(tbl28, v8.ClassName .. " | " .. v11 .. " | " .. v10)

                if v9 then
                    readable = readable + 1
                    table.insert(tbl29, "-- " .. v8.ClassName .. " | " .. v11 .. " | " .. v10)
                    table.insert(tbl29, v9)
                    table.insert(tbl29, "")
                else
                    unavailable = unavailable + 1
                    table.insert(tbl29, "-- " .. v8.ClassName .. " | " .. v11)
                    table.insert(tbl29, "-- SOURCE_UNAVAILABLE")
                    table.insert(tbl29, "")
                end
            end

            local tbl30 = {
                "NC HUB SCRIPT DUMP",
                "PlaceId: " .. game.PlaceId,
                "Total: " .. #v7,
                "Readable: " .. readable,
                "Unavailable: " .. unavailable,
                "WriteFailed: 0",
                "",
            }

            for i, v8 in ipairs(tbl28) do
                table.insert(tbl30, v8)
            end

            local manifest = tbl.Dumps .. "/" .. str4 .. "_Manifest_" .. game.PlaceId .. ".txt"
            local code = tbl.Dumps .. "/" .. str4 .. "_Code_" .. game.PlaceId .. ".lua"
            local v8 = fn34(manifest, table.concat(tbl30, "\n"))
            local v9 = fn34(code, table.concat(tbl29, "\n"))
            local tbl31 = {}
            local v10 = v8 and v9
            tbl31.ok = v10
            tbl31.count = #v7
            tbl31.readable = readable
            tbl31.unavailable = unavailable
            tbl31.manifest = manifest
            tbl31.code = code
            local errFiles = v8 and v9 and nil or fn("err_files")
            tbl31.error = errFiles
            return tbl31
        end,
        client = function(arg, arg2, arg3)
            if type(writefile) ~= "function" then
                return {
                    ok = false,
                    error = fn("err_nowrite"),
                    total = 0,
                    readable = 0,
                    unavailable = 0,
                }
            end

            local tbl27 = {}
            local tbl28 = {}

            local function fn40(arg4)
                if typeof(arg4) ~= "Instance" or tbl28[arg4] then
                    return
                end
                tbl28[arg4] = true
                table.insert(tbl27, arg4)
            end

            fn40(localPlayer:FindFirstChildOfClass("PlayerGui"))
            fn40(localPlayer:FindFirstChild("PlayerScripts"))
            fn40(localPlayer.Character)
            fn40(localPlayer:FindFirstChildOfClass("Backpack"))

            pcall(function()
                fn40(game:GetService("ReplicatedFirst"))
            end)

            pcall(function()
                fn40(game:GetService("ReplicatedStorage"))
            end)

            local v5 = fn33(tbl27, function(arg4)
                if not arg4:IsA("LocalScript") then
                    local isModuleScript = arg2 and arg4:IsA("ModuleScript")
                    return isModuleScript
                end
                local flag = false

                pcall(function()
                    flag = arg4.Disabled
                end)

                local flag2

                if flag then
                    flag2 = false
                else
                    flag2 = true
                end

                return flag2
            end)

            if not tbl3.ensureFolder(tbl.Client) then
                return {
                    ok = false,
                    error = fn("err_folder", tbl.Client),
                    total = #v5,
                    readable = 0,
                    unavailable = 0,
                }
            end

            local str3 = arg or "ClientRuntime"
            local v6 = fn31(str3)
            local str4 = v6

            if v6 == "" then
                str4 = "ClientRuntime"
            end

            local tbl29 = {}
            local tbl30 = {}
            local readable = 0
            local unavailable = 0
            table.insert(tbl29, "NC HUB CLIENT RUNTIME DUMP")
            table.insert(tbl29, "PlaceId: " .. game.PlaceId)
            table.insert(tbl29, "Total: " .. #v5)
            table.insert(tbl29, "")

            for i, v7 in ipairs(v5) do
                if arg3 then
                    pcall(arg3, i, #v5)
                end

                if i % 8 == 0 then
                    task.wait()
                end

                local v8, v9 = fn32(v7)
                local v10 = fn5(v7, true)
                table.insert(tbl29, v7.ClassName .. " | " .. v10 .. " | " .. v9)

                if v8 then
                    readable = readable + 1
                    table.insert(tbl30, "-- " .. v7.ClassName .. " | " .. v10 .. " | " .. v9)
                    table.insert(tbl30, v8)
                    table.insert(tbl30, "")
                else
                    unavailable = unavailable + 1
                    table.insert(tbl30, "-- " .. v7.ClassName .. " | " .. v10)
                    table.insert(tbl30, "-- SOURCE_UNAVAILABLE")
                    table.insert(tbl30, "")
                end
            end

            local manifest = tbl.Client .. "/" .. str4 .. "_Manifest_" .. game.PlaceId .. ".txt"
            local code = tbl.Client .. "/" .. str4 .. "_Code_" .. game.PlaceId .. ".lua"
            local v7 = fn34(manifest, table.concat(tbl29, "\n"))
            local v8 = fn34(code, table.concat(tbl30, "\n"))
            local tbl31 = {}
            local v9 = v7 and v8
            tbl31.ok = v9
            tbl31.total = #v5
            tbl31.readable = readable
            tbl31.unavailable = unavailable
            tbl31.manifest = manifest
            tbl31.code = code
            local errFiles = v7 and v8 and nil or fn("err_files")
            tbl31.error = errFiles
            return tbl31
        end,
        remotes = function(arg, arg2)
            local tbl27 = arg2 or {}
            local v5 = tbl27
            local fileName = v5.FileName
            local str3 = fileName or "RemoteDump"
            local v6 = fn31(str3)
            local str4 = v6

            if v6 == "" then
                str4 = "RemoteDump"
            end

            local v7 = fn33(arg, function(arg3)
                local isRemoteEvent = v5.RemoteEvent ~= false and arg3:IsA("RemoteEvent") or v5.RemoteFunction ~= false and arg3:IsA("RemoteFunction")
                return isRemoteEvent
            end)

            if type(writefile) ~= "function" then
                return {ok = false, error = fn("err_nowrite"), remotes = 0}
            end

            if not tbl3.ensureFolder(tbl.Dumps) then
                return {
                    ok = false,
                    error = fn("err_folder", tbl.Dumps),
                    remotes = 0,
                }
            end

            local tbl28 = {
                "NC HUB REMOTE DUMP",
                "PlaceId: " .. game.PlaceId,
                "Total: " .. #v7,
                "",
            }

            local tbl29 = {
                "-- NC HUB REMOTE DUMP | PlaceId " .. game.PlaceId,
                "local _try = function(f) local ok, v = pcall(f) return ok and v or nil end",
                "local Remotes = {}",
                "",
            }

            for i, v8 in ipairs(v7) do
                local v9 = fn5(v8, true)
                table.insert(tbl28, v8.ClassName .. " | " .. v9)
                table.insert(tbl29, "Remotes[" .. i .. "] = {ClassName = " .. fn27(v8.ClassName) .. ", Path = " .. fn27(v9) .. ", Instance = _try(function() return " .. v9 .. " end)}")
            end

            table.insert(tbl29, "")
            table.insert(tbl29, "return Remotes")
            local txt = tbl.Dumps .. "/" .. str4 .. "_" .. game.PlaceId .. ".txt"
            local code = tbl.Dumps .. "/" .. str4 .. "_" .. game.PlaceId .. ".lua"
            local v8 = fn34(txt, table.concat(tbl28, "\n"))
            local v9 = fn34(code, table.concat(tbl29, "\n"))
            local tbl30 = {}
            local v10 = v8 and v9
            tbl30.ok = v10
            tbl30.remotes = #v7
            tbl30.txt = txt
            tbl30.code = code
            local errFiles = v8 and v9 and nil or fn("err_files")
            tbl30.error = errFiles
            return tbl30
        end,
        mapRbxl = function(arg)
            local v5 = fn31(arg)
            local str3 = v5

            if v5 == "" then
                str3 = "DumpedMap"
            end

            return fn39(str3 .. "_Map_" .. game.PlaceId)
        end,
        rbxl = fn39,
        waitForFile = function(arg, arg2)
            local now = os.clock()

            while true do
                local ok, result = pcall(function()
                    local flag = type(isfile) == "function" and isfile(arg) or false
                    return flag
                end)

                if ok and result then
                    break
                end
                task.wait(0.25)
                local n3 = os.clock() - now
                local n4 = arg2 or 10
                if n4 <= n3 then
                    return false
                end
            end

            return true
        end,
        safe = fn31,
        readSource = fn32,
        SourceCache = obj4,
    }
end

local function fn10(arg)
    local tbl14 = {}

    for match in (arg .. "\n"):gmatch("(.-)\r?\n") do
        tbl14[#tbl14 + 1] = match
    end

    return tbl14
end

local function fn11(arg)
    local tbl14 = {}
    local parent = arg

    while parent and parent ~= game do
        table.insert(tbl14, 1, parent.Name)
        parent = parent.Parent
    end

    return tbl14
end

local function fn12(arg)
    local v3 = game
    local v4 = ipairs
    local tbl14 = arg or {}

    for k, v5 in v4(tbl14) do
        local v6 = nil

        if k == 1 then
            pcall(function()
                local v7 = game:FindFirstChild(v5)
                local service = v7 or game:GetService(v5)
                v6 = service
            end)
        else
            v6 = v3:FindFirstChild(v5)
        end

        if not v6 then
            return nil
        end
        v3 = v6
    end

    local flag = v3 ~= game and v3 or nil
    return flag
end

local tbl14 = {
    entries = {},
    running = false,
    cancel = false,
    done = 0,
    total = 0,
    failed = 0,
    lines = 0,
    onProgress = nil,
    collect = function(arg)
        local tbl14 = {}
        local tbl15 = {}

        local function fn13(arg2)
            if tbl15[arg2] then
                return
            end

            local ok, result = pcall(function()
                local isLocalScript = arg2:IsA("LocalScript")
                local isModuleScript = isLocalScript or arg and arg2:IsA("ModuleScript")

                if not isModuleScript then
                    local isScript = arg2:IsA("Script")
                    isModuleScript = isScript and arg2.RunContext == Enum.RunContext.Client
                end

                return isModuleScript
            end)

            if ok and result then
                tbl15[arg2] = true
                tbl14[#tbl14 + 1] = arg2
            end
        end

        if type(getscripts) == "function" then
            pcall(function()
                for i, v3 in ipairs(getscripts()) do
                    fn13(v3)
                end
            end)
        end

        if arg and type(getloadedmodules) == "function" then
            pcall(function()
                for i, v3 in ipairs(getloadedmodules()) do
                    fn13(v3)
                end
            end)
        end

        local tbl16 = {
            localPlayer:FindFirstChildOfClass("PlayerGui"),
            localPlayer:FindFirstChild("PlayerScripts"),
            localPlayer.Character,
            localPlayer:FindFirstChildOfClass("Backpack"),
        }

        for i, v3 in ipairs({
            "ReplicatedFirst",
            "ReplicatedStorage",
            "StarterPlayer",
            "StarterGui",
        }) do
            pcall(function()
                table.insert(tbl16, game:GetService(v3))
            end)
        end

        for i, v3 in ipairs(tbl16) do
            if v3 then
                pcall(function()
                    for i2, descendant in ipairs(v3:GetDescendants()) do
                        fn13(descendant)
                    end
                end)
            end
        end

        return tbl14
    end,
}

local function fn13()
    return tbl.Root .. "/ScriptIndex_" .. game.PlaceId .. ".json"
end

tbl14.saveCache = function()
    if #tbl14.entries == 0 then
        return false
    end
    tbl3.ensureFolder(tbl.Root)
    local tbl15 = {}

    for i, entry in ipairs(tbl14.entries) do
        tbl15[#tbl15 + 1] = {
            p = entry.parts,
            c = entry.class,
            s = table.concat(entry.lines, "\n"),
        }
    end

    local ok, result = pcall(function()
        return HttpService:JSONEncode(tbl15)
    end)

    local flag = ok and tbl3.write(fn13(), result) == true
    return flag
end

tbl14.loadCache = function()
    local ok, result = pcall(function()
        if isfile and readfile and isfile(fn13()) then
            return HttpService:JSONDecode(readfile(fn13()))
        end
        return nil
    end)

    if not ok or type(result) ~= "table" then
        return false
    end
    local entries = {}
    local lines = 0

    for i, v3 in ipairs(result) do
        local v4 = fn12(v3.p)
        local s = v3.s
        local str2 = s or ""
        local v5 = fn10(str2)
        lines = lines + #v5
        local n = #entries + 1
        local tbl15 = {inst = v4, parts = v3.p}
        local v6 = v3.p[#v3.p]
        local name = v6 or "?"
        tbl15.name = name
        tbl15.class = v3.c
        tbl15.lines = v5
        entries[n] = tbl15

        if v4 then
            tbl13.SourceCache[v4] = {v3.s, "cache"}
        end

        if i % 10 == 0 then
            task.wait()
        end
    end

    tbl14.entries = entries
    tbl14.lines = lines
    tbl14.done = #entries
    tbl14.total = #entries
    tbl14.failed = 0
    return true
end

tbl14.clear = function()
    tbl14.cancel = true
    tbl14.entries = {}
    tbl14.lines = 0
    tbl14.done = 0
    tbl14.total = 0
    tbl14.failed = 0

    pcall(function()
        if delfile and isfile(fn13()) then
            delfile(fn13())
        end
    end)
end

tbl14.build = function(arg, arg2)
    if tbl14.running then
        return false
    end

    if type(decompile) ~= "function" then
        return false, "nodecompile"
    end
    tbl14.running = true
    tbl14.cancel = false

    task.spawn(function()
        local v3 = tbl14.collect(arg)
        local entries = {}
        local lines = 0
        tbl14.done = 0
        tbl14.total = #v3
        tbl14.failed = 0

        for i, v4 in ipairs(v3) do
            if tbl14.cancel then
                break
            end
            local v5 = tbl13.readSource(v4)

            if v5 then
                local v6 = fn10(v5)
                lines = lines + #v6
                local ok, result = pcall(fn11, v4)
                local n = #entries + 1
                local tbl15 = {inst = v4}
                local v7 = ok and result

                if not v7 then
                    local tbl16 = {}
                    v7 = tbl16
                    tbl16[1] = v4.Name
                end

                tbl15.parts = v7
                tbl15.name = v4.Name
                tbl15.class = v4.ClassName
                tbl15.lines = v6
                entries[n] = tbl15
            else
                tbl14.failed = tbl14.failed + 1
            end

            tbl14.done = i
            tbl14.entries = entries
            tbl14.lines = lines

            if tbl14.onProgress then
                pcall(tbl14.onProgress)
            end

            task.wait()
        end

        tbl14.running = false

        if arg2 and not tbl14.cancel then
            tbl14.saveCache()
        end

        if tbl14.onProgress then
            pcall(tbl14.onProgress, true)
        end
    end)

    return true
end

local function fn14(arg)
    return arg:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
end

tbl14.find = function(arg, arg2)
    local tbl15 = arg2 or {}
    local v3 = tbl15
    local tbl16 = {}
    local n = 0
    if arg == nil or arg == "" then
        return tbl16, 0
    end
    local matchCase = v3.matchCase
    local str2 = matchCase and arg or arg:lower()
    local wholeWord = v3.wholeWord
    local str3 = wholeWord and "%f[%w_]" .. fn14(str2) .. "%f[^%w_]" or nil
    local n2 = 0
    local v4, v5, v6 = ipairs(tbl14.entries)
    local v7 = v6
    local v8 = v4
    local v9 = v5

    while true do
        local v10, v11 = v8(v9, v7)
        if v10 == nil then
            break
        end

        for i, line in ipairs(v11.lines) do
            local matchCase2 = v3.matchCase
            local str4 = matchCase2 and line or line:lower()
            local pos

            if str3 then
                pos = str4:find(str3)
            else
                pos = str4:find(str2, 1, true)
            end

            if pos then
                n = n + 1
                local n3 = #tbl16
                local limit = v3.limit
                local n4 = limit or 300

                if n3 < n4 then
                    tbl16[#tbl16 + 1] = {entry = v11, line = i, text = line}
                end
            end

            local n3 = n2 + 1
            n2 = n3

            if n3 % 4000 == 0 then
                task.wait()
            end
        end

        v7 = v10
    end

    return tbl16, n
end

tbl14.context = function(arg, arg2)
    local lines = arg.entry.lines
    local tbl15 = {}
    local max = math.max
    local line = arg.line
    local n = arg2 or 2
    local v3 = max(1, line - n)
    local min = math.min
    local n2 = #lines
    local line2 = arg.line
    local n3 = arg2 or 2

    for i = v3, min(n2, line2 + n3) do
        local str2 = lines[i]:gsub("^%s+", "")
        local str3 = str2

        if #str2 > 90 then
            str3 = str2:sub(1, 87) .. "..."
        end

        local n4 = #tbl15 + 1
        local str4 = i == arg.line and "→ " or "   "
        tbl15[n4] = str4 .. i .. "  " .. str3
    end

    return table.concat(tbl15, "\n")
end

tbl4.onUnload(function()
    tbl14.cancel = true
end)

local tbl15 = {
    Gui = nil,
    Selected = nil,
    Picking = false,
    Live = true,
    Expanded = setmetatable({}, {__mode = "k"}),
    Watchers = {},
    Highlights = setmetatable({}, {__mode = "k"}),
    Query = "",
    Filter = "All",
    onClose = nil,
    onSelect = nil,
    onLog = nil,
}

local tbl16 = {
    "Workspace",
    "Players",
    "Lighting",
    "MaterialService",
    "ReplicatedFirst",
    "ReplicatedStorage",
    "ServerScriptService",
    "ServerStorage",
    "StarterGui",
    "StarterPack",
    "StarterPlayer",
    "Teams",
    "SoundService",
    "Chat",
    "TextChatService",
    "LocalizationService",
    "InsertService",
}

local tbl17 = {
    "Name",
    "ClassName",
    "Parent",
    "Archivable",
    "Value",
    "Text",
    "Visible",
    "Enabled",
    "Disabled",
    "Position",
    "Size",
    "CFrame",
    "Orientation",
    "Color",
    "BrickColor",
    "Material",
    "Transparency",
    "Reflectance",
    "Anchored",
    "CanCollide",
    "CanTouch",
    "CanQuery",
    "Massless",
    "Shape",
    "MeshId",
    "TextureID",
    "TextureId",
    "Image",
    "ImageColor3",
    "ImageTransparency",
    "BackgroundColor3",
    "BackgroundTransparency",
    "TextColor3",
    "TextSize",
    "Font",
    "ZIndex",
    "LayoutOrder",
    "AnchorPoint",
    "SoundId",
    "Volume",
    "PlaybackSpeed",
    "Looped",
    "Playing",
    "TimePosition",
    "Health",
    "MaxHealth",
    "WalkSpeed",
    "JumpPower",
    "JumpHeight",
    "DisplayName",
    "UserId",
    "AccountAge",
    "Team",
    "TeamColor",
    "PrimaryPart",
    "Brightness",
    "ClockTime",
    "FogEnd",
    "FogStart",
    "Ambient",
    "OutdoorAmbient",
    "FieldOfView",
    "CameraType",
    "CameraSubject",
}

local tbl18 = {
    {"All", "chip_all"},
    {"Parts", "chip_parts"},
    {"Models", "chip_models"},
    {"Scripts", "chip_scripts"},
    {"Remotes", "chip_remotes"},
    {"GUI", "chip_gui"},
}

local tbl19 = {
    reg = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Regular),
    med = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
    semi = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold),
    bold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
    mono = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Regular),
}

local tbl20 = {
    string = Color3.fromRGB(134, 239, 172),
    number = Color3.fromRGB(147, 197, 253),
    boolean = tbl2.accent,
    EnumItem = Color3.fromRGB(253, 186, 116),
    Instance = tbl2.accent,
}

local function fn15(arg, arg2)
    local instance = Instance.new(arg)
    local v3 = nil
    local v4 = pairs
    local tbl21 = arg2 or {}

    for k, v5 in v4(tbl21) do
        if k == "Parent" then
            v3 = v5
        else
            instance[k] = v5
        end
    end

    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
    end

    if v3 then
        instance.Parent = v3
    end

    return instance
end

local function fn16(parent, arg)
    local tbl21 = {}
    local udim = UDim.new
    local n = arg or 8
    tbl21.CornerRadius = udim(0, n)
    tbl21.Parent = parent
    return fn15("UICorner", tbl21)
end

local function fn17(parent, arg, arg2)
    local tbl21 = {}
    local line = arg or tbl2.line
    tbl21.Color = line
    local transparency = arg2 or 0
    tbl21.Transparency = transparency
    tbl21.Thickness = 1
    tbl21.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    tbl21.Parent = parent
    return fn15("UIStroke", tbl21)
end

local function fn18(parent, arg, arg2, arg3, arg4)
    local tbl21 = {}
    local udim = UDim.new
    local n = arg or 0
    tbl21.PaddingLeft = udim(0, n)
    local udim2 = UDim.new
    local n2 = arg2 or arg or 0
    tbl21.PaddingRight = udim2(0, n2)
    local udim3 = UDim.new
    local n3 = arg3 or 0
    tbl21.PaddingTop = udim3(0, n3)
    local udim4 = UDim.new
    local n4 = arg4 or arg3 or 0
    tbl21.PaddingBottom = udim4(0, n4)
    tbl21.Parent = parent
    return fn15("UIPadding", tbl21)
end

local tbl21 = {
    database = "package",
    monitor = "search",
    highlighter = "sparkle",
    ["radio-tower"] = "wifi",
    radio = "wifi",
    crosshair = "map-pin",
    ["refresh-cw"] = "repeat",
    boxes = "package",
    ["file-code"] = "code",
    ["folder-open"] = "layers",
    ["circle-dot"] = "gem",
    square = "gem",
    navigation = "send",
    clipboard = "copy",
    loader = "timer",
    shuffle = "repeat",
    power = "zap",
    languages = "globe",
    ["check-check"] = "check",
    ["folder-tree"] = "layers",
    ["file-braces"] = "code",
    ["mouse-pointer-2"] = "map-pin",
    move = "gauge",
    sun = "sparkle",
    house = "home",
    ["settings-2"] = "settings",
    ["user-cog"] = "user",
    ["log-out"] = "log-in",
    ["circle-x"] = "x",
    ["list-checks"] = "check",
    ["monitor-play"] = "search",
    filter = "sliders-horizontal",
    server = "globe",
    eye = "search",
    lightbulb = "sparkle",
    trash = "trash-2",
    cpu = "gauge",
}

local fn19 = nil

local tbl22 = {
    radio = 10734931596,
    ["radio-tower"] = 10734931596,
    crosshair = 10709818534,
    ["refresh-cw"] = 10734933222,
    boxes = 10709782582,
    ["file-code"] = 10723356507,
    ["folder-open"] = 10723386277,
    folder = 10723387563,
    ["circle-dot"] = 10709797837,
    square = 10734965702,
    navigation = 10734906744,
    clipboard = 10709799288,
    loader = 10723434070,
    shuffle = 10734953451,
    power = 10734930466,
    languages = 10723417703,
    monitor = 10734896881,
    ["folder-tree"] = 10723387085,
    ["mouse-pointer-2"] = 10734898194,
    move = 10734900011,
    sun = 10734974297,
    ["settings-2"] = 10734950020,
    network = 10734906975,
    box = 10709782497,
    activity = 10709752035,
    x = 10747384394,
    minus = 10734896206,
    ["maximize-2"] = 10734886496,
    layers = 10723424505,
    ["code-2"] = 10709807111,
    ["terminal-square"] = 10734981995,
    eye = 10723346959,
    lock = 10723434711,
    ["chevron-up"] = 10709791523,
    ["chevron-down"] = 10709790948,
    ["chevron-right"] = 10709791437,
    ["rotate-cw"] = 10734940654,
    ["trash-2"] = 10747362241,
    copy = 10709812159,
    play = 10734923549,
    search = 10734943674,
    ["message-circle"] = 10734888000,
    ["map-pin"] = 10734886004,
    database = 10709818996,
    highlighter = 10723407192,
    package = 10734909540,
    send = 10734943902,
    link = 10723426722,
    users = 10747373426,
    user = 10747373176,
    globe = 10723404337,
    ["music-2"] = 10734900215,
    palette = 10734910430,
    info = 10723415903,
    save = 10734941499,
    terminal = 10734982144,
    code = 10709810463,
    ["sliders-horizontal"] = 10734963191,
    ["log-in"] = 10723434830,
    pin = 10734922324,
    ["repeat"] = 10734933966,
    ["layout-dashboard"] = 10723424646,
    ["arrow-right"] = 10709768347,
    check = 10709790644,
    ["circle-check"] = 10709790387,
    gauge = 10723395708,
    swords = 10734975692,
    settings = 10734950309,
    home = 10723407389,
    wifi = 10747382504,
    map = 10734886202,
    bell = 10709775704,
    ["file-text"] = 10723367380,
    hash = 10723405975,
    filter = 10723375128,
    cpu = 10709813383,
    ["git-branch"] = 10723396676,
    maximize = 10734886735,
    list = 10723433811,
    scroll = 10734943448,
    ["radio-receiver"] = 10734931402,
    cast = 10709790097,
    signal = 10734961133,
    ghost = 10723396107,
    star = 10734966248,
    lightbulb = 10723425852,
    flame = 10723376114,
}

local function fn20(arg, arg2)
    local v3 = tbl22[arg2]
    local v4 = v3

    if not v3 then
        local v5 = tbl21[arg2]
        local str2 = v5 or ""
        v4 = tbl22[str2]
    end

    if not v4 then
        local icons = v2.Icons
        local v5 = icons

        if icons then
            local icons2 = v2.Icons
            local v6 = tbl21[arg2]
            local v7 = v6 or arg2
            v5 = icons2[v7]
        end

        if not v5 then
            arg.Image = ""
            return false
        end
        arg.Image = "rbxassetid://" .. tostring(v5[1])
        arg.ImageRectOffset = Vector2.new(v5[2][1], v5[2][2])
        arg.ImageRectSize = Vector2.new(48, 48)
        return true
    end

    arg.Image = "rbxassetid://" .. v4
    local vector2 = Vector2.zero
    arg.ImageRectOffset = Vector2.zero
    arg.ImageRectSize = vector2
    return true
end

local tbl23 = {
    Accessory = 32,
    AccessoryDescription = 104,
    Accoutrement = 32,
    Actor = 113,
    AdGui = 145,
    AdPlacement = 0,
    AdPortal = 146,
    AlignOrientation = 100,
    AlignPosition = 99,
    AngularVelocity = 103,
    Animation = 60,
    AnimationController = 60,
    AnimationPlayer = 60,
    AnimationTrack = 60,
    Animator = 60,
    ArcHandles = 56,
    Atmosphere = 28,
    Attachment = 81,
    AudioAnalyzer = 11,
    AudioChannelMixer = 11,
    AudioChannelSplitter = 11,
    AudioChorus = 11,
    AudioCompressor = 11,
    AudioDeviceInput = 11,
    AudioDeviceOutput = 11,
    AudioDistortion = 11,
    AudioEcho = 11,
    AudioEmitter = 11,
    AudioEqualizer = 11,
    AudioFDNReverb = 11,
    AudioFader = 11,
    AudioFilter = 11,
    AudioFlanger = 11,
    AudioGate = 11,
    AudioLimiter = 11,
    AudioListener = 11,
    AudioPitchShifter = 11,
    AudioPlayer = 11,
    AudioRecorder = 11,
    AudioReverb = 11,
    AudioSpeechToText = 11,
    AudioStreamReader = 11,
    AudioStreamWriter = 11,
    AudioTextToSpeech = 11,
    AudioTremolo = 11,
    AudioWindSynthesizer = 11,
    AuroraScript = 76,
    Backpack = 20,
    BallSocketConstraint = 86,
    Beam = 96,
    BillboardGui = 64,
    BindableEvent = 67,
    BindableFunction = 66,
    BlockMesh = 8,
    BloomEffect = 83,
    BlurEffect = 83,
    BodyAngularVelocity = 14,
    BodyForce = 14,
    BodyGyro = 14,
    BodyPartDescription = 104,
    BodyPosition = 14,
    BodyThrust = 14,
    BodyVelocity = 14,
    Bone = 114,
    BoolValue = 4,
    BoxHandleAdornment = 111,
    BrickColorValue = 4,
    CFrameValue = 4,
    Camera = 5,
    CanvasGroup = 48,
    ChannelTabsConfiguration = 141,
    CharacterMesh = 60,
    Chat = 33,
    ChatInputBarConfiguration = 142,
    ChatService = 33,
    ChatWindowConfiguration = 141,
    ChorusSoundEffect = 84,
    ClickDetector = 41,
    Clouds = 28,
    Color3Value = 4,
    ColorCorrectionEffect = 83,
    ColorGradingEffect = 83,
    CompressorSoundEffect = 84,
    ConeHandleAdornment = 110,
    Configuration = 58,
    Constraint = 86,
    CoreGui = 46,
    CorePackages = 20,
    CornerWedgePart = 1,
    CustomEvent = 4,
    CustomEventReceiver = 4,
    CylinderHandleAdornment = 109,
    CylinderMesh = 8,
    CylindricalConstraint = 95,
    Debris = 30,
    Decal = 7,
    DepthOfFieldEffect = 83,
    Dialog = 62,
    DialogChoice = 63,
    DistortionSoundEffect = 84,
    DoubleConstrainedValue = 4,
    DragDetector = 41,
    EchoSoundEffect = 84,
    EqualizerSoundEffect = 84,
    Explosion = 36,
    FaceControls = 129,
    Fire = 61,
    Flag = 38,
    FlagStand = 39,
    FlangeSoundEffect = 84,
    FloorWire = 4,
    Folder = 77,
    FollowRotationBoneBehavior = 53,
    FollowTwistBoneBehavior = 53,
    ForceField = 37,
    Frame = 48,
    GeneratedFolder = 77,
    GuiButton = 52,
    GuiMain = 47,
    HandRigDescription = 53,
    Handles = 53,
    Hat = 45,
    Highlight = 133,
    HingeConstraint = 87,
    Hint = 33,
    HopperBin = 22,
    Humanoid = 9,
    HumanoidDescription = 104,
    HumanoidRigDescription = 53,
    IKControl = 53,
    ImageButton = 52,
    ImageHandleAdornment = 108,
    ImageLabel = 49,
    IntConstrainedValue = 4,
    IntValue = 4,
    JointInstance = 34,
    Keyframe = 60,
    KeyframeMarker = 60,
    Light = 13,
    Lighting = 13,
    LineForce = 101,
    LineHandleAdornment = 107,
    LinearVelocity = 132,
    LocalScript = 18,
    LocalizationService = 92,
    LocalizationTable = 97,
    MakeupDescription = 104,
    MarketplaceService = 46,
    MaterialService = 131,
    MaterialVariant = 130,
    MeshPart = 73,
    Message = 33,
    Model = 2,
    ModuleScript = 76,
    Motor6D = 106,
    NegateOperation = 72,
    NetworkClient = 16,
    NetworkReplicator = 29,
    NetworkServer = 15,
    NoCollisionConstraint = 105,
    NumberPose = 60,
    NumberValue = 4,
    ObjectValue = 4,
    PackageLink = 98,
    Pants = 44,
    ParallelRampPart = 1,
    Part = 1,
    PartPairLasso = 57,
    ParticleEmitter = 80,
    ParticleEmitter2D = 80,
    PathfindingLink = 137,
    PathfindingModifier = 128,
    PitchShiftSoundEffect = 84,
    Plane = 134,
    PlaneConstraint = 134,
    Platform = 35,
    PlatformLibraries = 46,
    Player = 12,
    PlayerGui = 46,
    PlayerScripts = 78,
    Players = 21,
    Plugin = 86,
    PluginDebugService = 46,
    PluginGuiService = 46,
    PointLight = 13,
    Pose = 60,
    PoseBase = 60,
    Preloaded = 70,
    PrismPart = 1,
    PrismaticConstraint = 88,
    ProximityPrompt = 124,
    PyramidHandleAdornment = 0,
    PyramidPart = 1,
    RayValue = 4,
    RemoteEvent = 75,
    RemoteFunction = 74,
    RenderingTest = 5,
    ReplicatedFirst = 70,
    ReplicatedStorage = 70,
    ReverbSoundEffect = 84,
    RightAngleRampPart = 1,
    RigidConstraint = 135,
    RobloxPluginGuiService = 46,
    RocketPropulsion = 14,
    RodConstraint = 90,
    RopeConstraint = 89,
    ScreenGui = 47,
    Script = 6,
    ScrollingFrame = 48,
    Seat = 35,
    SelectionBox = 54,
    SelectionPartLasso = 57,
    SelectionPointLasso = 57,
    SelectionSphere = 54,
    ServerScriptService = 71,
    ServerStorage = 69,
    SessionStorage = 77,
    Shirt = 43,
    ShirtGraphic = 40,
    SkateboardPlatform = 35,
    Sky = 28,
    SlidingBallConstraint = 88,
    Smoke = 59,
    Snap = 34,
    Sound = 11,
    SoundGroup = 85,
    SoundService = 31,
    Sparkles = 42,
    SpawnLocation = 25,
    SpecialMesh = 8,
    SphereHandleAdornment = 112,
    SpotLight = 13,
    SpringConstraint = 91,
    StandalonePluginScripts = 78,
    StarterCharacterScripts = 78,
    StarterGear = 20,
    StarterGui = 46,
    StarterPack = 20,
    StarterPlayer = 79,
    StarterPlayerScripts = 78,
    Status = 2,
    StringValue = 4,
    SunRaysEffect = 83,
    SurfaceAppearance = 10,
    SurfaceGui = 64,
    SurfaceGuiBase = 64,
    SurfaceLight = 13,
    SurfaceSelection = 55,
    Team = 24,
    Teams = 23,
    Terrain = 65,
    TerrainDetail = 144,
    TerrainRegion = 65,
    TestService = 68,
    TextBox = 51,
    TextButton = 51,
    TextChannel = 140,
    TextChatCommand = 138,
    TextChatService = 143,
    TextDocument = 6,
    TextLabel = 50,
    TextSource = 139,
    Texture = 10,
    Tool = 17,
    Torque = 103,
    TorsionSpringConstraint = 125,
    TouchTransmitter = 37,
    Trail = 93,
    TremoloSoundEffect = 84,
    TrussPart = 1,
    UIAspectRatioConstraint = 26,
    UIBlur = 26,
    UICorner = 26,
    UIDragDetector = 41,
    UIFlexItem = 26,
    UIGradient = 26,
    UIGridLayout = 26,
    UIListLayout = 26,
    UIPadding = 26,
    UIPageLayout = 26,
    UIScale = 26,
    UIShadow = 26,
    UISizeConstraint = 26,
    UIStroke = 26,
    UITableLayout = 26,
    UITextSizeConstraint = 26,
    UnionOperation = 73,
    UniversalConstraint = 123,
    UnreliableRemoteEvent = 75,
    ValueBase = 4,
    Vector3Value = 4,
    VectorForce = 102,
    VehicleSeat = 35,
    VideoDisplay = 11,
    VideoFrame = 120,
    VideoPlayer = 11,
    ViewportFrame = 52,
    VoiceChatService = 136,
    WedgePart = 1,
    Weld = 34,
    WeldConstraint = 94,
    Wire = 11,
    WireframeHandleAdornment = 113,
    Workspace = 19,
    WorldModel = 19,
    WrapDeformer = 127,
    WrapLayer = 126,
    WrapTarget = 127,
}

local tbl24 = {
    "BasePart",
    "GuiButton",
    "GuiLabel",
    "GuiObject",
    "LayerCollector",
    "ValueBase",
    "LuaSourceContainer",
    "Light",
    "Constraint",
    "JointInstance",
    "BodyMover",
    "FaceInstance",
    "DataModelMesh",
    "Accoutrement",
    "BackpackItem",
    "PVInstance",
}

local tbl25 = {
    BasePart = 1,
    GuiButton = 52,
    GuiLabel = 50,
    GuiObject = 48,
    LayerCollector = 47,
    ValueBase = 4,
    LuaSourceContainer = 6,
    Light = 13,
    Constraint = 86,
    JointInstance = 34,
    BodyMover = 14,
    FaceInstance = 7,
    DataModelMesh = 8,
    Accoutrement = 32,
    BackpackItem = 17,
    PVInstance = 2,
}

local tbl26 = {}

local function fn21(arg)
    local ok, result = pcall(function()
        return arg.ClassName
    end)

    if not ok then
        return 0
    end
    local v3 = tbl26[result]
    if v3 then
        return v3
    end
    local v4 = tbl23[result]
    local v5 = v4

    if not v4 then
        for i, v6 in ipairs(tbl24) do
            local ok2, result2 = pcall(function()
                return arg:IsA(v6)
            end)

            if ok2 and result2 then
                local v7 = tbl23[v6]
                local v8 = v7 or tbl25[v6]
                v5 = v8
                break
            end
        end
    end

    local n = v5 or 0
    tbl26[result] = n
    local v6 = n
    return v6
end

local AssetService = game:GetService("AssetService")
local v3 = nil
local str2 = "idle"
local tbl27 = {}

local function fn22()
    if str2 ~= "idle" then
        return
    end
    str2 = "loading"

    task.spawn(function()
        local ok, result = pcall(function()
            return AssetService:CreateEditableImageAsync(Content.fromUri("rbxasset://textures/ClassImages.png"))
        end)

        if ok and result then
            v3 = result
            str2 = "ready"
        else
            str2 = "failed"
        end

        if tbl15.onIconsReady then
            pcall(tbl15.onIconsReady)
        end
    end)
end

local function fn23(arg)
    local v4 = tbl27[arg]
    if v4 ~= nil then
        return v4
    end

    local ok, result = pcall(function()
        local v5 = v3:ReadPixelsBuffer(Vector2.new(arg * 16, 0), Vector2.new(16, 16))
        local v6 = AssetService:CreateEditableImage({Size = Vector2.new(16, 16)})
        v6:WritePixelsBuffer(Vector2.zero, Vector2.new(16, 16), v5)
        return Content.fromObject(v6)
    end)

    local flag = ok and result or false
    tbl27[arg] = flag
    return tbl27[arg]
end

local function fn24(arg, arg2)
    fn22()
    local imageContent = str2 == "ready" and fn23(fn21(arg2))

    if not imageContent then
        local v4, v5 = fn19(arg2)
        fn20(arg, v4)
        arg.ImageColor3 = v5
        local flag = str2 == "failed"
        return flag
    end

    local vector2 = Vector2.zero
    arg.ImageRectOffset = Vector2.zero
    arg.ImageRectSize = vector2
    arg.ImageContent = imageContent
    arg.ImageColor3 = Color3.new(1, 1, 1)
    return true
end

pcall(function()
    fn24(Instance.new("ImageLabel"), workspace)
end)

local function fn25(arg, arg2, arg3, parent, arg4)
    local tbl28 = {BackgroundTransparency = 1}
    local udim2 = UDim2.fromOffset
    local n = arg2 or 14
    local n2 = arg2 or 14
    tbl28.Size = udim2(n, n2)
    local dim = arg3 or tbl2.dim
    tbl28.ImageColor3 = dim
    tbl28.Parent = parent
    local ImageLabel = fn15("ImageLabel", tbl28)
    fn20(ImageLabel, arg)
    local v4 = pairs
    local tbl29 = arg4 or {}

    for k, v5 in v4(tbl29) do
        ImageLabel[k] = v5
    end

    return ImageLabel
end

local function fn26(arg)
    local backgroundTransparency = arg.BackgroundTransparency
    local backgroundTransparency2 = backgroundTransparency or 1
    arg.BackgroundTransparency = backgroundTransparency2
    local fontFace = arg.FontFace
    local med = fontFace or tbl19.med
    arg.FontFace = med
    local textSize = arg.TextSize
    local textSize2 = textSize or 13
    arg.TextSize = textSize2
    local textColor3 = arg.TextColor3
    local text = textColor3 or tbl2.text
    arg.TextColor3 = text

    if arg.TextXAlignment == nil then
        arg.TextXAlignment = Enum.TextXAlignment.Left
    end

    local class = arg.Class
    local str3 = class or "TextLabel"
    arg.Class = nil
    return fn15(str3, arg)
end

local function fn27(arg)
    return tostring(arg):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("\"", "&quot;")
end

local function fn28(arg)
    if arg ~= arg then
        return "nan"
    end

    if math.abs(arg) >= 1000000 then
        return string.format("%.4g", arg)
    end
    return string.format("%.3f", arg):gsub("%.?0+$", "")
end

local function fn29(arg)
    local ok, result = pcall(function()
        local str3 = ""
        local parent = arg

        while parent and parent ~= game do
            local name = parent.Name

            if parent.Parent == game then
                str3 = ":GetService(\"" .. parent.ClassName .. "\")" .. str3
            elseif name:match("^[%a_][%w_]*$") then
                str3 = "." .. name .. str3
            else
                str3 = "[\"" .. name:gsub("\"", "\\\"") .. "\"]" .. str3
            end

            parent = parent.Parent
        end

        return "game" .. str3
    end)

    local str3 = ok and result or tostring(arg)
    return str3
end

local function fn30(arg, arg2)
    local tbl28 = {}
    local v4 = tbl28
    local parent = arg

    while parent and parent ~= game do
        table.insert(tbl28, 1, parent.Name)
        parent = parent.Parent
    end

    local n = #tbl28
    local n2 = arg2 or 4

    if n2 < n then
        local tbl29 = {"…"}
        local n3 = #tbl28
        local n4 = arg2 or 4

        for i = n3 - n4 + 2, #tbl28 do
            tbl29[#tbl29 + 1] = tbl28[i]
        end

        v4 = tbl29
    end

    return table.concat(v4, "  ›  ")
end

local function fn31(arg)
    local ok, result = pcall(function()
        return arg.ClassName
    end)

    if not ok then
        return "??", tbl2.faint, "All"
    end
    local flag = false

    pcall(function()
        local flag2 = arg.Parent == game
        flag = flag2
    end)

    if flag then
        return result:sub(1, 2), tbl2.accent, "All"
    end

    local function fn32(arg2)
        local flag2 = false

        pcall(function()
            flag2 = arg:IsA(arg2)
        end)

        return flag2
    end

    if result == "LocalScript" then
        return "LS", Color3.fromRGB(251, 191, 36), "Scripts"
    end

    if result == "ModuleScript" then
        return "MS", Color3.fromRGB(45, 212, 191), "Scripts"
    end

    if result == "Script" then
        return "SS", Color3.fromRGB(148, 163, 184), "Scripts"
    end

    if result == "RemoteEvent" then
        return "RE", Color3.fromRGB(244, 114, 182), "Remotes"
    end

    if result == "UnreliableRemoteEvent" then
        return "UR", Color3.fromRGB(244, 114, 182), "Remotes"
    end

    if result == "RemoteFunction" then
        return "RF", Color3.fromRGB(236, 72, 153), "Remotes"
    end

    if result == "BindableEvent" then
        return "BE", Color3.fromRGB(232, 121, 249), "Remotes"
    end

    if result == "BindableFunction" then
        return "BF", Color3.fromRGB(232, 121, 249), "Remotes"
    end

    if result == "Model" then
        return "Md", Color3.fromRGB(167, 139, 250), "Models"
    end

    if result == "Folder" then
        return "Fd", Color3.fromRGB(161, 161, 170), "All"
    end

    if result == "Humanoid" then
        return "Hu", tbl2.good, "All"
    end

    if result == "Player" then
        return "Pl", tbl2.good, "All"
    end

    if result == "Camera" then
        return "Ca", Color3.fromRGB(125, 211, 252), "All"
    end

    if not fn32("BasePart") then
        if not fn32("GuiBase2d") then
            if fn32("ValueBase") then
                return "Va", Color3.fromRGB(148, 163, 184), "All"
            end

            if fn32("Sound") then
                return "So", Color3.fromRGB(251, 146, 60), "All"
            end

            if fn32("Light") then
                return "Li", Color3.fromRGB(253, 224, 71), "All"
            end

            if fn32("Tool") then
                return "To", Color3.fromRGB(251, 146, 60), "All"
            end

            if fn32("Decal") or fn32("Texture") then
                return "Tx", Color3.fromRGB(196, 181, 253), "All"
            end

            if fn32("Attachment") or fn32("Constraint") or fn32("JointInstance") then
                return "At", Color3.fromRGB(163, 163, 163), "All"
            end
            local str3 = result:sub(1, 1):upper()
            local str4 = result:sub(2, 2)
            local str5 = str4 or ""
            return str3 .. str5, Color3.fromRGB(113, 113, 122), "All"
        end

        local v4 = ({
            ScreenGui = "SG",
            Frame = "Fr",
            TextLabel = "TL",
            TextButton = "TB",
            TextBox = "Tx",
            ImageLabel = "IL",
            ImageButton = "IB",
            ScrollingFrame = "SF",
        })[result]

        local str3 = v4 or "Gu"
        return str3, Color3.fromRGB(34, 211, 238), "GUI"
    end

    local str3 = result == "MeshPart" and "Me" or result == "UnionOperation" and "Un" or result == "Part" and "Pt" or "Bp"
    return str3, Color3.fromRGB(96, 165, 250), "Parts"
end

local tbl28 = {
    Workspace = "globe",
    Players = "users",
    Lighting = "sparkle",
    MaterialService = "palette",
    ReplicatedFirst = "zap",
    ReplicatedStorage = "database",
    ServerScriptService = "code",
    ServerStorage = "database",
    StarterGui = "layout-dashboard",
    StarterPack = "package",
    StarterPlayer = "user",
    Teams = "users",
    SoundService = "music-2",
    Chat = "message-circle",
    TextChatService = "message-circle",
    LocalizationService = "languages",
    InsertService = "package",
}

local tbl29 = {
    LocalScript = "file-code",
    ModuleScript = "package",
    Script = "code",
    RemoteEvent = "radio",
    UnreliableRemoteEvent = "wifi",
    RemoteFunction = "send",
    BindableEvent = "link",
    BindableFunction = "link",
    Model = "boxes",
    Folder = "folder-open",
    Humanoid = "user",
    Player = "user-round",
    Camera = "monitor",
    Tool = "swords",
    Sound = "music-2",
    Attachment = "map-pin",
    SpawnLocation = "map-pin",
    Terrain = "map",
}

local tbl30 = {
    Parts = "square",
    GUI = "layout-dashboard",
    Scripts = "code",
    Remotes = "radio",
    Models = "boxes",
}

fn19 = function(arg)
    local v4, v5, v6 = fn31(arg)

    local ok, result = pcall(function()
        return arg.ClassName
    end)

    local flag = false

    pcall(function()
        local flag2 = arg.Parent == game
        flag = flag2
    end)

    if not flag then
        local str3 = ok and tbl29[result] or tbl30[v6]

        if not str3 then
            local function fn32(arg2)
                local flag2 = false

                pcall(function()
                    flag2 = arg:IsA(arg2)
                end)

                return flag2
            end

            if fn32("ValueBase") then
                str3 = "key-round"
            elseif fn32("Light") then
                str3 = "sparkle"
            elseif not fn32("Decal") and not fn32("Texture") then
                if not fn32("Constraint") and not fn32("JointInstance") then
                    str3 = "circle-dot"
                else
                    str3 = "link"
                end
            else
                str3 = "palette"
            end
        end

        return str3, v5
    end

    local v7 = tbl28[result]
    local str3 = v7 or "layers"
    return str3, tbl2.dim
end

local function fn32(arg)
    local ok, result = pcall(function()
        local flag = arg:FindFirstChildWhichIsA("Instance") ~= nil
        return flag
    end)

    local v4 = ok and result
    return v4
end

local function fn33(arg)
    local ok, result = pcall(function()
        return arg:GetChildren()
    end)

    if not ok then
        return {}
    end

    pcall(function()
        table.sort(result, function(arg2, arg3)
            local str3 = arg2.Name:lower()
            local str4 = arg3.Name:lower()
            if str3 == str4 then
                local flag = arg2.ClassName < arg3.ClassName
                return flag
            end
            local flag = str3 < str4
            return flag
        end)
    end)

    return result
end

local function fn34(arg)
    local flag = false

    pcall(function()
        local isBasePart = arg:IsA("BasePart")
        local isModel = isBasePart or arg:IsA("Model")
        flag = isModel
    end)

    return flag
end

local function fn35(arg)
    local flag = false

    pcall(function()
        flag = arg:IsA("BasePart")
    end)

    return flag
end

local function fn36(arg)
    if arg:IsA("BasePart") then
        return arg.CFrame
    end

    local ok, result = pcall(function()
        return arg:GetPivot()
    end)

    local v4 = ok and result or nil
    return v4
end

local function fn37(arg)
    local kind = typeof(arg)
    if kind == "string" then
        return arg
    end

    if kind == "number" then
        return fn28(arg)
    end

    if kind == "boolean" then
        return tostring(arg)
    end

    if kind == "Vector3" then
        return fn28(arg.X) .. ", " .. fn28(arg.Y) .. ", " .. fn28(arg.Z)
    end

    if kind == "Vector2" then
        return fn28(arg.X) .. ", " .. fn28(arg.Y)
    end

    if kind == "Color3" then
        return math.floor(arg.R * 255 + 0.5) .. ", " .. math.floor(arg.G * 255 + 0.5) .. ", " .. math.floor(arg.B * 255 + 0.5)
    end

    if kind == "UDim2" then
        return "{" .. fn28(arg.X.Scale) .. ", " .. arg.X.Offset .. "}, {" .. fn28(arg.Y.Scale) .. ", " .. arg.Y.Offset .. "}"
    end

    if kind == "CFrame" then
        local position = arg.Position
        return fn28(position.X) .. ", " .. fn28(position.Y) .. ", " .. fn28(position.Z)
    end

    if kind == "EnumItem" then
        return arg.Name
    end

    if kind == "BrickColor" then
        return arg.Name
    end

    if kind == "Instance" then
        return arg.Name
    end

    if kind == "nil" then
        return "nil"
    end
    return tostring(arg)
end

local function fn38(arg)
    local tbl31 = {}

    for match in tostring(arg):gmatch("-?%d+%.?%d*e?-?%d*") do
        tbl31[#tbl31 + 1] = tonumber(match)
    end

    return tbl31
end

local function fn39(arg, arg2)
    local kind = typeof(arg)
    if kind == "string" then
        return arg2
    end

    if kind == "number" then
        local num = tonumber(arg2)

        if num == nil then
            error("not a number")
        end

        return num
    end

    local v4 = fn38(arg2)

    if kind == "Vector3" then
        local v5 = assert
        local flag = #v4 >= 3
        v5(flag, "x, y, z")
        return Vector3.new(v4[1], v4[2], v4[3])
    end

    if kind == "Vector2" then
        local v5 = assert
        local flag = #v4 >= 2
        v5(flag, "x, y")
        return Vector2.new(v4[1], v4[2])
    end

    if kind == "Color3" then
        local v5 = assert
        local flag = #v4 >= 3
        v5(flag, "r, g, b")
        return Color3.fromRGB(v4[1], v4[2], v4[3])
    end

    if kind == "UDim2" then
        local v5 = assert
        local flag = #v4 >= 4
        v5(flag, "{sx, ox}, {sy, oy}")
        return UDim2.new(v4[1], v4[2], v4[3], v4[4])
    end

    if kind == "CFrame" then
        local v5 = assert
        local flag = #v4 >= 3
        v5(flag, "x, y, z")
        return CFrame.new(v4[1], v4[2], v4[3]) * arg.Rotation
    end

    if kind == "EnumItem" then
        return arg2:match("([%w_]+)%s*$")
    end

    if kind == "BrickColor" then
        return BrickColor.new(arg2)
    end
    error("read-only")
end

local tbl31 = {
    string = true,
    number = true,
    Vector3 = true,
    Vector2 = true,
    Color3 = true,
    UDim2 = true,
    CFrame = true,
    EnumItem = true,
    BrickColor = true,
}

local tbl32 = {
    ClassName = true,
    UserId = true,
    AccountAge = true,
    Parent = true,
}

local tbl33 = {}
local tbl34 = {}
local tbl35 = {}
local n = 0
local tbl36 = {}

local function fn40(arg)
    table.insert(tbl36, arg)
    return arg
end

local function fn41(adornee)
    if tbl33.selBox then
        tbl33.selBox.Adornee = nil
    end

    if not adornee or not fn34(adornee) then
        return
    end

    if not tbl33.selBox then
        tbl33.selBox = fn15("SelectionBox", {
            LineThickness = 0.025,
            Color3 = tbl2.accent,
            SurfaceColor3 = tbl2.accent,
            SurfaceTransparency = 0.92,
            Transparency = 0.1,
            Parent = tbl3.guiParent(),
        })
    end

    tbl33.selBox.Adornee = adornee
end

local n2 = 0

local function toast(arg, arg2)
    if not tbl33.toast then
        return
    end
    n2 = n2 + 1
    local v4 = n2
    local bad = arg2 == "error" and tbl2.bad or arg2 == "warn" and tbl2.warn or tbl2.good
    tbl33.toastDot.BackgroundColor3 = bad
    tbl33.toast.Text = tostring(arg)
    tbl33.toastWrap.Visible = true
    tbl33.toast.TextTransparency = 0
    tbl33.toastDot.BackgroundTransparency = 0

    task.delay(2.2, function()
        if v4 ~= n2 or not tbl33.toast then
            return
        end
        tbl3.tween(tbl33.toast, 0.4, {TextTransparency = 1})
        tbl3.tween(tbl33.toastDot, 0.4, {BackgroundTransparency = 1})
    end)
end

tbl15.toast = toast

local function fn42(arg, arg2)
    if tbl33.logAdd then
        tbl33.logAdd(arg, arg2)
    end

    if tbl15.onLog then
        pcall(tbl15.onLog, arg, arg2)
    end
end

local fn43 = nil
local fn44 = nil
local fn45 = nil
local fn46 = nil
local fn47 = nil
local fn48 = nil
local fn49 = nil
local fn50 = nil
local fn51 = nil
local fn52

fn52 = function(arg, arg2, arg3)
    local flag = tbl15.Expanded[arg] == true

    local tbl37 = {
        inst = arg,
        depth = arg2,
        kids = fn32(arg),
        open = flag,
        hint = arg3,
    }

    tbl34[#tbl34 + 1] = tbl37

    if flag then
        local v4 = fn33(arg)
        tbl37.count = #v4

        for i, v5 in ipairs(v4) do
            if v5 ~= tbl15.Gui then
                fn52(v5, arg2 + 1)
            end
        end
    end
end

local function fn53()
    tbl34 = {}

    if tbl15.Query == "" and tbl15.Filter == "All" then
        for i, v4 in ipairs(tbl16) do
            local ok, result = pcall(function()
                return game:GetService(v4)
            end)

            if ok and result then
                pcall(fn52, result, 0)
            end
        end

        if tbl33.tree then
            fn44()
            fn51()
        end

        return
    end

    n = n + 1
    local v4 = n
    local str3 = tbl15.Query:lower()
    local filter = tbl15.Filter

    if tbl33.tree then
        fn44()
        fn51(true)
    end

    task.spawn(function()
        local ok, result = pcall(function()
            return game:GetDescendants()
        end)

        if not ok then
            return
        end
        local tbl37 = {}
        local searchTotal = 0

        for i, v5 in ipairs(result) do
            if v4 ~= n then
                return
            end

            local ok2, result2 = pcall(function()
                return v5.Name:lower()
            end)

            local ok3, result3 = pcall(function()
                return v5.ClassName:lower()
            end)

            local pos = str3 == "" or ok2 and result2:find(str3, 1, true) or ok3 and result3:find(str3, 1, true)

            if pos and filter ~= "All" then
                local v6, v7
                v7, v7, v6 = fn31(v5)
                pos = v6 == filter
            end

            if pos then
                local ok4, result4 = pcall(function()
                    local v6 = v5:IsDescendantOf(CoreGui)
                    local flag = v6 or tbl15.Gui ~= nil and v5:IsDescendantOf(tbl15.Gui)
                    return flag
                end)

                local flag = ok4

                if ok4 then
                    if result4 then
                        flag = false
                    else
                        flag = true
                    end
                end

                pos = flag
            end

            if pos then
                searchTotal = searchTotal + 1

                if #tbl37 < 1500 then
                    local str4 = "?"

                    pcall(function()
                        str4 = v5.Parent.Name
                    end)

                    tbl37[#tbl37 + 1] = {
                        inst = v5,
                        depth = 0,
                        kids = false,
                        open = false,
                        hint = str4,
                    }
                end
            end

            if i % 2000 ~= 0 then
                continue
            end
            task.wait()
            if v4 ~= n then
                return
            end
        end

        table.sort(tbl37, function(arg, arg2)
            local flag = arg.inst.Name:lower() < arg2.inst.Name:lower()
            return flag
        end)

        tbl34 = tbl37
        tbl33.searchTotal = searchTotal

        if tbl33.tree then
            fn44()
            fn51()
        end
    end)
end

local function fn54()
    local TextButton = fn15("TextButton", {
        Name = "_dyn",
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = tbl2.accent,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -8, 0, 22),
        Parent = tbl33.tree,
    })

    fn16(TextButton, 6)
    local tbl37 = {frame = TextButton, guides = {}}
    local tbl38 = {Enabled = false}
    local shade = tbl33.shade
    local colorSequence = shade and tbl33.shade() or ColorSequence.new(tbl2.bg2)
    tbl38.Color = colorSequence
    tbl38.Parent = TextButton
    tbl37.grad = fn15("UIGradient", tbl38)

    tbl37.bar = fn15("Frame", {
        BackgroundColor3 = tbl2.accent,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(3, 12),
        Visible = false,
        ZIndex = 2,
        Parent = TextButton,
    })

    fn16(tbl37.bar, 2)

    for i = 1, 12 do
        tbl37.guides[i] = fn15("Frame", {
            BackgroundColor3 = tbl2.line,
            BackgroundTransparency = 0.45,
            Size = UDim2.new(0, 1, 1, 2),
            Position = UDim2.fromOffset(13 + (i - 1) * 14, -1),
            Visible = false,
            Parent = TextButton,
        })
    end

    tbl37.chev = fn26({
        Class = "TextButton",
        Name = "_dyn",
        Text = "›",
        FontFace = tbl19.semi,
        TextSize = 15,
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Center,
        AutoButtonColor = false,
        Size = UDim2.fromOffset(16, 22),
        Parent = TextButton,
    })

    tbl37.ico = fn15("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0, 0.5),
        Parent = TextButton,
    })

    tbl37.name = fn26({
        Name = "_dyn",
        Text = "",
        RichText = true,
        TextSize = 13,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.new(1, -120, 1, 0),
        Parent = TextButton,
    })

    tbl37.meta = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.reg,
        TextSize = 11,
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Right,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 0),
        Size = UDim2.new(0, 84, 1, 0),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = TextButton,
    })

    local n3 = 0

    TextButton.MouseEnter:Connect(function()
        tbl37.hover = true

        if tbl34[tbl37.idx] and tbl34[tbl37.idx].inst ~= tbl15.Selected then
            TextButton.BackgroundColor3 = tbl2.bg2
            TextButton.BackgroundTransparency = 0
        end
    end)

    TextButton.MouseLeave:Connect(function()
        tbl37.hover = false

        if tbl34[tbl37.idx] and tbl34[tbl37.idx].inst ~= tbl15.Selected then
            TextButton.BackgroundTransparency = 1
        end
    end)

    local function fn55()
        local v4 = tbl34[tbl37.idx]

        if v4 and v4.kids then
            local expanded = tbl15.Expanded
            local inst = v4.inst
            local flag

            if v4.open then
                flag = false
            else
                flag = true
            end

            expanded[inst] = flag
            fn53()
        end
    end

    tbl37.chev.MouseButton1Click:Connect(fn55)

    TextButton.MouseButton1Click:Connect(function()
        local v4 = tbl34[tbl37.idx]
        if not v4 then
            return
        end
        local now = os.clock()

        if now - n3 < 0.32 and tbl15.Selected == v4.inst then
            fn55()
        end

        n3 = now
        fn45(v4.inst)
    end)

    TextButton.MouseButton2Click:Connect(function()
        local v4 = tbl34[tbl37.idx]
        if not v4 then
            return
        end
        fn45(v4.inst)

        if tbl33.openMenu then
            tbl33.openMenu(UserInputService:GetMouseLocation(), fn43())
        end
    end)

    return tbl37
end

fn44 = function()
    local tree = tbl33.tree
    if not tree then
        return
    end
    tree.CanvasSize = UDim2.fromOffset(0, #tbl34 * 24 + 8)
    local n3 = math.max(1, math.floor(tree.CanvasPosition.Y / 24) + 1)
    local n4 = math.ceil(tree.AbsoluteSize.Y / 24) + 2

    while #tbl35 < n4 do
        tbl35[#tbl35 + 1] = fn54()
    end

    local v4, v5, v6 = ipairs(tbl35)
    local v7 = v6
    local v8 = v4
    local v9 = v5

    while true do
        local v10, v11 = v8(v9, v7)
        if v10 == nil then
            break
        end
        v7 = v10
        local idx = n3 + v10 - 1
        local v12 = tbl34[idx]
        v11.idx = idx

        if v12 and n4 >= v10 then
            local frame = v11.frame
            frame.Visible = true
            frame.Position = UDim2.fromOffset(4, 4 + (idx - 1) * 24)
            local n5 = 6 + v12.depth * 14

            for i, guide in ipairs(v11.guides) do
                local visible = i <= v12.depth
                guide.Visible = visible
            end

            v7 = v10
            v11.chev.Position = UDim2.fromOffset(n5, 0)
            v11.chev.Visible = v12.kids
            local chev = v11.chev
            local open = v12.open
            local rotation = open and 90 or 0
            chev.Rotation = rotation
            v11.ico.Position = UDim2.new(0, n5 + 18, 0.5, 0)

            if v11.icoInst ~= v12.inst then
                local v13 = fn24(v11.ico, v12.inst)
                local inst = v13 and v12.inst or nil
                v11.icoInst = inst
            end

            v11.name.Position = UDim2.fromOffset(n5 + 40, 0)
            v11.name.Size = UDim2.new(1, -(n5 + 40 + 92), 1, 0)

            local ok, result = pcall(function()
                return v12.inst.Name
            end)

            local name = v11.name
            local str3 = ok and result or "?"
            name.Text = fn27(str3)
            local name2 = v11.name
            local textColor3 = v12.inst == tbl15.Selected

            if not textColor3 then
                textColor3 = v12.depth == 0

                if textColor3 then
                    if v12.hint then
                        textColor3 = false
                    else
                        textColor3 = true
                    end
                end
            end

            if textColor3 then
                textColor3 = tbl2.text
            end

            if not textColor3 then
                textColor3 = Color3.fromRGB(200, 198, 212)
            end

            name2.TextColor3 = textColor3

            local ok2, result2 = pcall(function()
                return v12.inst.ClassName
            end)

            local meta = v11.meta
            local hint = v12.hint
            local text = hint and "in " .. v12.hint or (ok2 and result2 or "")
            meta.Text = text
            local visible = v12.inst == tbl15.Selected
            v11.bar.Visible = visible
            v11.grad.Enabled = visible

            if visible then
                frame.BackgroundColor3 = Color3.new(1, 1, 1)
                frame.BackgroundTransparency = 0
            elseif v11.hover then
                frame.BackgroundColor3 = tbl2.bg2
                frame.BackgroundTransparency = 0
            else
                frame.BackgroundTransparency = 1
            end
        else
            v11.frame.Visible = false
        end
    end
end

fn51 = function(arg)
    if not tbl33.status then
        return
    end
    local dexScanning

    if arg then
        dexScanning = fn("dex_scanning")
    elseif tbl15.Query == "" and tbl15.Filter == "All" then
        dexScanning = fn("dex_nodes", tbl3.commas(#tbl34))
    else
        local commas = tbl3.commas
        local searchTotal = tbl33.searchTotal
        local n3 = searchTotal or #tbl34
        dexScanning = fn("dex_results", commas(n3))
    end

    local n3 = 0

    for k in pairs(tbl15.Watchers) do
        n3 = n3 + 1
    end

    if n3 > 0 then
        dexScanning = dexScanning .. "   ·   " .. fn("dex_watching", n3)
    end

    tbl33.status.Text = dexScanning
end

local function fn55(arg)
    for i, v4 in ipairs(tbl34) do
        if v4.inst == arg then
            return i
        end
    end

    return nil
end

local function fn56(arg)
    local tree = tbl33.tree
    if not tree or not arg then
        return
    end
    local n3 = (arg - 1) * 24
    local y = tree.CanvasPosition.Y
    local y2 = tree.AbsoluteSize.Y

    if n3 < y then
        tree.CanvasPosition = Vector2.new(0, n3)
    elseif y + y2 - 8 < n3 + 24 then
        tree.CanvasPosition = Vector2.new(0, n3 + 24 - y2 + 12)
    end
end

fn45 = function(selected)
    tbl15.Selected = selected
    fn41(selected)

    if tbl33.headName then
        local ok, result = pcall(function()
            return selected.Name
        end)

        local ok2, result2 = pcall(function()
            return selected.ClassName
        end)

        local headName = tbl33.headName
        local text = ok and result or "?"
        headName.Text = text
        local n3 = 0

        pcall(function()
            n3 = #selected:GetChildren()
        end)

        local headClass = tbl33.headClass
        local text2 = ok2 and result2 or "?"
        headClass.Text = text2
        tbl33.headPath.Text = fn29(selected)
        fn24(tbl33.headIcon, selected)
        tbl33.crumb.Text = fn30(selected, 4)
        tbl33.empty.Visible = false
        tbl33.headInfo.Visible = true

        if tbl33.showEmpty then
            tbl33.showEmpty(false)
        end
    end

    fn44()
    fn46()
    fn48()
    fn49()

    if tbl33.tab == "src" then
        fn47()
    end

    if tbl15.onSelect then
        pcall(tbl15.onSelect, selected)
    end
end

tbl15.reveal = function(arg)
    if not arg then
        return
    end

    if tbl15.Query ~= "" or tbl15.Filter ~= "All" then
        tbl15.Query = ""
        tbl15.Filter = "All"

        if tbl33.search then
            tbl33.search.Text = ""
        end

        if tbl33.setChip then
            tbl33.setChip("All")
        end
    end

    local parent = arg.Parent

    while parent and parent ~= game do
        tbl15.Expanded[parent] = true
        parent = parent.Parent
    end

    fn53()
    fn45(arg)

    task.defer(function()
        fn56(fn55(arg))
    end)
end

local tbl37 = {}

local function fn57(arg, arg2)
    for i, child in ipairs(arg:GetChildren()) do
        if child:IsA("GuiObject") and child ~= arg2 then
            child:Destroy()
        end
    end
end

local function fn58(arg, arg2)
    local uiStroke = arg:FindFirstChildOfClass("UIStroke")
    if not uiStroke then
        return
    end
    local good = arg2 and tbl2.good or tbl2.bad
    uiStroke.Color = good
    uiStroke.Transparency = 0
    tbl3.tween(uiStroke, 0.6, {Transparency = 1})
end

local function fn59(arg, arg2, arg3, arg4)
    local v4 = arg2()
    local kind = typeof(v4)

    local Frame = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0.58, 0, 1, 0),
        Position = UDim2.fromScale(0.42, 0),
        Parent = arg,
    })

    local tbl38 = {holder = Frame, last = fn37(v4)}

    if kind == "boolean" and not arg4 then
        local tbl39 = {
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromOffset(30, 16),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 2, 0.5, 0),
        }

        local accent = v4 and tbl2.accent or tbl2.bg3
        tbl39.BackgroundColor3 = accent
        tbl39.Parent = Frame
        local TextButton = fn15("TextButton", tbl39)
        fn16(TextButton, 8)

        local tbl40 = {
            Size = UDim2.fromOffset(12, 12),
            AnchorPoint = Vector2.new(0, 0.5),
        }

        local udim2 = UDim2.new
        local n3 = v4 and 16 or 2
        tbl40.Position = udim2(0, n3, 0.5, 0)
        tbl40.BackgroundColor3 = Color3.new(1, 1, 1)
        tbl40.Parent = TextButton
        local Frame2 = fn15("Frame", tbl40)
        fn16(Frame2, 6)

        local function fn60(arg5)
            local tween = tbl3.tween
            local tbl41 = {}
            local accent2 = arg5 and tbl2.accent or tbl2.bg3
            tbl41.BackgroundColor3 = accent2
            tween(TextButton, 0.18, tbl41)
            local tween2 = tbl3.tween
            local tbl42 = {}
            local udim22 = UDim2.new
            local n4 = arg5 and 16 or 2
            tbl42.Position = udim22(0, n4, 0.5, 0)
            tween2(Frame2, 0.18, tbl42)
        end

        TextButton.MouseButton1Click:Connect(function()
            local v5 = pcall
            local flag

            if arg2() then
                flag = false
            else
                flag = true
            end

            local v6 = v5(arg3, flag)
            fn60(arg2())

            if not v6 then
                toast(fn("r_err"), "error")
            end
        end)

        tbl38.update = function(arg5)
            fn60(arg5)
        end

        return tbl38
    end

    if kind == "Instance" then
        local v5 = fn26({
            Class = "TextButton",
            Name = "_dyn",
            Text = v4.Name,
            TextColor3 = tbl2.accent,
            FontFace = tbl19.mono,
            TextSize = 12,
            AutoButtonColor = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Size = UDim2.new(1, -4, 1, 0),
            Parent = Frame,
        })

        v5.MouseButton1Click:Connect(function()
            local v6 = arg2()

            if typeof(v6) == "Instance" then
                tbl15.reveal(v6)
            end
        end)

        tbl38.update = function(arg5)
            local name = typeof(arg5) == "Instance" and arg5.Name or "nil"
            v5.Text = name
        end

        return tbl38
    end

    local n3 = 0
    local Frame2 = nil

    if kind == "Color3" or kind == "BrickColor" then
        local tbl39 = {
            Size = UDim2.fromOffset(12, 12),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 2, 0.5, 0),
        }

        local color = kind == "Color3" and v4 or v4.Color
        tbl39.BackgroundColor3 = color
        tbl39.Parent = Frame
        Frame2 = fn15("Frame", tbl39)
        fn16(Frame2, 3)
        fn17(Frame2, Color3.new(1, 1, 1), 0.85)
        n3 = 20
    end

    local v5 = tbl31[kind]
    local textEditable = v5

    if v5 then
        if arg4 then
            textEditable = false
        else
            textEditable = true
        end
    end

    local tbl39 = {
        Class = "TextBox",
        Name = "_dyn",
        Text = fn37(v4),
        FontFace = tbl19.mono,
        TextSize = 12,
    }

    local v6 = tbl20[kind]
    local text = v6 or tbl2.text
    tbl39.TextColor3 = text
    tbl39.ClearTextOnFocus = false
    tbl39.TextEditable = textEditable
    tbl39.TextTruncate = Enum.TextTruncate.AtEnd
    tbl39.BackgroundColor3 = tbl2.bg2
    tbl39.BackgroundTransparency = 1
    tbl39.Size = UDim2.new(1, -n3 - 4, 1, -6)
    tbl39.Position = UDim2.new(0, n3, 0, 3)
    tbl39.Parent = Frame
    local v7 = fn26(tbl39)
    fn16(v7, 5)
    fn18(v7, 6, 6, 0, 0)
    local v8 = fn17(v7, tbl2.accent, 1)
    v7.BackgroundColor3 = tbl2.bg2

    v7.Focused:Connect(function()
        if not textEditable then
            v7:ReleaseFocus()
            return
        end
        tbl38.editing = true
        v7.BackgroundTransparency = 0
        v8.Color = tbl2.accent
        v8.Transparency = 0.2
    end)

    v7.FocusLost:Connect(function(enterPressed)
        tbl38.editing = false
        v7.BackgroundTransparency = 1
        v8.Transparency = 1
        if not textEditable then
            return
        end

        if enterPressed then
            local ok, result = pcall(function()
                arg3(fn39(arg2(), v7.Text))
            end)

            fn58(v7, ok)

            if not ok then
                toast(fn("dex_set_fail", tostring(result):gsub("^.-:%d+: ", "")), "error")
            end
        end

        v7.Text = fn37(arg2())
        tbl38.last = v7.Text
    end)

    tbl38.update = function(arg5)
        if tbl38.editing then
            return
        end
        v7.Text = fn37(arg5)

        if Frame2 then
            pcall(function()
                local color = typeof(arg5) == "Color3" and arg5 or arg5.Color
                Frame2.BackgroundColor3 = color
            end)
        end

        v7.TextColor3 = tbl2.text
        local tween = tbl3.tween
        local tbl40 = {}
        local v9 = tbl20[typeof(arg5)]
        local text2 = v9 or tbl2.text
        tbl40.TextColor3 = text2
        tween(v7, 0.5, tbl40)
    end

    return tbl38
end

local function fn60(arg, arg2, arg3, arg4, arg5, arg6)
    local Frame = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 27),
        LayoutOrder = arg2,
        Parent = arg,
    })

    fn15("Frame", {
        BackgroundColor3 = tbl2.line,
        BackgroundTransparency = 0.55,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = Frame,
    })

    fn26({
        Name = "_dyn",
        Text = arg3,
        TextColor3 = tbl2.dim,
        FontFace = tbl19.reg,
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(2, 0),
        Size = UDim2.new(0.42, -10, 1, 0),
        Parent = Frame,
    })

    return {
        getter = arg4,
        cell = fn59(Frame, arg4, arg5, arg6),
        row = Frame,
    }
end

fn46 = function()
    local propList = tbl33.propList
    if not propList then
        return
    end
    fn57(propList)
    tbl37 = {}
    local selected = tbl15.Selected
    if not selected then
        return
    end

    local Frame = fn15("Frame", {
        BackgroundColor3 = tbl2.bg2,
        BackgroundTransparency = 0.2,
        Size = UDim2.new(1, 0, 0, 30),
        LayoutOrder = 0,
        Parent = propList,
    })

    fn16(Frame, 7)

    fn26({
        Text = "General",
        FontFace = tbl19.semi,
        TextSize = 13,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -110, 1, 0),
        Parent = Frame,
    })

    local v4 = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.mono,
        TextSize = 11,
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Right,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -62, 0, 0),
        Size = UDim2.fromOffset(40, 30),
        Parent = Frame,
    })

    local function fn61(arg, arg2, arg3)
        local TextButton = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, arg2, 0.5, 0),
            Size = UDim2.fromOffset(22, 22),
            Parent = Frame,
        })

        local v5 = fn25(arg, 13, tbl2.dim, TextButton, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        })

        TextButton.MouseEnter:Connect(function()
            v5.ImageColor3 = tbl2.accent
        end)

        TextButton.MouseLeave:Connect(function()
            v5.ImageColor3 = tbl2.dim
        end)

        TextButton.MouseButton1Click:Connect(arg3)
        return v5
    end

    fn61("copy", -34, function()
        local tbl38 = {"-- " .. fn29(selected)}

        for i, v5 in ipairs(tbl17) do
            local ok, result = pcall(function()
                return selected[v5]
            end)

            if ok and result ~= nil then
                tbl38[#tbl38 + 1] = v5 .. " = " .. fn6(result)
            end
        end

        tbl3.clipboard(table.concat(tbl38, "\n"))
        toast(fn("r_copied"))
    end)

    local v5 = nil

    v5 = fn61("chevron-up", -8, function()
        local propsCollapsed

        if tbl33.propsCollapsed then
            propsCollapsed = false
        else
            propsCollapsed = true
        end

        tbl33.propsCollapsed = propsCollapsed

        for i, child in ipairs(propList:GetChildren()) do
            if child:IsA("Frame") and child ~= Frame then
                local visible

                if tbl33.propsCollapsed then
                    visible = false
                else
                    visible = true
                end

                child.Visible = visible
            end
        end

        local tween = tbl3.tween
        local v6 = v5
        local tbl38 = {}
        local propsCollapsed2 = tbl33.propsCollapsed
        local rotation = propsCollapsed2 and 180 or 0
        tbl38.Rotation = rotation
        tween(v6, 0.2, tbl38)
    end)

    local propsCollapsed = tbl33.propsCollapsed
    local rotation = propsCollapsed and 180 or 0
    v5.Rotation = rotation

    fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 4),
        LayoutOrder = 0,
        Parent = propList,
    })

    local n3 = 0

    for i, v6 in ipairs(tbl17) do
        local ok, result = pcall(function()
            return selected[v6]
        end)

        if ok and (result ~= nil or v6 == "Parent") then
            local n4 = n3 + 1
            n3 = n4
            local n5 = #tbl37 + 1

            local v7 = fn60(propList, n4, v6, function()
                local ok2, result2 = pcall(function()
                    return selected[v6]
                end)

                if not ok2 then
                    return nil
                end
                return result2
            end, function(arg)
                selected[v6] = arg
            end, tbl32[v6])

            tbl37[n5] = v7

            if tbl33.propsCollapsed then
                tbl37[#tbl37].row.Visible = false
            end
        end
    end

    v4.Text = tostring(n3)
    propList.CanvasPosition = Vector2.zero
end

fn48 = function()
    local attrList = tbl33.attrList
    if not attrList then
        return
    end
    fn57(attrList)
    local selected = tbl15.Selected

    local ok, result = pcall(function()
        local attributes = selected and selected:GetAttributes()
        return attributes
    end)

    local tbl38 = {}

    if ok and type(result) == "table" then
        for k in pairs(result) do
            tbl38[#tbl38 + 1] = k
        end
    end

    table.sort(tbl38)
    local attrEmpty = tbl33.attrEmpty
    local visible = #tbl38 == 0
    attrEmpty.Visible = visible

    for i, v4 in ipairs(tbl38) do
        fn60(attrList, i, v4, function()
            return selected:GetAttribute(v4)
        end, function(arg)
            selected:SetAttribute(v4, arg)
        end, false)
    end
end

task.spawn(function()
    local v4, v5, v6, v7, v8, v9, ok, result, v10, n3
    n3 = 1

    while true do
        if n3 == 1 then
            n3 = 2
        elseif n3 == 2 then
            if tbl15.Dead then
                n3 = 3
            else
                n3 = 4
            end
        elseif n3 == 3 then
            return
        elseif n3 == 4 then
            task.wait(0.5)

            if tbl15.Gui and tbl15.Gui.Enabled and tbl33.tab == "props" and not tbl15.Picking then
                n3 = 5
            else
                n3 = 2
            end
        elseif n3 == 5 then
            v4, v5, v6 = ipairs(tbl37)
            v7 = v6
            n3 = 6
        elseif n3 == 6 then
            v8, v9 = v4(v5, v7)

            if v8 == nil then
                n3 = 2
            else
                n3 = 7
            end
        elseif n3 == 7 then
            v7 = v8
            ok, result = pcall(v9.getter)

            if ok then
                n3 = 8
            else
                n3 = 6
            end
        elseif n3 == 8 then
            v10 = fn37(result)

            if v10 == v9.cell.last then
                n3 = 6
            else
                n3 = 9
            end
        elseif n3 == 9 then
            v9.cell.last = v10

            if v9.cell.update then
                n3 = 10
            else
                n3 = 6
            end
        elseif n3 == 10 then
            pcall(v9.cell.update, result)
            n3 = 6
        end
    end
end)

local tbl38 = {}

for match in ("and break do else elseif end false for function if in local nil not or repeat return then true until while continue export type typeof"):gmatch("%S+") do
    tbl38[match] = true
end

local tbl39 = {
    game = true,
    workspace = true,
    script = true,
    self = true,
    Enum = true,
    Instance = true,
    Vector3 = true,
    Vector2 = true,
    CFrame = true,
    Color3 = true,
    UDim2 = true,
    UDim = true,
    task = true,
    math = true,
    string = true,
    table = true,
    os = true,
    pcall = true,
    require = true,
    print = true,
    warn = true,
    error = true,
    tostring = true,
    tonumber = true,
    pairs = true,
    ipairs = true,
    select = true,
    setmetatable = true,
}

local tbl40 = {
    kw = "#C792EA",
    str = "#A5D6A7",
    num = "#F2B880",
    com = "#5F5A70",
    bi = "#7FD1E8",
    call = "#89B4FA",
    op = "#9A95AA",
}

local function fn61(arg)
    return arg:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end

local function fn62(arg, arg2)
    return "<font color=\"" .. arg2 .. "\">" .. fn61(arg) .. "</font>"
end

local function fn63(arg, arg2, arg3, arg4)
    local tbl41 = arg4
    local tbl42 = {}

    for i = arg2, arg3 do
        local v4 = arg[i]
        local str3 = v4 or ""
        local tbl43 = {}
        local n3 = 1
        local n4 = #str3

        if #str3 > 600 then
            tbl42[#tbl42 + 1] = fn61(str3)
        else
            while n3 <= n4 do
                if tbl41 then
                    local str4 = "]" .. tbl41.eq .. "]"
                    local pos = str3:find(str4, n3, true)
                    local isCom = tbl41.isCom
                    local com = isCom and tbl40.com or tbl40.str

                    if pos then
                        tbl43[#tbl43 + 1] = fn62(str3:sub(n3, pos + #str4 - 1), com)
                        n3 = pos + #str4
                        tbl41 = nil
                    else
                        tbl43[#tbl43 + 1] = fn62(str3:sub(n3), com)
                        n3 = n4 + 1
                    end
                else
                    local str4 = str3:sub(n3, n3)

                    if str3:sub(n3, n3 + 1) == "--" then
                        local match = str3:match("^%-%-%[(=*)%[", n3)

                        if match then
                            tbl41 = {eq = match, isCom = true}
                            local str5 = "--[" .. match .. "["
                            tbl43[#tbl43 + 1] = fn62(str5, tbl40.com)
                            n3 = n3 + #str5
                        else
                            tbl43[#tbl43 + 1] = fn62(str3:sub(n3), tbl40.com)
                            n3 = n4 + 1
                        end
                    elseif str4 ~= "\"" and str4 ~= "'" and str4 ~= "`" then
                        if str4 == "[" and str3:match("^%[=*%[", n3) then
                            local match = str3:match("^%[(=*)%[", n3)
                            tbl41 = {eq = match, isCom = false}
                            local str5 = "[" .. match .. "["
                            tbl43[#tbl43 + 1] = fn62(str5, tbl40.str)
                            n3 = n3 + #str5
                        elseif not str4:match("%d") and (str4 ~= "." or not str3:sub(n3 + 1, n3 + 1):match("%d")) then
                            if str4:match("[%a_]") then
                                local match = str3:match("^[%w_]+", n3)
                                local match2 = str3:match("^%s*(.)", n3 + #match)

                                if tbl38[match] then
                                    tbl43[#tbl43 + 1] = fn62(match, tbl40.kw)
                                elseif tbl39[match] then
                                    tbl43[#tbl43 + 1] = fn62(match, tbl40.bi)
                                elseif match2 ~= "(" and match2 ~= "\"" and match2 ~= "{" then
                                    tbl43[#tbl43 + 1] = fn61(match)
                                else
                                    tbl43[#tbl43 + 1] = fn62(match, tbl40.call)
                                end

                                n3 = n3 + #match
                            else
                                local match = str3:match("^[^%w_\"'`%[%-%d%.]+", n3)

                                if match and #match > 0 then
                                    tbl43[#tbl43 + 1] = fn61(match)
                                    n3 = n3 + #match
                                else
                                    tbl43[#tbl43 + 1] = fn61(str4)
                                    n3 = n3 + 1
                                end
                            end
                        else
                            local match = str3:match("^0[xX]%x+", n3)
                            local match2 = match or str3:match("^%d*%.?%d+[eE][%+%-]?%d+", n3) or str3:match("^%d*%.?%d*", n3)

                            if match2 == "" then
                                match2 = str4
                            end

                            tbl43[#tbl43 + 1] = fn62(match2, tbl40.num)
                            n3 = n3 + #match2
                        end
                    else
                        local n5 = n3 + 1

                        while n5 <= n4 do
                            local str5 = str3:sub(n5, n5)
                            if str5 == "\\" then
                                n5 = n5 + 2
                                continue
                            end

                            if str5 == str4 then
                                break
                            end
                            n5 = n5 + 1
                        end

                        tbl43[#tbl43 + 1] = fn62(str3:sub(n3, n5), tbl40.str)
                        n3 = n5 + 1
                    end
                end
            end

            tbl42[#tbl42 + 1] = table.concat(tbl43)
        end
    end

    return tbl42, tbl41
end

fn47 = function()
    local srcList = tbl33.srcList
    if not srcList then
        return
    end
    fn57(srcList)
    local selected = tbl15.Selected
    local visible = false

    pcall(function()
        visible = selected:IsA("LuaSourceContainer")
    end)

    local srcEmpty = tbl33.srcEmpty
    local visible2

    if visible then
        visible2 = false
    else
        visible2 = true
    end

    srcEmpty.Visible = visible2
    tbl33.srcBar.Visible = visible
    tbl33.srcText = nil
    if not visible then
        return
    end
    tbl33.srcInfo.Text = fn("dex_decompiling")

    task.spawn(function()
        local v4, v5 = tbl13.readSource(selected)
        if tbl15.Selected ~= selected then
            return
        end

        if not v4 then
            tbl33.srcInfo.Text = fn("dex_src_none")
            return
        end
        tbl33.srcText = v4
        local tbl41 = {}

        for match in (v4 .. "\n"):gmatch("(.-)\r?\n") do
            tbl41[#tbl41 + 1] = match
        end

        tbl33.srcInfo.Text = fn("dex_src_info", tbl3.commas(#tbl41), v5)
        local pendingLine = tbl33.pendingLine
        tbl33.pendingLine = nil
        local n3 = 1

        if pendingLine and pendingLine > 6000 then
            n3 = math.max(1, pendingLine - 3000)
        end

        local n4 = math.min(#tbl41, n3 + 5999)
        local n5 = 0
        local v6 = nil
        local n6 = n3 - 160
        local n7 = n4 + 0

        while true do
            local n8 = n6 + 160
            if n8 > n7 then
                break
            end

            if tbl15.Selected ~= selected then
                return
            end
            local n9 = n5 + 1
            n5 = n9
            local n10 = math.min(n8 + 160 - 1, n4)
            local tbl42 = {}
            local tbl43 = {}
            local v7 = tbl43

            for i = n8, n10 do
                tbl42[#tbl42 + 1] = tostring(i)
            end

            local v8 = n7
            n6 = n8
            n7 = v8
            local ok, result, result2 = pcall(fn63, tbl41, n8, n10, v6)
            local flag = ok and type(result) == "table"

            if flag then
                v6 = result2
                v7 = result
            else
                for i = n8, n10 do
                    tbl43[#tbl43 + 1] = tbl41[i]
                end

                n6 = n8
                n7 = v8
            end

            local Frame = fn15("Frame", {
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.XY,
                Size = UDim2.fromOffset(0, 0),
                LayoutOrder = n9,
                Parent = srcList,
            })

            local Frame2 = nil

            if pendingLine and n8 <= pendingLine and pendingLine <= n10 then
                Frame2 = fn15("Frame", {
                    BackgroundColor3 = tbl2.accent,
                    BackgroundTransparency = 0.86,
                    Size = UDim2.fromOffset(4000, 14),
                    Position = UDim2.fromOffset(-6, 0),
                    ZIndex = 1,
                    Parent = Frame,
                })
            end

            fn26({
                Name = "_dyn",
                Text = table.concat(tbl42, "\n"),
                FontFace = tbl19.mono,
                TextSize = 12,
                TextColor3 = tbl2.faint,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextYAlignment = Enum.TextYAlignment.Top,
                LineHeight = 1.15,
                AutomaticSize = Enum.AutomaticSize.Y,
                Size = UDim2.fromOffset(38, 0),
                ZIndex = 2,
                Parent = Frame,
            })

            local v9 = fn26({
                Name = "_dyn",
                Text = table.concat(v7, "\n"),
                RichText = flag,
                FontFace = tbl19.mono,
                TextSize = 12,
                TextColor3 = Color3.fromRGB(206, 204, 218),
                TextYAlignment = Enum.TextYAlignment.Top,
                LineHeight = 1.15,
                AutomaticSize = Enum.AutomaticSize.XY,
                Position = UDim2.fromOffset(50, 0),
                Size = UDim2.fromOffset(0, 0),
                ZIndex = 2,
                Parent = Frame,
            })

            if Frame2 then
                local n11 = n10 - n8 + 1
                local n12 = pendingLine - n8

                task.defer(function()
                    task.wait()
                    local n13 = v9.TextBounds.Y / math.max(1, n11)
                    local n14 = n13

                    if n13 <= 0 then
                        n14 = 13.8
                    end

                    local scale = tbl33.scale.Scale
                    local udim2 = UDim2.fromOffset(4000, n14)
                    Frame2.Size = udim2
                    local udim22 = UDim2.fromOffset(-6, n12 * n14)
                    Frame2.Position = udim22
                    srcList.CanvasPosition = Vector2.new(0, math.max(0, (Frame.AbsolutePosition.Y - srcList.AbsolutePosition.Y) / scale + srcList.CanvasPosition.Y + n12 * n14 - 80))
                end)
            end

            if n9 % 4 == 0 then
                task.wait()
            end
        end

        if n4 < #tbl41 then
            fn26({
                Name = "_dyn",
                Text = fn("dex_src_cut", tbl3.commas(#tbl41 - n4)),
                TextColor3 = tbl2.warn,
                TextSize = 12,
                Size = UDim2.new(1, 0, 0, 24),
                LayoutOrder = 99999,
                Parent = srcList,
            })
        end
    end)
end

local function fn64()
    local argBox = tbl33.argBox
    local text = argBox and tbl33.argBox.Text or ""
    if text:match("^%s*$") then
        return table.pack()
    end
    local v4, v5 = v("return " .. text)

    if not v4 then
        error(v5)
    end

    return table.pack(v4())
end

local function fn65(arg)
    if not tbl15.Highlights[arg] then
        tbl15.Highlights[arg] = fn15("Highlight", {
            FillColor = tbl2.accent,
            FillTransparency = 0.7,
            OutlineColor = Color3.new(1, 1, 1),
            Adornee = arg,
            Parent = tbl3.guiParent(),
        })

        return "r_hl"
    end

    pcall(function()
        tbl15.Highlights[arg]:Destroy()
    end)

    tbl15.Highlights[arg] = nil
    return "r_unhl"
end

local function fn66()
    return true
end

local tbl41 = {
    {
        key = "b_fire",
        icon = "play",
        args = true,
        when = function(arg)
            local isRemoteEvent = arg:IsA("RemoteEvent")
            local isUnreliableRemoteEvent = isRemoteEvent or arg:IsA("UnreliableRemoteEvent") or arg:IsA("BindableEvent")
            return isUnreliableRemoteEvent
        end,
        run = function(arg)
            local v4 = fn64()

            if arg:IsA("BindableEvent") then
                arg:Fire(table.unpack(v4, 1, v4.n))
            else
                arg:FireServer(table.unpack(v4, 1, v4.n))
            end

            fn42("Fire " .. arg.Name .. "(" .. fn7(v4) .. ")", "success")
            return "r_fired"
        end,
    },
    {
        key = "b_invoke",
        icon = "send",
        args = true,
        when = function(arg)
            local isRemoteFunction = arg:IsA("RemoteFunction")
            local isBindableFunction = isRemoteFunction or arg:IsA("BindableFunction")
            return isBindableFunction
        end,
        run = function(arg)
            local v4 = fn64()

            task.spawn(function()
                local v5 = table.pack(pcall(function()
                    if not arg:IsA("BindableFunction") then
                        return arg:InvokeServer(table.unpack(v4, 1, v4.n))
                    end
                    return arg:Invoke(table.unpack(v4, 1, v4.n))
                end))

                if v5[1] then
                    fn42("Invoke " .. arg.Name .. " -> " .. fn7(table.pack(select(2, table.unpack(v5, 1, v5.n)))), "success")
                else
                    fn42("Invoke " .. arg.Name .. " failed: " .. tostring(v5[2]), "error")
                end
            end)

            return "r_invoked"
        end,
    },
    {
        key = "b_tp",
        icon = "map-pin",
        when = fn34,
        run = function(arg)
            local v4 = tbl3.hrp()
            local v5 = fn36(arg)
            if not v4 or not v5 then
                return
            end
            v4.CFrame = v5 + Vector3.new(0, 4, 0)
            return "r_tp"
        end,
    },
    {
        key = "b_view",
        icon = "monitor",
        when = fn34,
        run = function(viewing)
            local currentCamera = workspace.CurrentCamera

            if tbl33.viewing == viewing then
                currentCamera.CameraSubject = tbl3.humanoid()
                tbl33.viewing = nil
                return "r_unview"
            end

            local isBasePart = viewing:IsA("BasePart")
            local basePart = isBasePart and viewing

            if not basePart then
                local primaryPart = viewing.PrimaryPart
                basePart = primaryPart or viewing:FindFirstChildWhichIsA("BasePart", true)
            end

            currentCamera.CameraSubject = basePart
            tbl33.viewing = viewing
            return "r_view"
        end,
    },
    {
        key = "b_hl",
        icon = "highlighter",
        when = fn34,
        run = fn65,
    },
    {
        key = "b_copy_path",
        icon = "copy",
        when = fn66,
        run = function(arg)
            tbl3.clipboard(fn29(arg))
            return "r_copied"
        end,
    },
    {
        key = "b_watch",
        icon = "activity",
        when = fn66,
        run = function(arg)
            local v4 = tbl15.Watchers[arg]

            if not v4 then
                tbl15.Watchers[arg] = arg.Changed:Connect(function(arg2)
                    local ok, result = pcall(function()
                        return arg[arg2]
                    end)

                    local name = arg.Name
                    local str3 = tostring(arg2)
                    local str4 = ok and fn37(result) or "?"
                    fn42(name .. "." .. str3 .. " = " .. str4, "info")
                end)

                fn51()
                return "r_watch"
            end

            v4:Disconnect()
            tbl15.Watchers[arg] = nil
            fn51()
            return "r_unwatch"
        end,
    },
    {
        key = "b_clone",
        icon = "layers",
        when = fn66,
        run = function(arg)
            local clone = arg:Clone()
            clone.Parent = arg.Parent
            tbl15.reveal(clone)
            return "r_cloned"
        end,
    },
    {
        key = "b_bring",
        icon = "navigation",
        when = fn34,
        run = function(arg)
            local v4 = tbl3.hrp()
            if not v4 then
                return
            end
            local cFrame = v4.CFrame * CFrame.new(0, 0, -6)

            if arg:IsA("BasePart") then
                arg.CFrame = cFrame
            else
                arg:PivotTo(cFrame)
            end

            return "r_moved"
        end,
    },
    {
        key = "b_anchor",
        icon = "pin",
        when = fn35,
        run = function(arg)
            local anchored

            if arg.Anchored then
                anchored = false
            else
                anchored = true
            end

            arg.Anchored = anchored
            local anchored2 = arg.Anchored
            local str3 = anchored2 and "r_anchored" or "r_unanchored"
            return str3
        end,
    },
    {
        key = "b_collide",
        icon = "square",
        when = fn35,
        run = function(arg)
            local canCollide

            if arg.CanCollide then
                canCollide = false
            else
                canCollide = true
            end

            arg.CanCollide = canCollide
            local canCollide2 = arg.CanCollide
            local str3 = canCollide2 and "r_col_on" or "r_col_off"
            return str3
        end,
    },
}

local tbl42 = {
    key = "b_delete",
    icon = "trash-2",
    run = function(arg)
        local parent = arg.Parent
        arg:Destroy()
        tbl15.Selected = nil
        fn41(nil)
        fn53()

        if parent then
            tbl15.reveal(parent)
        end

        return "r_deleted"
    end,
}

local function fn67(arg, arg2)
    local ok, result = pcall(arg.when, arg2)
    local v4 = ok and result
    return v4
end

local function fn68(arg)
    local selected = tbl15.Selected
    if not selected then
        return
    end
    local ok, result = pcall(arg.run, selected)

    if ok then
        local str3 = result or "r_done"
        toast(fn(str3), "success")
    else
        toast(fn("r_err") .. ": " .. tostring(result):gsub("^.-:%d+: ", ""), "error")
    end

    fn44()
end

local function fn69(arg, arg2, arg3, arg4, arg5)
    local flag = arg3 == "primary"

    local TextButton = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = tbl2.bg2,
        BackgroundTransparency = 0,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 28),
        LayoutOrder = arg4,
        Parent = arg,
    })

    fn16(TextButton, 8)
    fn17(TextButton, Color3.new(1, 1, 1), 0.95)
    local UIScale = fn15("UIScale", {Parent = TextButton})

    TextButton.MouseButton1Down:Connect(function()
        tbl3.tween(UIScale, 0.08, {Scale = 0.97}, Enum.EasingStyle.Quad)
    end)

    TextButton.MouseButton1Up:Connect(function()
        tbl3.tween(UIScale, 0.3, {Scale = 1}, Enum.EasingStyle.Quint)
    end)

    fn18(TextButton, 9, 10, 0, 0)

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = TextButton,
    })

    if arg5 then
        local accent = flag and tbl2.accent or tbl2.dim
        fn25(arg5, 12, accent, TextButton, {LayoutOrder = 1})
    end

    fn26({
        Text = arg2,
        FontFace = tbl19.med,
        TextSize = 12,
        TextColor3 = tbl2.text,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 26),
        LayoutOrder = 2,
        Parent = TextButton,
    })

    TextButton.MouseEnter:Connect(function()
        tbl3.tween(TextButton, 0.15, {BackgroundColor3 = tbl2.bg3})
    end)

    TextButton.MouseLeave:Connect(function()
        tbl3.tween(TextButton, 0.18, {BackgroundColor3 = tbl2.bg2})
        tbl3.tween(UIScale, 0.25, {Scale = 1}, Enum.EasingStyle.Quint)
    end)

    return TextButton
end

fn49 = function()
    local actions = tbl33.actions
    if not actions then
        return
    end
    fn57(actions)
    local selected = tbl15.Selected
    if not selected then
        return
    end
    local tbl43 = {}
    local flag = false

    for i, v4 in ipairs(tbl41) do
        if fn67(v4, selected) and v4.args then
            flag = true
            tbl43[#tbl43 + 1] = v4
        end
    end

    if not flag then
        return
    end

    if flag then
        local Frame = fn15("Frame", {
            BackgroundColor3 = tbl2.bg2,
            Size = UDim2.new(1, 0, 0, 32),
            LayoutOrder = 1,
            Parent = actions,
        })

        fn16(Frame, 8)
        local v4 = fn17(Frame, tbl2.accent, 1)

        fn26({
            Text = fn("dex_args"),
            TextColor3 = tbl2.faint,
            FontFace = tbl19.semi,
            TextSize = 11,
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(0, 80, 1, 0),
            Parent = Frame,
        })

        local tbl44 = {Class = "TextBox", Name = "_dyn"}
        local argText = tbl33.argText
        local text = argText or ""
        tbl44.Text = text
        tbl44.PlaceholderText = "1, \"text\", true"
        tbl44.PlaceholderColor3 = tbl2.faint
        tbl44.FontFace = tbl19.mono
        tbl44.TextSize = 12
        tbl44.ClearTextOnFocus = false
        tbl44.Position = UDim2.fromOffset(92, 0)
        tbl44.Size = UDim2.new(1, -104, 1, 0)
        tbl44.Parent = Frame
        tbl33.argBox = fn26(tbl44)

        tbl33.argBox:GetPropertyChangedSignal("Text"):Connect(function()
            tbl33.argText = tbl33.argBox.Text
        end)

        tbl33.argBox.Focused:Connect(function()
            v4.Transparency = 0.4
        end)

        tbl33.argBox.FocusLost:Connect(function()
            v4.Transparency = 1
        end)
    else
        tbl33.argBox = nil
    end

    local n3 = 0

    local function fn70(arg, arg2, arg3, arg4)
        n3 = n3 + 1

        local TextButton = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = tbl2.bg2,
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 30),
            LayoutOrder = 10 + n3,
            Parent = actions,
        })

        fn16(TextButton, 7)
        fn18(TextButton, 9, 11, 0, 0)

        fn15("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TextButton,
        })

        local accent = arg3 and tbl2.accent or tbl2.dim
        local v4 = fn25(arg2, 14, accent, TextButton, {LayoutOrder = 1})
        local tbl44 = {Text = arg, FontFace = tbl19.med, TextSize = 12}
        local text = arg3 and tbl2.text or Color3.fromRGB(200, 198, 212)
        tbl44.TextColor3 = text
        tbl44.AutomaticSize = Enum.AutomaticSize.X
        tbl44.Size = UDim2.fromOffset(0, 30)
        tbl44.LayoutOrder = 2
        tbl44.Parent = TextButton
        local v5 = fn26(tbl44)

        TextButton.MouseEnter:Connect(function()
            TextButton.BackgroundTransparency = 0
            v5.TextColor3 = tbl2.text

            if not arg3 then
                v4.ImageColor3 = tbl2.text
            end
        end)

        TextButton.MouseLeave:Connect(function()
            TextButton.BackgroundTransparency = 1
            local text2 = arg3 and tbl2.text or Color3.fromRGB(200, 198, 212)
            v5.TextColor3 = text2

            if not arg3 then
                v4.ImageColor3 = tbl2.dim
            end
        end)

        TextButton.MouseButton1Click:Connect(function()
            arg4(TextButton, v5)
        end)

        return TextButton
    end

    for i, v4 in ipairs(tbl43) do
        local v5 = fn(v4.key)
        local icon = v4.icon
        local flag2 = i == 1

        fn70(v5, icon, flag2, function()
            fn68(v4)
        end)
    end
end

local tbl43 = {
    {
        "m_copy_name",
        function(arg)
            tbl3.clipboard(arg.Name)
            return "r_copied"
        end,
        nil,
        icon = "clipboard",
    },
    {
        "m_copy_props",
        function(arg)
            local tbl43 = {"-- " .. fn29(arg)}

            for i, v4 in ipairs(tbl17) do
                local ok, result = pcall(function()
                    return arg[v4]
                end)

                if ok and result ~= nil then
                    tbl43[#tbl43 + 1] = v4 .. " = " .. fn6(result)
                end
            end

            tbl3.clipboard(table.concat(tbl43, "\n"))
            return "r_copied"
        end,
        nil,
        icon = "code",
    },
    {
        "m_copy_children",
        function(arg)
            local tbl43 = {}

            for i, v4 in ipairs(fn33(arg)) do
                tbl43[#tbl43 + 1] = v4.Name .. "  [" .. v4.ClassName .. "]"
            end

            tbl3.clipboard(table.concat(tbl43, "\n"))
            return "r_copied"
        end,
        nil,
        icon = "layers",
    },
    false,
    {
        "m_scale_up",
        function(arg)
            arg.Size = arg.Size * 2
            return "r_scaled"
        end,
        fn35,
        icon = "maximize-2",
    },
    {
        "m_scale_down",
        function(arg)
            arg.Size = arg.Size / 2
            return "r_scaled"
        end,
        fn35,
        icon = "minus",
    },
    {
        "m_rotate",
        function(arg)
            arg.CFrame = arg.CFrame * CFrame.Angles(0, math.rad(90), 0)
            return "r_rotated"
        end,
        fn35,
        icon = "repeat",
    },
    {
        "m_color",
        function(arg)
            arg.Color = Color3.fromHSV(math.random(), 0.6, 0.95)
            return "r_colored"
        end,
        fn35,
        icon = "palette",
    },
    false,
    {
        "m_expand",
        function(arg)
            tbl15.Expanded[arg] = true

            for i, child in ipairs(arg:GetChildren()) do
                tbl15.Expanded[child] = true
            end

            fn53()
            return "r_done"
        end,
        nil,
        icon = "chevron-down",
    },
    {
        "m_collapse",
        function(arg)
            for k in pairs(tbl15.Expanded) do
                if k == arg or k:IsDescendantOf(arg) then
                    tbl15.Expanded[k] = nil
                end
            end

            fn53()
            return "r_done"
        end,
        nil,
        icon = "minus",
    },
    {
        "m_to_workspace",
        function(arg)
            arg.Parent = workspace
            tbl15.reveal(arg)
            return "r_moved"
        end,
        nil,
        icon = "arrow-right",
    },
}

fn43 = function()
    local selected = tbl15.Selected
    local tbl44 = {}

    for i, v4 in ipairs(tbl41) do
        if selected and fn67(v4, selected) and not v4.args then
            tbl44[#tbl44 + 1] = {v4.key, v4.run, nil, icon = v4.icon}
        end
    end

    tbl44[#tbl44 + 1] = false

    for i, v4 in ipairs(tbl43) do
        tbl44[#tbl44 + 1] = v4
    end

    tbl44[#tbl44 + 1] = false

    tbl44[#tbl44 + 1] = {
        tbl42.key,
        tbl42.run,
        nil,
        icon = tbl42.icon,
        danger = true,
        confirm = true,
    }

    return tbl44
end

local function fn70()
    if tbl15.Gui then
        return
    end
    local v4 = tbl3.guiParent()
    local ncoreExplorer = v4:FindFirstChild("NcoreExplorer")

    if ncoreExplorer then
        ncoreExplorer:Destroy()
    end

    local ScreenGui = fn15("ScreenGui", {
        Name = "NcoreExplorer",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 9000,
        Enabled = false,
        Parent = v4,
    })

    tbl15.Gui = ScreenGui
    tbl8.addExtra("explorer", ScreenGui)

    local Frame = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(900, 580),
        Parent = ScreenGui,
    })

    tbl33.holder = Frame
    tbl33.scale = fn15("UIScale", {Scale = 1, Parent = Frame})

    tbl33.shadow = fn15("ImageLabel", {
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.6,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 4),
        Size = UDim2.new(1, 30, 1, 30),
        ZIndex = 0,
        Parent = Frame,
    })

    local Frame2 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg0,
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
        Parent = Frame,
    })

    fn16(Frame2, 14)
    fn17(Frame2, Color3.new(1, 1, 1), 0.95)

    fn15("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(165, 165, 172)),
        Parent = Frame2,
    })

    tbl33.win = Frame2
    tbl33.shell = Frame2

    tbl33.cover = fn15("Frame", {
        BackgroundColor3 = tbl2.bg0,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 100,
        Parent = Frame2,
    })

    fn16(tbl33.cover, 14)

    Frame2.MouseEnter:Connect(function()
        tbl33.hovering = true
    end)

    Frame2.MouseLeave:Connect(function()
        tbl33.hovering = false
    end)

    local Frame3 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg1,
        BackgroundTransparency = 0.35,
        Size = UDim2.new(0, 58, 1, 0),
        Visible = false,
        Parent = Frame2,
    })

    fn16(Frame3, 12)

    fn15("Frame", {
        BackgroundColor3 = tbl2.bg1,
        BackgroundTransparency = 0.35,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 14, 1, 0),
        Parent = Frame3,
    })

    fn15("Frame", {
        BackgroundColor3 = tbl2.line,
        BackgroundTransparency = 0.2,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Parent = Frame3,
    })

    tbl33.rail = Frame3

    local Frame4 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -0.0, 1, 0),
        ClipsDescendants = true,
        Parent = Frame2,
    })

    local n3 = 284

    local Frame5 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 284, 1, 0),
        Parent = Frame4,
    })

    local function fn71(parent, arg, position, arg2, arg3, arg4)
        local n4 = arg3 or 30
        local v5 = n4

        local tbl44 = {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = tbl2.bg3,
            BackgroundTransparency = 1,
        }

        local vector2 = arg2 or Vector2.new(1, 0.5)
        tbl44.AnchorPoint = vector2
        tbl44.Position = position
        tbl44.Size = UDim2.fromOffset(v5, v5)
        tbl44.Parent = parent
        local TextButton = fn15("TextButton", tbl44)
        fn16(TextButton, 7)

        local v6 = fn25(arg, math.floor(v5 / 2), tbl2.dim, TextButton, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        })

        TextButton.MouseEnter:Connect(function()
            tbl3.tween(TextButton, 0.12, {BackgroundTransparency = 0.1})
            local text = arg4 or tbl2.text
            v6.ImageColor3 = text
        end)

        TextButton.MouseLeave:Connect(function()
            if not TextButton:GetAttribute("on") then
                tbl3.tween(TextButton, 0.15, {BackgroundTransparency = 1})
                v6.ImageColor3 = tbl2.dim
            end
        end)

        return TextButton, v6
    end

    local Frame6 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 58),
        Parent = Frame4,
    })

    fn15("Frame", {
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.96,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = Frame6,
    })

    local Frame7 = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, -1),
        Size = UDim2.fromOffset(54, 14),
        Parent = Frame6,
    })

    local tbl44 = {}

    local function fn72(arg, arg2, arg3)
        local TextButton = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = arg2,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset((arg - 1) * 20 + 7, 7),
            Size = UDim2.fromOffset(14, 14),
            Parent = Frame7,
        })

        fn15("UICorner", {CornerRadius = UDim.new(1, 0), Parent = TextButton})
        fn17(TextButton, Color3.new(0, 0, 0), 0.75)

        tbl44[#tbl44 + 1] = fn25(arg3, 8, Color3.fromRGB(60, 20, 20), TextButton, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            ImageTransparency = 1,
        })

        TextButton.MouseButton1Down:Connect(function()
            tbl3.tween(TextButton, 0.1, {BackgroundColor3 = arg2:Lerp(Color3.new(0, 0, 0), 0.25)})
        end)

        TextButton.MouseButton1Up:Connect(function()
            tbl3.tween(TextButton, 0.2, {BackgroundColor3 = arg2})
        end)

        TextButton.MouseLeave:Connect(function()
            tbl3.tween(TextButton, 0.2, {BackgroundColor3 = arg2})
        end)

        return TextButton
    end

    local tbl45 = {
        fn72(1, Color3.fromRGB(255, 95, 87), "x"),
        fn72(2, Color3.fromRGB(254, 188, 46), "minus"),
        fn72(3, Color3.fromRGB(40, 200, 64), "maximize-2"),
    }

    Frame7.MouseEnter:Connect(function()
        for i, v5 in ipairs(tbl44) do
            tbl3.tween(v5, 0.15, {ImageTransparency = 0.15})
        end
    end)

    Frame7.MouseLeave:Connect(function()
        for i, v5 in ipairs(tbl44) do
            tbl3.tween(v5, 0.15, {ImageTransparency = 1})
        end
    end)

    local Frame8 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(88, 0),
        Size = UDim2.new(0, 300, 1, 0),
        Parent = Frame6,
    })

    local ncHeaderLogo = fn15("ImageLabel", {
        BackgroundTransparency = 1,
        Image = tbl3.ncLogoSync() or "",
        ScaleType = Enum.ScaleType.Fit,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(30, 30),
        Parent = Frame8,
    })
    fn16(ncHeaderLogo, 8)
    tbl3.applyNcLogo(ncHeaderLogo)

    fn26({
        Text = "NC HUB",
        FontFace = tbl19.bold,
        TextSize = 14,
        Position = UDim2.fromOffset(40, 11),
        Size = UDim2.new(1, -40, 0, 18),
        Parent = Frame8,
    })

    local Frame9 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(40, 29),
        Size = UDim2.new(1, -40, 0, 16),
        Parent = Frame8,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame9,
    })

    fn26({
        Text = "Null Core",
        FontFace = tbl19.med,
        TextSize = 12,
        TextColor3 = tbl2.dim,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 16),
        LayoutOrder = 1,
        Parent = Frame9,
    })

    fn26({
        Text = "/",
        FontFace = tbl19.bold,
        TextSize = 12,
        TextColor3 = tbl2.faint,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 16),
        LayoutOrder = 2,
        Parent = Frame9,
    })

    tbl33.crumb = fn26({
        Name = "_dyn",
        Text = fn("dex_title"),
        FontFace = tbl19.semi,
        TextSize = 12,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 16),
        LayoutOrder = 3,
        Parent = Frame9,
    })

    fn15("Frame", {
        BackgroundTransparency = 1,
        Visible = false,
        Parent = Frame6,
    })

    local Frame10 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg2,
        BackgroundTransparency = 0.4,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -90, 0.5, -1),
        Size = UDim2.fromOffset(212, 34),
        Parent = Frame6,
    })

    fn15("UICorner", {CornerRadius = UDim.new(0, 10), Parent = Frame10})
    fn18(Frame10, 3, 3, 3, 3)

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame10,
    })

    local tbl46 = {}

    local function shade()
        local accent = tbl2.accent

        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, accent:Lerp(tbl2.bg2, 0.45)),
            ColorSequenceKeypoint.new(0.45, accent:Lerp(tbl2.bg2, 0.78)),
            ColorSequenceKeypoint.new(1, tbl2.bg2:Lerp(Color3.new(0, 0, 0), 0.15)),
        })
    end

    tbl33.shade = shade

    local function fn73(arg, arg2, arg3, arg4)
        local TextButton = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1,
            Size = UDim2.new(0.5, -2, 1, 0),
            LayoutOrder = arg4,
            Parent = Frame10,
        })

        fn15("UICorner", {CornerRadius = UDim.new(0, 8), Parent = TextButton})
        fn15("UIGradient", {Color = shade(), Parent = TextButton})

        local Frame11 = fn15("Frame", {
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(0, 28),
            Parent = TextButton,
        })

        fn15("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Frame11,
        })

        local v5 = fn25(arg3, 13, tbl2.dim, Frame11, {LayoutOrder = 1})

        local v6 = fn26({
            Text = arg2,
            FontFace = tbl19.semi,
            TextSize = 12,
            TextColor3 = tbl2.dim,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 28),
            LayoutOrder = 2,
            Parent = Frame11,
        })

        tbl46[arg] = {b = TextButton, ic = v5, lb = v6}

        TextButton.MouseEnter:Connect(function()
            if not tbl46[arg].on then
                v6.TextColor3 = tbl2.text
                v5.ImageColor3 = tbl2.text
            end
        end)

        TextButton.MouseLeave:Connect(function()
            if not tbl46[arg].on then
                v6.TextColor3 = tbl2.dim
                v5.ImageColor3 = tbl2.dim
            end
        end)

        TextButton.MouseButton1Click:Connect(function()
            if tbl33.layoutDock then
                local layoutDock = tbl33.layoutDock
                local str3 = arg == "spy" and "full" or "auto"
                layoutDock(str3)
            end
        end)
    end

    fn73("dex", fn("dex_title"), "layers", 1)
    fn73("spy", "Remote Spy", "radio", 2)

    tbl33.paintMode = function(arg)
        for k, v5 in pairs(tbl46) do
            local on = k == arg
            v5.on = on
            local tween = tbl3.tween
            local b = v5.b
            local tbl47 = {}
            local backgroundTransparency = on and 0 or 1
            tbl47.BackgroundTransparency = backgroundTransparency
            tween(b, 0.2, tbl47)
            local lb = v5.lb
            local text = on and tbl2.text or tbl2.dim
            lb.TextColor3 = text
            local ic = v5.ic
            local text2 = on and tbl2.text or tbl2.dim
            ic.ImageColor3 = text2
        end
    end

    tbl33.paintMode("dex")
    local v5 = fn71(Frame6, "refresh-cw", UDim2.new(1, -16, 0.5, -1), nil, 30)
    local v6, v7 = fn71(Frame6, "crosshair", UDim2.new(1, -50, 0.5, -1), nil, 30)
    local flag = false
    local flag2 = false
    local vector2 = nil
    local v8 = nil
    local vector22 = Vector2.new(Frame.Position.X.Offset, Frame.Position.Y.Offset)
    local n4 = vector22

    local function fn74(arg)
        Frame.Position = UDim2.new(0.5, math.floor(arg.X + 0.5), 0.5, math.floor(arg.Y + 0.5))
    end

    local dragConn = nil
    local function stopDragLoop()
        if dragConn then
            pcall(function() dragConn:Disconnect() end)
            dragConn = nil
        end
    end
    local function ensureDragLoop()
        if dragConn then return end
        dragConn = RunService.RenderStepped:Connect(function(deltaTime)
            if not ScreenGui.Enabled then
                stopDragLoop()
                return
            end
            if vector22 == n4 then
                if not flag then stopDragLoop() end
                return
            end
            local v9 = vector22:Lerp(n4, 1 - math.exp(-20 * deltaTime))
            local v10 = v9
            if (n4 - v9).Magnitude < 0.5 then
                v10 = n4
            end
            vector22 = v10
            fn74(vector22)
            if vector22 == n4 and not flag then
                stopDragLoop()
            end
        end)
        fn40(dragConn)
    end

    Frame6.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flag = true
            flag2 = false
            vector2 = Vector2.new(input.Position.X, input.Position.Y)
            v8 = n4
        end
    end)

    fn40(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            flag = false
            flag2 = false
        end
    end))

    fn40(UserInputService.InputChanged:Connect(function(input)
        if not flag then
            return
        end

        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local n5 = Vector2.new(input.Position.X, input.Position.Y) - vector2
        if not flag2 and n5.Magnitude < 4 then
            return
        end
        flag2 = true
        n4 = v8 + n5
        ensureDragLoop()
    end))

    tbl33.setPos = function()
        local vector23 = Vector2.zero
        vector22 = Vector2.zero
        n4 = vector23
        fn74(vector22)
    end

    local Frame11 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 58),
        Size = UDim2.new(1, 0, 1, -84),
        ZIndex = 4,
        Parent = Frame4,
    })

    tbl33.body = Frame11

    local Frame12 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 12),
        Size = UDim2.new(1, 0, 1, -58),
        Parent = Frame11,
    })

    local function fn75(arg)
        local Frame13 = fn15("Frame", {
            BackgroundColor3 = tbl2.bg1,
            BackgroundTransparency = 0.12,
            Parent = arg,
        })

        fn16(Frame13, 12)
        fn17(Frame13, Color3.new(1, 1, 1), 0.95)
        return Frame13
    end

    local v9 = fn75(Frame12)
    local udim2 = UDim2.fromOffset(12, 0)
    local udim22 = UDim2.new(0, 272, 1, 0)
    v9.Position = udim2
    v9.Size = udim22
    local v10 = fn75(Frame12)
    local udim23 = UDim2.fromOffset(292, 0)
    local udim24 = UDim2.new(1, -304, 1, 0)
    v10.Position = udim23
    v10.Size = udim24

    local Frame13 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 10),
        Size = UDim2.new(1, -20, 1, -16),
        Parent = v9,
    })

    local Frame14 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.new(1, -32, 1, -24),
        Parent = v10,
    })

    local TextButton = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 280, 0, 58),
        Size = UDim2.new(0, 8, 1, -88),
        ZIndex = 6,
        Parent = Frame4,
    })

    local Frame15 = fn15("Frame", {
        BackgroundColor3 = tbl2.accent,
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromScale(0.5, 0),
        Size = UDim2.new(0, 2, 1, 0),
        ZIndex = 3,
        Parent = TextButton,
    })

    local flag3 = false
    local n5 = 0
    local n6 = 284

    TextButton.MouseEnter:Connect(function()
        tbl3.tween(Frame15, 0.15, {BackgroundTransparency = 0.6})
    end)

    TextButton.MouseLeave:Connect(function()
        if not flag3 then
            tbl3.tween(Frame15, 0.15, {BackgroundTransparency = 1})
        end
    end)

    TextButton.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local x = input.Position.X
            flag3 = true
            n5 = x
            n6 = n3
        end
    end)

    fn40(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and flag3 then
            flag3 = false
            tbl3.tween(Frame15, 0.2, {BackgroundTransparency = 1})
        end
    end))

    fn40(UserInputService.InputChanged:Connect(function(input)
        if flag3 and input.UserInputType == Enum.UserInputType.MouseMovement then
            n3 = math.clamp(n6 + (input.Position.X - n5) / tbl33.scale.Scale, 220, 460)
            Frame5.Size = UDim2.new(0, n3, 1, 0)
            v9.Size = UDim2.new(0, n3 - 12, 1, 0)
            v10.Position = UDim2.fromOffset(n3 + 8, 0)
            v10.Size = UDim2.new(1, -n3 - 8 - 12, 1, 0)
            TextButton.Position = UDim2.new(0, n3 - 4, 0, 58)
            fn44()
        end
    end))

    local color = Color3.fromRGB(20, 27, 36)

    local Frame16 = fn15("Frame", {
        BackgroundColor3 = color,
        Size = UDim2.new(1, 0, 0, 32),
        Parent = Frame13,
    })

    fn16(Frame16, 8)

    fn25("search", 14, tbl2.faint, Frame16, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0),
    })

    local v11 = fn26({
        Class = "TextBox",
        Name = "Search",
        Text = "",
        PlaceholderText = fn("dex_search"),
        PlaceholderColor3 = tbl2.faint,
        ClearTextOnFocus = false,
        TextSize = 13,
        FontFace = tbl19.reg,
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -60, 1, 0),
        Parent = Frame16,
    })

    tbl33.search = v11

    local TextButton2 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        Visible = false,
        Parent = Frame16,
    })

    fn25("x", 12, tbl2.faint, TextButton2, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
    })

    v11.Focused:Connect(function()
        tbl3.tween(Frame16, 0.18, {BackgroundColor3 = Color3.fromRGB(26, 36, 48)})
    end)

    v11.FocusLost:Connect(function()
        tbl3.tween(Frame16, 0.18, {BackgroundColor3 = color})
    end)

    local n7 = 0

    v11:GetPropertyChangedSignal("Text"):Connect(function()
        local visible = v11.Text ~= ""
        TextButton2.Visible = visible
        n7 = n7 + 1
        local v12 = n7

        task.delay(0.35, function()
            if v12 ~= n7 then
                return
            end
            tbl15.Query = fn2(v11.Text)
            fn53()
        end)
    end)

    TextButton2.MouseButton1Click:Connect(function()
        v11.Text = ""
    end)

    local Frame17 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 40),
        Size = UDim2.new(1, 0, 0, 24),
        Parent = Frame13,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame17,
    })

    local tbl47 = {}

    local function setChip(filter)
        tbl15.Filter = filter

        for k, v12 in pairs(tbl47) do
            local flag4 = k == filter
            local tween = tbl3.tween
            local tbl48 = {}
            local backgroundTransparency = flag4 and 0 or 1
            tbl48.BackgroundTransparency = backgroundTransparency
            local text = flag4 and tbl2.text or tbl2.faint
            tbl48.TextColor3 = text
            tween(v12, 0.18, tbl48)
        end
    end

    tbl33.setChip = setChip

    for i, v12 in ipairs(tbl18) do
        local v13 = fn26({
            Class = "TextButton",
            Text = fn(v12[2]),
            FontFace = tbl19.med,
            TextSize = 11,
            TextColor3 = tbl2.faint,
            AutoButtonColor = false,
            TextXAlignment = Enum.TextXAlignment.Center,
            BackgroundColor3 = color,
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 24),
            LayoutOrder = i,
            Parent = Frame17,
        })

        fn16(v13, 6)
        fn18(v13, 8, 8, 0, 0)
        tbl47[v12[1]] = v13

        v13.MouseButton1Click:Connect(function()
            setChip(v12[1])
            fn53()
        end)
    end

    setChip("All")

    local ScrollingFrame = fn15("ScrollingFrame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(-6, 72),
        Size = UDim2.new(1, 12, 1, -72),
        CanvasSize = UDim2.new(),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = tbl2.line2,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = Frame13,
    })

    tbl33.tree = ScrollingFrame
    ScrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(fn44)
    ScrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fn44)

    local Frame18 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 90),
        Parent = Frame14,
    })

    tbl33.empty = fn26({
        Text = fn("dex_none"),
        TextColor3 = tbl2.faint,
        TextSize = 13,
        FontFace = tbl19.reg,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = Frame18,
    })

    local Frame19 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = Frame18,
    })

    tbl33.headInfo = Frame19

    local Frame20 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 4),
        Size = UDim2.new(1, -40, 0, 22),
        Parent = Frame19,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame20,
    })

    tbl33.headIcon = fn15("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(16, 16),
        LayoutOrder = 1,
        Parent = Frame20,
    })

    tbl33.headName = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.semi,
        TextSize = 16,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 22),
        LayoutOrder = 2,
        Parent = Frame20,
    })

    fn15("UISizeConstraint", {MaxSize = Vector2.new(300, 22), Parent = tbl33.headName})

    local Frame21 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg3,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 18),
        LayoutOrder = 3,
        Parent = Frame20,
    })

    fn16(Frame21, 4)
    fn18(Frame21, 6, 6, 0, 0)

    tbl33.headClass = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.mono,
        TextSize = 10,
        TextColor3 = tbl2.dim,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 18),
        Parent = Frame21,
    })

    tbl33.headPath = fn26({
        Class = "TextButton",
        Name = "_dyn",
        Text = "",
        AutoButtonColor = false,
        FontFace = tbl19.mono,
        TextSize = 11,
        TextColor3 = Color3.fromRGB(125, 211, 252),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(0, 30),
        Size = UDim2.new(1, 0, 0, 14),
        Parent = Frame19,
    })

    tbl33.headPath.MouseEnter:Connect(function()
        tbl33.headPath.TextColor3 = tbl2.text
    end)

    tbl33.headPath.MouseLeave:Connect(function()
        tbl33.headPath.TextColor3 = Color3.fromRGB(125, 211, 252)
    end)

    tbl33.headPath.MouseButton1Click:Connect(function()
        if tbl15.Selected then
            tbl3.clipboard(fn29(tbl15.Selected))
            toast(fn("r_copied"))
        end
    end)

    local Frame22 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 54),
        Size = UDim2.new(1, 0, 0, 32),
        Parent = Frame19,
    })

    fn15("UIGridLayout", {
        CellSize = UDim2.new(0.3333333333333333, -6, 1, 0),
        CellPadding = UDim2.fromOffset(8, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame22,
    })

    local function fn76(arg, arg2, arg3)
        local TextButton3 = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = tbl2.bg2,
            LayoutOrder = arg2,
            Parent = Frame22,
        })

        fn16(TextButton3, 9)
        fn17(TextButton3, Color3.new(1, 1, 1), 0.95)

        fn15("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 206)),
            Parent = TextButton3,
        })

        local UIScale = fn15("UIScale", {Parent = TextButton3})

        fn26({
            Text = arg,
            FontFace = tbl19.semi,
            TextSize = 13,
            TextColor3 = tbl2.text,
            TextXAlignment = Enum.TextXAlignment.Center,
            Size = UDim2.fromScale(1, 1),
            Parent = TextButton3,
        })

        TextButton3.MouseEnter:Connect(function()
            tbl3.tween(TextButton3, 0.18, {BackgroundColor3 = tbl2.bg3})
        end)

        TextButton3.MouseLeave:Connect(function()
            tbl3.tween(TextButton3, 0.18, {BackgroundColor3 = tbl2.bg2})
            tbl3.tween(UIScale, 0.25, {Scale = 1}, Enum.EasingStyle.Quint)
        end)

        TextButton3.MouseButton1Down:Connect(function()
            tbl3.tween(UIScale, 0.08, {Scale = 0.97}, Enum.EasingStyle.Quad)
        end)

        TextButton3.MouseButton1Up:Connect(function()
            tbl3.tween(UIScale, 0.3, {Scale = 1}, Enum.EasingStyle.Quint)
        end)

        TextButton3.MouseButton1Click:Connect(function()
            arg3(TextButton3)
        end)

        return TextButton3
    end

    fn76(fn("b_copy_path"), 1, function()
        if tbl15.Selected then
            tbl3.clipboard(fn29(tbl15.Selected))
            toast(fn("r_copied"))
        end
    end)

    fn76(fn("dex_t_src"), 2, function()
        fn50("src")
    end)

    fn76(fn("dex_more"), 3, function(arg)
        if not tbl15.Selected or not tbl33.openMenu then
            return
        end
        local absolutePosition = arg.AbsolutePosition
        local absoluteSize = arg.AbsoluteSize
        tbl33.openMenu(Vector2.new(absolutePosition.X + absoluteSize.X - 200, absolutePosition.Y + absoluteSize.Y + 6), fn43())
    end)

    local Frame23 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 96),
        Size = UDim2.new(1, 0, 0, 30),
        Parent = Frame14,
    })

    fn15("Frame", {
        BackgroundColor3 = tbl2.line,
        BackgroundTransparency = 0.5,
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = Frame23,
    })

    local Frame24 = fn15("Frame", {
        BackgroundColor3 = tbl2.accent,
        Size = UDim2.fromOffset(40, 2),
        Position = UDim2.new(0, 0, 1, -2),
        ZIndex = 2,
        Parent = Frame23,
    })

    fn16(Frame24, 1)

    local Frame25 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = Frame23,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 18),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame25,
    })

    local Frame26 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 134),
        Size = UDim2.new(1, 0, 1, -134),
        ClipsDescendants = true,
        Parent = Frame14,
    })

    tbl33.content = Frame26
    tbl33.tabsF = Frame23

    local Frame27 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = Frame14,
    })

    tbl33.emptyCard = Frame27

    fn26({
        Text = fn("dex_none"),
        FontFace = tbl19.semi,
        TextSize = 16,
        Position = UDim2.fromOffset(0, 10),
        Size = UDim2.new(1, 0, 0, 22),
        Parent = Frame27,
    })

    fn26({
        Text = fn("sel_hint"),
        FontFace = tbl19.reg,
        TextSize = 12,
        TextColor3 = tbl2.faint,
        TextWrapped = true,
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 32),
        Parent = Frame27,
    })

    local Frame28 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 78),
        Size = UDim2.new(1, 0, 0, 124),
        Parent = Frame27,
    })

    fn15("UIGridLayout", {
        CellSize = UDim2.new(0.5, -5, 0, 56),
        CellPadding = UDim2.fromOffset(10, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame28,
    })

    local tbl48 = {}

    for i, v12 in ipairs({"st_game", "place", "inst", "st_players"}) do
        local Frame29 = fn15("Frame", {
            BackgroundColor3 = tbl2.bg2,
            LayoutOrder = i,
            Parent = Frame28,
        })

        fn16(Frame29, 9)
        fn17(Frame29, tbl2.line, 0.3)
        local str3 = v12 == "place" and "Place ID" or v12 == "inst" and "Instances" or fn(v12)

        fn26({
            Name = "_dyn",
            Text = str3,
            FontFace = tbl19.med,
            TextSize = 11,
            TextColor3 = tbl2.faint,
            Position = UDim2.fromOffset(12, 9),
            Size = UDim2.new(1, -24, 0, 14),
            Parent = Frame29,
        })

        tbl48[v12] = fn26({
            Name = "_dyn",
            Text = "-",
            FontFace = tbl19.semi,
            TextSize = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(12, 26),
            Size = UDim2.new(1, -24, 0, 20),
            Parent = Frame29,
        })
    end

    local TextButton3 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = tbl2.bg2,
        Position = UDim2.fromOffset(0, 214),
        Size = UDim2.fromOffset(150, 34),
        Parent = Frame27,
    })

    fn16(TextButton3, 9)
    fn17(TextButton3, Color3.new(1, 1, 1), 0.95)

    fn15("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 206)),
        Parent = TextButton3,
    })

    local UIScale = fn15("UIScale", {Parent = TextButton3})

    local Frame29 = fn15("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.X,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(0, 34),
        Parent = TextButton3,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame29,
    })

    local crosshair = fn25("crosshair", 14, tbl2.dim, Frame29, {LayoutOrder = 1})

    fn26({
        Text = fn("dex_pick"),
        FontFace = tbl19.semi,
        TextSize = 12,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 34),
        LayoutOrder = 2,
        Parent = Frame29,
    })

    TextButton3.MouseEnter:Connect(function()
        tbl3.tween(TextButton3, 0.18, {BackgroundColor3 = tbl2.bg3})
        crosshair.ImageColor3 = tbl2.text
    end)

    TextButton3.MouseLeave:Connect(function()
        tbl3.tween(TextButton3, 0.18, {BackgroundColor3 = tbl2.bg2})
        crosshair.ImageColor3 = tbl2.dim
        tbl3.tween(UIScale, 0.25, {Scale = 1}, Enum.EasingStyle.Quint)
    end)

    TextButton3.MouseButton1Down:Connect(function()
        tbl3.tween(UIScale, 0.08, {Scale = 0.97}, Enum.EasingStyle.Quad)
    end)

    TextButton3.MouseButton1Up:Connect(function()
        tbl3.tween(UIScale, 0.3, {Scale = 1}, Enum.EasingStyle.Quint)
    end)

    TextButton3.MouseButton1Click:Connect(function()
        if tbl15.setPicking then
            tbl15.setPicking(true)
        end
    end)

    tbl33.paintEmpty = function()
        tbl48.place.Text = tostring(game.PlaceId)
        tbl48.st_players.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers

        task.spawn(function()
            local ok, result = pcall(function()
                return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
            end)

            local stGame = tbl48.st_game
            local name = ok and type(result) == "table" and result.Name or "Roblox"
            stGame.Text = name
        end)

        task.spawn(function()
            local count = 0
            for _, svcName in ipairs({"Workspace", "ReplicatedStorage", "Players", "Lighting", "StarterGui", "StarterPack"}) do
                local okS, svc = pcall(function() return game:GetService(svcName) end)
                if okS and svc then
                    local okC, ch = pcall(function() return svc:GetChildren() end)
                    if okC and type(ch) == "table" then count = count + #ch end
                end
            end
            tbl48.inst.Text = tbl3.commas(count) .. "+"
        end)
    end

    local function showEmpty(visible)
        Frame27.Visible = visible
        local visible2

        if visible then
            visible2 = false
        else
            visible2 = true
        end

        local visible3

        if visible then
            visible3 = false
        else
            visible3 = true
        end

        local visible4

        if visible then
            visible4 = false
        else
            visible4 = true
        end

        Frame18.Visible = visible2
        Frame23.Visible = visible3
        Frame26.Visible = visible4

        if tbl33.actions then
            local actions = tbl33.actions
            local visible5

            if visible then
                visible5 = false
            else
                visible5 = true
            end

            actions.Visible = visible5
        end
    end

    tbl33.showEmpty = showEmpty

    local function fn77(arg)
        local ScrollingFrame2 = fn15("ScrollingFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = tbl2.line2,
            Parent = arg,
        })

        fn18(ScrollingFrame2, 0, 8, 0, 8)
        fn15("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Parent = ScrollingFrame2})
        return ScrollingFrame2
    end

    local tbl49 = {
        props = fn15("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Frame26,
        }),
    }

    tbl33.propList = fn77(tbl49.props)

    tbl49.attrs = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = Frame26,
    })

    tbl33.attrList = fn77(tbl49.attrs)

    tbl33.attrEmpty = fn26({
        Text = fn("dex_no_attr"),
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.fromScale(1, 1),
        Parent = tbl49.attrs,
    })

    tbl49.src = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = Frame26,
    })

    tbl33.srcEmpty = fn26({
        Text = fn("dex_no_src"),
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.fromScale(1, 1),
        Parent = tbl49.src,
    })

    tbl33.srcBar = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 40),
        Visible = false,
        Parent = tbl49.src,
    })

    tbl33.srcInfo = fn26({
        Name = "_dyn",
        Text = "",
        TextColor3 = tbl2.dim,
        TextSize = 12,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -200, 1, 0),
        Parent = tbl33.srcBar,
    })

    local Frame30 = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 6),
        Size = UDim2.fromOffset(200, 28),
        Parent = tbl33.srcBar,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 6),
        Parent = Frame30,
    })

    fn69(Frame30, fn("b_copy"), nil, 1, "copy").MouseButton1Click:Connect(function()
        if tbl33.srcText then
            tbl3.clipboard(tbl33.srcText)
            toast(fn("r_copied"))
        end
    end)

    fn69(Frame30, fn("save_file"), "primary", 2, "save").MouseButton1Click:Connect(function()
        local selected = tbl15.Selected
        if not tbl33.srcText or not selected then
            return
        end
        tbl3.ensureFolder(tbl.Scripts)
        local str3 = tbl.Scripts .. "/" .. tbl3.safeName(selected.Name) .. "_" .. os.date("%H%M%S") .. ".lua"
        local v12 = tbl3.write(str3, tbl33.srcText)
        local savedTo = v12 and fn("saved_to", str3) or fn("err_nowrite")
        local str4 = v12 and "success" or "error"
        toast(savedTo, str4)
    end)

    local ScrollingFrame2 = fn15("ScrollingFrame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 40),
        Size = UDim2.new(1, 0, 1, -40),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.XY,
        ScrollingDirection = Enum.ScrollingDirection.XY,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = tbl2.line2,
        Parent = tbl49.src,
    })

    fn18(ScrollingFrame2, 6, 12, 4, 12)
    fn15("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Parent = ScrollingFrame2})
    tbl33.srcList = ScrollingFrame2

    tbl49.log = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        Parent = Frame26,
    })

    local v12 = fn77(tbl49.log)
    v12.Size = UDim2.new(1, 0, 1, -36)
    v12.Position = UDim2.fromOffset(0, 36)

    local v13 = fn26({
        Text = fn("dex_log_empty"),
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Center,
        Size = UDim2.fromScale(1, 1),
        Parent = tbl49.log,
    })

    local Frame31 = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -8, 0, 6),
        Size = UDim2.fromOffset(120, 28),
        Parent = tbl49.log,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Parent = Frame31,
    })

    local n8 = 0

    fn69(Frame31, fn("clear"), nil, 1, "trash-2").MouseButton1Click:Connect(function()
        fn57(v12)
        n8 = 0
        v13.Visible = true
    end)

    tbl33.logAdd = function(arg, arg2)
        n8 = n8 + 1
        v13.Visible = false
        local bad = arg2 == "error" and tbl2.bad or arg2 == "success" and tbl2.good or tbl2.accent

        local Frame32 = fn15("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            LayoutOrder = n8,
            Parent = v12,
        })

        fn16(fn15("Frame", {
            BackgroundColor3 = bad,
            Size = UDim2.fromOffset(5, 5),
            Position = UDim2.fromOffset(4, 8),
            Parent = Frame32,
        }), 3)

        fn26({
            Name = "_dyn",
            Text = os.date("%H:%M:%S") .. "   " .. arg,
            FontFace = tbl19.mono,
            TextSize = 12,
            TextColor3 = tbl2.text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(16, 0),
            Size = UDim2.new(1, -16, 1, 0),
            Parent = Frame32,
        })

        local children = v12:GetChildren()

        if #children > 320 then
            for i, child in ipairs(children) do
                if child:IsA("Frame") and child.LayoutOrder < n8 - 300 then
                    child:Destroy()
                end
            end
        end

        if tbl33.tab == "log" then
            task.defer(function()
                v12.CanvasPosition = Vector2.new(0, 10000000)
            end)
        end
    end

    local tbl50 = {}

    fn50 = function(tab)
        tbl33.tab = tab

        for k, v14 in pairs(tbl49) do
            local visible = k == tab
            v14.Visible = visible
        end

        for k, v14 in pairs(tbl50) do
            local tween = tbl3.tween
            local tbl51 = {}
            local text = k == tab and tbl2.text or tbl2.faint
            tbl51.TextColor3 = text
            tween(v14, 0.18, tbl51)

            if k == tab then
                task.defer(function()
                    local scale = tbl33.scale.Scale

                    tbl3.tween(Frame24, 0.28, {
                        Position = UDim2.new(0, (v14.AbsolutePosition.X - Frame25.AbsolutePosition.X) / scale, 1, -2),
                        Size = UDim2.fromOffset(v14.AbsoluteSize.X / scale, 2),
                    })
                end)
            end
        end

        if tab == "src" then
            fn47()
        end
    end

    for i, v14 in ipairs({
        {"props", "dex_t_props"},
        {"attrs", "dex_t_attrs"},
        {"src", "dex_t_src"},
        {"log", "dex_t_log"},
    }) do
        local v15 = fn26({
            Class = "TextButton",
            Text = fn(v14[2]),
            FontFace = tbl19.semi,
            TextSize = 12,
            TextColor3 = tbl2.faint,
            AutoButtonColor = false,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 30),
            LayoutOrder = i,
            Parent = Frame25,
        })

        tbl50[v14[1]] = v15

        v15.MouseButton1Click:Connect(function()
            fn50(v14[1])
        end)

        v15:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if tbl33.tab == v14[1] then
                fn50(v14[1])
            end
        end)
    end

    local Frame32 = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = Frame14,
    })

    local UIListLayout = fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame32,
    })

    pcall(function()
        UIListLayout.Wraps = true
    end)

    pcall(function()
        UIListLayout.VerticalFlex = Enum.UIFlexAlignment.None
    end)

    tbl33.actions = Frame32

    Frame32:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local n9 = Frame32.AbsoluteSize.Y / tbl33.scale.Scale
        local udim25 = UDim2.new
        local n10 = n9 > 0 and n9 + 10 or 0
        Frame26.Size = udim25(1, 0, 1, -134 - n10)
    end)

    local str3 = "min"
    local flag4 = true

    local Frame33 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg1,
        BackgroundTransparency = 0,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 12, 1, -2),
        Size = UDim2.new(1, -24, 0, 34),
        ClipsDescendants = true,
        ZIndex = 5,
        Parent = Frame11,
    })

    fn16(Frame33, 12)
    fn17(Frame33, Color3.new(1, 1, 1), 0.95)

    local TextButton4 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Parent = Frame33,
    })

    fn25("terminal", 13, tbl2.dim, TextButton4, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0.5, 0),
    })

    local Frame34 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -200, 1, 0),
        Parent = TextButton4,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame34,
    })

    fn26({
        Text = string.upper(fn("con_title")),
        FontFace = tbl19.bold,
        TextSize = 11,
        TextColor3 = tbl2.text,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 34),
        LayoutOrder = 1,
        Parent = Frame34,
    })

    local Frame35 = fn15("Frame", {
        BackgroundColor3 = tbl2.line,
        BackgroundTransparency = 0.4,
        Position = UDim2.new(0, 0, 0, 33),
        Size = UDim2.new(1, 0, 0, 1),
        Parent = Frame33,
    })

    local v14 = fn71(TextButton4, "maximize-2", UDim2.new(1, -12, 0.5, 0), nil, 24)
    local v15, v16 = fn71(TextButton4, "chevron-down", UDim2.new(1, -38, 0.5, 0), nil, 24)
    local v17 = fn71(TextButton4, "trash-2", UDim2.new(1, -64, 0.5, 0), nil, 24, tbl2.bad)

    local TextButton5 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = tbl2.bg3,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -98, 0.5, 0),
        Size = UDim2.fromOffset(30, 16),
        Parent = TextButton4,
    })

    fn16(TextButton5, 8)

    local Frame36 = fn15("Frame", {
        BackgroundColor3 = tbl2.text,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.fromOffset(12, 12),
        Parent = TextButton5,
    })

    fn16(Frame36, 6)

    local v18 = fn26({
        Text = "SPY",
        FontFace = tbl19.bold,
        TextSize = 10,
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Right,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -134, 0.5, 0),
        Size = UDim2.fromOffset(30, 16),
        Parent = TextButton4,
    })

    local v19 = nil

    local function fn78()
        local flag5 = tbl12.Recording == true
        if v19 == flag5 then
            return
        end
        v19 = flag5
        local tween = tbl3.tween
        local tbl51 = {}
        local accent = flag5 and tbl2.accent or tbl2.bg3
        tbl51.BackgroundColor3 = accent
        tween(TextButton5, 0.18, tbl51)
        local tween2 = tbl3.tween
        local tbl52 = {}
        local udim25 = UDim2.new
        local n9 = flag5 and 16 or 2
        tbl52.Position = udim25(0, n9, 0.5, 0)
        local bg0 = flag5 and tbl2.bg0 or tbl2.text
        tbl52.BackgroundColor3 = bg0
        tween2(Frame36, 0.18, tbl52)
        local accent2 = flag5 and tbl2.accent or tbl2.faint
        v18.TextColor3 = accent2
    end

    fn78()

    TextButton5.MouseButton1Click:Connect(function()
        if tbl12.setRecording then
            local setRecording = tbl12.setRecording
            local flag5

            if tbl12.Recording then
                flag5 = false
            else
                flag5 = true
            end

            setRecording(flag5)
        end

        fn78()

        if tbl12.Recording and tbl12.HookMethod == "unsupported" then
            toast(fn("spy_unavail"), "error")
        end
    end)

    local Frame37 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg2,
        Position = UDim2.fromOffset(12, 40),
        Size = UDim2.new(1, -24, 0, 24),
        Parent = Frame33,
    })

    fn16(Frame37, 6)

    local Frame38 = fn15("Frame", {
        BackgroundColor3 = tbl2.faint,
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 10, 0.5, 0),
        Size = UDim2.fromOffset(6, 6),
        Parent = Frame37,
    })

    fn16(Frame38, 3)

    local v20 = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.med,
        TextSize = 11,
        TextColor3 = tbl2.dim,
        Position = UDim2.fromOffset(24, 0),
        Size = UDim2.new(1, -36, 1, 0),
        Parent = Frame37,
    })

    local ScrollingFrame3 = fn15("ScrollingFrame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, 0, 1, -66),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = tbl2.line2,
        Parent = Frame33,
    })

    fn18(ScrollingFrame3, 12, 12, 6, 10)

    fn15("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = ScrollingFrame3,
    })

    local v21 = fn26({
        Text = fn("con_empty"),
        TextColor3 = tbl2.faint,
        TextSize = 12,
        FontFace = tbl19.reg,
        TextXAlignment = Enum.TextXAlignment.Center,
        Position = UDim2.fromOffset(0, 64),
        Size = UDim2.new(1, 0, 1, -64),
        Parent = Frame33,
    })

    local tbl51 = {}
    local tbl52 = {}
    local seq = 0
    local n9 = 0
    local tbl53 = {}

    local function fn79(arg)
        if arg.dir == "In" then
            return "S › C", tbl2.good
        end

        if arg.dir == "Bind" then
            return "BIND", tbl2.warn
        end
        local str4 = arg.method == "InvokeServer" and "RF › S" or "RE › S"
        return str4, tbl2.accent
    end

    local function fn80(arg)
        local v22 = fn5(arg.inst, false)
        local str4 = ""

        pcall(function()
            str4 = fn7(arg.args)
        end)

        if arg.dir == "In" then
            return "-- OnClientEvent  (last: " .. str4:gsub("[\r\n]+", " ") .. ")\n" .. v22 .. ".OnClientEvent:Connect(function(...)\n    print(...)\nend)"
        end
        return "local remote = " .. v22 .. "\nremote:" .. arg.method .. "(" .. str4 .. ")"
    end

    local function fn81(arg)
        if arg.dir == "In" then
            error("incoming event")
        end

        local args = arg.args
        local v22 = args or table.pack()
        local inst = arg.inst
        local method = arg.method

        if method == "FireServer" then
            inst:FireServer(table.unpack(v22, 1, v22.n))
        elseif method == "Fire" then
            inst:Fire(table.unpack(v22, 1, v22.n))
        else
            task.spawn(function()
                local v23 = table.pack(pcall(function()
                    if method == "Invoke" then
                        return inst:Invoke(table.unpack(v22, 1, v22.n))
                    end
                    return inst:InvokeServer(table.unpack(v22, 1, v22.n))
                end))

                local name = inst.Name
                local v24 = v23[1]
                local str4 = v24 and fn7(table.pack(select(2, table.unpack(v23, 1, v23.n)))) or tostring(v23[2])
                local str5 = method .. " " .. name .. " -> " .. str4
                local v25 = v23[1]
                local str6 = v25 and "success" or "error"
                fn42(str5, str6)
            end)
        end

        return "r_replayed"
    end

    local function fn82(arg, arg2, arg3, arg4)
        local v22 = fn26({
            Class = "TextButton",
            Name = "_dyn",
            Text = arg2,
            FontFace = tbl19.semi,
            TextSize = 10,
            TextColor3 = tbl2.dim,
            AutoButtonColor = false,
            TextXAlignment = Enum.TextXAlignment.Center,
            BackgroundColor3 = tbl2.bg3,
            BackgroundTransparency = 0.1,
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 20),
            LayoutOrder = arg3,
            Parent = arg,
        })

        fn16(v22, 5)
        fn18(v22, 9, 9, 0, 0)

        v22.MouseEnter:Connect(function()
            tbl3.tween(v22, 0.12, {BackgroundColor3 = tbl2.bg3, TextColor3 = tbl2.text})
        end)

        v22.MouseLeave:Connect(function()
            tbl3.tween(v22, 0.15, {BackgroundColor3 = tbl2.bg3, TextColor3 = tbl2.dim})
        end)

        v22.MouseButton1Click:Connect(function()
            local ok, result = pcall(arg4)

            if ok then
                local str4 = result or "r_done"
                toast(fn(str4), "success")
            else
                toast(fn("r_err") .. ": " .. tostring(result):gsub("^.-:%d+: ", ""), "error")
            end
        end)

        return v22
    end

    local function fn83(arg)
        local ui = arg.ui
        ui.pathL.Text = fn29(arg.inst)
        local fromL = ui.fromL
        local conFrom = fn("con_from")
        local caller = arg.caller
        local str4 = caller and fn29(arg.caller) or "?"
        fromL.Text = conFrom .. "   " .. str4
        local v22 = fn80(arg)
        local text = v22

        if #v22 > 1400 then
            text = v22:sub(1, 1400) .. " …"
        end

        ui.codeL.Text = text
    end

    local function fn84(arg)
        local Frame39 = fn15("Frame", {
            BackgroundColor3 = tbl2.bg2,
            BackgroundTransparency = 0.1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = ScrollingFrame3,
        })

        fn16(Frame39, 7)
        fn15("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder, Parent = Frame39})

        local TextButton6 = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 26),
            LayoutOrder = 1,
            Parent = Frame39,
        })

        local v22 = fn26({
            Name = "_dyn",
            Text = "›",
            FontFace = tbl19.semi,
            TextSize = 14,
            TextColor3 = tbl2.faint,
            TextXAlignment = Enum.TextXAlignment.Center,
            Position = UDim2.fromOffset(6, 0),
            Size = UDim2.fromOffset(14, 26),
            Parent = TextButton6,
        })

        local v23 = fn26({
            Name = "_dyn",
            Text = "",
            FontFace = tbl19.mono,
            TextSize = 10,
            Position = UDim2.fromOffset(24, 0),
            Size = UDim2.fromOffset(46, 26),
            Parent = TextButton6,
        })

        local v24 = fn26({
            Name = "_dyn",
            Text = "",
            FontFace = tbl19.semi,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Position = UDim2.fromOffset(74, 0),
            Size = UDim2.new(1, -180, 1, 0),
            Parent = TextButton6,
        })

        local v25 = fn26({
            Name = "_dyn",
            Text = "",
            FontFace = tbl19.mono,
            TextSize = 10,
            TextColor3 = tbl2.faint,
            TextXAlignment = Enum.TextXAlignment.Right,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -10, 0, 0),
            Size = UDim2.fromOffset(110, 26),
            Parent = TextButton6,
        })

        local Frame40 = fn15("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Visible = false,
            LayoutOrder = 2,
            Parent = Frame39,
        })

        fn18(Frame40, 12, 10, 0, 10)

        fn15("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = Frame40,
        })

        local v26 = fn26({
            Name = "_dyn",
            Text = "",
            FontFace = tbl19.mono,
            TextSize = 11,
            TextColor3 = tbl2.accent,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Size = UDim2.new(1, 0, 0, 14),
            LayoutOrder = 1,
            Parent = Frame40,
        })

        local v27 = fn26({
            Name = "_dyn",
            Text = "",
            FontFace = tbl19.mono,
            TextSize = 11,
            TextColor3 = tbl2.faint,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Size = UDim2.new(1, 0, 0, 14),
            LayoutOrder = 2,
            Parent = Frame40,
        })

        local Frame41 = fn15("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            LayoutOrder = 3,
            Parent = Frame40,
        })

        fn15("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Frame41,
        })

        if arg.dir ~= "In" then
            fn82(Frame41, "REPLAY", 1, function()
                return fn81(arg)
            end)
        end

        fn82(Frame41, "EXPL", 2, function()
            tbl15.reveal(arg.inst)
            return "r_done"
        end)

        fn82(Frame41, "CALLER", 3, function()
            if not arg.caller or not arg.caller.Parent then
                error(fn("no_caller"))
            end

            tbl15.openSource(arg.caller)
            return "r_done"
        end)

        fn82(Frame41, "COPY", 4, function()
            tbl3.clipboard(fn80(arg))
            return "r_copied"
        end)

        fn82(Frame41, "BLOCK", 5, function()
            tbl12.Opts.Ignore[string.lower(arg.name)] = true
            local v28 = tostring
            local spyIgnore = tbl5.SpyIgnore
            local str4 = spyIgnore or ""
            local v29 = v28(str4)
            local match = v29:match("%S")
            local str5 = match and v29 .. ", " or ""
            tbl5.SpyIgnore = str5 .. arg.name
            tbl6.queue()
            return "r_blocked"
        end)

        local Frame42 = fn15("Frame", {
            BackgroundColor3 = tbl2.bg0,
            BackgroundTransparency = 0.1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            Parent = Frame40,
        })

        fn16(Frame42, 6)
        fn18(Frame42, 10, 10, 8, 8)

        local v28 = fn26({
            Name = "_dyn",
            Text = "",
            FontFace = tbl19.mono,
            TextSize = 11,
            TextColor3 = Color3.fromRGB(218, 216, 230),
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            LineHeight = 1.15,
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Frame42,
        })

        TextButton6.MouseEnter:Connect(function()
            tbl3.tween(Frame39, 0.12, {BackgroundColor3 = tbl2.bg3})
        end)

        TextButton6.MouseLeave:Connect(function()
            tbl3.tween(Frame39, 0.15, {BackgroundColor3 = tbl2.bg2})
        end)

        TextButton6.MouseButton1Click:Connect(function()
            local open

            if arg.open then
                open = false
            else
                open = true
            end

            arg.open = open
            Frame40.Visible = arg.open
            local tween = tbl3.tween
            local tbl54 = {}
            local open2 = arg.open
            local rotation = open2 and 90 or 0
            tbl54.Rotation = rotation
            local open3 = arg.open
            local accent = open3 and tbl2.accent or tbl2.faint
            tbl54.TextColor3 = accent
            tween(v22, 0.15, tbl54)

            if arg.open then
                fn83(arg)
            end
        end)

        TextButton6.MouseButton2Click:Connect(function()
            tbl15.reveal(arg.inst)
        end)

        arg.row = Frame39

        arg.ui = {
            badge = v23,
            nm = v24,
            meta = v25,
            pathL = v26,
            fromL = v27,
            codeL = v28,
        }
    end

    local function fn85(arg)
        if arg.dead then
            return
        end

        if not arg.row then
            fn84(arg)
        end

        local ui = arg.ui
        local v22, v23 = fn79(arg)
        ui.badge.Text = v22
        ui.badge.TextColor3 = v23
        ui.nm.Text = arg.name
        local meta = ui.meta
        local str4 = arg.count > 1 and "x" .. arg.count .. "   " or ""
        local time = arg.time
        local str5 = time or ""
        meta.Text = str4 .. str5
        arg.row.LayoutOrder = -arg.seq

        if arg.open then
            fn83(arg)
        end
    end

    table.insert(tbl12.Listeners, function(arg)
        if tbl15.Gui ~= ScreenGui then
            return
        end
        n9 = n9 + 1
        local v22 = tbl51[arg.Inst]
        local v23 = v22

        if not v22 then
            local tbl54 = {}
            v23 = tbl54
            tbl51[arg.Inst] = tbl54
        end

        local v24 = v23[arg.Method]
        local v25 = v24

        if not v24 then
            local tbl54 = {
                inst = arg.Inst,
                method = arg.Method,
                dir = arg.Dir,
                name = arg.Name,
                count = 0,
            }

            v25 = tbl54
            v23[arg.Method] = tbl54
            tbl52[#tbl52 + 1] = tbl54

            if #tbl52 > 150 then
                local v26 = table.remove(tbl52, 1)
                v26.dead = true

                if v26.row then
                    v26.row:Destroy()
                end

                local v27 = tbl51[v26.inst]

                if v27 then
                    v27[v26.method] = nil
                end
            end
        end

        v25.count = v25.count + 1
        local time = arg.Time
        v25.args = arg.Args
        v25.time = time

        if arg.Caller then
            v25.caller = arg.Caller
        end

        seq = seq + 1
        v25.seq = seq
        tbl53[v25] = true
    end)

    v17.MouseButton1Click:Connect(function()
        for i, v22 in ipairs(tbl52) do
            v22.dead = true

            if v22.row then
                v22.row:Destroy()
            end
        end

        tbl51 = {}
        tbl52 = {}
        tbl53 = {}
        n9 = 0
    end)

    local tbl54 = {}

    local function fn86(arg)
        if tbl33.paintMode then
            tbl33.paintMode(arg)
        end

        for k, v22 in pairs(tbl54) do
            local on = k == arg
            v22.on = on
            local tween = tbl3.tween
            local b = v22.b
            local tbl55 = {}
            local accent = on and tbl2.accent or tbl2.bg2
            tbl55.BackgroundColor3 = accent
            local backgroundTransparency = on and 0 or 0.2
            tbl55.BackgroundTransparency = backgroundTransparency
            tween(b, 0.2, tbl55)
            local tween2 = tbl3.tween
            local ic = v22.ic
            local tbl56 = {}
            local color2 = on and Color3.new(1, 1, 1) or tbl2.dim
            tbl56.ImageColor3 = color2
            tween2(ic, 0.2, tbl56)
        end
    end

    local function fn87(arg)
        local v22 = arg

        if arg == "auto" then
            flag4 = false
            local str4 = #tbl52 > 0 and "dock" or "min"
            v22 = str4
        end

        str3 = v22
        local n10 = Frame11.AbsoluteSize.Y / tbl33.scale.Scale
        local n11 = v22 == "min" and 34 or v22 == "full" and math.max(196, n10 - 12 - 2) or 196
        tbl3.tween(Frame33, 0.32, {Size = UDim2.new(1, -24, 0, n11)})
        local tween = tbl3.tween
        local tbl55 = {}
        local udim25 = UDim2.new
        local n12 = v22 == "min" and 34 or 196
        tbl55.Size = udim25(1, 0, 1, -n12 - 24)
        tween(Frame12, 0.32, tbl55)
        local visible = v22 ~= "min"
        Frame35.Visible = visible
        local tween2 = tbl3.tween
        local tbl56 = {}
        local rotation = v22 == "min" and 180 or 0
        tbl56.Rotation = rotation
        tween2(v16, 0.2, tbl56)
        Frame12.Visible = true
        local str4 = v22 == "full" and "spy" or "dex"
        fn86(str4)
    end

    tbl33.layoutDock = function(arg)
        if arg == "full" then
            flag4 = false
        end

        fn87(arg)
    end

    v15.MouseButton1Click:Connect(function()
        flag4 = false
        local str4 = str3 == "min" and "dock" or "min"
        fn87(str4)
    end)

    v14.MouseButton1Click:Connect(function()
        flag4 = false
        local str4 = str3 == "full" and "dock" or "full"
        fn87(str4)
    end)

    TextButton4.MouseButton1Click:Connect(function()
        if str3 == "min" then
            flag4 = false
            fn87("dock")
        end
    end)

    v16.Rotation = 180
    Frame35.Visible = false

    local ncSideLogo = fn15("ImageLabel", {
        BackgroundTransparency = 1,
        Image = tbl3.ncLogoSync() or "",
        ScaleType = Enum.ScaleType.Fit,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 29),
        Size = UDim2.fromOffset(26, 26),
        Parent = Frame3,
    })
    fn16(ncSideLogo, 7)
    tbl3.applyNcLogo(ncSideLogo)

    local Frame39 = fn15("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, 0, 1, -110),
        Parent = Frame3,
    })

    fn15("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame39,
    })

    local function fn88(arg, arg2, arg3, arg4, arg5)
        local TextButton6 = fn15("TextButton", {
            Text = "",
            AutoButtonColor = false,
            BackgroundColor3 = tbl2.bg2,
            BackgroundTransparency = 0.2,
            Size = UDim2.fromOffset(40, 40),
            LayoutOrder = arg3,
            Parent = arg4,
        })

        fn16(TextButton6, 11)

        local v22 = fn25(arg2, 17, tbl2.dim, TextButton6, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        })

        local tbl55 = {b = TextButton6, ic = v22}

        TextButton6.MouseEnter:Connect(function()
            if not tbl55.on then
                tbl3.tween(TextButton6, 0.12, {BackgroundColor3 = tbl2.bg3})
                v22.ImageColor3 = tbl2.text
            end
        end)

        TextButton6.MouseLeave:Connect(function()
            if not tbl55.on then
                tbl3.tween(TextButton6, 0.15, {BackgroundColor3 = tbl2.bg2})
                v22.ImageColor3 = tbl2.dim
            end
        end)

        TextButton6.MouseButton1Click:Connect(arg5)

        if arg then
            tbl54[arg] = tbl55
        end

        return TextButton6
    end

    fn88("dex", "layers", 1, Frame39, function()
        flag4 = false
        local str4 = #tbl52 > 0 and "dock" or "min"
        fn87(str4)
    end)

    fn88("spy", "radio", 2, Frame39, function()
        flag4 = false
        fn87("full")
    end)

    local v22 = fn88(nil, "message-circle", 1, Frame3, function()
        tbl3.clipboard("https://discord.gg/GDY87PYt9n")
        toast(fn("r_copied"))
    end)

    v22.AnchorPoint = Vector2.new(0.5, 1)
    v22.Position = UDim2.new(0.5, 0, 1, -10)
    fn86("dex")

    task.spawn(function()
        while tbl15.Gui == ScreenGui do
            task.wait(0.15)

            if ScreenGui.Enabled then
                local n10 = 0
                local v23, v24, v25 = pairs(tbl53)
                local v26 = v25
                local v27, n11

                repeat
                    v27 = v23(v24, v26)
                    if v27 == nil then
                        break
                    end
                    v26 = v27
                    tbl53[v27] = nil
                    pcall(fn85, v27)
                    n11 = n10 + 1
                    n10 = n11
                until n11 >= 40

                if flag4 and #tbl52 > 0 and str3 == "min" then
                    flag4 = false
                    fn87("dock")
                end

                local visible = #tbl52 == 0 and str3 ~= "min"
                v21.Visible = visible
                v20.Text = fn("con_recv", n9)
                local recording = tbl12.Recording
                local good = recording and tbl2.good or tbl2.faint
                Frame38.BackgroundColor3 = good
                fn78()
            end
        end
    end)

    local Frame40 = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.new(1, 0, 0, 26),
        Parent = Frame4,
    })

    tbl33.status = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.reg,
        TextSize = 11,
        TextColor3 = tbl2.faint,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(0.45, 0, 1, 0),
        Parent = Frame40,
    })

    tbl33.toastWrap = fn15("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 140, 0, 0),
        Size = UDim2.new(0.3, 0, 1, 0),
        Visible = false,
        Parent = Frame40,
    })

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = tbl33.toastWrap,
    })

    tbl33.toastDot = fn15("Frame", {
        BackgroundColor3 = tbl2.good,
        Size = UDim2.fromOffset(6, 6),
        LayoutOrder = 1,
        Parent = tbl33.toastWrap,
    })

    fn16(tbl33.toastDot, 3)

    tbl33.toast = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.semi,
        TextSize = 11,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 26),
        LayoutOrder = 2,
        Parent = tbl33.toastWrap,
    })

    fn26({
        Text = fn("dex_keys"),
        FontFace = tbl19.reg,
        TextSize = 11,
        TextColor3 = tbl2.faint,
        TextXAlignment = Enum.TextXAlignment.Right,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -34, 0, 0),
        Size = UDim2.new(0.3, 0, 1, 0),
        Parent = Frame40,
    })

    local TextButton6 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -2, 1, -2),
        Size = UDim2.fromOffset(22, 22),
        ZIndex = 5,
        Parent = Frame4,
    })

    for i = 0, 2 do
        for i2 = 0, 2 - i do
            fn16(fn15("Frame", {
                BackgroundColor3 = tbl2.faint,
                Size = UDim2.fromOffset(2, 2),
                Position = UDim2.fromOffset(16 - i * 4, 16 - i2 * 4),
                ZIndex = 5,
                Parent = TextButton6,
            }), 1)
        end
    end

    local flag5 = false
    local v23 = nil
    local v24 = nil

    TextButton6.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local position = input.Position
            local size = Frame.Size
            flag5 = true
            v23 = position
            v24 = size
        end
    end)

    fn40(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            flag5 = false
        end
    end))

    fn40(UserInputService.InputChanged:Connect(function(input)
        if flag5 and input.UserInputType == Enum.UserInputType.MouseMovement then
            local n10 = (input.Position - v23) / tbl33.scale.Scale
            Frame.Size = UDim2.fromOffset(math.max(660, v24.X.Offset + n10.X), math.max(420, v24.Y.Offset + n10.Y))
        end
    end))

    local Frame41 = fn15("Frame", {
        BackgroundColor3 = tbl2.bg2,
        Size = UDim2.fromOffset(200, 0),
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 50,
        Parent = ScreenGui,
    })

    fn16(Frame41, 10)
    local v25 = fn17(Frame41, tbl2.line2, 0.3)
    fn18(Frame41, 5, 5, 5, 5)

    fn15("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 1),
        Parent = Frame41,
    })

    local TextButton7 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Visible = false,
        ZIndex = 49,
        Parent = ScreenGui,
    })

    local n10 = 0

    local function fn89()
        n10 = n10 + 1
        local v26 = n10
        TextButton7.Visible = false
        if not Frame41.Visible then
            return
        end

        tbl3.tween(Frame41, 0.14, {
            Size = UDim2.fromOffset(200, 0),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

        tbl3.tween(v25, 0.14, {Transparency = 1})

        task.delay(0.15, function()
            if v26 == n10 then
                Frame41.Visible = false
            end
        end)
    end

    TextButton7.MouseButton1Click:Connect(fn89)
    TextButton7.MouseButton2Click:Connect(fn89)

    tbl33.openMenu = function(arg, arg2)
        fn57(Frame41)
        local selected = tbl15.Selected
        if not selected then
            return
        end
        local v26 = arg2 or tbl43
        local v27 = v26
        local flag6 = true

        for i, v28 in ipairs(v27) do
            local flag7 = true
            local flag8 = true

            if v28 and v28[3] then
                local ok, result = pcall(v28[3], selected)
                flag7 = ok
                flag8 = result
            end

            if v28 == false then
                if not flag6 then
                    fn15("Frame", {
                        BackgroundColor3 = Color3.fromRGB(36, 52, 70),
                        Size = UDim2.new(1, -12, 0, 1),
                        LayoutOrder = i,
                        ZIndex = 51,
                        Parent = Frame41,
                    })

                    flag6 = true
                end
            elseif flag7 and flag8 then
                flag6 = false
                local danger = v28.danger
                local tbl55 = {Text = "", AutoButtonColor = false}
                local bad = danger and tbl2.bad or Color3.new(1, 1, 1)
                tbl55.BackgroundColor3 = bad
                tbl55.BackgroundTransparency = 1
                tbl55.Size = UDim2.new(1, 0, 0, 28)
                tbl55.LayoutOrder = i
                tbl55.ZIndex = 51
                tbl55.Parent = Frame41
                local TextButton8 = fn15("TextButton", tbl55)
                fn16(TextButton8, 6)

                if v28.icon then
                    local icon = v28.icon
                    local bad2 = danger and tbl2.bad or tbl2.dim

                    fn25(icon, 14, bad2, TextButton8, {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 9, 0.5, 0),
                        ZIndex = 52,
                    })
                end

                local tbl56 = {Text = fn(v28[1]), TextSize = 12, FontFace = tbl19.med}
                local bad2 = danger and tbl2.bad or tbl2.text
                tbl56.TextColor3 = bad2
                local udim25 = UDim2.fromOffset
                local icon = v28.icon
                local n11 = icon and 31 or 10
                tbl56.Position = udim25(n11, 0)
                tbl56.Size = UDim2.new(1, -40, 1, 0)
                tbl56.ZIndex = 52
                tbl56.Parent = TextButton8
                local v29 = fn26(tbl56)

                TextButton8.MouseEnter:Connect(function()
                    local backgroundTransparency = danger and 0.85 or 0.94
                    TextButton8.BackgroundTransparency = backgroundTransparency
                end)

                TextButton8.MouseLeave:Connect(function()
                    TextButton8.BackgroundTransparency = 1
                end)

                local flag9 = false

                TextButton8.MouseButton1Click:Connect(function()
                    if v28.confirm and not flag9 then
                        flag9 = true
                        v29.Text = fn("dex_confirm")
                        return
                    end

                    fn89()
                    local ok, result = pcall(v28[2], selected)

                    if ok then
                        local str4 = result or "r_done"
                        toast(fn(str4))
                    else
                        toast(fn("r_err") .. ": " .. tostring(result):gsub("^.-:%d+: ", ""), "error")
                    end

                    fn44()
                end)
            end
        end

        local n11 = 10
        local n12 = 0

        for i, child in ipairs(Frame41:GetChildren()) do
            if child:IsA("GuiObject") then
                n11 = n11 + child.Size.Y.Offset
                n12 = n12 + 1
            end
        end

        local n13 = n11 + math.max(0, n12 - 1)
        local viewportSize = workspace.CurrentCamera.ViewportSize
        n10 = n10 + 1
        Frame41.Position = UDim2.fromOffset(math.min(arg.X, viewportSize.X - 210), math.min(arg.Y, viewportSize.Y - n13 - 10))
        Frame41.Size = UDim2.fromOffset(200, 0)
        Frame41.BackgroundTransparency = 1
        v25.Transparency = 1
        Frame41.Visible = true
        TextButton7.Visible = true

        tbl3.tween(Frame41, 0.24, {
            Size = UDim2.fromOffset(200, n13),
            BackgroundTransparency = 0,
        }, Enum.EasingStyle.Quint)

        tbl3.tween(v25, 0.24, {Transparency = 0.3})
    end

    local Frame42 = fn15("Frame", {
        BackgroundColor3 = Color3.fromRGB(20, 27, 36),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 24),
        Size = UDim2.fromOffset(0, 38),
        AutomaticSize = Enum.AutomaticSize.X,
        Visible = false,
        Parent = ScreenGui,
    })

    fn16(Frame42, 19)
    fn18(Frame42, 16, 18, 0, 0)

    fn15("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Frame42,
    })

    local Frame43 = fn15("Frame", {
        BackgroundColor3 = tbl2.accent,
        Size = UDim2.fromOffset(8, 8),
        LayoutOrder = 1,
        Parent = Frame42,
    })

    fn16(Frame43, 4)

    fn26({
        Text = fn("dex_banner"),
        FontFace = tbl19.semi,
        TextSize = 12,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 38),
        LayoutOrder = 2,
        Parent = Frame42,
    })

    local v26 = fn26({
        Name = "_dyn",
        Text = "",
        FontFace = tbl19.mono,
        TextSize = 12,
        TextColor3 = tbl2.accent,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 38),
        LayoutOrder = 3,
        Parent = Frame42,
    })

    local Highlight = fn15("Highlight", {
        FillColor = tbl2.accent,
        FillTransparency = 0.75,
        OutlineColor = tbl2.accent,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Enabled = false,
        Parent = ScreenGui,
    })

    local function fn90(arg)
        if not arg or arg:IsA("Terrain") or not arg:IsA("BasePart") then
            return arg
        end
        local v27 = nil
        local parent = arg.Parent

        while parent and parent ~= workspace and parent ~= game do
            if parent:IsA("Model") then
                local v28 = v27 or parent
                v27 = v28
                if parent:FindFirstChildOfClass("Humanoid") then
                    return parent
                end
            end

            parent = parent.Parent
        end

        return arg
    end

    local function fn91(arg)
        local currentCamera = workspace.CurrentCamera
        local raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Exclude
        local character = localPlayer.Character
        local filterDescendantsInstances = character

        if character then
            local tbl55 = {}
            filterDescendantsInstances = tbl55
            tbl55[1] = localPlayer.Character
        end

        if not filterDescendantsInstances then
            filterDescendantsInstances = {}
        end

        raycastParams.FilterDescendantsInstances = filterDescendantsInstances

        local ok, result = pcall(function()
            local v27 = currentCamera:ViewportPointToRay(arg.X, arg.Y)
            return workspace:Raycast(v27.Origin, v27.Direction * 5000, raycastParams)
        end)

        local instance = ok and result and result.Instance or nil
        return instance
    end

    local n11 = 0
    local pickConn = nil
    local function stopPickLoop()
        if pickConn then
            pcall(function() pickConn:Disconnect() end)
            pickConn = nil
        end
    end

    local function setPicking(picking)
        tbl15.Picking = picking
        local visible = not picking

        Frame.Visible = visible
        Frame42.Visible = picking
        Highlight.Enabled = picking
        local setAttribute = v6.SetAttribute
        local v27 = picking or nil
        setAttribute(v6, "on", v27)
        local backgroundTransparency = picking and 0 or 1
        v6.BackgroundTransparency = backgroundTransparency
        local accent = picking and tbl2.accent or tbl2.dim
        v7.ImageColor3 = accent

        if picking then
            if not pickConn then
                pickConn = RunService.RenderStepped:Connect(function(deltaTime)
                    if not tbl15.Picking then
                        stopPickLoop()
                        return
                    end
                    n11 = n11 + deltaTime
                    Frame43.BackgroundTransparency = 0.35 + math.sin(n11 * 5) * 0.35
                    local v27p = fn91(UserInputService:GetMouseLocation())
                    local v28p = v27p and fn90(v27p)

                    if Highlight.Adornee ~= v28p then
                        Highlight.Adornee = v28p
                        local text = v28p and v28p.Name .. "  |  " .. v28p.ClassName or ""
                        v26.Text = text
                    end
                end)
                fn40(pickConn)
            end
        else
            stopPickLoop()
            Highlight.Adornee = nil
            v26.Text = ""
        end
    end

    tbl15.setPicking = setPicking

    v6.MouseButton1Click:Connect(function()
        setPicking(not tbl15.Picking)
    end)

    v5.MouseButton1Click:Connect(function()
        fn53()
        toast(fn("refreshed"))
    end)

    fn40(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not ScreenGui.Enabled then
            return
        end

        if not tbl15.Picking then
            if UserInputService:GetFocusedTextBox() or not tbl33.hovering then
                return
            end
            local keyCode = Enum.KeyCode
            local selected = tbl15.Selected
            local v27 = selected and fn55(tbl15.Selected)

            if input.KeyCode ~= keyCode.Down and input.KeyCode ~= keyCode.Up then
                if input.KeyCode == keyCode.Right and v27 and tbl34[v27].kids and not tbl34[v27].open then
                    tbl15.Expanded[tbl34[v27].inst] = true
                    fn53()
                elseif input.KeyCode == keyCode.Left and v27 then
                    if tbl34[v27].open then
                        tbl15.Expanded[tbl34[v27].inst] = nil
                        fn53()
                    elseif tbl15.Selected and tbl15.Selected.Parent and tbl15.Selected.Parent ~= game then
                        tbl15.reveal(tbl15.Selected.Parent)
                    end
                elseif input.KeyCode == keyCode.C and (UserInputService:IsKeyDown(keyCode.LeftControl) or UserInputService:IsKeyDown(keyCode.RightControl)) and tbl15.Selected then
                    tbl3.clipboard(fn29(tbl15.Selected))
                    toast(fn("r_copied"))
                end
            else
                local n12 = v27

                if v27 then
                    local n13 = input.KeyCode == keyCode.Down and 1 or -1
                    n12 = v27 + n13
                end

                if not n12 then
                    n12 = 1
                end

                if tbl34[n12] then
                    fn45(tbl34[n12].inst)
                    fn56(n12)
                end
            end

            return
        end

        if input.KeyCode == Enum.KeyCode.Escape then
            setPicking(false)
            return
        end

        if gameProcessed then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            tbl33.pickDown = {
                pos = Vector2.new(input.Position.X, input.Position.Y),
                t = os.clock(),
            }
        end
    end))

    fn40(UserInputService.InputEnded:Connect(function(input)
        if not tbl15.Picking or not tbl33.pickDown then
            return
        end

        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local pickDown = tbl33.pickDown
        tbl33.pickDown = nil
        if (Vector2.new(input.Position.X, input.Position.Y) - pickDown.pos).Magnitude > 6 or os.clock() - pickDown.t > 0.6 then
            return
        end

        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            return
        end
        local adornee = Highlight.Adornee
        if not adornee then
            return
        end
        setPicking(false)
        task.defer(tbl15.reveal, adornee)
    end))

    local flag6 = false
    local flag7 = false
    local size = Frame.Size

    tbl45[1].MouseButton1Click:Connect(function()
        tbl15.open(false)
    end)

    local n12 = 0

    local function fn92(visible)
        for i, v27 in ipairs({
            Frame11,
            Frame5,
            TextButton,
            Frame40,
            TextButton6,
            Frame39,
            v22,
        }) do
            v27.Visible = visible
        end
    end

    local function fn93(arg)
        n12 = n12 + 1
        local v27 = n12
        if arg == flag6 then
            return
        end
        flag6 = arg

        if arg then
            size = Frame.Size
            fn92(false)
            tbl3.tween(Frame, 0.3, {Size = UDim2.fromOffset(Frame.Size.X.Offset, 58)})
        else
            tbl3.tween(Frame, 0.3, {Size = size})

            task.delay(0.12, function()
                if v27 == n12 and not flag6 then
                    fn92(true)
                end
            end)
        end
    end

    tbl45[2].MouseButton1Click:Connect(function()
        local flag8

        if flag6 then
            flag8 = false
        else
            flag8 = true
        end

        fn93(flag8)
    end)

    tbl33.resetWindow = function()
        if flag6 then
            flag6 = false
            n12 = n12 + 1
            Frame.Size = size
        end

        fn92(true)
    end

    tbl45[3].MouseButton1Click:Connect(function()
        if flag6 then
            return
        end
        local flag8

        if flag7 then
            flag8 = false
        else
            flag8 = true
        end

        flag7 = flag8
        local n13 = workspace.CurrentCamera.ViewportSize / tbl33.scale.Scale
        local v27 = flag7
        local udim25 = v27 and UDim2.fromOffset(math.min(1120, n13.X - 60), math.min(720, n13.Y - 60)) or UDim2.fromOffset(900, 580)
        tbl3.tween(Frame, 0.35, {Size = udim25})
        tbl33.setPos()
    end)

    task.spawn(function()
        local n13 = 0

        while tbl15.Gui == ScreenGui do
            task.wait(0.25)
            local n14 = n13 + 0.25
            n13 = n14

            if n14 >= 1.5 and ScreenGui.Enabled and tbl15.Live and not tbl15.Picking and tbl15.Query == "" and tbl15.Filter == "All" then
                n13 = 0
                fn53()
            end
        end
    end)

    local viewportSize = workspace.CurrentCamera.ViewportSize
    tbl33.scale.Scale = math.clamp(math.min(viewportSize.X / 960, viewportSize.Y / 640), 0.6, 1)

    tbl15.onIconsReady = function()
        if tbl15.Gui ~= ScreenGui then
            return
        end

        for i, v27 in ipairs(tbl35) do
            v27.icoInst = nil
        end

        fn44()

        if tbl15.Selected then
            fn24(tbl33.headIcon, tbl15.Selected)
        end
    end

    fn50("props")
    local flag8 = tbl15.Selected == nil
    showEmpty(flag8)
    fn53()
    fn51()
end

tbl15.open = function(arg)
    if arg then
        fn70()
    end

    local gui = tbl15.Gui
    if not gui then
        return
    end
    local openState = arg == true

    if tbl33.openState == nil then
        tbl33.openState = gui.Enabled
    end

    if openState == tbl33.openState then
        return
    end
    tbl33.openState = openState

    if openState then
        local openTok = tbl33.openTok
        local n3 = openTok or 0
        tbl33.openTok = n3 + 1

        if tbl33.resetWindow then
            tbl33.resetWindow()
        end

        if tbl15.onOpen then
            pcall(tbl15.onOpen)
        end

        fn53()

        if tbl15.Selected then
            fn45(tbl15.Selected)
        elseif tbl33.showEmpty then
            tbl33.showEmpty(true)
            tbl33.paintEmpty()
        end

        gui.Enabled = true
        tbl33.holder.Visible = true
        tbl33.cover.Visible = true
        tbl33.cover.BackgroundTransparency = 0
        tbl33.shell.Position = UDim2.fromOffset(0, 10)
        tbl33.shadow.ImageTransparency = 1
        tbl3.tween(tbl33.shell, 0.38, {Position = UDim2.fromOffset(0, 0)}, Enum.EasingStyle.Quint)
        tbl3.tween(tbl33.cover, 0.3, {BackgroundTransparency = 1}, Enum.EasingStyle.Sine)
        tbl3.tween(tbl33.shadow, 0.45, {ImageTransparency = 0.6})
        local openTok2 = tbl33.openTok

        task.delay(0.32, function()
            if tbl33.openTok == openTok2 and tbl33.cover then
                tbl33.cover.Visible = false
            end
        end)
    else
        if tbl15.Picking then
            tbl15.setPicking(false)
        end

        local openTok = tbl33.openTok
        local n3 = openTok or 0
        tbl33.openTok = n3 + 1
        local openTok2 = tbl33.openTok
        tbl33.cover.Visible = true
        tbl3.tween(tbl33.cover, 0.16, {BackgroundTransparency = 0}, Enum.EasingStyle.Sine)
        tbl3.tween(tbl33.shell, 0.18, {Position = UDim2.fromOffset(0, 8)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        tbl3.tween(tbl33.shadow, 0.16, {ImageTransparency = 1})
        fn41(nil)

        task.delay(0.18, function()
            if tbl33.openTok == openTok2 then
                gui.Enabled = false
            end
        end)

        if tbl15.onClose then
            pcall(tbl15.onClose)
        end
    end
end

tbl15.isOpen = function()
    local flag = tbl15.Gui ~= nil and tbl33.openState == true
    return flag
end

tbl15.toggle = function()
    local open = tbl15.open
    local flag

    if tbl15.isOpen() then
        flag = false
    else
        flag = true
    end

    open(flag)
end

tbl15.refresh = function()
    if not tbl15.Gui then
        return false
    end
    fn53()
    return true
end

tbl15.pick = function()
    tbl15.open(true)

    if tbl15.setPicking then
        tbl15.setPicking(true)
    end
end

tbl15.relocalize = function()
    if not tbl15.Gui then
        return
    end
    fn51()
    fn49()

    if tbl33.tab == "src" then
        fn47()
    end
end

tbl15.fullName = function(arg)
    return fn29(arg)
end

tbl15.openSource = function(arg, pendingLine)
    if not arg then
        return
    end
    tbl15.open(true)
    tbl33.tab = "props"
    tbl15.reveal(arg)
    tbl33.pendingLine = pendingLine
    fn50("src")
end

tbl15.highlightSelected = function()
    if tbl15.Selected and fn34(tbl15.Selected) then
        return fn65(tbl15.Selected)
    end
end

tbl15.teleportSelected = function()
    local selected = tbl15.Selected
    local v4 = tbl3.hrp()
    if not selected or not v4 or not fn34(selected) then
        return false
    end
    v4.CFrame = fn36(selected) + Vector3.new(0, 4, 0)
    return true
end

tbl15.destroy = function()
    tbl15.Dead = true

    for i, v4 in ipairs(tbl36) do
        pcall(function()
            v4:Disconnect()
        end)
    end

    for k, watcher in pairs(tbl15.Watchers) do
        pcall(function()
            watcher:Disconnect()
        end)
    end

    for k, highlight in pairs(tbl15.Highlights) do
        pcall(function()
            highlight:Destroy()
        end)
    end

    if tbl33.selBox then
        pcall(function()
            tbl33.selBox:Destroy()
        end)
    end

    if tbl15.Gui then
        pcall(function()
            tbl15.Gui:Destroy()
        end)
    end

    tbl15.Gui = nil
end

tbl4.onUnload(tbl15.destroy)
local v4 = nil

tbl15.help = function(arg, arg2, arg3)
    if v4 then
        pcall(function()
            v4:Destroy()
        end)
    end

    local ScreenGui = fn15("ScreenGui", {
        Name = "NcoreHelp",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 10000,
        Parent = tbl3.guiParent(),
    })

    v4 = ScreenGui

    local TextButton = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Parent = ScreenGui,
    })

    local CanvasGroup = fn15("CanvasGroup", {
        BackgroundColor3 = Color3.fromRGB(16, 22, 30),
        GroupTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 8),
        Size = UDim2.fromOffset(400, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = ScreenGui,
    })

    fn16(CanvasGroup, 14)
    fn18(CanvasGroup, 22, 22, 20, 18)

    fn15("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 12),
        Parent = CanvasGroup,
    })

    local Frame = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
        LayoutOrder = 1,
        Parent = CanvasGroup,
    })

    fn25("info", 16, tbl2.accent, Frame, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
    })

    fn26({
        Name = "_dyn",
        Text = tostring(arg),
        FontFace = tbl19.semi,
        TextSize = 15,
        Position = UDim2.fromOffset(26, 0),
        Size = UDim2.new(1, -26, 1, 0),
        Parent = Frame,
    })

    fn26({
        Name = "_dyn",
        Text = tostring(arg2),
        FontFace = tbl19.reg,
        TextSize = 13,
        TextColor3 = Color3.fromRGB(190, 188, 204),
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        LineHeight = 1.25,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0),
        LayoutOrder = 2,
        Parent = CanvasGroup,
    })

    local Frame2 = fn15("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 32),
        LayoutOrder = 3,
        Parent = CanvasGroup,
    })

    local TextButton2 = fn15("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = tbl2.accent,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 32),
        Parent = Frame2,
    })

    fn16(TextButton2, 8)
    fn18(TextButton2, 16, 16, 0, 0)
    local tbl44 = {}
    local v5 = tostring
    local str3 = arg3 or "OK"
    tbl44.Text = v5(str3)
    tbl44.FontFace = tbl19.semi
    tbl44.TextSize = 13
    tbl44.TextColor3 = Color3.new(1, 1, 1)
    tbl44.AutomaticSize = Enum.AutomaticSize.X
    tbl44.Size = UDim2.fromOffset(0, 32)
    tbl44.Parent = TextButton2
    fn26(tbl44)

    TextButton2.MouseEnter:Connect(function()
        tbl3.tween(TextButton2, 0.15, {
            BackgroundColor3 = tbl2.accent:Lerp(Color3.new(1, 1, 1), 0.1),
        })
    end)

    TextButton2.MouseLeave:Connect(function()
        tbl3.tween(TextButton2, 0.15, {BackgroundColor3 = tbl2.accent})
    end)

    local flag = false

    local function fn71()
        if flag then
            return
        end
        flag = true
        tbl3.tween(TextButton, 0.2, {BackgroundTransparency = 1})

        tbl3.tween(CanvasGroup, 0.2, {
            GroupTransparency = 1,
            Position = UDim2.new(0.5, 0, 0.5, 8),
        })

        task.delay(0.22, function()
            pcall(function()
                ScreenGui:Destroy()
            end)
        end)
    end

    TextButton2.MouseButton1Click:Connect(fn71)
    TextButton.MouseButton1Click:Connect(fn71)
    tbl3.tween(TextButton, 0.25, {BackgroundTransparency = 0.5})

    tbl3.tween(CanvasGroup, 0.3, {
        GroupTransparency = 0,
        Position = UDim2.fromScale(0.5, 0.5),
    })
end

tbl4.onUnload(function()
    if v4 then
        pcall(function()
            v4:Destroy()
        end)
    end
end)

local tbl44 = {
    house = "home",
    ["file-braces"] = "code",
    move = "gauge",
    sun = "sparkle",
    lightbulb = "sparkle",
    filter = "sliders-horizontal",
    server = "globe",
    ["mouse-pointer-2"] = "crosshair",
    eye = "search",
    ["list-checks"] = "check-check",
    ["settings-2"] = "settings",
    ["folder-tree"] = "layers",
    ["circle-x"] = "x",
    ["monitor-play"] = "monitor",
    ["log-out"] = "log-in",
    trash = "trash-2",
    ["user-cog"] = "user",
}

local function fn71(arg)
    if type(arg) ~= "string" then
        return nil
    end
    local v5 = tbl21[arg]
    local v6 = v5 or arg
    local v7 = v6
    local icons = v2.Icons
    local tbl45 = icons or {}
    if tbl45[v7] then
        return v7
    end
    local v8 = tbl44[v7]
    if v8 and tbl45[v8] then
        return v8
    end
    return nil
end

local obj = setmetatable({}, {
    __index = function()
        return function()
            return nil
        end
    end,
})

local tbl45 = {
    Switch = "Toggle",
    Segmented = "Dropdown",
    Number = "Slider",
}

-- Callback gate kept in a table, not in mutated upvalue locals: through the FlowAuth loader every control stayed
-- blocked (a write to the upvalue in task.delay may not reach fn72's closures there). The error path opens it too.
local hubGate = {busy = true, sync = 0}

local ok, result = pcall(function()
    local tbl46 = {}

    local function fn72(arg, arg2)
        if type(arg) ~= "function" then
            return nil
        end

        return function(...)
            if hubGate.busy or hubGate.sync > 0 then
                return
            end
            local v5 = table.pack(...)

            local function fn73()
                local ok, result = pcall(arg, table.unpack(v5, 1, v5.n))

                if not ok then
                    warn("[NC HUB] " .. tostring(result))
                end
            end

            if arg2 then
                task.spawn(fn73)
            else
                fn73()
            end
        end
    end

    local function fn73(arg)
        hubGate.sync = hubGate.sync + 1
        pcall(arg)

        task.defer(function()
            hubGate.sync = math.max(0, hubGate.sync - 1)
        end)
    end

    local function fn74(arg, arg2, arg3)
        local v5 = arg2
        local tbl47 = arg3 or {}
        local v6 = tbl47
        tbl47.NoSave = true

        if tbl47.Icon then
            v6.Icon = fn71(v6.Icon)
        end

        if v6.Callback then
            local callback = v6.Callback
            local flag2 = arg2 == "Button"
            v6.Callback = fn72(callback, flag2)
        end

        local v7 = arg and arg[arg2]

        if type(v7) ~= "function" and tbl45[arg2] then
            local v8 = tbl45[arg2]
            v5 = v8
            v7 = arg[v8]
        end

        if type(v7) ~= "function" then
            return obj
        end
        local ok, result = pcall(v7, arg, v6)
        if not ok then
            warn("[NC HUB] " .. v5 .. ": " .. tostring(result))
            return obj
        end
        local v8 = result or obj
        return v8
    end

    local function fn75(arg, arg2, arg3, arg4)
        table.insert(tbl46, {flag = arg, ctrl = arg2, apply = arg3, toCtrl = arg4})
        return arg2
    end

    local function fn76(arg)
        local v5 = tbl7.EN[arg]
        local str3 = v5 or tostring(arg)
        return str3
    end

    local tbl47 = {}

    for i, v5 in ipairs({tbl3.guiParent(), CoreGui}) do
        pcall(function()
            for i2, child in ipairs(v5:GetChildren()) do
                tbl47[child] = true
            end
        end)
    end

    local v5 = v2:CreateWindow({
        Title = "NC HUB",
        Short = "Ncore",
        Game = "Null Core",
        Logo = tbl3.ncLogo(),
        Accent = tbl2.accent,
        ToggleKey = Enum.KeyCode.RightControl,
        LiteAnimations = true,
    })

    if not v5 then
        error("CreateWindow returned nil")
    end

    -- valen_vct UI 1.9.8 ignores cfg.Logo: the topbar mark (Top.Logo) and the mobile button are made by Window:_logoIn()
    -- from Window._logo = {"rbxassetid://131553493090851", rect offset, rect size}, and a keep() hook puts Window._logo
    -- back whenever Image / ImageRectOffset / ImageRectSize change. Point Window._logo at the NC crest, then re-apply.
    tbl3.onNcLogo(function(asset)
        pcall(function()
            if type(v5) ~= "table" then
                return
            end
            v5._logo = {asset, Vector2.zero, Vector2.zero}
            local targets = {}
            local top = v5.Top
            local mark = typeof(top) == "Instance" and top:FindFirstChild("Logo") or nil
            if mark and mark:IsA("ImageLabel") then
                table.insert(targets, mark)
            end
            local floatBtn = v5._floatBtn
            if typeof(floatBtn) == "Instance" then
                for _, child in ipairs(floatBtn:GetChildren()) do
                    if child:IsA("ImageLabel") then
                        table.insert(targets, child)
                    end
                end
            end
            for _, img in ipairs(targets) do
                img.ImageRectOffset = Vector2.zero
                img.ImageRectSize = Vector2.zero
                img.Image = asset
            end
        end)
    end)

    task.defer(function()
        for i, v6 in ipairs({tbl3.guiParent(), CoreGui}) do
            pcall(function()
                for i2, child in ipairs(v6:GetChildren()) do
                    if not tbl47[child] and child ~= tbl15.Gui and fn4(child) then
                        tbl8.addRoot(child)
                    end
                end
            end)
        end
    end)

    pcall(function()
        v5:SetAccent(tbl2.accent)
    end)

    pcall(function()
        v5:SetEffect("None")
    end)

    if str == "TH" then
        pcall(function()
            v5:SetLanguage("th")
        end)
    end

    local function fn77(arg, arg2, type_, arg3)
        pcall(function()
            local notify = v5.Notify
            local tbl48 = {}
            local title = arg and fn(arg) or "NC HUB"
            tbl48.Title = title
            tbl48.Content = tostring(arg2)
            tbl48.Type = type_
            local str3 = arg3 or (type_ == "success" and "circle-check" or type_ == "error" and "x" or "info")
            tbl48.Icon = fn71(str3)
            tbl48.Duration = 4
            notify(v5, tbl48)
        end)
    end

    local function fn78(arg, arg2)
        fn74(arg, "Button", {
            Name = fn("help"),
            Icon = "info",
            Callback = function()
                tbl15.help(fn(arg2 .. "_t"), fn(arg2 .. "_c"), fn("got_it"))
            end,
        })
    end

    local str3 = "Null Core"
    local str4 = "Roblox"

    local function fn79()
        pcall(function()
            v5:SetStatus({Map = str4, Detail = str3})
        end)
    end

    task.spawn(function()
        local ok, result = pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
        end)

        if ok and type(result) == "table" and type(result.Name) == "string" and result.Name ~= "" then
            str4 = result.Name
        end

        fn79()
    end)

    local function fn80(arg, arg2)
        local v6 = fn3(tbl5[arg2.flag])
        local default = v6
        local flag2 = false

        for i, key in ipairs(arg2.keys) do
            if key == v6 then
                flag2 = true
            end
        end

        if not flag2 then
            default = arg2.default
        end

        local function fn81()
            local tbl48 = {}

            for i, key in ipairs(arg2.keys) do
                tbl48[#tbl48 + 1] = fn(key)
            end

            return tbl48
        end

        local tbl48 = {key = default}
        local tbl49 = {Name = fn(arg2.name)}
        local desc = arg2.desc
        local v7 = desc and fn(arg2.desc)
        tbl49.Tooltip = v7
        tbl49.Options = fn81()
        tbl49.Default = fn(default)

        tbl49.Callback = function(arg3)
            local v8 = fn3(arg3)

            if v8 then
                tbl48.key = v8
                tbl5[arg2.flag] = fn76(v8)

                if arg2.onChange then
                    arg2.onChange(v8)
                end

                tbl6.queue()
            end
        end

        local dropdown = fn74(arg, "Dropdown", tbl49)

        tbl8.onChange(function()
            fn73(function()
                dropdown:SetOptions(fn81())
                dropdown:Set(fn(tbl48.key))
            end)
        end)

        fn75(arg2.flag, dropdown, function(arg3)
            local v8 = fn3(arg3)
            local default2 = v8 or arg2.default
            tbl48.key = default2

            if arg2.onChange then
                arg2.onChange(tbl48.key)
            end
        end, function(arg3)
            local v8 = fn3(arg3)
            local default2 = v8 or arg2.default
            return fn(default2)
        end)

        return default, tbl48
    end

    local function fn81(arg, arg2)
        local tbl48 = {key = "ready", args = {}}

        local function fn82()
            pcall(function()
                if arg2 then
                    arg:SetTitle(fn(arg2))
                end

                arg:SetContent(fn(tbl48.key, table.unpack(tbl48.args)))
            end)
        end

        tbl8.onChange(fn82)

        return function(key, ...)
            tbl48.key = key
            tbl48.args = {...}
            fn82()
        end
    end

    pcall(function()
        v5:Group(fn("grp_main"))
    end)

    local v6 = v5:Tab(fn("tab_home"), fn71("house"))
    local v7 = v5:Tab(fn("tab_player"), fn71("user"))

    pcall(function()
        v5:Group(fn("grp_tools"))
    end)

    local v8 = v5:Tab(fn("tab_explorer"), fn71("boxes"))
    local v9 = v5:Tab(fn("tab_search"), fn71("search"))
    local v10 = v5:Tab(fn("tab_remotes"), fn71("radio-tower"))
    local v11 = v5:Tab(fn("tab_dumper"), fn71("file-braces"))
    fn74(v6:Section(fn("sec_community"), "Left", fn71("message-circle")), "DiscordCard", {ServerId = "1568945564933030019", Invite = "GDY87PYt9n"})
    local v12 = v7:Section(fn("sec_movement"), "Left", fn71("move"))
    local tbl48 = {Name = fn("fly"), Tooltip = fn("fly_d")}
    local default = tbl5.Fly == true
    tbl48.Default = default
    tbl48.Keybind = true

    tbl48.Callback = function(fly)
        tbl5.Fly = fly
        tbl9.setFly(fly)
        tbl6.queue()
    end

    fn75("Fly", fn74(v12, "Toggle", tbl48), function(arg)
        local setFly = tbl9.setFly
        local flag2 = arg == true
        setFly(flag2)
    end)

    local tbl49 = {Name = fn("fly_speed"), Min = 10, Max = 300, Step = 5}
    local flySpeed = tbl5.FlySpeed
    local default2 = flySpeed or 60
    tbl49.Default = default2

    tbl49.Callback = function(flySpeed2)
        tbl5.FlySpeed = flySpeed2
        tbl6.queue()
    end

    fn75("FlySpeed", fn74(v12, "Slider", tbl49))

    local tbl50 = {
        Name = fn("speed"),
        Tooltip = fn("speed_d"),
        Min = 16,
        Max = 500,
        Step = 1,
    }

    local walkSpeed = tbl5.WalkSpeed
    local default3 = walkSpeed or 16
    tbl50.Default = default3

    tbl50.Callback = function(walkSpeed2)
        tbl5.WalkSpeed = walkSpeed2
        tbl9.setSpeed(walkSpeed2)
        tbl6.queue()
    end

    fn75("WalkSpeed", fn74(v12, "Slider", tbl50), tbl9.setSpeed)

    local tbl51 = {
        Name = fn("jump"),
        Tooltip = fn("jump_d"),
        Min = 50,
        Max = 500,
        Step = 1,
    }

    local jumpPower = tbl5.JumpPower
    local default4 = jumpPower or 50
    tbl51.Default = default4

    tbl51.Callback = function(jumpPower2)
        tbl5.JumpPower = jumpPower2
        tbl9.setJump(jumpPower2)
        tbl6.queue()
    end

    fn75("JumpPower", fn74(v12, "Slider", tbl51), tbl9.setJump)
    local tbl52 = {Name = fn("infjump"), Tooltip = fn("infjump_d")}
    local default5 = tbl5.InfJump == true
    tbl52.Default = default5

    tbl52.Callback = function(infJump)
        tbl5.InfJump = infJump
        tbl9.setInfJump(infJump)
        tbl6.queue()
    end

    fn75("InfJump", fn74(v12, "Toggle", tbl52), function(arg)
        local setInfJump = tbl9.setInfJump
        local flag2 = arg == true
        setInfJump(flag2)
    end)

    local v13 = v7:Section(fn("sec_character"), "Right", fn71("user"))
    local tbl53 = {Name = fn("noclip"), Tooltip = fn("noclip_d")}
    local default6 = tbl5.Noclip == true
    tbl53.Default = default6
    tbl53.Keybind = true

    tbl53.Callback = function(noclip)
        tbl5.Noclip = noclip
        tbl9.setNoclip(noclip)
        tbl6.queue()
    end

    fn75("Noclip", fn74(v13, "Toggle", tbl53), function(arg)
        local setNoclip = tbl9.setNoclip
        local flag2 = arg == true
        setNoclip(flag2)
    end)

    local tbl54 = {Name = fn("clicktp"), Tooltip = fn("clicktp_d")}
    local default7 = tbl5.ClickTp == true
    tbl54.Default = default7

    tbl54.Callback = function(clickTp)
        tbl5.ClickTp = clickTp
        tbl9.setClickTp(clickTp)
        tbl6.queue()
    end

    fn75("ClickTp", fn74(v13, "Toggle", tbl54), function(arg)
        local setClickTp = tbl9.setClickTp
        local flag2 = arg == true
        setClickTp(flag2)
    end)

    fn74(v13, "Button", {
        Name = fn("reset"),
        Icon = "refresh-cw",
        Callback = function()
            tbl9.reset()
            fn77("tab_player", fn("reset_n"), "success", "refresh-cw")
        end,
    })

    local v14 = v7:Section(fn("sec_world"), "Left", fn71("sun"))
    local tbl55 = {Name = fn("fullbright"), Tooltip = fn("fullbright_d")}
    local default8 = tbl5.Fullbright == true
    tbl55.Default = default8

    tbl55.Callback = function(fullbright)
        tbl5.Fullbright = fullbright
        tbl9.setFullbright(fullbright)
        tbl6.queue()
    end

    fn75("Fullbright", fn74(v14, "Toggle", tbl55), function(arg)
        local setFullbright = tbl9.setFullbright
        local flag2 = arg == true
        setFullbright(flag2)
    end)

    local tbl56 = {Name = fn("fov"), Min = 30, Max = 120, Step = 1}
    local fov = tbl5.Fov
    local default9 = fov or 70
    tbl56.Default = default9

    tbl56.Callback = function(fov2)
        tbl5.Fov = fov2
        tbl9.setFov(fov2)
        tbl6.queue()
    end

    fn75("Fov", fn74(v14, "Slider", tbl56), tbl9.setFov)
    local v15 = v7:Section(fn("sec_session"), "Right", fn71("power"))
    local tbl57 = {Name = fn("afk"), Tooltip = fn("afk_d")}
    local default10 = tbl5.AntiAFK ~= false
    tbl57.Default = default10

    tbl57.Callback = function(antiAFK)
        tbl5.AntiAFK = antiAFK
        tbl9.setAntiAfk(antiAFK)
        tbl6.queue()
    end

    fn75("AntiAFK", fn74(v15, "Toggle", tbl57), function(arg)
        local setAntiAfk = tbl9.setAntiAfk
        local flag2 = arg ~= false
        setAntiAfk(flag2)
    end)

    fn80(v15, {
        name = "spawn",
        desc = "spawn_d",
        keys = {"sp_default", "sp_last", "sp_safe"},
        default = "sp_default",
        flag = "SpawnLocation",
    })

    fn74(v15, "Button", {
        Name = fn("rejoin"),
        Icon = "log-in",
        Callback = function()
            fn77("tab_player", fn("rejoin_n"), nil, "log-in")
            task.wait(0.8)
            tbl9.rejoin()
        end,
    })

    fn74(v15, "Button", {
        Name = fn("copy_join"),
        Icon = "link",
        Callback = function()
            tbl3.clipboard(string.format("game:GetService(\"TeleportService\"):TeleportToPlaceInstance(%d, \"%s\")", game.PlaceId, game.JobId))
            fn77("sec_session", fn("copy_join_n"), "success", "copy")
        end,
    })

    fn74(v15, "Button", {
        Name = fn("hop"),
        Icon = "shuffle",
        Callback = function()
            fn77("tab_player", fn("hop_n"), nil, "shuffle")

            if not tbl9.serverHop() then
                fn77("tab_player", fn("hop_fail"), "error")
            end
        end,
    })

    local v16 = v8:Section(fn("sec_dex"), "Left", fn71("boxes"))

    local toggle = fn74(v16, "Toggle", {
        Name = fn("dex_open"),
        Default = false,
        Keybind = true,
        Callback = function(arg)
            local open = tbl15.open
            local flag2 = arg == true
            open(flag2)
        end,
    })

    local tbl58 = {Name = fn("dex_live")}
    local default11 = tbl5.DexLive ~= false
    tbl58.Default = default11

    tbl58.Callback = function(dexLive)
        tbl5.DexLive = dexLive
        tbl15.Live = dexLive
        tbl6.queue()
    end

    fn75("DexLive", fn74(v16, "Switch", tbl58), function(arg)
        local live = arg ~= false
        tbl15.Live = live
    end)

    local live = tbl5.DexLive ~= false
    tbl15.Live = live

    fn74(v16, "Button", {
        Name = fn("dex_pick"),
        Icon = "crosshair",
        Style = "Primary",
        Callback = function()
            tbl15.pick()

            fn73(function()
                toggle:Set(true)
            end)
        end,
    })

    tbl15.onOpen = function()
        pcall(function()
            v5:SetVisible(false)
        end)
    end

    tbl15.onClose = function()
        fn73(function()
            toggle:Set(false)
        end)

        pcall(function()
            v5:SetVisible(true)
        end)
    end

    local paragraph = fn74(v8:Section(fn("sec_selection"), "Right", fn71("crosshair")), "Paragraph", {Title = fn("dex_none"), Content = fn("sel_hint")})

    tbl8.onChange(function()
        if not tbl15.Selected then
            pcall(function()
                paragraph:SetTitle(fn("dex_none"))
                paragraph:SetContent(fn("sel_hint"))
            end)
        end
    end)

    tbl15.onSelect = function(arg)
        pcall(function()
            paragraph:SetTitle(arg.Name .. "  ·  " .. arg.ClassName)
            paragraph:SetContent(tbl15.fullName(arg))
        end)
    end

    local v17 = v8:Section(fn("sec_hidden"), "Right", fn71("eye"))
    local stat = fn74(v17, "Stat", {Name = fn("nil_total"), Value = "-"})
    local stat2 = fn74(v17, "Stat", {Name = fn("nil_scripts"), Value = "-"})
    local stat3 = fn74(v17, "Stat", {Name = fn("nil_remotes"), Value = "-"})
    local tbl59 = {}

    local function scanNil()
        if type(getnilinstances) == "function" then
            local ok, result = pcall(getnilinstances)

            if ok and type(result) == "table" then
                local n4 = 0
                local n5 = 0
                tbl59 = {}

                for i, v18 in ipairs(result) do
                    local ok2, result2 = pcall(function()
                        return v18.ClassName
                    end)

                    local flag2 = false

                    pcall(function()
                        local isGuiBase2d = v18:IsA("GuiBase2d")
                        local isUIComponent = isGuiBase2d or v18:IsA("UIComponent") or v18:IsA("UIBase") or v18:IsA("TweenBase") or v18:IsA("AnimationTrack")

                        if not isUIComponent then
                            local isValueBase = v18:IsA("ValueBase")
                            isUIComponent = isValueBase and v18.Name == "Value"
                        end

                        flag2 = isUIComponent
                    end)

                    if ok2 and not flag2 then
                        tbl59[#tbl59 + 1] = v18

                        if result2 == "LocalScript" or result2 == "ModuleScript" or result2 == "Script" then
                            n4 = n4 + 1
                        end

                        if result2:find("Remote") or result2:find("Bindable") then
                            n5 = n5 + 1
                        end
                    end
                end

                pcall(function()
                    stat:Set(tbl3.commas(#tbl59))
                    stat2:Set(tostring(n4))
                    stat3:Set(tostring(n5))
                end)

                return true
            end

            fn77("sec_hidden", fn("nil_na"), "error")
            return false
        end

        fn77("sec_hidden", fn("nil_na"), "error")
        return false
    end

    tbl15.scanNil = scanNil

    tbl15.nilList = function()
        return tbl59
    end

    fn74(v17, "Button", {
        Name = fn("nil_scan"),
        Icon = "search",
        Callback = function()
            if scanNil() then
                fn77("sec_hidden", fn("nil_done", #tbl59), "success", "eye")
            end
        end,
    })

    fn74(v17, "Button", {
        Name = fn("nil_save"),
        Icon = "save",
        Callback = function()
            if #tbl59 == 0 and not scanNil() then
                return
            end

            local tbl60 = {
                "NC HUB NIL INSTANCES",
                "PlaceId: " .. game.PlaceId,
                "Total: " .. #tbl59,
                "",
            }

            for i, v18 in ipairs(tbl59) do
                pcall(function()
                    tbl60[#tbl60 + 1] = v18.ClassName .. " | " .. v18:GetFullName()
                end)
            end

            tbl3.ensureFolder(tbl.Root)
            local str5 = tbl.Root .. "/NilInstances_" .. game.PlaceId .. ".txt"
            local v18 = tbl3.write(str5, table.concat(tbl60, "\n"))
            local savedTo = v18 and fn("saved_to", str5) or fn("err_nowrite")
            local str6 = v18 and "success" or "error"
            fn77("sec_hidden", savedTo, str6)
        end,
    })

    local v18 = v9:Section(fn("sec_index"), "Left", fn71("database"))
    local stat4 = fn74(v18, "Stat", {Name = fn("ix_scripts"), Value = 0})
    local stat5 = fn74(v18, "Stat", {Name = fn("ix_lines"), Value = 0})
    local progress = fn74(v18, "Progress", {Name = fn("ix_progress"), Min = 0, Max = 1, Default = 0})
    local flag2 = tbl5.IxModules ~= false
    local flag3 = tbl5.IxCache ~= false

    fn74(v18, "Switch", {
        Name = fn("ix_modules"),
        Default = flag2,
        Callback = function(ixModules)
            flag2 = ixModules
            tbl5.IxModules = ixModules
            tbl6.queue()
        end,
    })

    fn74(v18, "Switch", {
        Name = fn("ix_cache"),
        Default = flag3,
        Callback = function(ixCache)
            flag3 = ixCache
            tbl5.IxCache = ixCache
            tbl6.queue()
        end,
    })

    local function onProgress(arg)
        pcall(function()
            stat4:Set(#tbl14.entries)
        end)

        pcall(function()
            stat5:Set(tbl14.lines)
        end)

        pcall(function()
            progress:SetMax(math.max(1, tbl14.total))
            progress:Set(tbl14.done)
        end)

        if arg == true then
            fn77("tab_search", fn("ix_done", #tbl14.entries, tbl14.failed), "success", "check")
        end
    end

    tbl14.onProgress = onProgress

    fn74(v18, "Button", {
        Name = fn("ix_build"),
        Icon = "play",
        Style = "Primary",
        Callback = function()
            if not tbl14.running then
                local v19, v20 = tbl14.build(flag2, flag3)

                if not v19 and v20 == "nodecompile" then
                    fn77("tab_search", fn("ix_nodec"), "error")
                elseif v19 then
                    fn77("tab_search", fn("ix_started"), nil, "loader")
                end

                return
            end

            fn77("tab_search", fn("ix_busy"))
        end,
    })

    fn74(v18, "Button", {
        Name = fn("ix_clear"),
        Icon = "trash-2",
        Callback = function()
            tbl14.clear()
            onProgress()
        end,
    })

    fn78(v18, "h_index")
    local v19 = v9:Section(fn("sec_options"), "Left", fn71("sliders-horizontal"))
    local flag4 = tbl5.IxCase == true
    local flag5 = tbl5.IxWord == true

    fn74(v19, "Switch", {
        Name = fn("ix_case"),
        Default = flag4,
        Callback = function(ixCase)
            flag4 = ixCase
            tbl5.IxCase = ixCase
            tbl6.queue()
        end,
    })

    fn74(v19, "Switch", {
        Name = fn("ix_word"),
        Default = flag5,
        Callback = function(ixWord)
            flag5 = ixWord
            tbl5.IxWord = ixWord
            tbl6.queue()
        end,
    })

    local v20 = v9:Section(fn("sec_find"), "Right", fn71("search"))
    local str5 = ""

    local input = fn74(v20, "Input", {
        Name = fn("ix_query"),
        Placeholder = "FireServer, Damage, Coins",
        Callback = function(arg)
            local v21 = tostring
            local str6 = arg or ""
            str5 = v21(str6)
        end,
    })

    local stat6 = fn74(v20, "Stat", {Name = fn("ix_matches"), Value = 0})
    local tbl60 = {}
    local v21 = nil
    local paragraph2 = nil

    local dropdown = fn74(v20, "Dropdown", {
        Name = fn("ix_results"),
        Options = {fn("ix_none")},
        Default = fn("ix_none"),
        Callback = function(arg)
            local flag6 = type(arg) == "table" and arg[1] or arg
            local v22 = flag6

            for i, v23 in ipairs(tbl60) do
                if v23.label == v22 then
                    v21 = v23

                    pcall(function()
                        paragraph2:SetTitle(table.concat(v23.entry.parts, ".") .. "  ·  " .. fn("ix_line", v23.line))
                        paragraph2:SetContent(tbl14.context(v23, 2))
                    end)

                    return
                end
            end
        end,
    })

    paragraph2 = fn74(v20, "Paragraph", {Title = fn("ix_preview"), Content = fn("ix_preview_c")})

    fn74(v20, "Button", {
        Name = fn("ix_search"),
        Icon = "search",
        Style = "Primary",
        Callback = function()
            local v22 = str5

            pcall(function()
                local v23 = input:Get()
                local v24 = v23 or v22
                v22 = v24
            end)

            local v23 = tostring
            local str6 = v22 or ""
            v22 = v23(str6)

            if not v22:match("^%s*$") then
                if #tbl14.entries == 0 then
                    if not tbl14.loadCache() then
                        fn77("tab_search", fn("ix_need"), "error")
                        return
                    end
                    onProgress()
                end

                local v24, v25 = tbl14.find(v22, {matchCase = flag4, wholeWord = flag5, limit = 200})
                tbl60 = v24
                local tbl61 = {}
                local tbl62 = {}

                for i, v26 in ipairs(tbl60) do
                    local str7 = v26.text:gsub("^%s+", "")
                    local str8 = str7

                    if #str7 > 38 then
                        str8 = str7:sub(1, 36) .. "…"
                    end

                    local label = v26.entry.name .. " · " .. v26.line .. " · " .. str8

                    while tbl62[label] do
                        label = label .. " "
                    end

                    tbl62[label] = true
                    v26.label = label
                    tbl61[#tbl61 + 1] = label
                end

                if #tbl61 == 0 then
                    tbl61 = {fn("ix_none")}
                end

                pcall(function()
                    stat6:Set(v25)
                end)

                fn73(function()
                    dropdown:SetOptions(tbl61)
                    dropdown:Set(tbl61[1])
                end)

                v21 = tbl60[1]

                pcall(function()
                    if v21 then
                        paragraph2:SetTitle(table.concat(v21.entry.parts, ".") .. "  ·  " .. fn("ix_line", v21.line))
                        paragraph2:SetContent(tbl14.context(v21, 2))
                    else
                        paragraph2:SetTitle(fn("ix_preview"))
                        paragraph2:SetContent(fn("ix_nohit", v22))
                    end
                end)

                return
            end

            fn77("tab_search", fn("ix_empty_q"), "error")
        end,
    })

    fn74(v20, "Button", {
        Name = fn("ix_open"),
        Icon = "file-code",
        Callback = function()
            if not v21 then
                fn77("tab_search", fn("ix_pick"), "error")
                return
            end
            local inst = v21.entry.inst
            local v22 = inst

            if not inst or not inst.Parent then
                v22 = fn12(v21.entry.parts)
            end

            if not v22 then
                fn77("tab_search", fn("ix_gone"), "error")
                return
            end
            tbl15.openSource(v22, v21.line)

            fn73(function()
                toggle:Set(true)
            end)
        end,
    })

    fn74(v20, "Button", {
        Name = fn("ix_copy"),
        Icon = "copy",
        Callback = function()
            if v21 then
                tbl3.clipboard(v21.text)
                fn77("tab_search", fn("r_copied"), "success")
            end
        end,
    })

    fn78(v20, "h_search")

    task.delay(2.5, function()
        if not tbl12.Dead and tbl14.loadCache() then
            onProgress()
        end
    end)

    local v22 = v10:Section(fn("sec_spy"), "Left", fn71("radio-tower"))

    local toggle2 = fn74(v22, "Toggle", {
        Name = fn("spy_toggle"),
        Default = false,
        Keybind = true,
        Callback = function(arg)
            local setRecording = tbl12.setRecording
            local flag6 = arg == true
            setRecording(flag6)

            if tbl12.Recording and tbl12.HookMethod == "unsupported" then
                fn77("t_spy", fn("spy_unavail"), "error")
            end
        end,
    })

    tbl12.onRecording = function(arg)
        fn73(function()
            toggle2:Set(arg)
        end)
    end

    local stat7 = fn74(v22, "Stat", {Name = fn("spy_captured"), Value = 0})
    local stat8 = fn74(v22, "Stat", {Name = fn("spy_rate"), Value = 0})
    local stat9 = fn74(v22, "Stat", {Name = fn("spy_out"), Value = 0})
    local stat10 = fn74(v22, "Stat", {Name = fn("spy_in"), Value = 0})
    local sparkline = fn74(v22, "Sparkline", {Name = fn("spy_traffic"), Points = 40, Suffix = "/s"})

    local progress2 = fn74(v22, "Progress", {
        Name = fn("spy_store"),
        Min = 0,
        Max = tbl12.Opts.Max,
        Default = 0,
    })

    fn78(v22, "h_spy")
    local v23 = v10:Section(fn("sec_feed"), "Right", fn71("terminal"))
    local console = fn74(v23, "Console", {Height = 240})
    local spyFileName = tbl5.SpyFileName or "RemoteSpy"

    fn74(v23, "Button", {
        Name = fn("save_file"),
        Icon = "save",
        Style = "Primary",
        Callback = function()
            local v24 = tbl12.generateScript()
            if not v24 then
                fn77("t_spy", fn("no_data"), "error")
                return
            end

            if not tbl3.ensureFolder(tbl.Remotes) then
                fn77("t_spy", fn("err_folder", tbl.Remotes), "error")
                return
            end
            local remotes = tbl.Remotes
            local safeName = tbl3.safeName
            local str6 = spyFileName ~= "" and spyFileName or "RemoteSpy"
            local str7 = remotes .. "/" .. safeName(str6) .. "_" .. os.date("%H%M%S") .. ".lua"
            local v25, v26 = tbl3.write(str7, v24)

            if v25 then
                fn77("t_spy", fn("saved_to", str7), "success")
            else
                fn77("t_spy", fn("save_fail", tostring(v26)), "error")
            end
        end,
    })

    fn74(v23, "Button", {
        Name = fn("spy_copy"),
        Icon = "clipboard",
        Callback = function()
            local v24 = tbl12.generateScript()
            if not v24 then
                fn77("t_spy", fn("no_data"), "error")
                return
            end
            tbl3.clipboard(v24)
            fn77("t_spy", fn("r_copied"), "success")
        end,
    })

    local n4 = 0
    local n5 = 0

    fn74(v23, "Button", {
        Name = fn("clear"),
        Icon = "trash-2",
        Callback = function()
            tbl12.clear()

            pcall(function()
                console:Clear()
            end)

            n4 = 0
            n5 = 0
        end,
    })

    fn78(v23, "h_feed")
    local tbl61 = {}

    local function fn82(arg, arg2, arg3)
        if tbl61[arg2] ~= arg3 then
            tbl61[arg2] = arg3

            pcall(function()
                arg:Set(arg3)
            end)
        end
    end

    local tbl62 = {}
    local n6 = 0

    local lastSpyTotal = -1
    task.spawn(function()
        while not tbl12.Dead do
            if not tbl12.Recording and tbl12.Total == lastSpyTotal and tbl12.QTail < tbl12.QHead then
                if str3 ~= "Null Core" then
                    str3 = "Null Core"
                    fn79()
                end
                task.wait(0.8)
                continue
            end
            lastSpyTotal = tbl12.Total
            task.wait(0.25)
            local now = os.clock()
            tbl62[#tbl62 + 1] = {now, tbl12.Total}

            while #tbl62 > 1 and now - tbl62[1][1] > 1 do
                table.remove(tbl62, 1)
            end

            local v24 = tbl62[1]
            local n7 = now - v24[1] > 0.05 and math.floor((tbl12.Total - v24[2]) / (now - v24[1]) + 0.5) or 0
            fn82(stat7, "cap", tbl12.Total)
            fn82(stat8, "rate", n7)
            fn82(stat9, "out", tbl12.Out + tbl12.Bind)
            fn82(stat10, "in", tbl12.In)

            if tbl61.max ~= tbl12.Opts.Max then
                tbl61.max = tbl12.Opts.Max

                pcall(function()
                    progress2:SetMax(tbl12.Opts.Max)
                end)
            end

            fn82(progress2, "store", #tbl12.Logs)
            n6 = n6 + 1

            if n6 >= 3 then
                n6 = 0

                pcall(function()
                    sparkline:Push(n7)
                end)
            end

            local feed = tbl12.Feed
            local v25 = feed[#feed]

            if v25 and n4 < v25.Seq then
                local n8 = #feed

                while n8 > 1 and n4 < feed[n8 - 1].Seq and #feed - n8 < 5 do
                    n8 = n8 - 1
                end

                for i = n8, #feed do
                    n5 = n5 + 1

                    if n5 > 250 then
                        n5 = 0

                        pcall(function()
                            console:Clear()
                        end)
                    end

                    local v26 = feed[i]

                    pcall(function()
                        local append = console.Append
                        local v27 = tbl12.feedLine(v26)
                        local str6 = v26.Dir == "In" and "success" or v26.Dir == "Bind" and "warn" or nil
                        append(console, v27, str6)
                    end)
                end

                n4 = v25.Seq
            end

            local recording = tbl12.Recording
            local stRec = recording and fn("st_rec", tbl12.Total) or "Null Core"

            if stRec ~= str3 then
                str3 = stRec
                fn79()
            end
        end
    end)

    local v24 = v10:Section(fn("sec_scope"), "Right", fn71("layers"))

    local function fn83(arg)
        local tbl63 = {}

        if type(arg) == "table" then
            for k, v25 in pairs(arg) do
                if type(k) == "number" then
                    tbl63[tostring(v25)] = true
                elseif v25 then
                    tbl63[tostring(k)] = true
                end
            end
        elseif arg ~= nil then
            tbl63[tostring(arg)] = true
        end

        return tbl63
    end

    local function fn84(arg, arg2, arg3, arg4, arg5)
        local tbl63 = {}
        local tbl64 = {}

        for i, v25 in ipairs(arg2) do
            tbl63[#tbl63 + 1] = arg3(v25)

            if arg4(v25) then
                tbl64[#tbl64 + 1] = arg3(v25)
            end
        end

        local dropdown2 = fn74(v24, "Dropdown", {
            Name = fn(arg),
            Multi = true,
            Options = tbl63,
            Default = tbl64,
            Callback = function(arg6)
                local v25 = fn83(arg6)

                for i, v26 in ipairs(arg2) do
                    local flag6 = v25[arg3(v26)] == true
                    arg5(v26, flag6)
                end

                tbl6.queue()
            end,
        })

        table.insert(tbl46, {
            refresh = function()
                local tbl65 = {}

                for i, v25 in ipairs(arg2) do
                    if arg4(v25) then
                        tbl65[#tbl65 + 1] = arg3(v25)
                    end
                end

                fn73(function()
                    dropdown2:Set(tbl65)
                end)
            end,
        })

        return dropdown2
    end

    fn84("sec_types", tbl10, function(arg)
        return fn("c_" .. arg)
    end, function(arg)
        return tbl12.Opts.Types[arg]
    end, function(arg, arg2)
        tbl12.Opts.Types[arg] = arg2
        tbl5["Spy_T_" .. arg] = arg2

        if arg == "Incoming" and arg2 and tbl12.Recording then
            tbl12.setupIncoming()
        end
    end)

    fn84("sec_areas", tbl11, function(arg)
        return fn(arg)
    end, function(arg)
        return tbl12.Opts.Areas[arg]
    end, function(arg, arg2)
        tbl12.Opts.Areas[arg] = arg2
        tbl5["Spy_A_" .. arg] = arg2
    end)

    local v25 = v10:Section(fn("sec_filter"), "Left", fn71("sliders-horizontal"))

    local SpyIgnore = fn75("SpyIgnore", fn74(v25, "Input", {
        Name = fn("ign"),
        Placeholder = fn("ph_names"),
        Callback = function(arg)
            tbl5.SpyIgnore = tostring(arg)
            tbl12.Opts.Ignore = fn8(arg)
            tbl6.queue()
        end,
    }), function(arg)
        tbl12.Opts.Ignore = fn8(arg)
    end)

    local SpyOnly = fn75("SpyOnly", fn74(v25, "Input", {
        Name = fn("only"),
        Placeholder = fn("ph_names"),
        Callback = function(arg)
            tbl5.SpyOnly = tostring(arg)
            tbl12.Opts.Only = fn8(arg)
            tbl6.queue()
        end,
    }), function(arg)
        tbl12.Opts.Only = fn8(arg)
    end)

    local input2 = fn74(v25, "Input", {
        Name = fn("remote_name"),
        Placeholder = "RemoteSpy",
        Callback = function(arg)
            spyFileName = tostring(arg)
            tbl5.SpyFileName = spyFileName
            tbl6.queue()
        end,
    })

    fn73(function()
        if tbl5.SpyIgnore then
            SpyIgnore:Set(tbl5.SpyIgnore)
        end

        if tbl5.SpyOnly then
            SpyOnly:Set(tbl5.SpyOnly)
        end

        input2:Set(spyFileName)
    end)

    fn75("SpyMax", fn74(v25, "Slider", {
        Name = fn("maxlogs"),
        Min = 100,
        Max = 20000,
        Step = 100,
        Default = tbl12.Opts.Max,
        Callback = function(arg)
            local opts = tbl12.Opts
            local floor = math.floor
            local num = tonumber(arg)
            local n7 = num or 5000
            opts.Max = floor(n7)
            tbl5.SpyMax = tbl12.Opts.Max
            tbl6.queue()
        end,
    }), function(arg)
        local opts = tbl12.Opts
        local floor = math.floor
        local num = tonumber(arg)
        local n7 = num or 5000
        opts.Max = floor(n7)
    end)

    fn78(v25, "h_filter")
    local tbl63 = {}
    local fileName = tbl5.FileName
    local fileName2 = fileName or "DumpedMap"
    tbl63.FileName = fileName2
    local scriptDumpFileName = tbl5.ScriptDumpFileName
    local scriptDumpFileName2 = scriptDumpFileName or "ClientScripts"
    tbl63.ScriptDumpFileName = scriptDumpFileName2
    local clientRuntimeFileName = tbl5.ClientRuntimeFileName
    local clientRuntimeFileName2 = clientRuntimeFileName or "ClientRuntime"
    tbl63.ClientRuntimeFileName = clientRuntimeFileName2
    local remoteDumpFileName = tbl5.RemoteDumpFileName
    local remoteDumpFileName2 = remoteDumpFileName or "RemoteDump"
    tbl63.RemoteDumpFileName = remoteDumpFileName2
    local v26 = v11:Section(fn("sec_dump_set"), "Left", fn71("settings-2"))

    local v27, v28 = fn80(v26, {
        name = "dump_mode",
        desc = "dump_mode_d",
        keys = {"mode_source", "mode_full", "mode_decomp"},
        default = "mode_source",
        flag = "DumpMode",
    })

    local ok, result = pcall(function()
        return v26:Group(fn("sec_files"))
    end)

    local v29 = ok and result or v26
    local v30 = v29

    for i, v31 in ipairs({
        {"main_name", "FileName"},
        {"script_name", "ScriptDumpFileName"},
        {"client_name", "ClientRuntimeFileName"},
        {"remote_name", "RemoteDumpFileName"},
    }) do
        local v32 = v31[2]

        local input3 = fn74(v30, "Input", {
            Name = fn(v31[1]),
            Placeholder = tbl63[v32],
            Callback = function(arg)
                tbl63[v32] = tostring(arg)
                tbl5[v32] = tbl63[v32]
                tbl6.queue()
            end,
        })

        fn73(function()
            input3:Set(tbl63[v32])
        end)
    end

    fn78(v26, "h_dumpset")

    local tbl64 = {
        "Workspace",
        "Players",
        "ReplicatedStorage",
        "ReplicatedFirst",
        "StarterGui",
        "StarterPlayer",
    }

    local tbl65 = {}
    local v31 = v11:Section(fn("sec_roots"), "Right", fn71("folder-tree"))

    for i, v32 in ipairs(tbl64) do
        local flag6 = tbl5["DumpRoot_" .. v32] == true
        tbl65[v32] = flag6

        fn75("DumpRoot_" .. v32, fn74(v31, "Switch", {
            Name = fn(v32),
            Default = tbl65[v32],
            Callback = function(arg)
                local flag7 = arg == true
                tbl65[v32] = flag7
                tbl5["DumpRoot_" .. v32] = tbl65[v32]
                tbl6.queue()
            end,
        }), function(arg)
            local flag7 = arg == true
            tbl65[v32] = flag7
        end)
    end

    local function fn85()
        local tbl66 = {}

        for i, v32 in ipairs(tbl64) do
            if tbl65[v32] then
                local ok2, result2 = pcall(function()
                    return game:GetService(v32)
                end)

                if ok2 and result2 then
                    tbl66[#tbl66 + 1] = result2
                end
            end
        end

        return tbl66
    end

    local function fn86(arg, arg2)
        local v32 = tbl3.safeName(tbl63[arg])
        local flag6 = v32 ~= "" and v32 or arg2
        return flag6
    end

    fn74(v31, "Button", {
        Name = fn("dump_sel"),
        Icon = "play",
        Style = "Primary",
        Callback = function()
            local v32 = fn85()
            if #v32 == 0 then
                fn77("tab_dumper", fn("no_root"), "error")
                return
            end
            fn77("tab_dumper", fn("dumping"), nil, "loader")

            local ok2, result2 = pcall(function()
                local FileName = fn86("FileName", "DumpedMap")

                if v28.key == "mode_full" then
                    local v33, v34 = tbl13.rbxl(FileName .. "_Full_" .. game.PlaceId, {noscripts = false, mode = "optimized"})

                    if not v33 then
                        error(v34)
                    end
                else
                    if type(writefile) ~= "function" then
                        error(fn("err_nowrite"))
                    end

                    if not tbl3.ensureFolder(tbl.Dumps) then
                        error(fn("err_folder", tbl.Dumps))
                    end

                    local v33 = writefile
                    local str6 = tbl.Dumps .. "/" .. FileName .. "_" .. game.PlaceId .. ".lua"
                    local instanceScript = tbl13.instanceScript
                    local tbl66 = {}
                    local decompile_ = v28.key == "mode_decomp"
                    tbl66.decompile = decompile_
                    v33(str6, instanceScript(v32, tbl66))
                end
            end)

            if ok2 then
                fn77("tab_dumper", fn("dump_ok"), "success")
            else
                fn77("tab_dumper", fn("dump_fail", tostring(result2)), "error")
            end
        end,
    })

    fn78(v31, "h_roots")

    fn74(v31, "Button", {
        Name = fn("dump_all"),
        Icon = "database",
        Callback = function()
            fn77("tab_dumper", fn("dumping_all"), nil, "loader")

            local ok2, result2 = pcall(function()
                local v32, v33 = tbl13.rbxl(fn86("FileName", "DumpedMap") .. "_All_" .. game.PlaceId, {noscripts = false, mode = "full"})

                if not v32 then
                    error(v33)
                end
            end)

            if ok2 then
                fn77("tab_dumper", fn("dump_all_ok"), "success")
            else
                fn77("tab_dumper", fn("dump_fail", tostring(result2)), "error")
            end
        end,
    })

    local v32 = v11:Section(fn("map"), "Left", fn71("map"))
    local v33 = tostring
    local mapExportFormat = tbl5.MapExportFormat
    local str6 = mapExportFormat or "rbxl"
    local str7 = v33(str6):find("txt") and "txt" or "rbxl"

    fn74(v32, "Segmented", {
        Name = fn("map_fmt"),
        Options = {".rbxl", ".txt"},
        Default = "." .. str7,
        Callback = function(arg)
            local v34 = tostring
            local flag6 = type(arg) == "table" and arg[1] or arg
            local pos = v34(flag6):find("txt")
            local mapExportFormat2 = pos and "txt" or "rbxl"
            tbl5.MapExportFormat = mapExportFormat2
            tbl6.queue()
        end,
    })

    fn74(v32, "Button", {
        Name = fn("dump_map"),
        Icon = "map",
        Callback = function()
            fn77("map", fn("map_dumping"), nil, "loader")

            if str7 == "rbxl" then
                local v34, v35 = tbl13.mapRbxl(tbl63.FileName)

                if v34 then
                    fn77("map", fn("map_saved", tostring(v35)), "success")
                else
                    fn77("map", fn("map_none", tostring(v35)), "error")
                end
            else
                local str8 = tbl.Maps .. "/" .. fn86("FileName", "DumpedMap") .. "_Map_" .. game.PlaceId .. ".txt"

                local ok2, result2 = pcall(function()
                    if type(writefile) ~= "function" then
                        error(fn("err_nowrite"))
                    end

                    if not tbl3.ensureFolder(tbl.Maps) then
                        error(fn("err_folder", tbl.Maps))
                    end

                    writefile(str8, tbl13.instanceScript({workspace}, {skipScripts = true}))
                end)

                if ok2 and tbl13.waitForFile(str8, 3) then
                    fn77("map", fn("map_txt_ok", str8), "success")
                elseif ok2 then
                    fn77("map", fn("map_txt_nf"), "error")
                else
                    fn77("map", fn("dump_fail", tostring(result2)), "error")
                end
            end
        end,
    })

    local v34 = v11:Section(fn("sec_scripts"), "Right", fn71("file-code"))
    local v35 = fn81(fn74(v34, "Paragraph", {Title = fn("script_status"), Content = fn("ready")}), "script_status")

    local progress3 = fn74(v34, "Progress", {
        Name = fn("dump_progress"),
        Min = 0,
        Max = 1,
        Default = 0,
    })

    local function fn87(arg, arg2)
        pcall(function()
            progress3:SetMax(math.max(1, arg2))
            progress3:Set(arg)
        end)
    end

    local tbl66 = {}
    local localScript = tbl5.Dump_LocalScript ~= false
    tbl66.LocalScript = localScript
    local moduleScript = tbl5.Dump_ModuleScript ~= false
    tbl66.ModuleScript = moduleScript

    for i, v36 in ipairs({"LocalScript", "ModuleScript"}) do
        fn75("Dump_" .. v36, fn74(v34, "Switch", {
            Name = fn(v36),
            Default = tbl66[v36],
            Callback = function(arg)
                local flag6 = arg == true
                tbl66[v36] = flag6
                tbl5["Dump_" .. v36] = tbl66[v36]
                tbl6.queue()
            end,
        }), function(arg)
            local flag6 = arg ~= false
            tbl66[v36] = flag6
        end)
    end

    fn74(v34, "Button", {
        Name = fn("dump_scripts"),
        Icon = "file-code",
        Style = "Primary",
        Callback = function()
            local v36 = fn85()

            if #v36 == 0 then
                v35("st_failed", fn("no_root"))
                fn77("t_script_dump", fn("no_root"), "error")
                return
            end

            v35("dumping")

            local ok2, result2 = pcall(tbl13.scripts, v36, {
                LocalScript = tbl66.LocalScript,
                ModuleScript = tbl66.ModuleScript,
                FileName = tbl63.ScriptDumpFileName,
                onProgress = fn87,
            })

            if ok2 then
                if result2.ok then
                    v35("st_script", result2.count, result2.readable, result2.unavailable)
                    fn77("t_script_dump", fn("st_script", result2.count, result2.readable, result2.unavailable), "success")
                else
                    v35("st_failed", tostring(result2.error))
                    fn77("t_script_dump", tostring(result2.error), "error")
                end
            else
                v35("st_failed", tostring(result2))
                fn77("t_script_dump", fn("st_failed", tostring(result2)), "error")
            end
        end,
    })

    fn74(v34, "Button", {
        Name = fn("dump_client"),
        Icon = "monitor",
        Callback = function()
            v35("dumping")
            local v36 = pcall
            local client = tbl13.client
            local clientRuntimeFileName3 = tbl63.ClientRuntimeFileName
            local flag6 = tbl66.ModuleScript == true
            local v37, v38 = v36(client, clientRuntimeFileName3, flag6, fn87)

            if v37 then
                if v38.ok then
                    v35("st_client", v38.total, v38.readable, v38.unavailable)
                    fn77("t_client_dump", fn("st_client", v38.total, v38.readable, v38.unavailable), "success")
                else
                    v35("st_failed", tostring(v38.error))
                    fn77("t_client_dump", tostring(v38.error), "error")
                end
            else
                v35("st_failed", tostring(v38))
                fn77("t_client_dump", fn("st_failed", tostring(v38)), "error")
            end
        end,
    })

    local v36 = v11:Section(fn("sec_extra"), "Right", fn71("layers"))

    fn74(v36, "Button", {
        Name = fn("dump_gui"),
        Icon = "layout-dashboard",
        Callback = function()
            fn77("tab_dumper", fn("dumping"), nil, "loader")

            local ok2, result2 = pcall(function()
                if type(writefile) ~= "function" then
                    error(fn("err_nowrite"))
                end

                local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
                local StarterGui = playerGui and #playerGui:GetChildren() > 0 and playerGui or game:GetService("StarterGui")

                if not tbl3.ensureFolder(tbl.Root) then
                    error(fn("err_folder", tbl.Root))
                end

                local str8 = tbl.Root .. "/" .. fn86("FileName", "DumpedMap") .. "_GUI_" .. game.PlaceId .. ".lua"

                local v37 = tbl13.instanceScript({StarterGui}, {
                    skipScripts = true,
                    rootExpr = function()
                        return "game:GetService(\"StarterGui\")"
                    end,
                })

                local ok2, result2 = pcall(writefile, str8, v37)

                if not ok2 then
                    error(tostring(result2))
                end

                return str8
            end)

            if ok2 then
                fn77("tab_dumper", fn("saved_to", tostring(result2)), "success")
            else
                fn77("tab_dumper", fn("dump_fail", tostring(result2)), "error")
            end
        end,
    })

    fn74(v36, "Button", {
        Name = fn("dump_nil"),
        Icon = "eye",
        Callback = function()
            if type(writefile) == "function" then
                if not tbl15.scanNil or not tbl15.scanNil() then
                    return
                end
                fn77("tab_dumper", fn("dumping"), nil, "loader")
                local v37 = table.clone(tbl15.nilList())

                local function fn88(arg)
                    local n7 = 3

                    pcall(function()
                        if arg:IsA("LuaSourceContainer") then
                            n7 = 1
                        elseif arg.ClassName:find("Remote") or arg.ClassName:find("Bindable") then
                            n7 = 2
                        end
                    end)

                    return n7
                end

                pcall(table.sort, v37, function(arg, arg2)
                    local flag6 = fn88(arg) < fn88(arg2)
                    return flag6
                end)

                local tbl67 = {
                    "NC HUB NIL INSTANCES",
                    "PlaceId: " .. game.PlaceId,
                    "Total: " .. #v37,
                    "",
                }

                local tbl68 = {}

                for i, v38 in ipairs(v37) do
                    pcall(function()
                        tbl67[#tbl67 + 1] = v38.ClassName .. " | " .. v38:GetFullName()

                        if v38:IsA("LocalScript") or v38:IsA("ModuleScript") then
                            tbl68[#tbl68 + 1] = v38
                        end
                    end)

                    if i % 500 == 0 then
                        task.wait()
                    end
                end

                local tbl69 = {
                    "-- NC HUB NIL SCRIPTS | PlaceId " .. game.PlaceId .. " | " .. #tbl68 .. " scripts",
                    "",
                }

                local n7 = 0

                for i, v38 in ipairs(tbl68) do
                    local ok2, result2, result3 = pcall(tbl13.readSource, v38)

                    if ok2 and result2 then
                        n7 = n7 + 1
                    end

                    local n8 = #tbl69 + 1
                    local className = v38.ClassName
                    local fullName = v38:GetFullName()
                    local v39 = tostring
                    local str8 = ok2 and result3 or "error"
                    tbl69[n8] = "-- " .. className .. " | " .. fullName .. " | " .. v39(str8)
                    local n9 = #tbl69 + 1
                    local str9 = ok2 and result2 or "-- SOURCE_UNAVAILABLE"
                    tbl69[n9] = str9
                    tbl69[#tbl69 + 1] = ""

                    if i % 5 == 0 then
                        task.wait()
                    end
                end

                tbl3.ensureFolder(tbl.Root)
                local str8 = tbl.Root .. "/Nil_Manifest_" .. game.PlaceId .. ".txt"
                local str9 = tbl.Root .. "/Nil_Code_" .. game.PlaceId .. ".lua"
                local v38 = tbl3.write(str8, table.concat(tbl67, "\n"))
                local v39 = tbl3.write(str9, table.concat(tbl69, "\n"))

                if v38 and v39 then
                    fn77("tab_dumper", fn("st_script", #tbl68, n7, #tbl68 - n7) .. "  ·  " .. str8, "success")
                else
                    fn77("tab_dumper", fn("err_files"), "error")
                end

                return
            end

            fn77("tab_dumper", fn("err_nowrite"), "error")
        end,
    })

    local v37 = v11:Section(fn("t_remote_dump"), "Left", fn71("radio-tower"))

    local v38 = fn81(fn74(v37, "Paragraph", {
        Title = fn("remote_dump_status"),
        Content = fn("ready"),
    }), "remote_dump_status")

    local tbl67 = {}
    local remoteEvent = tbl5.Dump_RemoteEvent ~= false
    tbl67.RemoteEvent = remoteEvent
    local remoteFunction = tbl5.Dump_RemoteFunction ~= false
    tbl67.RemoteFunction = remoteFunction

    for i, v39 in ipairs({"RemoteEvent", "RemoteFunction"}) do
        fn75("Dump_" .. v39, fn74(v37, "Switch", {
            Name = fn(v39),
            Default = tbl67[v39],
            Callback = function(arg)
                local flag6 = arg == true
                tbl67[v39] = flag6
                tbl5["Dump_" .. v39] = tbl67[v39]
                tbl6.queue()
            end,
        }), function(arg)
            local flag6 = arg ~= false
            tbl67[v39] = flag6
        end)
    end

    fn74(v37, "Button", {
        Name = fn("dump_remotes"),
        Icon = "radio-tower",
        Callback = function()
            local v39 = fn85()

            if #v39 == 0 then
                v38("st_failed", fn("no_root"))
                fn77("t_remote_dump", fn("no_root"), "error")
                return
            end

            v38("dumping")

            local ok2, result2 = pcall(tbl13.remotes, v39, {
                FileName = tbl63.RemoteDumpFileName,
                RemoteEvent = tbl67.RemoteEvent,
                RemoteFunction = tbl67.RemoteFunction,
            })

            if ok2 then
                if result2.ok then
                    v38("st_remotes", result2.remotes, tostring(result2.txt))
                    fn77("t_remote_dump", fn("found_remotes", result2.remotes), "success")
                else
                    v38("st_failed", tostring(result2.error))
                    fn77("t_remote_dump", tostring(result2.error), "error")
                end
            else
                v38("st_failed", tostring(result2))
                fn77("t_remote_dump", fn("st_failed", tostring(result2)), "error")
            end
        end,
    })

    local flag6 = false

    local function ncoreHubUnload()
        if flag6 then
            return
        end
        flag6 = true

        for i, v39 in ipairs(tbl4.cleanup) do
            pcall(v39)
        end

        for i, conn in ipairs(tbl4.conns) do
            pcall(function()
                conn:Disconnect()
            end)
        end

        pcall(function()
            v5:Destroy()
        end)

        if getgenv then
            getgenv().__NCORE_HUB_UNLOAD = nil
        end
    end

    if getgenv then
        getgenv().__NCORE_HUB_UNLOAD = ncoreHubUnload
    end

    pcall(function()
        v5:OnUnload(ncoreHubUnload)
    end)

    -- Lazy hook: fn9 installs game.__namecall only when Remote Spy is enabled (prevents FlowAuth VM freeze on startup)
    tbl12.Dirty = true

    pcall(function()
        v5:Select(v6)
    end)

    task.delay(0.3, tbl9.applyAll)

    task.delay(1.2, function()
        hubGate.busy = false
        fn77(nil, fn("loaded"), "success", "check")
    end)
end)

if not ok then
    hubGate.busy = false
    warn("[NC HUB] build error: " .. tostring(result))

    pcall(function()
        v2:CreateWindow({Title = "NC HUB", Short = "Ncore", Game = "Error", Logo = tbl3.ncLogo(), Accent = tbl2.accent}):Notify({
            Title = "NC HUB",
            Content = tostring(result),
            Type = "error",
            Duration = 15,
        })
    end)
end

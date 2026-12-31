local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local env = (type(getgenv) == "function" and getgenv()) or _G
if type(env.NeoCityCleanup) == "function" then
	pcall(env.NeoCityCleanup)
end

local function svc(service)
	if type(cloneref) == "function" then
		local ok, ref = pcall(cloneref, service)
		if ok and ref then return ref end
	end
	return service
end

Players = svc(Players)
RunService = svc(RunService)
UserInputService = svc(UserInputService)
TweenService = svc(TweenService)
Lighting = svc(Lighting)
CoreGui = svc(CoreGui)
HttpService = svc(HttpService)

local player = Players.LocalPlayer

local function getUiParent()
	if type(gethui) == "function" then
		local ok, h = pcall(gethui)
		if ok and typeof(h) == "Instance" then return h end
	end
	local okCg, cg = pcall(function()
		local test = Instance.new("Folder")
		test.Parent = CoreGui
		test:Destroy()
		return CoreGui
	end)
	if okCg and cg then return cg end
	return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
end

local ESP_PALETTES = {
	{ name = "Cyan", fill = Color3.fromHex("22D3EE"), outline = Color3.fromHex("A5B4FC") },
	{ name = "Indigo", fill = Color3.fromHex("A5B4FC"), outline = Color3.fromHex("22D3EE") },
	{ name = "Toxic", fill = Color3.fromRGB(40, 255, 120), outline = Color3.fromRGB(10, 120, 60) },
	{ name = "Solar", fill = Color3.fromRGB(255, 190, 40), outline = Color3.fromRGB(255, 70, 20) },
}

local SKY_PRESETS = { "Default", "CyberDusk", "NeonVoid", "Aurora" }

local Config = {
	Open = true,
	Minimized = false,
	ShowMobileAimBtn = true,
	PlayIntro = true,
	Aimbot = false,
	HardLock = true,
	AimPrediction = 0.12,
	TargetLock = false,
	BackMagnet = false,
	FollowDistance = 3.5,
	LockIgnoreFOV = false,
	SelectedTargetUserId = nil,
	ControllerRStickAim = true,
	RStickDeadzone = 0.22,
	TeamCheck = true,
	AimPart = "Head",
	ShowFOV = true,
	FOVSnapLine = true,
	ScaleFOVWithZoom = true,
	AimFOV = 180,
	MinFOV = 25,
	MaxFOV = 900,
	BaseFOV = 70,
	AimStrength = 100,
	AimSmoothing = 36,
	Triggerbot = false,
	TriggerCooldown = 0.16,
	Wallbang = false,
	ESP = false,
	SkeletonESP = false,
	SkeletonMaxDist = 350,
	ESPPaletteIndex = 1,
	FPSBoost = false,
	Fly = false,
	FlySpeed = 70,
	Noclip = false,
	ShiftLock = false,
	CityBackdrop = false,
	DiamondPulse = false,
	Whitelist = {},

	SpeedEnabled = false,
	WalkSpeed = 24,
	JumpEnabled = false,
	JumpPower = 65,
	InfiniteStamina = false,
	SkyPresetIndex = 1,
	NotificationsEnabled = true,
	HitboxExpander = false,
	HitboxSize = 8,
	KillFeedEnabled = true,
	SoundVisualiser = false,
	CrosshairLab = false,
	CrosshairGap = 6,
	CrosshairLength = 12,
	CrosshairThickness = 2,
	CrosshairRotation = 0,
	AutoSave = true,
	GuardianEnabled = true,
}

local connections = {}
local function track(conn)
	if conn then connections[#connections + 1] = conn end
	return conn
end

local function bindCanvasSize(scrollFrame, listLayout, padY)
	local extra = padY or 18
	local function apply()
		if not scrollFrame or not listLayout then return end
		scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, listLayout.AbsoluteContentSize.Y + extra))
	end
	track(listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(apply))
	task.defer(apply)
	return apply
end

local pushNotification, pushKillFeed, saveSettingsNow, scheduleAutoSave
local SAVE_FILE = "NeoCity_DiamondSuite_Config.json"

local function hasFsApi()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
end

local function serializeConfig()
	local wl = {}
	for k, v in pairs(Config.Whitelist) do
		if v then wl[tostring(k)] = true end
	end
	return HttpService:JSONEncode({
		ShowMobileAimBtn = Config.ShowMobileAimBtn,
		PlayIntro = Config.PlayIntro,
		Aimbot = Config.Aimbot,
		HardLock = Config.HardLock,
		AimPrediction = Config.AimPrediction,
		TargetLock = Config.TargetLock,
		FollowDistance = Config.FollowDistance,
		LockIgnoreFOV = Config.LockIgnoreFOV,
		ControllerRStickAim = Config.ControllerRStickAim,
		TeamCheck = Config.TeamCheck,
		AimPart = Config.AimPart,
		ShowFOV = Config.ShowFOV,
		FOVSnapLine = Config.FOVSnapLine,
		ScaleFOVWithZoom = Config.ScaleFOVWithZoom,
		AimFOV = Config.AimFOV,
		AimStrength = Config.AimStrength,
		AimSmoothing = Config.AimSmoothing,
		Triggerbot = Config.Triggerbot,
		Wallbang = Config.Wallbang,
		ESP = Config.ESP,
		SkeletonESP = Config.SkeletonESP,
		SkeletonMaxDist = Config.SkeletonMaxDist,
		ESPPaletteIndex = Config.ESPPaletteIndex,
		FPSBoost = Config.FPSBoost,
		Fly = Config.Fly,
		FlySpeed = Config.FlySpeed,
		Noclip = Config.Noclip,
		ShiftLock = Config.ShiftLock,
		CityBackdrop = Config.CityBackdrop,
		DiamondPulse = Config.DiamondPulse,
		SpeedEnabled = Config.SpeedEnabled,
		WalkSpeed = Config.WalkSpeed,
		JumpEnabled = Config.JumpEnabled,
		JumpPower = Config.JumpPower,
		InfiniteStamina = Config.InfiniteStamina,
		SkyPresetIndex = Config.SkyPresetIndex,
		NotificationsEnabled = Config.NotificationsEnabled,
		HitboxExpander = Config.HitboxExpander,
		HitboxSize = Config.HitboxSize,
		KillFeedEnabled = Config.KillFeedEnabled,
		SoundVisualiser = Config.SoundVisualiser,
		CrosshairLab = Config.CrosshairLab,
		CrosshairGap = Config.CrosshairGap,
		CrosshairLength = Config.CrosshairLength,
		CrosshairThickness = Config.CrosshairThickness,
		CrosshairRotation = Config.CrosshairRotation,
		AutoSave = Config.AutoSave,
		GuardianEnabled = Config.GuardianEnabled,
		Whitelist = wl,
	})
end

saveSettingsNow = function()
	local encoded = serializeConfig()
	if hasFsApi() then
		pcall(writefile, SAVE_FILE, encoded)
		return true
	end
	local ok = pcall(function()
		local parent = getUiParent()
		if not parent then return end
		local f = parent:FindFirstChild("NeoCity_ConfigStore")
		if not f then
			f = Instance.new("Folder")
			f.Name = "NeoCity_ConfigStore"
			f.Parent = parent
		end
		f:SetAttribute("Json", encoded)
	end)
	return ok
end

local saveQueued = false
scheduleAutoSave = function()
	if not Config.AutoSave or saveQueued then return end
	saveQueued = true
	task.delay(0.5, function()
		saveQueued = false
		if Config.AutoSave then pcall(saveSettingsNow) end
	end)
end

local function loadSavedSettings()
	local raw = nil
	if hasFsApi() then
		local ok, exists = pcall(isfile, SAVE_FILE)
		if ok and exists then
			local rOk, content = pcall(readfile, SAVE_FILE)
			if rOk and type(content) == "string" then raw = content end
		end
	else
		local parent = getUiParent()
		local folder = parent and parent:FindFirstChild("NeoCity_ConfigStore")
		if folder then raw = folder:GetAttribute("Json") end
	end
	if not raw then return end
	local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(data) ~= "table" then return end
	for k, v in pairs(data) do
		if k == "Whitelist" and type(v) == "table" then
			table.clear(Config.Whitelist)
			for uidStr, enabled in pairs(v) do
				local uid = tonumber(uidStr)
				if uid and enabled then Config.Whitelist[uid] = true end
			end
		elseif Config[k] ~= nil and type(v) == type(Config[k]) then
			Config[k] = v
		end
	end
end
pcall(loadSavedSettings)

-- Helpers
local function isWhitelisted(plr)
	return plr == player or Config.Whitelist[plr.UserId] == true
end

local function isTeammate(plr)
	if not Config.TeamCheck then return false end
	if player.Team and plr.Team and player.Team == plr.Team then return true end
	return false
end

local function getSelectedPlayer()
	local targetId = Config.SelectedTargetUserId
	if not targetId then return nil end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player and plr.UserId == targetId then return plr end
	end
	return nil
end

-- Fly controller (Joystick-friendly)
local flyBv = nil
local function stopFly()
	if flyBv then
		pcall(function() flyBv:Destroy() end)
		flyBv = nil
	end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function() hum.PlatformStand = false end)
	end
end

local function updateFly(dt)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	if not Config.Fly or not root or not hum or not cam then
		stopFly()
		return
	end

	pcall(function() hum.PlatformStand = true end)

	if not flyBv or not flyBv.Parent then
		flyBv = Instance.new("BodyVelocity")
		flyBv.Name = "NeoCity_FlyVelocity"
		flyBv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		flyBv.P = 1250
		flyBv.Parent = root
	end

	local moveDir = hum.MoveDirection
	local desiredVel = Vector3.zero
	if moveDir.Magnitude > 0.05 then
		local camLook = cam.CFrame.LookVector
		local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
		flatLook = flatLook.Magnitude > 0.001 and flatLook.Unit or Vector3.new(0, 0, -1)
		local flatRight = Vector3.new(-flatLook.Z, 0, flatLook.X)
		local forwardAmt = moveDir:Dot(flatLook)
		local rightAmt = moveDir:Dot(flatRight)
		local dir3D = (cam.CFrame.LookVector * forwardAmt) + (flatRight * rightAmt)
		if dir3D.Magnitude > 0.001 then
			desiredVel = dir3D.Unit * math.clamp(moveDir.Magnitude, 0, 1) * Config.FlySpeed
		end
	end

	local alpha = math.clamp((dt or 0.016) * 14, 0, 1)
	flyBv.Velocity = flyBv.Velocity:Lerp(desiredVel, alpha)
end

-- Sky & Backdrop
local backdropFolder = Instance.new("Folder")
backdropFolder.Name = "NeoCityBackdrop_Client"
local trafficCars = {}

local function clearCyberCity()
	table.clear(trafficCars)
	if backdropFolder then
		backdropFolder:ClearAllChildren()
		backdropFolder.Parent = nil
	end
end

local function buildCyberCity()
	clearCyberCity()
	backdropFolder.Parent = workspace
	local origin = (player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character.HumanoidRootPart.Position) or Vector3.zero
	local base = Vector3.new(origin.X, origin.Y - 12, origin.Z)
	local colors = { Color3.fromHex("22D3EE"), Color3.fromHex("A5B4FC"), Color3.fromHex("E8ECF4") }
	for i = 1, 16 do
		local angle = (i / 16) * math.pi * 2
		local dist = 95 + (i % 3) * 30
		local h = 55 + (i * 19) % 100
		local tower = Instance.new("Part")
		tower.Anchored, tower.CanCollide = true, false
		tower.Material, tower.Color = Enum.Material.SmoothPlastic, Color3.fromHex("10131C")
		tower.Size = Vector3.new(20, h, 20)
		tower.CFrame = CFrame.new(base + Vector3.new(math.cos(angle) * dist, h * 0.5, math.sin(angle) * dist))
		tower.Parent = backdropFolder
		local strip = Instance.new("Part")
		strip.Anchored, strip.CanCollide = true, false
		strip.Material, strip.Color = Enum.Material.Neon, colors[(i % #colors) + 1]
		strip.Size = Vector3.new(20.4, 2, 1.2)
		strip.CFrame = tower.CFrame * CFrame.new(0, h * 0.32, 10.2)
		strip.Parent = backdropFolder
	end
end

local originalSkies, customSky = {}, nil
local savedLighting = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, ColorShift_Top = Lighting.ColorShift_Top }

local function applySkyPreset(index)
	Config.SkyPresetIndex = ((index - 1) % #SKY_PRESETS) + 1
	local preset = SKY_PRESETS[Config.SkyPresetIndex]
	if preset == "Default" then
		if customSky then pcall(function() customSky:Destroy() end) customSky = nil end
		for sky, parent in pairs(originalSkies) do if sky and parent then pcall(function() sky.Parent = parent end) end end
		table.clear(originalSkies)
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = savedLighting.Ambient, savedLighting.OutdoorAmbient, savedLighting.ColorShift_Top
		return
	end
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Sky") and child ~= customSky then
			originalSkies[child] = child.Parent
			child.Parent = nil
		end
	end
	if not customSky or not customSky.Parent then
		customSky = Instance.new("Sky")
		customSky.Name = "NeoCity_CustomSky"
		customSky.Parent = Lighting
	end
	if preset == "CyberDusk" then
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = Color3.fromRGB(70, 35, 95), Color3.fromRGB(255, 70, 160), Color3.fromHex("22D3EE")
	elseif preset == "NeonVoid" then
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = Color3.fromRGB(20, 10, 45), Color3.fromRGB(120, 40, 220), Color3.fromHex("A5B4FC")
	elseif preset == "Aurora" then
		Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.ColorShift_Top = Color3.fromRGB(20, 75, 70), Color3.fromRGB(40, 230, 175), Color3.fromRGB(80, 255, 200)
	end
end

-- Movement & Character snapshots
local savedMagnetCollide = {}
local function restoreMagnetCollide()
	for part, was in pairs(savedMagnetCollide) do if part and part.Parent then pcall(function() part.CanCollide = was end) end end
	table.clear(savedMagnetCollide)
end
local function applyMagnetCharacterCollide(char)
	if not char then return end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") then
			if savedMagnetCollide[d] == nil then savedMagnetCollide[d] = d.CanCollide end
			d.CanCollide = false
		end
	end
end

local function restoreShiftLock()
	pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default end)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.AutoRotate = true; hum.CameraOffset = Vector3.zero end
end
local function setShiftLock(enabled)
	Config.ShiftLock = enabled
	if not enabled then restoreShiftLock() end
	scheduleAutoSave()
end

local savedHumanoidStats = {}
local function restoreHumanoidStats()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if savedHumanoidStats.WalkSpeed then hum.WalkSpeed = savedHumanoidStats.WalkSpeed end
	if savedHumanoidStats.UseJumpPower ~= nil then hum.UseJumpPower = savedHumanoidStats.UseJumpPower end
	if savedHumanoidStats.JumpPower then hum.JumpPower = savedHumanoidStats.JumpPower end
end
local function applyMovementStats()
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if savedHumanoidStats.WalkSpeed == nil then savedHumanoidStats.WalkSpeed = hum.WalkSpeed end
	if savedHumanoidStats.UseJumpPower == nil then savedHumanoidStats.UseJumpPower = hum.UseJumpPower end
	if savedHumanoidStats.JumpPower == nil then savedHumanoidStats.JumpPower = hum.JumpPower end
	if Config.SpeedEnabled then hum.WalkSpeed = Config.WalkSpeed end
	if Config.JumpEnabled then hum.UseJumpPower = true; hum.JumpPower = Config.JumpPower end
end

local function applyInfiniteStamina()
	if not Config.InfiniteStamina then return end
	for _, root in ipairs({ player, player.Character }) do
		if not root then continue end
		for _, desc in ipairs(root:GetDescendants()) do
			local lower = desc.Name:lower()
			if (lower:find("stamina", 1, true) or lower:find("energy", 1, true)) and (desc:IsA("NumberValue") or desc:IsA("IntValue")) then
				pcall(function() desc.Value = desc:GetAttribute("Max") or desc:GetAttribute("MaxValue") or 100 end)
			end
		end
	end
end

local savedHitboxes = {}
local function restoreHitboxes()
	for root, d in pairs(savedHitboxes) do
		if root and root.Parent then pcall(function() root.Size, root.Transparency, root.CanCollide = d.Size, d.Transparency, d.CanCollide end) end
	end
	table.clear(savedHitboxes)
end
local function syncHitboxes()
	if not Config.HitboxExpander then restoreHitboxes(); return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if isWhitelisted(plr) or isTeammate(plr) then continue end
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if root and hum and hum.Health > 0 then
			if not savedHitboxes[root] then savedHitboxes[root] = { Size = root.Size, Transparency = root.Transparency, CanCollide = root.CanCollide } end
			root.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
			root.Transparency = 0.75
			root.CanCollide = false
		end
	end
end

-- ESP + Skeleton ESP (Deduplicated, Distance-Capped, Clean Pool)
local highlights = {}
local function destroyHighlight(plr)
	local hl = highlights[plr]
	if hl then pcall(function() hl:Destroy() end); highlights[plr] = nil end
end
local function syncESP()
	for plr, hl in pairs(highlights) do
		if not plr or not plr.Parent or not hl.Parent then destroyHighlight(plr) end
	end
	local palette = ESP_PALETTES[Config.ESPPaletteIndex] or ESP_PALETTES[1]
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player then continue end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if Config.ESP and char and hum and hum.Health > 0 and not isWhitelisted(plr) and not isTeammate(plr) then
			local hl = highlights[plr] or Instance.new("Highlight")
			hl.FillTransparency, hl.OutlineTransparency = 0.72, 0.15
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillColor, hl.OutlineColor = palette.fill, palette.outline
			hl.Adornee = char
			pcall(function() hl.Parent = getUiParent() end)
			highlights[plr] = hl
		else
			destroyHighlight(plr)
		end
	end
end

local skelGui = Instance.new("ScreenGui")
skelGui.Name = "NeoCity_SkeletonESP"
skelGui.IgnoreGuiInset = true
skelGui.ResetOnSpawn = false
skelGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
skelGui.Parent = getUiParent()

local skelPool = {}
local skelPoolCount = 0
local MAX_SKEL_SEGMENTS = 320

local function getSkelSegment(idx)
	local seg = skelPool[idx]
	if not seg then
		seg = Instance.new("Frame")
		seg.AnchorPoint = Vector2.new(0, 0.5)
		seg.BorderSizePixel = 0
		seg.Parent = skelGui
		skelPool[idx] = seg
	end
	return seg
end

local function hideAllSkeletons()
	for i = 1, #skelPool do
		local seg = skelPool[i]
		if seg then seg.Visible = false end
	end
	skelPoolCount = 0
end

local R15_BONES = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" }, { "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" }, { "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" }, { "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" }, { "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}

local R6_BONES = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" }, { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}

local function drawBone2D(cam, pA, pB, color, thickness)
	if skelPoolCount >= MAX_SKEL_SEGMENTS then return false end
	local vp = cam.ViewportSize
	local spA, visA = cam:WorldToViewportPoint(pA)
	local spB, visB = cam:WorldToViewportPoint(pB)
	if spA.Z <= 0 or spB.Z <= 0 then return false end
	if not visA and not visB then return false end
	if (spA.X < -60 and spB.X < -60) or (spA.X > vp.X + 60 and spB.X > vp.X + 60) then return false end
	if (spA.Y < -60 and spB.Y < -60) or (spA.Y > vp.Y + 60 and spB.Y > vp.Y + 60) then return false end

	local a = Vector2.new(spA.X, spA.Y)
	local b = Vector2.new(spB.X, spB.Y)
	local delta = b - a
	local len = delta.Magnitude
	if len < 2 or len > 900 then return false end

	skelPoolCount += 1
	local seg = getSkelSegment(skelPoolCount)
	seg.Visible = true
	seg.BackgroundColor3 = color
	seg.BackgroundTransparency = 0.28
	seg.Position = UDim2.fromOffset(a.X, a.Y)
	seg.Size = UDim2.fromOffset(len, thickness)
	seg.Rotation = math.deg(math.atan2(delta.Y, delta.X))
	return true
end

local function renderSkeletonESP(cam, accentColor, lockedUserId)
	if not Config.SkeletonESP or not Config.Open or not cam then
		hideAllSkeletons()
		return
	end

	local seenUsers = {}
	local palette = ESP_PALETTES[Config.ESPPaletteIndex] or ESP_PALETTES[1]
	local camPos = cam.CFrame.Position
	skelPoolCount = 0

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player or seenUsers[plr.UserId] then continue end
		seenUsers[plr.UserId] = true
		if isWhitelisted(plr) or isTeammate(plr) then continue end

		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not char or not hum or hum.Health <= 0 or not root then continue end

		local dist = (root.Position - camPos).Magnitude
		if dist > Config.SkeletonMaxDist then continue end

		local color = (lockedUserId and plr.UserId == lockedUserId) and accentColor or palette.outline
		local bones = char:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
		local thickness = dist < 60 and 1.6 or 1.1

		for _, pair in ipairs(bones) do
			local partA = char:FindFirstChild(pair[1])
			local partB = char:FindFirstChild(pair[2])
			if partA and partB and partA:IsA("BasePart") and partB:IsA("BasePart") then
				if not drawBone2D(cam, partA.Position, partB.Position, color, thickness) and skelPoolCount >= MAX_SKEL_SEGMENTS then
					break
				end
			end
		end
		if skelPoolCount >= MAX_SKEL_SEGMENTS then break end
	end

	for i = skelPoolCount + 1, #skelPool do
		skelPool[i].Visible = false
	end
end

local function hookPlayerTelemetry(plr)
	if plr == player then return end
	local function bindChar(char)
		task.defer(syncESP)
		local hum = char:WaitForChild("Humanoid", 10)
		if not hum then return end
		track(hum.HealthChanged:Connect(function(hp)
			if hp <= 0 and Config.KillFeedEnabled and pushKillFeed then
				pushKillFeed("Player", plr.Name)
			end
		end))
	end
	if plr.Character then task.spawn(bindChar, plr.Character) end
	track(plr.CharacterAdded:Connect(bindChar))
end
for _, plr in ipairs(Players:GetPlayers()) do hookPlayerTelemetry(plr) end
track(Players.PlayerAdded:Connect(hookPlayerTelemetry))
track(Players.PlayerRemoving:Connect(destroyHighlight))

-- Weapons / Utilities (Client-side best-effort)
local spawnedButtonsFolder = Instance.new("Folder")
spawnedButtonsFolder.Name = "Diamond_RGBButtons"

-- Full FPS Booster
local savedShadows = nil
local fpsSnapshot = { parts = {}, decals = {}, effects = {}, postEffects = {}, terrain = nil }
local fpsWatcher, fpsQueue, fpsDraining = nil, {}, false

local function isVisualEmitter(obj)
	return obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")
end

local function optimizeInstance(obj)
	if not obj or not obj.Parent then return end
	if backdropFolder and obj:IsDescendantOf(backdropFolder) then return end
	if spawnedButtonsFolder and obj:IsDescendantOf(spawnedButtonsFolder) then return end
	if obj:IsA("BasePart") then
		if fpsSnapshot.parts[obj] == nil then
			fpsSnapshot.parts[obj] = { Material = obj.Material, Reflectance = obj.Reflectance, CastShadow = obj.CastShadow }
		end
		obj.Material, obj.Reflectance, obj.CastShadow = Enum.Material.SmoothPlastic, 0, false
	elseif obj:IsA("Decal") or obj:IsA("Texture") then
		if fpsSnapshot.decals[obj] == nil then fpsSnapshot.decals[obj] = obj.Transparency end
		obj.Transparency = 1
	elseif isVisualEmitter(obj) then
		if fpsSnapshot.effects[obj] == nil then fpsSnapshot.effects[obj] = obj.Enabled end
		obj.Enabled = false
	elseif obj:IsA("PostEffect") and obj:IsDescendantOf(Lighting) then
		if fpsSnapshot.postEffects[obj] == nil then fpsSnapshot.postEffects[obj] = obj.Enabled end
		obj.Enabled = false
	end
end

local function drainFpsQueue()
	if fpsDraining then return end
	fpsDraining = true
	task.spawn(function()
		while Config.FPSBoost and #fpsQueue > 0 do
			local batch = math.min(#fpsQueue, 150)
			for _ = 1, batch do
				local obj = table.remove(fpsQueue, 1)
				pcall(optimizeInstance, obj)
			end
			task.wait()
		end
		fpsDraining = false
	end)
end

local function restoreFPSBoost()
	table.clear(fpsQueue)
	if fpsWatcher then pcall(function() fpsWatcher:Disconnect() end) fpsWatcher = nil end
	if savedShadows ~= nil then Lighting.GlobalShadows = savedShadows; savedShadows = nil end
	for obj, state in pairs(fpsSnapshot.parts) do
		if obj and obj.Parent then pcall(function() obj.Material, obj.Reflectance, obj.CastShadow = state.Material, state.Reflectance, state.CastShadow end) end
	end
	table.clear(fpsSnapshot.parts)
	for obj, tr in pairs(fpsSnapshot.decals) do if obj and obj.Parent then pcall(function() obj.Transparency = tr end) end end
	table.clear(fpsSnapshot.decals)
	for obj, wasEnabled in pairs(fpsSnapshot.effects) do if obj and obj.Parent then pcall(function() obj.Enabled = wasEnabled end) end end
	table.clear(fpsSnapshot.effects)
	for obj, wasEnabled in pairs(fpsSnapshot.postEffects) do if obj and obj.Parent then pcall(function() obj.Enabled = wasEnabled end) end end
	table.clear(fpsSnapshot.postEffects)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain and fpsSnapshot.terrain then
		local t = fpsSnapshot.terrain
		pcall(function()
			terrain.Decoration, terrain.WaterWaveSize, terrain.WaterWaveSpeed, terrain.WaterReflectance, terrain.WaterTransparency =
				t.Decoration, t.WaterWaveSize, t.WaterWaveSpeed, t.WaterReflectance, t.WaterTransparency
		end)
		fpsSnapshot.terrain = nil
	end
end

local function applyFPSBoost(enabled)
	if enabled then
		if savedShadows == nil then savedShadows = Lighting.GlobalShadows end
		Lighting.GlobalShadows = false
		pcall(function() if type(settings) == "function" then settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end end)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain and not fpsSnapshot.terrain then
			fpsSnapshot.terrain = {
				Decoration = terrain.Decoration, WaterWaveSize = terrain.WaterWaveSize, WaterWaveSpeed = terrain.WaterWaveSpeed,
				WaterReflectance = terrain.WaterReflectance, WaterTransparency = terrain.WaterTransparency,
			}
			pcall(function()
				terrain.Decoration, terrain.WaterWaveSize, terrain.WaterWaveSpeed, terrain.WaterReflectance, terrain.WaterTransparency =
					false, 0, 0, 0, 1
			end)
		end
		for _, obj in ipairs(Lighting:GetChildren()) do if obj:IsA("PostEffect") then pcall(optimizeInstance, obj) end end
		local descendants = workspace:GetDescendants()
		for i = 1, #descendants do
			if i <= 1500 then pcall(optimizeInstance, descendants[i]) else fpsQueue[#fpsQueue + 1] = descendants[i] end
		end
		drainFpsQueue()
		if not fpsWatcher then
			fpsWatcher = track(workspace.DescendantAdded:Connect(function(obj)
				if not Config.FPSBoost then return end
				fpsQueue[#fpsQueue + 1] = obj
				drainFpsQueue()
			end))
		end
	else
		restoreFPSBoost()
	end
end

local function spawnRgbButton()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	spawnedButtonsFolder.Parent = workspace
	local btn = Instance.new("Part")
	btn.Name, btn.Size, btn.Material, btn.Anchored, btn.CanCollide = "RGB_Button", Vector3.new(4.2, 0.9, 4.2), Enum.Material.Neon, true, true
	btn.CFrame = root.CFrame * CFrame.new(0, -2.4, -7)
	btn.Parent = spawnedButtonsFolder
	local cd = Instance.new("ClickDetector"); cd.MaxActivationDistance = 24; cd.Parent = btn
	track(cd.MouseClick:Connect(function()
		if pushNotification then pushNotification("RGB Button", "Pressed!", Color3.fromHex("22D3EE")) end
	end))
	task.spawn(function()
		local t = 0
		while btn and btn.Parent do
			t += RunService.Heartbeat:Wait()
			btn.Color = Color3.fromHSV((t * 0.35) % 1, 0.9, 1)
		end
	end)
end

local function bestEffortGunDupe()
	local char, bp = player.Character, player:FindFirstChildOfClass("Backpack")
	if not char or not bp then return 0 end
	local count = 0
	for _, container in ipairs({ char, bp }) do
		for _, item in ipairs(container:GetChildren()) do
			if item:IsA("Tool") then
				local ok, clone = pcall(function() return item:Clone() end)
				if ok and clone then clone.Parent = bp; count += 1 end
			end
		end
	end
	return count
end

local function giveAllGunsSlrOnly()
	local bp = player:FindFirstChildOfClass("Backpack")
	if not bp then return 0 end
	local added = 0
	for _, src in ipairs({ game:GetService("ReplicatedStorage"), workspace }) do
		for _, obj in ipairs(src:GetDescendants()) do
			if obj:IsA("Tool") and obj.Name:upper():find("SLR", 1, true) then
				local ok, clone = pcall(function() return obj:Clone() end)
				if ok and clone then clone.Parent = bp; added += 1 end
			end
		end
	end
	return added
end

local function shouldAimbotEngage()
	return Config.Aimbot == true
end

local function getEffectiveFOVRadius(cam)
	local radius = math.clamp(Config.AimFOV, Config.MinFOV, Config.MaxFOV)
	if Config.ScaleFOVWithZoom and cam and cam.FieldOfView > 0 then
		radius = math.clamp(radius * math.clamp(Config.BaseFOV / cam.FieldOfView, 0.5, 3.5), Config.MinFOV, Config.MaxFOV * 1.5)
	end
	return radius
end

-- FOV Circle + Snap Line
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "NeoCity_FOVCircle"
fovGui.IgnoreGuiInset = true
fovGui.ResetOnSpawn = false
fovGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
fovGui.Parent = getUiParent()

local fovFrame = Instance.new("Frame")
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.Parent = fovGui
Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovFrame)
fovStroke.Thickness = 1.4
fovStroke.Transparency = 0.25
fovStroke.Color = Color3.fromHex("22D3EE")

local snapLine = Instance.new("Frame")
snapLine.AnchorPoint = Vector2.new(0, 0.5)
snapLine.BorderSizePixel = 0
snapLine.BackgroundColor3 = Color3.fromHex("22D3EE")
snapLine.BackgroundTransparency = 0.2
snapLine.Visible = false
snapLine.Parent = fovGui

-- =========================================================
-- DARK LUXURY PALETTE (#08090D / #10131C / #171D2B / #22D3EE)
-- =========================================================
local L = {
	Bg = Color3.fromHex("08090D"),
	Panel = Color3.fromHex("10131C"),
	Card = Color3.fromHex("171D2B"),
	CardHover = Color3.fromHex("1E2638"),
	Border = Color3.fromHex("252D3F"),
	Accent = Color3.fromHex("22D3EE"),
	AccentTint = Color3.fromHex("112630"),
	Secondary = Color3.fromHex("A5B4FC"),
	Text = Color3.fromHex("E8ECF4"),
	Muted = Color3.fromHex("8993A5"),
	TrackOff = Color3.fromHex("242C3D"),
	DangerBg = Color3.fromHex("241219"),
	DangerText = Color3.fromHex("F87171"),
	DangerBorder = Color3.fromHex("4D212E"),
	GoodBg = Color3.fromHex("102421"),
	GoodText = Color3.fromHex("34D399"),
}

local function pickFont(family, weight, fallback)
	local ok, f = pcall(function() return Font.fromName(family, weight) end)
	if ok and f then return f end
	return fallback
end

local FONT_BRAND = pickFont("Inter", Enum.FontWeight.SemiBold, Enum.Font.GothamBold)
local FONT_NAV = pickFont("Inter", Enum.FontWeight.Medium, Enum.Font.GothamMedium)
local FONT_SECTION = pickFont("Inter", Enum.FontWeight.SemiBold, Enum.Font.GothamBold)
local FONT_BODY = pickFont("Inter", Enum.FontWeight.Regular, Enum.Font.Gotham)
local FONT_MONO = pickFont("JetBrainsMono", Enum.FontWeight.Medium, Enum.Font.Code)

local HEADER_HEIGHT = 46
local gui = Instance.new("ScreenGui")
gui.Name = "NeoCity_ExecutorPanel"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = getUiParent()

local function addDropShadow(parent, transparency)
	local shadow = Instance.new("ImageLabel")
	shadow.Name = "Shadow"
	shadow.AnchorPoint = Vector2.new(0.5, 0.5)
	shadow.Position = UDim2.fromScale(0.5, 0.52)
	shadow.Size = UDim2.new(1, 20, 1, 20)
	shadow.BackgroundTransparency = 1
	shadow.Image = "rbxassetid://6014261993"
	shadow.ImageColor3 = Color3.fromHex("000000")
	shadow.ImageTransparency = transparency or 0.55
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(49, 49, 450, 450)
	shadow.ZIndex = math.max(1, (parent.ZIndex or 2) - 1)
	shadow.Parent = parent
	return shadow
end

-- Side Aimbot Quick-Toggle Pill (Draggable)
local mobileAimBtn = Instance.new("TextButton")
mobileAimBtn.Name = "SideAimToggle"
mobileAimBtn.Size = UDim2.fromOffset(78, 34)
mobileAimBtn.Position = UDim2.new(1, -90, 0.5, -17)
mobileAimBtn.BackgroundColor3 = L.Panel
mobileAimBtn.TextColor3 = L.Muted
mobileAimBtn.FontFace = FONT_MONO
mobileAimBtn.TextSize = 10
mobileAimBtn.Text = "AIM OFF"
mobileAimBtn.Active = true
mobileAimBtn.Visible = Config.ShowMobileAimBtn
mobileAimBtn.ZIndex = 30
mobileAimBtn.Parent = gui
Instance.new("UICorner", mobileAimBtn).CornerRadius = UDim.new(0, 10)
local mobStroke = Instance.new("UIStroke", mobileAimBtn)
mobStroke.Color = L.Border
mobStroke.Transparency = 0.25
mobStroke.Thickness = 1
addDropShadow(mobileAimBtn, 0.65)

local toggleSyncCallbacks = {}
local function syncAimVisuals()
	local on = Config.Aimbot == true
	mobileAimBtn.Visible = Config.ShowMobileAimBtn
	mobileAimBtn.Text = on and "AIM ON" or "AIM OFF"
	mobileAimBtn.TextColor3 = on and L.Accent or L.Muted
	mobileAimBtn.BackgroundColor3 = on and L.AccentTint or L.Panel
	mobStroke.Color = on and L.Accent or L.Border
	mobStroke.Transparency = on and 0.15 or 0.35
end

local function setAimbotState(enabled)
	Config.Aimbot = enabled and true or false
	syncAimVisuals()
	for _, fn in ipairs(toggleSyncCallbacks) do pcall(fn) end
	scheduleAutoSave()
end

do
	local dragging, moved, dragStart, startPos = false, false, nil, nil
	track(mobileAimBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
			dragging, moved, dragStart, startPos = true, false, input.Position, mobileAimBtn.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch) then
			local d = input.Position - dragStart
			if d.Magnitude > 8 then moved = true end
			mobileAimBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
			if dragging and not moved then setAimbotState(not Config.Aimbot) end
			dragging = false
		end
	end))
end

local frame = Instance.new("Frame")
frame.BackgroundColor3 = L.Bg
frame.ClipsDescendants = false
frame.Active = true
frame.Visible = not Config.PlayIntro
frame.ZIndex = 4
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
addDropShadow(frame, 0.45)

local frameClip = Instance.new("Frame")
frameClip.Size = UDim2.fromScale(1, 1)
frameClip.BackgroundTransparency = 1
frameClip.ClipsDescendants = true
frameClip.ZIndex = 4
frameClip.Parent = frame
Instance.new("UICorner", frameClip).CornerRadius = UDim.new(0, 10)

local bgGrad = Instance.new("UIGradient", frameClip)
bgGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("0D1018")),
	ColorSequenceKeypoint.new(0.6, L.Bg),
	ColorSequenceKeypoint.new(1, Color3.fromHex("0A0C12")),
})
bgGrad.Rotation = 160

local stroke = Instance.new("UIStroke", frame)
stroke.Color = L.Border
stroke.Transparency = 0.35
stroke.Thickness = 1

local headerBar = Instance.new("Frame")
headerBar.Size = UDim2.new(1, 0, 0, HEADER_HEIGHT)
headerBar.BackgroundColor3 = L.Panel
headerBar.BorderSizePixel = 0
headerBar.Active = true
headerBar.ZIndex = 6
headerBar.Parent = frameClip

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, 0, 0, 1)
headerLine.Position = UDim2.new(0, 0, 1, -1)
headerLine.BorderSizePixel = 0
headerLine.BackgroundColor3 = L.Border
headerLine.BackgroundTransparency = 0.35
headerLine.ZIndex = 7
headerBar.Parent = frameClip

local gemFrame = Instance.new("Frame")
gemFrame.Size = UDim2.fromOffset(10, 10)
gemFrame.Position = UDim2.fromOffset(18, 23)
gemFrame.AnchorPoint = Vector2.new(0.5, 0.5)
gemFrame.Rotation = 45
gemFrame.BackgroundColor3 = L.Accent
gemFrame.BorderSizePixel = 0
gemFrame.ZIndex = 7
gemFrame.Parent = headerBar
Instance.new("UICorner", gemFrame).CornerRadius = UDim.new(0, 2)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -140, 1, 0)
titleLbl.Position = UDim2.fromOffset(33, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.FontFace = FONT_BRAND
titleLbl.TextSize = 14
titleLbl.TextColor3 = L.Text
titleLbl.Text = "DIAMOND"
titleLbl.ZIndex = 7
titleLbl.Parent = headerBar

local function makeHeaderBtn(text, width, offsetX, bg, fg, borderColor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(width, 26)
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, offsetX, 0.5, 0)
	b.BackgroundColor3 = bg
	b.TextColor3 = fg
	b.FontFace = FONT_NAV
	b.TextSize = 10
	b.Text = text
	b.ZIndex = 8
	b.Parent = headerBar
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	local st = Instance.new("UIStroke", b)
	st.Color = borderColor or L.Border
	st.Transparency = 0.35
	st.Thickness = 1
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { BackgroundColor3 = L.CardHover }):Play()
		TweenService:Create(st, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Color = borderColor or L.Accent, Transparency = 0.15 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { BackgroundColor3 = bg }):Play()
		TweenService:Create(st, TweenInfo.new(0.16, Enum.EasingStyle.Quad), { Color = borderColor or L.Border, Transparency = 0.35 }):Play()
	end)
	return b
end

local minBtn = makeHeaderBtn("—", 28, -76, L.Card, L.Text, L.Border)
local unloadBtn = makeHeaderBtn("Unload", 58, -10, L.DangerBg, L.DangerText, L.DangerBorder)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT)
body.Position = UDim2.fromOffset(0, HEADER_HEIGHT)
body.BackgroundTransparency = 1
body.ZIndex = 5
body.Parent = frameClip

local navShell = Instance.new("ScrollingFrame")
navShell.Size = UDim2.new(1, -16, 0, 36)
navShell.Position = UDim2.fromOffset(8, 8)
navShell.BackgroundColor3 = L.Panel
navShell.ScrollBarThickness = 2
navShell.ScrollBarImageColor3 = L.Accent
navShell.ScrollingDirection = Enum.ScrollingDirection.X
navShell.AutomaticCanvasSize = Enum.AutomaticSize.X
navShell.CanvasSize = UDim2.new(0, 0, 0, 0)
navShell.ZIndex = 6
navShell.Parent = body
Instance.new("UICorner", navShell).CornerRadius = UDim.new(0, 10)
local navStroke = Instance.new("UIStroke", navShell); navStroke.Color = L.Border; navStroke.Transparency = 0.45; navStroke.Thickness = 1
local navPad = Instance.new("UIPadding", navShell)
navPad.PaddingLeft, navPad.PaddingRight, navPad.PaddingTop, navPad.PaddingBottom = UDim.new(0, 4), UDim.new(0, 4), UDim.new(0, 3), UDim.new(0, 3)
local navLayout = Instance.new("UIListLayout", navShell)
navLayout.FillDirection = Enum.FillDirection.Horizontal
navLayout.Padding = UDim.new(0, 4)

local statusStrip = Instance.new("Frame")
statusStrip.Size = UDim2.new(1, -16, 0, 22)
statusStrip.Position = UDim2.fromOffset(8, 49)
statusStrip.BackgroundColor3 = L.Panel
statusStrip.ZIndex = 6
statusStrip.Parent = body
Instance.new("UICorner", statusStrip).CornerRadius = UDim.new(0, 8)
local statusStroke = Instance.new("UIStroke", statusStrip); statusStroke.Color = L.Border; statusStroke.Transparency = 0.55; statusStroke.Thickness = 1
local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -12, 1, 0)
statusLbl.Position = UDim2.fromOffset(6, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.FontFace = FONT_MONO
statusLbl.TextSize = 9
statusLbl.TextColor3 = L.Muted
statusLbl.Text = "AIM OFF  •  FOV 180  •  PRED 0.12  •  FPS --"
statusLbl.ZIndex = 7
statusLbl.Parent = statusStrip

local pageHolder = Instance.new("Frame")
pageHolder.Size = UDim2.new(1, -16, 1, -78)
pageHolder.Position = UDim2.fromOffset(8, 75)
pageHolder.BackgroundTransparency = 1
pageHolder.ZIndex = 6
pageHolder.Parent = body

local TAB_ICONS = {
	Combat = "◈",
	Movement = "⇢",
	Visuals = "◐",
	Players = "◉",
	Weapons = "❖",
	Misc = "✦",
	System = "⚙",
}

local pages, tabButtons, tabBars = {}, {}, {}
local function createTab(name)
	local tb = Instance.new("TextButton")
	tb.Size = UDim2.new(0, 82, 1, 0)
	tb.BackgroundColor3 = L.AccentTint
	tb.BackgroundTransparency = 1
	tb.TextColor3 = L.Muted
	tb.FontFace = FONT_NAV
	tb.TextSize = 10
	tb.Text = (TAB_ICONS[name] or "◇") .. " " .. name
	tb.ZIndex = 7
	tb.Parent = navShell
	Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 8)
	tabButtons[name] = tb

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0.6, 0, 0, 2)
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -1)
	bar.BackgroundColor3 = L.Accent
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	bar.ZIndex = 8
	bar.Parent = tb
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	tabBars[name] = bar

	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, 0, 1, 0)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 2
	sf.ScrollBarImageColor3 = L.Accent
	sf.Visible = false
	sf.ZIndex = 7
	sf.Parent = pageHolder

	local ll = Instance.new("UIListLayout", sf)
	ll.Padding = UDim.new(0, 8)
	bindCanvasSize(sf, ll, 18)
	pages[name] = sf

	tb.Activated:Connect(function()
		for k, p in pairs(pages) do
			local active = (k == name)
			p.Visible = active
			TweenService:Create(tabButtons[k], TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
				BackgroundTransparency = active and 0.15 or 1,
				TextColor3 = active and L.Accent or L.Muted,
			}):Play()
			TweenService:Create(tabBars[k], TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
				BackgroundTransparency = active and 0 or 1,
			}):Play()
		end
	end)
	return sf
end

local combatTab = createTab("Combat")
local moveTab = createTab("Movement")
local visualTab = createTab("Visuals")
local playersTab = createTab("Players")
local weaponsTab = createTab("Weapons")
local miscTab = createTab("Misc")
local sysTab = createTab("System")

local function applyLayoutMode()
	local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(844, 390)
	syncAimVisuals()
	if Config.Minimized then
		local w = math.clamp(vp.X * 0.72, 220, 360)
		frame.Size = UDim2.fromOffset(w, HEADER_HEIGHT)
		frame.Position = UDim2.new(0.5, -w * 0.5, 0, 10)
		body.Visible = false
		minBtn.Text = "+"
		return
	end
	body.Visible = true
	minBtn.Text = "—"
	local w = math.clamp(vp.X * 0.92, 300, 480)
	local h = math.clamp(vp.Y * 0.72, 320, 560)
	frame.Size = UDim2.fromOffset(w, h)
	frame.Position = UDim2.new(0.5, -w * 0.5, 0.5, -h * 0.5)
end

minBtn.Activated:Connect(function()
	Config.Minimized = not Config.Minimized
	applyLayoutMode()
end)

local function addSection(parent, title)
	local panel = Instance.new("Frame")
	panel.Size = UDim2.new(1, -4, 0, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.BackgroundColor3 = L.Panel
	panel.ZIndex = 7
	panel.Parent = parent
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)
	local ps = Instance.new("UIStroke", panel); ps.Color = L.Border; ps.Transparency = 0.45; ps.Thickness = 1

	local pad = Instance.new("UIPadding", panel)
	pad.PaddingTop, pad.PaddingBottom, pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 10), UDim.new(0, 9), UDim.new(0, 9)

	local lay = Instance.new("UIListLayout", panel)
	lay.Padding = UDim.new(0, 6)

	local headRow = Instance.new("Frame")
	headRow.Size = UDim2.new(1, 0, 0, 16)
	headRow.BackgroundTransparency = 1
	headRow.ZIndex = 8
	headRow.Parent = panel

	local hdr = Instance.new("TextLabel")
	hdr.Size = UDim2.new(0, 190, 1, 0)
	hdr.BackgroundTransparency = 1
	hdr.TextXAlignment = Enum.TextXAlignment.Left
	hdr.FontFace = FONT_SECTION
	hdr.TextSize = 10
	hdr.TextColor3 = L.Secondary
	hdr.Text = title:upper()
	hdr.ZIndex = 8
	hdr.Parent = headRow

	local div = Instance.new("Frame")
	div.Size = UDim2.new(1, -135, 0, 1)
	div.Position = UDim2.new(0, 135, 0.5, 0)
	div.BorderSizePixel = 0
	div.BackgroundColor3 = L.Border
	div.BackgroundTransparency = 0.65
	div.ZIndex = 8
	div.Parent = headRow

	return panel
end

local function addToggle(panel, text, desc, key, onToggle)
	local hasDesc = desc and desc ~= ""
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, 0, 0, hasDesc and 42 or 34)
	row.BackgroundColor3 = L.Card
	row.Text = ""
	row.ZIndex = 8
	row.Parent = panel
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
	local rs = Instance.new("UIStroke", row); rs.Color = L.Border; rs.Thickness = 1; rs.Transparency = 0.6

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -60, 0, 16)
	titleLbl.Position = UDim2.fromOffset(10, hasDesc and 5 or 9)
	titleLbl.BackgroundTransparency = 1
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.FontFace = FONT_BODY
	titleLbl.TextSize = 12
	titleLbl.TextColor3 = L.Text
	titleLbl.Text = text
	titleLbl.ZIndex = 9
	titleLbl.Parent = row

	if hasDesc then
		local descLbl = Instance.new("TextLabel")
		descLbl.Size = UDim2.new(1, -60, 0, 13)
		descLbl.Position = UDim2.fromOffset(10, 22)
		descLbl.BackgroundTransparency = 1
		descLbl.TextXAlignment = Enum.TextXAlignment.Left
		descLbl.FontFace = FONT_BODY
		descLbl.TextSize = 9
		descLbl.TextColor3 = L.Muted
		descLbl.Text = desc
		descLbl.ZIndex = 9
		descLbl.Parent = row
	end

	local trackFrame = Instance.new("Frame")
	trackFrame.Size = UDim2.fromOffset(30, 16)
	trackFrame.AnchorPoint = Vector2.new(1, 0.5)
	trackFrame.Position = UDim2.new(1, -10, 0.5, 0)
	trackFrame.ZIndex = 9
	trackFrame.Parent = row
	Instance.new("UICorner", trackFrame).CornerRadius = UDim.new(1, 0)

	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.fromOffset(10, 10)
	thumb.AnchorPoint = Vector2.new(0, 0.5)
	thumb.BackgroundColor3 = L.Text
	thumb.ZIndex = 10
	thumb.Parent = trackFrame
	Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)

	local function refresh(instant)
		local on = Config[key]
		local tw = TweenInfo.new(instant and 0 or 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(trackFrame, tw, { BackgroundColor3 = on and L.Accent or L.TrackOff }):Play()
		TweenService:Create(thumb, tw, { Position = on and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }):Play()
		TweenService:Create(rs, tw, { Color = on and L.Accent or L.Border, Transparency = on and 0.45 or 0.7 }):Play()
	end
	refresh(true)
	if key == "Aimbot" then
		toggleSyncCallbacks[#toggleSyncCallbacks + 1] = function() refresh(false) end
	end

	row.MouseEnter:Connect(function() TweenService:Create(row, TweenInfo.new(0.16), { BackgroundColor3 = L.CardHover }):Play() end)
	row.MouseLeave:Connect(function() TweenService:Create(row, TweenInfo.new(0.16), { BackgroundColor3 = L.Card }):Play() end)
	row.Activated:Connect(function()
		Config[key] = not Config[key]
		refresh(false)
		syncAimVisuals()
		if onToggle then onToggle(Config[key]) end
		scheduleAutoSave()
	end)
end

local function addStepperSlider(panel, label, getVal, setVal, step, minVal, maxVal, fmt)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 46)
	row.BackgroundColor3 = L.Card
	row.ZIndex = 8
	row.Parent = panel
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)
	local rs = Instance.new("UIStroke", row); rs.Color = L.Border; rs.Thickness = 1; rs.Transparency = 0.6

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -154, 0, 18)
	lbl.Position = UDim2.fromOffset(10, 5)
	lbl.BackgroundTransparency = 1
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = L.Text
	lbl.FontFace = FONT_BODY
	lbl.TextSize = 11
	lbl.Text = label
	lbl.ZIndex = 9
	lbl.Parent = row

	local minus = Instance.new("TextButton")
	minus.Size = UDim2.fromOffset(22, 20)
	minus.Position = UDim2.new(1, -138, 0, 4)
	minus.BackgroundColor3 = L.Panel
	minus.TextColor3 = L.Muted
	minus.FontFace = FONT_MONO
	minus.TextSize = 11
	minus.Text = "-"
	minus.ZIndex = 9
	minus.Parent = row
	Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6)

	local pill = Instance.new("Frame")
	pill.Size = UDim2.fromOffset(56, 20)
	pill.Position = UDim2.new(1, -112, 0, 4)
	pill.BackgroundColor3 = L.Panel
	pill.ZIndex = 9
	pill.Parent = row
	Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 6)
	local pTxt = Instance.new("TextLabel")
	pTxt.Size = UDim2.fromScale(1, 1)
	pTxt.BackgroundTransparency = 1
	pTxt.FontFace = FONT_MONO
	pTxt.TextSize = 10
	pTxt.TextColor3 = L.Accent
	pTxt.ZIndex = 10
	pTxt.Parent = pill

	local plus = Instance.new("TextButton")
	plus.Size = UDim2.fromOffset(22, 20)
	plus.Position = UDim2.new(1, -52, 0, 4)
	plus.BackgroundColor3 = L.Panel
	plus.TextColor3 = L.Muted
	plus.FontFace = FONT_MONO
	plus.TextSize = 11
	plus.Text = "+"
	plus.ZIndex = 9
	plus.Parent = row
	Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6)

	local trackBg = Instance.new("Frame")
	trackBg.Size = UDim2.new(1, -20, 0, 3)
	trackBg.Position = UDim2.fromOffset(10, 34)
	trackBg.BackgroundColor3 = L.TrackOff
	trackBg.BorderSizePixel = 0
	trackBg.ZIndex = 9
	trackBg.Parent = row
	Instance.new("UICorner", trackBg).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = L.Accent
	fill.BorderSizePixel = 0
	fill.ZIndex = 10
	fill.Parent = trackBg
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local function refresh()
		local v = math.clamp(getVal(), minVal, maxVal)
		pTxt.Text = string.format(fmt or "%s", tostring(v))
		local ratio = (maxVal > minVal) and ((v - minVal) / (maxVal - minVal)) or 0
		fill.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
	end
	refresh()

	local function applyStep(delta)
		local nv = math.clamp(getVal() + delta, minVal, maxVal)
		if step >= 1 then nv = math.floor(nv + 0.5) else nv = math.floor(nv * 100 + 0.5) / 100 end
		setVal(nv)
		refresh()
		scheduleAutoSave()
	end

	minus.Activated:Connect(function() applyStep(-step) end)
	plus.Activated:Connect(function() applyStep(step) end)

	local sliding = false
	local function updateFromX(x)
		local absPos = trackBg.AbsolutePosition.X
		local absW = math.max(1, trackBg.AbsoluteSize.X)
		local ratio = math.clamp((x - absPos) / absW, 0, 1)
		local raw = minVal + ratio * (maxVal - minVal)
		local snapped = math.floor(raw / step + 0.5) * step
		if step >= 1 then snapped = math.floor(snapped + 0.5) else snapped = math.floor(snapped * 100 + 0.5) / 100 end
		setVal(math.clamp(snapped, minVal, maxVal))
		refresh()
		scheduleAutoSave()
	end

	track(trackBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
			sliding = true
			updateFromX(input.Position.X)
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch) then
			updateFromX(input.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then sliding = false end
	end))
end

local function addActionButton(panel, text, accentStyle, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 32)
	b.BackgroundColor3 = accentStyle and L.AccentTint or L.Card
	b.TextColor3 = accentStyle and L.Accent or L.Text
	b.FontFace = FONT_NAV
	b.TextSize = 11
	b.Text = text
	b.ZIndex = 8
	b.Parent = panel
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke", b)
	st.Color = accentStyle and L.Accent or L.Border
	st.Transparency = accentStyle and 0.4 or 0.65
	st.Thickness = 1
	b.MouseEnter:Connect(function() TweenService:Create(b, TweenInfo.new(0.16), { BackgroundColor3 = L.CardHover }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(b, TweenInfo.new(0.16), { BackgroundColor3 = accentStyle and L.AccentTint or L.Card }):Play() end)
	b.Activated:Connect(cb)
	return b
end

-- Overlays
local notifHolder = Instance.new("Frame")
notifHolder.Size = UDim2.fromOffset(240, 170); notifHolder.Position = UDim2.new(1, -252, 0, 12)
notifHolder.BackgroundTransparency = 1; notifHolder.ZIndex = 25; notifHolder.Parent = gui
Instance.new("UIListLayout", notifHolder).Padding = UDim.new(0, 5)
pushNotification = function(title, msg, accent)
	if not Config.NotificationsEnabled then return end
	local card = Instance.new("Frame"); card.Size = UDim2.new(1, 0, 0, 34); card.BackgroundColor3 = L.Panel; card.ZIndex = 26; card.Parent = notifHolder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	addDropShadow(card, 0.7)
	local st = Instance.new("UIStroke", card); st.Color = accent or L.Accent; st.Transparency = 0.4; st.Thickness = 1
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -10, 1, 0); lbl.Position = UDim2.fromOffset(5, 0)
	lbl.BackgroundTransparency = 1; lbl.TextColor3 = L.Text; lbl.FontFace = FONT_BODY; lbl.TextSize = 10; lbl.ZIndex = 27
	lbl.Text = string.format("[%s] %s", title, msg); lbl.Parent = card
	task.delay(3.2, function() if card and card.Parent then card:Destroy() end end)
end

local killFeedHolder = Instance.new("Frame")
killFeedHolder.Size = UDim2.fromOffset(220, 110); killFeedHolder.Position = UDim2.new(1, -232, 1, -122)
killFeedHolder.BackgroundTransparency = 1; killFeedHolder.Visible = Config.KillFeedEnabled; killFeedHolder.ZIndex = 20; killFeedHolder.Parent = gui
local kl = Instance.new("UIListLayout", killFeedHolder); kl.Padding = UDim.new(0, 4); kl.VerticalAlignment = Enum.VerticalAlignment.Bottom
pushKillFeed = function(killer, victim)
	if not Config.KillFeedEnabled then return end
	local r = Instance.new("TextLabel"); r.Size = UDim2.new(1, 0, 0, 22); r.BackgroundColor3 = L.Panel; r.TextColor3 = L.Text; r.FontFace = FONT_MONO; r.TextSize = 10; r.ZIndex = 21
	r.Text = string.format("  %s  •  %s", killer, victim); r.Parent = killFeedHolder
	Instance.new("UICorner", r).CornerRadius = UDim.new(0, 8)
	task.delay(4.5, function() if r and r.Parent then r:Destroy() end end)
end

local vizFrame = Instance.new("Frame")
vizFrame.Size = UDim2.fromOffset(196, 52); vizFrame.Position = UDim2.new(0.5, -98, 1, -64)
vizFrame.BackgroundColor3 = L.Panel; vizFrame.Visible = Config.SoundVisualiser; vizFrame.ZIndex = 20; vizFrame.Parent = gui
Instance.new("UICorner", vizFrame).CornerRadius = UDim.new(0, 10)
local vizBars = {}
for i = 1, 16 do
	local b = Instance.new("Frame"); b.Size = UDim2.fromOffset(9, 8); b.AnchorPoint = Vector2.new(0, 1); b.Position = UDim2.fromOffset(7 + (i - 1) * 11.5, 46)
	b.BackgroundColor3 = (i % 2 == 0) and L.Accent or L.Secondary; b.ZIndex = 21; b.Parent = vizFrame; vizBars[i] = b
end

local chFrame = Instance.new("Frame")
chFrame.Size = UDim2.fromOffset(120, 120); chFrame.AnchorPoint = Vector2.new(0.5, 0.5); chFrame.Position = UDim2.fromScale(0.5, 0.5)
chFrame.BackgroundTransparency = 1; chFrame.Visible = Config.CrosshairLab; chFrame.ZIndex = 20; chFrame.Parent = gui
local chBars = {}
for i = 1, 4 do local b = Instance.new("Frame"); b.AnchorPoint = Vector2.new(0.5, 0.5); b.BackgroundColor3 = L.Accent; b.BorderSizePixel = 0; b.ZIndex = 21; b.Parent = chFrame; chBars[i] = b end
local function refreshCrosshairLab()
	chFrame.Visible = Config.CrosshairLab; chFrame.Rotation = Config.CrosshairRotation
	local g, l, t, c = Config.CrosshairGap, Config.CrosshairLength, Config.CrosshairThickness, 60
	chBars[1].Size, chBars[1].Position = UDim2.fromOffset(l, t), UDim2.fromOffset(c - g - l * 0.5, c)
	chBars[2].Size, chBars[2].Position = UDim2.fromOffset(l, t), UDim2.fromOffset(c + g + l * 0.5, c)
	chBars[3].Size, chBars[3].Position = UDim2.fromOffset(t, l), UDim2.fromOffset(c, c - g - l * 0.5)
	chBars[4].Size, chBars[4].Position = UDim2.fromOffset(t, l), UDim2.fromOffset(c, c + g + l * 0.5)
end
refreshCrosshairLab()

-- Populate Sections
local aimPanel = addSection(combatTab, "Aim & Response")
addToggle(aimPanel, "Aimbot", "Locks camera onto targets inside FOV automatically.", "Aimbot", syncAimVisuals)
addToggle(aimPanel, "Hard Lock", "Snaps directly at 100% strength with zero lag.", "HardLock")
addToggle(aimPanel, "Side AIM Button", "Keep the draggable quick-toggle pill on screen.", "ShowMobileAimBtn", syncAimVisuals)
addToggle(aimPanel, "Right Stick Aim", "Allow gamepad right stick to assist tracking.", "ControllerRStickAim")
addToggle(aimPanel, "Team Check", "Skip players on the same team.", "TeamCheck", syncESP)
addToggle(aimPanel, "Triggerbot", "Flag for auto-fire integrations.", "Triggerbot")
addToggle(aimPanel, "Wallbang Flag", "Flag for penetration checks.", "Wallbang")
addActionButton(aimPanel, "Toggle Target Part (Head / Root)", false, function()
	Config.AimPart = (Config.AimPart == "Head") and "HumanoidRootPart" or "Head"
	pushNotification("Aimbot", "Part: " .. Config.AimPart, L.Accent)
end)

local fovPanel = addSection(combatTab, "FOV & Tracking")
addToggle(fovPanel, "Target Lock", "Prioritize the selected roster target.", "TargetLock", syncESP)
addToggle(fovPanel, "Back Magnet", "Hold position behind the locked target.", "BackMagnet", function(on) if not on then restoreMagnetCollide() end; syncESP() end)
addToggle(fovPanel, "Show FOV Circle", "Render the target acquisition radius.", "ShowFOV")
addToggle(fovPanel, "FOV Snap Line", "Draw a subtle line to the active target.", "FOVSnapLine")
addToggle(fovPanel, "Scale FOV With Zoom", "Adjust radius when scoped in.", "ScaleFOVWithZoom")
addToggle(fovPanel, "Hitbox Expander", "Expand enemy root parts locally.", "HitboxExpander", syncHitboxes)
addStepperSlider(fovPanel, "Aim FOV", function() return Config.AimFOV end, function(v) Config.AimFOV = v end, 25, 25, 900, "%d")
addStepperSlider(fovPanel, "Aim Strength", function() return Config.AimStrength end, function(v) Config.AimStrength = v end, 5, 10, 100, "%d%%")
addStepperSlider(fovPanel, "Aim Smoothing", function() return Config.AimSmoothing end, function(v) Config.AimSmoothing = v end, 2, 2, 60, "%d")
addStepperSlider(fovPanel, "Lead Prediction", function() return Config.AimPrediction end, function(v) Config.AimPrediction = v end, 0.02, 0, 0.4, "%.2fs")
addStepperSlider(fovPanel, "Back Offset", function() return Config.FollowDistance end, function(v) Config.FollowDistance = v end, 0.5, 1.5, 15, "%.1f")
addStepperSlider(fovPanel, "Hitbox Size", function() return Config.HitboxSize end, function(v) Config.HitboxSize = v syncHitboxes() end, 2, 4, 24, "%d")

local movePanel = addSection(moveTab, "Physics & Mobility")
addToggle(movePanel, "Custom Speed", "Override humanoid WalkSpeed.", "SpeedEnabled", function(on) if on then applyMovementStats() else restoreHumanoidStats() end end)
addStepperSlider(movePanel, "WalkSpeed", function() return Config.WalkSpeed end, function(v) Config.WalkSpeed = v applyMovementStats() end, 4, 8, 120, "%d")
addToggle(movePanel, "Custom Jump", "Override humanoid JumpPower.", "JumpEnabled", function(on) if on then applyMovementStats() else restoreHumanoidStats() end end)
addStepperSlider(movePanel, "JumpPower", function() return Config.JumpPower end, function(v) Config.JumpPower = v applyMovementStats() end, 10, 20, 220, "%d")
addToggle(movePanel, "Infinite Stamina", "Keep stamina/energy values topped up.", "InfiniteStamina", applyInfiniteStamina)
addToggle(movePanel, "Fly (Joystick)", "3D flight steered by the movement thumbstick.", "Fly", function(on) if not on then stopFly() end end)
addStepperSlider(movePanel, "Fly Speed", function() return Config.FlySpeed end, function(v) Config.FlySpeed = v end, 10, 20, 250, "%d")
addToggle(movePanel, "Noclip", "Disable collisions on your character.", "Noclip")
addToggle(movePanel, "Shift Lock", "Lock cursor/camera offset mode.", "ShiftLock", setShiftLock)

local espPanel = addSection(visualTab, "ESP & Surface")
addToggle(espPanel, "ESP Highlights", "Highlight active enemies through walls.", "ESP", syncESP)
addToggle(espPanel, "Skeleton ESP", "Draw clean 2D bone overlays on targets.", "SkeletonESP", function(on) if not on then hideAllSkeletons() end end)
addStepperSlider(espPanel, "Skeleton Max Dist", function() return Config.SkeletonMaxDist end, function(v) Config.SkeletonMaxDist = v end, 25, 50, 800, "%d")
addToggle(espPanel, "Subtle Border Pulse", "Gentle breathing stroke on the panel.", "DiamondPulse")
addToggle(espPanel, "FPS Booster", "Simplify materials, shadows, and emitters.", "FPSBoost", applyFPSBoost)
addToggle(espPanel, "Cyber Backdrop", "Spawn a client-side tower ring.", "CityBackdrop", function(on) if on then buildCyberCity() else clearCyberCity() end end)
addActionButton(espPanel, "Cycle ESP Palette", false, function()
	Config.ESPPaletteIndex = (Config.ESPPaletteIndex % #ESP_PALETTES) + 1
	syncESP(); pushNotification("ESP", "Palette: " .. ESP_PALETTES[Config.ESPPaletteIndex].name, L.Accent)
end)
addActionButton(espPanel, "Cycle Custom Sky", false, function()
	applySkyPreset(Config.SkyPresetIndex + 1)
	pushNotification("Sky", "Preset: " .. SKY_PRESETS[Config.SkyPresetIndex], L.Accent)
end)

local hudPanel = addSection(visualTab, "HUD & Crosshair")
addToggle(hudPanel, "Notifications", "Show toast alerts in the top-right.", "NotificationsEnabled")
addToggle(hudPanel, "Kill Feed UI", "Show elimination log in bottom-right.", "KillFeedEnabled", function(on) killFeedHolder.Visible = on end)
addToggle(hudPanel, "Sound Visualiser", "Animate bottom audio bars.", "SoundVisualiser", function(on) vizFrame.Visible = on end)
addToggle(hudPanel, "Crosshair Lab", "Render custom center crosshair.", "CrosshairLab", refreshCrosshairLab)
addStepperSlider(hudPanel, "CH Gap", function() return Config.CrosshairGap end, function(v) Config.CrosshairGap = v refreshCrosshairLab() end, 1, 0, 24, "%dpx")
addStepperSlider(hudPanel, "CH Length", function() return Config.CrosshairLength end, function(v) Config.CrosshairLength = v refreshCrosshairLab() end, 2, 4, 32, "%dpx")
addStepperSlider(hudPanel, "CH Rotate", function() return Config.CrosshairRotation end, function(v) Config.CrosshairRotation = v refreshCrosshairLab() end, 15, 0, 90, "%d°")

local playersPanel = addSection(playersTab, "Server Roster Lock")
local function rebuildPlayersTab()
	for _, c in ipairs(playersPanel:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player then continue end
		local sel = Config.SelectedTargetUserId == plr.UserId
		addActionButton(playersPanel, (sel and "◈  LOCKED  •  " or "◇  ") .. plr.DisplayName .. " (@" .. plr.Name .. ")", sel, function()
			Config.SelectedTargetUserId = sel and nil or plr.UserId
			rebuildPlayersTab(); syncESP()
		end)
	end
end
rebuildPlayersTab()
track(Players.PlayerAdded:Connect(rebuildPlayersTab))
track(Players.PlayerRemoving:Connect(rebuildPlayersTab))

local wepPanel = addSection(weaponsTab, "Arsenal & Utilities")
addActionButton(wepPanel, "Gun Dupe (Best-Effort)", true, function()
	local n = bestEffortGunDupe()
	pushNotification("Gun Dupe", "Cloned " .. tostring(n) .. " tools locally", L.Accent)
end)
addActionButton(wepPanel, "RGB Button Spawner", false, function()
	spawnRgbButton()
	pushNotification("RGB Button", "Spawned in front of you", L.Accent)
end)
addActionButton(wepPanel, "SLR Only", false, function()
	local n = giveAllGunsSlrOnly()
	pushNotification("SLR Only", "Found/cloned " .. tostring(n) .. " SLR tools", L.Accent)
end)

-- Misc Whitelist (Server Scanner, Click-to-Toggle)
local whitelistPanel = addSection(miscTab, "Server Whitelist")
local whitelistMetaLbl = Instance.new("TextLabel")
whitelistMetaLbl.Size = UDim2.new(1, 0, 0, 18)
whitelistMetaLbl.BackgroundTransparency = 1
whitelistMetaLbl.TextXAlignment = Enum.TextXAlignment.Left
whitelistMetaLbl.FontFace = FONT_BODY
whitelistMetaLbl.TextSize = 10
whitelistMetaLbl.TextColor3 = L.Muted
whitelistMetaLbl.Text = "Scanning server..."
whitelistMetaLbl.ZIndex = 8
whitelistMetaLbl.Parent = whitelistPanel

local whitelistContainer = Instance.new("Frame")
whitelistContainer.Size = UDim2.new(1, 0, 0, 0)
whitelistContainer.AutomaticSize = Enum.AutomaticSize.Y
whitelistContainer.BackgroundTransparency = 1
whitelistContainer.ZIndex = 8
whitelistContainer.Parent = whitelistPanel
local wlLayout = Instance.new("UIListLayout", whitelistContainer)
wlLayout.Padding = UDim.new(0, 5)

local function rebuildWhitelistTab()
	for _, c in ipairs(whitelistContainer:GetChildren()) do
		if c:IsA("TextButton") then c:Destroy() end
	end
	local count = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player then continue end
		count += 1
		local whitelisted = Config.Whitelist[plr.UserId] == true
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = whitelisted and L.GoodBg or L.Card
		btn.TextColor3 = whitelisted and L.GoodText or L.Text
		btn.FontFace = FONT_NAV
		btn.TextSize = 11
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.Text = (whitelisted and "✔  WHITELISTED  •  " or "○  ") .. plr.DisplayName .. " (@" .. plr.Name .. ")"
		btn.ZIndex = 9
		btn.Parent = whitelistContainer
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
		local pad = Instance.new("UIPadding", btn); pad.PaddingLeft = UDim.new(0, 10)
		local st = Instance.new("UIStroke", btn); st.Color = whitelisted and L.GoodText or L.Border; st.Transparency = 0.55; st.Thickness = 1

		btn.Activated:Connect(function()
			local nowWl = not (Config.Whitelist[plr.UserId] == true)
			Config.Whitelist[plr.UserId] = nowWl or nil
			if nowWl and Config.SelectedTargetUserId == plr.UserId then
				Config.SelectedTargetUserId = nil
				rebuildPlayersTab()
			end
			rebuildWhitelistTab(); syncESP(); syncHitboxes(); scheduleAutoSave()
			pushNotification("Whitelist", (nowWl and "Added " or "Removed ") .. plr.Name, nowWl and L.GoodText or L.Muted)
		end)
	end
	whitelistMetaLbl.Text = string.format("Server players: %d  •  Tap a name to toggle", count)
end

addActionButton(miscTab, "Rescan Server Now", false, function()
	rebuildWhitelistTab()
	pushNotification("Whitelist", "Server scanned", L.Accent)
end)
addActionButton(miscTab, "Clear All Whitelisted", false, function()
	table.clear(Config.Whitelist)
	rebuildWhitelistTab(); syncESP(); syncHitboxes(); scheduleAutoSave()
	pushNotification("Whitelist", "Cleared all entries", L.Muted)
end)

rebuildWhitelistTab()
track(Players.PlayerAdded:Connect(rebuildWhitelistTab))
track(Players.PlayerRemoving:Connect(rebuildWhitelistTab))

local sysPanel = addSection(sysTab, "Config & Guardian")
addToggle(sysPanel, "Startup Intro", "Play the 10-second DIAMOND // PRISM SUITE intro.", "PlayIntro")
addToggle(sysPanel, "Auto Save Settings", "Persist changes automatically.", "AutoSave", function(on) if on then saveSettingsNow() end end)
addToggle(sysPanel, "MR RO Guardian", "Keep cleanup hooks active.", "GuardianEnabled")
addActionButton(sysPanel, "Save Config Now", false, function() saveSettingsNow(); pushNotification("Config", "Saved", L.Accent) end)

-- Default Tab & Layout
pages.Combat.Visible = true
tabButtons.Combat.BackgroundTransparency = 0.15
tabButtons.Combat.TextColor3 = L.Accent
tabBars.Combat.BackgroundTransparency = 0
syncAimVisuals()
applyLayoutMode()
track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyLayoutMode))
track(player.CharacterAdded:Connect(function()
	stopFly()
	if Config.SpeedEnabled or Config.JumpEnabled then task.defer(applyMovementStats) end
end))

-- =========================================================
-- 10-SECOND CINEMATIC INTRO: DIAMOND // PRISM SUITE
-- =========================================================
local introOverlay = Instance.new("Frame")
introOverlay.Name = "DiamondPrismIntro"
introOverlay.Size = UDim2.fromScale(1, 1)
introOverlay.BackgroundColor3 = L.Bg
introOverlay.BackgroundTransparency = 0
introOverlay.BorderSizePixel = 0
introOverlay.Visible = Config.PlayIntro
introOverlay.ZIndex = 100
introOverlay.Parent = gui

local introSweep = Instance.new("Frame")
introSweep.Size = UDim2.new(0.32, 0, 0, 1)
introSweep.Position = UDim2.new(-0.35, 0, 0.5, 0)
introSweep.BackgroundColor3 = L.Accent
introSweep.BackgroundTransparency = 0.25
introSweep.BorderSizePixel = 0
introSweep.ZIndex = 102
introSweep.Parent = introOverlay

local streakPool = {}
for i = 1, 3 do
	local st = Instance.new("Frame")
	st.Size = UDim2.new(0.45, 0, 0, 1)
	st.Position = UDim2.new(-0.5, 0, 0.28 + i * 0.14, 0)
	st.BackgroundColor3 = (i == 2) and L.Secondary or L.Accent
	st.BackgroundTransparency = 1
	st.BorderSizePixel = 0
	st.ZIndex = 101
	st.Parent = introOverlay
	streakPool[i] = st
end

local introCenter = Instance.new("Frame")
introCenter.Size = UDim2.fromOffset(240, 240)
introCenter.AnchorPoint = Vector2.new(0.5, 0.5)
introCenter.Position = UDim2.fromScale(0.5, 0.5)
introCenter.BackgroundTransparency = 1
introCenter.ZIndex = 103
introCenter.Parent = introOverlay

local ringFrame = Instance.new("Frame")
ringFrame.Size = UDim2.fromOffset(108, 108)
ringFrame.AnchorPoint = Vector2.new(0.5, 0.5)
ringFrame.Position = UDim2.fromScale(0.5, 0.44)
ringFrame.BackgroundTransparency = 1
ringFrame.ZIndex = 103
ringFrame.Parent = introCenter
Instance.new("UICorner", ringFrame).CornerRadius = UDim.new(1, 0)
local ringStroke = Instance.new("UIStroke", ringFrame)
ringStroke.Color = L.Accent
ringStroke.Thickness = 1.2
ringStroke.Transparency = 1
local ringGrad = Instance.new("UIGradient", ringStroke)
ringGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.05),
	NumberSequenceKeypoint.new(0.45, 0.85),
	NumberSequenceKeypoint.new(1, 0.05),
})

local prismOuter = Instance.new("Frame")
prismOuter.Size = UDim2.fromOffset(52, 52)
prismOuter.AnchorPoint = Vector2.new(0.5, 0.5)
prismOuter.Position = UDim2.fromScale(0.5, 0.44)
prismOuter.Rotation = 45
prismOuter.BackgroundTransparency = 1
prismOuter.ZIndex = 104
prismOuter.Parent = introCenter
local prismStroke = Instance.new("UIStroke", prismOuter)
prismStroke.Color = L.Secondary
prismStroke.Thickness = 1
prismStroke.Transparency = 1

local diamondCore = Instance.new("Frame")
diamondCore.Size = UDim2.fromOffset(10, 10)
diamondCore.AnchorPoint = Vector2.new(0.5, 0.5)
diamondCore.Position = UDim2.fromScale(0.5, 0.44)
diamondCore.Rotation = 45
diamondCore.BackgroundColor3 = L.Accent
diamondCore.BackgroundTransparency = 1
diamondCore.BorderSizePixel = 0
diamondCore.ZIndex = 105
diamondCore.Parent = introCenter
Instance.new("UICorner", diamondCore).CornerRadius = UDim.new(0, 2)
local coreStroke = Instance.new("UIStroke", diamondCore)
coreStroke.Color = L.Secondary
coreStroke.Thickness = 1
coreStroke.Transparency = 0.6

local dustDots = {}
for i = 1, 6 do
	local angle = (i / 6) * math.pi * 2
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(3, 3)
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.new(0.5, math.cos(angle) * 42, 0.44, math.sin(angle) * 42)
	dot.BackgroundColor3 = (i % 2 == 0) and L.Secondary or L.Accent
	dot.BackgroundTransparency = 1
	dot.BorderSizePixel = 0
	dot.ZIndex = 103
	dot.Parent = introCenter
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	dustDots[i] = dot
end

local brandLbl = Instance.new("TextLabel")
brandLbl.Size = UDim2.new(1, 0, 0, 24)
brandLbl.Position = UDim2.new(0, 0, 0.72, 0)
brandLbl.BackgroundTransparency = 1
brandLbl.FontFace = FONT_BRAND
brandLbl.TextSize = 17
brandLbl.TextColor3 = L.Text
brandLbl.TextTransparency = 1
brandLbl.Text = "DIAMOND"
brandLbl.ZIndex = 105
brandLbl.Parent = introCenter

local subBrandLbl = Instance.new("TextLabel")
subBrandLbl.Size = UDim2.new(1, 0, 0, 15)
subBrandLbl.Position = UDim2.new(0, 0, 0.83, 0)
subBrandLbl.BackgroundTransparency = 1
subBrandLbl.FontFace = FONT_NAV
subBrandLbl.TextSize = 10
subBrandLbl.TextColor3 = L.Accent
subBrandLbl.TextTransparency = 1
subBrandLbl.Text = "// PRISM SUITE"
subBrandLbl.ZIndex = 105
subBrandLbl.Parent = introCenter

local statusIntroLbl = Instance.new("TextLabel")
statusIntroLbl.Size = UDim2.new(1, 0, 0, 15)
statusIntroLbl.Position = UDim2.new(0, 0, 0.96, 0)
statusIntroLbl.BackgroundTransparency = 1
statusIntroLbl.FontFace = FONT_MONO
statusIntroLbl.TextSize = 9
statusIntroLbl.TextColor3 = L.Muted
statusIntroLbl.TextTransparency = 1
statusIntroLbl.Text = "INITIALISING PRISM ENGINE"
statusIntroLbl.ZIndex = 105
statusIntroLbl.Parent = introCenter

local pctIntroLbl = Instance.new("TextLabel")
pctIntroLbl.Size = UDim2.new(1, 0, 0, 15)
pctIntroLbl.Position = UDim2.new(0, 0, 1.05, 0)
pctIntroLbl.BackgroundTransparency = 1
pctIntroLbl.FontFace = FONT_MONO
pctIntroLbl.TextSize = 10
pctIntroLbl.TextColor3 = L.Accent
pctIntroLbl.TextTransparency = 1
pctIntroLbl.Text = "0%"
pctIntroLbl.ZIndex = 105
pctIntroLbl.Parent = introCenter

local skipBtn = Instance.new("TextButton")
skipBtn.Size = UDim2.fromOffset(60, 24)
skipBtn.AnchorPoint = Vector2.new(1, 1)
skipBtn.Position = UDim2.new(1, -16, 1, -16)
skipBtn.BackgroundColor3 = L.Panel
skipBtn.TextColor3 = L.Muted
skipBtn.FontFace = FONT_MONO
skipBtn.TextSize = 10
skipBtn.Text = "SKIP"
skipBtn.ZIndex = 110
skipBtn.Parent = introOverlay
Instance.new("UICorner", skipBtn).CornerRadius = UDim.new(0, 6)
local skipStroke = Instance.new("UIStroke", skipBtn); skipStroke.Color = L.Border; skipStroke.Transparency = 0.5; skipStroke.Thickness = 1

local introFinished = false
local function finishIntro()
	if introFinished then return end
	introFinished = true
	frame.Visible = true
	local targetPos = frame.Position
	frame.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 16)
	TweenService:Create(frame, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = targetPos }):Play()
	TweenService:Create(introOverlay, TweenInfo.new(0.45, Enum.EasingStyle.Quad), { BackgroundTransparency = 1 }):Play()
	for _, d in ipairs(introOverlay:GetDescendants()) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
		elseif d:IsA("Frame") then
			TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		elseif d:IsA("UIStroke") then
			TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
		end
	end
	task.delay(0.5, function()
		if introOverlay and introOverlay.Parent then introOverlay:Destroy() end
	end)
end

skipBtn.Activated:Connect(finishIntro)

if Config.PlayIntro then
	task.spawn(function()
		local startT = os.clock()
		TweenService:Create(diamondCore, TweenInfo.new(0.8, Enum.EasingStyle.Quint), { BackgroundTransparency = 0, Size = UDim2.fromOffset(20, 20) }):Play()
		TweenService:Create(introSweep, TweenInfo.new(1.3, Enum.EasingStyle.Quint), { Position = UDim2.new(1.1, 0, 0.5, 0) }):Play()
		for _, dot in ipairs(dustDots) do
			TweenService:Create(dot, TweenInfo.new(1.4, Enum.EasingStyle.Quad), { BackgroundTransparency = 0.72 }):Play()
		end

		while not introFinished do
			local t = os.clock() - startT
			if t >= 10 then break end

			diamondCore.Rotation = 45 + t * 26
			prismOuter.Rotation = 45 - t * 14
			ringGrad.Rotation = (t * 210) % 360

			if t >= 2 and t < 4 then
				local p = (t - 2) / 2
				TweenService:Create(prismStroke, TweenInfo.new(0.25), { Transparency = 1 - p * 0.65 }):Play()
				TweenService:Create(brandLbl, TweenInfo.new(0.25), { TextTransparency = 1 - p }):Play()
				TweenService:Create(subBrandLbl, TweenInfo.new(0.25), { TextTransparency = 1 - p }):Play()
			elseif t >= 4 and t < 6 then
				local p = (t - 4) / 2
				ringStroke.Transparency = 1 - p * 0.75
				statusIntroLbl.Text = "INITIALISING PRISM ENGINE"
				statusIntroLbl.TextTransparency = 1 - p
				pctIntroLbl.TextTransparency = 1 - p
				pctIntroLbl.Text = string.format("%d%%", math.floor(p * 65))
			elseif t >= 6 and t < 8 then
				local p = (t - 6) / 2
				introCenter.Position = UDim2.new(0.5, 0, 0.5, -p * 16)
				statusIntroLbl.Text = "PREPARING INTERFACE"
				pctIntroLbl.Text = string.format("%d%%", math.floor(65 + p * 35))
				for i, st in ipairs(streakPool) do
					st.BackgroundTransparency = 0.78
					st.Position = UDim2.new(-0.5 + ((t * 1.1 + i * 0.25) % 1.6), 0, 0.28 + i * 0.14, 0)
				end
			elseif t >= 8 then
				local p = (t - 8) / 2
				frame.Visible = true
				introOverlay.BackgroundTransparency = p
				for _, d in ipairs(introCenter:GetDescendants()) do
					if d:IsA("TextLabel") then d.TextTransparency = p end
					if d:IsA("UIStroke") then d.Transparency = math.min(1, 0.3 + p * 0.7) end
				end
			end
			RunService.RenderStepped:Wait()
		end
		finishIntro()
	end)
end

-- Dragging
do
	local dragging, dragStart, startPos = false, nil, nil
	track(headerBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then
			dragging, dragStart, startPos = true, input.Position, frame.Position
		end
	end))
	track(UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType.Touch) then
			local d = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType.Touch then dragging = false end
	end))
end

-- Unload
local function cleanupSuite()
	Config.Open = false
	introFinished = true
	stopFly()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	table.clear(connections)
	restoreFPSBoost()
	restoreMagnetCollide(); restoreShiftLock(); restoreHumanoidStats(); restoreHitboxes()
	clearCyberCity(); applySkyPreset(1)
	if spawnedButtonsFolder then pcall(function() spawnedButtonsFolder:Destroy() end) end
	for plr in pairs(highlights) do destroyHighlight(plr) end
	hideAllSkeletons()
	if skelGui then pcall(function() skelGui:Destroy() end) end
	if fovGui then pcall(function() fovGui:Destroy() end) end
	if gui then pcall(function() gui:Destroy() end) end
end
env.NeoCityCleanup = cleanupSuite
unloadBtn.Activated:Connect(cleanupSuite)

-- Render Loop
local lastSync = 0
local smoothedFps = 60
track(RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	local cam = workspace.CurrentCamera
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

	if dt > 0 then smoothedFps = smoothedFps * 0.9 + (1 / dt) * 0.1 end

	if Config.DiamondPulse then
		stroke.Color = L.Accent:Lerp(L.Border, 0.72 + 0.22 * math.sin(now * 1.6))
		stroke.Transparency = 0.25
	else
		stroke.Color = L.Border
		stroke.Transparency = 0.45
	end

	local sel = getSelectedPlayer()
	statusLbl.Text = string.format(
		"AIM %s  •  FOV %d  •  STR %d%%  •  PRED %.2fs  •  FPS %d",
		Config.Aimbot and "ON" or "OFF",
		Config.AimFOV,
		Config.AimStrength,
		Config.AimPrediction,
		math.floor(smoothedFps + 0.5)
	)

	if Config.Noclip and myChar then
		for _, p in ipairs(myChar:GetDescendants()) do
			if p:IsA("BasePart") then p.CanCollide = false end
		end
	end

	if Config.Fly then updateFly(dt) else stopFly() end

	if Config.SoundVisualiser then
		for i, b in ipairs(vizBars) do
			b.Size = UDim2.fromOffset(9, math.clamp(8 + math.abs(math.sin(now * 6 + i * 0.55)) * 38, 6, 44))
		end
	end

	snapLine.Visible = false
	local locking = false
	if cam then
		local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local radius = getEffectiveFOVRadius(cam)
		local targetPlr, targetPart = nil, nil

		local function inFov(part)
			local sp, onScreen = cam:WorldToViewportPoint(part.Position)
			if not onScreen or sp.Z <= 0 then return false, sp end
			return (Vector2.new(sp.X, sp.Y) - center).Magnitude <= radius, sp
		end

		if Config.TargetLock and sel and not isWhitelisted(sel) and sel.Character then
			local hum = sel.Character:FindFirstChildOfClass("Humanoid")
			local part = sel.Character:FindFirstChild(Config.AimPart) or sel.Character:FindFirstChild("Head") or sel.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and part and not isTeammate(sel) and inFov(part) then
				targetPlr, targetPart = sel, part
			end
		end

		if not targetPart then
			local bestDist = radius
			for _, plr in ipairs(Players:GetPlayers()) do
				if isWhitelisted(plr) or isTeammate(plr) or not plr.Character then continue end
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local part = plr.Character:FindFirstChild(Config.AimPart) or plr.Character:FindFirstChild("Head") or plr.Character:FindFirstChild("HumanoidRootPart")
				if not hum or hum.Health <= 0 or not part then continue end
				local ok, sp = inFov(part)
				if ok then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= bestDist then bestDist, targetPlr, targetPart = d, plr, part end
				end
			end
		end

		fovFrame.Visible = Config.ShowFOV and Config.Open
		fovFrame.Position = UDim2.fromOffset(center.X, center.Y)
		fovFrame.Size = UDim2.fromOffset(radius * 2, radius * 2)

		if Config.BackMagnet and targetPlr and targetPlr.Character and myRoot then
			local tRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
			if tRoot then
				applyMagnetCharacterCollide(myChar)
				local backPos = tRoot.Position - tRoot.CFrame.LookVector * Config.FollowDistance + Vector3.new(0, 0.5, 0)
				myRoot.CFrame = CFrame.lookAt(backPos, tRoot.Position)
			end
		end

		if shouldAimbotEngage() and targetPart then
			locking = true
			local aimPos = targetPart.Position + (targetPart.AssemblyLinearVelocity * Config.AimPrediction)
			local desired = CFrame.lookAt(cam.CFrame.Position, aimPos)
			if Config.HardLock and Config.AimStrength >= 95 then
				cam.CFrame = desired
			else
				local strengthFactor = Config.AimStrength / 100
				local alpha = math.clamp(strengthFactor * dt * Config.AimSmoothing, 0, 1)
				cam.CFrame = cam.CFrame:Lerp(desired, alpha)
			end

			if Config.FOVSnapLine then
				local sp = cam:WorldToViewportPoint(aimPos)
				local delta = Vector2.new(sp.X, sp.Y) - center
				snapLine.Visible = true
				snapLine.Position = UDim2.fromOffset(center.X, center.Y)
				snapLine.Size = UDim2.fromOffset(delta.Magnitude, 1.5)
				snapLine.Rotation = math.deg(math.atan2(delta.Y, delta.X))
			end
		end
		fovStroke.Color = locking and L.Secondary or L.Accent

		renderSkeletonESP(cam, L.Secondary, targetPlr and targetPlr.UserId or (sel and sel.UserId))
	else
		hideAllSkeletons()
	end

	if now - lastSync >= 0.35 then
		lastSync = now
		if Config.ESP then syncESP() end
		if Config.HitboxExpander then syncHitboxes() end
		if Config.InfiniteStamina then applyInfiniteStamina() end
	end
end)) 
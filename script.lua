local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local vim = nil
pcall(function()
	vim = game:GetService("VirtualInputManager")
end)

local MAX_BOAT_SPEED = 500
local SPEED_PRESETS = { 100, 200, 300 }
local ALLOWED_SPEEDS = { [100] = true, [200] = true, [300] = true }
local JUMP_PRESETS = { 100, 200, 300 }
local ALLOWED_JUMPS = { [100] = true, [200] = true, [300] = true }

local ICON_ASSET_ID = "rbxassetid://0"
local BG_MAP_ASSET_ID = "rbxassetid://0"

local ICONS = {
	Speed = "⚡",
	Jump = "🦘",
	PlayerESP = "👁",
	FruitESP = "🍎",
	WaterWalk = "🌊",
	AntiLag = "⚙",
	Aimbot = "🎯",
	FastAttack = "⚔",
	MultiTarget = "🎯",
	AutoProximity = "📍",
	AutoFace = "🧭",
	BoatSpeed = "⛵",
}

local Settings = {
	SpeedEnabled = false,
	SpeedValue = 100,
	JumpEnabled = false,
	JumpValue = 100,
	WaterWalk = true,
	PlayerESP = false,
	FruitESP = false,
	AimbotShowBox = false,
	AimbotEnabled = false,
	MaxAimDist = 800,
	AntiLagUsed = false,
	ActiveTab = "PVP",

	SilentAim = true,
	TeamCheck = true,
	Smoothness = 0.25,
	TargetPart = "Head",

	FastAttack = false,
	AutoProximity = true,
	MultiTarget = true,
	AutoFace = false,
	AttackDelay = 0.06,
	AttackRange = 75,
	MaxTargets = 12,

	BoatSpeedEnabled = false,
	BoatSpeed = 120
}

local function getText(key)
	local dict = {
		Title = "HAMO",
		AntiLag = "> EXEC: ANTI_LAG",
		AntiLagDone = "[OK] ANTI_LAG_ACTIVE",
		WaterWalk = "WATER_WALK",
		Speed = "SPEED",
		Jump = "JUMP",
		PlayerESP = "ESP_PLAYERS",
		FruitESP = "ESP_FRUITS",
		Aimbot = "AIMBOT",
		TabMain = "PVP",
		TabAttack = "FAST ATK",
		TabSea = "THE SEA",
		FastAttack = "FAST_ATTACK",
		MultiTarget = "MULTI_TARGET",
		AutoProximity = "AUTO_PROX",
		AutoFace = "AUTO_FACE_NPC",
		BoatSpeed = "BOAT_SPEED",
		QuickAimTitle = "AIMBOT",
		AttackInfo = "Swords & Guns only  -  Fruits excluded",
		On = "ON",
		Off = "OFF"
	}
	return dict[key] or key
end

local function getIcon(key)
	return ICONS[key] and (ICONS[key] .. "  ") or ""
end

local function getFont()
	return Enum.Font.Code
end

local parentGui = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
if parentGui:FindFirstChild("HamoHubGui") then
	parentGui.HamoHubGui:Destroy()
end

local function makeDraggable(guiObject, onClick, threshold, moveTarget)
	threshold = threshold or 4
	local target = moveTarget or guiObject
	local dragging = false
	local dragStart = Vector2.zero
	local startPos = UDim2.new()
	local moved = false
	local conns = {}

	local function cleanup()
		dragging = false
		for _, c in ipairs(conns) do c:Disconnect() end
		table.clear(conns)
	end

	guiObject.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		dragging = true
		moved = false
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		startPos = target.Position

		table.insert(conns, UserInputService.InputChanged:Connect(function(changed)
			if not dragging then return end
			if changed.UserInputType ~= Enum.UserInputType.MouseMovement
				and changed.UserInputType ~= Enum.UserInputType.Touch then return end

			local delta = Vector2.new(changed.Position.X, changed.Position.Y) - dragStart
			if delta.Magnitude > threshold then
				moved = true
			end
			if moved then
				target.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + delta.X,
					startPos.Y.Scale, startPos.Y.Offset + delta.Y
				)
			end
		end))

		table.insert(conns, UserInputService.InputEnded:Connect(function(ended)
			if ended.UserInputType ~= Enum.UserInputType.MouseButton1
				and ended.UserInputType ~= Enum.UserInputType.Touch then return end
			local wasClick = not moved
			cleanup()
			if wasClick and onClick then
				onClick()
			end
		end))
	end)
end

local WATER_SURFACE_Y = -1.8
local WATER_THICKNESS = 12
local WATER_SIZE = 60

local waterPart = Instance.new("Part")
waterPart.Name = "HamoWaterPlatform"
waterPart.Anchored = true
waterPart.CanCollide = true
waterPart.Transparency = 1
waterPart.Size = Vector3.new(WATER_SIZE, WATER_THICKNESS, WATER_SIZE)
waterPart.Position = Vector3.new(0, -500, 0)
waterPart.Parent = Workspace

RunService.Heartbeat:Connect(function()
	Camera = Workspace.CurrentCamera
	if not Settings.WaterWalk then
		waterPart.CanCollide = false
		waterPart.Position = Vector3.new(0, -500, 0)
		return
	end

	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then
		waterPart.CanCollide = false
		waterPart.Position = Vector3.new(0, -500, 0)
		return
	end

	if root.Position.Y > WATER_SURFACE_Y + 0.5 then
		waterPart.CanCollide = true
		waterPart.Position = Vector3.new(
			root.Position.X,
			WATER_SURFACE_Y - (WATER_THICKNESS / 2),
			root.Position.Z
		)
	else
		waterPart.CanCollide = false
		waterPart.Position = Vector3.new(0, -500, 0)
	end
end)

local function getBodyAimPart(character)
	if not character then return nil end
	return character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("Head")
end

local function isFruitTool(tool)
	if not tool then return false end
	local toolType = tool:GetAttribute("ToolType")
	if typeof(toolType) == "string" then
		local low = string.lower(toolType)
		if string.find(low, "fruit", 1, true) then return true end
		if low == "sword" or low == "gun" then return false end
	end
	if tool:GetAttribute("FruitName") ~= nil then return true end
	local name = string.lower(tool.Name or "")
	if string.find(name, "fruit", 1, true) then return true end
	return false
end

-- Skip allies (same crew / team / ally attribute)
local function isAlly(plr)
	if plr == LocalPlayer then return true end
	local ok, res = pcall(function()
		local myCrew = LocalPlayer:GetAttribute("Crew")
		local plCrew = plr:GetAttribute("Crew")
		if myCrew ~= nil and plCrew ~= nil and myCrew == plCrew then
			return true
		end
		local myCrewId = LocalPlayer:GetAttribute("CrewID")
		local plCrewId = plr:GetAttribute("CrewID")
		if myCrewId ~= nil and plCrewId ~= nil and myCrewId == plCrewId then
			return true
		end
		if LocalPlayer.Team ~= nil and plr.Team ~= nil and plr.Team == LocalPlayer.Team then
			local tn = string.lower(LocalPlayer.Team.Name or "")
			if tn ~= "pirates" and tn ~= "marines" then
				return true
			end
		end
		if plr:GetAttribute("Ally") == true or LocalPlayer:GetAttribute("Ally") == true then
			return true
		end
		return false
	end)
	return ok and res or false
end

local currentTargetPart = nil

local function isZezAimActive()
	return Settings.AimbotShowBox and Settings.AimbotEnabled
end

local function getClosestPlayerTarget()
	local char = LocalPlayer.Character
	local myRoot = char and char:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end

	local closestPart = nil
	local shortestDist = Settings.MaxAimDist

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			if not isAlly(plr) then
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				local part = plr.Character:FindFirstChild(Settings.TargetPart)
					or plr.Character:FindFirstChild("HumanoidRootPart")
				if hum and hum.Health > 0 and part then
					local dist = (myRoot.Position - part.Position).Magnitude
					if dist < shortestDist then
						shortestDist = dist
						closestPart = part
					end
				end
			end
		end
	end
	return closestPart
end

local lastTargetScan = 0
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

RunService.RenderStepped:Connect(function()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	Camera = Workspace.CurrentCamera

	if hum and root then
		if Settings.SpeedEnabled then
			local desired = ALLOWED_SPEEDS[Settings.SpeedValue] and Settings.SpeedValue or 100

			rayParams.FilterDescendantsInstances = { char, waterPart }
			local dir = hum.MoveDirection
			local blocked = false
			if dir.Magnitude > 0.05 then
				local hit = Workspace:Raycast(root.Position, dir.Unit * 2.5, rayParams)
				if hit and hit.Distance < 1.9 then
					blocked = true
				end
			end

			if blocked then
				hum.WalkSpeed = 16
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
			else
				hum.WalkSpeed = desired
			end
		end
		if Settings.JumpEnabled then
			local jmp = ALLOWED_JUMPS[Settings.JumpValue] and Settings.JumpValue or 100
			hum.UseJumpPower = true
			hum.JumpPower = jmp
		end
	end

	if os.clock() - lastTargetScan > 0.08 then
		lastTargetScan = os.clock()
		currentTargetPart = getClosestPlayerTarget()
	end
	if currentTargetPart and not currentTargetPart.Parent then
		currentTargetPart = nil
	end
end)

do
	local function isNoiseRemote(self)
		local n = self.Name
		return string.find(n, "Analytics", 1, true)
			or string.find(n, "HumanoidActivity", 1, true)
			or string.find(n, "Ping", 1, true)
			or string.find(n, "Telemetry", 1, true)
			or n == "Location"
	end

	if hookmetamethod and getnamecallmethod then
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()

			if isZezAimActive() and Settings.SilentAim and currentTargetPart and currentTargetPart.Parent then
				local targetPos = currentTargetPart.Position

				if (method == "FireServer" or method == "InvokeServer") and not isNoiseRemote(self) then
					local args = { ... }
					local cam = Workspace.CurrentCamera
					local modified = false

					for i = 1, #args do
						local v = args[i]
						local t = typeof(v)
						if t == "CFrame" then
							args[i] = CFrame.new(v.Position, targetPos)
							modified = true
						elseif t == "Vector3" then
							if cam and v.Magnitude > 0.5 and v.Magnitude < 1.5 then
								args[i] = (targetPos - cam.CFrame.Position).Unit
								modified = true
							elseif v.Magnitude > 5 then
								args[i] = targetPos
								modified = true
							end
						end
					end

					if modified then
						return oldNamecall(self, table.unpack(args))
					end
				end
			end

			return oldNamecall(self, ...)
		end)
	end
end

local lastAttack = 0
local targetIndex = 0

local function getTargets(origin)
	local out = {}
	local enemies = Workspace:FindFirstChild("Enemies")
	if not enemies then return out end
	for _, m in ipairs(enemies:GetChildren()) do
		local hum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			local d = (hrp.Position - origin).Magnitude
			if d <= Settings.AttackRange then
				table.insert(out, { model = m, part = hrp, dist = d })
			end
		end
	end
	table.sort(out, function(a, b) return a.dist < b.dist end)
	if #out > Settings.MaxTargets then
		local t = {}
		for i = 1, Settings.MaxTargets do t[i] = out[i] end
		return t
	end
	return out
end

local function clickTool(tool)
	if not UserInputService.TouchEnabled then
		if type(mouse1click) == "function" then pcall(mouse1click) end
		if vim then
			pcall(function()
				local vp = (Camera and Camera.ViewportSize) or Vector2.new(800, 600)
				vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, true, game, 1)
				vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, false, game, 1)
			end)
		end
	end
	if tool then pcall(function() tool:Activate() end) end
end

local function doAttack(targets, tool)
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or #targets == 0 then return end

	targetIndex = (targetIndex % #targets) + 1
	local focus = Settings.MultiTarget and targets[targetIndex] or targets[1]

	if Settings.AutoFace and focus and focus.part then
		local look = Vector3.new(focus.part.Position.X, root.Position.Y, focus.part.Position.Z)
		root.CFrame = CFrame.lookAt(root.Position, look)
	end

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	if net then
		local regAtk = net:FindFirstChild("RE/RegisterAttack")
		local regHit = net:FindFirstChild("RE/RegisterHit")
		if regAtk then pcall(function() regAtk:FireServer(0) end) end
		if regHit then
			local parts = {}
			for _, e in ipairs(targets) do table.insert(parts, { e.model, e.part }) end
			if Settings.MultiTarget then
				for _, e in ipairs(targets) do
					pcall(function() regHit:FireServer(e.part, parts) end)
				end
			else
				pcall(function() regHit:FireServer(focus.part, { { focus.model, focus.part } }) end)
			end
		end
	end

	clickTool(tool)
end

local function findBoat(character)
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local seat = hum and hum.SeatPart
	if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
		return seat, seat:FindFirstAncestorOfClass("Model")
	end
	if not root then return nil, nil end
	local boatsFolder = Workspace:FindFirstChild("Boats")
	if boatsFolder then
		for _, m in ipairs(boatsFolder:GetChildren()) do
			local s = m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
			local p = m.PrimaryPart or s
			if s and p and (p.Position - root.Position).Magnitude <= 30 then
				return s, m
			end
		end
	end
	return nil, nil
end

local function updateBoat(character)
	if not Settings.BoatSpeedEnabled then return end
	local seat, boat = findBoat(character)
	if not seat then return end

	local cap = math.clamp(Settings.BoatSpeed, 0, MAX_BOAT_SPEED)
	if seat:IsA("VehicleSeat") then
		seat.MaxSpeed = cap
		local thr = (seat.ThrottleFloat ~= 0 and seat.ThrottleFloat) or seat.Throttle
		if math.abs(thr) > 0.05 then
			local look = seat.CFrame.LookVector
			local dir = Vector3.new(look.X, 0, look.Z)
			if dir.Magnitude > 0.001 then
				dir = dir.Unit * thr
				local targetVel = Vector3.new(dir.X * cap, seat.AssemblyLinearVelocity.Y, dir.Z * cap)
				seat.AssemblyLinearVelocity = seat.AssemblyLinearVelocity:Lerp(targetVel, 0.35)
			end
		end
	end
	if boat then
		for _, d in ipairs(boat:GetDescendants()) do
			if d:IsA("BodyVelocity") then
				d.MaxForce = Vector3.new(1e5, 0, 1e5)
			end
		end
	end
end

RunService.Heartbeat:Connect(function()
	local char = LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not hum or hum.Health <= 0 then return end

	pcall(updateBoat, char)

	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return end
	if isFruitTool(tool) then return end

	local targets = getTargets(root.Position)
	if not ((Settings.FastAttack or Settings.AutoProximity) and #targets > 0) then return end

	local now = os.clock()
	if now - lastAttack >= Settings.AttackDelay then
		lastAttack = now
		pcall(doAttack, targets, tool)
	end
end)

local function applyAntiLag()
	if Settings.AntiLagUsed then return end
	Settings.AntiLagUsed = true

	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9

	for _, v in ipairs(Workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Material = Enum.Material.SmoothPlastic
			v.Reflectance = 0
		elseif v:IsA("Decal") or v:IsA("Texture") then
			v.Transparency = 1
		elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
			v.Enabled = false
		end
	end
end

local function getDistance(targetPos)
	local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not root or not targetPos then return 0 end
	return math.floor((root.Position - targetPos).Magnitude)
end

local function getTeamColor(plr)
	if isAlly(plr) then
		return Color3.fromRGB(56, 218, 255)
	end
	local teamName = plr.Team and string.lower(plr.Team.Name) or ""
	if string.find(teamName, "marine", 1, true) then
		return Color3.fromRGB(56, 218, 255)
	end
	return Color3.fromRGB(255, 42, 85)
end

local function clearPlayerESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		local body = plr.Character and getBodyAimPart(plr.Character)
		local existing = body and body:FindFirstChild("HamoPlayerESP")
		if existing then existing:Destroy() end
	end
end

local function updatePlayerESP()
	if not Settings.PlayerESP then
		clearPlayerESP()
		return
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character then
			local body = getBodyAimPart(plr.Character)
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")

			if body and hum and hum.Health > 0 then
				local bill = body:FindFirstChild("HamoPlayerESP")
				if not bill then
					bill = Instance.new("BillboardGui")
					bill.Name = "HamoPlayerESP"
					bill.Adornee = body
					bill.Size = UDim2.new(0, 220, 0, 40)
					bill.StudsOffset = Vector3.new(0, 2.7, 0)
					bill.AlwaysOnTop = true
					bill.Parent = body

					local lbl = Instance.new("TextLabel")
					lbl.Name = "Label"
					lbl.Size = UDim2.new(1, 0, 1, 0)
					lbl.BackgroundTransparency = 1
					lbl.TextStrokeTransparency = 0.2
					lbl.TextSize = 13
					lbl.Parent = bill
				end

				local lbl = bill:FindFirstChild("Label")
				if lbl then
					lbl.Font = getFont()
					lbl.TextColor3 = getTeamColor(plr)
					local dist = getDistance(body.Position)
					lbl.Text = string.format("👁 >[ %s | %dm ]", plr.Name, dist)
				end
			elseif body and body:FindFirstChild("HamoPlayerESP") then
				body.HamoPlayerESP:Destroy()
			end
		end
	end
end

local blockedWords = {
	"dealer", "gacha", "shop", "random", "vendor", "npc", "quest", "raid",
	"mastery", "awakening", "title", "boat", "ship", "island", "boss",
	"arena", "door", "tree", "rock", "water", "ocean", "spawn", "mesh", "cylinder"
}

local function hasBlockedWord(text)
	local lower = " " .. string.lower(text or "") .. " "
	for _, w in ipairs(blockedWords) do
		if string.find(lower, " " .. w .. " ", 1, true) then return true end
	end
	return false
end

local function isInsideNPCOrShop(obj)
	local cur = obj
	while cur and cur ~= Workspace do
		local n = string.lower(cur.Name)
		if n == "npcs" or hasBlockedWord(n) then return true end
		if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(cur) then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function cleanFruitName(rawName)
	local name = tostring(rawName or "")
	name = name:gsub("%s*[Ff][Rr][Uu][Ii][Tt]%s*", " ")
	name = name:gsub("^%s+", ""):gsub("%s+$", "")
	return name
end

local function getSpawnedFruitEntry(obj)
	if not obj or not obj.Parent or isInsideNPCOrShop(obj) then return nil end

	local cur = obj
	while cur and cur ~= Workspace do
		if cur:IsA("Backpack") or Players:GetPlayerFromCharacter(cur) then return nil end
		cur = cur.Parent
	end

	if obj:IsA("Tool") then
		local handle = obj:FindFirstChild("Handle")
		if handle and handle:IsA("BasePart") and string.find(string.lower(obj.Name), "fruit", 1, true) then
			local clean = cleanFruitName(obj.Name)
			if clean ~= "" and not hasBlockedWord(clean) then
				return obj, handle, clean
			end
		end
	elseif obj:IsA("Model") then
		local raw = tostring(obj:GetAttribute("FruitName") or obj.Name)
		if string.find(string.lower(raw), "fruit", 1, true) or obj:GetAttribute("FruitName") ~= nil then
			if obj:FindFirstChildOfClass("Humanoid") then return nil end
			local anchor = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
			local clean = cleanFruitName(raw)
			if anchor and clean ~= "" and not hasBlockedWord(clean) then
				return obj, anchor, clean
			end
		end
	end
	return nil
end

local fruitTags = {}
local fruitConns = {}

local function clearFruitESP()
	for container, bill in pairs(fruitTags) do
		if bill and bill.Parent then bill:Destroy() end
		fruitTags[container] = nil
	end
end

local function attachFruitTag(container, anchor, cleanName)
	local bill = fruitTags[container]
	if not bill or not bill.Parent then
		bill = Instance.new("BillboardGui")
		bill.Name = "HamoFruitESP"
		bill.Size = UDim2.new(0, 160, 0, 30)
		bill.StudsOffset = Vector3.new(0, 2.3, 0)
		bill.AlwaysOnTop = true
		bill.Parent = container

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Label"
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(56, 218, 255)
		lbl.TextStrokeTransparency = 0.2
		lbl.TextSize = 15
		lbl.Parent = bill

		fruitTags[container] = bill
	end

	bill.Adornee = anchor
	local lbl = bill:FindFirstChild("Label")
	if lbl then
		lbl.Font = getFont()
		lbl.Text = "🍎 " .. cleanName
	end
end

local function initialFruitScan()
	if not Settings.FruitESP then return end
	local alive = {}
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("Tool") or obj:IsA("Model") then
			local container, anchor, cleanName = getSpawnedFruitEntry(obj)
			if container and anchor and cleanName then
				alive[container] = true
				attachFruitTag(container, anchor, cleanName)
			end
		end
	end
	for container, bill in pairs(fruitTags) do
		if not alive[container] then
			if bill and bill.Parent then bill:Destroy() end
			fruitTags[container] = nil
		end
	end
end

local function setFruitESP(enabled)
	Settings.FruitESP = enabled
	for _, conn in ipairs(fruitConns) do conn:Disconnect() end
	table.clear(fruitConns)

	if not enabled then
		clearFruitESP()
		return
	end

	table.insert(fruitConns, Workspace.DescendantAdded:Connect(function(obj)
		if obj:IsA("Tool") or obj:IsA("Model") then
			task.defer(function()
				if not Settings.FruitESP then return end
				local container, anchor, cleanName = getSpawnedFruitEntry(obj)
				if container and anchor and cleanName then
					attachFruitTag(container, anchor, cleanName)
				end
			end)
		end
	end))

	table.insert(fruitConns, Workspace.DescendantRemoving:Connect(function(obj)
		local bill = fruitTags[obj]
		if bill then
			if bill.Parent then bill:Destroy() end
			fruitTags[obj] = nil
		end
	end))

	task.spawn(initialFruitScan)
end

task.spawn(function()
	while task.wait(1.5) do
		if Settings.PlayerESP then updatePlayerESP() end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	local body = plr.Character and getBodyAimPart(plr.Character)
	if body and body:FindFirstChild("HamoPlayerESP") then
		body.HamoPlayerESP:Destroy()
	end
end)

local PALETTE = {
	VoidBg     = Color3.fromRGB(7, 6, 7),
	CardBg     = Color3.fromRGB(17, 12, 13),
	CardHover  = Color3.fromRGB(26, 15, 16),
	CardActive = Color3.fromRGB(40, 14, 16),
	HeaderBg   = Color3.fromRGB(12, 8, 9),
	Gold       = Color3.fromRGB(214, 32, 44),
	GoldBright = Color3.fromRGB(255, 92, 104),
	GoldDark   = Color3.fromRGB(52, 8, 12),
	Cyan       = Color3.fromRGB(255, 72, 86),
	CyanDim    = Color3.fromRGB(92, 18, 24),
	TextMain   = Color3.fromRGB(236, 226, 228),
	TextMuted  = Color3.fromRGB(160, 140, 144),
}

local THEMES = {
	{ name = "Blood",  base = Color3.fromRGB(214,32,44),  bright = Color3.fromRGB(255,92,104),  dark = Color3.fromRGB(52,8,12) },
	{ name = "Gold",   base = Color3.fromRGB(198,156,86), bright = Color3.fromRGB(238,204,132), dark = Color3.fromRGB(122,88,42) },
	{ name = "Cyan",   base = Color3.fromRGB(56,218,255), bright = Color3.fromRGB(170,240,255), dark = Color3.fromRGB(18,110,150) },
	{ name = "Red",    base = Color3.fromRGB(255,66,92),  bright = Color3.fromRGB(255,150,165), dark = Color3.fromRGB(140,22,42) },
	{ name = "Pink",   base = Color3.fromRGB(255,105,180),bright = Color3.fromRGB(255,180,215), dark = Color3.fromRGB(150,45,100) },
	{ name = "Purple", base = Color3.fromRGB(168,110,255),bright = Color3.fromRGB(215,185,255), dark = Color3.fromRGB(90,50,150) },
	{ name = "Blue",   base = Color3.fromRGB(80,140,255), bright = Color3.fromRGB(170,200,255), dark = Color3.fromRGB(40,80,160) },
	{ name = "Green",  base = Color3.fromRGB(80,220,130), bright = Color3.fromRGB(170,255,200), dark = Color3.fromRGB(35,120,70) },
	{ name = "Orange", base = Color3.fromRGB(255,150,60), bright = Color3.fromRGB(255,205,150), dark = Color3.fromRGB(150,80,25) },
	{ name = "White",  base = Color3.fromRGB(220,228,235),bright = Color3.fromRGB(255,255,255), dark = Color3.fromRGB(140,150,160) },
	{ name = "Yellow", base = Color3.fromRGB(255,225,70), bright = Color3.fromRGB(255,245,170), dark = Color3.fromRGB(160,135,30) },
}

local themeTargets = {}

local function addGoldFrame(inst, thickness, cornerRadius, transparency)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, cornerRadius or 8)
	corner.Parent = inst

	local stroke = Instance.new("UIStroke")
	stroke.Color = PALETTE.Gold
	stroke.Thickness = thickness or 1.6
	stroke.Transparency = transparency or 0.15
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = inst

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, PALETTE.GoldBright),
		ColorSequenceKeypoint.new(0.5, PALETTE.Gold),
		ColorSequenceKeypoint.new(1, PALETTE.GoldDark),
	})
	grad.Rotation = 90
	grad.Parent = stroke

	table.insert(themeTargets, { stroke = stroke, grad = grad })
	return stroke
end

local function pulse(inst, baseSize, peak, duration)
	if not inst or not inst.Parent then return end
	TweenService:Create(inst, TweenInfo.new(duration * 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = peak
	}):Play()
	task.delay(duration * 0.4, function()
		if inst and inst.Parent then
			TweenService:Create(inst, TweenInfo.new(duration * 0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = baseSize
			}):Play()
		end
	end)
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HamoHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- ==== Small target circle on enemy (replaces line) ====
local TargetCircle = Instance.new("Frame")
TargetCircle.Name = "HamoTargetCircle"
TargetCircle.AnchorPoint = Vector2.new(0.5, 0.5)
TargetCircle.BackgroundTransparency = 1
TargetCircle.Size = UDim2.new(0, 18, 0, 18)
TargetCircle.Visible = false
TargetCircle.ZIndex = 999
TargetCircle.Active = false
TargetCircle.Parent = ScreenGui
Instance.new("UICorner", TargetCircle).CornerRadius = UDim.new(1, 0)

local tcStroke = Instance.new("UIStroke")
tcStroke.Color = Color3.fromRGB(255, 255, 0)
tcStroke.Thickness = 2
tcStroke.Transparency = 0
tcStroke.Parent = TargetCircle

local tcDot = Instance.new("Frame")
tcDot.Size = UDim2.new(0, 4, 0, 4)
tcDot.AnchorPoint = Vector2.new(0.5, 0.5)
tcDot.Position = UDim2.new(0.5, 0, 0.5, 0)
tcDot.BackgroundColor3 = Color3.fromRGB(255, 255, 0)
tcDot.BorderSizePixel = 0
tcDot.ZIndex = 1000
tcDot.Parent = TargetCircle
Instance.new("UICorner", tcDot).CornerRadius = UDim.new(1, 0)

local function updateTargetCircle()
	if not isZezAimActive() or not currentTargetPart or not currentTargetPart.Parent then
		TargetCircle.Visible = false
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		TargetCircle.Visible = false
		return
	end
	local screenPos, onScreen = cam:WorldToViewportPoint(currentTargetPart.Position)
	if not onScreen then
		TargetCircle.Visible = false
		return
	end
	TargetCircle.Visible = true
	TargetCircle.Position = UDim2.new(0, screenPos.X, 0, screenPos.Y)
end

RunService.RenderStepped:Connect(updateTargetCircle)

local ToggleSquare = Instance.new("ImageButton")
ToggleSquare.Name = "HamoToggleIcon"
ToggleSquare.Size = UDim2.new(0, 64, 0, 64)
ToggleSquare.Position = UDim2.new(0, 14, 0.34, 0)
ToggleSquare.BackgroundColor3 = PALETTE.VoidBg
ToggleSquare.Image = ICON_ASSET_ID
ToggleSquare.ImageTransparency = (ICON_ASSET_ID == "rbxassetid://0") and 1 or 0
ToggleSquare.ScaleType = Enum.ScaleType.Crop
ToggleSquare.Active = true
ToggleSquare.Parent = ScreenGui
addGoldFrame(ToggleSquare, 2, 10, 0.05)

local ToggleLabel = Instance.new("TextLabel")
ToggleLabel.Size = UDim2.new(1, -6, 1, -6)
ToggleLabel.Position = UDim2.new(0, 3, 0, 3)
ToggleLabel.BackgroundTransparency = 1
ToggleLabel.TextColor3 = PALETTE.GoldBright
ToggleLabel.Font = Enum.Font.GothamBlack
ToggleLabel.TextSize = 12
ToggleLabel.Text = "hamo👻"
ToggleLabel.TextStrokeTransparency = 0.3
ToggleLabel.TextStrokeColor3 = PALETTE.Cyan
ToggleLabel.Visible = (ICON_ASSET_ID == "rbxassetid://0")
ToggleLabel.Parent = ToggleSquare

-- ==== Smaller menu ====
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 340, 0, 410)
MainFrame.Position = UDim2.new(0, 90, 0.14, 0)
MainFrame.BackgroundColor3 = PALETTE.VoidBg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui
addGoldFrame(MainFrame, 2.2, 12, 0.08)
makeDraggable(MainFrame, nil, 8)

local BgMap = Instance.new("ImageLabel")
BgMap.Size = UDim2.new(1, 0, 1, 0)
BgMap.BackgroundTransparency = 1
BgMap.Image = BG_MAP_ASSET_ID
BgMap.ImageTransparency = 0.72
BgMap.ScaleType = Enum.ScaleType.Crop
BgMap.ZIndex = 0
BgMap.Parent = MainFrame

local mainScale = Instance.new("UIScale")
mainScale.Scale = 0.75
mainScale.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, -20, 0, 48)
Header.Position = UDim2.new(0, 10, 0, 8)
Header.BackgroundColor3 = PALETTE.HeaderBg
Header.ZIndex = 2
Header.Parent = MainFrame
addGoldFrame(Header, 1.8, 9, 0.1)
makeDraggable(Header, nil, 8, MainFrame)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -78, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = PALETTE.GoldBright
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 15
Title.Text = "👻 " .. getText("Title")
Title.ZIndex = 3
Title.Parent = Header

local LangBtn = Instance.new("TextButton")
LangBtn.Size = UDim2.new(0, 58, 0, 32)
LangBtn.Position = UDim2.new(1, -68, 0.5, -16)
LangBtn.BackgroundColor3 = PALETTE.CyanDim
LangBtn.TextColor3 = PALETTE.Cyan
LangBtn.Font = Enum.Font.GothamBold
LangBtn.TextSize = 11
LangBtn.Text = "FONT"
LangBtn.ZIndex = 3
LangBtn.Parent = Header
addGoldFrame(LangBtn, 1.2, 7, 0.25)

local AccentLine = Instance.new("Frame")
AccentLine.Size = UDim2.new(1, -20, 0, 2)
AccentLine.Position = UDim2.new(0, 10, 0, 58)
AccentLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
AccentLine.BorderSizePixel = 0
AccentLine.ZIndex = 2
AccentLine.Parent = MainFrame
Instance.new("UICorner", AccentLine).CornerRadius = UDim.new(1, 0)
local accentGrad = Instance.new("UIGradient")
accentGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, PALETTE.Gold),
	ColorSequenceKeypoint.new(0.5, PALETTE.Cyan),
	ColorSequenceKeypoint.new(1, PALETTE.Gold),
})
accentGrad.Parent = AccentLine
task.spawn(function()
	while AccentLine.Parent do
		accentGrad.Rotation = (accentGrad.Rotation + 1) % 360
		task.wait(0.03)
	end
end)

local ColorBar = Instance.new("Frame")
ColorBar.Name = "ColorBar"
ColorBar.Size = UDim2.new(1, -20, 0, 18)
ColorBar.Position = UDim2.new(0, 10, 0, 62)
ColorBar.BackgroundTransparency = 1
ColorBar.ZIndex = 3
ColorBar.Parent = MainFrame

local sliderKnob = nil
local qTitle = nil

local function applyTheme(theme)
	PALETTE.Gold = theme.base
	PALETTE.GoldBright = theme.bright
	PALETTE.GoldDark = theme.dark
	for _, t in ipairs(themeTargets) do
		if t.stroke and t.stroke.Parent then
			t.stroke.Color = theme.base
			if t.grad and t.grad.Parent then
				t.grad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, theme.bright),
					ColorSequenceKeypoint.new(0.5, theme.base),
					ColorSequenceKeypoint.new(1, theme.dark),
				})
			end
		end
	end
	accentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.base),
		ColorSequenceKeypoint.new(0.5, PALETTE.Cyan),
		ColorSequenceKeypoint.new(1, theme.base),
	})
	Title.TextColor3 = theme.bright
	ToggleLabel.TextColor3 = theme.bright
	if qTitle and qTitle.Parent then
		qTitle.TextColor3 = theme.bright
	end
	if sliderKnob and sliderKnob.Parent then
		sliderKnob.BackgroundColor3 = theme.bright
	end
end

local dotButtons = {}
for i, theme in ipairs(THEMES) do
	local dot = Instance.new("TextButton")
	dot.Size = UDim2.new(0, 16, 0, 16)
	dot.Position = UDim2.new(0, (i - 1) * 20, 0.5, -8)
	dot.BackgroundColor3 = theme.base
	dot.Text = ""
	dot.AutoButtonColor = false
	dot.ZIndex = 4
	dot.Parent = ColorBar
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local st = Instance.new("UIStroke")
	st.Color = theme.bright
	st.Thickness = (i == 1) and 1.8 or 1.2
	st.Transparency = (i == 1) and 0 or 0.5
	st.Parent = dot

	table.insert(dotButtons, { dot = dot, stroke = st, theme = theme })

	dot.MouseButton1Click:Connect(function()
		applyTheme(theme)
		pulse(dot, UDim2.new(0, 16, 0, 16), UDim2.new(0, 22, 0, 22), 0.18)
		for _, d in ipairs(dotButtons) do
			d.stroke.Transparency = (d.theme == theme) and 0 or 0.5
			d.stroke.Thickness = (d.theme == theme) and 1.8 or 1.2
		end
	end)
end

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 30)
TabBar.Position = UDim2.new(0, 10, 0, 84)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 2
TabBar.Parent = MainFrame

local function makeTabBtn(text, xScale, widthScale)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(widthScale, -4, 1, 0)
	b.Position = UDim2.new(xScale, 2, 0, 0)
	b.BackgroundColor3 = PALETTE.CardBg
	b.TextColor3 = PALETTE.TextMuted
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Text = text
	b.ZIndex = 3
	b.Parent = TabBar
	local st = addGoldFrame(b, 1.2, 7, 0.45)
	return b, st
end

local tabMainBtn, tabMainStroke = makeTabBtn(getText("TabMain"), 0, 0.34)
local tabAtkBtn, tabAtkStroke   = makeTabBtn(getText("TabAttack"), 0.34, 0.33)
local tabSeaBtn, tabSeaStroke   = makeTabBtn(getText("TabSea"), 0.67, 0.33)

local function makePage()
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -20, 1, -122)
	sf.Position = UDim2.new(0, 10, 0, 118)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 4
	sf.ScrollBarImageColor3 = PALETTE.Cyan
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.ZIndex = 2
	sf.Parent = MainFrame

	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 8)
	lay.Parent = sf

	lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sf.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 12)
	end)
	return sf
end

local mainPage = makePage()
local attackPage = makePage()
local seaPage = makePage()

local function refreshTabs()
	mainPage.Visible = (Settings.ActiveTab == "PVP")
	attackPage.Visible = (Settings.ActiveTab == "FAST_ATK")
	seaPage.Visible = (Settings.ActiveTab == "THE_SEA")

	local function paintTab(btn, st, active)
		btn.Font = getFont()
		btn.BackgroundColor3 = active and PALETTE.CardActive or PALETTE.CardBg
		btn.TextColor3 = active and PALETTE.Cyan or PALETTE.TextMuted
		st.Color = active and PALETTE.Cyan or PALETTE.Gold
		st.Transparency = active and 0.15 or 0.55
		if active then
			pulse(btn, btn.Size, UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset, 0, 32), 0.22)
		end
	end

	tabMainBtn.Text = getText("TabMain")
	tabAtkBtn.Text = getText("TabAttack")
	tabSeaBtn.Text = getText("TabSea")

	paintTab(tabMainBtn, tabMainStroke, Settings.ActiveTab == "PVP")
	paintTab(tabAtkBtn, tabAtkStroke, Settings.ActiveTab == "FAST_ATK")
	paintTab(tabSeaBtn, tabSeaStroke, Settings.ActiveTab == "THE_SEA")
end

tabMainBtn.MouseButton1Click:Connect(function() Settings.ActiveTab = "PVP"; refreshTabs() end)
tabAtkBtn.MouseButton1Click:Connect(function() Settings.ActiveTab = "FAST_ATK"; refreshTabs() end)
tabSeaBtn.MouseButton1Click:Connect(function() Settings.ActiveTab = "THE_SEA"; refreshTabs() end)

local QuickCamBox = Instance.new("TextButton")
QuickCamBox.Name = "HamoQuickAimBox"
QuickCamBox.Size = UDim2.new(0, 90, 0, 54)
QuickCamBox.Position = UDim2.new(0.84, 0, 0.36, 0)
QuickCamBox.BackgroundColor3 = PALETTE.VoidBg
QuickCamBox.Text = ""
QuickCamBox.AutoButtonColor = false
QuickCamBox.Visible = false
QuickCamBox.ZIndex = 30
QuickCamBox.Active = true
QuickCamBox.Parent = ScreenGui
local qcs = addGoldFrame(QuickCamBox, 1.6, 8, 0.15)

qTitle = Instance.new("TextLabel")
qTitle.Size = UDim2.new(1, -8, 0, 18)
qTitle.Position = UDim2.new(0, 4, 0, 5)
qTitle.BackgroundTransparency = 1
qTitle.TextColor3 = PALETTE.GoldBright
qTitle.TextSize = 10
qTitle.ZIndex = 31
qTitle.Parent = QuickCamBox

local qState = Instance.new("TextLabel")
qState.Size = UDim2.new(1, -8, 0, 18)
qState.Position = UDim2.new(0, 4, 0, 26)
qState.BackgroundTransparency = 1
qState.Font = Enum.Font.GothamBold
qState.TextSize = 10
qState.ZIndex = 31
qState.Parent = QuickCamBox

local function refreshQuickCamBox()
	QuickCamBox.Visible = Settings.AimbotShowBox
	qTitle.Font = getFont()
	qTitle.Text = "🎯 " .. getText("QuickAimTitle")
	local on = Settings.AimbotEnabled
	qState.Text = on and ("● " .. getText("On")) or ("○ " .. getText("Off"))
	qState.TextColor3 = on and PALETTE.Cyan or Color3.fromRGB(255, 75, 105)
	QuickCamBox.BackgroundColor3 = on and PALETTE.CardActive or Color3.fromRGB(26, 12, 16)
	qcs.Color = on and PALETTE.Cyan or Color3.fromRGB(255, 75, 105)
end

local refreshUIList = {}
local syncCamUI = nil

makeDraggable(QuickCamBox, function()
	Settings.AimbotEnabled = not Settings.AimbotEnabled
	refreshQuickCamBox()
	pulse(QuickCamBox, UDim2.new(0, 90, 0, 54), UDim2.new(0, 98, 0, 60), 0.2)
	if syncCamUI then syncCamUI() end
end, 5)

local isMenuOpen = false
local animBusy = false

local function setMenuVisible(open)
	if animBusy or isMenuOpen == open then return end
	animBusy = true
	isMenuOpen = open

	if open then
		MainFrame.Visible = true
		MainFrame.BackgroundTransparency = 0.75
		mainScale.Scale = 0.66

		TweenService:Create(mainScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 0.75 }):Play()
		TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
		task.delay(0.36, function() animBusy = false end)
	else
		TweenService:Create(mainScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.66 }):Play()
		local fade = TweenService:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0.9 })
		fade:Play()
		fade.Completed:Connect(function()
			if not isMenuOpen then MainFrame.Visible = false end
			animBusy = false
		end)
	end
end

makeDraggable(ToggleSquare, function()
	setMenuVisible(not isMenuOpen)
end, 6)

local function createPillSwitch(parent, initialState, onToggle)
	local pill = Instance.new("TextButton")
	pill.Size = UDim2.new(0, 56, 0, 24)
	pill.Position = UDim2.new(1, -66, 0.5, -12)
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.ZIndex = 4
	pill.Parent = parent
	addGoldFrame(pill, 1.2, 999, 0.25)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = PALETTE.TextMain
	knob.ZIndex = 5
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = initialState or false
	local function paintPill(v)
		state = v
		pill.BackgroundColor3 = v and PALETTE.Cyan or Color3.fromRGB(28, 36, 44)
		knob.BackgroundColor3 = v and Color3.fromRGB(240, 250, 255) or PALETTE.TextMain
		local targetPos = v and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = targetPos }):Play()
	end
	paintPill(state)

	pill.MouseButton1Click:Connect(function()
		state = not state
		paintPill(state)
		if onToggle then onToggle(state) end
	end)
	return paintPill
end

local function createToggleRow(parent, key, defaultVal, initialState, hasInput, onToggle, onInput, getter, customTextFn)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 40)
	row.BackgroundColor3 = PALETTE.CardBg
	row.ZIndex = 3
	row.Parent = parent
	addGoldFrame(row, 1.3, 8, 0.25)

	local inputOffset = hasInput and -142 or -76
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, inputOffset, 1, 0)
	btn.Position = UDim2.new(0, 10, 0, 0)
	btn.BackgroundTransparency = 1
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.TextColor3 = PALETTE.TextMain
	btn.TextSize = 12
	btn.ZIndex = 4
	btn.Parent = row

	local box = nil
	if hasInput then
		box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 58, 0, 24)
		box.Position = UDim2.new(1, -132, 0.5, -12)
		box.BackgroundColor3 = PALETTE.VoidBg
		box.TextColor3 = PALETTE.Cyan
		box.TextSize = 12
		box.Text = tostring(defaultVal)
		box.ClearTextOnFocus = false
		box.ZIndex = 4
		box.Parent = row
		addGoldFrame(box, 1, 6, 0.45)

		box.FocusLost:Connect(function()
			local num = tonumber(box.Text)
			if num and onInput then onInput(num) end
		end)
	end

	local state = initialState or false
	local paintPill = createPillSwitch(row, state, function(v)
		state = v
		onToggle(v)
		for _, fn in ipairs(refreshUIList) do fn() end
	end)

	local hovering = false
	local function paint()
		if getter then state = getter() end
		local label = getIcon(key) .. getText(key)
		btn.Font = getFont()
		btn.Text = customTextFn and customTextFn(label, state) or label
		btn.TextColor3 = state and PALETTE.Cyan or PALETTE.TextMain
		if state then
			row.BackgroundColor3 = PALETTE.CardActive
		elseif hovering then
			row.BackgroundColor3 = PALETTE.CardHover
		else
			row.BackgroundColor3 = PALETTE.CardBg
		end
		paintPill(state)
		if box then box.Font = getFont() end
	end

	btn.MouseEnter:Connect(function() hovering = true; paint() end)
	btn.MouseLeave:Connect(function() hovering = false; paint() end)

	btn.MouseButton1Click:Connect(function()
		state = not state
		onToggle(state)
		paint()
		pulse(row, UDim2.new(1, -4, 0, 40), UDim2.new(1, -4, 0, 44), 0.18)
	end)

	paint()
	table.insert(refreshUIList, paint)
	return paint, box
end

local function createPresetRow(parent, presets, getter, onSelect)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 30)
	row.BackgroundTransparency = 1
	row.ZIndex = 3
	row.Parent = parent

	local buttons = {}
	local count = #presets
	local gap = 6
	local totalGap = gap * (count - 1)

	for i, val in ipairs(presets) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1 / count, -totalGap / count, 1, 0)
		b.Position = UDim2.new((i - 1) / count, (i - 1) * (gap / count), 0, 0)
		b.BackgroundColor3 = PALETTE.CardBg
		b.TextColor3 = PALETTE.TextMuted
		b.Font = Enum.Font.Code
		b.TextSize = 12
		b.Text = "⚡ " .. tostring(val)
		b.ZIndex = 4
		b.Parent = row
		local st = addGoldFrame(b, 1, 7, 0.45)

		table.insert(buttons, { btn = b, stroke = st, value = val })

		b.MouseEnter:Connect(function()
			if getter() ~= val then
				TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = PALETTE.CardHover }):Play()
				TweenService:Create(st, TweenInfo.new(0.12), { Transparency = 0.1 }):Play()
			end
		end)
		b.MouseLeave:Connect(function()
			if getter() ~= val then
				TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = PALETTE.CardBg }):Play()
				TweenService:Create(st, TweenInfo.new(0.12), { Transparency = 0.45 }):Play()
			end
		end)

		b.MouseButton1Click:Connect(function()
			onSelect(val)
			pulse(b, b.Size, UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, 34), 0.16)
		end)
	end

	local function paintPresets()
		local cur = getter()
		for _, item in ipairs(buttons) do
			local active = (cur == item.value)
			item.btn.BackgroundColor3 = active and PALETTE.CardActive or PALETTE.CardBg
			item.btn.TextColor3 = active and PALETTE.Cyan or PALETTE.TextMuted
			item.stroke.Color = active and PALETTE.Cyan or PALETTE.Gold
			item.stroke.Transparency = active and 0.15 or 0.55
		end
	end

	paintPresets()
	table.insert(refreshUIList, paintPresets)
	return paintPresets
end

local function makeStepper(parent, labelText, onMinus, onPlus)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 34)
	row.BackgroundColor3 = PALETTE.CardBg
	row.ZIndex = 3
	row.Parent = parent
	addGoldFrame(row, 1.1, 8, 0.35)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -96, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = PALETTE.TextMain
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 4
	lbl.Parent = row

	local function smallBtn(txt, xOff)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 36, 0, 26)
		b.Position = UDim2.new(1, xOff, 0.5, -13)
		b.BackgroundColor3 = PALETTE.CyanDim
		b.TextColor3 = PALETTE.Cyan
		b.Font = Enum.Font.GothamBold
		b.TextSize = 15
		b.Text = txt
		b.ZIndex = 4
		b.Parent = row
		addGoldFrame(b, 1, 6, 0.35)

		b.MouseEnter:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.1), { BackgroundColor3 = Color3.fromRGB(120, 26, 34) }):Play()
		end)
		b.MouseLeave:Connect(function()
			TweenService:Create(b, TweenInfo.new(0.1), { BackgroundColor3 = PALETTE.CyanDim }):Play()
		end)
		return b
	end

	local minus = smallBtn("-", -82)
	local plus = smallBtn("+", -42)
	minus.MouseButton1Click:Connect(onMinus)
	plus.MouseButton1Click:Connect(onPlus)
	return lbl
end

local function restoreSpeed()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = 16 end
end

local function restoreJump()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = false
		hum.JumpHeight = 7.2
	end
end

local paintSpeedRow, speedBox
local paintJumpRow, jumpBox
local paintSpeedPresets, paintJumpPresets

local function syncSpeedValue(val)
	Settings.SpeedValue = val
	if speedBox then speedBox.Text = tostring(val) end
	if paintSpeedRow then paintSpeedRow() end
	if paintSpeedPresets then paintSpeedPresets() end
end

local function syncJumpValue(val)
	Settings.JumpValue = val
	if jumpBox then jumpBox.Text = tostring(val) end
	if paintJumpRow then paintJumpRow() end
	if paintJumpPresets then paintJumpPresets() end
end

paintSpeedRow, speedBox = createToggleRow(mainPage, "Speed", Settings.SpeedValue, Settings.SpeedEnabled, true,
	function(v)
		Settings.SpeedEnabled = v
		if not v then restoreSpeed() end
	end,
	function(n)
		if ALLOWED_SPEEDS[n] then syncSpeedValue(n)
		elseif speedBox then speedBox.Text = tostring(Settings.SpeedValue) end
	end)

paintSpeedPresets = createPresetRow(mainPage, SPEED_PRESETS,
	function() return Settings.SpeedValue end,
	function(val)
		Settings.SpeedEnabled = true
		syncSpeedValue(val)
	end)

paintJumpRow, jumpBox = createToggleRow(mainPage, "Jump", Settings.JumpValue, Settings.JumpEnabled, true,
	function(v)
		Settings.JumpEnabled = v
		if not v then restoreJump() end
	end,
	function(n)
		if ALLOWED_JUMPS[n] then syncJumpValue(n)
		elseif jumpBox then jumpBox.Text = tostring(Settings.JumpValue) end
	end)

paintJumpPresets = createPresetRow(mainPage, JUMP_PRESETS,
	function() return Settings.JumpValue end,
	function(val)
		Settings.JumpEnabled = true
		syncJumpValue(val)
	end)

createToggleRow(mainPage, "PlayerESP", nil, Settings.PlayerESP, false, function(v) Settings.PlayerESP = v; updatePlayerESP() end)
createToggleRow(mainPage, "FruitESP", nil, Settings.FruitESP, false, function(v) setFruitESP(v) end)
createToggleRow(mainPage, "WaterWalk", nil, Settings.WaterWalk, false, function(v) Settings.WaterWalk = v end)

createToggleRow(mainPage, "AntiLag", nil, Settings.AntiLagUsed, false, function(v)
	if v then applyAntiLag() else Settings.AntiLagUsed = false end
end, nil, function() return Settings.AntiLagUsed end, function(label, state)
	return state and getText("AntiLagDone") or label
end)

local paintAimHubRow = createToggleRow(mainPage, "Aimbot", nil, Settings.AimbotShowBox, false, function(v)
	Settings.AimbotShowBox = v
	if v then Settings.AimbotEnabled = true else Settings.AimbotEnabled = false end
	refreshQuickCamBox()
end, nil, function() return Settings.AimbotShowBox end)

local aimDistLbl
aimDistLbl = makeStepper(mainPage, "🎯 Aim Dist: " .. Settings.MaxAimDist,
	function()
		Settings.MaxAimDist = math.max(50, Settings.MaxAimDist - 50)
		aimDistLbl.Text = "🎯 Aim Dist: " .. Settings.MaxAimDist
	end,
	function()
		Settings.MaxAimDist = math.min(1500, Settings.MaxAimDist + 50)
		aimDistLbl.Text = "🎯 Aim Dist: " .. Settings.MaxAimDist
	end)

syncCamUI = function()
	paintAimHubRow()
	refreshQuickCamBox()
	for _, fn in ipairs(refreshUIList) do fn() end
end

local atkInfo = Instance.new("TextLabel")
atkInfo.Size = UDim2.new(1, -4, 0, 24)
atkInfo.BackgroundTransparency = 1
atkInfo.Text = getText("AttackInfo")
atkInfo.TextColor3 = PALETTE.Cyan
atkInfo.Font = Enum.Font.Code
atkInfo.TextSize = 11
atkInfo.TextXAlignment = Enum.TextXAlignment.Center
atkInfo.ZIndex = 3
atkInfo.Parent = attackPage
table.insert(refreshUIList, function()
	atkInfo.Text = getText("AttackInfo")
end)

createToggleRow(attackPage, "FastAttack", nil, Settings.FastAttack, false, function(v) Settings.FastAttack = v end)
createToggleRow(attackPage, "MultiTarget", nil, Settings.MultiTarget, false, function(v) Settings.MultiTarget = v end)
createToggleRow(attackPage, "AutoProximity", nil, Settings.AutoProximity, false, function(v) Settings.AutoProximity = v end)
createToggleRow(attackPage, "AutoFace", nil, Settings.AutoFace, false, function(v) Settings.AutoFace = v end)

local delayLbl
delayLbl = makeStepper(attackPage, string.format("⚔ Delay: %.2fs", Settings.AttackDelay),
	function()
		Settings.AttackDelay = math.max(0.02, tonumber(string.format("%.2f", Settings.AttackDelay - 0.02)))
		delayLbl.Text = string.format("⚔ Delay: %.2fs", Settings.Attack

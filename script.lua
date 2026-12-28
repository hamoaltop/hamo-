local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local TS = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer
local Cam = WS.CurrentCamera
local vim = nil
pcall(function() vim = game:GetService("VirtualInputManager") end)

local MAX_BOAT_SPEED = 500
local SPEED_PRESETS = { 100, 200, 300 }
local JUMP_PRESETS = { 100, 200, 300 }
local ALLOWED_SPEEDS = { [100] = true, [200] = true, [300] = true }
local ALLOWED_JUMPS = { [100] = true, [200] = true, [300] = true }
local ICON_ASSET_ID = "rbxassetid://0"
local BG_MAP_ASSET_ID = "rbxassetid://0"

local S = {
	SpeedOn = false, SpeedVal = 100,
	JumpOn = false, JumpVal = 100,
	Water = true, ESP = false, FruitESP = false,
	AimBox = false, AimOn = false, AimDist = 800,
	FastAtk = false, Multi = true, Prox = true, Face = false,
	Delay = 0.06, Range = 75, MaxT = 12,
	BoatOn = false, BoatSpd = 120, AntiLag = false,
	Tab = "PVP"
}

local TXT = {
	Speed = "SPEED", Jump = "JUMP", PlayerESP = "ESP_PLAYERS",
	FruitESP = "ESP_FRUITS", WaterWalk = "WATER_WALK", AntiLag = "ANTI_LAG",
	Aimbot = "AIMBOT", TabMain = "PVP", TabAttack = "FAST ATK", TabSea = "THE SEA",
	FastAttack = "FAST_ATTACK", MultiTarget = "MULTI_TARGET",
	AutoProximity = "AUTO_PROX", AutoFace = "AUTO_FACE_NPC", BoatSpeed = "BOAT_SPEED",
	AntiLagDone = "[OK] ANTI_LAG_ACTIVE", On = "ON", Off = "OFF",
	AttackInfo = "Swords & Guns only - Fruits excluded", Title = "HAMO"
}

local P = {
	Void = Color3.fromRGB(7, 6, 7),
	Card = Color3.fromRGB(17, 12, 13),
	Hover = Color3.fromRGB(26, 15, 16),
	Active = Color3.fromRGB(40, 14, 16),
	Head = Color3.fromRGB(12, 8, 9),
	Main = Color3.fromRGB(214, 32, 44),
	Bright = Color3.fromRGB(255, 92, 104),
	Dark = Color3.fromRGB(52, 8, 12),
	Cyan = Color3.fromRGB(255, 72, 86),
	Dim = Color3.fromRGB(92, 18, 24),
	Txt = Color3.fromRGB(236, 226, 228),
	Muted = Color3.fromRGB(160, 140, 144)
}

local THEMES = {
	{ b = Color3.fromRGB(214,32,44), br = Color3.fromRGB(255,92,104), d = Color3.fromRGB(52,8,12) },
	{ b = Color3.fromRGB(198,156,86), br = Color3.fromRGB(238,204,132), d = Color3.fromRGB(122,88,42) },
	{ b = Color3.fromRGB(56,218,255), br = Color3.fromRGB(170,240,255), d = Color3.fromRGB(18,110,150) },
	{ b = Color3.fromRGB(255,66,92), br = Color3.fromRGB(255,150,165), d = Color3.fromRGB(140,22,42) },
	{ b = Color3.fromRGB(255,105,180), br = Color3.fromRGB(255,180,215), d = Color3.fromRGB(150,45,100) },
	{ b = Color3.fromRGB(168,110,255), br = Color3.fromRGB(215,185,255), d = Color3.fromRGB(90,50,150) },
	{ b = Color3.fromRGB(80,140,255), br = Color3.fromRGB(170,200,255), d = Color3.fromRGB(40,80,160) },
	{ b = Color3.fromRGB(80,220,130), br = Color3.fromRGB(170,255,200), d = Color3.fromRGB(35,120,70) },
	{ b = Color3.fromRGB(255,150,60), br = Color3.fromRGB(255,205,150), d = Color3.fromRGB(150,80,25) },
	{ b = Color3.fromRGB(220,228,235), br = Color3.fromRGB(255,255,255), d = Color3.fromRGB(140,150,160) },
	{ b = Color3.fromRGB(255,225,70), br = Color3.fromRGB(255,245,170), d = Color3.fromRGB(160,135,30) }
}

local parentGui = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
if parentGui:FindFirstChild("HamoHubGui") then
	parentGui.HamoHubGui:Destroy()
end

local themeTargets = {}

local function addFrame(inst, thickness, radius, trans)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = inst
	local s = Instance.new("UIStroke")
	s.Color = P.Main
	s.Thickness = thickness or 1.4
	s.Transparency = trans or 0.15
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, P.Bright),
		ColorSequenceKeypoint.new(0.5, P.Main),
		ColorSequenceKeypoint.new(1, P.Dark)
	})
	g.Parent = s
	table.insert(themeTargets, { s = s, g = g })
	return s
end

local function pulse(inst, base, peak, dur)
	if not inst or not inst.Parent then return end
	TS:Create(inst, TweenInfo.new(dur * 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = peak }):Play()
	task.delay(dur * 0.4, function()
		if inst and inst.Parent then
			TS:Create(inst, TweenInfo.new(dur * 0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = base }):Play()
		end
	end)
end

local function drag(obj, moveTarget, click, threshold)
	threshold = threshold or 6
	local target = moveTarget or obj
	local dragging, moved = false, false
	local dragStart, startPos = Vector2.zero, UDim2.new()
	local conns = {}
	local function stop()
		dragging = false
		for _, c in ipairs(conns) do c:Disconnect() end
		table.clear(conns)
	end
	obj.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1
			and input.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging, moved = true, false
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		startPos = target.Position
		table.insert(conns, UIS.InputChanged:Connect(function(ch)
			if not dragging then return end
			if ch.UserInputType ~= Enum.UserInputType.MouseMovement
				and ch.UserInputType ~= Enum.UserInputType.Touch then return end
			local d = Vector2.new(ch.Position.X, ch.Position.Y) - dragStart
			if d.Magnitude > threshold then moved = true end
			if moved then
				target.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + d.X,
					startPos.Y.Scale, startPos.Y.Offset + d.Y
				)
			end
		end))
		table.insert(conns, UIS.InputEnded:Connect(function(en)
			if en.UserInputType ~= Enum.UserInputType.MouseButton1
				and en.UserInputType ~= Enum.UserInputType.Touch then return end
			local wasClick = not moved
			stop()
			if wasClick and click then click() end
		end))
	end)
end

-- ===== WATER =====
local WATER_Y, WATER_T, WATER_S = -1.8, 12, 60
local waterPart = Instance.new("Part")
waterPart.Name = "HamoWaterPlatform"
waterPart.Anchored = true
waterPart.CanCollide = true
waterPart.Transparency = 1
waterPart.Size = Vector3.new(WATER_S, WATER_T, WATER_S)
waterPart.Position = Vector3.new(0, -500, 0)
waterPart.Parent = WS

Run.Heartbeat:Connect(function()
	Cam = WS.CurrentCamera
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not S.Water or not root then
		waterPart.CanCollide = false
		waterPart.Position = Vector3.new(0, -500, 0)
		return
	end
	if root.Position.Y > WATER_Y + 0.5 then
		waterPart.CanCollide = true
		waterPart.Position = Vector3.new(root.Position.X, WATER_Y - WATER_T / 2, root.Position.Z)
	else
		waterPart.CanCollide = false
		waterPart.Position = Vector3.new(0, -500, 0)
	end
end)

local function getBodyPart(character)
	if not character then return nil end
	return character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("HumanoidRootPart")
		or character:FindFirstChild("Head")
end

local function isFruitTool(tool)
	if not tool then return false end
	local tt = tool:GetAttribute("ToolType")
	if typeof(tt) == "string" then
		local low = string.lower(tt)
		if string.find(low, "fruit", 1, true) then return true end
		if low == "sword" or low == "gun" then return false end
	end
	if tool:GetAttribute("FruitName") ~= nil then return true end
	return string.find(string.lower(tool.Name or ""), "fruit", 1, true) ~= nil
end

local function isAlly(plr)
	if plr == LP then return true end
	local ok, res = pcall(function()
		local attrs = { "Crew", "CrewID", "CrewId", "Guild", "Clan", "Faction", "TeamName" }
		for _, a in ipairs(attrs) do
			local v1, v2 = LP:GetAttribute(a), plr:GetAttribute(a)
			if v1 ~= nil and v2 ~= nil and v1 ~= "" and v1 == v2 then
				return true
			end
		end
		if plr:GetAttribute("Ally") == true or LP:GetAttribute("Ally") == true then
			return true
		end
		if LP.Team and plr.Team and LP.Team == plr.Team then
			local tn = string.lower(LP.Team.Name or "")
			if tn ~= "pirates" and tn ~= "marines" then
				return true
			end
		end
		return false
	end)
	return ok and res or false
end

local currentTargetPart = nil

local function aimActive()
	return S.AimBox and S.AimOn
end

local function getClosestTarget()
	local myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end
	local closest, best = nil, S.AimDist
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character and not isAlly(plr) then
			local hum = plr.Character:FindFirstChildOfClass("Humanoid")
			local part = plr.Character:FindFirstChild("Head")
				or plr.Character:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and part then
				local d = (myRoot.Position - part.Position).Magnitude
				if d < best then
					best = d
					closest = part
				end
			end
		end
	end
	return closest
end

local lastScan = 0
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

Run.RenderStepped:Connect(function()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	Cam = WS.CurrentCamera
	if hum and root then
		if S.SpeedOn then
			local desired = ALLOWED_SPEEDS[S.SpeedVal] and S.SpeedVal or 100
			rayParams.FilterDescendantsInstances = { char, waterPart }
			local dir = hum.MoveDirection
			local blocked = false
			if dir.Magnitude > 0.05 then
				local hit = WS:Raycast(root.Position, dir.Unit * 2.5, rayParams)
				if hit and hit.Distance < 1.9 then blocked = true end
			end
			if blocked then
				hum.WalkSpeed = 16
				local v = root.AssemblyLinearVelocity
				root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
			else
				hum.WalkSpeed = desired
			end
		end
		if S.JumpOn then
			local jmp = ALLOWED_JUMPS[S.JumpVal] and S.JumpVal or 100
			hum.UseJumpPower = true
			hum.JumpPower = jmp
		end
	end
	if os.clock() - lastScan > 0.08 then
		lastScan = os.clock()
		currentTargetPart = getClosestTarget()
	end
	if currentTargetPart and not currentTargetPart.Parent then
		currentTargetPart = nil
	end
end)

-- ===== SILENT AIM =====
pcall(function()
	local function isNoise(self)
		local n = self.Name
		return string.find(n, "Analytics", 1, true)
			or string.find(n, "HumanoidActivity", 1, true)
			or string.find(n, "Ping", 1, true)
			or string.find(n, "Telemetry", 1, true)
			or n == "Location"
	end
	if hookmetamethod and getnamecallmethod then
		local old
		old = hookmetamethod(game, "__namecall", function(self, ...)
			local m = getnamecallmethod()
			if aimActive() and currentTargetPart and currentTargetPart.Parent then
				local pos = currentTargetPart.Position
				if (m == "FireServer" or m == "InvokeServer") and not isNoise(self) then
					local args = { ... }
					local cam = WS.CurrentCamera
					local mod = false
					for i = 1, #args do
						local v = args[i]
						local t = typeof(v)
						if t == "CFrame" then
							args[i] = CFrame.new(v.Position, pos)
							mod = true
						elseif t == "Vector3" then
							if cam and v.Magnitude > 0.5 and v.Magnitude < 1.5 then
								args[i] = (pos - cam.CFrame.Position).Unit
								mod = true
							elseif v.Magnitude > 5 then
								args[i] = pos
								mod = true
							end
						end
					end
					if mod then
						return old(self, table.unpack(args))
					end
				end
			end
			return old(self, ...)
		end)
	end
end)

-- ===== FAST ATTACK =====
local lastAttack, targetIndex = 0, 0
local function getEnemyTargets(origin)
	local out = {}
	local enemies = WS:FindFirstChild("Enemies")
	if not enemies then return out end
	for _, m in ipairs(enemies:GetChildren()) do
		local hum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if hum and hrp and hum.Health > 0 then
			local d = (hrp.Position - origin).Magnitude
			if d <= S.Range then
				table.insert(out, { model = m, part = hrp, dist = d })
			end
		end
	end
	table.sort(out, function(a, b) return a.dist < b.dist end)
	if #out > S.MaxT then
		local t = {}
		for i = 1, S.MaxT do t[i] = out[i] end
		return t
	end
	return out
end

local function clickTool(tool)
	if not UIS.TouchEnabled then
		if type(mouse1click) == "function" then pcall(mouse1click) end
		if vim then
			pcall(function()
				local vp = (Cam and Cam.ViewportSize) or Vector2.new(800, 600)
				vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, true, game, 1)
				vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, false, game, 1)
			end)
		end
	end
	if tool then pcall(function() tool:Activate() end) end
end

local function doAttack(targets, tool)
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or #targets == 0 then return end
	targetIndex = (targetIndex % #targets) + 1
	local focus = S.Multi and targets[targetIndex] or targets[1]
	if S.Face and focus and focus.part then
		local look = Vector3.new(focus.part.Position.X, root.Position.Y, focus.part.Position.Z)
		root.CFrame = CFrame.lookAt(root.Position, look)
	end
	local net = RS:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	if net then
		local regAtk = net:FindFirstChild("RE/RegisterAttack")
		local regHit = net:FindFirstChild("RE/RegisterHit")
		if regAtk then pcall(function() regAtk:FireServer(0) end) end
		if regHit then
			local parts = {}
			for _, e in ipairs(targets) do table.insert(parts, { e.model, e.part }) end
			if S.Multi then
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

-- ===== BOAT =====
local function findBoat(character)
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local seat = hum and hum.SeatPart
	if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
		return seat, seat:FindFirstAncestorOfClass("Model")
	end
	if not root then return nil, nil end
	local boats = WS:FindFirstChild("Boats")
	if boats then
		for _, m in ipairs(boats:GetChildren()) do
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
	if not S.BoatOn then return end
	local seat, boat = findBoat(character)
	if not seat then return end
	local cap = math.clamp(S.BoatSpd, 0, MAX_BOAT_SPEED)
	if seat:IsA("VehicleSeat") then
		seat.MaxSpeed = cap
		local thr = (seat.ThrottleFloat ~= 0 and seat.ThrottleFloat) or seat.Throttle
		if math.abs(thr) > 0.05 then
			local look = seat.CFrame.LookVector
			local dir = Vector3.new(look.X, 0, look.Z)
			if dir.Magnitude > 0.001 then
				dir = dir.Unit * thr
				local tv = Vector3.new(dir.X * cap, seat.AssemblyLinearVelocity.Y, dir.Z * cap)
				seat.AssemblyLinearVelocity = seat.AssemblyLinearVelocity:Lerp(tv, 0.35)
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

Run.Heartbeat:Connect(function()
	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not hum or hum.Health <= 0 then return end
	pcall(updateBoat, char)
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return end
	if isFruitTool(tool) then return end
	local targets = getEnemyTargets(root.Position)
	if not ((S.FastAtk or S.Prox) and #targets > 0) then return end
	local now = os.clock()
	if now - lastAttack >= S.Delay then
		lastAttack = now
		pcall(doAttack, targets, tool)
	end
end)

local function applyAntiLag()
	if S.AntiLag then return end
	S.AntiLag = true
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
	for _, v in ipairs(WS:GetDescendants()) do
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

-- ===== ESP =====
local function getDist(pos)
	local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not root or not pos then return 0 end
	return math.floor((root.Position - pos).Magnitude)
end

local function teamColor(plr)
	if isAlly(plr) then return Color3.fromRGB(56, 218, 255) end
	local tn = plr.Team and string.lower(plr.Team.Name) or ""
	if string.find(tn, "marine", 1, true) then
		return Color3.fromRGB(56, 218, 255)
	end
	return Color3.fromRGB(255, 42, 85)
end

local function clearESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		local body = plr.Character and getBodyPart(plr.Character)
		local e = body and body:FindFirstChild("HamoPlayerESP")
		if e then e:Destroy() end
	end
end

local function updateESP()
	if not S.ESP then clearESP(); return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			local body = getBodyPart(plr.Character)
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
					lbl.Font = Enum.Font.Code
					lbl.TextColor3 = teamColor(plr)
					lbl.Text = string.format("[ %s | %dm ]", plr.Name, getDist(body.Position))
				end
			elseif body and body:FindFirstChild("HamoPlayerESP") then
				body.HamoPlayerESP:Destroy()
			end
		end
	end
end

-- ===== FRUIT ESP =====
local blockedWords = {
	"dealer","gacha","shop","random","vendor","npc","quest","raid",
	"mastery","awakening","title","boat","ship","island","boss",
	"arena","door","tree","rock","water","ocean","spawn","mesh","cylinder"
}
local function hasBlocked(txt)
	local l = " " .. string.lower(txt or "") .. " "
	for _, w in ipairs(blockedWords) do
		if string.find(l, " " .. w .. " ", 1, true) then return true end
	end
	return false
end

local function insideNPC(obj)
	local cur = obj
	while cur and cur ~= WS do
		local n = string.lower(cur.Name)
		if n == "npcs" or hasBlocked(n) then return true end
		if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid")
			and not Players:GetPlayerFromCharacter(cur) then return true end
		cur = cur.Parent
	end
	return false
end

local function cleanFruit(raw)
	local name = tostring(raw or "")
	name = name:gsub("%s*[Ff][Rr][Uu][Ii][Tt]%s*", " ")
	name = name:gsub("^%s+", ""):gsub("%s+$", "")
	return name
end

local function getFruitEntry(obj)
	if not obj or not obj.Parent or insideNPC(obj) then return nil end
	local cur = obj
	while cur and cur ~= WS do
		if cur:IsA("Backpack") or Players:GetPlayerFromCharacter(cur) then return nil end
		cur = cur.Parent
	end
	if obj:IsA("Tool") then
		local h = obj:FindFirstChild("Handle")
		if h and h:IsA("BasePart") and string.find(string.lower(obj.Name), "fruit", 1, true) then
			local c = cleanFruit(obj.Name)
			if c ~= "" and not hasBlocked(c) then return obj, h, c end
		end
	elseif obj:IsA("Model") then
		local raw = tostring(obj:GetAttribute("FruitName") or obj.Name)
		if string.find(string.lower(raw), "fruit", 1, true) or obj:GetAttribute("FruitName") ~= nil then
			if obj:FindFirstChildOfClass("Humanoid") then return nil end
			local a = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
			local c = cleanFruit(raw)
			if a and c ~= "" and not hasBlocked(c) then return obj, a, c end
		end
	end
	return nil
end

local fruitTags, fruitConns = {}, {}

local function clearFruitESP()
	for k, b in pairs(fruitTags) do
		if b and b.Parent then b:Destroy() end
		fruitTags[k] = nil
	end
end

local function attachFruit(container, anchor, name)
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
		lbl.Font = Enum.Font.Code
		lbl.Text = name
	end
end

local function scanFruits()
	if not S.FruitESP then return end
	local alive = {}
	for _, obj in ipairs(WS:GetDescendants()) do
		if obj:IsA("Tool") or obj:IsA("Model") then
			local c, a, n = getFruitEntry(obj)
			if c and a and n then
				alive[c] = true
				attachFruit(c, a, n)
			end
		end
	end
	for k, b in pairs(fruitTags) do
		if not alive[k] then
			if b and b.Parent then b:Destroy() end
			fruitTags[k] = nil
		end
	end
end

local function setFruitESP(on)
	S.FruitESP = on
	for _, c in ipairs(fruitConns) do c:Disconnect() end
	table.clear(fruitConns)
	if not on then clearFruitESP(); return end
	table.insert(fruitConns, WS.DescendantAdded:Connect(function(obj)
		if obj:IsA("Tool") or obj:IsA("Model") then
			task.defer(function()
				if not S.FruitESP then return end
				local c, a, n = getFruitEntry(obj)
				if c and a and n then attachFruit(c, a, n) end
			end)
		end
	end))
	table.insert(fruitConns, WS.DescendantRemoving:Connect(function(obj)
		local b = fruitTags[obj]
		if b then
			if b.Parent then b:Destroy() end
			fruitTags[obj] = nil
		end
	end))
	task.spawn(scanFruits)
end

task.spawn(function()
	while task.wait(1.5) do
		if S.ESP then updateESP() end
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	local body = plr.Character and getBodyPart(plr.Character)
	if body and body:FindFirstChild("HamoPlayerESP") then
		body.HamoPlayerESP:Destroy()
	end
end)

-- ===== GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HamoHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Target circle (replaces tracer line)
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

Run.RenderStepped:Connect(function()
	if not aimActive() or not currentTargetPart or not currentTargetPart.Parent then
		TargetCircle.Visible = false
		return
	end
	local cam = WS.CurrentCamera
	if not cam then TargetCircle.Visible = false; return end
	local sp, on = cam:WorldToViewportPoint(currentTargetPart.Position)
	if not on then TargetCircle.Visible = false; return end
	TargetCircle.Visible = true
	TargetCircle.Position = UDim2.new(0, sp.X, 0, sp.Y)
end)

-- Icon button
local ToggleSquare = Instance.new("ImageButton")
ToggleSquare.Name = "HamoToggleIcon"
ToggleSquare.Size = UDim2.new(0, 64, 0, 64)
ToggleSquare.Position = UDim2.new(0, 14, 0.34, 0)
ToggleSquare.BackgroundColor3 = P.Void
ToggleSquare.Image = ICON_ASSET_ID
ToggleSquare.ImageTransparency = (ICON_ASSET_ID == "rbxassetid://0") and 1 or 0
ToggleSquare.ScaleType = Enum.ScaleType.Crop
ToggleSquare.Active = true
ToggleSquare.Parent = ScreenGui
addFrame(ToggleSquare, 2, 10, 0.05)

local ToggleLabel = Instance.new("TextLabel")
ToggleLabel.Size = UDim2.new(1, -6, 1, -6)
ToggleLabel.Position = UDim2.new(0, 3, 0, 3)
ToggleLabel.BackgroundTransparency = 1
ToggleLabel.TextColor3 = P.Bright
ToggleLabel.Font = Enum.Font.GothamBlack
ToggleLabel.TextSize = 13
ToggleLabel.Text = "hamo"
ToggleLabel.Visible = (ICON_ASSET_ID == "rbxassetid://0")
ToggleLabel.Parent = ToggleSquare

-- Menu frame (smaller)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 330, 0, 400)
MainFrame.Position = UDim2.new(0, 90, 0.14, 0)
MainFrame.BackgroundColor3 = P.Void
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui
addFrame(MainFrame, 2.2, 12, 0.08)
drag(MainFrame, nil, nil, 8)

local BgMap = Instance.new("ImageLabel")
BgMap.Size = UDim2.new(1, 0, 1, 0)
BgMap.BackgroundTransparency = 1
BgMap.Image = BG_MAP_ASSET_ID
BgMap.ImageTransparency = 0.72
BgMap.ScaleType = Enum.ScaleType.Crop
BgMap.ZIndex = 0
BgMap.Parent = MainFrame

local mainScale = Instance.new("UIScale")
mainScale.Scale = 0.72
mainScale.Parent = MainFrame

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, -20, 0, 44)
Header.Position = UDim2.new(0, 10, 0, 8)
Header.BackgroundColor3 = P.Head
Header.ZIndex = 2
Header.Parent = MainFrame
addFrame(Header, 1.8, 9, 0.1)
drag(Header, MainFrame, nil, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -72, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = P.Bright
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 14
Title.Text = "HAMO"
Title.ZIndex = 3
Title.Parent = Header

local FontBtn = Instance.new("TextButton")
FontBtn.Size = UDim2.new(0, 54, 0, 28)
FontBtn.Position = UDim2.new(1, -62, 0.5, -14)
FontBtn.BackgroundColor3 = P.Dim
FontBtn.TextColor3 = P.Cyan
FontBtn.Font = Enum.Font.GothamBold
FontBtn.TextSize = 10
FontBtn.Text = "FONT"
FontBtn.ZIndex = 3
FontBtn.Parent = Header
addFrame(FontBtn, 1.2, 7, 0.25)

local Accent = Instance.new("Frame")
Accent.Size = UDim2.new(1, -20, 0, 2)
Accent.Position = UDim2.new(0, 10, 0, 54)
Accent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Accent.BorderSizePixel = 0
Accent.ZIndex = 2
Accent.Parent = MainFrame
Instance.new("UICorner", Accent).CornerRadius = UDim.new(1, 0)
local accentGrad = Instance.new("UIGradient")
accentGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, P.Main),
	ColorSequenceKeypoint.new(0.5, P.Cyan),
	ColorSequenceKeypoint.new(1, P.Main)
})
accentGrad.Parent = Accent
task.spawn(function()
	while Accent.Parent do
		accentGrad.Rotation = (accentGrad.Rotation + 1) % 360
		task.wait(0.03)
	end
end)

-- Color dots
local ColorBar = Instance.new("Frame")
ColorBar.Name = "ColorBar"
ColorBar.Size = UDim2.new(1, -20, 0, 18)
ColorBar.Position = UDim2.new(0, 10, 0, 58)
ColorBar.BackgroundTransparency = 1
ColorBar.ZIndex = 3
ColorBar.Parent = MainFrame

local sliderKnob = nil
local qTitle = nil

local function applyTheme(t)
	P.Main, P.Bright, P.Dark = t.b, t.br, t.d
	for _, x in ipairs(themeTargets) do
		if x.s and x.s.Parent then
			x.s.Color = t.b
			if x.g and x.g.Parent then
				x.g.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, t.br),
					ColorSequenceKeypoint.new(0.5, t.b),
					ColorSequenceKeypoint.new(1, t.d)
				})
			end
		end
	end
	accentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, t.b),
		ColorSequenceKeypoint.new(0.5, P.Cyan),
		ColorSequenceKeypoint.new(1, t.b)
	})
	Title.TextColor3 = t.br
	ToggleLabel.TextColor3 = t.br
	if qTitle and qTitle.Parent then qTitle.TextColor3 = t.br end
	if sliderKnob and sliderKnob.Parent then sliderKnob.BackgroundColor3 = t.br end
end

local dots = {}
for i, t in ipairs(THEMES) do
	local d = Instance.new("TextButton")
	d.Size = UDim2.new(0, 14, 0, 14)
	d.Position = UDim2.new(0, (i - 1) * 18, 0.5, -7)
	d.BackgroundColor3 = t.b
	d.Text = ""
	d.AutoButtonColor = false
	d.ZIndex = 4
	d.Parent = ColorBar
	Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke")
	st.Color = t.br
	st.Thickness = (i == 1) and 1.8 or 1.2
	st.Transparency = (i == 1) and 0 or 0.5
	st.Parent = d
	table.insert(dots, { d = d, st = st, t = t })
	d.MouseButton1Click:Connect(function()
		applyTheme(t)
		pulse(d, UDim2.new(0, 14, 0, 14), UDim2.new(0, 20, 0, 20), 0.18)
		for _, o in ipairs(dots) do
			o.st.Transparency = (o.t == t) and 0 or 0.5
			o.st.Thickness = (o.t == t) and 1.8 or 1.2
		end
	end)
end

-- Tabs
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 28)
TabBar.Position = UDim2.new(0, 10, 0, 78)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 2
TabBar.Parent = MainFrame

local function makeTab(text, xs, ws)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(ws, -4, 1, 0)
	b.Position = UDim2.new(xs, 2, 0, 0)
	b.BackgroundColor3 = P.Card
	b.TextColor3 = P.Muted
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.Text = text
	b.ZIndex = 3
	b.Parent = TabBar
	local st = addFrame(b, 1.2, 7, 0.45)
	return b, st
end

local tabMain, tabMainSt = makeTab(TXT.TabMain, 0, 0.34)
local tabAtk, tabAtkSt = makeTab(TXT.TabAttack, 0.34, 0.33)
local tabSea, tabSeaSt = makeTab(TXT.TabSea, 0.67, 0.33)

local function makePage()
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -20, 1, -116)
	sf.Position = UDim2.new(0, 10, 0, 112)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 4
	sf.ScrollBarImageColor3 = P.Cyan
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.ZIndex = 2
	sf.Parent = MainFrame
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 7)
	lay.Parent = sf
	lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sf.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 10)
	end)
	return sf
end

local mainPage = makePage()
local attackPage = makePage()
local seaPage = makePage()

local function refreshTabs()
	mainPage.Visible = (S.Tab == "PVP")
	attackPage.Visible = (S.Tab == "FAST_ATK")
	seaPage.Visible = (S.Tab == "THE_SEA")
	local function paint(b, st, active)
		b.BackgroundColor3 = active and P.Active or P.Card
		b.TextColor3 = active and P.Cyan or P.Muted
		st.Color = active and P.Cyan or P.Main
		st.Transparency = active and 0.15 or 0.55
		if active then
			pulse(b, b.Size, UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, 30), 0.2)
		end
	end
	paint(tabMain, tabMainSt, S.Tab == "PVP")
	paint(tabAtk, tabAtkSt, S.Tab == "FAST_ATK")
	paint(tabSea, tabSeaSt, S.Tab == "THE_SEA")
end

tabMain.MouseButton1Click:Connect(function() S.Tab = "PVP"; refreshTabs() end)
tabAtk.MouseButton1Click:Connect(function() S.Tab = "FAST_ATK"; refreshTabs() end)
tabSea.MouseButton1Click:Connect(function() S.Tab = "THE_SEA"; refreshTabs() end)

-- Quick aim box
local QuickBox = Instance.new("TextButton")
QuickBox.Name = "HamoQuickAimBox"
QuickBox.Size = UDim2.new(0, 90, 0, 54)
QuickBox.Position = UDim2.new(0.84, 0, 0.36, 0)
QuickBox.BackgroundColor3 = P.Void
QuickBox.Text = ""
QuickBox.AutoButtonColor = false
QuickBox.Visible = false
QuickBox.ZIndex = 30
QuickBox.Active = true
QuickBox.Parent = ScreenGui
local qcs = addFrame(QuickBox, 1.6, 8, 0.15)

qTitle = Instance.new("TextLabel")
qTitle.Size = UDim2.new(1, -8, 0, 18)
qTitle.Position = UDim2.new(0, 4, 0, 5)
qTitle.BackgroundTransparency = 1
qTitle.TextColor3 = P.Bright
qTitle.Font = Enum.Font.Code
qTitle.TextSize = 10
qTitle.ZIndex = 31
qTitle.Parent = QuickBox

local qState = Instance.new("TextLabel")
qState.Size = UDim2.new(1, -8, 0, 18)
qState.Position = UDim2.new(0, 4, 0, 26)
qState.BackgroundTransparency = 1
qState.Font = Enum.Font.GothamBold
qState.TextSize = 10
qState.ZIndex = 31
qState.Parent = QuickBox

local function refreshQuick()
	QuickBox.Visible = S.AimBox
	qTitle.Text = "AIMBOT"
	local on = S.AimOn
	qState.Text = on and ("● " .. TXT.On) or ("○ " .. TXT.Off)
	qState.TextColor3 = on and P.Cyan or Color3.fromRGB(255, 75, 105)
	QuickBox.BackgroundColor3 = on and P.Active or Color3.fromRGB(26, 12, 16)
	qcs.Color = on and P.Cyan or Color3.fromRGB(255, 75, 105)
end

local refreshList = {}
local syncCamUI = nil

drag(QuickBox, nil, function()
	S.AimOn = not S.AimOn
	refreshQuick()
	pulse(QuickBox, UDim2.new(0, 90, 0, 54), UDim2.new(0, 98, 0, 60), 0.2)
	if syncCamUI then syncCamUI() end
end, 5)

local isMenuOpen, animBusy = false, false
local function setMenuVisible(open)
	if animBusy or isMenuOpen == open then return end
	animBusy = true
	isMenuOpen = open
	if open then
		MainFrame.Visible = true
		MainFrame.BackgroundTransparency = 0.75
		mainScale.Scale = 0.64
		TS:Create(mainScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 0.72 }):Play()
		TS:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
		task.delay(0.36, function() animBusy = false end)
	else
		TS:Create(mainScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.64 }):Play()
		local f = TS:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0.9 })
		f:Play()
		f.Completed:Connect(function()
			if not isMenuOpen then MainFrame.Visible = false end
			animBusy = false
		end)
	end
end

drag(ToggleSquare, nil, function()
	setMenuVisible(not isMenuOpen)
end, 6)

local function createPill(parent, initial, onToggle)
	local pill = Instance.new("TextButton")
	pill.Size = UDim2.new(0, 52, 0, 22)
	pill.Position = UDim2.new(1, -60, 0.5, -11)
	pill.Text = ""
	pill.AutoButtonColor = false
	pill.ZIndex = 4
	pill.Parent = parent
	addFrame(pill, 1.2, 999, 0.25)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = UDim2.new(0, 3, 0.5, -8)
	knob.BackgroundColor3 = P.Txt
	knob.ZIndex = 5
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = initial or false
	local function paint(v)
		state = v
		pill.BackgroundColor3 = v and P.Cyan or Color3.fromRGB(28, 36, 44)
		knob.BackgroundColor3 = v and Color3.fromRGB(240, 250, 255) or P.Txt
		local pos = v and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		TS:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = pos }):Play()
	end
	paint(state)

	pill.MouseButton1Click:Connect(function()
		state = not state
		paint(state)
		if onToggle then onToggle(state) end
	end)
	return paint
end

local function createRow(parent, label, initial, hasInput, defaultVal, onToggle, onInput, getter, customText)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 36)
	row.BackgroundColor3 = P.Card
	row.ZIndex = 3
	row.Parent = parent
	addFrame(row, 1.2, 8, 0.25)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, hasInput and -128 or -66, 1, 0)
	btn.Position = UDim2.new(0, 8, 0, 0)
	btn.BackgroundTransparency = 1
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.TextColor3 = P.Txt
	btn.Font = Enum.Font.Code
	btn.TextSize = 11
	btn.ZIndex = 4
	btn.Parent = row

	local box = nil
	if hasInput then
		box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 54, 0, 22)
		box.Position = UDim2.new(1, -118, 0.5, -11)
		box.BackgroundColor3 = P.Void
		box.TextColor3 = P.Cyan
		box.Font = Enum.Font.Code
		box.TextSize = 11
		box.Text = tostring(defaultVal or "")
		box.ClearTextOnFocus = false
		box.ZIndex = 4
		box.Parent = row
		addFrame(box, 1, 6, 0.45)
		box.FocusLost:Connect(function()
			local n = tonumber(box.Text)
			if n and onInput then onInput(n) end
		end)
	end

	local state = initial or false
	local paintPill = createPill(row, state, function(v)
		state = v
		if onToggle then onToggle(v) end
		for _, fn in ipairs(refreshList) do fn() end
	end)

	local hover = false
	local function paint()
		if getter then state = getter() end
		btn.Text = customText and customText(label, state) or label
		btn.TextColor3 = state and P.Cyan or P.Txt
		row.BackgroundColor3 = state and P.Active or (hover and P.Hover or P.Card)
		paintPill(state)
	end

	btn.MouseEnter:Connect(function() hover = true; paint() end)
	btn.MouseLeave:Connect(function() hover = false; paint() end)
	btn.MouseButton1Click:Connect(function()
		state = not state
		if onToggle then onToggle(state) end
		paint()
		pulse(row, UDim2.new(1, -4, 0, 36), UDim2.new(1, -4, 0, 40), 0.18)
	end)

	paint()
	table.insert(refreshList, paint)
	return paint, box
end

local function createPresets(parent, presets, getter, onSelect)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 28)
	row.BackgroundTransparency = 1
	row.ZIndex = 3
	row.Parent = parent
	local btns = {}
	local count = #presets
	local gap = 6
	local total = gap * (count - 1)
	for i, val in ipairs(presets) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1 / count, -total / count, 1, 0)
		b.Position = UDim2.new((i - 1) / count, (i - 1) * (gap / count), 0, 0)
		b.BackgroundColor3 = P.Card
		b.TextColor3 = P.Muted
		b.Font = Enum.Font.Code
		b.TextSize = 11
		b.Text = tostring(val)
		b.ZIndex = 4
		b.Parent = row
		local st = addFrame(b, 1, 7, 0.45)
		table.insert(btns, { b = b, st = st, v = val })
		b.MouseButton1Click:Connect(function()
			onSelect(val)
			pulse(b, b.Size, UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, 32), 0.16)
		end)
	end
	local function paint()
		local cur = getter()
		for _, x in ipairs(btns) do
			local active = (cur == x.v)
			x.b.BackgroundColor3 = active and P.Active or P.Card
			x.b.TextColor3 = active and P.Cyan or P.Muted
			x.st.Color = active and P.Cyan or P.Main
			x.st.Transparency = active and 0.15 or 0.55
		end
	end
	paint()
	table.insert(refreshList, paint)
	return paint
end

local function makeStepper(parent, text, onMinus, onPlus)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 30)
	row.BackgroundColor3 = P.Card
	row.ZIndex = 3
	row.Parent = parent
	addFrame(row, 1.1, 8, 0.35)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -88, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = P.Txt
	lbl.Font = Enum.Font.Code
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 4
	lbl.Parent = row
	local function small(txt, x)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 32, 0, 22)
		b.Position = UDim2.new(1, x, 0.5, -11)
		b.BackgroundColor3 = P.Dim
		b.TextColor3 = P.Cyan
		b.Font = Enum.Font.GothamBold
		b.TextSize = 14
		b.Text = txt
		b.ZIndex = 4
		b.Parent = row
		addFrame(b, 1, 6, 0.35)
		return b
	end
	local minus = small("-", -74)
	local plus = small("+", -38)
	minus.MouseButton1Click:Connect(onMinus)
	plus.MouseButton1Click:Connect(onPlus)
	return lbl
end

local function restoreSpeed()
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = 16 end
end

local function restoreJump()
	local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.UseJumpPower = false
		h.JumpHeight = 7.2
	end
end

local paintSpeedRow, speedBox, paintJumpRow, jumpBox
local paintSpeedPresets, paintJumpPresets

local function syncSpeed(val)
	S.SpeedVal = val
	if speedBox then speedBox.Text = tostring(val) end
	if paintSpeedRow then paintSpeedRow() end
	if paintSpeedPresets then paintSpeedPresets() end
end

local function syncJump(val)
	S.JumpVal = val
	if jumpBox then jumpBox.Text = tostring(val) end
	if paintJumpRow then paintJumpRow() end
	if paintJumpPresets then paintJumpPresets() end
end

-- PVP page
paintSpeedRow, speedBox = createRow(mainPage, TXT.Speed, S.SpeedOn, true, S.SpeedVal,
	function(v)
		S.SpeedOn = v
		if not v then restoreSpeed() end
	end,
	function(n)
		if ALLOWED_SPEEDS[n] then syncSpeed(n)
		elseif speedBox then speedBox.Text = tostring(S.SpeedVal) end
	end)

paintSpeedPresets = createPresets(mainPage, SPEED_PRESETS,
	function() return S.SpeedVal end,
	function(val)
		S.SpeedOn = true
		syncSpeed(val)
	end)

paintJumpRow, jumpBox = createRow(mainPage, TXT.Jump, S.JumpOn, true, S.JumpVal,
	function(v)
		S.JumpOn = v
		if not v then restoreJump() end
	end,
	function(n)
		if ALLOWED_JUMPS[n] then syncJump(n)
		elseif jumpBox then jumpBox.Text = tostring(S.JumpVal) end
	end)

paintJumpPresets = createPresets(mainPage, JUMP_PRESETS,
	function() return S.JumpVal end,
	function(val)
		S.JumpOn = true
		syncJump(val)
	end)

createRow(mainPage, TXT.PlayerESP, S.ESP, false, nil,
	function(v) S.ESP = v; updateESP() end)

createRow(mainPage, TXT.FruitESP, S.FruitESP, false, nil,
	function(v) setFruitESP(v) end)

createRow(mainPage, TXT.WaterWalk, S.Water, false, nil,
	function(v) S.Water = v end)

createRow(mainPage, TXT.AntiLag, S.AntiLag, false, nil,
	function(v)
		if v then applyAntiLag() else S.AntiLag = false end
	end,
	nil,
	function() return S.AntiLag end,
	function(label, state)
		return state and TXT.AntiLagDone or label
	end)

local paintAimRow = createRow(mainPage, TXT.Aimbot, S.AimBox, false, nil,
	function(v)
		S.AimBox = v
		S.AimOn = v
		refreshQuick()
	end,
	nil,
	function() return S.AimBox end)

local aimDistLbl
aimDistLbl = makeStepper(mainPage, "AIM DIST: " .. S.AimDist,
	function()
		S.AimDist = math.max(50, S.AimDist - 50)
		aimDistLbl.Text = "AIM DIST: " .. S.AimDist
	end,
	function()
		S.AimDist = math.min(1500, S.AimDist + 50)
		aimDistLbl.Text = "AIM DIST: " .. S.AimDist
	end)

syncCamUI = function()
	paintAimRow()
	refreshQuick()
	for _, fn in ipairs(refreshList) do fn() end
end

-- FAST ATK page
local atkInfo = Instance.new("TextLabel")
atkInfo.Size = UDim2.new(1, -4, 0, 22)
atkInfo.BackgroundTransparency = 1
atkInfo.Text = TXT.AttackInfo
atkInfo.TextColor3 = P.Cyan
atkInfo.Font = Enum.Font.Code
atkInfo.TextSize = 10
atkInfo.TextXAlignment = Enum.TextXAlignment.Center
atkInfo.ZIndex = 3
atkInfo.Parent = attackPage

createRow(attackPage, TXT.FastAttack, S.FastAtk, false, nil,
	function(v) S.FastAtk = v end)
createRow(attackPage, TXT.MultiTarget, S.Multi, false, nil,
	function(v) S.Multi = v end)
createRow(attackPage, TXT.AutoProximity, S.Prox, false, nil,
	function(v) S.Prox = v end)
createRow(attackPage, TXT.AutoFace, S.Face, false, nil,
	function(v) S.Face = v end)

local delayLbl
delayLbl = makeStepper(attackPage, string.format("DELAY: %.2fs", S.Delay),
	function()
		S.Delay = math.max(0.02, tonumber(string.format("%.2f", S.Delay - 0.02)))
		delayLbl.Text = string.format("DELAY: %.2fs", S.Delay)
	end,
	function()
		S.Delay = math.min(0.50, tonumber(string.format("%.2f", S.Delay + 0.02)))
		delayLbl.Text = string.format("DELAY: %.2fs", S.Delay)
	end)

local rangeLbl
rangeLbl = makeStepper(attackPage, string.format("RANGE: %d", S.Range),
	function()
		S.Range = math.max(10, S.Range - 10)
		rangeLbl.Text = string.format("RANGE: %d", S.Range)
	end,
	function()
		S.Range = math.min(300, S.Range + 10)
		rangeLbl.Text = string.format("RANGE: %d", S.Range)
	end)

-- SEA page
createRow(seaPage, TXT.BoatSpeed, S.BoatOn, false, nil,
	function(v) S.BoatOn = v end)

local meter = Instance.new("Frame")
meter.Size = UDim2.new(1, -4, 0, 66)
meter.BackgroundColor3 = P.Card
meter.ZIndex = 3
meter.Parent = seaPage
addFrame(meter, 1.3, 8, 0.25)

local meterLbl = Instance.new("TextLabel")
meterLbl.Size = UDim2.new(1, -74, 0, 20)
meterLbl.Position = UDim2.new(0, 8, 0, 5)
meterLbl.BackgroundTransparency = 1
meterLbl.Text = string.format("BOAT: %d / %d", S.BoatSpd, MAX_BOAT_SPEED)
meterLbl.TextColor3 = P.Txt
meterLbl.Font = Enum.Font.Code
meterLbl.TextSize = 11
meterLbl.TextXAlignment = Enum.TextXAlignment.Left
meterLbl.ZIndex = 4
meterLbl.Parent = meter

local boatBox = Instance.new("TextBox")
boatBox.Size = UDim2.new(0, 58, 0, 20)
boatBox.Position = UDim2.new(1, -66, 0, 5)
boatBox.BackgroundColor3 = P.Void
boatBox.TextColor3 = P.Cyan
boatBox.Font = Enum.Font.Code
boatBox.TextSize = 11
boatBox.Text = tostring(S.BoatSpd)
boatBox.ClearTextOnFocus = false
boatBox.ZIndex = 4
boatBox.Parent = meter
addFrame(boatBox, 1, 6, 0.35)

local hit = Instance.new("TextButton")
hit.Size = UDim2.new(1, -16, 0, 28)
hit.Position = UDim2.new(0, 8, 0, 30)
hit.BackgroundTransparency = 1
hit.Text = ""
hit.AutoButtonColor = false
hit.ZIndex = 4
hit.Parent = meter

local meterBg = Instance.new("Frame")
meterBg.Size = UDim2.new(1, 0, 0, 10)
meterBg.Position = UDim2.new(0, 0, 0.5, -5)
meterBg.BackgroundColor3 = Color3.fromRGB(28, 36, 44)
meterBg.ZIndex = 4
meterBg.Parent = hit
Instance.new("UICorner", meterBg).CornerRadius = UDim.new(1, 0)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(S.BoatSpd / MAX_BOAT_SPEED, 0, 1, 0)
meterFill.BackgroundColor3 = P.Cyan
meterFill.ZIndex = 5
meterFill.Parent = meterBg
Instance.new("UICorner", meterFill).CornerRadius = UDim.new(1, 0)

sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 16, 0, 20)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(S.BoatSpd / MAX_BOAT_SPEED, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = P.Bright
sliderKnob.ZIndex = 6
sliderKnob.Parent = meterBg
Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(0, 5)

local function setBoat(val)
	local c = math.clamp(math.floor(val + 0.5), 0, MAX_BOAT_SPEED)
	S.BoatSpd = c
	local fr = c / MAX_BOAT_SPEED
	meterFill.Size = UDim2.new(fr, 0, 1, 0)
	sliderKnob.Position = UDim2.new(fr, 0, 0.5, 0)
	meterLbl.Text = string.format("BOAT: %d / %d", c, MAX_BOAT_SPEED)
	boatBox.Text = tostring(c)
end

boatBox.FocusLost:Connect(function()
	local n = tonumber(boatBox.Text)
	if n then setBoat(n) else boatBox.Text = tostring(S.BoatSpd) end
end)

local sliding = false
local function fromX(x)
	local ax = meterBg.AbsolutePosition.X
	local aw = meterBg.AbsoluteSize.X
	if aw <= 0 then return end
	setBoat(math.clamp((x - ax) / aw, 0, 1) * MAX_BOAT_SPEED)
end

hit.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		sliding = true
		fromX(input.Position.X)
	end
end)

UIS.InputChanged:Connect(function(input)
	if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch) then
		fromX(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		sliding = false
	end
end)

FontBtn.MouseButton1Click:Connect(function()
	Title.Font = Enum.Font.GothamBlack
	pulse(FontBtn, FontBtn.Size, UDim2.new(0, 58, 0, 32), 0.15)
end)

refreshTabs()
refreshQuick()
setMenuVisible(true)

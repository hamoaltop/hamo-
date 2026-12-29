local function main()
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
	pcall(function() vim = game:GetService("VirtualInputManager") end)

	local MAX_BOAT_SPEED = 500
	local SPEED_PRESETS = { 100, 200, 300 }
	local ALLOWED_SPEEDS = { [100] = true, [200] = true, [300] = true }
	local JUMP_PRESETS = { 100, 200, 300 }
	local ALLOWED_JUMPS = { [100] = true, [200] = true, [300] = true }
	local ICON_ASSET_ID = "rbxassetid://0"
	local BG_MAP_ASSET_ID = "rbxassetid://0"

	local Settings = {
		FontBold = false, SpeedEnabled = false, SpeedValue = 100,
		JumpEnabled = false, JumpValue = 100, WaterWalk = true,
		PlayerESP = false, FruitESP = false, AimbotShowBox = false,
		AimbotEnabled = false, MaxAimDist = 800, AntiLagUsed = false,
		ActiveTab = "PVP", SilentAim = true, TeamCheck = false,
		TargetPart = "Head", FastAttack = false, AutoProximity = true,
		MultiTarget = true, AutoFace = false, AttackDelay = 0.06,
		AttackRange = 75, MaxTargets = 12, BoatSpeedEnabled = false,
		BoatSpeed = 120,
	}

	local function getFont()
		return Settings.FontBold and Enum.Font.GothamBold or Enum.Font.Code
	end

	local parentGui = LocalPlayer:WaitForChild("PlayerGui")
	if parentGui:FindFirstChild("HamoHubGui") then
		parentGui.HamoHubGui:Destroy()
	end

	local function makeDraggable(guiObject, onClick, threshold, moveTarget)
		threshold = threshold or 4
		local target = moveTarget or guiObject
		local dragging, dragStart, startPos, moved = false, Vector2.zero, UDim2.new(), false
		local conns = {}
		local function cleanup()
			dragging = false
			for _, c in ipairs(conns) do c:Disconnect() end
			table.clear(conns)
		end
		guiObject.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end
			dragging = true
			moved = false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = target.Position
			table.insert(conns, UserInputService.InputChanged:Connect(function(changed)
				if not dragging then return end
				if changed.UserInputType ~= Enum.UserInputType.MouseMovement
					and changed.UserInputType ~= Enum.UserInputType.Touch then return end
				local delta = Vector2.new(changed.Position.X, changed.Position.Y) - dragStart
				if delta.Magnitude > threshold then moved = true end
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
				if wasClick and onClick then onClick() end
			end))
		end)
	end

	-- Water platform
	local WATER_Y, WATER_T, WATER_S = -1.8, 12, 60
	local waterPart = Instance.new("Part")
	waterPart.Name = "HamoWater"
	waterPart.Anchored = true
	waterPart.CanCollide = true
	waterPart.Transparency = 1
	waterPart.Size = Vector3.new(WATER_S, WATER_T, WATER_S)
	waterPart.Position = Vector3.new(0, -500, 0)
	waterPart.Parent = Workspace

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

	local currentTargetPart = nil
	local function isAimActive()
		return Settings.AimbotShowBox and Settings.AimbotEnabled
	end

	local function getClosestTarget()
		local char = LocalPlayer.Character
		local myRoot = char and char:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil end
		local closest, best = nil, Settings.MaxAimDist
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				if not (Settings.TeamCheck and plr.Team == LocalPlayer.Team) then
					local hum = plr.Character:FindFirstChildOfClass("Humanoid")
					local part = plr.Character:FindFirstChild(Settings.TargetPart)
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
		end
		return closest
	end

	local rayParams = RaycastParams.new()
	pcall(function() rayParams.FilterType = Enum.RaycastFilterType.Exclude end)
	pcall(function()
		if rayParams.FilterType ~= Enum.RaycastFilterType.Exclude then
			rayParams.FilterType = Enum.RaycastFilterType.Blacklist
		end
	end)

	-- Silent aim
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
			local oldNamecall
			oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
				local method = getnamecallmethod()
				if isAimActive() and Settings.SilentAim and currentTargetPart and currentTargetPart.Parent then
					local targetPos = currentTargetPart.Position
					if (method == "FireServer" or method == "InvokeServer") and not isNoise(self) then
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
	end)

	-- Fast attack
	local lastAttack, targetIndex = 0, 0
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
		local boats = Workspace:FindFirstChild("Boats")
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
					local tv = Vector3.new(dir.X * cap, seat.AssemblyLinearVelocity.Y, dir.Z * cap)
					seat.AssemblyLinearVelocity = seat.AssemblyLinearVelocity:Lerp(tv, 0.35)
				end
			end
		end
		if boat then
			for _, d in ipairs(boat:GetDescendants()) do
				if d:IsA("BodyVelocity") then d.MaxForce = Vector3.new(1e5, 0, 1e5) end
			end
		end
	end

	local function applyAntiLag()
		if Settings.AntiLagUsed then return end
		Settings.AntiLagUsed = true
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		task.spawn(function()
			local queue = { Workspace }
			local idx = 1
			local processed = 0
			while idx <= #queue do
				local cur = queue[idx]
				idx = idx + 1
				if cur ~= Workspace then
					if cur:IsA("BasePart") then
						cur.Material = Enum.Material.SmoothPlastic
						cur.Reflectance = 0
					elseif cur:IsA("Decal") or cur:IsA("Texture") then
						cur.Transparency = 1
					elseif cur:IsA("ParticleEmitter") or cur:IsA("Trail") then
						cur.Enabled = false
					end
				end
				if cur == Workspace or cur:IsA("Model") or cur:IsA("Folder") or cur:IsA("Tool") or cur:IsA("BasePart") then
					for _, ch in ipairs(cur:GetChildren()) do
						queue[#queue + 1] = ch
					end
				end
				processed = processed + 1
				if processed % 400 == 0 then task.wait() end
			end
		end)
	end

	local function getDistance(pos)
		local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not root or not pos then return 0 end
		return math.floor((root.Position - pos).Magnitude)
	end

	local function clearPlayerESP()
		for _, plr in ipairs(Players:GetPlayers()) do
			local b = plr.Character and getBodyPart(plr.Character)
			local e = b and b:FindFirstChild("HamoESP")
			if e then e:Destroy() end
		end
	end

	local function updatePlayerESP()
		if not Settings.PlayerESP then clearPlayerESP(); return end
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer and plr.Character then
				local body = getBodyPart(plr.Character)
				local hum = plr.Character:FindFirstChildOfClass("Humanoid")
				if body and hum and hum.Health > 0 then
					local bill = body:FindFirstChild("HamoESP")
					if not bill then
						bill = Instance.new("BillboardGui")
						bill.Name = "HamoESP"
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
						lbl.TextColor3 = PALETTE.Cyan
						lbl.Text = string.format("👁 [ %s | %dm ]", plr.Name, getDistance(body.Position))
					end
				elseif body and body:FindFirstChild("HamoESP") then
					body.HamoESP:Destroy()
				end
			end
		end
	end

	-- Fruit ESP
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
		while cur and cur ~= Workspace do
			local n = string.lower(cur.Name)
			if n == "npcs" or hasBlocked(n) then return true end
			if cur:IsA("Model") and cur:FindFirstChildOfClass("Humanoid")
				and not Players:GetPlayerFromCharacter(cur) then return true end
			cur = cur.Parent
		end
		return false
	end
	local function cleanFruitName(raw)
		local name = tostring(raw or "")
		name = name:gsub("%s*[Ff][Rr][Uu][Ii][Tt]%s*", " ")
		name = name:gsub("^%s+", ""):gsub("%s+$", "")
		return name
	end
	local function getFruitEntry(obj)
		if not obj or not obj.Parent or insideNPC(obj) then return nil end
		local cur = obj
		while cur and cur ~= Workspace do
			if cur:IsA("Backpack") or Players:GetPlayerFromCharacter(cur) then return nil end
			cur = cur.Parent
		end
		if obj:IsA("Tool") then
			local h = obj:FindFirstChild("Handle")
			if h and h:IsA("BasePart") and string.find(string.lower(obj.Name), "fruit", 1, true) then
				local c = cleanFruitName(obj.Name)
				if c ~= "" and not hasBlocked(c) then return obj, h, c end
			end
		elseif obj:IsA("Model") then
			local raw = tostring(obj:GetAttribute("FruitName") or obj.Name)
			if string.find(string.lower(raw), "fruit", 1, true) or obj:GetAttribute("FruitName") ~= nil then
				if obj:FindFirstChildOfClass("Humanoid") then return nil end
				local a = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
				local c = cleanFruitName(raw)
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
			bill.Name = "HamoFruit"
			bill.Size = UDim2.new(0, 160, 0, 30)
			bill.StudsOffset = Vector3.new(0, 2.3, 0)
			bill.AlwaysOnTop = true
			bill.Parent = container
			local lbl = Instance.new("TextLabel")
			lbl.Name = "Label"
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.TextColor3 = PALETTE.Cyan
			lbl.TextStrokeTransparency = 0.2
			lbl.TextSize = 15
			lbl.Parent = bill
			fruitTags[container] = bill
		end
		bill.Adornee = anchor
		local lbl = bill:FindFirstChild("Label")
		if lbl then lbl.Font = getFont(); lbl.Text = "🍎 " .. name end
	end
	local function scanFruits()
		if not Settings.FruitESP then return end
		task.spawn(function()
			local queue = { Workspace }
			local idx = 1
			local processed = 0
			while idx <= #queue do
				if not Settings.FruitESP then break end
				local cur = queue[idx]
				idx = idx + 1
				if cur ~= Workspace and (cur:IsA("Tool") or cur:IsA("Model")) then
					local c, a, n = getFruitEntry(cur)
					if c and a and n then attachFruit(c, a, n) end
				end
				if cur == Workspace or cur:IsA("Model") or cur:IsA("Folder") or cur:IsA("Tool") then
					for _, ch in ipairs(cur:GetChildren()) do
						queue[#queue + 1] = ch
					end
				end
				processed = processed + 1
				if processed % 400 == 0 then task.wait() end
			end
		end)
	end
	local function setFruitESP(on)
		Settings.FruitESP = on
		for _, c in ipairs(fruitConns) do c:Disconnect() end
		table.clear(fruitConns)
		if not on then clearFruitESP(); return end
		table.insert(fruitConns, Workspace.DescendantAdded:Connect(function(obj)
			if obj:IsA("Tool") or obj:IsA("Model") then
				task.defer(function()
					if not Settings.FruitESP then return end
					local c, a, n = getFruitEntry(obj)
					if c and a and n then attachFruit(c, a, n) end
				end)
			end
		end))
		table.insert(fruitConns, Workspace.DescendantRemoving:Connect(function(obj)
			local b = fruitTags[obj]
			if b then
				if b.Parent then b:Destroy() end
				fruitTags[obj] = nil
			end
		end))
		task.spawn(scanFruits)
	end

	task.spawn(function()
		while task.wait(2) do
			if Settings.PlayerESP then updatePlayerESP() end
		end
	end)
	Players.PlayerRemoving:Connect(function(plr)
		local b = plr.Character and getBodyPart(plr.Character)
		if b and b:FindFirstChild("HamoESP") then b.HamoESP:Destroy() end
	end)

	-- Theme
	local PALETTE = {
		VoidBg=Color3.fromRGB(7,6,7), CardBg=Color3.fromRGB(17,12,13),
		CardHover=Color3.fromRGB(26,15,16), CardActive=Color3.fromRGB(40,14,16),
		HeaderBg=Color3.fromRGB(12,8,9), Gold=Color3.fromRGB(214,32,44),
		GoldBright=Color3.fromRGB(255,92,104), GoldDark=Color3.fromRGB(52,8,12),
		Cyan=Color3.fromRGB(255,72,86), CyanDim=Color3.fromRGB(92,18,24),
		TextMain=Color3.fromRGB(236,226,228), TextMuted=Color3.fromRGB(160,140,144),
	}
	local THEMES = {
		{base=Color3.fromRGB(214,32,44), bright=Color3.fromRGB(255,92,104), dark=Color3.fromRGB(52,8,12)},
		{base=Color3.fromRGB(198,156,86), bright=Color3.fromRGB(238,204,132), dark=Color3.fromRGB(122,88,42)},
		{base=Color3.fromRGB(56,218,255), bright=Color3.fromRGB(170,240,255), dark=Color3.fromRGB(18,110,150)},
		{base=Color3.fromRGB(255,66,92), bright=Color3.fromRGB(255,150,165), dark=Color3.fromRGB(140,22,42)},
		{base=Color3.fromRGB(255,105,180), bright=Color3.fromRGB(255,180,215), dark=Color3.fromRGB(150,45,100)},
		{base=Color3.fromRGB(168,110,255), bright=Color3.fromRGB(215,185,255), dark=Color3.fromRGB(90,50,150)},
		{base=Color3.fromRGB(80,140,255), bright=Color3.fromRGB(170,200,255), dark=Color3.fromRGB(40,80,160)},
		{base=Color3.fromRGB(80,220,130), bright=Color3.fromRGB(170,255,200), dark=Color3.fromRGB(35,120,70)},
		{base=Color3.fromRGB(255,150,60), bright=Color3.fromRGB(255,205,150), dark=Color3.fromRGB(150,80,25)},
		{base=Color3.fromRGB(220,228,235), bright=Color3.fromRGB(255,255,255), dark=Color3.fromRGB(140,150,160)},
	}
	local themeTargets = {}
	local function addFrame(inst, thickness, radius, trans)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius or 8)
		c.Parent = inst
		local s = Instance.new("UIStroke")
		s.Color = PALETTE.Gold
		s.Thickness = thickness or 1.6
		s.Transparency = trans or 0.15
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = inst
		local g = Instance.new("UIGradient")
		g.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, PALETTE.GoldBright),
			ColorSequenceKeypoint.new(0.5, PALETTE.Gold),
			ColorSequenceKeypoint.new(1, PALETTE.GoldDark),
		})
		g.Rotation = 90
		g.Parent = s
		themeTargets[#themeTargets + 1] = {s=s, g=g}
		return s
	end
	local function pulse(inst, baseSize, peak, dur)
		if not inst or not inst.Parent then return end
		TweenService:Create(inst, TweenInfo.new(dur*0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size=peak}):Play()
		task.delay(dur*0.4, function()
			if inst and inst.Parent then
				TweenService:Create(inst, TweenInfo.new(dur*0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size=baseSize}):Play()
			end
		end)
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "HamoHubGui"
	ScreenGui.ResetOnSpawn = false
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.Parent = parentGui

	-- Boot
	local boot = Instance.new("TextLabel")
	boot.Size = UDim2.new(0, 220, 0, 30)
	boot.Position = UDim2.new(0.5, -110, 0, 8)
	boot.BackgroundTransparency = 1
	boot.Text = "HAMO LOADED"
	boot.TextColor3 = Color3.fromRGB(0, 255, 130)
	boot.Font = Enum.Font.GothamBlack
	boot.TextSize = 18
	boot.ZIndex = 9999
	boot.Parent = ScreenGui
	task.delay(3, function() if boot and boot.Parent then boot:Destroy() end end)

	-- Target circle (small, thin, theme colored)
	local TargetCircle = Instance.new("Frame")
	TargetCircle.Name = "HamoTargetCircle"
	TargetCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	TargetCircle.Size = UDim2.new(0, 20, 0, 20)
	TargetCircle.BackgroundTransparency = 1
	TargetCircle.BorderSizePixel = 0
	TargetCircle.Visible = false
	TargetCircle.ZIndex = 998
	TargetCircle.Active = false
	TargetCircle.Parent = ScreenGui
	Instance.new("UICorner", TargetCircle).CornerRadius = UDim.new(1, 0)
	local circleStroke = Instance.new("UIStroke")
	circleStroke.Color = PALETTE.Cyan
	circleStroke.Thickness = 1.4
	circleStroke.Transparency = 0.05
	circleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	circleStroke.Parent = TargetCircle

	local ToggleSquare = Instance.new("ImageButton")
	ToggleSquare.Name = "HamoIcon"
	ToggleSquare.Size = UDim2.new(0, 56, 0, 56)
	ToggleSquare.Position = UDim2.new(0, 14, 0.32, 0)
	ToggleSquare.BackgroundColor3 = PALETTE.VoidBg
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
	ToggleLabel.TextColor3 = PALETTE.GoldBright
	ToggleLabel.Font = Enum.Font.GothamBlack
	ToggleLabel.TextSize = 12
	ToggleLabel.Text = "hamo"
	ToggleLabel.Visible = (ICON_ASSET_ID == "rbxassetid://0")
	ToggleLabel.Parent = ToggleSquare

	local MainFrame = Instance.new("Frame")
	MainFrame.Name = "MainFrame"
	MainFrame.Size = UDim2.new(0, 316, 0, 392)
	MainFrame.Position = UDim2.new(0, 80, 0.16, 0)
	MainFrame.BackgroundColor3 = PALETTE.VoidBg
	MainFrame.BorderSizePixel = 0
	MainFrame.ClipsDescendants = true
	MainFrame.Visible = false
	MainFrame.Active = true
	MainFrame.Parent = ScreenGui
	addFrame(MainFrame, 2, 11, 0.08)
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
	mainScale.Scale = 0.82
	mainScale.Parent = MainFrame

	local Header = Instance.new("Frame")
	Header.Size = UDim2.new(1, -16, 0, 40)
	Header.Position = UDim2.new(0, 8, 0, 6)
	Header.BackgroundColor3 = PALETTE.HeaderBg
	Header.ZIndex = 2
	Header.Parent = MainFrame
	addFrame(Header, 1.6, 8, 0.1)
	makeDraggable(Header, nil, 8, MainFrame)

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -66, 1, 0)
	Title.Position = UDim2.new(0, 10, 0, 0)
	Title.BackgroundTransparency = 1
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.TextColor3 = PALETTE.GoldBright
	Title.Font = Enum.Font.GothamBlack
	Title.TextSize = 14
	Title.Text = "👻 HAMO"
	Title.ZIndex = 3
	Title.Parent = Header

	local LangBtn = Instance.new("TextButton")
	LangBtn.Size = UDim2.new(0, 50, 0, 26)
	LangBtn.Position = UDim2.new(1, -58, 0.5, -13)
	LangBtn.BackgroundColor3 = PALETTE.CyanDim
	LangBtn.TextColor3 = PALETTE.Cyan
	LangBtn.Font = Enum.Font.GothamBold
	LangBtn.TextSize = 10
	LangBtn.Text = "FONT"
	LangBtn.ZIndex = 3
	LangBtn.Parent = Header
	addFrame(LangBtn, 1.1, 6, 0.25)

	local Accent = Instance.new("Frame")
	Accent.Size = UDim2.new(1, -16, 0, 2)
	Accent.Position = UDim2.new(0, 8, 0, 49)
	Accent.BackgroundColor3 = Color3.fromRGB(255,255,255)
	Accent.BorderSizePixel = 0
	Accent.ZIndex = 2
	Accent.Parent = MainFrame
	Instance.new("UICorner", Accent).CornerRadius = UDim.new(1, 0)
	local accentGrad = Instance.new("UIGradient")
	accentGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, PALETTE.Gold),
		ColorSequenceKeypoint.new(0.5, PALETTE.Cyan),
		ColorSequenceKeypoint.new(1, PALETTE.Gold),
	})
	accentGrad.Parent = Accent
	task.spawn(function()
		while Accent.Parent do
			accentGrad.Rotation = (accentGrad.Rotation + 1) % 360
			task.wait(0.03)
		end
	end)

	local ColorBar = Instance.new("Frame")
	ColorBar.Size = UDim2.new(1, -16, 0, 16)
	ColorBar.Position = UDim2.new(0, 8, 0, 54)
	ColorBar.BackgroundTransparency = 1
	ColorBar.ZIndex = 3
	ColorBar.Parent = MainFrame

	local sliderKnob = nil
	local qTitle = nil
	local qState = nil
	local qStroke = nil
	local meterFill = nil
	local boatBox = nil
	local atkInfo = nil
	local refreshUIList = {}
	local refreshTabs, refreshQuick, applyTheme

	local dots = {}
	for i, t in ipairs(THEMES) do
		local d = Instance.new("TextButton")
		d.Size = UDim2.new(0, 14, 0, 14)
		d.Position = UDim2.new(0, (i-1)*18, 0.5, -7)
		d.BackgroundColor3 = t.base
		d.Text = ""
		d.AutoButtonColor = false
		d.ZIndex = 4
		d.Parent = ColorBar
		Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
		local st = Instance.new("UIStroke")
		st.Color = t.bright
		st.Thickness = (i == 1) and 1.6 or 1.1
		st.Transparency = (i == 1) and 0 or 0.5
		st.Parent = d
		dots[#dots + 1] = {d=d, st=st, t=t}
		d.MouseButton1Click:Connect(function()
			if applyTheme then applyTheme(t) end
			pulse(d, UDim2.new(0,14,0,14), UDim2.new(0,20,0,20), 0.18)
			for _, o in ipairs(dots) do
				o.st.Transparency = (o.t == t) and 0 or 0.5
				o.st.Thickness = (o.t == t) and 1.6 or 1.1
			end
		end)
	end

	local TabBar = Instance.new("Frame")
	TabBar.Size = UDim2.new(1, -16, 0, 26)
	TabBar.Position = UDim2.new(0, 8, 0, 74)
	TabBar.BackgroundTransparency = 1
	TabBar.ZIndex = 2
	TabBar.Parent = MainFrame

	local function makeTab(text, xs, ws)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(ws, -4, 1, 0)
		b.Position = UDim2.new(xs, 2, 0, 0)
		b.BackgroundColor3 = PALETTE.CardBg
		b.TextColor3 = PALETTE.TextMuted
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.Text = text
		b.ZIndex = 3
		b.Parent = TabBar
		local st = addFrame(b, 1.1, 6, 0.45)
		return b, st
	end
	local tabMainBtn, tabMainSt = makeTab("PVP", 0, 0.34)
	local tabAtkBtn, tabAtkSt = makeTab("FAST ATK", 0.34, 0.33)
	local tabSeaBtn, tabSeaSt = makeTab("SEA", 0.67, 0.33)

	local function makePage()
		local sf = Instance.new("ScrollingFrame")
		sf.Size = UDim2.new(1, -16, 1, -110)
		sf.Position = UDim2.new(0, 8, 0, 104)
		sf.BackgroundTransparency = 1
		sf.ScrollBarThickness = 3
		sf.ScrollBarImageColor3 = PALETTE.Cyan
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.ZIndex = 2
		sf.Parent = MainFrame
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 6)
		lay.Parent = sf
		lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			sf.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 8)
		end)
		return sf
	end
	local mainPage = makePage()
	local attackPage = makePage()
	local seaPage = makePage()

	refreshTabs = function()
		mainPage.Visible = (Settings.ActiveTab == "PVP")
		attackPage.Visible = (Settings.ActiveTab == "FAST")
		seaPage.Visible = (Settings.ActiveTab == "SEA")
		local function paint(b, st, active)
			b.Font = getFont()
			b.BackgroundColor3 = active and PALETTE.CardActive or PALETTE.CardBg
			b.TextColor3 = active and PALETTE.Cyan or PALETTE.TextMuted
			st.Color = active and PALETTE.Cyan or PALETTE.Gold
			st.Transparency = active and 0.15 or 0.55
		end
		paint(tabMainBtn, tabMainSt, Settings.ActiveTab == "PVP")
		paint(tabAtkBtn, tabAtkSt, Settings.ActiveTab == "FAST")
		paint(tabSeaBtn, tabSeaSt, Settings.ActiveTab == "SEA")
	end
	tabMainBtn.MouseButton1Click:Connect(function() Settings.ActiveTab = "PVP"; refreshTabs() end)
	tabAtkBtn.MouseButton1Click:Connect(function() Settings.ActiveTab = "FAST"; refreshTabs() end)
	tabSeaBtn.MouseButton1Click:Connect(function() Settings.ActiveTab = "SEA"; refreshTabs() end)

	-- Quick aim box
	local QuickBox = Instance.new("TextButton")
	QuickBox.Name = "HamoQuickBox"
	QuickBox.Size = UDim2.new(0, 90, 0, 52)
	QuickBox.Position = UDim2.new(0.84, 0, 0.36, 0)
	QuickBox.BackgroundColor3 = PALETTE.VoidBg
	QuickBox.Text = ""
	QuickBox.AutoButtonColor = false
	QuickBox.Visible = false
	QuickBox.ZIndex = 30
	QuickBox.Active = true
	QuickBox.Parent = ScreenGui
	qStroke = addFrame(QuickBox, 1.5, 8, 0.15)

	qTitle = Instance.new("TextLabel")
	qTitle.Size = UDim2.new(1, -6, 0, 18)
	qTitle.Position = UDim2.new(0, 3, 0, 4)
	qTitle.BackgroundTransparency = 1
	qTitle.TextColor3 = PALETTE.GoldBright
	qTitle.TextSize = 10
	qTitle.ZIndex = 31
	qTitle.Parent = QuickBox

	qState = Instance.new("TextLabel")
	qState.Size = UDim2.new(1, -6, 0, 18)
	qState.Position = UDim2.new(0, 3, 0, 24)
	qState.BackgroundTransparency = 1
	qState.Font = Enum.Font.GothamBold
	qState.TextSize = 10
	qState.ZIndex = 31
	qState.Parent = QuickBox

	refreshQuick = function()
		QuickBox.Visible = Settings.AimbotShowBox
		qTitle.Font = getFont()
		qTitle.Text = "🎯 AIMBOT"
		local on = Settings.AimbotEnabled
		qState.Text = on and "● ON" or "○ OFF"
		qState.TextColor3 = on and PALETTE.Cyan or Color3.fromRGB(255,75,105)
		QuickBox.BackgroundColor3 = on and PALETTE.CardActive or Color3.fromRGB(26,12,16)
		qStroke.Color = on and PALETTE.Cyan or Color3.fromRGB(255,75,105)
	end

	local syncCamUI = nil

	makeDraggable(QuickBox, function()
		Settings.AimbotEnabled = not Settings.AimbotEnabled
		refreshQuick()
		pulse(QuickBox, UDim2.new(0,90,0,52), UDim2.new(0,98,0,58), 0.2)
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
			mainScale.Scale = 0.75
			TweenService:Create(mainScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale=1}):Play()
			TweenService:Create(MainFrame, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency=0}):Play()
			task.delay(0.36, function() animBusy = false end)
		else
			TweenService:Create(mainScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Scale=0.8}):Play()
			local f = TweenService:Create(MainFrame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency=0.9})
			f:Play()
			f.Completed:Connect(function()
				if not isMenuOpen then MainFrame.Visible = false end
				animBusy = false
			end)
		end
	end
	makeDraggable(ToggleSquare, function() setMenuVisible(not isMenuOpen) end, 6)

	local function createPill(parent, initial, onToggle)
		local pill = Instance.new("TextButton")
		pill.Size = UDim2.new(0, 50, 0, 22)
		pill.Position = UDim2.new(1, -58, 0.5, -11)
		pill.Text = ""
		pill.AutoButtonColor = false
		pill.ZIndex = 4
		pill.Parent = parent
		addFrame(pill, 1.1, 999, 0.25)
		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 16, 0, 16)
		knob.Position = UDim2.new(0, 3, 0.5, -8)
		knob.BackgroundColor3 = PALETTE.TextMain
		knob.ZIndex = 5
		knob.Parent = pill
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
		local state = initial or false
		local function paint(v)
			state = v
			pill.BackgroundColor3 = v and PALETTE.Cyan or Color3.fromRGB(28,36,44)
			knob.BackgroundColor3 = v and Color3.fromRGB(240,250,255) or PALETTE.TextMain
			local pos = v and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
			TweenService:Create(knob, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position=pos}):Play()
		end
		paint(state)
		pill.MouseButton1Click:Connect(function()
			state = not state
			paint(state)
			if onToggle then onToggle(state) end
		end)
		return paint
	end

	local function createRow(parent, label, defaultVal, initial, hasInput, onToggle, onInput, getter)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, 36)
		row.BackgroundColor3 = PALETTE.CardBg
		row.ZIndex = 3
		row.Parent = parent
		addFrame(row, 1.2, 7, 0.25)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, hasInput and -126 or -66, 1, 0)
		btn.Position = UDim2.new(0, 8, 0, 0)
		btn.BackgroundTransparency = 1
		btn.TextXAlignment = Enum.TextXAlignment.Left
		btn.TextColor3 = PALETTE.TextMain
		btn.TextSize = 11
		btn.ZIndex = 4
		btn.Parent = row
		local box = nil
		if hasInput then
			box = Instance.new("TextBox")
			box.Size = UDim2.new(0, 50, 0, 22)
			box.Position = UDim2.new(1, -116, 0.5, -11)
			box.BackgroundColor3 = PALETTE.VoidBg
			box.TextColor3 = PALETTE.Cyan
			box.TextSize = 11
			box.Text = tostring(defaultVal)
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
			onToggle(v)
			for _, fn in ipairs(refreshUIList) do fn() end
		end)
		local hover = false
		local function paint()
			if getter then state = getter() end
			btn.Font = getFont()
			btn.Text = label
			btn.TextColor3 = state and PALETTE.Cyan or PALETTE.TextMain
			row.BackgroundColor3 = state and PALETTE.CardActive or (hover and PALETTE.CardHover or PALETTE.CardBg)
			paintPill(state)
			if box then box.Font = getFont(); box.TextColor3 = PALETTE.Cyan end
		end
		btn.MouseEnter:Connect(function() hover = true; paint() end)
		btn.MouseLeave:Connect(function() hover = false; paint() end)
		btn.MouseButton1Click:Connect(function()
			state = not state
			onToggle(state)
			paint()
			pulse(row, UDim2.new(1,-4,0,36), UDim2.new(1,-4,0,40), 0.18)
		end)
		paint()
		refreshUIList[#refreshUIList + 1] = paint
		return paint, box
	end

	local function createPresets(parent, presets, getter, onSelect)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, 26)
		row.BackgroundTransparency = 1
		row.ZIndex = 3
		row.Parent = parent
		local btns = {}
		local count = #presets
		local gap = 5
		local total = gap * (count - 1)
		for i, val in ipairs(presets) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1/count, -total/count, 1, 0)
			b.Position = UDim2.new((i-1)/count, (i-1)*(gap/count), 0, 0)
			b.BackgroundColor3 = PALETTE.CardBg
			b.TextColor3 = PALETTE.TextMuted
			b.Font = Enum.Font.Code
			b.TextSize = 11
			b.Text = "⚡ " .. tostring(val)
			b.ZIndex = 4
			b.Parent = row
			local st = addFrame(b, 1, 6, 0.45)
			btns[#btns + 1] = {b=b, st=st, v=val}
			b.MouseButton1Click:Connect(function()
				onSelect(val)
				pulse(b, b.Size, UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, 30), 0.16)
			end)
		end
		local function paint()
			local cur = getter()
			for _, x in ipairs(btns) do
				local active = (cur == x.v)
				x.b.BackgroundColor3 = active and PALETTE.CardActive or PALETTE.CardBg
				x.b.TextColor3 = active and PALETTE.Cyan or PALETTE.TextMuted
				x.st.Color = active and PALETTE.Cyan or PALETTE.Gold
				x.st.Transparency = active and 0.15 or 0.55
			end
		end
		paint()
		refreshUIList[#refreshUIList + 1] = paint
		return paint
	end

	local function makeStepper(parent, text, onMinus, onPlus)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -4, 0, 30)
		row.BackgroundColor3 = PALETTE.CardBg
		row.ZIndex = 3
		row.Parent = parent
		addFrame(row, 1.1, 7, 0.35)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -84, 1, 0)
		lbl.Position = UDim2.new(0, 8, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.TextColor3 = PALETTE.TextMain
		lbl.Font = Enum.Font.Code
		lbl.TextSize = 11
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 4
		lbl.Parent = row
		local function small(txt, x)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0, 32, 0, 22)
			b.Position = UDim2.new(1, x, 0.5, -11)
			b.BackgroundColor3 = PALETTE.CyanDim
			b.TextColor3 = PALETTE.Cyan
			b.Font = Enum.Font.GothamBold
			b.TextSize = 14
			b.Text = txt
			b.ZIndex = 4
			b.Parent = row
			addFrame(b, 1, 6, 0.35)
			return b
		end
		local minus = small("-", -72)
		local plus = small("+", -36)
		minus.MouseButton1Click:Connect(onMinus)
		plus.MouseButton1Click:Connect(onPlus)
		return lbl
	end

	local function restoreSpeed()
		local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = 16 end
	end
	local function restoreJump()
		local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if h then h.UseJumpPower = false; h.JumpHeight = 7.2 end
	end

	local paintSpeedRow, speedBox, paintJumpRow, jumpBox
	local paintSpeedPresets, paintJumpPresets
	local function syncSpeed(val)
		Settings.SpeedValue = val
		if speedBox then speedBox.Text = tostring(val) end
		if paintSpeedRow then paintSpeedRow() end
		if paintSpeedPresets then paintSpeedPresets() end
	end
	local function syncJump(val)
		Settings.JumpValue = val
		if jumpBox then jumpBox.Text = tostring(val) end
		if paintJumpRow then paintJumpRow() end
		if paintJumpPresets then paintJumpPresets() end
	end

	paintSpeedRow, speedBox = createRow(mainPage, "⚡ SPEED", Settings.SpeedValue, Settings.SpeedEnabled, true,
		function(v) Settings.SpeedEnabled = v; if not v then restoreSpeed() end end,
		function(n) if ALLOWED_SPEEDS[n] then syncSpeed(n) elseif speedBox then speedBox.Text = tostring(Settings.SpeedValue) end end)
	paintSpeedPresets = createPresets(mainPage, SPEED_PRESETS, function() return Settings.SpeedValue end,
		function(v) Settings.SpeedEnabled = true; syncSpeed(v) end)

	paintJumpRow, jumpBox = createRow(mainPage, "🦘 JUMP", Settings.JumpValue, Settings.JumpEnabled, true,
		function(v) Settings.JumpEnabled = v; if not v then restoreJump() end end,
		function(n) if ALLOWED_JUMPS[n] then syncJump(n) elseif jumpBox then jumpBox.Text = tostring(Settings.JumpValue) end end)
	paintJumpPresets = createPresets(mainPage, JUMP_PRESETS, function() return Settings.JumpValue end,
		function(v) Settings.JumpEnabled = true; syncJump(v) end)

	createRow(mainPage, "👁 ESP PLAYERS", nil, Settings.PlayerESP, false, function(v) Settings.PlayerESP = v; updatePlayerESP() end)
	createRow(mainPage, "🍎 ESP FRUITS", nil, Settings.FruitESP, false, function(v) setFruitESP(v) end)
	createRow(mainPage, "🌊 WATER WALK", nil, Settings.WaterWalk, false, function(v) Settings.WaterWalk = v end)
	createRow(mainPage, "⚙ ANTI LAG", nil, Settings.AntiLagUsed, false, function(v)
		if v then applyAntiLag() else Settings.AntiLagUsed = false end
	end, nil, function() return Settings.AntiLagUsed end)

	local paintAimRow = createRow(mainPage, "🎯 AIMBOT", nil, Settings.AimbotShowBox, false, function(v)
		Settings.AimbotShowBox = v
		Settings.AimbotEnabled = v
		refreshQuick()
	end, nil, function() return Settings.AimbotShowBox end)

	local aimDistLbl
	aimDistLbl = makeStepper(mainPage, "🎯 AIM DIST: " .. Settings.MaxAimDist,
		function() Settings.MaxAimDist = math.max(50, Settings.MaxAimDist - 50); aimDistLbl.Text = "🎯 AIM DIST: " .. Settings.MaxAimDist end,
		function() Settings.MaxAimDist = math.min(1500, Settings.MaxAimDist + 50); aimDistLbl.Text = "🎯 AIM DIST: " .. Settings.MaxAimDist end)

	syncCamUI = function()
		paintAimRow()
		refreshQuick()
		for _, fn in ipairs(refreshUIList) do fn() end
	end

	-- Fast attack page
	atkInfo = Instance.new("TextLabel")
	atkInfo.Size = UDim2.new(1, -4, 0, 20)
	atkInfo.BackgroundTransparency = 1
	atkInfo.Text = "⚔ Swords & Guns only — Fruits excluded"
	atkInfo.TextColor3 = PALETTE.Cyan
	atkInfo.Font = Enum.Font.Code
	atkInfo.TextSize = 10
	atkInfo.TextXAlignment = Enum.TextXAlignment.Center
	atkInfo.ZIndex = 3
	atkInfo.Parent = attackPage
	refreshUIList[#refreshUIList + 1] = function()
		atkInfo.TextColor3 = PALETTE.Cyan
	end

	createRow(attackPage, "⚔ FAST ATTACK", nil, Settings.FastAttack, false, function(v) Settings.FastAttack = v end)
	createRow(attackPage, "🎯 MULTI TARGET", nil, Settings.MultiTarget, false, function(v) Settings.MultiTarget = v end)
	createRow(attackPage, "📍 AUTO PROX", nil, Settings.AutoProximity, false, function(v) Settings.AutoProximity = v end)
	createRow(attackPage, "🧭 AUTO FACE", nil, Settings.AutoFace, false, function(v) Settings.AutoFace = v end)

	local delayLbl
	delayLbl = makeStepper(attackPage, string.format("⚔ DELAY: %.2fs", Settings.AttackDelay),
		function() Settings.AttackDelay = math.max(0.02, Settings.AttackDelay - 0.02); delayLbl.Text = string.format("⚔ DELAY: %.2fs", Settings.AttackDelay) end,
		function() Settings.AttackDelay = math.min(0.50, Settings.AttackDelay + 0.02); delayLbl.Text = string.format("⚔ DELAY: %.2fs", Settings.AttackDelay) end)
	local rangeLbl
	rangeLbl = makeStepper(attackPage, string.format("⚔ RANGE: %d", Settings.AttackRange),
		function() Settings.AttackRange = math.max(10, Settings.AttackRange - 10); rangeLbl.Text = string.format("⚔ RANGE: %d", Settings.AttackRange) end,
		function() Settings.AttackRange = math.min(300, Settings.AttackRange + 10); rangeLbl.Text = string.format("⚔ RANGE: %d", Settings.AttackRange) end)

	-- Sea page
	createRow(seaPage, "⛵ BOAT SPEED", nil, Settings.BoatSpeedEnabled, false, function(v) Settings.BoatSpeedEnabled = v end)

	local meter = Instance.new("Frame")
	meter.Size = UDim2.new(1, -4, 0, 66)
	meter.BackgroundColor3 = PALETTE.CardBg
	meter.ZIndex = 3
	meter.Parent = seaPage
	addFrame(meter, 1.2, 7, 0.25)
	local meterLbl = Instance.new("TextLabel")
	meterLbl.Size = UDim2.new(1, -72, 0, 20)
	meterLbl.Position = UDim2.new(0, 8, 0, 5)
	meterLbl.BackgroundTransparency = 1
	meterLbl.Text = string.format("⛵ BOAT: %d / %d", Settings.BoatSpeed, MAX_BOAT_SPEED)
	meterLbl.TextColor3 = PALETTE.TextMain
	meterLbl.Font = Enum.Font.Code
	meterLbl.TextSize = 11
	meterLbl.TextXAlignment = Enum.TextXAlignment.Left
	meterLbl.ZIndex = 4
	meterLbl.Parent = meter
	boatBox = Instance.new("TextBox")
	boatBox.Size = UDim2.new(0, 58, 0, 20)
	boatBox.Position = UDim2.new(1, -64, 0, 5)
	boatBox.BackgroundColor3 = PALETTE.VoidBg
	boatBox.TextColor3 = PALETTE.Cyan
	boatBox.Font = Enum.Font.Code
	boatBox.TextSize = 11
	boatBox.Text = tostring(Settings.BoatSpeed)
	boatBox.ClearTextOnFocus = false
	boatBox.ZIndex = 4
	boatBox.Parent = meter
	addFrame(boatBox, 1, 6, 0.35)
	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, -14, 0, 28)
	hit.Position = UDim2.new(0, 7, 0, 30)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.ZIndex = 4
	hit.Parent = meter
	local meterBg = Instance.new("Frame")
	meterBg.Size = UDim2.new(1, 0, 0, 10)
	meterBg.Position = UDim2.new(0, 0, 0.5, -5)
	meterBg.BackgroundColor3 = Color3.fromRGB(28,36,44)
	meterBg.ZIndex = 4
	meterBg.Parent = hit
	Instance.new("UICorner", meterBg).CornerRadius = UDim.new(1, 0)
	meterFill = Instance.new("Frame")
	meterFill.Size = UDim2.new(Settings.BoatSpeed / MAX_BOAT_SPEED, 0, 1, 0)
	meterFill.BackgroundColor3 = PALETTE.Cyan
	meterFill.ZIndex = 5
	meterFill.Parent = meterBg
	Instance.new("UICorner", meterFill).CornerRadius = UDim.new(1, 0)
	sliderKnob = Instance.new("Frame")
	sliderKnob.Size = UDim2.new(0, 16, 0, 18)
	sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
	sliderKnob.Position = UDim2.new(Settings.BoatSpeed / MAX_BOAT_SPEED, 0, 0.5, 0)
	sliderKnob.BackgroundColor3 = PALETTE.GoldBright
	sliderKnob.ZIndex = 6
	sliderKnob.Parent = meterBg
	Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(0, 5)
	local function setBoat(val)
		local c = math.clamp(math.floor(val + 0.5), 0, MAX_BOAT_SPEED)
		Settings.BoatSpeed = c
		local fr = c / MAX_BOAT_SPEED
		meterFill.Size = UDim2.new(fr, 0, 1, 0)
		sliderKnob.Position = UDim2.new(fr, 0, 0.5, 0)
		meterLbl.Text = string.format("⛵ BOAT: %d / %d", c, MAX_BOAT_SPEED)
		boatBox.Text = tostring(c)
	end
	boatBox.FocusLost:Connect(function()
		local n = tonumber(boatBox.Text)
		if n then setBoat(n) else boatBox.Text = tostring(Settings.BoatSpeed) end
	end)
	local sliding = false
	local function fromX(x)
		local ax = meterBg.AbsolutePosition.X
		local aw = meterBg.AbsoluteSize.X
		if aw <= 0 then return end
		setBoat(math.clamp((x - ax) / aw, 0, 1) * MAX_BOAT_SPEED)
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			fromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			fromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	-- Theme apply (updates everything)
	applyTheme = function(t)
		PALETTE.Gold = t.base
		PALETTE.GoldBright = t.bright
		PALETTE.GoldDark = t.dark
		PALETTE.Cyan = t.bright
		PALETTE.CyanDim = t.dark
		for _, x in ipairs(themeTargets) do
			if x.s and x.s.Parent then
				x.s.Color = t.base
				if x.g and x.g.Parent then
					x.g.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, t.bright),
						ColorSequenceKeypoint.new(0.5, t.base),
						ColorSequenceKeypoint.new(1, t.dark),
					})
				end
			end
		end
		accentGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.base),
			ColorSequenceKeypoint.new(0.5, t.bright),
			ColorSequenceKeypoint.new(1, t.base),
		})
		Title.TextColor3 = t.bright
		ToggleLabel.TextColor3 = t.bright
		if qTitle and qTitle.Parent then qTitle.TextColor3 = t.bright end
		if sliderKnob and sliderKnob.Parent then sliderKnob.BackgroundColor3 = t.bright end
		if meterFill and meterFill.Parent then meterFill.BackgroundColor3 = t.bright end
		if boatBox and boatBox.Parent then boatBox.TextColor3 = t.bright end
		if atkInfo and atkInfo.Parent then atkInfo.TextColor3 = t.bright end
		if circleStroke and circleStroke.Parent then circleStroke.Color = t.bright end
		if refreshTabs then refreshTabs() end
		if refreshQuick then refreshQuick() end
		for _, fn in ipairs(refreshUIList) do fn() end
		if Settings.PlayerESP then updatePlayerESP() end
		for _, bill in pairs(fruitTags) do
			if bill and bill.Parent then
				local lbl = bill:FindFirstChild("Label")
				if lbl then lbl.TextColor3 = t.bright end
			end
		end
	end

	-- Combined update loop (lag-friendly)
	local lastScan, lastRay, lastWater, lastAtkScan, lastBoat = 0, 0, 0, 0, 0
	local blocked = false
	local waterActive = true
	local cachedTargets = {}

	RunService.RenderStepped:Connect(function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		Camera = Workspace.CurrentCamera
		local now = os.clock()

		-- Water walk throttled
		if now - lastWater > 0.05 then
			lastWater = now
			if Settings.WaterWalk and root then
				waterActive = true
				if root.Position.Y > WATER_Y + 0.5 then
					waterPart.CanCollide = true
					waterPart.Position = Vector3.new(root.Position.X, WATER_Y - WATER_T / 2, root.Position.Z)
				else
					waterPart.CanCollide = false
					waterPart.Position = Vector3.new(0, -500, 0)
				end
			elseif waterActive then
				waterActive = false
				waterPart.CanCollide = false
				waterPart.Position = Vector3.new(0, -500, 0)
			end
		end

		-- Speed + Jump
		if hum and root then
			if Settings.SpeedEnabled then
				local desired = ALLOWED_SPEEDS[Settings.SpeedValue] and Settings.SpeedValue or 100
				if now - lastRay > 0.05 then
					lastRay = now
					rayParams.FilterDescendantsInstances = { char, waterPart }
					local dir = hum.MoveDirection
					blocked = false
					if dir.Magnitude > 0.05 then
						local hit = Workspace:Raycast(root.Position, dir.Unit * 2.5, rayParams)
						if hit and hit.Distance < 1.9 then blocked = true end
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

		-- Target scan throttled
		if now - lastScan > 0.15 then
			lastScan = now
			currentTargetPart = getClosestTarget()
		end
		if currentTargetPart and not currentTargetPart.Parent then
			currentTargetPart = nil
		end

		-- Target circle
		if not isAimActive() or not currentTargetPart or not currentTargetPart.Parent then
			if TargetCircle.Visible then TargetCircle.Visible = false end
		else
			local cam = Workspace.CurrentCamera
			if cam then
				local tv, ton = cam:WorldToViewportPoint(currentTargetPart.Position)
				if ton then
					TargetCircle.Visible = true
					TargetCircle.Position = UDim2.new(0, tv.X, 0, tv.Y)
				else
					TargetCircle.Visible = false
				end
			else
				TargetCircle.Visible = false
			end
		end
	end)

	RunService.Heartbeat:Connect(function()
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not char or not root or not hum or hum.Health <= 0 then return end
		local now = os.clock()

		if now - lastBoat > 0.08 then
			lastBoat = now
			pcall(updateBoat, char)
		end

		local tool = char:FindFirstChildOfClass("Tool")
		if not tool then return end
		if isFruitTool(tool) then return end

		if now - lastAtkScan > 0.08 then
			lastAtkScan = now
			cachedTargets = getTargets(root.Position)
		end
		if not ((Settings.FastAttack or Settings.AutoProximity) and #cachedTargets > 0) then return end
		if now - lastAttack >= Settings.AttackDelay then
			lastAttack = now
			pcall(doAttack, cachedTargets, tool)
		end
	end)

	LangBtn.MouseButton1Click:Connect(function()
		Settings.FontBold = not Settings.FontBold
		Title.Font = getFont()
		if refreshTabs then refreshTabs() end
		for _, fn in ipairs(refreshUIList) do fn() end
		if refreshQuick then refreshQuick() end
		if Settings.PlayerESP then updatePlayerESP() end
	end)

	if refreshTabs then refreshTabs() end
	if refreshQuick then refreshQuick() end
	setMenuVisible(true)
end

local ok, err = pcall(main)
if ok then
	print("[HAMO] LOADED OK")
else
	warn("[HAMO ERROR] " .. tostring(err))
end

local function main()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local Workspace = game:GetService("Workspace")
	local Lighting = game:GetService("Lighting")
	local LP = Players.LocalPlayer
	local Camera = Workspace.CurrentCamera
	local vim = nil
	pcall(function() vim = game:GetService("VirtualInputManager") end)

	local MAX_BOAT = 500
	local SPEEDS = { 100, 200, 300 }
	local JUMPS = { 100, 200, 300 }
	local ALLOW_SP = { [100] = true, [200] = true, [300] = true }
	local ALLOW_JP = { [100] = true, [200] = true, [300] = true }

	local S = {
		Bold = false, SpOn = false, SpV = 100, JpOn = false, JpV = 100,
		Water = true, EspP = false, EspF = false, AimBox = false, AimOn = false,
		AimDist = 800, AntiLag = false, Tab = "PVP", Silent = true, TeamChk = false,
		Part = "Head", Fast = false, Prox = true, Multi = true, Face = false,
		Delay = 0.06, Range = 75, MaxT = 12, BoatOn = false, BoatV = 120,
	}

	local function F() return S.Bold and Enum.Font.GothamBold or Enum.Font.Code end

	-- ===== GATE =====
	local pg0 = LP:WaitForChild("PlayerGui")
	if pg0:FindFirstChild("HamoGate") then pg0.HamoGate:Destroy() end
	local G = Instance.new("ScreenGui")
	G.Name = "HamoGate"
	G.ResetOnSpawn = false
	G.IgnoreGuiInset = true
	G.DisplayOrder = 999999
	G.Parent = pg0
	local L = Instance.new("Frame")
	L.Size = UDim2.fromScale(1, 1)
	L.BackgroundColor3 = Color3.fromRGB(6, 5, 6)
	L.BorderSizePixel = 0
	L.Parent = G
	local LT = Instance.new("TextLabel")
	LT.Size = UDim2.new(1, 0, 0, 60)
	LT.Position = UDim2.new(0, 0, 0.5, -30)
	LT.BackgroundTransparency = 1
	LT.Text = "hamo👻"
	LT.TextColor3 = Color3.fromRGB(255, 92, 104)
	LT.Font = Enum.Font.GothamBlack
	LT.TextSize = 40
	LT.Parent = L
	local PF = Instance.new("Frame")
	PF.Size = UDim2.fromOffset(250, 150)
	PF.AnchorPoint = Vector2.new(0.5, 0.5)
	PF.Position = UDim2.fromScale(0.5, 0.5)
	PF.BackgroundColor3 = Color3.fromRGB(14, 10, 11)
	PF.BorderSizePixel = 0
	PF.Visible = false
	PF.Parent = G
	Instance.new("UICorner", PF).CornerRadius = UDim.new(0, 10)
	local pst = Instance.new("UIStroke")
	pst.Color = Color3.fromRGB(214, 32, 44)
	pst.Thickness = 1.8
	pst.Parent = PF
	local PT = Instance.new("TextLabel")
	PT.Size = UDim2.new(1, -16, 0, 32)
	PT.Position = UDim2.fromOffset(8, 6)
	PT.BackgroundTransparency = 1
	PT.Text = "hamo👻"
	PT.TextColor3 = Color3.fromRGB(255, 92, 104)
	PT.Font = Enum.Font.GothamBlack
	PT.TextSize = 20
	PT.Parent = PF
	local PB = Instance.new("TextBox")
	PB.Size = UDim2.new(1, -28, 0, 32)
	PB.Position = UDim2.fromOffset(14, 46)
	PB.BackgroundColor3 = Color3.fromRGB(7, 6, 7)
	PB.PlaceholderText = "Password..."
	PB.Text = ""
	PB.TextColor3 = Color3.fromRGB(236, 226, 228)
	PB.Font = Enum.Font.Code
	PB.TextSize = 14
	PB.ClearTextOnFocus = false
	PB.Parent = PF
	Instance.new("UICorner", PB).CornerRadius = UDim.new(0, 7)
	local PBt = Instance.new("TextButton")
	PBt.Size = UDim2.new(1, -28, 0, 32)
	PBt.Position = UDim2.fromOffset(14, 86)
	PBt.BackgroundColor3 = Color3.fromRGB(92, 18, 24)
	PBt.Text = "UNLOCK"
	PBt.TextColor3 = Color3.fromRGB(255, 120, 130)
	PBt.Font = Enum.Font.GothamBold
	PBt.TextSize = 14
	PBt.Parent = PF
	Instance.new("UICorner", PBt).CornerRadius = UDim.new(0, 7)
	local PE = Instance.new("TextLabel")
	PE.Size = UDim2.new(1, -16, 0, 20)
	PE.Position = UDim2.fromOffset(8, 122)
	PE.BackgroundTransparency = 1
	PE.Text = ""
	PE.TextColor3 = Color3.fromRGB(255, 75, 105)
	PE.Font = Enum.Font.Code
	PE.TextSize = 12
	PE.Parent = PF

	local started = false
	local function build()
		if started then return end
		started = true
		if G and G.Parent then G:Destroy() end

		local parentGui = LP:WaitForChild("PlayerGui")
		if parentGui:FindFirstChild("HamoHubGui") then parentGui.HamoHubGui:Destroy() end

		local conns = {}
		local unloaded = false

		local function drag(go, onClick, th, mt)
			th = th or 4
			local tg = mt or go
			local dr, ds, sp, mv = false, Vector2.zero, UDim2.new(), false
			local cn = {}
			local function clr()
				dr = false
				for _, c in ipairs(cn) do c:Disconnect() end
				table.clear(cn)
			end
			go.InputBegan:Connect(function(i)
				if i.UserInputType ~= Enum.UserInputType.MouseButton1
					and i.UserInputType ~= Enum.UserInputType.Touch then return end
				dr = true; mv = false
				ds = Vector2.new(i.Position.X, i.Position.Y)
				sp = tg.Position
				cn[#cn + 1] = UserInputService.InputChanged:Connect(function(c)
					if not dr then return end
					if c.UserInputType ~= Enum.UserInputType.MouseMovement
						and c.UserInputType ~= Enum.UserInputType.Touch then return end
					local d = Vector2.new(c.Position.X, c.Position.Y) - ds
					if d.Magnitude > th then mv = true end
					if mv then
						tg.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
					end
				end)
				cn[#cn + 1] = UserInputService.InputEnded:Connect(function(e)
					if e.UserInputType ~= Enum.UserInputType.MouseButton1
						and e.UserInputType ~= Enum.UserInputType.Touch then return end
					local was = not mv
					clr()
					if was and onClick then onClick() end
				end)
			end)
		end

		local WATER_Y, WATER_T, WATER_S = -1.8, 12, 60
		local water = Instance.new("Part")
		water.Name = "HamoWaterPlatform"
		water.Anchored = true
		water.CanCollide = true
		water.Transparency = 1
		water.Size = Vector3.new(WATER_S, WATER_T, WATER_S)
		water.Position = Vector3.new(0, -500, 0)
		water.Parent = Workspace

		local FK = {
			"bomb","spike","chop","spring","kil","spin","bird","smoke","flame","ice","sand","dark",
			"diamond","light","rubber","barrier","magma","quake","buddha","love","spider","sound",
			"phoenix","portal","rumble","pain","blizzard","gravity","mammoth","trex","dough","shadow",
			"venom","control","gas","spirit","leopard","kitsune","yeti","dragon"
		}
		local function isFruit(t)
			if not t or not t:IsA("Tool") then return false end
			if t:GetAttribute("FruitName") ~= nil or t:GetAttribute("IsFruit") == true then return true end
			local l = string.lower(t.Name)
			if string.find(l, "fruit", 1, true) then return true end
			for _, k in ipairs(FK) do
				if string.find(l, k, 1, true)
					and not string.find(l, "talon", 1, true)
					and not string.find(l, "storm", 1, true) then return true end
			end
			return false
		end

		local function bodyOf(ch)
			if not ch then return nil end
			return ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso")
				or ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Head")
		end
		local function teamCol(pl)
			local t = pl.Team and string.lower(pl.Team.Name) or ""
			if string.find(t, "marine", 1, true) then return Color3.fromRGB(56, 218, 255) end
			return Color3.fromRGB(255, 42, 85)
		end
		local function clearEsp()
			for _, pl in ipairs(Players:GetPlayers()) do
				local b = pl.Character and bodyOf(pl.Character)
				local e = b and b:FindFirstChild("HamoPlayerESP")
				if e then pcall(function() e:Destroy() end) end
			end
		end
		local function updEsp(myRoot)
			if not S.EspP then clearEsp(); return end
			if not myRoot then myRoot = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") end
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= LP and pl.Character then
					local b = bodyOf(pl.Character)
					local h = pl.Character:FindFirstChildOfClass("Humanoid")
					local same = S.TeamChk and pl.Team == LP.Team
					if b and h and h.Health > 0 and not same then
						local bill = b:FindFirstChild("HamoPlayerESP")
						if not bill then
							bill = Instance.new("BillboardGui")
							bill.Name = "HamoPlayerESP"
							bill.Adornee = b
							bill.Size = UDim2.new(0, 220, 0, 40)
							bill.StudsOffset = Vector3.new(0, 2.7, 0)
							bill.AlwaysOnTop = true
							bill.MaxDistance = math.huge
							bill.Parent = b
							local lbl = Instance.new("TextLabel")
							lbl.Name = "Label"
							lbl.Size = UDim2.new(1, 0, 1, 0)
							lbl.BackgroundTransparency = 1
							lbl.TextStrokeTransparency = 0.2
							lbl.Font = Enum.Font.Code
							lbl.TextSize = 13
							lbl.Parent = bill
						end
						local lbl = bill:FindFirstChild("Label")
						if lbl then
							lbl.TextColor3 = teamCol(pl)
							if myRoot then
								lbl.Text = string.format("👁 [ %s | %dm ]", pl.Name,
									math.floor((myRoot.Position - b.Position).Magnitude))
							else
								lbl.Text = string.format("👁 [ %s ]", pl.Name)
							end
						end
					elseif b and b:FindFirstChild("HamoPlayerESP") then
						pcall(function() b.HamoPlayerESP:Destroy() end)
					end
				end
			end
		end
		Players.PlayerRemoving:Connect(function(pl)
			local b = pl.Character and bodyOf(pl.Character)
			if b and b:FindFirstChild("HamoPlayerESP") then pcall(function() b.HamoPlayerESP:Destroy() end) end
		end)

		local targetPart = nil
		local function aimActive() return (not unloaded) and S.AimBox and S.AimOn end
		local function closestTarget()
			local ch = LP.Character
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			if not root then return nil end
			local best, bd = nil, S.AimDist
			for _, pl in ipairs(Players:GetPlayers()) do
				if pl ~= LP and pl.Character then
					if not (S.TeamChk and pl.Team == LP.Team) then
						local h = pl.Character:FindFirstChildOfClass("Humanoid")
						local p = pl.Character:FindFirstChild(S.Part) or pl.Character:FindFirstChild("HumanoidRootPart")
						if h and h.Health > 0 and p then
							local d = (root.Position - p.Position).Magnitude
							if d < bd then bd = d; best = p end
						end
					end
				end
			end
			return best
		end

		pcall(function()
			if hookmetamethod and getnamecallmethod then
				local old
				old = hookmetamethod(game, "__namecall", function(self, ...)
					if unloaded then return old(self, ...) end
					local m = getnamecallmethod()
					if aimActive() and S.Silent and targetPart and targetPart.Parent
						and (m == "FireServer" or m == "InvokeServer") then
						local n = self.Name
						if not (string.find(n, "Analytics", 1, true)
							or string.find(n, "HumanoidActivity", 1, true)
							or string.find(n, "Ping", 1, true)
							or string.find(n, "Telemetry", 1, true)
							or n == "Location"
							or string.find(n, "BoatSnapshot", 1, true)) then
							local args = { ... }
							local tp = targetPart.Position
							local cam = Workspace.CurrentCamera
							local mod = false
							for i = 1, #args do
								local v = args[i]
								local t = typeof(v)
								if t == "CFrame" then
									args[i] = CFrame.new(v.Position, tp); mod = true
								elseif t == "Vector3" then
									if cam and v.Magnitude > 0.5 and v.Magnitude < 1.5 then
										args[i] = (tp - cam.CFrame.Position).Unit; mod = true
									elseif v.Magnitude > 5 then
										args[i] = tp; mod = true
									end
								end
							end
							if mod then return old(self, table.unpack(args)) end
						end
					end
					return old(self, ...)
				end)
			end
		end)

		local lastBoatScan, boatSeat = 0, nil
		local function updateBoat(ch)
			if not S.BoatOn then return end
			local h = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			local seat = h and h.SeatPart
			if not (seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat"))) then
				if not root then return end
				local now = os.clock()
				if now - lastBoatScan >= 1 then
					lastBoatScan = now; boatSeat = nil
					local boats = Workspace:FindFirstChild("Boats")
					if boats then
						for _, m in ipairs(boats:GetChildren()) do
							local s = m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
							local p = m.PrimaryPart or s
							if s and p and (p.Position - root.Position).Magnitude <= 30 then
								boatSeat = s; break
							end
						end
					end
				end
				seat = boatSeat
			end
			if not seat or not seat.Parent or not seat:IsA("VehicleSeat") then return end
			local cap = math.clamp(S.BoatV, 0, MAX_BOAT)
			seat.MaxSpeed = cap
			local thr = (seat.ThrottleFloat ~= 0 and seat.ThrottleFloat) or seat.Throttle
			if math.abs(thr) > 0.05 then
				local look = seat.CFrame.LookVector
				local dir = Vector3.new(look.X, 0, look.Z)
				if dir.Magnitude > 0.001 then
					dir = dir.Unit * thr
					seat.AssemblyLinearVelocity = Vector3.new(dir.X * cap, seat.AssemblyLinearVelocity.Y, dir.Z * cap)
				end
			end
		end

		local function doAntiLag()
			if S.AntiLag then return end
			S.AntiLag = true
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 9e9
			task.spawn(function()
				local q, i, n = { Workspace }, 1, 0
				while i <= #q do
					if unloaded then break end
					local c = q[i]; i = i + 1
					if c ~= Workspace then
						if c:IsA("BasePart") then c.Material = Enum.Material.SmoothPlastic; c.Reflectance = 0
						elseif c:IsA("Decal") or c:IsA("Texture") then c.Transparency = 1
						elseif c:IsA("ParticleEmitter") or c:IsA("Trail") then c.Enabled = false end
					end
					if c == Workspace or c:IsA("Model") or c:IsA("Folder") or c:IsA("Tool") or c:IsA("BasePart") then
						for _, ch in ipairs(c:GetChildren()) do q[#q + 1] = ch end
					end
					n = n + 1
					if n % 400 == 0 then task.wait() end
				end
			end)
		end

		local BW = {
			"dealer","gacha","shop","random","vendor","npc","quest","raid","mastery","awakening",
			"title","boat","ship","island","boss","arena","door","tree","rock","water","ocean",
			"spawn","mesh","cylinder"
		}
		local function blocked(t)
			local l = " " .. string.lower(t or "") .. " "
			for _, w in ipairs(BW) do
				if string.find(l, " " .. w .. " ", 1, true) then return true end
			end
			return false
		end
		local function inNPC(o)
			local c = o
			while c and c ~= Workspace do
				local n = string.lower(c.Name)
				if n == "npcs" or blocked(n) then return true end
				if c:IsA("Model") and c:FindFirstChildOfClass("Humanoid")
					and not Players:GetPlayerFromCharacter(c) then return true end
				c = c.Parent
			end
			return false
		end
		local function cleanFruit(r)
			local n = tostring(r or "")
			n = n:gsub("%s*[Ff][Rr][Uu][Ii][Tt]%s*", " ")
			return (n:gsub("^%s+", ""):gsub("%s+$", ""))
		end
		local function fruitEntry(o)
			if not o or not o.Parent or inNPC(o) then return nil end
			local c = o
			while c and c ~= Workspace do
				if c:IsA("Backpack") or Players:GetPlayerFromCharacter(c) then return nil end
				c = c.Parent
			end
			if o:IsA("Tool") then
				local h = o:FindFirstChild("Handle")
				if h and h:IsA("BasePart") and string.find(string.lower(o.Name), "fruit", 1, true) then
					local cl = cleanFruit(o.Name)
					if cl ~= "" and not blocked(cl) then return o, h, cl end
				end
			elseif o:IsA("Model") then
				local raw = tostring(o:GetAttribute("FruitName") or o.Name)
				if string.find(string.lower(raw), "fruit", 1, true) or o:GetAttribute("FruitName") ~= nil then
					if o:FindFirstChildOfClass("Humanoid") then return nil end
					local a = o.PrimaryPart or o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart")
					local cl = cleanFruit(raw)
					if a and cl ~= "" and not blocked(cl) then return o, a, cl end
				end
			end
			return nil
		end
		local fTags, fConns = {}, {}
		local function clearFruit()
			for k, b in pairs(fTags) do
				if b and b.Parent then b:Destroy() end
				fTags[k] = nil
			end
		end
		local function attachFruit(cont, anch, nm)
			local bill = fTags[cont]
			if not bill or not bill.Parent then
				bill = Instance.new("BillboardGui")
				bill.Name = "HamoFruit"
				bill.Size = UDim2.new(0, 160, 0, 30)
				bill.StudsOffset = Vector3.new(0, 2.3, 0)
				bill.AlwaysOnTop = true
				bill.Parent = cont
				local lbl = Instance.new("TextLabel")
				lbl.Name = "Label"
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.TextColor3 = Color3.fromRGB(255, 90, 100)
				lbl.TextStrokeTransparency = 0.2
				lbl.TextSize = 15
				lbl.Parent = bill
				fTags[cont] = bill
			end
			bill.Adornee = anch
			local lbl = bill:FindFirstChild("Label")
			if lbl then lbl.Font = F(); lbl.Text = "🍎 " .. nm end
		end
		local function scanFruit()
			if not S.EspF then return end
			task.spawn(function()
				local q, i, n = { Workspace }, 1, 0
				while i <= #q do
					if not S.EspF or unloaded then break end
					local c = q[i]; i = i + 1
					if c ~= Workspace and (c:IsA("Tool") or c:IsA("Model")) then
						local co, a, nm = fruitEntry(c)
						if co and a and nm then attachFruit(co, a, nm) end
					end
					if c == Workspace or c:IsA("Model") or c:IsA("Folder") or c:IsA("Tool") then
						for _, ch in ipairs(c:GetChildren()) do q[#q + 1] = ch end
					end
					n = n + 1
					if n % 400 == 0 then task.wait() end
				end
			end)
		end
		local function setFruit(on)
			S.EspF = on
			for _, c in ipairs(fConns) do c:Disconnect() end
			table.clear(fConns)
			if not on then clearFruit(); return end
			fConns[#fConns + 1] = Workspace.DescendantAdded:Connect(function(o)
				if o:IsA("Tool") or o:IsA("Model") then
					task.defer(function()
						if not S.EspF or unloaded then return end
						local co, a, nm = fruitEntry(o)
						if co and a and nm then attachFruit(co, a, nm) end
					end)
				end
			end)
			fConns[#fConns + 1] = Workspace.DescendantRemoving:Connect(function(o)
				local b = fTags[o]
				if b then
					if b.Parent then b:Destroy() end
					fTags[o] = nil
				end
			end)
			task.spawn(scanFruit)
		end

		local P = {
			Void = Color3.fromRGB(7, 6, 7), Card = Color3.fromRGB(17, 12, 13),
			Hover = Color3.fromRGB(26, 15, 16), Active = Color3.fromRGB(40, 14, 16),
			Head = Color3.fromRGB(12, 8, 9), G = Color3.fromRGB(214, 32, 44),
			GB = Color3.fromRGB(255, 92, 104), GD = Color3.fromRGB(52, 8, 12),
			C = Color3.fromRGB(255, 72, 86), CD = Color3.fromRGB(92, 18, 24),
			TM = Color3.fromRGB(236, 226, 228), TMu = Color3.fromRGB(160, 140, 144),
		}
		local TH = {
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
		}
		local tTg = {}
		local function frame(i, th, r, tr)
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = i
			local s = Instance.new("UIStroke"); s.Color = P.G; s.Thickness = th or 1.6
			s.Transparency = tr or 0.15; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = i
			local g = Instance.new("UIGradient")
			g.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, P.GB),
				ColorSequenceKeypoint.new(0.5, P.G),
				ColorSequenceKeypoint.new(1, P.GD),
			})
			g.Rotation = 90; g.Parent = s
			tTg[#tTg + 1] = { s = s, g = g }
			return s
		end
		local function pulse(i, bs, pk, du)
			if not i or not i.Parent then return end
			TweenService:Create(i, TweenInfo.new(du * 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = pk }):Play()
			task.delay(du * 0.4, function()
				if i and i.Parent then
					TweenService:Create(i, TweenInfo.new(du * 0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = bs }):Play()
				end
			end)
		end

		local Gui = Instance.new("ScreenGui")
		Gui.Name = "HamoHubGui"
		Gui.ResetOnSpawn = false
		Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		Gui.IgnoreGuiInset = true
		Gui.Parent = parentGui

		local shutdownAutoFarm
		local function unload()
			if unloaded then return end
			unloaded = true
			if shutdownAutoFarm then pcall(shutdownAutoFarm) end
			S.AimOn = false; S.AimBox = false; S.Silent = false
			S.EspP = false; S.EspF = false; S.SpOn = false; S.JpOn = false
			S.Fast = false; S.Prox = false
			for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
			table.clear(conns)
			local ch = LP.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = 16; hum.UseJumpPower = false; hum.JumpHeight = 7.2 end
			pcall(clearEsp)
			pcall(clearFruit)
			pcall(function() if water then water:Destroy() end end)
			pcall(function() if Gui then Gui:Destroy() end end)
			print("[HAMO] UNLOADED")
		end

		local boot = Instance.new("TextLabel")
		boot.Size = UDim2.new(0, 220, 0, 30)
		boot.Position = UDim2.new(0.5, -110, 0, 8)
		boot.BackgroundTransparency = 1
		boot.Text = "HAMO LOADED"
		boot.TextColor3 = Color3.fromRGB(0, 255, 130)
		boot.Font = Enum.Font.GothamBlack
		boot.TextSize = 18
		boot.ZIndex = 9999
		boot.Parent = Gui
		task.delay(3, function() if boot and boot.Parent then boot:Destroy() end end)

		local Circle = Instance.new("Frame")
		Circle.Name = "HamoCircle"
		Circle.AnchorPoint = Vector2.new(0.5, 0.5)
		Circle.Size = UDim2.new(0, 20, 0, 20)
		Circle.BackgroundTransparency = 1
		Circle.BorderSizePixel = 0
		Circle.Visible = false
		Circle.ZIndex = 998
		Circle.Active = false
		Circle.Parent = Gui
		Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)
		local cSt = Instance.new("UIStroke")
		cSt.Color = P.C; cSt.Thickness = 1.4; cSt.Transparency = 0.05
		cSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; cSt.Parent = Circle

		local Icon = Instance.new("ImageButton")
		Icon.Name = "HamoIcon"
		Icon.Size = UDim2.new(0, 56, 0, 56)
		Icon.Position = UDim2.new(0, 14, 0.32, 0)
		Icon.BackgroundColor3 = P.Void
		Icon.AutoButtonColor = false
		Icon.Active = true
		Icon.Parent = Gui
		frame(Icon, 2, 10, 0.05)
		local IconLbl = Instance.new("TextLabel")
		IconLbl.Size = UDim2.new(1, -6, 1, -6)
		IconLbl.Position = UDim2.new(0, 3, 0, 3)
		IconLbl.BackgroundTransparency = 1
		IconLbl.TextColor3 = P.GB
		IconLbl.Font = Enum.Font.GothamBlack
		IconLbl.TextSize = 12
		IconLbl.Text = "hamo👻"
		IconLbl.Parent = Icon

		local Main = Instance.new("Frame")
		Main.Name = "MainFrame"
		Main.Size = UDim2.new(0, 316, 0, 392)
		Main.Position = UDim2.new(0, 80, 0.16, 0)
		Main.BackgroundColor3 = P.Void
		Main.BorderSizePixel = 0
		Main.ClipsDescendants = true
		Main.Visible = false
		Main.Active = true
		Main.Parent = Gui
		frame(Main, 2, 11, 0.08)
		drag(Main, nil, 8)

		local Scale = Instance.new("UIScale")
		Scale.Scale = 0.82
		Scale.Parent = Main

		local Head = Instance.new("Frame")
		Head.Size = UDim2.new(1, -16, 0, 40)
		Head.Position = UDim2.new(0, 8, 0, 6)
		Head.BackgroundColor3 = P.Head
		Head.ZIndex = 2
		Head.Parent = Main
		frame(Head, 1.6, 8, 0.1)
		drag(Head, nil, 8, Main)

		local Title = Instance.new("TextLabel")
		Title.Size = UDim2.new(1, -100, 1, 0)
		Title.Position = UDim2.new(0, 10, 0, 0)
		Title.BackgroundTransparency = 1
		Title.TextXAlignment = Enum.TextXAlignment.Left
		Title.TextColor3 = P.GB
		Title.Font = Enum.Font.GothamBlack
		Title.TextSize = 14
		Title.Text = "👻 HAMO"
		Title.ZIndex = 3
		Title.Parent = Head

		local FontBtn = Instance.new("TextButton")
		FontBtn.Size = UDim2.new(0, 48, 0, 26)
		FontBtn.Position = UDim2.new(1, -84, 0.5, -13)
		FontBtn.BackgroundColor3 = P.CD
		FontBtn.TextColor3 = P.C
		FontBtn.Font = Enum.Font.GothamBold
		FontBtn.TextSize = 10
		FontBtn.Text = "FONT"
		FontBtn.ZIndex = 3
		FontBtn.Parent = Head
		frame(FontBtn, 1.1, 6, 0.25)

		local CF = Instance.new("Frame")
		CF.Size = UDim2.fromOffset(240, 124)
		CF.AnchorPoint = Vector2.new(0.5, 0.5)
		CF.Position = UDim2.fromScale(0.5, 0.5)
		CF.BackgroundColor3 = Color3.fromRGB(22, 12, 14)
		CF.BorderSizePixel = 0
		CF.Visible = false
		CF.ZIndex = 50
		CF.Parent = Main
		Instance.new("UICorner", CF).CornerRadius = UDim.new(0, 10)
		local cfs = Instance.new("UIStroke")
		cfs.Color = Color3.fromRGB(200, 40, 60)
		cfs.Thickness = 1.5
		cfs.Parent = CF
		local ct = Instance.new("TextLabel")
		ct.Size = UDim2.new(1, -16, 0, 40)
		ct.Position = UDim2.fromOffset(8, 8)
		ct.BackgroundTransparency = 1
		ct.Text = "Unload script & close?"
		ct.TextColor3 = Color3.fromRGB(245, 245, 245)
		ct.TextWrapped = true
		ct.Font = Enum.Font.GothamBold
		ct.TextSize = 14
		ct.ZIndex = 51
		ct.Parent = CF
		local function cbtn(txt, xs, bg, tc, fn)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.42, 0, 0, 36)
			b.Position = UDim2.new(xs, 0, 1, -46)
			b.BackgroundColor3 = bg
			b.TextColor3 = tc
			b.Text = txt
			b.BorderSizePixel = 0
			b.Font = Enum.Font.GothamBold
			b.TextSize = 14
			b.ZIndex = 51
			b.Parent = CF
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
			b.MouseButton1Click:Connect(fn)
		end
		cbtn("YAS", 0.06, Color3.fromRGB(155, 24, 38), Color3.new(1, 1, 1), unload)
		cbtn("NO", 0.52, Color3.fromRGB(36, 36, 36), Color3.fromRGB(225, 225, 225), function() CF.Visible = false end)

		local XBtn = Instance.new("TextButton")
		XBtn.Size = UDim2.new(0, 26, 0, 26)
		XBtn.Position = UDim2.new(1, -32, 0.5, -13)
		XBtn.BackgroundColor3 = P.CD
		XBtn.TextColor3 = P.C
		XBtn.Font = Enum.Font.GothamBold
		XBtn.TextSize = 15
		XBtn.Text = "X"
		XBtn.ZIndex = 3
		XBtn.Parent = Head
		frame(XBtn, 1.1, 6, 0.25)
		XBtn.MouseButton1Click:Connect(function() CF.Visible = true end)

		local Accent = Instance.new("Frame")
		Accent.Size = UDim2.new(1, -16, 0, 2)
		Accent.Position = UDim2.new(0, 8, 0, 49)
		Accent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Accent.BorderSizePixel = 0
		Accent.ZIndex = 2
		Accent.Parent = Main
		Instance.new("UICorner", Accent).CornerRadius = UDim.new(1, 0)
		local aG = Instance.new("UIGradient")
		aG.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, P.G),
			ColorSequenceKeypoint.new(0.5, P.C),
			ColorSequenceKeypoint.new(1, P.G),
		})
		aG.Parent = Accent
		task.spawn(function()
			while Accent.Parent do
				aG.Rotation = (aG.Rotation + 1) % 360
				task.wait(0.03)
			end
		end)

		local CBar = Instance.new("Frame")
		CBar.Size = UDim2.new(1, -16, 0, 16)
		CBar.Position = UDim2.new(0, 8, 0, 54)
		CBar.BackgroundTransparency = 1
		CBar.ZIndex = 3
		CBar.Parent = Main

		local qTitle, qState, qSt, atkInfo = nil, nil, nil, nil
		local uiList = {}
		local refreshTabs, refreshQuick, applyTheme

		applyTheme = function(t)
			P.G = t.b; P.GB = t.br; P.GD = t.d; P.C = t.br; P.CD = t.d
			for _, x in ipairs(tTg) do
				if x.s and x.s.Parent then
					x.s.Color = t.b
					if x.g and x.g.Parent then
						x.g.Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, t.br),
							ColorSequenceKeypoint.new(0.5, t.b),
							ColorSequenceKeypoint.new(1, t.d),
						})
					end
				end
			end
			aG.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, t.b),
				ColorSequenceKeypoint.new(0.5, t.br),
				ColorSequenceKeypoint.new(1, t.b),
			})
			Title.TextColor3 = t.br
			IconLbl.TextColor3 = t.br
			if qTitle then qTitle.TextColor3 = t.br end
			if atkInfo then atkInfo.TextColor3 = t.br end
			cSt.Color = t.br
			if refreshTabs then refreshTabs() end
			if refreshQuick then refreshQuick() end
			for _, fn in ipairs(uiList) do fn() end
		end

		for i, t in ipairs(TH) do
			local d = Instance.new("TextButton")
			d.Size = UDim2.new(0, 14, 0, 14)
			d.Position = UDim2.new(0, (i - 1) * 18, 0.5, -7)
			d.BackgroundColor3 = t.b
			d.Text = ""
			d.AutoButtonColor = false
			d.ZIndex = 4
			d.Parent = CBar
			Instance.new("UICorner", d).CornerRadius = UDim.new(1, 0)
			local st = Instance.new("UIStroke")
			st.Color = t.br
			st.Thickness = (i == 1) and 1.6 or 1.1
			st.Transparency = (i == 1) and 0 or 0.5
			st.Parent = d
			d.MouseButton1Click:Connect(function()
				applyTheme(t)
				pulse(d, UDim2.new(0, 14, 0, 14), UDim2.new(0, 20, 0, 20), 0.18)
			end)
		end

		local TabBar = Instance.new("Frame")
		TabBar.Size = UDim2.new(1, -16, 0, 26)
		TabBar.Position = UDim2.new(0, 8, 0, 74)
		TabBar.BackgroundTransparency = 1
		TabBar.ZIndex = 2
		TabBar.Parent = Main

		local function makeTab(txt, xs, ws)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(ws, -4, 1, 0)
			b.Position = UDim2.new(xs, 2, 0, 0)
			b.BackgroundColor3 = P.Card
			b.TextColor3 = P.TMu
			b.Font = Enum.Font.GothamBold
			b.TextSize = 10
			b.Text = txt
			b.ZIndex = 3
			b.Parent = TabBar
			local st = frame(b, 1.1, 6, 0.45)
			return b, st
		end
		local tabM, tabMS = makeTab("PVP", 0, 0.25)
		local tabA, tabAS = makeTab("⚔ FAST ATK", 0.25, 0.25)
		local tabS, tabSS = makeTab("⛵ SEA", 0.50, 0.25)
		local tabAF, tabAFS = makeTab("AUTO FARM", 0.75, 0.25)

		local function makePage()
			local sf = Instance.new("ScrollingFrame")
			sf.Size = UDim2.new(1, -16, 1, -110)
			sf.Position = UDim2.new(0, 8, 0, 104)
			sf.BackgroundTransparency = 1
			sf.ScrollBarThickness = 3
			sf.ScrollBarImageColor3 = P.C
			sf.CanvasSize = UDim2.new(0, 0, 0, 0)
			sf.ZIndex = 2
			sf.Parent = Main
			local lay = Instance.new("UIListLayout")
			lay.Padding = UDim.new(0, 6)
			lay.Parent = sf
			lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				sf.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 8)
			end)
			return sf
		end
		local pageM = makePage()
		local pageA = makePage()
		local pageS = makePage()
		local pageAF = makePage()

		refreshTabs = function()
			pageM.Visible = S.Tab == "PVP"
			pageA.Visible = S.Tab == "FAST"
			pageS.Visible = S.Tab == "SEA"
			pageAF.Visible = S.Tab == "AUTO"
			local function paint(b, st, a)
				b.Font = F()
				b.BackgroundColor3 = a and P.Active or P.Card
				b.TextColor3 = a and P.C or P.TMu
				st.Color = a and P.C or P.G
				st.Transparency = a and 0.15 or 0.55
			end
			paint(tabM, tabMS, S.Tab == "PVP")
			paint(tabA, tabAS, S.Tab == "FAST")
			paint(tabS, tabSS, S.Tab == "SEA")
			paint(tabAF, tabAFS, S.Tab == "AUTO")
		end
		tabM.MouseButton1Click:Connect(function() S.Tab = "PVP"; refreshTabs() end)
		tabA.MouseButton1Click:Connect(function() S.Tab = "FAST"; refreshTabs() end)
		tabS.MouseButton1Click:Connect(function() S.Tab = "SEA"; refreshTabs() end)
		tabAF.MouseButton1Click:Connect(function() S.Tab = "AUTO"; refreshTabs() end)


		-- ===== ZEZ AUTO FARM ENGINE (embedded in HAMO) =====
-- ZEZ Auto Farm Only (Flight Only + Manual Check for Submerged Island 5s Msg + Bosses ReplicatedStorage)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

local state = {
	autoFarmLevel = false,
	autoFarmRaid = false,
	autoFarmEvent = false, -- Sea3: Pirate Raid | Sea2: Factory (Core)
	autoFarmBoss = false,
	autoFarmHunter = false,
	selectedBoss = "Auto",
	farmHeight = 12,
	botDistance = 22,
	raidWaitHeight = 55,
	raidHopCooldown = 2.0,
	raidAttackRange = 280,
	farmSpeed = 260,
	attackDelay = 0.14,
	attackRange = 125,
	multiTarget = true,
	maxTargets = 24,
	sameSpotRadius = 45,
	respectManualTool = true,
}

local CASTLE_POS = Vector3.new(-5075, 314, -3156)
local CASTLE_RADIUS = 1200
local FACTORY_POS = Vector3.new(448, 199, -441)
local FACTORY_RADIUS = 450

local running = true
local flightGoal = nil
local lastAttack = 0
local lastRaidHop = 0
local lastHunterQuestReq = 0
local hunterQuestTaken = false
local currentSea = "Sea3"
local activeQuestMob = nil
local manualEquipUntil = 0
local savedCollision = {}
local clearedIslandCenters = {}
local visitedRaidIslands = {}
local lockedRaidGoal = nil
local lockedRaidKey = nil
local flightBV = nil
local flightBG = nil
local noEnemyTicks = 0
local statusLockUntil = 0
local bossList = { "Auto" }
local dropdownOpen = false

local bossEngaged = false
local hunterEngaged = false
local eventEngaged = false

local BOSS_BY_SEA = {
	Sea1 = {
		"Gorilla King", "Bobby", "The Saw", "Vice Admiral", "Saber Expert",
		"Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord",
		"Wysper", "Thunder God", "Cyborg",
	},
	Sea2 = {
		"Diamond", "Jeremy", "Fajita", "Smoke Admiral",
		"Awakened Ice Admiral", "Tide Keeper", "Don Swan",
	},
	Sea3 = {
		"Stone", "Island Empress", "Kilo Admiral", "Captain Elephant",
		"Beautiful Pirate", "Cake Queen", "rip_indra True Form",
		"Dough King", "Soul Reaper", "Longma", "Cake Prince",
	},
}

local QUEST_SEA1 = {
	{ id = "BanditQuest1",  tier = 1, level = 1,   mob = "Bandit" },
	{ id = "JungleQuest",   tier = 1, level = 10,  mob = "Monkey" },
	{ id = "JungleQuest",   tier = 2, level = 15,  mob = "Gorilla" },
	{ id = "BuggyQuest1",   tier = 1, level = 30,  mob = "Pirate" },
	{ id = "DesertQuest",   tier = 1, level = 60,  mob = "Desert Bandit" },
	{ id = "SnowQuest",     tier = 1, level = 90,  mob = "Snow Bandit" },
	{ id = "MarineQuest2",  tier = 1, level = 120, mob = "Chief Petty Officer" },
	{ id = "SkyQuest",      tier = 1, level = 150, mob = "Sky Bandit" },
	{ id = "PrisonerQuest", tier = 1, level = 190, mob = "Prisoner" },
	{ id = "ColosseumQuest",tier = 1, level = 250, mob = "Toga Warrior" },
	{ id = "MagmaQuest",    tier = 1, level = 300, mob = "Military Soldier" },
	{ id = "FishmanQuest",  tier = 1, level = 375, mob = "Fishman Warrior" },
	{ id = "SkyExp1Quest",  tier = 1, level = 450, mob = "God's Guard" },
	{ id = "SkyExp2Quest",  tier = 1, level = 525, mob = "Royal Squad" },
	{ id = "FountainQuest", tier = 1, level = 625, mob = "Galley Pirate" },
}

local QUEST_SEA2 = {
	{ id = "Area1Quest",        tier = 1, level = 700,  mob = "Raider" },
	{ id = "Area2Quest",        tier = 1, level = 775,  mob = "Swan Pirate" },
	{ id = "MarineQuest3",      tier = 1, level = 875,  mob = "Marine Lieutenant" },
	{ id = "ZombieQuest",       tier = 1, level = 950,  mob = "Zombie" },
	{ id = "SnowMountainQuest", tier = 1, level = 1000, mob = "Snow Trooper" },
	{ id = "IceSideQuest",      tier = 1, level = 1100, mob = "Lab Subordinate" },
	{ id = "FireSideQuest",     tier = 1, level = 1175, mob = "Magma Ninja" },
	{ id = "ShipQuest1",        tier = 1, level = 1250, mob = "Ship Deckhand" },
	{ id = "FrostQuest",        tier = 1, level = 1350, mob = "Arctic Warrior" },
	{ id = "ForgottenQuest",    tier = 1, level = 1425, mob = "Sea Soldier" },
}

local QUEST_SEA3 = {
	{ id = "PiratePortQuest",     tier = 1, level = 1500, mob = "Pirate Millionaire" },
	{ id = "DragonCrewQuest",     tier = 1, level = 1575, mob = "Dragon Crew Warrior" },
	{ id = "VenomCrewQuest",      tier = 4, level = 1700, mob = "Marine Commodore" },
	{ id = "HauntedQuest1",       tier = 1, level = 1975, mob = "Reborn Skeleton" },
	{ id = "NutsIslandQuest",     tier = 1, level = 2075, mob = "Peanut Scout" },
	{ id = "IceCreamIslandQuest", tier = 1, level = 2125, mob = "Ice Cream Chef" },
	{ id = "CakeQuest2",          tier = 1, level = 2250, mob = "Baking Staff" },
	{ id = "ChocQuest1",          tier = 1, level = 2300, mob = "Cocoa Warrior" },
	{ id = "CandyQuest1",         tier = 1, level = 2400, mob = "Candy Pirate" },
	{ id = "TikiQuest1",          tier = 1, level = 2450, mob = "Isle Outlaw" },
	{ id = "SubmergedQuest1",     tier = 1, level = 2600, mob = "Reef Bandit" },
}

local MOB_SPAWNS = {
	["Bandit"] = Vector3.new(-1193.9, 12, -549.8),
	["Monkey"] = Vector3.new(-1866.3, 29.9, 21.6),
	["Gorilla"] = Vector3.new(-1266.6, 14.5, -462.0),
	["Pirate"] = Vector3.new(-981.0, 30.4, 3966.8),
	["Desert Bandit"] = Vector3.new(999.9, 7.6, 4490.3),
	["Snow Bandit"] = Vector3.new(1519.5, 78.0, -1510.9),
	["Chief Petty Officer"] = Vector3.new(-4763.7, 13.4, 4288.8),
	["Sky Bandit"] = Vector3.new(-4973.7, 280.7, -1119.4),
	["Prisoner"] = Vector3.new(5278.6, 7.1, 391.6),
	["Toga Warrior"] = Vector3.new(-1973.1, 9.0, -2744.9),
	["Military Soldier"] = Vector3.new(-5623.8, 17.0, 8314.1),
	["Fishman Warrior"] = Vector3.new(60736.8, 23.8, 1396.3),
	["God's Guard"] = Vector3.new(-4082.9, 1087.3, -414.1),
	["Royal Squad"] = Vector3.new(-6706.9, 5551.4, 1155.4),
	["Galley Pirate"] = Vector3.new(5430.4, 78.0, 3953.6),
	["Raider"] = Vector3.new(-612.4, 40.0, 2557.4),
	["Swan Pirate"] = Vector3.new(1067.0, 72.8, 1080.9),
	["Marine Lieutenant"] = Vector3.new(-2583.9, 71.0, -3039.6),
	["Zombie"] = Vector3.new(-5615.0, 49.3, -938.5),
	["Snow Trooper"] = Vector3.new(484.3, 400.8, -5472.4),
	["Lab Subordinate"] = Vector3.new(-5998.3, 90.0, -4386.5),
	["Magma Ninja"] = Vector3.new(-5711.4, 47.4, -5658.5),
	["Ship Deckhand"] = Vector3.new(1157.3, 125.6, 32930.1),
	["Arctic Warrior"] = Vector3.new(6271.3, 27.6, -6151.5),
	["Sea Soldier"] = Vector3.new(-2550.9, 28.5, -9840.0),
	["Pirate Millionaire"] = Vector3.new(-232.9, 57.0, 5757.8),
	["Dragon Crew Warrior"] = Vector3.new(7217.8, 56.6, -680.8),
	["Marine Commodore"] = Vector3.new(2577.3, 75.6, -7739.9),
	["Reborn Skeleton"] = Vector3.new(-8710.1, 141.0, 6112.9),
	["Peanut Scout"] = Vector3.new(-1924.0, 37.3, -10199.7),
	["Ice Cream Chef"] = Vector3.new(-502.4, 64.6, -10873.8),
	["Baking Staff"] = Vector3.new(-1774.1, 34.7, -12850.5),
	["Cocoa Warrior"] = Vector3.new(-128.7, 26.2, -12249.8),
	["Candy Pirate"] = Vector3.new(-1226.8, 36.3, -14777.6),
	["Isle Outlaw"] = Vector3.new(-16351.8, 23.5, -282.5),
	["Reef Bandit"] = Vector3.new(10899.9, -2145.2, 9279.3),
}

local function detectSea()
	local pid = game.PlaceId
	if pid == 2753915549 then
		currentSea = "Sea1"
	elseif pid == 4442272183 then
		currentSea = "Sea2"
	elseif pid == 7449423635 then
		currentSea = "Sea3"
	end
	return currentSea
end

local function getSeaBossList()
	local sea = detectSea()
	return BOSS_BY_SEA[sea] or BOSS_BY_SEA.Sea3
end

local function getEventLabel()
	local sea = detectSea()
	if sea == "Sea2" then
		return "Auto Farm Factory"
	elseif sea == "Sea3" then
		return "Auto Farm Pirate"
	end
	return "No Sea Event (Sea1)"
end

local function isSeaOrWaterName(name)
	local n = string.lower(name or "")
	return string.find(n, "sea", 1, true)
		or string.find(n, "ocean", 1, true)
		or string.find(n, "water", 1, true)
		or string.find(n, "lobby", 1, true)
		or string.find(n, "boat", 1, true)
		or string.find(n, "ship", 1, true)
		or string.find(n, "spawn", 1, true)
end

local function isCastlePirate(hrp)
	if not hrp then return false end
	local flatCastle = Vector3.new(CASTLE_POS.X, 0, CASTLE_POS.Z)
	local flatPos = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
	return (flatPos - flatCastle).Magnitude <= CASTLE_RADIUS
end

local function isFactoryCore(model, hrp)
	if not model then return false end
	local n = string.lower(model.Name or "")
	if string.find(n, "core", 1, true) or string.find(n, "factory", 1, true) then
		return true
	end
	if hrp then
		local flatFactory = Vector3.new(FACTORY_POS.X, 0, FACTORY_POS.Z)
		local flatPos = Vector3.new(hrp.Position.X, 0, hrp.Position.Z)
		if (flatPos - flatFactory).Magnitude <= FACTORY_RADIUS then
			return true
		end
	end
	return false
end

local function isHunterModel(model)
	if not model or not model:IsA("Model") then return false end
	local n = string.lower(model.Name or "")
	return string.find(n, "diablo", 1, true) ~= nil
		or string.find(n, "deandre", 1, true) ~= nil
		or string.find(n, "urban", 1, true) ~= nil
end

local function isBossModel(model, hum)
	if not model or not model:IsA("Model") or isHunterModel(model) then return false end
	if not hum or hum.Health <= 0 then return false end
	local n = string.lower(model.Name or "")
	for _, bName in ipairs(getSeaBossList()) do
		local bl = string.lower(bName)
		if n == bl or string.find(n, bl, 1, true) then
			return true
		end
	end
	return false
end

local function getModelPosSafe(model)
	if not model then return nil, nil end
	local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if hrp and hrp:IsA("BasePart") then return hrp.Position, hrp end
	local ok, cf = pcall(function() return model:GetPivot() end)
	if ok and cf then return cf.Position, nil end
	return nil, nil
end

local function hasActiveRaidTimerGui()
	local ok, found = pcall(function()
		local pg = player:FindFirstChildOfClass("PlayerGui")
		if not pg then return false end
		for _, v in ipairs(pg:GetDescendants()) do
			if v:IsA("TextLabel") and v.Visible and v.AbsoluteSize.X > 0 and v.AbsoluteSize.Y > 0 then
				local full = string.lower(v:GetFullName())
				if string.find(full, "raid", 1, true) then
					local txt = string.lower(v.Text or "")
					if string.match(txt, "%d+:%d%d") or string.find(txt, "island", 1, true) then
						return true
					end
				end
			end
		end
		return false
	end)
	return ok and found
end

local function hasRaidIslandMarkers()
	local wo = Workspace:FindFirstChild("_WorldOrigin")
	local locs = wo and wo:FindFirstChild("Locations")
	if not locs then return false end
	for _, loc in ipairs(locs:GetChildren()) do
		local n = string.lower(loc.Name)
		if string.match(n, "^island%s*%d+$") and not isSeaOrWaterName(n) then
			return true
		end
	end
	return false
end

local function isInsideRaid()
	return hasActiveRaidTimerGui() or hasRaidIslandMarkers()
end

local function commF()
	local r = ReplicatedStorage:FindFirstChild("Remotes")
	return r and r:FindFirstChild("CommF_")
end

local function collectEnemies(nameFilter, maxRange)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local folder = Workspace:FindFirstChild("Enemies")
	if not (root and folder) then return {} end
	local list = {}
	for _, m in ipairs(folder:GetChildren()) do
		if (not nameFilter) or (string.lower(m.Name) == string.lower(nameFilter)) then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			if hum and hum.Health > 0 and hrp then
				local d = (hrp.Position - root.Position).Magnitude
				if d <= (maxRange or math.huge) then
					list[#list + 1] = { model = m, hrp = hrp, dist = d, isBoss = isBossModel(m, hum) }
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

local function collectEventTargets(maxRange)
	local sea = detectSea()
	if sea == "Sea1" then return {} end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local folder = Workspace:FindFirstChild("Enemies")
	if not folder then return {} end
	local list = {}
	for _, m in ipairs(folder:GetChildren()) do
		local hum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
		if hum and hum.Health > 0 and hrp then
			local match = (sea == "Sea2" and isFactoryCore(m, hrp)) or (sea == "Sea3" and isCastlePirate(hrp))
			if match then
				local d = root and (hrp.Position - root.Position).Magnitude or 0
				if d <= (maxRange or math.huge) then
					list[#list + 1] = { model = m, hrp = hrp, dist = d, isBoss = isBossModel(m, hum) }
				end
			end
		end
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

local function collectBossTargets(selectedName, maxRange, allowReplicated)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local list = {}
	local seen = {}
	local targetLower = selectedName and string.lower(selectedName) or "auto"

	local function scan(container)
		if not container then return end
		for _, m in ipairs(container:GetChildren()) do
			if not seen[m] and m:IsA("Model") then
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 and isBossModel(m, hum) then
					local match = false
					if targetLower == "auto" then
						match = true
					else
						local mn = string.lower(m.Name)
						match = (mn == targetLower) or (string.find(mn, targetLower, 1, true) ~= nil)
					end
					if match then
						local pos, hrp = getModelPosSafe(m)
						if pos then
							local d = root and (pos - root.Position).Magnitude or 0
							if d <= (maxRange or math.huge) then
								seen[m] = true
								list[#list + 1] = { model = m, hrp = hrp, pos = pos, dist = d, isBoss = true }
							end
						end
					end
				end
			end
		end
	end

	scan(Workspace:FindFirstChild("Enemies"))
	if allowReplicated then
		scan(ReplicatedStorage)
	end
	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

local function collectHunterTargets(maxRange, allowReplicated)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local list = {}
	local seen = {}

	local function scan(container)
		if not container then return end
		for _, m in ipairs(container:GetChildren()) do
			if not seen[m] and isHunterModel(m) then
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					local pos, hrp = getModelPosSafe(m)
					if pos then
						local d = root and (pos - root.Position).Magnitude or 0
						if d <= (maxRange or math.huge) then
							seen[m] = true
							list[#list + 1] = { model = m, hrp = hrp, pos = pos, dist = d, isBoss = true }
						end
					end
				end
			end
		end
	end

	scan(Workspace:FindFirstChild("Enemies"))
	if allowReplicated then
		scan(ReplicatedStorage)
	end

	table.sort(list, function(a, b) return a.dist < b.dist end)
	return list
end

local function collectRaidTargets(maxRange)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return {} end
	local list = {}
	local seen = {}

	local folder = Workspace:FindFirstChild("Enemies")
	if folder then
		for _, m in ipairs(folder:GetChildren()) do
			local hum = m:FindFirstChildOfClass("Humanoid")
			local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			if hum and hum.Health > 0 and hrp then
				local d = (hrp.Position - root.Position).Magnitude
				if d <= (maxRange or math.huge) then
					seen[m] = true
					list[#list + 1] = { model = m, hrp = hrp, dist = d, isBoss = isBossModel(m, hum) }
				end
			end
		end
	end

	for _, dObj in ipairs(Workspace:GetDescendants()) do
		if dObj:IsA("Humanoid") and dObj.Health > 0 then
			local model = dObj.Parent
			if model and not seen[model] and model ~= player.Character and not Players:GetPlayerFromCharacter(model) then
				local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
				if hrp then
					local dist = (hrp.Position - root.Position).Magnitude
					if dist <= (maxRange or math.huge) then
						seen[model] = true
						list[#list + 1] = { model = model, hrp = hrp, dist = dist, isBoss = isBossModel(model, dObj) }
					end
				end
			end
		end
	end

	table.sort(list, function(a, b)
		if a.isBoss ~= b.isBoss then return a.isBoss end
		return a.dist < b.dist
	end)
	return list
end

local function refreshBossList()
	detectSea()
	local seen = { ["auto"] = true }
	local list = { "Auto" }

	local function scanAlive(container)
		if not container then return end
		for _, m in ipairs(container:GetChildren()) do
			if m:IsA("Model") then
				local hum = m:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 and isBossModel(m, hum) then
					local k = string.lower(m.Name)
					if not seen[k] then
						seen[k] = true
						list[#list + 1] = m.Name
					end
				end
			end
		end
	end

	scanAlive(Workspace:FindFirstChild("Enemies"))
	scanAlive(ReplicatedStorage)

	bossList = list
	local foundSelected = false
	for _, name in ipairs(bossList) do
		if string.lower(name) == string.lower(state.selectedBoss) then
			state.selectedBoss = name
			foundSelected = true
			break
		end
	end
	if not foundSelected then
		state.selectedBoss = "Auto"
	end
end

local function isFarmActive()
	if not running then return false end
	if state.autoFarmLevel then return true end
	if state.autoFarmBoss then return true end
	if state.autoFarmHunter then return true end
	if state.autoFarmEvent then return true end
	if state.autoFarmRaid and isInsideRaid() then return true end
	return false
end

local function hookCharacterTools(char)
	if not char then return end
	-- Listener is registered through farmConnect after the UI is created.
end

local function clearFlightRig()
	if flightBV then pcall(function() flightBV:Destroy() end); flightBV = nil end
	if flightBG then pcall(function() flightBG:Destroy() end); flightBG = nil end
end

if player.Character then hookCharacterTools(player.Character) end
-- CharacterAdded is registered through farmConnect after the UI is created.

local function requestHunterQuest()
	local remote = commF()
	if not remote then return end
	pcall(function() remote:InvokeServer("EliteHunter") end)
	pcall(function() remote:InvokeServer("HunterQuest", "StartQuest") end)
	pcall(function() remote:InvokeServer("HunterQuest") end)
	hunterQuestTaken = true
end

local function applyNoClip(char, enabled)
	if not char then return end
	if enabled then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				if savedCollision[part] == nil then
					savedCollision[part] = part.CanCollide
				end
				part.CanCollide = false
			end
		end
	else
		for part, prev in pairs(savedCollision) do
			if part and part.Parent then
				pcall(function() part.CanCollide = prev end)
			end
		end
		table.clear(savedCollision)
	end
end

local function ensureFlightRig(root)
	if not root then return end
	if not flightBV or flightBV.Parent ~= root then
		if flightBV then pcall(function() flightBV:Destroy() end) end
		flightBV = Instance.new("BodyVelocity")
		flightBV.Name = "ZezFlightVelocity"
		flightBV.MaxForce = Vector3.new(1e6, 1e6, 1e6)
		flightBV.Velocity = Vector3.zero
		flightBV.Parent = root
	end
	if not flightBG or flightBG.Parent ~= root then
		if flightBG then pcall(function() flightBG:Destroy() end) end
		flightBG = Instance.new("BodyGyro")
		flightBG.Name = "ZezFlightGyro"
		flightBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		flightBG.P = 8000
		flightBG.D = 400
		flightBG.CFrame = root.CFrame
		flightBG.Parent = root
	end
end

local function stopAllFarmMotion()
	flightGoal = nil
	lockedRaidGoal = nil
	lockedRaidKey = nil
	noEnemyTicks = 0
	bossEngaged = false
	hunterEngaged = false
	eventEngaged = false
	clearFlightRig()
	activeQuestMob = nil
	table.clear(clearedIslandCenters)
	table.clear(visitedRaidIslands)
	applyNoClip(player.Character, false)
end

local function sanitizePos(pos, currentY)
	local y = pos.Y
	if y >= -50 and y < 40 then
		y = 40
	end
	if currentY and currentY > 70 and y >= -50 and y < currentY - 85 then
		y = math.max(y, currentY - 45)
	end
	return Vector3.new(pos.X, y, pos.Z)
end

local function getBotOffsetPos(hrp)
	local look = hrp.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end
	return hrp.Position - (flatLook * math.max(state.botDistance, 0)) + Vector3.new(0, state.farmHeight, 0)
end

local function flyTo(pos)
	if not isFarmActive() or not pos then return end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	flightGoal = sanitizePos(pos, root.Position.Y)
end

local function extractPositionFromInstance(obj)
	if obj:IsA("BasePart") then
		return obj.Position
	elseif obj:IsA("Model") then
		if obj.PrimaryPart then return obj.PrimaryPart.Position end
		local ok, cf = pcall(function() return obj:GetPivot() end)
		if ok and cf then return cf.Position end
	elseif obj:IsA("Vector3Value") then
		return obj.Value
	elseif obj:IsA("CFrameValue") then
		return obj.Value.Position
	elseif obj:IsA("ObjectValue") and obj.Value then
		return extractPositionFromInstance(obj.Value)
	end
	return nil
end

local function getIslandOrder(name)
	local num = string.match(string.lower(name or ""), "^island%s*(%d+)$")
	return tonumber(num) or 999
end

local function isNearClearedIsland(pos)
	for _, anchor in ipairs(clearedIslandCenters) do
		local d = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(anchor.X, 0, anchor.Z)).Magnitude
		if d < 900 then
			return true
		end
	end
	return false
end

local function recordClearedIsland(pos)
	if not pos then return end
	if not isNearClearedIsland(pos) then
		clearedIslandCenters[#clearedIslandCenters + 1] = pos
	end
end

local function collectRaidIslandPositions()
	local positions = {}
	local seen = {}

	local wo = Workspace:FindFirstChild("_WorldOrigin")
	local locs = wo and wo:FindFirstChild("Locations")
	if locs then
		for _, loc in ipairs(locs:GetChildren()) do
			local n = string.lower(loc.Name)
			if string.match(n, "^island%s*%d+$") and not isSeaOrWaterName(n) then
				local pos = extractPositionFromInstance(loc)
				if pos and pos.X == pos.X and pos.Y == pos.Y and pos.Z == pos.Z then
					local key = string.format("%.0f_%.0f", pos.X, pos.Z)
					if not seen[key] then
						seen[key] = true
						positions[#positions + 1] = {
							key = key,
							name = loc.Name,
							order = getIslandOrder(loc.Name),
							pos = pos,
						}
					end
				end
			end
		end
	end

	table.sort(positions, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.key < b.key
	end)
	return positions
end

local function getNextRaidIslandPos(currentPos)
	if not currentPos then return nil end

	if lockedRaidGoal and lockedRaidKey and not visitedRaidIslands[lockedRaidKey] then
		local distToLocked = (Vector3.new(lockedRaidGoal.X, 0, lockedRaidGoal.Z) - Vector3.new(currentPos.X, 0, currentPos.Z)).Magnitude
		if distToLocked > 140 then
			return lockedRaidGoal, "Locked Island"
		end
		visitedRaidIslands[lockedRaidKey] = true
		lockedRaidGoal = nil
		lockedRaidKey = nil
	end

	local allIslands = collectRaidIslandPositions()
	if #allIslands == 0 then return nil end

	local bestItem, bestDist
	for _, item in ipairs(allIslands) do
		local pos = item.pos
		local dist = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(currentPos.X, 0, currentPos.Z)).Magnitude
		if not visitedRaidIslands[item.key] and not isNearClearedIsland(pos) and dist > 350 then
			if not bestDist or dist < bestDist then
				bestItem, bestDist = item, dist
			end
		end
	end

	if bestItem then
		local p = bestItem.pos
		local goal = Vector3.new(p.X, math.max(p.Y + state.raidWaitHeight, 75), p.Z)
		lockedRaidGoal = goal
		lockedRaidKey = bestItem.key
		return goal, bestItem.name
	end

	return nil
end

local function getPlayerLevel()
	local ok, lv = pcall(function() return player.Data.Level.Value end)
	return (ok and tonumber(lv)) or 1
end

local function getBestQuest()
	local sea = detectSea()
	local list = (sea == "Sea3" and QUEST_SEA3) or (sea == "Sea2" and QUEST_SEA2) or QUEST_SEA1
	local lv = getPlayerLevel()
	local best = list[1]
	for _, q in ipairs(list) do
		if q.level <= lv then best = q else break end
	end
	return best
end

-- التحقق إذا كان اللاعب في آخر جزيرة وهو لسه فوق
local function isBlockedForSubmerged()
	local q = getBestQuest()
	if q.id ~= "SubmergedQuest1" then return false end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return true end
	return root.Position.Y > -500
end

local function getActiveToolSafe()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (char and hum) then return nil end

	local equipped = char:FindFirstChildOfClass("Tool")
	if equipped then return equipped end

	if state.respectManualTool and os.clock() < manualEquipUntil then
		return nil
	end

	local bp = player:FindFirstChild("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") and not string.find(t.Name, "Microchip", 1, true) then
				pcall(function() hum:EquipTool(t) end)
				return t
			end
		end
	end
	return nil
end

local function filterClusterTargets(targets)
	if #targets <= 1 then return targets end
	local anchor = targets[1].hrp.Position
	local clustered = { targets[1] }
	for i = 2, #targets do
		local t = targets[i]
		if (t.hrp.Position - anchor).Magnitude <= state.sameSpotRadius then
			clustered[#clustered + 1] = t
			if #clustered >= state.maxTargets then break end
		end
	end
	return clustered
end

local function attackTargets(targets, tool)
	if not isFarmActive() or #targets == 0 or not tool then return end
	local valid = {}
	for i = 1, #targets do
		if targets[i].hrp then valid[#valid + 1] = targets[i] end
	end
	if #valid == 0 then return end
	local cluster = state.multiTarget and filterClusterTargets(valid) or { valid[1] }

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	if net then
		local regAtk = net:FindFirstChild("RE/RegisterAttack")
		local regHit = net:FindFirstChild("RE/RegisterHit")
		if regAtk then pcall(function() regAtk:FireServer(0.4) end) end
		if regHit then
			local payload = {}
			for i = 1, #cluster do
				local entry = cluster[i]
				payload[#payload + 1] = { entry.model, entry.hrp }
			end
			pcall(function() regHit:FireServer(cluster[1].hrp, payload) end)
			for i = 2, #cluster do
				local entry = cluster[i]
				pcall(function() regHit:FireServer(entry.hrp, { { entry.model, entry.hrp } }) end)
			end
		end
	end
	pcall(function() tool:Activate() end)
end

		-- Auto Farm controls are parented to HAMO's AUTO FARM page.
		detectSea()
		refreshBossList()
		local farmConnections = {}
		local function farmConnect(signal, callback)
			local c = signal:Connect(callback)
			farmConnections[#farmConnections + 1] = c
			return c
		end
		local function farmLabel(txt, height)
			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(1, -4, 0, height or 28)
			l.BackgroundColor3 = P.Void
			l.BorderSizePixel = 0
			l.Text = txt
			l.TextColor3 = P.GB
			l.Font = Enum.Font.GothamBold
			l.TextSize = 11
			l.TextWrapped = true
			l.Parent = pageAF
			Instance.new("UICorner", l).CornerRadius = UDim.new(0, 7)
			return l
		end
		local statusLbl = farmLabel("Status: Idle (" .. currentSea .. ")", 30)
		local statusLockUntil = 0
		local function showTempStatus(message, duration)
			statusLbl.Text = message
			statusLockUntil = os.clock() + (duration or 5)
		end
		local function farmButton(txt, callback)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -4, 0, 32)
			b.BackgroundColor3 = P.Card
			b.TextColor3 = P.GB
			b.Font = Enum.Font.GothamBold
			b.TextSize = 11
			b.Text = txt
			b.AutoButtonColor = true
			b.Parent = pageAF
			frame(b, 1, 7, 0.45)
			farmConnect(b.MouseButton1Click, function() callback(b) end)
			return b
		end
		local function refreshFarmButton(btn, label, enabled)
			if not btn or not btn.Parent then return end
			btn.Text = label .. (enabled and ": ON" or ": OFF")
			btn.BackgroundColor3 = enabled and P.Active or P.Card
			btn.TextColor3 = enabled and P.C or P.GB
		end
		local levelBtn, raidBtn, eventBtn, bossBtn, hunterBtn, selectBossBtn, refreshBossBtn
		local dropdownOpen = false
		local dropdownFrame = Instance.new("Frame")
		 dropdownFrame.Size = UDim2.new(1, -4, 0, 118)
		 dropdownFrame.BackgroundColor3 = P.Void
		 dropdownFrame.Visible = false
		 dropdownFrame.Parent = pageAF
		 Instance.new("UICorner", dropdownFrame).CornerRadius = UDim.new(0, 7)
		 local dropScroll = Instance.new("ScrollingFrame")
		 dropScroll.Size = UDim2.new(1, -6, 1, -6)
		 dropScroll.Position = UDim2.fromOffset(3, 3)
		 dropScroll.BackgroundTransparency = 1
		 dropScroll.BorderSizePixel = 0
		 dropScroll.ScrollBarThickness = 3
		 dropScroll.Parent = dropdownFrame
		 local dropLayout = Instance.new("UIListLayout")
		 dropLayout.Padding = UDim.new(0, 3)
		 dropLayout.Parent = dropScroll
		 local function rebuildDropdown()
			for _, child in ipairs(dropScroll:GetChildren()) do
				if child:IsA("TextButton") then child:Destroy() end
			end
			for _, bossName in ipairs(bossList) do
				local item = Instance.new("TextButton")
				item.Size = UDim2.new(1, -4, 0, 25)
				item.BackgroundColor3 = bossName == state.selectedBoss and P.Active or P.Card
				item.TextColor3 = P.GB
				item.Font = Enum.Font.GothamBold
				item.TextSize = 10
				item.Text = bossName
				item.Parent = dropScroll
				Instance.new("UICorner", item).CornerRadius = UDim.new(0, 5)
				farmConnect(item.MouseButton1Click, function()
					state.selectedBoss = bossName
					dropdownOpen = false
					dropdownFrame.Visible = false
					selectBossBtn.Text = "Boss: " .. state.selectedBoss .. " ▼"
					rebuildDropdown()
				end)
			end
			dropScroll.CanvasSize = UDim2.fromOffset(0, #bossList * 28 + 4)
		end
		local function disableOtherModes(keep)
			if keep ~= "level" then state.autoFarmLevel = false end
			if keep ~= "raid" then state.autoFarmRaid = false end
			if keep ~= "event" then state.autoFarmEvent = false end
			if keep ~= "boss" then state.autoFarmBoss = false end
			if keep ~= "hunter" then state.autoFarmHunter = false end
		end
		local function syncButtons()
			refreshFarmButton(levelBtn, "Auto Farm Level", state.autoFarmLevel)
			refreshFarmButton(raidBtn, "Auto Farm Raid", state.autoFarmRaid)
			refreshFarmButton(eventBtn, getEventLabel(), state.autoFarmEvent)
			refreshFarmButton(bossBtn, "Auto Farm Boss", state.autoFarmBoss)
			refreshFarmButton(hunterBtn, "Auto Farm Hunter", state.autoFarmHunter)
			if selectBossBtn then selectBossBtn.Text = "Boss: " .. state.selectedBoss .. (dropdownOpen and " ▲" or " ▼") end
		end
		levelBtn = farmButton("Auto Farm Level: OFF", function()
			if not state.autoFarmLevel then
				if isBlockedForSubmerged() then
					state.autoFarmLevel = false; stopAllFarmMotion(); syncButtons()
					showTempStatus("Go to Submerged Island first!", 5); return
				end
				disableOtherModes("level"); state.autoFarmLevel = true
			else state.autoFarmLevel = false; stopAllFarmMotion() end
			syncButtons()
		end)
		raidBtn = farmButton("Auto Farm Raid: OFF", function()
			if not state.autoFarmRaid then
				if not isInsideRaid() then
					state.autoFarmRaid = false; stopAllFarmMotion(); syncButtons()
					statusLbl.Text = "Raid: Enter raid first"; return
				end
				disableOtherModes("raid"); state.autoFarmRaid = true
				lockedRaidGoal = nil; lockedRaidKey = nil; noEnemyTicks = 0
				table.clear(clearedIslandCenters); table.clear(visitedRaidIslands)
			else state.autoFarmRaid = false; stopAllFarmMotion() end
			syncButtons()
		end)
		eventBtn = farmButton(getEventLabel() .. ": OFF", function()
			local sea = detectSea()
			if sea == "Sea1" then state.autoFarmEvent = false; syncButtons(); statusLbl.Text = "Sea1: No Factory/Pirate event"; return end
			if not state.autoFarmEvent then
				local targets = collectEventTargets(math.huge)
				if #targets == 0 then
					state.autoFarmEvent = false; eventEngaged = false; syncButtons()
					statusLbl.Text = sea == "Sea2" and "Factory: Core not spawned" or "Pirate: Not spawned at Castle"; return
				end
				disableOtherModes("event"); state.autoFarmEvent = true; eventEngaged = true
			else state.autoFarmEvent = false; stopAllFarmMotion() end
			syncButtons()
		end)
		bossBtn = farmButton("Auto Farm Boss: OFF", function()
			state.autoFarmBoss = not state.autoFarmBoss
			if state.autoFarmBoss then disableOtherModes("boss"); bossEngaged = false; refreshBossList(); rebuildDropdown()
			else stopAllFarmMotion() end
			syncButtons()
		end)
		selectBossBtn = farmButton("Boss: Auto ▼", function()
			dropdownOpen = not dropdownOpen
			if dropdownOpen then refreshBossList(); rebuildDropdown() end
			dropdownFrame.Visible = dropdownOpen; syncButtons()
		end)
		refreshBossBtn = farmButton("Refresh Boss List", function()
			refreshBossList(); rebuildDropdown(); syncButtons()
			statusLbl.Text = currentSea .. " Alive Bosses: " .. tostring(#bossList - 1)
		end)
		hunterBtn = farmButton("Auto Farm Hunter: OFF", function()
			if not state.autoFarmHunter then
				local hunters = collectHunterTargets(math.huge, true)
				if #hunters == 0 then state.autoFarmHunter = false; hunterEngaged = false; syncButtons(); statusLbl.Text = "Hunter: Not spawned"; return end
				disableOtherModes("hunter"); state.autoFarmHunter = true; hunterEngaged = true
				hunterQuestTaken = false; lastHunterQuestReq = 0; requestHunterQuest()
			else state.autoFarmHunter = false; stopAllFarmMotion() end
			syncButtons()
		end)
		rebuildDropdown(); syncButtons()

		-- All farm connections are tracked and disconnected by HAMO Unload.
		if player.Character then hookCharacterTools(player.Character) end
		farmConnect(player.CharacterAdded, function(char)
			clearFlightRig(); table.clear(savedCollision); flightGoal = nil
			lockedRaidGoal = nil; lockedRaidKey = nil; noEnemyTicks = 0
			table.clear(clearedIslandCenters); table.clear(visitedRaidIslands)
			hookCharacterTools(char)
		end)
		-- Track the ChildAdded listener created for each character.
		hookCharacterTools = function(char)
			if not char then return end
			farmConnect(char.ChildAdded, function(child)
				if child:IsA("Tool") then manualEquipUntil = os.clock() + 1.5 end
			end)
		end
		if player.Character then hookCharacterTools(player.Character) end

		shutdownAutoFarm = function()
			running = false
			state.autoFarmLevel = false; state.autoFarmRaid = false; state.autoFarmEvent = false
			state.autoFarmBoss = false; state.autoFarmHunter = false
			pcall(stopAllFarmMotion)
			for _, c in ipairs(farmConnections) do pcall(function() c:Disconnect() end) end
			table.clear(farmConnections)
			if statusLbl then statusLbl.Text = "Auto Farm: Unloaded" end
		end

-- حلقة الطيران الحقيقي والضرب
farmConnect(RunService.Heartbeat, function(dt)
	if not isFarmActive() then
		if flightBV or flightBG then stopAllFarmMotion() end
		return
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if root and flightGoal then
		applyNoClip(char, true)
		ensureFlightRig(root)
		if hum then hum.PlatformStand = false end

		local delta = flightGoal - root.Position
		local dist = delta.Magnitude
		if dist > 6 then
			local speed = math.min(state.farmSpeed, math.max(55, dist * 4.0))
			local desiredVel = delta.Unit * speed
			flightBV.Velocity = flightBV.Velocity:Lerp(desiredVel, math.clamp(dt * 12, 0.2, 1))
			local lookAtPos = root.Position + Vector3.new(delta.X, 0, delta.Z)
			if (lookAtPos - root.Position).Magnitude > 0.5 then
				flightBG.CFrame = CFrame.lookAt(root.Position, lookAtPos)
			end
		else
			flightBV.Velocity = Vector3.zero
		end
	elseif root and flightBV then
		flightBV.Velocity = Vector3.zero
	end

	local now = os.clock()
	if now - lastAttack < state.attackDelay then return end

	local tool = getActiveToolSafe()
	if not tool then return end

	local targets = {}
	if state.autoFarmRaid then
		targets = collectRaidTargets(state.raidAttackRange)
	elseif state.autoFarmBoss then
		targets = collectBossTargets(state.selectedBoss, state.attackRange, false)
	elseif state.autoFarmHunter then
		targets = collectHunterTargets(state.attackRange, false)
	elseif state.autoFarmEvent then
		targets = collectEventTargets(state.attackRange)
	elseif state.autoFarmLevel and activeQuestMob then
		targets = collectEnemies(activeQuestMob, state.attackRange)
	else
		targets = collectEnemies(nil, state.attackRange)
	end

	if #targets > 0 then
		lastAttack = now
		attackTargets(targets, tool)
	end
end)

-- حلقة الفارم والريد والمصنع/البايرت والبوص والهانتر
task.spawn(function()
	local lastQuestReq = 0
	local wasActive = false
	while running do
		task.wait(0.35)
		if state.autoFarmRaid and not isInsideRaid() then
			state.autoFarmRaid = false
			syncButtons()
			stopAllFarmMotion()
			wasActive = false
			statusLbl.Text = "Raid: Outside raid"
			continue
		end

		if state.autoFarmLevel and isBlockedForSubmerged() then
			state.autoFarmLevel = false
			syncButtons()
			stopAllFarmMotion()
			wasActive = false
			showTempStatus("Go to Submerged Island first!", 5)
			continue
		end

		if not isFarmActive() then
			if wasActive then
				stopAllFarmMotion()
				wasActive = false
			end
			if os.clock() >= statusLockUntil then
				statusLbl.Text = "Status: Idle (" .. currentSea .. ")"
			end
			continue
		end

		wasActive = true
		if state.autoFarmBoss then
			activeQuestMob = nil
			local bosses = collectBossTargets(state.selectedBoss, math.huge, true)
			if #bosses > 0 then
				bossEngaged = true
				statusLbl.Text = "Boss: " .. bosses[1].model.Name
				if bosses[1].hrp then
					flyTo(getBotOffsetPos(bosses[1].hrp))
				else
					flyTo(bosses[1].pos + Vector3.new(0, state.farmHeight + 5, 0))
				end
			elseif bossEngaged then
				state.autoFarmBoss = false
				stopAllFarmMotion()
				refreshBossList()
				rebuildDropdown()
				syncButtons()
				statusLbl.Text = "Boss killed -> OFF"
			else
				flightGoal = nil
				statusLbl.Text = "Boss: Not spawned"
			end
		elseif state.autoFarmHunter then
			activeQuestMob = nil
			if not hunterQuestTaken or (os.clock() - lastHunterQuestReq > 6) then
				lastHunterQuestReq = os.clock()
				requestHunterQuest()
			end
			local hunters = collectHunterTargets(math.huge, true)
			if #hunters > 0 then
				hunterEngaged = true
				statusLbl.Text = "Hunter: " .. hunters[1].model.Name
				if hunters[1].hrp then
					flyTo(getBotOffsetPos(hunters[1].hrp))
				else
					flyTo(hunters[1].pos + Vector3.new(0, state.farmHeight, 0))
				end
			elseif hunterEngaged then
				state.autoFarmHunter = false
				stopAllFarmMotion()
				syncButtons()
				statusLbl.Text = "Hunter killed -> OFF"
			else
				state.autoFarmHunter = false
				stopAllFarmMotion()
				syncButtons()
				statusLbl.Text = "Hunter: Not spawned"
			end
		elseif state.autoFarmEvent then
			activeQuestMob = nil
			local sea = detectSea()
			local targets = collectEventTargets(math.huge)
			if #targets > 0 then
				eventEngaged = true
				statusLbl.Text = (sea == "Sea2" and "Factory: " or "Pirate: ") .. targets[1].model.Name
				flyTo(getBotOffsetPos(targets[1].hrp))
			elseif eventEngaged then
				state.autoFarmEvent = false
				stopAllFarmMotion()
				syncButtons()
				statusLbl.Text = (sea == "Sea2") and "Factory destroyed -> OFF" or "Pirates cleared -> OFF"
			else
				state.autoFarmEvent = false
				stopAllFarmMotion()
				syncButtons()
				statusLbl.Text = (sea == "Sea2") and "Factory: Core not spawned" or "Pirate: Not spawned at Castle"
			end
		elseif state.autoFarmLevel then
			local q = getBestQuest()
			activeQuestMob = q.mob
			if os.clock() - lastQuestReq > 4 then
				lastQuestReq = os.clock()
				local remote = commF()
				if remote then pcall(function() remote:InvokeServer("StartQuest", q.id, q.tier) end) end
			end

			local sp = MOB_SPAWNS[q.mob]
			local enemies = collectEnemies(q.mob, math.huge)
			if #enemies > 0 then
				statusLbl.Text = "Level Farm: " .. q.mob
				flyTo(getBotOffsetPos(enemies[1].hrp))
			elseif sp then
				statusLbl.Text = "Flying to NPC: " .. q.mob
				flyTo(sp + Vector3.new(0, state.farmHeight + 6, 0))
			end
		elseif state.autoFarmRaid then
			activeQuestMob = nil
			local raidTargets = collectRaidTargets(4000)
			if #raidTargets > 0 then
				noEnemyTicks = 0
				lockedRaidGoal = nil
				lockedRaidKey = nil
				statusLbl.Text = raidTargets[1].isBoss and "Raid: Boss Priority!" or "Raid: Clearing Island"
				flyTo(getBotOffsetPos(raidTargets[1].hrp))
			else
				noEnemyTicks += 1
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root and noEnemyTicks >= 8 then
					recordClearedIsland(root.Position)
				end
				if os.clock() - lastRaidHop >= state.raidHopCooldown then
					lastRaidHop = os.clock()
					local nextIsland, islandName = getNextRaidIslandPos(root and root.Position)
					if nextIsland then
						statusLbl.Text = "Raid: Flying " .. (islandName or "Next Island")
						flyTo(nextIsland)
					elseif root and flightGoal and (flightGoal - root.Position).Magnitude > 25 then
						statusLbl.Text = "Raid: Continuing Flight..."
					else
						statusLbl.Text = "Raid: Waiting Wave..."
					end
				end
			end
		end
	end
end)

		local QBox = Instance.new("TextButton")
		QBox.Name = "HamoQuickBox"
		QBox.Size = UDim2.new(0, 90, 0, 52)
		QBox.Position = UDim2.new(0.84, 0, 0.36, 0)
		QBox.BackgroundColor3 = P.Void
		QBox.Text = ""
		QBox.AutoButtonColor = false
		QBox.Visible = false
		QBox.ZIndex = 30
		QBox.Active = true
		QBox.Parent = Gui
		qSt = frame(QBox, 1.5, 8, 0.15)

		qTitle = Instance.new("TextLabel")
		qTitle.Size = UDim2.new(1, -6, 0, 18)
		qTitle.Position = UDim2.new(0, 3, 0, 4)
		qTitle.BackgroundTransparency = 1
		qTitle.TextColor3 = P.GB
		qTitle.TextSize = 10
		qTitle.ZIndex = 31
		qTitle.Parent = QBox

		qState = Instance.new("TextLabel")
		qState.Size = UDim2.new(1, -6, 0, 18)
		qState.Position = UDim2.new(0, 3, 0, 24)
		qState.BackgroundTransparency = 1
		qState.Font = Enum.Font.GothamBold
		qState.TextSize = 10
		qState.ZIndex = 31
		qState.Parent = QBox

		refreshQuick = function()
			QBox.Visible = S.AimBox and (not unloaded)
			qTitle.Font = F()
			qTitle.Text = "🎯 AIMBOT"
			local on = S.AimOn
			qState.Text = on and "● ON" or "○ OFF"
			qState.TextColor3 = on and P.C or Color3.fromRGB(255, 75, 105)
			QBox.BackgroundColor3 = on and P.Active or Color3.fromRGB(26, 12, 16)
			qSt.Color = on and P.C or Color3.fromRGB(255, 75, 105)
		end

		drag(QBox, function()
			S.AimOn = not S.AimOn
			refreshQuick()
			pulse(QBox, UDim2.new(0, 90, 0, 52), UDim2.new(0, 98, 0, 58), 0.2)
		end, 5)

		local open, busy = false, false
		local function setOpen(o)
			if busy or open == o then return end
			busy = true; open = o
			if o then
				Main.Visible = true
				Main.BackgroundTransparency = 0.75
				Scale.Scale = 0.75
				TweenService:Create(Scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
				TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
				task.delay(0.36, function() busy = false end)
			else
				TweenService:Create(Scale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Scale = 0.8 }):Play()
				local f = TweenService:Create(Main, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { BackgroundTransparency = 0.9 })
				f:Play()
				f.Completed:Connect(function()
					if not open then Main.Visible = false end
					busy = false
				end)
			end
		end
		drag(Icon, function() setOpen(not open) end, 6)

		local function pill(parent, init, onT)
			local p = Instance.new("TextButton")
			p.Size = UDim2.new(0, 50, 0, 22)
			p.Position = UDim2.new(1, -58, 0.5, -11)
			p.Text = ""
			p.AutoButtonColor = false
			p.ZIndex = 4
			p.Parent = parent
			frame(p, 1.1, 999, 0.25)
			local kn = Instance.new("Frame")
			kn.Size = UDim2.new(0, 16, 0, 16)
			kn.Position = UDim2.new(0, 3, 0.5, -8)
			kn.BackgroundColor3 = P.TM
			kn.ZIndex = 5
			kn.Parent = p
			Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)
			local st = init or false
			local function paint(v)
				st = v
				p.BackgroundColor3 = v and P.C or Color3.fromRGB(28, 36, 44)
				kn.BackgroundColor3 = v and Color3.fromRGB(240, 250, 255) or P.TM
				local pos = v and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
				TweenService:Create(kn, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = pos }):Play()
			end
			paint(st)
			p.MouseButton1Click:Connect(function()
				st = not st
				paint(st)
				if onT then onT(st) end
			end)
			return paint
		end

		local function row(parent, label, defVal, init, hasBox, onT, onI, getter)
			local r = Instance.new("Frame")
			r.Size = UDim2.new(1, -4, 0, 36)
			r.BackgroundColor3 = P.Card
			r.ZIndex = 3
			r.Parent = parent
			frame(r, 1.2, 7, 0.25)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, hasBox and -126 or -66, 1, 0)
			b.Position = UDim2.new(0, 8, 0, 0)
			b.BackgroundTransparency = 1
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextColor3 = P.TM
			b.TextSize = 11
			b.ZIndex = 4
			b.Parent = r
			local box = nil
			if hasBox then
				box = Instance.new("TextBox")
				box.Size = UDim2.new(0, 50, 0, 22)
				box.Position = UDim2.new(1, -116, 0.5, -11)
				box.BackgroundColor3 = P.Void
				box.TextColor3 = P.C
				box.TextSize = 11
				box.Text = tostring(defVal)
				box.ClearTextOnFocus = false
				box.ZIndex = 4
				box.Parent = r
				frame(box, 1, 6, 0.45)
				box.FocusLost:Connect(function()
					local n = tonumber(box.Text)
					if n and onI then onI(n) end
				end)
			end
			local st = init or false
			local paintP = pill(r, st, function(v)
				st = v
				onT(v)
				for _, fn in ipairs(uiList) do fn() end
			end)
			local hover = false
			local function paint()
				if getter then st = getter() end
				b.Font = F()
				b.Text = label
				b.TextColor3 = st and P.C or P.TM
				r.BackgroundColor3 = st and P.Active or (hover and P.Hover or P.Card)
				paintP(st)
				if box then box.Font = F(); box.TextColor3 = P.C end
			end
			b.MouseEnter:Connect(function() hover = true; paint() end)
			b.MouseLeave:Connect(function() hover = false; paint() end)
			b.MouseButton1Click:Connect(function()
				st = not st
				onT(st)
				paint()
				pulse(r, UDim2.new(1, -4, 0, 36), UDim2.new(1, -4, 0, 40), 0.18)
			end)
			paint()
			uiList[#uiList + 1] = paint
			return paint, box
		end

		local function presets(parent, list, getter, onSel)
			local r = Instance.new("Frame")
			r.Size = UDim2.new(1, -4, 0, 26)
			r.BackgroundTransparency = 1
			r.ZIndex = 3
			r.Parent = parent
			local btns = {}
			local n = #list
			local gap = 5
			local total = gap * (n - 1)
			for i, v in ipairs(list) do
				local b = Instance.new("TextButton")
				b.Size = UDim2.new(1 / n, -total / n, 1, 0)
				b.Position = UDim2.new((i - 1) / n, (i - 1) * (gap / n), 0, 0)
				b.BackgroundColor3 = P.Card
				b.TextColor3 = P.TMu
				b.Font = Enum.Font.Code
				b.TextSize = 11
				b.Text = "⚡ " .. tostring(v)
				b.ZIndex = 4
				b.Parent = r
				local st = frame(b, 1, 6, 0.45)
				btns[#btns + 1] = { b = b, st = st, v = v }
				b.MouseButton1Click:Connect(function()
					onSel(v)
					pulse(b, b.Size, UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, 30), 0.16)
				end)
			end
			local function paint()
				local cur = getter()
				for _, x in ipairs(btns) do
					local a = cur == x.v
					x.b.BackgroundColor3 = a and P.Active or P.Card
					x.b.TextColor3 = a and P.C or P.TMu
					x.st.Color = a and P.C or P.G
					x.st.Transparency = a and 0.15 or 0.55
				end
			end
			paint()
			uiList[#uiList + 1] = paint
			return paint
		end

		local function slider(parent, label, minV, maxV, step, initV, fmt, onChange)
			local h = 56
			local r = Instance.new("Frame")
			r.Size = UDim2.new(1, -4, 0, h)
			r.BackgroundColor3 = P.Card
			r.ZIndex = 3
			r.Parent = parent
			frame(r, 1.2, 7, 0.25)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -74, 0, 18)
			lbl.Position = UDim2.fromOffset(8, 5)
			lbl.BackgroundTransparency = 1
			lbl.Text = fmt(initV)
			lbl.TextColor3 = P.TM
			lbl.Font = Enum.Font.Code
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 4
			lbl.Parent = r
			local rb = Instance.new("TextButton")
			rb.Size = UDim2.new(0, 56, 0, h - 12)
			rb.Position = UDim2.new(1, -60, 0, 6)
			rb.BackgroundColor3 = Color3.fromRGB(38, 18, 22)
			rb.Text = "Restart"
			rb.TextColor3 = Color3.fromRGB(255, 165, 175)
			rb.Font = Enum.Font.GothamBold
			rb.TextSize = 11
			rb.ZIndex = 4
			rb.Parent = r
			frame(rb, 1, 7, 0.35)
			local hit = Instance.new("TextButton")
			hit.Size = UDim2.new(1, -72, 0, h - 24)
			hit.Position = UDim2.fromOffset(8, 22)
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.AutoButtonColor = false
			hit.ZIndex = 4
			hit.Parent = r
			local bg = Instance.new("Frame")
			bg.Size = UDim2.new(1, 0, 0, 10)
			bg.Position = UDim2.new(0, 0, 0.5, -5)
			bg.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
			bg.ZIndex = 4
			bg.Parent = hit
			Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = P.C
			fill.ZIndex = 5
			fill.Parent = bg
			Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
			local knob = Instance.new("Frame")
			knob.Size = UDim2.fromOffset(16, 18)
			knob.AnchorPoint = Vector2.new(0.5, 0.5)
			knob.BackgroundColor3 = Color3.new(1, 1, 1)
			knob.ZIndex = 6
			knob.Parent = bg
			Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 5)
			local function setV(val)
				local sn = math.floor((val - minV) / step + 0.5) * step + minV
				sn = math.clamp(tonumber(string.format("%.4f", sn)), minV, maxV)
				local fr = (sn - minV) / (maxV - minV)
				fill.Size = UDim2.new(fr, 0, 1, 0)
				knob.Position = UDim2.new(fr, 0, 0.5, 0)
				lbl.Text = fmt(sn)
				onChange(sn)
			end
			rb.MouseButton1Click:Connect(function() setV(initV) end)
			local sliding = false
			local function fromX(x)
				local aw = bg.AbsoluteSize.X
				if aw <= 0 then return end
				setV(minV + math.clamp((x - bg.AbsolutePosition.X) / aw, 0, 1) * (maxV - minV))
			end
			hit.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					sliding = true
					fromX(i.Position.X)
				end
			end)
			conns[#conns + 1] = UserInputService.InputChanged:Connect(function(i)
				if sliding and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
					fromX(i.Position.X)
				end
			end)
			conns[#conns + 1] = UserInputService.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					sliding = false
				end
			end)
			uiList[#uiList + 1] = function() fill.BackgroundColor3 = P.C end
			setV(initV)
			return setV
		end

		local function resetSp()
			local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if h then h.WalkSpeed = 16 end
		end
		local function resetJp()
			local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
			if h then h.UseJumpPower = false; h.JumpHeight = 7.2 end
		end

		local spPaint, spBox, jpPaint, jpBox, spPre, jpPre
		local function syncSp(v)
			S.SpV = v
			if spBox then spBox.Text = tostring(v) end
			if spPaint then spPaint() end
			if spPre then spPre() end
		end
		local function syncJp(v)
			S.JpV = v
			if jpBox then jpBox.Text = tostring(v) end
			if jpPaint then jpPaint() end
			if jpPre then jpPre() end
		end

		spPaint, spBox = row(pageM, "⚡ SPEED", S.SpV, S.SpOn, true,
			function(v) S.SpOn = v; if not v then resetSp() end end,
			function(n) if ALLOW_SP[n] then syncSp(n) elseif spBox then spBox.Text = tostring(S.SpV) end end)
		spPre = presets(pageM, SPEEDS, function() return S.SpV end,
			function(v) S.SpOn = true; syncSp(v) end)

		jpPaint, jpBox = row(pageM, "🦘 JUMP", S.JpV, S.JpOn, true,
			function(v) S.JpOn = v; if not v then resetJp() end end,
			function(n) if ALLOW_JP[n] then syncJp(n) elseif jpBox then jpBox.Text = tostring(S.JpV) end end)
		jpPre = presets(pageM, JUMPS, function() return S.JpV end,
			function(v) S.JpOn = true; syncJp(v) end)

		row(pageM, "👁 ESP PLAYERS", nil, S.EspP, false, function(v)
			S.EspP = v
			updEsp()
		end)
		row(pageM, "🍎 ESP FRUITS", nil, S.EspF, false, function(v) setFruit(v) end)
		row(pageM, "🌊 WATER WALK", nil, S.Water, false, function(v) S.Water = v end)
		row(pageM, "⚙ ANTI LAG", nil, S.AntiLag, false, function(v)
			if v then doAntiLag() else S.AntiLag = false end
		end, nil, function() return S.AntiLag end)

		local aimRow = row(pageM, "🎯 AIMBOT", nil, S.AimBox, false, function(v)
			S.AimBox = v
			S.AimOn = v
			refreshQuick()
		end, nil, function() return S.AimBox end)

		slider(pageM, "AIM DIST", 50, 3000, 50, S.AimDist,
			function(v) return string.format("🎯 AIM DIST: %d / 3000", v) end,
			function(v) S.AimDist = v end)

		atkInfo = Instance.new("TextLabel")
		atkInfo.Size = UDim2.new(1, -4, 0, 20)
		atkInfo.BackgroundTransparency = 1
		atkInfo.Text = "⚔ Swords & Guns only — Fruits excluded"
		atkInfo.TextColor3 = P.C
		atkInfo.Font = Enum.Font.Code
		atkInfo.TextSize = 10
		atkInfo.TextXAlignment = Enum.TextXAlignment.Center
		atkInfo.ZIndex = 3
		atkInfo.Parent = pageA
		uiList[#uiList + 1] = function() atkInfo.TextColor3 = P.C end

		row(pageA, "⚔ FAST ATTACK", nil, S.Fast, false, function(v) S.Fast = v end)
		row(pageA, "🎯 MULTI TARGET", nil, S.Multi, false, function(v) S.Multi = v end)
		row(pageA, "📍 AUTO PROX", nil, S.Prox, false, function(v) S.Prox = v end)
		row(pageA, "🧭 AUTO FACE", nil, S.Face, false, function(v) S.Face = v end)

		slider(pageA, "DELAY", 0.02, 0.50, 0.01, S.Delay,
			function(v) return string.format("⚔ DELAY: %.2fs / 0.50", v) end,
			function(v) S.Delay = v end)
		slider(pageA, "RANGE", 10, 300, 5, S.Range,
			function(v) return string.format("⚔ RANGE: %d / 300", v) end,
			function(v) S.Range = v end)

		row(pageS, "⛵ BOAT SPEED", nil, S.BoatOn, false, function(v) S.BoatOn = v end)
		slider(pageS, "BOAT", 0, MAX_BOAT, 1, S.BoatV,
			function(v) return string.format("⛵ BOAT: %d / %d", math.floor(v + 0.5), MAX_BOAT) end,
			function(v) S.BoatV = math.floor(v + 0.5) end)

		uiList[#uiList + 1] = function()
			XBtn.BackgroundColor3 = P.CD
			XBtn.TextColor3 = P.C
		end

		local rayP = RaycastParams.new()
		pcall(function() rayP.FilterType = Enum.RaycastFilterType.Exclude end)
		pcall(function()
			if rayP.FilterType ~= Enum.RaycastFilterType.Exclude then
				rayP.FilterType = Enum.RaycastFilterType.Blacklist
			end
		end)
		local lastScan, lastRay, lastWat, lastEsp = 0, 0, 0, 0
		local blockedHit = false
		local lastAtk, tIdx = 0, 0
		local atkCache = {}

		conns[#conns + 1] = RunService.RenderStepped:Connect(function()
			if unloaded then return end
			local ch = LP.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			Camera = Workspace.CurrentCamera
			local now = os.clock()

			if now - lastWat > 0.05 then
				lastWat = now
				if S.Water and root then
					if root.Position.Y > WATER_Y + 0.5 then
						water.CanCollide = true
						water.Position = Vector3.new(root.Position.X, WATER_Y - (WATER_T / 2), root.Position.Z)
					else
						water.CanCollide = false
						water.Position = Vector3.new(0, -500, 0)
					end
				else
					water.CanCollide = false
					water.Position = Vector3.new(0, -500, 0)
				end
			end

			if hum and root then
				if S.SpOn then
					local des = ALLOW_SP[S.SpV] and S.SpV or 100
					if now - lastRay > 0.05 then
						lastRay = now
						rayP.FilterDescendantsInstances = { ch, water }
						local dir = hum.MoveDirection
						blockedHit = false
						if dir.Magnitude > 0.05 then
							local hitR = Workspace:Raycast(root.Position, dir.Unit * 2.5, rayP)
							if hitR and hitR.Distance < 1.9 then blockedHit = true end
						end
					end
					if blockedHit then
						hum.WalkSpeed = 16
						local v = root.AssemblyLinearVelocity
						root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
					else
						hum.WalkSpeed = des
					end
				end
				if S.JpOn then
					local jp = ALLOW_JP[S.JpV] and S.JpV or 100
					hum.UseJumpPower = true
					hum.JumpPower = jp
				end
			end

			if now - lastScan > 0.15 then
				lastScan = now
				targetPart = closestTarget()
			end
			if targetPart and not targetPart.Parent then targetPart = nil end

			if not aimActive() or not targetPart or not targetPart.Parent then
				if Circle.Visible then Circle.Visible = false end
			else
				local cam = Workspace.CurrentCamera
				if cam then
					local tv, ton = cam:WorldToViewportPoint(targetPart.Position)
					if ton then
						Circle.Visible = true
						Circle.Position = UDim2.new(0, tv.X, 0, tv.Y)
					else
						Circle.Visible = false
					end
				else
					Circle.Visible = false
				end
			end

			if S.EspP and now - lastEsp >= 0.45 then
				lastEsp = now
				pcall(updEsp, root)
			end
		end)

		conns[#conns + 1] = RunService.Heartbeat:Connect(function()
			if unloaded then return end
			local ch = LP.Character
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if not ch or not root or not hum or hum.Health <= 0 then return end

			pcall(updateBoat, ch)

			local tool = ch:FindFirstChildOfClass("Tool")
			if not tool or isFruit(tool) or not (S.Fast or S.Prox) then return end
			local now = os.clock()
			if now - lastAtk < S.Delay then return end

			local enemies = Workspace:FindFirstChild("Enemies")
			if not enemies then return end
			local list = {}
			for _, m in ipairs(enemies:GetChildren()) do
				local eh = m:FindFirstChildOfClass("Humanoid")
				local hrp = m:FindFirstChild("HumanoidRootPart")
				if eh and hrp and eh.Health > 0 then
					local d = (hrp.Position - root.Position).Magnitude
					if d <= S.Range then list[#list + 1] = { m, hrp, d } end
				end
			end
			if #list == 0 then return end

			lastAtk = now
			table.sort(list, function(a, b) return a[3] < b[3] end)
			tIdx = (tIdx % math.min(#list, S.MaxT)) + 1
			local focus = S.Multi and list[tIdx] or list[1]

			if S.Face and focus then
				root.CFrame = CFrame.lookAt(root.Position, Vector3.new(focus[2].Position.X, root.Position.Y, focus[2].Position.Z))
			end

			local net = ReplicatedStorage:FindFirstChild("Modules")
			net = net and net:FindFirstChild("Net")
			if net then
				local regAtk = net:FindFirstChild("RE/RegisterAttack")
				local regHit = net:FindFirstChild("RE/RegisterHit")
				if regAtk then pcall(function() regAtk:FireServer(0) end) end
				if regHit then
					table.clear(atkCache)
					local lim = math.min(#list, S.MaxT)
					for i = 1, lim do atkCache[i] = { list[i][1], list[i][2] } end
					if S.Multi then
						for i = 1, lim do
							pcall(function() regHit:FireServer(list[i][2], atkCache) end)
						end
					else
						pcall(function() regHit:FireServer(focus[2], { { focus[1], focus[2] } }) end)
					end
				end
			end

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
			pcall(function() tool:Activate() end)
		end)

		FontBtn.MouseButton1Click:Connect(function()
			S.Bold = not S.Bold
			Title.Font = F()
			refreshTabs()
			for _, fn in ipairs(uiList) do fn() end
			refreshQuick()
			if S.EspP then updEsp() end
		end)

		refreshTabs()
		refreshQuick()
		setOpen(true)
	end

	local function tryPass()
		if PB.Text == "p.s6k" then
			PE.Text = ""
			build()
		else
			PE.Text = "Wrong password!"
			PB.Text = ""
		end
	end
	PBt.MouseButton1Click:Connect(tryPass)
	PB.FocusLost:Connect(function(enter)
		if enter then tryPass() end
	end)
	task.delay(1.2, function()
		if not G or not G.Parent then return end
		L.Visible = false
		PF.Visible = true
		pcall(function() PB:CaptureFocus() end)
	end)
end

local ok, err = pcall(main)
if ok then
	print("[HAMO] LOADED OK")
else
	warn("[HAMO ERROR] " .. tostring(err))
end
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

		local function unload()
			if unloaded then return end
			unloaded = true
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
		local tabM, tabMS = makeTab("PVP", 0, 0.34)
		local tabA, tabAS = makeTab("⚔ FAST ATK", 0.34, 0.33)
		local tabS, tabSS = makeTab("⛵ SEA", 0.67, 0.33)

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

		refreshTabs = function()
			pageM.Visible = S.Tab == "PVP"
			pageA.Visible = S.Tab == "FAST"
			pageS.Visible = S.Tab == "SEA"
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
		end
		tabM.MouseButton1Click:Connect(function() S.Tab = "PVP"; refreshTabs() end)
		tabA.MouseButton1Click:Connect(function() S.Tab = "FAST"; refreshTabs() end)
		tabS.MouseButton1Click:Connect(function() S.Tab = "SEA"; refreshTabs() end)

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

--[[
	WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
]]
--RELOAD GUI
if game.CoreGui:FindFirstChild("ToiletBroken") then
	game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Toilet Broken",Text = "GUI Already loaded, rejoin to re-execute",Duration = 5;})
	return
end
local version = 2
--VARIABLES
local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Light = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local httprequest = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
local mouse = plr:GetMouse()
ToiletDiscordInvite = "https://discord.gg/qn7kkj2w"
local ScriptWhitelist = {}
local ForceWhitelist = {}
local TargetedPlayer = nil
local OrbitActive = false
local BenxOrigin = nil
local HeadsitOrigin = nil
local StandOrigin = nil
local BackpackOrigin = nil
local DragOrigin = nil
local OrbitOrigin = nil
local FlySpeed = 50
local PotionTool = nil
local SavedCheckpoint = nil
local MinesFolder = nil
local CannonsFolders = {}

function CopyToiletDiscordInvite()
	pcall(function()
		if setclipboard then
			setclipboard(ToiletDiscordInvite)
		elseif toclipboard then
			toclipboard(ToiletDiscordInvite)
		elseif set_clipboard then
			set_clipboard(ToiletDiscordInvite)
		elseif Clipboard and Clipboard.set then
			Clipboard.set(ToiletDiscordInvite)
		end
	end)
end

CopyToiletDiscordInvite()

pcall(function()
	MinesFolder = game:GetService("Workspace").Landmines
	for i,v in pairs(game:GetService("Workspace"):GetChildren()) do
		if v.Name == "Cannons" then
			table.insert(CannonsFolders, v)
		end
	end
end)
--FUNCTIONS
_G.shield = function(id)
	if not table.find(ForceWhitelist,id) then
		table.insert(ForceWhitelist, id)
	end
end

local function RandomChar()
	local length = math.random(1,5)
	local array = {}
	for i = 1, length do
		array[i] = string.char(math.random(32, 126))
	end
	return table.concat(array)
end

local function ChangeToggleColor(Button)
	led = Button.Ticket_Asset
	if led.ImageColor3 == Color3.fromRGB(70, 70, 70) then
		led.ImageColor3 = Color3.fromRGB(235, 235, 235)
	else
		led.ImageColor3 = Color3.fromRGB(70, 70, 70)
	end
end

local function GetPing()
	return (game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())/1000
end

local function GetPlayer(UserDisplay)
	if UserDisplay ~= "" then
        for i,v in pairs(Players:GetPlayers()) do
            if v.Name:lower():match(UserDisplay) or v.DisplayName:lower():match(UserDisplay) then
                return v
            end
        end
		return nil
	else
		return nil
    end
end

local function GetCharacter(Player)
	if Player.Character then
		return Player.Character
	end
end

local function GetRoot(Player)
	if GetCharacter(Player):FindFirstChild("HumanoidRootPart") then
		return GetCharacter(Player).HumanoidRootPart
	end
end

local function TeleportTO(posX,posY,posZ,player,method)
	pcall(function()
		if method == "safe" then
			task.spawn(function()
				for i = 1,30 do
					task.wait()
					GetRoot(plr).Velocity = Vector3.new(0,0,0)
					if player == "pos" then
						GetRoot(plr).CFrame = CFrame.new(posX,posY,posZ)
					else
						GetRoot(plr).CFrame = CFrame.new(GetRoot(player).Position)+Vector3.new(0,2,0)
					end
				end
			end)
		else
			GetRoot(plr).Velocity = Vector3.new(0,0,0)
			if player == "pos" then
				GetRoot(plr).CFrame = CFrame.new(posX,posY,posZ)
			else
				GetRoot(plr).CFrame = CFrame.new(GetRoot(player).Position)+Vector3.new(0,2,0)
			end
		end
	end)
end

local function PredictionTP(player,method)
	local root = GetRoot(player)
	local pos = root.Position
	local vel = root.Velocity
	GetRoot(plr).CFrame = CFrame.new((pos.X)+(vel.X)*(GetPing()*3.5),(pos.Y)+(vel.Y)*(GetPing()*2),(pos.Z)+(vel.Z)*(GetPing()*3.5))
	if method == "safe" then
		task.wait()
		GetRoot(plr).CFrame = CFrame.new(pos)
		task.wait()
		GetRoot(plr).CFrame = CFrame.new((pos.X)+(vel.X)*(GetPing()*3.5),(pos.Y)+(vel.Y)*(GetPing()*2),(pos.Z)+(vel.Z)*(GetPing()*3.5))
	end
end

local function Touch(x,root)
	pcall(function()
		x = x:FindFirstAncestorWhichIsA("Part")
		if x then
			if firetouchinterest then
				task.spawn(function()
					firetouchinterest(x, root, 1)
					task.wait()
					firetouchinterest(x, root, 0)
				end)
			end
		end
	end)
end


local function GetPush()
	local TempPush = nil
	pcall(function()
		if plr.Backpack:FindFirstChild("Push") then
			PushTool = plr.Backpack.Push
			PushTool.Parent = plr.Character
			TempPush = PushTool
		end
		for i,v in pairs(Players:GetPlayers()) do
			if v.Character:FindFirstChild("Push") then
				TempPush = v.Character.Push
			end
		end
	end)
	return TempPush
end

local function CheckPotion()
	if plr.Backpack:FindFirstChild("potion") then
		PotionTool = plr.Backpack:FindFirstChild("potion")
		return true
	elseif plr.Character:FindFirstChild("potion") then
		PotionTool = plr.Character:FindFirstChild("potion")
		return true
	else
		return false
	end
end

local function Push(Target)
	local Push = GetPush()
	local FixTool = nil
	if Push ~= nil then
		local args = {[1] = Target.Character}
		GetPush().PushTool:FireServer(unpack(args))
	end
	if plr.Character:FindFirstChild("Push") then
		plr.Character.Push.Parent = plr.Backpack
	end
	if plr.Character:FindFirstChild("ModdedPush") then
		FixTool = plr.Character:FindFirstChild("ModdedPush")
		FixTool.Parent = plr.Backpack
		FixTool.Parent = plr.Character
	end
	if plr.Character:FindFirstChild("ClickTarget") then
		FixTool = plr.Character:FindFirstChild("ClickTarget")
		FixTool.Parent = plr.Backpack
		FixTool.Parent = plr.Character
	end
	if plr.Character:FindFirstChild("potion") then
		FixTool = plr.Character:FindFirstChild("potion")
		FixTool.Parent = plr.Backpack
		FixTool.Parent = plr.Character
	end
end

local function ToggleRagdoll(bool)
	pcall(function()
		plr.Character["Falling down"].Disabled = bool
		plr.Character["Swimming"].Disabled = bool
		plr.Character["StartRagdoll"].Disabled = bool
		plr.Character["Pushed"].Disabled = bool
		plr.Character["RagdollMe"].Disabled = bool
	end)
end

local function ToggleVoidProtection(bool)
	if bool then
		game.Workspace.FallenPartsDestroyHeight = 0/0
	else
		game.Workspace.FallenPartsDestroyHeight = -500
	end
end

local function PlayAnim(id,time,speed)
	pcall(function()
		plr.Character.Animate.Disabled = false
		local hum = plr.Character.Humanoid
		local animtrack = hum:GetPlayingAnimationTracks()
		for i,track in pairs(animtrack) do
			track:Stop()
		end
		plr.Character.Animate.Disabled = true
		local Anim = Instance.new("Animation")
		Anim.AnimationId = "rbxassetid://"..id
		local loadanim = hum:LoadAnimation(Anim)
		loadanim:Play()
		loadanim.TimePosition = time
		loadanim:AdjustSpeed(speed)
		loadanim.Stopped:Connect(function()
			plr.Character.Animate.Disabled = false
			for i, track in pairs (animtrack) do
        		track:Stop()
    		end
		end)
	end)
end

local function StopAnim()
	plr.Character.Animate.Disabled = false
    local animtrack = plr.Character.Humanoid:GetPlayingAnimationTracks()
    for i, track in pairs (animtrack) do
        track:Stop()
    end
end

local function SendNotify(title, message, duration)
	game:GetService("StarterGui"):SetCore("SendNotification", {Title = title,Text = message,Duration = duration;})
end

AimHue = 0
AimRainbowFov = false
AimRainbowSpeed = 0.005
AimFov = 100
AimAiming = false
AimPredictionStrength = 0.065
AimSmoothing = 0.05
AimAssistEnabled = false
AimWallCheck = true
AimStickyAim = false
AimTeamCheck = false
AimHealthCheck = false
AimMinHealth = 0
AimCircleColor = Color3.fromRGB(255, 0, 0)
AimTargetedCircleColor = Color3.fromRGB(0, 255, 0)
AimCurrentTarget = nil
AimFovCircle = nil

pcall(function()
	AimFovCircle = Drawing.new("Circle")
	AimFovCircle.Thickness = 2
	AimFovCircle.Radius = AimFov
	AimFovCircle.Filled = false
	AimFovCircle.Color = AimCircleColor
	AimFovCircle.Visible = false
end)

function AimCheckTeam(player)
	if AimTeamCheck and player.Team == plr.Team then
		return true
	end
	return false
end

function AimCheckWall(targetCharacter)
	local targetHead = targetCharacter and targetCharacter:FindFirstChild("Head")
	if not targetHead then
		return true
	end

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return true
	end

	local origin = currentCamera.CFrame.Position
	local offset = targetHead.Position - origin
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {plr.Character, targetCharacter}
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

	local raycastResult = workspace:Raycast(origin, offset.Unit * offset.Magnitude, raycastParams)
	return raycastResult and raycastResult.Instance ~= nil
end

function AimGetTarget()
	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return nil
	end

	local nearestPlayer = nil
	local shortestCursorDistance = AimFov
	local shortestPlayerDistance = math.huge
	local cameraPos = currentCamera.CFrame.Position

	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local head = character and character:FindFirstChild("Head")
		if player ~= plr and character and humanoid and head and not AimCheckTeam(player) then
			if humanoid.Health >= AimMinHealth or not AimHealthCheck then
				local headPos = currentCamera:WorldToViewportPoint(head.Position)
				local screenPos = Vector2.new(headPos.X, headPos.Y)
				local mousePos = Vector2.new(mouse.X, mouse.Y)
				local cursorDistance = (screenPos - mousePos).Magnitude
				local playerDistance = (head.Position - cameraPos).Magnitude

				if cursorDistance < shortestCursorDistance and headPos.Z > 0 then
					if not AimCheckWall(character) or not AimWallCheck then
						if playerDistance < shortestPlayerDistance then
							shortestPlayerDistance = playerDistance
							shortestCursorDistance = cursorDistance
							nearestPlayer = player
						end
					end
				end
			end
		end
	end

	return nearestPlayer
end

function AimPredict(player)
	local character = player and player.Character
	local head = character and character:FindFirstChild("Head")
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if head and hrp then
		return head.Position + (hrp.Velocity * AimPredictionStrength)
	end
	return nil
end

function AimSmooth(from, to)
	return from:Lerp(to, AimSmoothing)
end

function AimAt(player)
	local currentCamera = workspace.CurrentCamera
	local predictedPosition = AimPredict(player)
	local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if currentCamera and predictedPosition and humanoid then
		if humanoid.Health >= AimMinHealth or not AimHealthCheck then
			local targetCFrame = CFrame.new(currentCamera.CFrame.Position, predictedPosition)
			currentCamera.CFrame = AimSmooth(currentCamera.CFrame, targetCFrame)
		end
	end
end

RunService.RenderStepped:Connect(function()
	if not AimAssistEnabled then
		return
	end

	if AimFovCircle then
		AimFovCircle.Position = Vector2.new(mouse.X, mouse.Y + 50)
		AimFovCircle.Radius = AimFov
		AimFovCircle.Visible = true

		if AimRainbowFov then
			AimHue = AimHue + AimRainbowSpeed
			if AimHue > 1 then
				AimHue = 0
			end
			AimFovCircle.Color = Color3.fromHSV(AimHue, 1, 1)
		elseif AimAiming and AimCurrentTarget then
			AimFovCircle.Color = AimTargetedCircleColor
		else
			AimFovCircle.Color = AimCircleColor
		end
	end

	if AimAiming then
		if AimStickyAim and AimCurrentTarget and AimCurrentTarget.Character and AimCurrentTarget.Character:FindFirstChild("Head") then
			local currentCamera = workspace.CurrentCamera
			local headPos = currentCamera and currentCamera:WorldToViewportPoint(AimCurrentTarget.Character.Head.Position)
			local cursorDistance = headPos and (Vector2.new(headPos.X, headPos.Y) - Vector2.new(mouse.X, mouse.Y)).Magnitude or math.huge

			if cursorDistance > AimFov or (AimWallCheck and AimCheckWall(AimCurrentTarget.Character)) or AimCheckTeam(AimCurrentTarget) then
				AimCurrentTarget = nil
			end
		end

		if not AimStickyAim or not AimCurrentTarget then
			AimCurrentTarget = AimGetTarget()
		end

		if AimCurrentTarget then
			AimAt(AimCurrentTarget)
		end
	else
		AimCurrentTarget = nil
	end
end)

mouse.Button2Down:Connect(function()
	if AimAssistEnabled then
		AimAiming = true
	end
end)

mouse.Button2Up:Connect(function()
	if AimAssistEnabled then
		AimAiming = false
	end
end)

ESPTeamCheckEnabled = false
ESPAliveCheckEnabled = false
ESPNameEnabled = false
ESPDistanceEnabled = false
ESPWeaponEnabled = false
ESPHealthEnabled = false
ESPBox2DEnabled = false
ESPTracerEnabled = false
ESPChamsEnabled = false
ESPBox2DThickness = 2
ESPTracerThickness = 2
ESPTextColor = Color3.fromRGB(235, 235, 235)
ESPBoxColor = Color3.fromRGB(235, 235, 235)
ESPTracerColor = Color3.fromRGB(235, 235, 235)
ESPChamsFillColor = Color3.fromRGB(160, 160, 160)
ESPChamsOutlineColor = Color3.fromRGB(235, 235, 235)
ESPNameTexts = {}
ESPDistanceTexts = {}
ESPWeaponTexts = {}
ESPHealthTexts = {}
ESPBox2DDrawings = {}
ESPTracerLines = {}
ESPChamsHighlights = {}
ESPPlayerStateCache = {}
ESPLastTextUpdateAt = 0
ESPTextUpdateInterval = 1 / 30

function ESPIsAnyFeatureEnabled()
	return ESPNameEnabled
		or ESPDistanceEnabled
		or ESPWeaponEnabled
		or ESPHealthEnabled
		or ESPBox2DEnabled
		or ESPTracerEnabled
		or ESPChamsEnabled
end

function ESPIsSameTeamPlayer(otherPlayer)
	if not otherPlayer or otherPlayer == plr then
		return false
	end

	if plr.Team ~= nil and otherPlayer.Team ~= nil then
		if plr.Team == otherPlayer.Team or plr.Team.Name == otherPlayer.Team.Name then
			return true
		end
	end

	return plr.TeamColor == otherPlayer.TeamColor
end

function ESPGetPlayerState(player)
	local state = ESPPlayerStateCache[player]
	if not state then
		state = {}
		ESPPlayerStateCache[player] = state
	end

	local character = player.Character
	if state.character ~= character then
		state.character = character
		state.head = character and character:FindFirstChild("Head") or nil
		state.rootPart = character and character:FindFirstChild("HumanoidRootPart") or nil
		state.humanoid = character and character:FindFirstChildOfClass("Humanoid") or nil
		state.lastToolName = nil
		state.lastToolRefreshAt = 0
		state.lastHealthText = nil
		state.lastDistanceText = nil
		return state
	end

	if character then
		if not state.head or state.head.Parent ~= character then
			state.head = character:FindFirstChild("Head")
		end
		if not state.rootPart or state.rootPart.Parent ~= character then
			state.rootPart = character:FindFirstChild("HumanoidRootPart")
		end
		if not state.humanoid or state.humanoid.Parent ~= character then
			state.humanoid = character:FindFirstChildOfClass("Humanoid")
		end
	else
		state.head = nil
		state.rootPart = nil
		state.humanoid = nil
	end

	return state
end

function ESPGetEquippedToolName(state, character, now)
	if not character then
		return "None"
	end

	if not state.lastToolName or (now - (state.lastToolRefreshAt or 0)) >= 0.2 then
		local tool = character:FindFirstChildOfClass("Tool")
		state.lastToolName = tool and tool.Name or "None"
		state.lastToolRefreshAt = now
	end

	return state.lastToolName
end

function ESPGetOrCreateText(store, player)
	local text = store[player]
	if text then
		return text
	end

	text = Drawing.new("Text")
	text.Visible = false
	text.Center = true
	text.Size = 16
	text.Font = 2
	text.Transparency = 1
	text.Outline = true
	store[player] = text
	return text
end

function ESPUpdateText(text, content, position, color)
	text.Text = content
	text.Position = position
	text.Color = color
	text.Outline = true
	text.Visible = true
end

function ESPHideText(store, player)
	local text = store[player]
	if text then
		text.Visible = false
	end
end

function ESPRemoveText(store, player)
	local text = store[player]
	if text then
		pcall(function()
			text:Remove()
		end)
		store[player] = nil
	end
end

function ESPGetOrCreateSquare(player)
	local square = ESPBox2DDrawings[player]
	if square then
		return square
	end

	square = Drawing.new("Square")
	square.Visible = false
	square.Filled = false
	square.Transparency = 1
	ESPBox2DDrawings[player] = square
	return square
end

function ESPHideSquare(player)
	local square = ESPBox2DDrawings[player]
	if square then
		square.Visible = false
	end
end

function ESPRemoveSquare(player)
	local square = ESPBox2DDrawings[player]
	if square then
		pcall(function()
			square:Remove()
		end)
		ESPBox2DDrawings[player] = nil
	end
end

function ESPGetOrCreateTracer(player)
	local line = ESPTracerLines[player]
	if line then
		return line
	end

	line = Drawing.new("Line")
	line.Visible = false
	line.Color = ESPTracerColor
	line.Thickness = ESPTracerThickness
	line.Transparency = 1
	ESPTracerLines[player] = line
	return line
end

function ESPHideTracer(player)
	local line = ESPTracerLines[player]
	if line then
		line.Visible = false
	end
end

function ESPRemoveTracer(player)
	local line = ESPTracerLines[player]
	if line then
		pcall(function()
			line:Remove()
		end)
		ESPTracerLines[player] = nil
	end
end

function ESPEnsureChams(player, character)
	local highlight = ESPChamsHighlights[player]
	if highlight and highlight.Parent == character then
		return highlight
	end

	if highlight then
		pcall(function()
			highlight:Destroy()
		end)
	end

	highlight = Instance.new("Highlight")
	highlight.Name = "ToiletBrokenESPChams"
	highlight.Adornee = character
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = character
	ESPChamsHighlights[player] = highlight
	return highlight
end

function ESPDisableChams(player)
	local highlight = ESPChamsHighlights[player]
	if highlight then
		highlight.Enabled = false
	end
end

function ESPRemoveChams(player)
	local highlight = ESPChamsHighlights[player]
	if highlight then
		pcall(function()
			highlight:Destroy()
		end)
		ESPChamsHighlights[player] = nil
	end
end

function ESPHideAllForPlayer(player)
	ESPHideText(ESPNameTexts, player)
	ESPHideText(ESPDistanceTexts, player)
	ESPHideText(ESPWeaponTexts, player)
	ESPHideText(ESPHealthTexts, player)
	ESPHideSquare(player)
	ESPHideTracer(player)
	ESPDisableChams(player)
end

function ESPRemoveAllForPlayer(player)
	ESPRemoveText(ESPNameTexts, player)
	ESPRemoveText(ESPDistanceTexts, player)
	ESPRemoveText(ESPWeaponTexts, player)
	ESPRemoveText(ESPHealthTexts, player)
	ESPRemoveSquare(player)
	ESPRemoveTracer(player)
	ESPRemoveChams(player)
	ESPPlayerStateCache[player] = nil
end

function ESPHideAll()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= plr then
			ESPHideAllForPlayer(player)
		end
	end
end

RunService.RenderStepped:Connect(function()
	if not ESPIsAnyFeatureEnabled() then
		return
	end

	local currentCamera = workspace.CurrentCamera
	if not currentCamera then
		return
	end

	local now = os.clock()
	local shouldRefreshText = (now - ESPLastTextUpdateAt) >= ESPTextUpdateInterval
	if shouldRefreshText then
		ESPLastTextUpdateAt = now
	end

	local viewport = currentCamera.ViewportSize
	local tracerOrigin = Vector2.new(viewport.X * 0.5, viewport.Y - 2)
	local cameraPosition = currentCamera.CFrame.Position

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= plr then
			local state = ESPGetPlayerState(player)
			local character = state.character
			local head = state.head
			local rootPart = state.rootPart
			local humanoid = state.humanoid

			if not head or not rootPart or not humanoid then
				ESPHideAllForPlayer(player)
			elseif ESPAliveCheckEnabled and humanoid.Health <= 0 then
				ESPHideAllForPlayer(player)
			elseif ESPTeamCheckEnabled and ESPIsSameTeamPlayer(player) then
				ESPHideAllForPlayer(player)
			else
				local headProjection, onScreen = currentCamera:WorldToViewportPoint(head.Position)
				local rootProjection = currentCamera:WorldToViewportPoint(rootPart.Position)
				local bottomProjection = currentCamera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))

				if not onScreen or headProjection.Z <= 0 then
					ESPHideAllForPlayer(player)
				else
					local screenPoint = Vector2.new(headProjection.X, headProjection.Y)
					local bottomPoint = Vector2.new(bottomProjection.X, bottomProjection.Y)
					local boxHeight = math.abs(bottomPoint.Y - screenPoint.Y)
					local boxWidth = boxHeight / 2
					local boxPosition = Vector2.new(screenPoint.X - (boxWidth / 2), screenPoint.Y)
					local boxBottomCenter = Vector2.new(screenPoint.X, bottomPoint.Y)

					if ESPNameEnabled then
						ESPUpdateText(ESPGetOrCreateText(ESPNameTexts, player), player.Name, Vector2.new(screenPoint.X, screenPoint.Y - 18), ESPTextColor)
					else
						ESPHideText(ESPNameTexts, player)
					end

					if ESPHealthEnabled then
						local healthValue = state.lastHealthText
						if shouldRefreshText or not healthValue then
							healthValue = string.format("%.0f/%.0f", humanoid.Health, humanoid.MaxHealth)
							state.lastHealthText = healthValue
						end
						ESPUpdateText(ESPGetOrCreateText(ESPHealthTexts, player), healthValue, Vector2.new(screenPoint.X, screenPoint.Y - 34), ESPTextColor)
					else
						ESPHideText(ESPHealthTexts, player)
					end

					if ESPWeaponEnabled then
						ESPUpdateText(ESPGetOrCreateText(ESPWeaponTexts, player), ESPGetEquippedToolName(state, character, now), Vector2.new(screenPoint.X, bottomPoint.Y + 4), ESPTextColor)
					else
						ESPHideText(ESPWeaponTexts, player)
					end

					if ESPDistanceEnabled then
						local distanceValue = state.lastDistanceText
						if shouldRefreshText or not distanceValue then
							distanceValue = string.format("%d studs", math.floor((cameraPosition - rootPart.Position).Magnitude))
							state.lastDistanceText = distanceValue
						end
						ESPUpdateText(ESPGetOrCreateText(ESPDistanceTexts, player), distanceValue, Vector2.new(screenPoint.X, bottomPoint.Y + 22), ESPTextColor)
					else
						ESPHideText(ESPDistanceTexts, player)
					end

					if ESPBox2DEnabled and rootProjection.Z > 0 and bottomProjection.Z > 0 then
						local square = ESPGetOrCreateSquare(player)
						square.Position = boxPosition
						square.Size = Vector2.new(boxWidth, boxHeight)
						square.Color = ESPBoxColor
						square.Thickness = ESPBox2DThickness
						square.Visible = true
					else
						ESPHideSquare(player)
					end

					if ESPTracerEnabled then
						local line = ESPGetOrCreateTracer(player)
						line.From = tracerOrigin
						line.To = boxBottomCenter
						line.Color = ESPTracerColor
						line.Thickness = ESPTracerThickness
						line.Visible = true
					else
						ESPHideTracer(player)
					end

					if ESPChamsEnabled then
						local highlight = ESPEnsureChams(player, character)
						highlight.FillColor = ESPChamsFillColor
						highlight.OutlineColor = ESPChamsOutlineColor
						highlight.FillTransparency = 0.5
						highlight.OutlineTransparency = 0
						highlight.Enabled = true
					else
						ESPDisableChams(player)
					end
				end
			end
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	ESPRemoveAllForPlayer(player)
end)

--LOAD GUI
task.wait(0.1)
local ToiletBroken = Instance.new("ScreenGui")
local Background = Instance.new("ImageLabel")
local TitleBarLabel = Instance.new("TextLabel")
local SectionList = Instance.new("Frame")
local Home_Section_Button = Instance.new("TextButton")
Aim_Section_Button = Instance.new("TextButton")
ESP_Section_Button = Instance.new("TextButton")
local Character_Section_Button = Instance.new("TextButton")
local Target_Section_Button = Instance.new("TextButton")
local Animations_Section_Button = Instance.new("TextButton")
local Misc_Section_Button = Instance.new("TextButton")
local Credits_Section_Button = Instance.new("TextButton")
local UnloadUi_Button = Instance.new("TextButton")
Aim_Section = Instance.new("ScrollingFrame")
ESP_Section = Instance.new("ScrollingFrame")
AimAssist_Button = Instance.new("TextButton")
AimWallCheck_Button = Instance.new("TextButton")
AimStickyAim_Button = Instance.new("TextButton")
AimTeamCheck_Button = Instance.new("TextButton")
AimHealthCheck_Button = Instance.new("TextButton")
AimRainbowFov_Button = Instance.new("TextButton")
AimFov_Button = Instance.new("TextButton")
AimFov_Input = Instance.new("TextBox")
AimPrediction_Button = Instance.new("TextButton")
AimPrediction_Input = Instance.new("TextBox")
AimSmoothing_Button = Instance.new("TextButton")
AimSmoothing_Input = Instance.new("TextBox")
AimMinHealth_Button = Instance.new("TextButton")
AimMinHealth_Input = Instance.new("TextBox")
ESPTeamCheck_Button = Instance.new("TextButton")
ESPAliveCheck_Button = Instance.new("TextButton")
ESPName_Button = Instance.new("TextButton")
ESPDistance_Button = Instance.new("TextButton")
ESPWeapon_Button = Instance.new("TextButton")
ESPHealth_Button = Instance.new("TextButton")
ESPBox2D_Button = Instance.new("TextButton")
ESPBoxSize_Button = Instance.new("TextButton")
ESPBoxSize_Input = Instance.new("TextBox")
ESPTracer_Button = Instance.new("TextButton")
ESPTracerSize_Button = Instance.new("TextButton")
ESPTracerSize_Input = Instance.new("TextBox")
ESPChams_Button = Instance.new("TextButton")
local Home_Section = Instance.new("ScrollingFrame")
local Profile_Image = Instance.new("ImageLabel")
local Welcome_Label = Instance.new("TextLabel")
local Announce_Label = Instance.new("TextLabel")
local Character_Section = Instance.new("ScrollingFrame")
local WalkSpeed_Button = Instance.new("TextButton")
local WalkSpeed_Input = Instance.new("TextBox")
local ClearCheckpoint_Button = Instance.new("TextButton")
local JumpPower_Input = Instance.new("TextBox")
local JumpPower_Button = Instance.new("TextButton")
local SaveCheckpoint_Button = Instance.new("TextButton")
local Respawn_Button = Instance.new("TextButton")
local FlySpeed_Button = Instance.new("TextButton")
local FlySpeed_Input = Instance.new("TextBox")
local Fly_Button = Instance.new("TextButton")
Noclip_Button = Instance.new("TextButton")
CtrlClickTP_Button = Instance.new("TextButton")
local Target_Section = Instance.new("ScrollingFrame")
local TargetImage = Instance.new("ImageLabel")
local ClickTargetTool_Button = Instance.new("ImageButton")
local TargetName_Input = Instance.new("TextBox")
local UserIDTargetLabel = Instance.new("TextLabel")
local ViewTarget_Button = Instance.new("TextButton")
local FlingTarget_Button = Instance.new("TextButton")
local BenxTarget_Button = Instance.new("TextButton")
local TeleportTarget_Button = Instance.new("TextButton")
local HeadsitTarget_Button = Instance.new("TextButton")
local StandTarget_Button = Instance.new("TextButton")
local BackpackTarget_Button = Instance.new("TextButton")
local DragTarget_Button = Instance.new("TextButton")
local OrbitTarget_Button = Instance.new("TextButton")
local Animations_Section = Instance.new("ScrollingFrame")
local VampireAnim_Button = Instance.new("TextButton")
local HeroAnim_Button = Instance.new("TextButton")
local ZombieClassicAnim_Button = Instance.new("TextButton")
local MageAnim_Button = Instance.new("TextButton")
local GhostAnim_Button = Instance.new("TextButton")
local ElderAnim_Button = Instance.new("TextButton")
local LevitationAnim_Button = Instance.new("TextButton")
local AstronautAnim_Button = Instance.new("TextButton")
local NinjaAnim_Button = Instance.new("TextButton")
local WerewolfAnim_Button = Instance.new("TextButton")
local CartoonAnim_Button = Instance.new("TextButton")
local PirateAnim_Button = Instance.new("TextButton")
local SneakyAnim_Button = Instance.new("TextButton")
local ToyAnim_Button = Instance.new("TextButton")
local KnightAnim_Button = Instance.new("TextButton")
--NEWS
local ConfidentAnim_Button = Instance.new("TextButton")
local PopstarAnim_Button = Instance.new("TextButton")
local PrincessAnim_Button = Instance.new("TextButton")
local CowboyAnim_Button = Instance.new("TextButton")
local PatrolAnim_Button = Instance.new("TextButton")
local ZombieFEAnim_Button = Instance.new("TextButton")
--NEWS
local Misc_Section = Instance.new("ScrollingFrame")
local AntiFling_Button = Instance.new("TextButton")
local AntiAFK_Button = Instance.new("TextButton")
local Shaders_Button = Instance.new("TextButton")
local Day_Button = Instance.new("TextButton")
local Night_Button = Instance.new("TextButton")
local Rejoin_Button = Instance.new("TextButton")
local CMDX_Button = Instance.new("TextButton")
local InfYield_Button = Instance.new("TextButton")
local Serverhop_Button = Instance.new("TextButton")
local Explode_Button = Instance.new("TextButton")
local Credits_Section = Instance.new("ScrollingFrame")
local Credits_Label = Instance.new("TextLabel")
local CornerAsset = Instance.new("ImageLabel")
local Assets = Instance.new("Folder")
local Ticket_Asset = Instance.new("ImageButton")
local Click_Asset = Instance.new("ImageButton")
local Velocity_Asset = Instance.new("BodyAngularVelocity")
local Fly_Pad = Instance.new("ImageButton")
local UIGradient = Instance.new("UIGradient")
local FlyAButton = Instance.new("TextButton")
local FlyDButton = Instance.new("TextButton")
local FlyWButton = Instance.new("TextButton")
local FlySButton = Instance.new("TextButton")
local OpenClose = Instance.new("ImageButton")
local UICornerOC = Instance.new("UICorner")

local function CreateToggle(Button)
	local NewToggle = Ticket_Asset:Clone()
	NewToggle.Parent = Button
end

local function CreateClicker(Button)
	local NewClicker = Click_Asset:Clone()
	NewClicker.Parent = Button
end

ToiletBroken.Name = "ToiletBroken"
ToiletBroken.Parent = game.CoreGui
ToiletBroken.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

Background.Name = "Background"
Background.Parent = ToiletBroken
Background.AnchorPoint = Vector2.new(0.5, 0.5)
Background.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Background.BorderColor3 = Color3.fromRGB(160, 160, 160)
Background.Position = UDim2.new(0.5, 0, 0.5, 0)
Background.Size = UDim2.new(0, 500, 0, 350)
Background.ZIndex = 9
Background.Image = "rbxassetid://159991693"
Background.ImageColor3 = Color3.fromRGB(160, 160, 160)
Background.ImageTransparency = 0.600
Background.ScaleType = Enum.ScaleType.Tile
Background.SliceCenter = Rect.new(0, 256, 0, 256)
Background.TileSize = UDim2.new(0, 30, 0, 30)
Background.Active = true
Background.Draggable = true

TitleBarLabel.Name = "TitleBarLabel"
TitleBarLabel.Parent = Background
TitleBarLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
TitleBarLabel.BackgroundTransparency = 0.250
TitleBarLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
TitleBarLabel.BorderSizePixel = 0
TitleBarLabel.Size = UDim2.new(1, 0, 0, 30)
TitleBarLabel.Font = Enum.Font.Unknown
TitleBarLabel.Text = "__________/TOILETBROKEN\\_________"
TitleBarLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
TitleBarLabel.TextScaled = true
TitleBarLabel.TextSize = 14.000
TitleBarLabel.TextWrapped = true
TitleBarLabel.TextXAlignment = Enum.TextXAlignment.Left

SectionList.Name = "SectionList"
SectionList.Parent = Background
SectionList.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
SectionList.BackgroundTransparency = 0.500
SectionList.BorderColor3 = Color3.fromRGB(0, 0, 0)
SectionList.BorderSizePixel = 0
SectionList.Position = UDim2.new(0, 0, 0, 30)
SectionList.Size = UDim2.new(0, 105, 0, 320)

Home_Section_Button.Name = "Home_Section_Button"
Home_Section_Button.Parent = SectionList
Home_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Home_Section_Button.BackgroundTransparency = 0.500
Home_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Home_Section_Button.BorderSizePixel = 0
Home_Section_Button.Position = UDim2.new(0, 0, 0, 25)
Home_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Home_Section_Button.Font = Enum.Font.Oswald
Home_Section_Button.Text = "Home"
Home_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Home_Section_Button.TextScaled = true
Home_Section_Button.TextSize = 14.000
Home_Section_Button.TextWrapped = true

Aim_Section_Button.Name = "Aim_Section_Button"
Aim_Section_Button.Parent = SectionList
Aim_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Aim_Section_Button.BackgroundTransparency = 0.500
Aim_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Aim_Section_Button.BorderSizePixel = 0
Aim_Section_Button.Position = UDim2.new(0, 0, 0, 60)
Aim_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Aim_Section_Button.Font = Enum.Font.Oswald
Aim_Section_Button.Text = "Aim"
Aim_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Aim_Section_Button.TextScaled = true
Aim_Section_Button.TextSize = 14.000
Aim_Section_Button.TextWrapped = true

ESP_Section_Button.Name = "ESP_Section_Button"
ESP_Section_Button.Parent = SectionList
ESP_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ESP_Section_Button.BackgroundTransparency = 0.500
ESP_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ESP_Section_Button.BorderSizePixel = 0
ESP_Section_Button.Position = UDim2.new(0, 0, 0, 95)
ESP_Section_Button.Size = UDim2.new(0, 105, 0, 30)
ESP_Section_Button.Font = Enum.Font.Oswald
ESP_Section_Button.Text = "ESP"
ESP_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ESP_Section_Button.TextScaled = true
ESP_Section_Button.TextSize = 14.000
ESP_Section_Button.TextWrapped = true

Character_Section_Button.Name = "Character_Section_Button"
Character_Section_Button.Parent = SectionList
Character_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Character_Section_Button.BackgroundTransparency = 0.500
Character_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Character_Section_Button.BorderSizePixel = 0
Character_Section_Button.Position = UDim2.new(0, 0, 0, 130)
Character_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Character_Section_Button.Font = Enum.Font.Oswald
Character_Section_Button.Text = "Character"
Character_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Character_Section_Button.TextScaled = true
Character_Section_Button.TextSize = 14.000
Character_Section_Button.TextWrapped = true

Target_Section_Button.Name = "Target_Section_Button"
Target_Section_Button.Parent = SectionList
Target_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Target_Section_Button.BackgroundTransparency = 0.500
Target_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Target_Section_Button.BorderSizePixel = 0
Target_Section_Button.Position = UDim2.new(0, 0, 0, 165)
Target_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Target_Section_Button.Font = Enum.Font.Oswald
Target_Section_Button.Text = "Target"
Target_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Target_Section_Button.TextScaled = true
Target_Section_Button.TextSize = 14.000
Target_Section_Button.TextWrapped = true

Animations_Section_Button.Name = "Animations_Section_Button"
Animations_Section_Button.Parent = SectionList
Animations_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Animations_Section_Button.BackgroundTransparency = 0.500
Animations_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Animations_Section_Button.BorderSizePixel = 0
Animations_Section_Button.Position = UDim2.new(0, 0, 0, 200)
Animations_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Animations_Section_Button.Font = Enum.Font.Oswald
Animations_Section_Button.Text = "Animations"
Animations_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Animations_Section_Button.TextScaled = true
Animations_Section_Button.TextSize = 14.000
Animations_Section_Button.TextWrapped = true

Misc_Section_Button.Name = "Misc_Section_Button"
Misc_Section_Button.Parent = SectionList
Misc_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Misc_Section_Button.BackgroundTransparency = 0.500
Misc_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Misc_Section_Button.BorderSizePixel = 0
Misc_Section_Button.Position = UDim2.new(0, 0, 0, 235)
Misc_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Misc_Section_Button.Font = Enum.Font.Oswald
Misc_Section_Button.Text = "Misc"
Misc_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Misc_Section_Button.TextScaled = true
Misc_Section_Button.TextSize = 14.000
Misc_Section_Button.TextWrapped = true

Credits_Section_Button.Name = "Credits_Section_Button"
Credits_Section_Button.Parent = SectionList
Credits_Section_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Credits_Section_Button.BackgroundTransparency = 0.500
Credits_Section_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Credits_Section_Button.BorderSizePixel = 0
Credits_Section_Button.Position = UDim2.new(0, 0, 0, 270)
Credits_Section_Button.Size = UDim2.new(0, 105, 0, 30)
Credits_Section_Button.Font = Enum.Font.Oswald
Credits_Section_Button.Text = "Credits"
Credits_Section_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Credits_Section_Button.TextScaled = true
Credits_Section_Button.TextSize = 14.000
Credits_Section_Button.TextWrapped = true

Aim_Section.Name = "Aim_Section"
Aim_Section.Parent = Background
Aim_Section.Active = true
Aim_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Aim_Section.BackgroundTransparency = 1.000
Aim_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Aim_Section.BorderSizePixel = 0
Aim_Section.Position = UDim2.new(0, 105, 0, 30)
Aim_Section.Size = UDim2.new(0, 395, 0, 320)
Aim_Section.Visible = false
Aim_Section.CanvasSize = UDim2.new(0, 0, 0, 0)
Aim_Section.ScrollingEnabled = false
Aim_Section.ScrollBarThickness = 0

ESP_Section.Name = "ESP_Section"
ESP_Section.Parent = Background
ESP_Section.Active = true
ESP_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ESP_Section.BackgroundTransparency = 1.000
ESP_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
ESP_Section.BorderSizePixel = 0
ESP_Section.Position = UDim2.new(0, 105, 0, 30)
ESP_Section.Size = UDim2.new(0, 395, 0, 320)
ESP_Section.Visible = false
ESP_Section.CanvasSize = UDim2.new(0, 0, 0, 0)
ESP_Section.ScrollingEnabled = false
ESP_Section.ScrollBarThickness = 0

local function SetupAimButton(Button, Name, Text, Position)
	Button.Name = Name
	Button.Parent = Aim_Section
	Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
	Button.BackgroundTransparency = 0.500
	Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Button.BorderSizePixel = 0
	Button.Position = Position
	Button.Size = UDim2.new(0, 150, 0, 30)
	Button.Font = Enum.Font.Oswald
	Button.Text = Text
	Button.TextColor3 = Color3.fromRGB(0, 0, 0)
	Button.TextScaled = true
	Button.TextSize = 14.000
	Button.TextWrapped = true
end

local function SetupAimInput(Input, Name, Placeholder, Position)
	Input.Name = Name
	Input.Parent = Aim_Section
	Input.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	Input.BackgroundTransparency = 0.300
	Input.BorderColor3 = Color3.fromRGB(160, 160, 160)
	Input.Position = Position
	Input.Size = UDim2.new(0, 150, 0, 30)
	Input.Font = Enum.Font.Gotham
	Input.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
	Input.PlaceholderText = Placeholder
	Input.Text = ""
	Input.TextColor3 = Color3.fromRGB(20, 20, 20)
	Input.TextSize = 14.000
	Input.TextWrapped = true
end

SetupAimButton(AimAssist_Button, "AimAssist_Button", "Aim Assist", UDim2.new(0, 25, 0, 25))
SetupAimButton(AimWallCheck_Button, "AimWallCheck_Button", "Wall Check", UDim2.new(0, 210, 0, 25))
SetupAimButton(AimStickyAim_Button, "AimStickyAim_Button", "Sticky Aim", UDim2.new(0, 25, 0, 65))
SetupAimButton(AimTeamCheck_Button, "AimTeamCheck_Button", "Team Check", UDim2.new(0, 210, 0, 65))
SetupAimButton(AimHealthCheck_Button, "AimHealthCheck_Button", "Health Check", UDim2.new(0, 25, 0, 105))
SetupAimButton(AimRainbowFov_Button, "AimRainbowFov_Button", "Rainbow Fov", UDim2.new(0, 210, 0, 105))
SetupAimButton(AimFov_Button, "AimFov_Button", "Aimbot Fov", UDim2.new(0, 25, 0, 145))
SetupAimInput(AimFov_Input, "AimFov_Input", "100", UDim2.new(0, 210, 0, 145))
SetupAimButton(AimPrediction_Button, "AimPrediction_Button", "Prediction", UDim2.new(0, 25, 0, 185))
SetupAimInput(AimPrediction_Input, "AimPrediction_Input", "0.065", UDim2.new(0, 210, 0, 185))
SetupAimButton(AimSmoothing_Button, "AimSmoothing_Button", "Smoothing", UDim2.new(0, 25, 0, 225))
SetupAimInput(AimSmoothing_Input, "AimSmoothing_Input", "5", UDim2.new(0, 210, 0, 225))
SetupAimButton(AimMinHealth_Button, "AimMinHealth_Button", "Min Health", UDim2.new(0, 25, 0, 265))
SetupAimInput(AimMinHealth_Input, "AimMinHealth_Input", "0", UDim2.new(0, 210, 0, 265))

local function SetupESPButton(Button, Name, Text, Position)
	Button.Name = Name
	Button.Parent = ESP_Section
	Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
	Button.BackgroundTransparency = 0.500
	Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Button.BorderSizePixel = 0
	Button.Position = Position
	Button.Size = UDim2.new(0, 150, 0, 30)
	Button.Font = Enum.Font.Oswald
	Button.Text = Text
	Button.TextColor3 = Color3.fromRGB(0, 0, 0)
	Button.TextScaled = true
	Button.TextSize = 14.000
	Button.TextWrapped = true
end

local function SetupESPInput(Input, Name, Placeholder, Position)
	Input.Name = Name
	Input.Parent = ESP_Section
	Input.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	Input.BackgroundTransparency = 0.300
	Input.BorderColor3 = Color3.fromRGB(160, 160, 160)
	Input.Position = Position
	Input.Size = UDim2.new(0, 150, 0, 30)
	Input.Font = Enum.Font.Gotham
	Input.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
	Input.PlaceholderText = Placeholder
	Input.Text = ""
	Input.TextColor3 = Color3.fromRGB(20, 20, 20)
	Input.TextSize = 14.000
	Input.TextWrapped = true
end

SetupESPButton(ESPTeamCheck_Button, "ESPTeamCheck_Button", "Team Check", UDim2.new(0, 25, 0, 25))
SetupESPButton(ESPAliveCheck_Button, "ESPAliveCheck_Button", "Alive Check", UDim2.new(0, 210, 0, 25))
SetupESPButton(ESPName_Button, "ESPName_Button", "Name", UDim2.new(0, 25, 0, 65))
SetupESPButton(ESPDistance_Button, "ESPDistance_Button", "Distance", UDim2.new(0, 210, 0, 65))
SetupESPButton(ESPWeapon_Button, "ESPWeapon_Button", "Weapon", UDim2.new(0, 25, 0, 105))
SetupESPButton(ESPHealth_Button, "ESPHealth_Button", "Health", UDim2.new(0, 210, 0, 105))
SetupESPButton(ESPBox2D_Button, "ESPBox2D_Button", "2D Box", UDim2.new(0, 25, 0, 145))
SetupESPButton(ESPBoxSize_Button, "ESPBoxSize_Button", "Box Size", UDim2.new(0, 210, 0, 145))
SetupESPInput(ESPBoxSize_Input, "ESPBoxSize_Input", "1-6", UDim2.new(0, 210, 0, 180))
SetupESPButton(ESPTracer_Button, "ESPTracer_Button", "Tracer", UDim2.new(0, 25, 0, 220))
SetupESPButton(ESPTracerSize_Button, "ESPTracerSize_Button", "Tracer Size", UDim2.new(0, 210, 0, 220))
SetupESPInput(ESPTracerSize_Input, "ESPTracerSize_Input", "1-6", UDim2.new(0, 210, 0, 255))
SetupESPButton(ESPChams_Button, "ESPChams_Button", "Chams", UDim2.new(0, 25, 0, 260))

Home_Section.Name = "Home_Section"
Home_Section.Parent = Background
Home_Section.Active = true
Home_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Home_Section.BackgroundTransparency = 1.000
Home_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Home_Section.BorderSizePixel = 0
Home_Section.Position = UDim2.new(0, 105, 0, 30)
Home_Section.Size = UDim2.new(0, 395, 0, 320)
Home_Section.CanvasSize = UDim2.new(0, 0, 0, 0)
Home_Section.ScrollBarThickness = 5

Profile_Image.Name = "Profile_Image"
Profile_Image.Parent = Home_Section
Profile_Image.BackgroundColor3 = Color3.fromRGB(30,30,30)
Profile_Image.BorderColor3 = Color3.fromRGB(0, 0, 0)
Profile_Image.BorderSizePixel = 0
Profile_Image.Position = UDim2.new(0, 25, 0, 25)
Profile_Image.Size = UDim2.new(0, 100, 0, 100)
Profile_Image.Image = Players:GetUserThumbnailAsync(plr.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size420x420)

Welcome_Label.Name = "Welcome_Label"
Welcome_Label.Parent = Home_Section
Welcome_Label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Welcome_Label.BackgroundTransparency = 1.000
Welcome_Label.BorderColor3 = Color3.fromRGB(0, 0, 0)
Welcome_Label.BorderSizePixel = 0
Welcome_Label.Position = UDim2.new(0, 150, 0, 25)
Welcome_Label.Size = UDim2.new(0, 200, 0, 100)
Welcome_Label.Font = Enum.Font.SourceSans
Welcome_Label.Text = ("Hello! @"..plr.Name.."\nPhess [B] Open/Close Ui")
Welcome_Label.TextColor3 = Color3.fromRGB(160, 160, 160)
Welcome_Label.TextSize = 24.000
Welcome_Label.TextWrapped = true
Welcome_Label.TextXAlignment = Enum.TextXAlignment.Left
Welcome_Label.TextYAlignment = Enum.TextYAlignment.Top

Announce_Label.Name = "Announce_Label"
Announce_Label.Parent = Home_Section
Announce_Label.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Announce_Label.BorderColor3 = Color3.fromRGB(0, 0, 0)
Announce_Label.BorderSizePixel = 0
Announce_Label.Position = UDim2.new(0, 25, 0, 150)
Announce_Label.Size = UDim2.new(0, 350, 0, 150)
Announce_Label.Font = Enum.Font.SourceSans
Announce_Label.Text = "Toilet broken was created on the basis of [Systembroken] and improved to a better state with the help of Berkut.XYZ"
Announce_Label.TextColor3 = Color3.fromRGB(160, 160, 160)
Announce_Label.TextSize = 24.000
Announce_Label.TextWrapped = true
Announce_Label.TextXAlignment = Enum.TextXAlignment.Left
Announce_Label.TextYAlignment = Enum.TextYAlignment.Top

Character_Section.Name = "Character_Section"
Character_Section.Parent = Background
Character_Section.Active = true
Character_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Character_Section.BackgroundTransparency = 1.000
Character_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Character_Section.BorderSizePixel = 0
Character_Section.Position = UDim2.new(0, 105, 0, 30)
Character_Section.Size = UDim2.new(0, 395, 0, 320)
Character_Section.Visible = false
Character_Section.CanvasSize = UDim2.new(0, 0, 1, 0)
Character_Section.ScrollBarThickness = 5

WalkSpeed_Button.Name = "WalkSpeed_Button"
WalkSpeed_Button.Parent = Character_Section
WalkSpeed_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
WalkSpeed_Button.BackgroundTransparency = 0.500
WalkSpeed_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
WalkSpeed_Button.BorderSizePixel = 0
WalkSpeed_Button.Position = UDim2.new(0, 25, 0, 25)
WalkSpeed_Button.Size = UDim2.new(0, 150, 0, 30)
WalkSpeed_Button.Font = Enum.Font.Oswald
WalkSpeed_Button.Text = "Walk Speed"
WalkSpeed_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
WalkSpeed_Button.TextScaled = true
WalkSpeed_Button.TextSize = 14.000
WalkSpeed_Button.TextWrapped = true

WalkSpeed_Input.Name = "WalkSpeed_Input"
WalkSpeed_Input.Parent = Character_Section
WalkSpeed_Input.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
WalkSpeed_Input.BackgroundTransparency = 0.300
WalkSpeed_Input.BorderColor3 = Color3.fromRGB(160, 160, 160)
WalkSpeed_Input.Position = UDim2.new(0, 210, 0, 25)
WalkSpeed_Input.Size = UDim2.new(0, 175, 0, 30)
WalkSpeed_Input.Font = Enum.Font.Gotham
WalkSpeed_Input.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
WalkSpeed_Input.PlaceholderText = "Number [1-99999]"
WalkSpeed_Input.Text = ""
WalkSpeed_Input.TextColor3 = Color3.fromRGB(20, 20, 20)
WalkSpeed_Input.TextSize = 14.000
WalkSpeed_Input.TextWrapped = true

ClearCheckpoint_Button.Name = "ClearCheckpoint_Button"
ClearCheckpoint_Button.Parent = Character_Section
ClearCheckpoint_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ClearCheckpoint_Button.BackgroundTransparency = 0.500
ClearCheckpoint_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ClearCheckpoint_Button.BorderSizePixel = 0
ClearCheckpoint_Button.Position = UDim2.new(0, 210, 0, 225)
ClearCheckpoint_Button.Size = UDim2.new(0, 150, 0, 30)
ClearCheckpoint_Button.Font = Enum.Font.Oswald
ClearCheckpoint_Button.Text = "Clear checkpoint"
ClearCheckpoint_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ClearCheckpoint_Button.TextScaled = true
ClearCheckpoint_Button.TextSize = 14.000
ClearCheckpoint_Button.TextWrapped = true

JumpPower_Input.Name = "JumpPower_Input"
JumpPower_Input.Parent = Character_Section
JumpPower_Input.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
JumpPower_Input.BackgroundTransparency = 0.300
JumpPower_Input.BorderColor3 = Color3.fromRGB(160, 160, 160)
JumpPower_Input.Position = UDim2.new(0, 210, 0, 75)
JumpPower_Input.Size = UDim2.new(0, 175, 0, 30)
JumpPower_Input.Font = Enum.Font.Gotham
JumpPower_Input.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
JumpPower_Input.PlaceholderText = "Number [1-99999]"
JumpPower_Input.Text = ""
JumpPower_Input.TextColor3 = Color3.fromRGB(20, 20, 20)
JumpPower_Input.TextSize = 14.000
JumpPower_Input.TextWrapped = true

JumpPower_Button.Name = "JumpPower_Button"
JumpPower_Button.Parent = Character_Section
JumpPower_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
JumpPower_Button.BackgroundTransparency = 0.500
JumpPower_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
JumpPower_Button.BorderSizePixel = 0
JumpPower_Button.Position = UDim2.new(0, 25, 0, 75)
JumpPower_Button.Size = UDim2.new(0, 150, 0, 30)
JumpPower_Button.Font = Enum.Font.Oswald
JumpPower_Button.Text = "Jump power"
JumpPower_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
JumpPower_Button.TextScaled = true
JumpPower_Button.TextSize = 14.000
JumpPower_Button.TextWrapped = true

SaveCheckpoint_Button.Name = "SaveCheckpoint_Button"
SaveCheckpoint_Button.Parent = Character_Section
SaveCheckpoint_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
SaveCheckpoint_Button.BackgroundTransparency = 0.500
SaveCheckpoint_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
SaveCheckpoint_Button.BorderSizePixel = 0
SaveCheckpoint_Button.Position = UDim2.new(0, 210, 0, 175)
SaveCheckpoint_Button.Size = UDim2.new(0, 150, 0, 30)
SaveCheckpoint_Button.Font = Enum.Font.Oswald
SaveCheckpoint_Button.Text = "Save checkpoint"
SaveCheckpoint_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
SaveCheckpoint_Button.TextScaled = true
SaveCheckpoint_Button.TextSize = 14.000
SaveCheckpoint_Button.TextWrapped = true

Respawn_Button.Name = "Respawn_Button"
Respawn_Button.Parent = Character_Section
Respawn_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Respawn_Button.BackgroundTransparency = 0.500
Respawn_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Respawn_Button.BorderSizePixel = 0
Respawn_Button.Position = UDim2.new(0, 25, 0, 225)
Respawn_Button.Size = UDim2.new(0, 150, 0, 30)
Respawn_Button.Font = Enum.Font.Oswald
Respawn_Button.Text = "Respawn"
Respawn_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Respawn_Button.TextScaled = true
Respawn_Button.TextSize = 14.000
Respawn_Button.TextWrapped = true

FlySpeed_Button.Name = "FlySpeed_Button"
FlySpeed_Button.Parent = Character_Section
FlySpeed_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
FlySpeed_Button.BackgroundTransparency = 0.500
FlySpeed_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
FlySpeed_Button.BorderSizePixel = 0
FlySpeed_Button.Position = UDim2.new(0, 25, 0, 125)
FlySpeed_Button.Size = UDim2.new(0, 150, 0, 30)
FlySpeed_Button.Font = Enum.Font.Oswald
FlySpeed_Button.Text = "Fly speed"
FlySpeed_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
FlySpeed_Button.TextScaled = true
FlySpeed_Button.TextSize = 14.000
FlySpeed_Button.TextWrapped = true

FlySpeed_Input.Name = "FlySpeed_Input"
FlySpeed_Input.Parent = Character_Section
FlySpeed_Input.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
FlySpeed_Input.BackgroundTransparency = 0.300
FlySpeed_Input.BorderColor3 = Color3.fromRGB(160, 160, 160)
FlySpeed_Input.Position = UDim2.new(0, 210, 0, 125)
FlySpeed_Input.Size = UDim2.new(0, 175, 0, 30)
FlySpeed_Input.Font = Enum.Font.Gotham
FlySpeed_Input.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
FlySpeed_Input.PlaceholderText = "Number [1-99999]"
FlySpeed_Input.Text = ""
FlySpeed_Input.TextColor3 = Color3.fromRGB(20, 20, 20)
FlySpeed_Input.TextSize = 14.000
FlySpeed_Input.TextWrapped = true

Fly_Button.Name = "Fly_Button"
Fly_Button.Parent = Character_Section
Fly_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Fly_Button.BackgroundTransparency = 0.500
Fly_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Fly_Button.BorderSizePixel = 0
Fly_Button.Position = UDim2.new(0, 25, 0, 175)
Fly_Button.Size = UDim2.new(0, 150, 0, 30)
Fly_Button.Font = Enum.Font.Oswald
Fly_Button.Text = "Fly"
Fly_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Fly_Button.TextScaled = true
Fly_Button.TextSize = 14.000
Fly_Button.TextWrapped = true

Noclip_Button.Name = "Noclip_Button"
Noclip_Button.Parent = Character_Section
Noclip_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Noclip_Button.BackgroundTransparency = 0.500
Noclip_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Noclip_Button.BorderSizePixel = 0
Noclip_Button.Position = UDim2.new(0, 25, 0, 275)
Noclip_Button.Size = UDim2.new(0, 150, 0, 30)
Noclip_Button.Font = Enum.Font.Oswald
Noclip_Button.Text = "Noclip"
Noclip_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Noclip_Button.TextScaled = true
Noclip_Button.TextSize = 14.000
Noclip_Button.TextWrapped = true

CtrlClickTP_Button.Name = "CtrlClickTP_Button"
CtrlClickTP_Button.Parent = Character_Section
CtrlClickTP_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
CtrlClickTP_Button.BackgroundTransparency = 0.500
CtrlClickTP_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
CtrlClickTP_Button.BorderSizePixel = 0
CtrlClickTP_Button.Position = UDim2.new(0, 210, 0, 275)
CtrlClickTP_Button.Size = UDim2.new(0, 150, 0, 30)
CtrlClickTP_Button.Font = Enum.Font.Oswald
CtrlClickTP_Button.Text = "Ctrl Click TP"
CtrlClickTP_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
CtrlClickTP_Button.TextScaled = true
CtrlClickTP_Button.TextSize = 14.000
CtrlClickTP_Button.TextWrapped = true

Target_Section.Name = "Target_Section"
Target_Section.Parent = Background
Target_Section.Active = true
Target_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Target_Section.BackgroundTransparency = 1.000
Target_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Target_Section.BorderSizePixel = 0
Target_Section.Position = UDim2.new(0, 105, 0, 30)
Target_Section.Size = UDim2.new(0, 395, 0, 320)
Target_Section.Visible = false
Target_Section.CanvasSize = UDim2.new(0, 0, 1.25, 0)
Target_Section.ScrollBarThickness = 5

TargetImage.Name = "TargetImage"
TargetImage.Parent = Target_Section
TargetImage.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TargetImage.BorderColor3 = Color3.fromRGB(160, 160, 160)
TargetImage.Position = UDim2.new(0, 25, 0, 25)
TargetImage.Size = UDim2.new(0, 100, 0, 100)
TargetImage.Image = "rbxassetid://10818605405"

TargetName_Input.Name = "TargetName_Input"
TargetName_Input.Parent = Target_Section
TargetName_Input.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
TargetName_Input.BackgroundTransparency = 0.300
TargetName_Input.BorderColor3 = Color3.fromRGB(160, 160, 160)
TargetName_Input.Position = UDim2.new(0, 150, 0, 30)
TargetName_Input.Size = UDim2.new(0, 175, 0, 30)
TargetName_Input.Font = Enum.Font.Gotham
TargetName_Input.PlaceholderColor3 = Color3.fromRGB(0, 0, 0)
TargetName_Input.PlaceholderText = "@target..."
TargetName_Input.Text = ""
TargetName_Input.TextColor3 = Color3.fromRGB(20, 20, 20)
TargetName_Input.TextSize = 14.000
TargetName_Input.TextWrapped = true

ClickTargetTool_Button.Name = "ClickTargetTool_Button"
ClickTargetTool_Button.Parent = TargetName_Input
ClickTargetTool_Button.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ClickTargetTool_Button.BackgroundTransparency = 1.000
ClickTargetTool_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ClickTargetTool_Button.BorderSizePixel = 0
ClickTargetTool_Button.Position = UDim2.new(0, 180, 0, 0)
ClickTargetTool_Button.Size = UDim2.new(0, 30, 0, 30)
ClickTargetTool_Button.Image = "rbxthumb://type=Asset&id=130553003159433&w=150&h=150"

UserIDTargetLabel.Name = "UserIDTargetLabel"
UserIDTargetLabel.Parent = Target_Section
UserIDTargetLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
UserIDTargetLabel.BackgroundTransparency = 1.000
UserIDTargetLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
UserIDTargetLabel.BorderSizePixel = 0
UserIDTargetLabel.Position = UDim2.new(0, 150, 0, 70)
UserIDTargetLabel.Size = UDim2.new(0, 300, 0, 75)
UserIDTargetLabel.Font = Enum.Font.Oswald
UserIDTargetLabel.Text = "UserID: \nDisplay: \nJoined: "
UserIDTargetLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
UserIDTargetLabel.TextSize = 18.000
UserIDTargetLabel.TextWrapped = true
UserIDTargetLabel.TextXAlignment = Enum.TextXAlignment.Left
UserIDTargetLabel.TextYAlignment = Enum.TextYAlignment.Top

ViewTarget_Button.Name = "ViewTarget_Button"
ViewTarget_Button.Parent = Target_Section
ViewTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ViewTarget_Button.BackgroundTransparency = 0.500
ViewTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ViewTarget_Button.BorderSizePixel = 0
ViewTarget_Button.Position = UDim2.new(0, 210, 0, 150)
ViewTarget_Button.Size = UDim2.new(0, 150, 0, 30)
ViewTarget_Button.Font = Enum.Font.Oswald
ViewTarget_Button.Text = "View"
ViewTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ViewTarget_Button.TextScaled = true
ViewTarget_Button.TextSize = 14.000
ViewTarget_Button.TextWrapped = true

FlingTarget_Button.Name = "FlingTarget_Button"
FlingTarget_Button.Parent = Target_Section
FlingTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
FlingTarget_Button.BackgroundTransparency = 0.500
FlingTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
FlingTarget_Button.BorderSizePixel = 0
FlingTarget_Button.Position = UDim2.new(0, 25, 0, 150)
FlingTarget_Button.Size = UDim2.new(0, 150, 0, 30)
FlingTarget_Button.Font = Enum.Font.Oswald
FlingTarget_Button.Text = "Fling"
FlingTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
FlingTarget_Button.TextScaled = true
FlingTarget_Button.TextSize = 14.000
FlingTarget_Button.TextWrapped = true

BenxTarget_Button.Name = "BenxTarget_Button"
BenxTarget_Button.Parent = Target_Section
BenxTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
BenxTarget_Button.BackgroundTransparency = 0.500
BenxTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
BenxTarget_Button.BorderSizePixel = 0
BenxTarget_Button.Position = UDim2.new(0, 210, 0, 200)
BenxTarget_Button.Size = UDim2.new(0, 150, 0, 30)
BenxTarget_Button.Font = Enum.Font.Oswald
BenxTarget_Button.Text = "Bang"
BenxTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
BenxTarget_Button.TextScaled = true
BenxTarget_Button.TextSize = 14.000
BenxTarget_Button.TextWrapped = true

TeleportTarget_Button.Name = "TeleportTarget_Button"
TeleportTarget_Button.Parent = Target_Section
TeleportTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
TeleportTarget_Button.BackgroundTransparency = 0.500
TeleportTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
TeleportTarget_Button.BorderSizePixel = 0
TeleportTarget_Button.Position = UDim2.new(0, 210, 0, 350)
TeleportTarget_Button.Size = UDim2.new(0, 150, 0, 30)
TeleportTarget_Button.Font = Enum.Font.Oswald
TeleportTarget_Button.Text = "Teleport"
TeleportTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
TeleportTarget_Button.TextScaled = true
TeleportTarget_Button.TextSize = 14.000
TeleportTarget_Button.TextWrapped = true

HeadsitTarget_Button.Name = "HeadsitTarget_Button"
HeadsitTarget_Button.Parent = Target_Section
HeadsitTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
HeadsitTarget_Button.BackgroundTransparency = 0.500
HeadsitTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
HeadsitTarget_Button.BorderSizePixel = 0
HeadsitTarget_Button.Position = UDim2.new(0, 210, 0, 250)
HeadsitTarget_Button.Size = UDim2.new(0, 150, 0, 30)
HeadsitTarget_Button.Font = Enum.Font.Oswald
HeadsitTarget_Button.Text = "Headsit"
HeadsitTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
HeadsitTarget_Button.TextScaled = true
HeadsitTarget_Button.TextSize = 14.000
HeadsitTarget_Button.TextWrapped = true

StandTarget_Button.Name = "StandTarget_Button"
StandTarget_Button.Parent = Target_Section
StandTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
StandTarget_Button.BackgroundTransparency = 0.500
StandTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
StandTarget_Button.BorderSizePixel = 0
StandTarget_Button.Position = UDim2.new(0, 25, 0, 250)
StandTarget_Button.Size = UDim2.new(0, 150, 0, 30)
StandTarget_Button.Font = Enum.Font.Oswald
StandTarget_Button.Text = "Stand"
StandTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
StandTarget_Button.TextScaled = true
StandTarget_Button.TextSize = 14.000
StandTarget_Button.TextWrapped = true

BackpackTarget_Button.Name = "BackpackTarget_Button"
BackpackTarget_Button.Parent = Target_Section
BackpackTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
BackpackTarget_Button.BackgroundTransparency = 0.500
BackpackTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
BackpackTarget_Button.BorderSizePixel = 0
BackpackTarget_Button.Position = UDim2.new(0, 210, 0, 300)
BackpackTarget_Button.Size = UDim2.new(0, 150, 0, 30)
BackpackTarget_Button.Font = Enum.Font.Oswald
BackpackTarget_Button.Text = "Backpack"
BackpackTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
BackpackTarget_Button.TextScaled = true
BackpackTarget_Button.TextSize = 14.000
BackpackTarget_Button.TextWrapped = true

DragTarget_Button.Name = "DragTarget_Button"
DragTarget_Button.Parent = Target_Section
DragTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
DragTarget_Button.BackgroundTransparency = 0.500
DragTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
DragTarget_Button.BorderSizePixel = 0
DragTarget_Button.Position = UDim2.new(0, 25, 0, 300)
DragTarget_Button.Size = UDim2.new(0, 150, 0, 30)
DragTarget_Button.Font = Enum.Font.Oswald
DragTarget_Button.Text = "Drag"
DragTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
DragTarget_Button.TextScaled = true
DragTarget_Button.TextSize = 14.000
DragTarget_Button.TextWrapped = true

OrbitTarget_Button.Name = "OrbitTarget_Button"
OrbitTarget_Button.Parent = Target_Section
OrbitTarget_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
OrbitTarget_Button.BackgroundTransparency = 0.500
OrbitTarget_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
OrbitTarget_Button.BorderSizePixel = 0
OrbitTarget_Button.Position = UDim2.new(0, 25, 0, 200)
OrbitTarget_Button.Size = UDim2.new(0, 150, 0, 30)
OrbitTarget_Button.Font = Enum.Font.Oswald
OrbitTarget_Button.Text = "Orbit"
OrbitTarget_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
OrbitTarget_Button.TextScaled = true
OrbitTarget_Button.TextSize = 14.000
OrbitTarget_Button.TextWrapped = true

Animations_Section.Name = "Animations_Section"
Animations_Section.Parent = Background
Animations_Section.Active = true
Animations_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Animations_Section.BackgroundTransparency = 1.000
Animations_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Animations_Section.BorderSizePixel = 0
Animations_Section.Position = UDim2.new(0, 105, 0, 30)
Animations_Section.Size = UDim2.new(0, 395, 0, 320)
Animations_Section.Visible = false
Animations_Section.CanvasSize = UDim2.new(0, 0, 1.6, 0)
Animations_Section.ScrollBarThickness = 5

VampireAnim_Button.Name = "VampireAnim_Button"
VampireAnim_Button.Parent = Animations_Section
VampireAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
VampireAnim_Button.BackgroundTransparency = 0.500
VampireAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
VampireAnim_Button.BorderSizePixel = 0
VampireAnim_Button.Position = UDim2.new(0, 25, 0, 25)
VampireAnim_Button.Size = UDim2.new(0, 150, 0, 30)
VampireAnim_Button.Font = Enum.Font.Oswald
VampireAnim_Button.Text = "Vampire"
VampireAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
VampireAnim_Button.TextScaled = true
VampireAnim_Button.TextSize = 14.000
VampireAnim_Button.TextWrapped = true

HeroAnim_Button.Name = "HeroAnim_Button"
HeroAnim_Button.Parent = Animations_Section
HeroAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
HeroAnim_Button.BackgroundTransparency = 0.500
HeroAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
HeroAnim_Button.BorderSizePixel = 0
HeroAnim_Button.Position = UDim2.new(0, 210, 0, 25)
HeroAnim_Button.Size = UDim2.new(0, 150, 0, 30)
HeroAnim_Button.Font = Enum.Font.Oswald
HeroAnim_Button.Text = "Hero"
HeroAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
HeroAnim_Button.TextScaled = true
HeroAnim_Button.TextSize = 14.000
HeroAnim_Button.TextWrapped = true

ZombieClassicAnim_Button.Name = "ZombieClassicAnim_Button"
ZombieClassicAnim_Button.Parent = Animations_Section
ZombieClassicAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ZombieClassicAnim_Button.BackgroundTransparency = 0.500
ZombieClassicAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ZombieClassicAnim_Button.BorderSizePixel = 0
ZombieClassicAnim_Button.Position = UDim2.new(0, 25, 0, 75)
ZombieClassicAnim_Button.Size = UDim2.new(0, 150, 0, 30)
ZombieClassicAnim_Button.Font = Enum.Font.Oswald
ZombieClassicAnim_Button.Text = "Zombie Classic"
ZombieClassicAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ZombieClassicAnim_Button.TextScaled = true
ZombieClassicAnim_Button.TextSize = 14.000
ZombieClassicAnim_Button.TextWrapped = true

MageAnim_Button.Name = "MageAnim_Button"
MageAnim_Button.Parent = Animations_Section
MageAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
MageAnim_Button.BackgroundTransparency = 0.500
MageAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
MageAnim_Button.BorderSizePixel = 0
MageAnim_Button.Position = UDim2.new(0, 210, 0, 75)
MageAnim_Button.Size = UDim2.new(0, 150, 0, 30)
MageAnim_Button.Font = Enum.Font.Oswald
MageAnim_Button.Text = "Mage"
MageAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
MageAnim_Button.TextScaled = true
MageAnim_Button.TextSize = 14.000
MageAnim_Button.TextWrapped = true

GhostAnim_Button.Name = "GhostAnim_Button"
GhostAnim_Button.Parent = Animations_Section
GhostAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
GhostAnim_Button.BackgroundTransparency = 0.500
GhostAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
GhostAnim_Button.BorderSizePixel = 0
GhostAnim_Button.Position = UDim2.new(0, 25, 0, 125)
GhostAnim_Button.Size = UDim2.new(0, 150, 0, 30)
GhostAnim_Button.Font = Enum.Font.Oswald
GhostAnim_Button.Text = "Ghost"
GhostAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
GhostAnim_Button.TextScaled = true
GhostAnim_Button.TextSize = 14.000
GhostAnim_Button.TextWrapped = true

ElderAnim_Button.Name = "ElderAnim_Button"
ElderAnim_Button.Parent = Animations_Section
ElderAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ElderAnim_Button.BackgroundTransparency = 0.500
ElderAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ElderAnim_Button.BorderSizePixel = 0
ElderAnim_Button.Position = UDim2.new(0, 210, 0, 125)
ElderAnim_Button.Size = UDim2.new(0, 150, 0, 30)
ElderAnim_Button.Font = Enum.Font.Oswald
ElderAnim_Button.Text = "Elder"
ElderAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ElderAnim_Button.TextScaled = true
ElderAnim_Button.TextSize = 14.000
ElderAnim_Button.TextWrapped = true

LevitationAnim_Button.Name = "LevitationAnim_Button"
LevitationAnim_Button.Parent = Animations_Section
LevitationAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
LevitationAnim_Button.BackgroundTransparency = 0.500
LevitationAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
LevitationAnim_Button.BorderSizePixel = 0
LevitationAnim_Button.Position = UDim2.new(0, 25, 0, 175)
LevitationAnim_Button.Size = UDim2.new(0, 150, 0, 30)
LevitationAnim_Button.Font = Enum.Font.Oswald
LevitationAnim_Button.Text = "Levitation"
LevitationAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
LevitationAnim_Button.TextScaled = true
LevitationAnim_Button.TextSize = 14.000
LevitationAnim_Button.TextWrapped = true

AstronautAnim_Button.Name = "AstronautAnim_Button"
AstronautAnim_Button.Parent = Animations_Section
AstronautAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
AstronautAnim_Button.BackgroundTransparency = 0.500
AstronautAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
AstronautAnim_Button.BorderSizePixel = 0
AstronautAnim_Button.Position = UDim2.new(0, 210, 0, 175)
AstronautAnim_Button.Size = UDim2.new(0, 150, 0, 30)
AstronautAnim_Button.Font = Enum.Font.Oswald
AstronautAnim_Button.Text = "Astronaut"
AstronautAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
AstronautAnim_Button.TextScaled = true
AstronautAnim_Button.TextSize = 14.000
AstronautAnim_Button.TextWrapped = true

NinjaAnim_Button.Name = "NinjaAnim_Button"
NinjaAnim_Button.Parent = Animations_Section
NinjaAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
NinjaAnim_Button.BackgroundTransparency = 0.500
NinjaAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
NinjaAnim_Button.BorderSizePixel = 0
NinjaAnim_Button.Position = UDim2.new(0, 25, 0, 225)
NinjaAnim_Button.Size = UDim2.new(0, 150, 0, 30)
NinjaAnim_Button.Font = Enum.Font.Oswald
NinjaAnim_Button.Text = "Ninja"
NinjaAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
NinjaAnim_Button.TextScaled = true
NinjaAnim_Button.TextSize = 14.000
NinjaAnim_Button.TextWrapped = true

WerewolfAnim_Button.Name = "WerewolfAnim_Button"
WerewolfAnim_Button.Parent = Animations_Section
WerewolfAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
WerewolfAnim_Button.BackgroundTransparency = 0.500
WerewolfAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
WerewolfAnim_Button.BorderSizePixel = 0
WerewolfAnim_Button.Position = UDim2.new(0, 210, 0, 225)
WerewolfAnim_Button.Size = UDim2.new(0, 150, 0, 30)
WerewolfAnim_Button.Font = Enum.Font.Oswald
WerewolfAnim_Button.Text = "Werewolf"
WerewolfAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
WerewolfAnim_Button.TextScaled = true
WerewolfAnim_Button.TextSize = 14.000
WerewolfAnim_Button.TextWrapped = true

CartoonAnim_Button.Name = "CartoonAnim_Button"
CartoonAnim_Button.Parent = Animations_Section
CartoonAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
CartoonAnim_Button.BackgroundTransparency = 0.500
CartoonAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
CartoonAnim_Button.BorderSizePixel = 0
CartoonAnim_Button.Position = UDim2.new(0, 25, 0, 275)
CartoonAnim_Button.Size = UDim2.new(0, 150, 0, 30)
CartoonAnim_Button.Font = Enum.Font.Oswald
CartoonAnim_Button.Text = "Cartoon"
CartoonAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
CartoonAnim_Button.TextScaled = true
CartoonAnim_Button.TextSize = 14.000
CartoonAnim_Button.TextWrapped = true

PirateAnim_Button.Name = "PirateAnim_Button"
PirateAnim_Button.Parent = Animations_Section
PirateAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
PirateAnim_Button.BackgroundTransparency = 0.500
PirateAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
PirateAnim_Button.BorderSizePixel = 0
PirateAnim_Button.Position = UDim2.new(0, 210, 0, 275)
PirateAnim_Button.Size = UDim2.new(0, 150, 0, 30)
PirateAnim_Button.Font = Enum.Font.Oswald
PirateAnim_Button.Text = "Pirate"
PirateAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
PirateAnim_Button.TextScaled = true
PirateAnim_Button.TextSize = 14.000
PirateAnim_Button.TextWrapped = true

SneakyAnim_Button.Name = "SneakyAnim_Button"
SneakyAnim_Button.Parent = Animations_Section
SneakyAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
SneakyAnim_Button.BackgroundTransparency = 0.500
SneakyAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
SneakyAnim_Button.BorderSizePixel = 0
SneakyAnim_Button.Position = UDim2.new(0, 25, 0, 325)
SneakyAnim_Button.Size = UDim2.new(0, 150, 0, 30)
SneakyAnim_Button.Font = Enum.Font.Oswald
SneakyAnim_Button.Text = "Sneaky"
SneakyAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
SneakyAnim_Button.TextScaled = true
SneakyAnim_Button.TextSize = 14.000
SneakyAnim_Button.TextWrapped = true

ToyAnim_Button.Name = "ToyAnim_Button"
ToyAnim_Button.Parent = Animations_Section
ToyAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ToyAnim_Button.BackgroundTransparency = 0.500
ToyAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ToyAnim_Button.BorderSizePixel = 0
ToyAnim_Button.Position = UDim2.new(0, 210, 0, 325)
ToyAnim_Button.Size = UDim2.new(0, 150, 0, 30)
ToyAnim_Button.Font = Enum.Font.Oswald
ToyAnim_Button.Text = "Toy"
ToyAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ToyAnim_Button.TextScaled = true
ToyAnim_Button.TextSize = 14.000
ToyAnim_Button.TextWrapped = true

KnightAnim_Button.Name = "KnightAnim_Button"
KnightAnim_Button.Parent = Animations_Section
KnightAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
KnightAnim_Button.BackgroundTransparency = 0.500
KnightAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
KnightAnim_Button.BorderSizePixel = 0
KnightAnim_Button.Position = UDim2.new(0, 25, 0, 375)
KnightAnim_Button.Size = UDim2.new(0, 150, 0, 30)
KnightAnim_Button.Font = Enum.Font.Oswald
KnightAnim_Button.Text = "Knight"
KnightAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
KnightAnim_Button.TextScaled = true
KnightAnim_Button.TextSize = 14.000
KnightAnim_Button.TextWrapped = true

ConfidentAnim_Button.Name = "ConfidentAnim_Button"
ConfidentAnim_Button.Parent = Animations_Section
ConfidentAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ConfidentAnim_Button.BackgroundTransparency = 0.500
ConfidentAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ConfidentAnim_Button.BorderSizePixel = 0
ConfidentAnim_Button.Position = UDim2.new(0, 210, 0, 375)
ConfidentAnim_Button.Size = UDim2.new(0, 150, 0, 30)
ConfidentAnim_Button.Font = Enum.Font.Oswald
ConfidentAnim_Button.Text = "Confident"
ConfidentAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ConfidentAnim_Button.TextScaled = true
ConfidentAnim_Button.TextSize = 14.000
ConfidentAnim_Button.TextWrapped = true

PopstarAnim_Button.Name = "PopstarAnim_Button"
PopstarAnim_Button.Parent = Animations_Section
PopstarAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
PopstarAnim_Button.BackgroundTransparency = 0.500
PopstarAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
PopstarAnim_Button.BorderSizePixel = 0
PopstarAnim_Button.Position = UDim2.new(0, 25, 0, 425)
PopstarAnim_Button.Size = UDim2.new(0, 150, 0, 30)
PopstarAnim_Button.Font = Enum.Font.Oswald
PopstarAnim_Button.Text = "Popstar"
PopstarAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
PopstarAnim_Button.TextScaled = true
PopstarAnim_Button.TextSize = 14.000
PopstarAnim_Button.TextWrapped = true

PrincessAnim_Button.Name = "PrincessAnim_Button"
PrincessAnim_Button.Parent = Animations_Section
PrincessAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
PrincessAnim_Button.BackgroundTransparency = 0.500
PrincessAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
PrincessAnim_Button.BorderSizePixel = 0
PrincessAnim_Button.Position = UDim2.new(0, 210, 0, 425)
PrincessAnim_Button.Size = UDim2.new(0, 150, 0, 30)
PrincessAnim_Button.Font = Enum.Font.Oswald
PrincessAnim_Button.Text = "Princess"
PrincessAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
PrincessAnim_Button.TextScaled = true
PrincessAnim_Button.TextSize = 14.000
PrincessAnim_Button.TextWrapped = true

CowboyAnim_Button.Name = "CowboyAnim_Button"
CowboyAnim_Button.Parent = Animations_Section
CowboyAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
CowboyAnim_Button.BackgroundTransparency = 0.500
CowboyAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
CowboyAnim_Button.BorderSizePixel = 0
CowboyAnim_Button.Position = UDim2.new(0, 25, 0, 475)
CowboyAnim_Button.Size = UDim2.new(0, 150, 0, 30)
CowboyAnim_Button.Font = Enum.Font.Oswald
CowboyAnim_Button.Text = "Cowboy"
CowboyAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
CowboyAnim_Button.TextScaled = true
CowboyAnim_Button.TextSize = 14.000
CowboyAnim_Button.TextWrapped = true

PatrolAnim_Button.Name = "PatrolAnim_Button"
PatrolAnim_Button.Parent = Animations_Section
PatrolAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
PatrolAnim_Button.BackgroundTransparency = 0.500
PatrolAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
PatrolAnim_Button.BorderSizePixel = 0
PatrolAnim_Button.Position = UDim2.new(0, 210, 0, 475)
PatrolAnim_Button.Size = UDim2.new(0, 150, 0, 30)
PatrolAnim_Button.Font = Enum.Font.Oswald
PatrolAnim_Button.Text = "Patrol"
PatrolAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
PatrolAnim_Button.TextScaled = true
PatrolAnim_Button.TextSize = 14.000
PatrolAnim_Button.TextWrapped = true

ZombieFEAnim_Button.Name = "ZombieFEAnim_Button"
ZombieFEAnim_Button.Parent = Animations_Section
ZombieFEAnim_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
ZombieFEAnim_Button.BackgroundTransparency = 0.500
ZombieFEAnim_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
ZombieFEAnim_Button.BorderSizePixel = 0
ZombieFEAnim_Button.Position = UDim2.new(0, 25, 0, 525)
ZombieFEAnim_Button.Size = UDim2.new(0, 150, 0, 30)
ZombieFEAnim_Button.Font = Enum.Font.Oswald
ZombieFEAnim_Button.Text = "FE Zombie"
ZombieFEAnim_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
ZombieFEAnim_Button.TextScaled = true
ZombieFEAnim_Button.TextSize = 14.000
ZombieFEAnim_Button.TextWrapped = true

Misc_Section.Name = "Misc_Section"
Misc_Section.Parent = Background
Misc_Section.Active = true
Misc_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Misc_Section.BackgroundTransparency = 1.000
Misc_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Misc_Section.BorderSizePixel = 0
Misc_Section.Position = UDim2.new(0, 105, 0, 30)
Misc_Section.Size = UDim2.new(0, 395, 0, 320)
Misc_Section.Visible = false
Misc_Section.CanvasSize = UDim2.new(0, 0, 0, 0)
Misc_Section.ScrollingEnabled = false
Misc_Section.ScrollBarThickness = 0

AntiFling_Button.Name = "AntiFling_Button"
AntiFling_Button.Parent = Misc_Section
AntiFling_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
AntiFling_Button.BackgroundTransparency = 0.500
AntiFling_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
AntiFling_Button.BorderSizePixel = 0
AntiFling_Button.Position = UDim2.new(0, 25, 0, 25)
AntiFling_Button.Size = UDim2.new(0, 150, 0, 30)
AntiFling_Button.Font = Enum.Font.Oswald
AntiFling_Button.Text = "Anti fling"
AntiFling_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
AntiFling_Button.TextScaled = true
AntiFling_Button.TextSize = 14.000
AntiFling_Button.TextWrapped = true

AntiAFK_Button.Name = "AntiAFK_Button"
AntiAFK_Button.Parent = Misc_Section
AntiAFK_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
AntiAFK_Button.BackgroundTransparency = 0.500
AntiAFK_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
AntiAFK_Button.BorderSizePixel = 0
AntiAFK_Button.Position = UDim2.new(0, 25, 0, 75)
AntiAFK_Button.Size = UDim2.new(0, 150, 0, 30)
AntiAFK_Button.Font = Enum.Font.Oswald
AntiAFK_Button.Text = "Anti AFK"
AntiAFK_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
AntiAFK_Button.TextScaled = true
AntiAFK_Button.TextSize = 14.000
AntiAFK_Button.TextWrapped = true

Shaders_Button.Name = "Shaders_Button"
Shaders_Button.Parent = Misc_Section
Shaders_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Shaders_Button.BackgroundTransparency = 0.500
Shaders_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Shaders_Button.BorderSizePixel = 0
Shaders_Button.Position = UDim2.new(0, 210, 0, 25)
Shaders_Button.Size = UDim2.new(0, 150, 0, 30)
Shaders_Button.Font = Enum.Font.Oswald
Shaders_Button.Text = "Shaders"
Shaders_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Shaders_Button.TextScaled = true
Shaders_Button.TextSize = 14.000
Shaders_Button.TextWrapped = true

Day_Button.Name = "Day_Button"
Day_Button.Parent = Misc_Section
Day_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Day_Button.BackgroundTransparency = 0.500
Day_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Day_Button.BorderSizePixel = 0
Day_Button.Position = UDim2.new(0, 25, 0, 125)
Day_Button.Size = UDim2.new(0, 150, 0, 30)
Day_Button.Font = Enum.Font.Oswald
Day_Button.Text = "Day"
Day_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Day_Button.TextScaled = true
Day_Button.TextSize = 14.000
Day_Button.TextWrapped = true

Night_Button.Name = "Night_Button"
Night_Button.Parent = Misc_Section
Night_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Night_Button.BackgroundTransparency = 0.500
Night_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Night_Button.BorderSizePixel = 0
Night_Button.Position = UDim2.new(0, 210, 0, 125)
Night_Button.Size = UDim2.new(0, 150, 0, 30)
Night_Button.Font = Enum.Font.Oswald
Night_Button.Text = "Night"
Night_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Night_Button.TextScaled = true
Night_Button.TextSize = 14.000
Night_Button.TextWrapped = true

Explode_Button.Name = "Explode_Button"
Explode_Button.Parent = Misc_Section
Explode_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Explode_Button.BackgroundTransparency = 0.500
Explode_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Explode_Button.BorderSizePixel = 0
Explode_Button.Position = UDim2.new(0, 210, 0, 75)
Explode_Button.Size = UDim2.new(0, 150, 0, 30)
Explode_Button.Font = Enum.Font.Oswald
Explode_Button.Text = "Explode"
Explode_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Explode_Button.TextScaled = true
Explode_Button.TextSize = 14.000
Explode_Button.TextWrapped = true

Rejoin_Button.Name = "Rejoin_Button"
Rejoin_Button.Parent = Misc_Section
Rejoin_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Rejoin_Button.BackgroundTransparency = 0.500
Rejoin_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Rejoin_Button.BorderSizePixel = 0
Rejoin_Button.Position = UDim2.new(0, 25, 0, 225)
Rejoin_Button.Size = UDim2.new(0, 150, 0, 30)
Rejoin_Button.Font = Enum.Font.Oswald
Rejoin_Button.Text = "Rejoin"
Rejoin_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Rejoin_Button.TextScaled = true
Rejoin_Button.TextSize = 14.000
Rejoin_Button.TextWrapped = true

CMDX_Button.Name = "CMDX_Button"
CMDX_Button.Parent = Misc_Section
CMDX_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
CMDX_Button.BackgroundTransparency = 0.500
CMDX_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
CMDX_Button.BorderSizePixel = 0
CMDX_Button.Position = UDim2.new(0, 210, 0, 175)
CMDX_Button.Size = UDim2.new(0, 150, 0, 30)
CMDX_Button.Font = Enum.Font.Oswald
CMDX_Button.Text = "CMDX"
CMDX_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
CMDX_Button.TextScaled = true
CMDX_Button.TextSize = 14.000
CMDX_Button.TextWrapped = true

InfYield_Button.Name = "InfYield_Button"
InfYield_Button.Parent = Misc_Section
InfYield_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
InfYield_Button.BackgroundTransparency = 0.500
InfYield_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
InfYield_Button.BorderSizePixel = 0
InfYield_Button.Position = UDim2.new(0, 25, 0, 175)
InfYield_Button.Size = UDim2.new(0, 150, 0, 30)
InfYield_Button.Font = Enum.Font.Oswald
InfYield_Button.Text = "Infinite Yield"
InfYield_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
InfYield_Button.TextScaled = true
InfYield_Button.TextSize = 14.000
InfYield_Button.TextWrapped = true

Serverhop_Button.Name = "Serverhop_Button"
Serverhop_Button.Parent = Misc_Section
Serverhop_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
Serverhop_Button.BackgroundTransparency = 0.500
Serverhop_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
Serverhop_Button.BorderSizePixel = 0
Serverhop_Button.Position = UDim2.new(0, 210, 0, 225)
Serverhop_Button.Size = UDim2.new(0, 150, 0, 30)
Serverhop_Button.Font = Enum.Font.Oswald
Serverhop_Button.Text = "Server hop"
Serverhop_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
Serverhop_Button.TextScaled = true
Serverhop_Button.TextSize = 14.000
Serverhop_Button.TextWrapped = true

Credits_Section.Name = "Credits_Section"
Credits_Section.Parent = Background
Credits_Section.Active = true
Credits_Section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Credits_Section.BackgroundTransparency = 1.000
Credits_Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
Credits_Section.BorderSizePixel = 0
Credits_Section.Position = UDim2.new(0, 105, 0, 30)
Credits_Section.Size = UDim2.new(0, 395, 0, 320)
Credits_Section.Visible = false
Credits_Section.CanvasSize = UDim2.new(0, 0, 0.8, 0)
Credits_Section.ScrollBarThickness = 5

Credits_Label.Name = "Credits_Label"
Credits_Label.Parent = Credits_Section
Credits_Label.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Credits_Label.BorderColor3 = Color3.fromRGB(0, 0, 0)
Credits_Label.BorderSizePixel = 0
Credits_Label.Position = UDim2.new(0, 25, 0, 150)
Credits_Label.Size = UDim2.new(0, 350, 0, 150)
Credits_Label.Font = Enum.Font.SourceSans
Credits_Label.Text = "Made by: GonDonius \nDiscord: https://discord.gg/reNzZ3uPSF\nInfo: ToiletBroken, created on the basis of \"systemBroken\" with the support of Berkut.XYZ"
Credits_Label.TextColor3 = Color3.fromRGB(160, 160, 160)
Credits_Label.TextSize = 24.000
Credits_Label.TextWrapped = true
Credits_Label.TextXAlignment = Enum.TextXAlignment.Left
Credits_Label.TextYAlignment = Enum.TextYAlignment.Top

UnloadUi_Button.Name = "UnloadUi_Button"
UnloadUi_Button.Parent = Credits_Section
UnloadUi_Button.BackgroundColor3 = Color3.fromRGB(160, 160, 160)
UnloadUi_Button.BackgroundTransparency = 0.500
UnloadUi_Button.BorderColor3 = Color3.fromRGB(0, 0, 0)
UnloadUi_Button.BorderSizePixel = 0
UnloadUi_Button.Position = UDim2.new(0, 25, 0, 50)
UnloadUi_Button.Size = UDim2.new(0, 330, 0, 28)
UnloadUi_Button.Font = Enum.Font.Oswald
UnloadUi_Button.Text = "Unload Ui"
UnloadUi_Button.TextColor3 = Color3.fromRGB(0, 0, 0)
UnloadUi_Button.TextScaled = true
UnloadUi_Button.TextSize = 14.000
UnloadUi_Button.TextWrapped = true

CornerAsset.Name = "CornerAsset"
CornerAsset.Parent = Background
CornerAsset.AnchorPoint = Vector2.new(0, 0)
CornerAsset.BackgroundTransparency = 1.000
CornerAsset.BorderSizePixel = 0
CornerAsset.Position = UDim2.new(0, 0, 0, 0)
CornerAsset.Size = UDim2.new(0, 55, 0, 55)
CornerAsset.ZIndex = 10
CornerAsset.Image = "rbxthumb://type=Asset&id=74821594737957&w=420&h=420"
CornerAsset.ImageColor3 = Color3.fromRGB(160, 160, 160)
CornerAsset.ImageTransparency = 0
CornerAsset.ScaleType = Enum.ScaleType.Fit
CornerAsset.ClipsDescendants = true

Assets.Name = "Assets"
Assets.Parent = ToiletBroken

Ticket_Asset.Name = "Ticket_Asset"
Ticket_Asset.Parent = Assets
Ticket_Asset.AnchorPoint = Vector2.new(0, 0.5)
Ticket_Asset.BackgroundTransparency = 1.000
Ticket_Asset.BorderSizePixel = 0
Ticket_Asset.LayoutOrder = 5
Ticket_Asset.Position = UDim2.new(1, 5, 0.5, 0)
Ticket_Asset.Size = UDim2.new(0, 25, 0, 25)
Ticket_Asset.ZIndex = 2
Ticket_Asset.Image = "rbxassetid://3926305904"
Ticket_Asset.ImageColor3 = Color3.fromRGB(70, 70, 70)
Ticket_Asset.ImageRectOffset = Vector2.new(424, 4)
Ticket_Asset.ImageRectSize = Vector2.new(36, 36)

Click_Asset.Name = "Click_Asset"
Click_Asset.Parent = Assets
Click_Asset.AnchorPoint = Vector2.new(0, 0.5)
Click_Asset.BackgroundTransparency = 1.000
Click_Asset.BorderSizePixel = 0
Click_Asset.Position = UDim2.new(1, 5, 0.5, 0)
Click_Asset.Size = UDim2.new(0, 25, 0, 25)
Click_Asset.ZIndex = 2
Click_Asset.Image = "rbxassetid://3926305904"
Click_Asset.ImageColor3 = Color3.fromRGB(100, 100, 100)
Click_Asset.ImageRectOffset = Vector2.new(204, 964)
Click_Asset.ImageRectSize = Vector2.new(36, 36)

Velocity_Asset.AngularVelocity = Vector3.new(0,0,0)
Velocity_Asset.MaxTorque = Vector3.new(50000,50000,50000)
Velocity_Asset.P = 1250
Velocity_Asset.Name = "BreakVelocity"
Velocity_Asset.Parent = Assets

Fly_Pad.Name = "Fly_Pad"
Fly_Pad.Parent = Assets
Fly_Pad.BackgroundTransparency = 1.000
Fly_Pad.Position = UDim2.new(0.1, 0, 0.6, 0)
Fly_Pad.Size = UDim2.new(0, 100, 0, 100)
Fly_Pad.ZIndex = 2
Fly_Pad.Image = "rbxassetid://6764432293"
Fly_Pad.ImageRectOffset = Vector2.new(713, 315)
Fly_Pad.ImageRectSize = Vector2.new(75, 75)
Fly_Pad.Visible = false

UIGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(30, 30, 30)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(160, 160, 160))}
UIGradient.Rotation = 45
UIGradient.Parent = Fly_Pad

FlyAButton.Name = "FlyAButton"
FlyAButton.Parent = Fly_Pad
FlyAButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FlyAButton.BackgroundTransparency = 1.000
FlyAButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
FlyAButton.BorderSizePixel = 0
FlyAButton.Position = UDim2.new(0, 0, 0, 30)
FlyAButton.Size = UDim2.new(0, 30, 0, 40)
FlyAButton.Font = Enum.Font.Oswald
FlyAButton.Text = ""
FlyAButton.TextColor3 = Color3.fromRGB(0, 0, 0)
FlyAButton.TextSize = 25.000
FlyAButton.TextWrapped = true

FlyDButton.Name = "FlyDButton"
FlyDButton.Parent = Fly_Pad
FlyDButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FlyDButton.BackgroundTransparency = 1.000
FlyDButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
FlyDButton.BorderSizePixel = 0
FlyDButton.Position = UDim2.new(0, 70, 0, 30)
FlyDButton.Size = UDim2.new(0, 30, 0, 40)
FlyDButton.Font = Enum.Font.Oswald
FlyDButton.Text = ""
FlyDButton.TextColor3 = Color3.fromRGB(0, 0, 0)
FlyDButton.TextSize = 25.000
FlyDButton.TextWrapped = true

FlyWButton.Name = "FlyWButton"
FlyWButton.Parent = Fly_Pad
FlyWButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FlyWButton.BackgroundTransparency = 1.000
FlyWButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
FlyWButton.BorderSizePixel = 0
FlyWButton.Position = UDim2.new(0, 30, 0, 0)
FlyWButton.Size = UDim2.new(0, 40, 0, 30)
FlyWButton.Font = Enum.Font.Oswald
FlyWButton.Text = ""
FlyWButton.TextColor3 = Color3.fromRGB(0, 0, 0)
FlyWButton.TextSize = 25.000
FlyWButton.TextWrapped = true

FlySButton.Name = "FlySButton"
FlySButton.Parent = Fly_Pad
FlySButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FlySButton.BackgroundTransparency = 1.000
FlySButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
FlySButton.BorderSizePixel = 0
FlySButton.Position = UDim2.new(0, 30, 0, 70)
FlySButton.Size = UDim2.new(0, 40, 0, 30)
FlySButton.Font = Enum.Font.Oswald
FlySButton.Text = ""
FlySButton.TextColor3 = Color3.fromRGB(0, 0, 0)
FlySButton.TextSize = 25.000
FlySButton.TextWrapped = true

OpenClose.Name = "OpenClose"
OpenClose.Parent = ToiletBroken
OpenClose.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
OpenClose.BorderColor3 = Color3.fromRGB(0, 0, 0)
OpenClose.BorderSizePixel = 0
OpenClose.Position = UDim2.new(0, 0, 0.5, 0)
OpenClose.Size = UDim2.new(0, 30, 0, 30)
OpenClose.Image = "rbxassetid://12298407748"
OpenClose.ImageColor3 = Color3.fromRGB(160, 160, 160)

UICornerOC.CornerRadius = UDim.new(1, 0)
UICornerOC.Parent = OpenClose

CreateToggle(AimAssist_Button)
CreateToggle(AimWallCheck_Button)
CreateToggle(AimStickyAim_Button)
CreateToggle(AimTeamCheck_Button)
CreateToggle(AimHealthCheck_Button)
CreateToggle(AimRainbowFov_Button)
CreateClicker(AimFov_Button)
CreateClicker(AimPrediction_Button)
CreateClicker(AimSmoothing_Button)
CreateClicker(AimMinHealth_Button)
CreateToggle(ESPTeamCheck_Button)
CreateToggle(ESPAliveCheck_Button)
CreateToggle(ESPName_Button)
CreateToggle(ESPDistance_Button)
CreateToggle(ESPWeapon_Button)
CreateToggle(ESPHealth_Button)
CreateToggle(ESPBox2D_Button)
CreateClicker(ESPBoxSize_Button)
CreateToggle(ESPTracer_Button)
CreateClicker(ESPTracerSize_Button)
CreateToggle(ESPChams_Button)
CreateToggle(Fly_Button)
CreateToggle(Noclip_Button)
CreateToggle(CtrlClickTP_Button)
CreateClicker(WalkSpeed_Button)
CreateClicker(ClearCheckpoint_Button)
CreateClicker(JumpPower_Button)
CreateClicker(SaveCheckpoint_Button)
CreateClicker(Respawn_Button)
CreateClicker(FlySpeed_Button)
CreateToggle(ViewTarget_Button)
CreateToggle(FlingTarget_Button)
CreateToggle(BenxTarget_Button)
CreateClicker(TeleportTarget_Button)
CreateToggle(HeadsitTarget_Button)
CreateToggle(StandTarget_Button)
CreateToggle(BackpackTarget_Button)
CreateToggle(DragTarget_Button)
CreateToggle(OrbitTarget_Button)
CreateClicker(UnloadUi_Button)
CreateClicker(VampireAnim_Button)
CreateClicker(HeroAnim_Button)
CreateClicker(ZombieClassicAnim_Button)
CreateClicker(MageAnim_Button)
CreateClicker(GhostAnim_Button)
CreateClicker(ElderAnim_Button)
CreateClicker(LevitationAnim_Button)
CreateClicker(AstronautAnim_Button)
CreateClicker(NinjaAnim_Button)
CreateClicker(WerewolfAnim_Button)
CreateClicker(CartoonAnim_Button)
CreateClicker(PirateAnim_Button)
CreateClicker(SneakyAnim_Button)
CreateClicker(ToyAnim_Button)
CreateClicker(KnightAnim_Button)
CreateClicker(ConfidentAnim_Button)
CreateClicker(PopstarAnim_Button)
CreateClicker(PrincessAnim_Button)
CreateClicker(CowboyAnim_Button)
CreateClicker(PatrolAnim_Button)
CreateClicker(ZombieFEAnim_Button)
CreateToggle(AntiFling_Button)
CreateToggle(AntiAFK_Button)
CreateToggle(Shaders_Button)
CreateClicker(Day_Button)
CreateClicker(Night_Button)
CreateClicker(Rejoin_Button)
CreateClicker(CMDX_Button)
CreateClicker(Explode_Button)
CreateClicker(InfYield_Button)
CreateClicker(Serverhop_Button)

local function ChangeSection(SectionClicked)
	SectionClickedName = string.split(SectionClicked.Name,"_")[1]
	for i,v in pairs(SectionList:GetChildren()) do
		if v.Name ~= SectionClicked.Name then
			v.Transparency = 0.5
		else
			v.Transparency = 0
		end
	end
	for i,v in pairs(Background:GetChildren()) do
		if v:IsA("ScrollingFrame") then
			SectionForName = string.split(v.Name,"_")[1]
			if string.find(SectionClickedName, SectionForName) then
				v.Visible = true
			else
				v.Visible = false
			end
		end
	end
end

local function UpdateTarget(player)
	pcall(function()
		if table.find(ForceWhitelist,player.UserId) then
			SendNotify("Toilet Broken","You cant target this player: @"..player.Name.." / "..player.DisplayName,5)
			player = nil
		end
	end)
	if (player ~= nil) then
		TargetedPlayer = player.Name
		TargetName_Input.Text = player.Name
		UserIDTargetLabel.Text = ("UserID: "..player.UserId.."\nDisplay: "..player.DisplayName.."\nJoined: "..os.date("%d-%m-%Y", os.time()-player.AccountAge * 24 * 3600).." [Day/Month/Year]")
		TargetImage.Image = Players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size420x420)
	else
		TargetName_Input.Text = "@target..."
		UserIDTargetLabel.Text = "UserID: \nDisplay: \nJoined: "
		TargetImage.Image = "rbxassetid://10818605405"
		TargetedPlayer = nil
	if FlingTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
		FlingTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	end
	ViewTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	BenxTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	HeadsitTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	StandTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	BackpackTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	DragTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	OrbitTarget_Button.Ticket_Asset.ImageColor3 = Color3.fromRGB(70,70,70)
	end
end

local FlingActive = false
local FlingOwnedView = false
local ViewSpectateActive = false
local FlingOrigin = nil
local FlingCycleSpeed = 0.35

local function ResolveTargetFlingPlayer()
	if TargetedPlayer and Players:FindFirstChild(TargetedPlayer) then
		return Players[TargetedPlayer]
	end

	local inputName = TargetName_Input and TargetName_Input.Text or ""
	if inputName ~= "" and inputName ~= "@target..." then
		local byInput = GetPlayer(inputName)
		if byInput then
			return byInput
		end
	end

	return nil
end

local function RestoreFlingOrigin()
	local origin = FlingOrigin
	local character = plr.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart

	if not origin or not character or not root then
		return
	end

	pcall(function()
		local restoreCFrame = origin * CFrame.new(0, 0.5, 0)
		local function clearFlingPhysics()
			if root then
				root.Velocity = Vector3.new(0, 0, 0)
				root.RotVelocity = Vector3.new(0, 0, 0)
				root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				root.Anchored = false
			end
			if humanoid then
				humanoid.PlatformStand = false
				humanoid.Sit = false
				humanoid.AutoRotate = true
				humanoid:ChangeState(Enum.HumanoidStateType.Running)
				humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			for _, obj in ipairs(character:GetDescendants()) do
				if obj:IsA("BodyVelocity")
					or obj:IsA("BodyGyro")
					or obj:IsA("BodyPosition")
					or obj:IsA("BodyAngularVelocity")
					or obj:IsA("LinearVelocity")
					or obj:IsA("AngularVelocity")
					or obj:IsA("VectorForce")
					or obj:IsA("AlignPosition")
					or obj:IsA("AlignOrientation") then
					pcall(function()
						obj:Destroy()
					end)
				end
			end
		end

		for _ = 1, 8 do
			clearFlingPhysics()
			character:PivotTo(restoreCFrame)
			root.CFrame = restoreCFrame
			clearFlingPhysics()
			task.wait()
		end
		clearFlingPhysics()
	end)
end

local function RestoreTargetOrigin(origin)
	local character = plr.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart

	if not origin or not character or not root then
		return
	end

	pcall(function()
		local restoreCFrame = origin * CFrame.new(0, 0.5, 0)
		local function clearTargetPhysics()
			if root then
				root.Velocity = Vector3.new(0, 0, 0)
				root.RotVelocity = Vector3.new(0, 0, 0)
				root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
				root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
				root.Anchored = false
			end
			if humanoid then
				humanoid.PlatformStand = false
				humanoid.Sit = false
				humanoid.AutoRotate = true
				humanoid:ChangeState(Enum.HumanoidStateType.Running)
				humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			for _, obj in ipairs(character:GetDescendants()) do
				if obj:IsA("BodyVelocity")
					or obj:IsA("BodyGyro")
					or obj:IsA("BodyPosition")
					or obj:IsA("BodyAngularVelocity")
					or obj:IsA("LinearVelocity")
					or obj:IsA("AngularVelocity")
					or obj:IsA("VectorForce")
					or obj:IsA("AlignPosition")
					or obj:IsA("AlignOrientation") then
					pcall(function()
						obj:Destroy()
					end)
				end
			end
		end

		for _ = 1, 8 do
			clearTargetPhysics()
			character:PivotTo(restoreCFrame)
			root.CFrame = restoreCFrame
			clearTargetPhysics()
			task.wait()
		end
		clearTargetPhysics()
	end)
end

local function SetViewSpectateState(enabled, ownedByFling)
	if not (ViewTarget_Button and ViewTarget_Button:FindFirstChild("Ticket_Asset")) then
		return false
	end

	local function applyTargetSubject()
		local targetPlayer = TargetedPlayer and Players:FindFirstChild(TargetedPlayer)
		local targetHumanoid = targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChildOfClass("Humanoid")
		if targetHumanoid then
			pcall(function()
				game.Workspace.CurrentCamera.CameraSubject = targetHumanoid
			end)
			return true
		end
		return false
	end

	local function resetCameraToSelf()
		pcall(function()
			local character = plr.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				game.Workspace.CurrentCamera.CameraSubject = humanoid
			end
		end)
	end

	local isOn = ViewTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235, 235, 235)
	if enabled then
		if not isOn then
			ChangeToggleColor(ViewTarget_Button)
		end
		if ownedByFling then
			FlingOwnedView = true
		end
		if not ViewSpectateActive then
			ViewSpectateActive = true
			applyTargetSubject()
			task.spawn(function()
				while ViewSpectateActive and ViewTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235, 235, 235) do
					applyTargetSubject()
					task.wait(0.5)
				end
				ViewSpectateActive = false
			end)
		else
			applyTargetSubject()
		end
		return true
	else
		if isOn then
			ChangeToggleColor(ViewTarget_Button)
		end
		ViewSpectateActive = false
		resetCameraToSelf()
		if ownedByFling then
			FlingOwnedView = false
		end
		return true
	end
end

local function SkidTargetFling(TargetPlayer)
	local Character = plr.Character
	local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
	local RootPart = Humanoid and Humanoid.RootPart
	local TCharacter = TargetPlayer.Character
	if not TCharacter then return end

	local THumanoid
	local TRootPart
	local THead
	local Accessory
	local Handle
	if TCharacter:FindFirstChildOfClass("Humanoid") then
		THumanoid = TCharacter:FindFirstChildOfClass("Humanoid")
	end
	if THumanoid and THumanoid.RootPart then
		TRootPart = THumanoid.RootPart
	end
	if TCharacter:FindFirstChild("Head") then
		THead = TCharacter.Head
	end
	if TCharacter:FindFirstChildOfClass("Accessory") then
		Accessory = TCharacter:FindFirstChildOfClass("Accessory")
	end
	if Accessory and Accessory:FindFirstChild("Handle") then
		Handle = Accessory.Handle
	end
	if Character and Humanoid and RootPart then
		if not FlingOrigin then
			FlingOrigin = RootPart.CFrame
		end

		if THumanoid and THumanoid.Sit then
			return Message("Error", TargetPlayer.Name .. " is sitting", 2)
		end

		if not TCharacter:FindFirstChildWhichIsA("BasePart") then
			return
		end

		local originalFPDH = workspace.FallenPartsDestroyHeight

		local FPos = function(BasePart, Pos, Ang)
			RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
			pcall(function()
				Character:PivotTo(CFrame.new(BasePart.Position) * Pos * Ang)
			end)
			local pushVelocity = Vector3.new(9e7, 9e7 * 10, 9e7)
			RootPart.Velocity = pushVelocity
			RootPart.RotVelocity = Vector3.new(9e8, 9e8, 9e8)
			pcall(function()
				RootPart.AssemblyLinearVelocity = pushVelocity
				RootPart.AssemblyAngularVelocity = Vector3.new(9e8, 9e8, 9e8)
			end)
		end

		local SFBasePart = function(BasePart)
			local TimeToWait = FlingCycleSpeed
			local Time = tick()
			local Angle = 0
			repeat
				if RootPart and THumanoid then
					if BasePart.Velocity.Magnitude < 50 then
						Angle = Angle + 100
						FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle),0 ,0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection * BasePart.Velocity.Magnitude / 1.25, CFrame.Angles(math.rad(Angle), 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, 1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle),0 ,0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, 0) + THumanoid.MoveDirection, CFrame.Angles(math.rad(Angle), 0, 0))
						task.wait()
					else
						FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, -THumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()

						FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(math.rad(90), 0, 0))
						task.wait()
						FPos(BasePart, CFrame.new(0, -1.5, 0), CFrame.Angles(0, 0, 0))
						task.wait()
					end
				end
			until Time + TimeToWait < tick() or not FlingActive
		end

		workspace.FallenPartsDestroyHeight = 0/0

		local BV = Instance.new("BodyVelocity")
		BV.Parent = RootPart
		BV.Velocity = Vector3.new(0, 0, 0)
		BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)

		Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

		if TRootPart then
			SFBasePart(TRootPart)
		elseif THead then
			SFBasePart(THead)
		elseif Handle then
			SFBasePart(Handle)
		else
			return Message("Error", TargetPlayer.Name .. " has no valid parts", 2)
		end

		BV:Destroy()
		Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)

		if FlingOrigin then
			RestoreFlingOrigin()
		end

		workspace.FallenPartsDestroyHeight = originalFPDH
	else
		return Message("Error", "Your character is not ready", 2)
	end
end

--CHANGE SECTION BUTTONS
ChangeSection(Home_Section_Button)
Home_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Home_Section_Button)
end)

Aim_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Aim_Section_Button)
end)

ESP_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(ESP_Section_Button)
end)

Character_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Character_Section_Button)
end)

Target_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Target_Section_Button)
end)

Animations_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Animations_Section_Button)
end)

Misc_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Misc_Section_Button)
end)

Credits_Section_Button.MouseButton1Click:Connect(function()
	ChangeSection(Credits_Section_Button)
end)

UnloadUi_Button.MouseButton1Click:Connect(function()
	AimAssistEnabled = false
	AimAiming = false
	AimCurrentTarget = nil
	SetNoclipState(false)
	SetCtrlClickTPState(false)
	SetAntiFlingState(false)
	ESPTeamCheckEnabled = false
	ESPAliveCheckEnabled = false
	ESPNameEnabled = false
	ESPDistanceEnabled = false
	ESPWeaponEnabled = false
	ESPHealthEnabled = false
	ESPBox2DEnabled = false
	ESPTracerEnabled = false
	ESPChamsEnabled = false
	if AimFovCircle then
		pcall(function()
			AimFovCircle:Remove()
		end)
		AimFovCircle = nil
	end
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= plr then
			ESPRemoveAllForPlayer(player)
		end
	end
	if game.CoreGui:FindFirstChild("ToiletBroken") then
		game.CoreGui.ToiletBroken:Destroy()
	end
end)

--AIM SECTION
local function ReadAimNumber(Input, DefaultValue, MinValue, MaxValue)
	local raw = tonumber(Input.Text)
	if not raw then
		raw = DefaultValue
	end
	if MinValue and raw < MinValue then
		raw = MinValue
	end
	if MaxValue and raw > MaxValue then
		raw = MaxValue
	end
	return raw
end

local function ApplyAimFov()
	AimFov = ReadAimNumber(AimFov_Input, AimFov, 0, 1000)
	if AimFovCircle then
		AimFovCircle.Radius = AimFov
	end
	AimFov_Input.Text = tostring(AimFov)
end

local function ApplyAimPrediction()
	AimPredictionStrength = ReadAimNumber(AimPrediction_Input, AimPredictionStrength, 0, 0.2)
	AimPrediction_Input.Text = tostring(AimPredictionStrength)
end

local function ApplyAimSmoothing()
	local value = ReadAimNumber(AimSmoothing_Input, 5, 0, 100)
	AimSmoothing = 1 - (value / 100)
	AimSmoothing_Input.Text = tostring(value)
end

local function ApplyAimMinHealth()
	AimMinHealth = ReadAimNumber(AimMinHealth_Input, AimMinHealth, 0, 100)
	AimMinHealth_Input.Text = tostring(AimMinHealth)
end

AimAssist_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AimAssist_Button)
	AimAssistEnabled = AimAssist_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if AimFovCircle then
		AimFovCircle.Visible = AimAssistEnabled
	end
	if not AimAssistEnabled then
		AimAiming = false
		AimCurrentTarget = nil
	end
end)

AimWallCheck_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AimWallCheck_Button)
	AimWallCheck = AimWallCheck_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
end)

AimStickyAim_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AimStickyAim_Button)
	AimStickyAim = AimStickyAim_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
end)

AimTeamCheck_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AimTeamCheck_Button)
	AimTeamCheck = AimTeamCheck_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
end)

AimHealthCheck_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AimHealthCheck_Button)
	AimHealthCheck = AimHealthCheck_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
end)

AimRainbowFov_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AimRainbowFov_Button)
	AimRainbowFov = AimRainbowFov_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
end)

AimFov_Button.MouseButton1Click:Connect(ApplyAimFov)
AimFov_Input.FocusLost:Connect(ApplyAimFov)
AimPrediction_Button.MouseButton1Click:Connect(ApplyAimPrediction)
AimPrediction_Input.FocusLost:Connect(ApplyAimPrediction)
AimSmoothing_Button.MouseButton1Click:Connect(ApplyAimSmoothing)
AimSmoothing_Input.FocusLost:Connect(ApplyAimSmoothing)
AimMinHealth_Button.MouseButton1Click:Connect(ApplyAimMinHealth)
AimMinHealth_Input.FocusLost:Connect(ApplyAimMinHealth)

--ESP SECTION
local function ReadESPNumber(Input, DefaultValue, MinValue, MaxValue)
	local raw = tonumber(Input.Text)
	if not raw then
		raw = DefaultValue
	end
	if raw < MinValue then
		raw = MinValue
	end
	if raw > MaxValue then
		raw = MaxValue
	end
	return raw
end

local function ApplyESPBoxSize()
	ESPBox2DThickness = ReadESPNumber(ESPBoxSize_Input, ESPBox2DThickness, 1, 6)
	ESPBoxSize_Input.Text = tostring(ESPBox2DThickness)
end

local function ApplyESPTracerSize()
	ESPTracerThickness = ReadESPNumber(ESPTracerSize_Input, ESPTracerThickness, 1, 6)
	ESPTracerSize_Input.Text = tostring(ESPTracerThickness)
end

ESPTeamCheck_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPTeamCheck_Button)
	ESPTeamCheckEnabled = ESPTeamCheck_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	ESPHideAll()
end)

ESPAliveCheck_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPAliveCheck_Button)
	ESPAliveCheckEnabled = ESPAliveCheck_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	ESPHideAll()
end)

ESPName_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPName_Button)
	ESPNameEnabled = ESPName_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPNameEnabled then
		for player in pairs(ESPNameTexts) do
			ESPHideText(ESPNameTexts, player)
		end
	end
end)

ESPDistance_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPDistance_Button)
	ESPDistanceEnabled = ESPDistance_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPDistanceEnabled then
		for player in pairs(ESPDistanceTexts) do
			ESPHideText(ESPDistanceTexts, player)
		end
	end
end)

ESPWeapon_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPWeapon_Button)
	ESPWeaponEnabled = ESPWeapon_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPWeaponEnabled then
		for player in pairs(ESPWeaponTexts) do
			ESPHideText(ESPWeaponTexts, player)
		end
	end
end)

ESPHealth_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPHealth_Button)
	ESPHealthEnabled = ESPHealth_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPHealthEnabled then
		for player in pairs(ESPHealthTexts) do
			ESPHideText(ESPHealthTexts, player)
		end
	end
end)

ESPBox2D_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPBox2D_Button)
	ESPBox2DEnabled = ESPBox2D_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPBox2DEnabled then
		for player in pairs(ESPBox2DDrawings) do
			ESPHideSquare(player)
		end
	end
end)

ESPTracer_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPTracer_Button)
	ESPTracerEnabled = ESPTracer_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPTracerEnabled then
		for player in pairs(ESPTracerLines) do
			ESPHideTracer(player)
		end
	end
end)

ESPChams_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(ESPChams_Button)
	ESPChamsEnabled = ESPChams_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235)
	if not ESPChamsEnabled then
		for player in pairs(ESPChamsHighlights) do
			ESPDisableChams(player)
		end
	end
end)

ESPBoxSize_Button.MouseButton1Click:Connect(ApplyESPBoxSize)
ESPBoxSize_Input.FocusLost:Connect(ApplyESPBoxSize)
ESPTracerSize_Button.MouseButton1Click:Connect(ApplyESPTracerSize)
ESPTracerSize_Input.FocusLost:Connect(ApplyESPTracerSize)

--CHARACTER SECTION

WalkSpeed_Button.MouseButton1Click:Connect(function()
	pcall(function()
		local Speed = WalkSpeed_Input.Text:gsub("%D", "")
		if Speed == "" then
			Speed = 16
		end
		plr.Character.Humanoid.WalkSpeed = tonumber(Speed)
		SendNotify("Toilet Broken","Walk speed updated.",5)
	end)
end)

JumpPower_Button.MouseButton1Click:Connect(function()
	pcall(function()
		local Power = JumpPower_Input.Text:gsub("%D", "")
		if Power == "" then
			Power = 50
		end
		plr.Character.Humanoid.JumpPower = tonumber(Power)
		SendNotify("Toilet Broken","Jump power updated.",5)
	end)
end)

FlySpeed_Button.MouseButton1Click:Connect(function()
	pcall(function()
		local Speed = FlySpeed_Input.Text:gsub("%D", "")
		if Speed == "" then
			Speed = 50
		end
		FlySpeed = tonumber(Speed)
		SendNotify("Toilet Broken","Fly speed updated.",5)
	end)
end)

Respawn_Button.MouseButton1Click:Connect(function()
	local RsP = GetRoot(plr).Position
	plr.Character.Humanoid.Health = 0
	plr.CharacterAdded:wait(); task.wait(GetPing()+0.1)
	TeleportTO(RsP.X,RsP.Y,RsP.Z,"pos","safe")
end)

SaveCheckpoint_Button.MouseButton1Click:Connect(function()
	SavedCheckpoint = GetRoot(plr).Position
	SendNotify("Toilet Broken","Checkpoint saved.",5)
end)

ClearCheckpoint_Button.MouseButton1Click:Connect(function()
	SavedCheckpoint = nil
	SendNotify("Toilet Broken","Checkpoint cleared.",5)
end)

NoclipEnabled = false
NoclipConnection = nil
CtrlClickTPEnabled = false
CtrlClickTPConnection = nil

function SetNoclipState(enabled)
	NoclipEnabled = enabled
	if NoclipConnection then
		NoclipConnection:Disconnect()
		NoclipConnection = nil
	end
	if not enabled then
		return
	end
	NoclipConnection = RunService.Stepped:Connect(function()
		if not NoclipEnabled or not plr.Character then
			return
		end
		for _, child in ipairs(plr.Character:GetDescendants()) do
			if child:IsA("BasePart") and child.CanCollide == true then
				child.CanCollide = false
			end
		end
	end)
end

function CtrlClickTeleport()
	pcall(function()
		local character = plr.Character
		if not character then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.SeatPart then
			humanoid.Sit = false
			task.wait(0.1)
		end
		local root = GetRoot(plr)
		local hit = mouse.Hit
		if not root or not hit then
			return
		end
		local hipHeight = humanoid and humanoid.HipHeight > 0 and (humanoid.HipHeight + 1)
		local rootPosition = root.Position
		local hitPosition = hit.Position
		local newCFrame = CFrame.new(hitPosition, Vector3.new(rootPosition.X, hitPosition.Y, rootPosition.Z)) * CFrame.Angles(0, math.pi, 0)
		root.CFrame = newCFrame + Vector3.new(0, hipHeight or 4, 0)
		root.Velocity = Vector3.new(0, 0, 0)
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end)
end

function SetCtrlClickTPState(enabled)
	CtrlClickTPEnabled = enabled
	if CtrlClickTPConnection then
		CtrlClickTPConnection:Disconnect()
		CtrlClickTPConnection = nil
	end
	if not enabled then
		return
	end
	CtrlClickTPConnection = mouse.Button1Down:Connect(function()
		if not CtrlClickTPEnabled then
			return
		end
		local inputService = game:GetService("UserInputService")
		if inputService:IsKeyDown(Enum.KeyCode.LeftControl) or inputService:IsKeyDown(Enum.KeyCode.RightControl) then
			CtrlClickTeleport()
		end
	end)
end

Noclip_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(Noclip_Button)
	SetNoclipState(Noclip_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235))
	SendNotify("Toilet Broken", NoclipEnabled and "Noclip enabled." or "Noclip disabled.", 5)
end)

CtrlClickTP_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(CtrlClickTP_Button)
	SetCtrlClickTPState(CtrlClickTP_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235))
	SendNotify("Toilet Broken", CtrlClickTPEnabled and "Ctrl+Click TP enabled." or "Ctrl+Click TP disabled.", 5)
end)

local flying = true
local deb = true
local ctrl = {f = 0, b = 0, l = 0, r = 0}
local lastctrl = {f = 0, b = 0, l = 0, r = 0}
local KeyDownFunction = nil
local KeyUpFunction = nil
Fly_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(Fly_Button)
	if Fly_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
		flying = true
		if game:GetService("UserInputService").TouchEnabled then
			Fly_Pad.Visible = true
		end
		local UpperTorso = plr.Character.UpperTorso
		local speed = 0
		local function Fly()
			local bg = Instance.new("BodyGyro", UpperTorso)
			bg.P = 9e4
			bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
			bg.cframe = UpperTorso.CFrame
			local bv = Instance.new("BodyVelocity", UpperTorso)
			bv.velocity = Vector3.new(0,0.1,0)
			bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
			PlayAnim(10714347256,4,0)
			repeat task.wait()
				plr.Character.Humanoid.PlatformStand = true
				if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
					speed = speed+FlySpeed*0.10
					if speed > FlySpeed then
						speed = FlySpeed
					end
				elseif not (ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0) and speed ~= 0 then
					speed = speed-FlySpeed*0.10
					if speed < 0 then
						speed = 0
					end
				end
				if (ctrl.l + ctrl.r) ~= 0 or (ctrl.f + ctrl.b) ~= 0 then
					bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (ctrl.f+ctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(ctrl.l+ctrl.r,(ctrl.f+ctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
					lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
				elseif (ctrl.l + ctrl.r) == 0 and (ctrl.f + ctrl.b) == 0 and speed ~= 0 then
					bv.velocity = ((game.Workspace.CurrentCamera.CoordinateFrame.lookVector * (lastctrl.f+lastctrl.b)) + ((game.Workspace.CurrentCamera.CoordinateFrame * CFrame.new(lastctrl.l+lastctrl.r,(lastctrl.f+lastctrl.b)*.2,0).p) - game.Workspace.CurrentCamera.CoordinateFrame.p))*speed
				else
					bv.velocity = Vector3.new(0,0.1,0)
				end
				bg.cframe = game.Workspace.CurrentCamera.CoordinateFrame * CFrame.Angles(-math.rad((ctrl.f+ctrl.b)*50*speed/FlySpeed),0,0)
			until not flying
			ctrl = {f = 0, b = 0, l = 0, r = 0}
			lastctrl = {f = 0, b = 0, l = 0, r = 0}
			speed = 0
			bg:Destroy()
			bv:Destroy()
			plr.Character.Humanoid.PlatformStand = false
		end

		KeyDownFunction = mouse.KeyDown:connect(function(key)
			if key:lower() == "w" then
				ctrl.f = 1
				PlayAnim(10714177846,4.65,0)
			elseif key:lower() == "s" then
				ctrl.b = -1
				PlayAnim(10147823318,4.11,0)
			elseif key:lower() == "a" then
				ctrl.l = -1
				PlayAnim(10147823318,3.55,0)
			elseif key:lower() == "d" then
				ctrl.r = 1
				PlayAnim(10147823318,4.81,0)
			end
		end)

		KeyUpFunction = mouse.KeyUp:connect(function(key)
			if key:lower() == "w" then
				ctrl.f = 0
				PlayAnim(10714347256,4,0)
			elseif key:lower() == "s" then
				ctrl.b = 0
				PlayAnim(10714347256,4,0)
			elseif key:lower() == "a" then
				ctrl.l = 0
				PlayAnim(10714347256,4,0)
			elseif key:lower() == "d" then
				ctrl.r = 0
				PlayAnim(10714347256,4,0)
			end
		end)
		Fly()
	else
		flying = false
		Fly_Pad.Visible = false
		KeyDownFunction:Disconnect()
		KeyUpFunction:Disconnect()
		StopAnim()
	end
end)

FlyAButton.MouseButton1Down:Connect(function()
	keypress("0x41")
end)
FlyAButton.MouseButton1Up:Connect(function ()
	keyrelease("0x41")
end)

FlySButton.MouseButton1Down:Connect(function()
	keypress("0x53")
end)
FlySButton.MouseButton1Up:Connect(function ()
	keyrelease("0x53")
end)

FlyDButton.MouseButton1Down:Connect(function()
	keypress("0x44")
end)
FlyDButton.MouseButton1Up:Connect(function ()
	keyrelease("0x44")
end)

FlyWButton.MouseButton1Down:Connect(function()
	keypress("0x57")
end)
FlyWButton.MouseButton1Up:Connect(function ()
	keyrelease("0x57")
end)

--TARGET
ClickTargetTool_Button.MouseButton1Click:Connect(function()
	local GetTargetTool = Instance.new("Tool")
	GetTargetTool.Name = "ClickTarget"
	GetTargetTool.RequiresHandle = false
	GetTargetTool.TextureId = "rbxthumb://type=Asset&id=130553003159433&w=150&h=150"
	GetTargetTool.ToolTip = "Select Target"

	local function ActivateTool()
		local root = GetRoot(plr)
		local hit = mouse.Target
		local person = nil
		if hit and hit.Parent then
			if hit.Parent:IsA("Model") then
				person = game.Players:GetPlayerFromCharacter(hit.Parent)
			elseif hit.Parent:IsA("Accessory") then
				person = game.Players:GetPlayerFromCharacter(hit.Parent.Parent)
			end
			if person then
				UpdateTarget(person)
			end
		end
	end

	GetTargetTool.Activated:Connect(function()
		ActivateTool()
	end)
	GetTargetTool.Parent = plr.Backpack
end)

FlingTarget_Button.MouseButton1Click:Connect(function()
	local selectedTarget = ResolveTargetFlingPlayer()
	if selectedTarget then
		local viewWasOn = ViewTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235, 235, 235)
		ChangeToggleColor(FlingTarget_Button)
		if FlingTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			if viewWasOn and not FlingOwnedView then
				FlingActive = false
				ChangeToggleColor(FlingTarget_Button)
				return
			end
			local currentRoot = GetRoot(plr)
			if currentRoot then
				FlingOrigin = currentRoot.CFrame
			end
			FlingActive = true
			SetViewSpectateState(true, not viewWasOn)
			if not viewWasOn then
				task.wait()
			end
			task.spawn(function()
				while FlingTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) and FlingActive do
					local targetPlayer = ResolveTargetFlingPlayer()
					if targetPlayer and targetPlayer.Character then
						pcall(function()
							SkidTargetFling(targetPlayer)
						end)
					else
						task.wait(0.2)
					end
					if not WithoutPauses then
						task.wait(0.03)
					else
						task.wait()
					end
				end
				FlingActive = false
				SetViewSpectateState(false, true)
				RestoreFlingOrigin()
				FlingOrigin = nil
			end)
		else
			FlingActive = false
			SetViewSpectateState(false, true)
			RestoreFlingOrigin()
			FlingOrigin = nil
		end
	else
		SendNotify("Toilet Broken", "Select a target first.", 5)
	end
end)

ViewTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(ViewTarget_Button)
		if ViewTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			repeat
				pcall(function()
					game.Workspace.CurrentCamera.CameraSubject = Players[TargetedPlayer].Character.Humanoid
				end)
				task.wait(0.5)
			until ViewTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70)
			game.Workspace.CurrentCamera.CameraSubject = plr.Character.Humanoid
		end
	end
end)

BenxTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(BenxTarget_Button)
		if BenxTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			local myRoot = GetRoot(plr)
			if myRoot then
				BenxOrigin = myRoot.CFrame
			end
			PlayAnim(5918726674,0,1)
			repeat
				pcall(function()
					if not GetRoot(plr):FindFirstChild("BreakVelocity") then
						pcall(function()
							local TempV = Velocity_Asset:Clone()
							TempV.Parent = GetRoot(plr)
						end)
					end
					local otherRoot = GetRoot(Players[TargetedPlayer])
					GetRoot(plr).CFrame = otherRoot.CFrame * CFrame.new(0,0,1.1)
					GetRoot(plr).Velocity = Vector3.new(0,0,0)
				end)
				task.wait()
			until BenxTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70)
			StopAnim()
			if GetRoot(plr):FindFirstChild("BreakVelocity") then
				GetRoot(plr).BreakVelocity:Destroy()
			end
			RestoreTargetOrigin(BenxOrigin)
			BenxOrigin = nil
		else
			RestoreTargetOrigin(BenxOrigin)
			BenxOrigin = nil
		end
	end
end)

HeadsitTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(HeadsitTarget_Button)
		if HeadsitTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			local myRoot = GetRoot(plr)
			if myRoot then
				HeadsitOrigin = myRoot.CFrame
			end
			repeat
				pcall(function()
					if not GetRoot(plr):FindFirstChild("BreakVelocity") then
						pcall(function()
							local TempV = Velocity_Asset:Clone()
							TempV.Parent = GetRoot(plr)
						end)
					end
					local targethead = Players[TargetedPlayer].Character.Head
					plr.Character.Humanoid.Sit = true
					GetRoot(plr).CFrame = targethead.CFrame * CFrame.new(0,2,0)
					GetRoot(plr).Velocity = Vector3.new(0,0,0)
				end)
				task.wait()
			until HeadsitTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70)
			if GetRoot(plr):FindFirstChild("BreakVelocity") then
				GetRoot(plr).BreakVelocity:Destroy()
			end
			RestoreTargetOrigin(HeadsitOrigin)
			HeadsitOrigin = nil
		else
			RestoreTargetOrigin(HeadsitOrigin)
			HeadsitOrigin = nil
		end
	end
end)

StandTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(StandTarget_Button)
		if StandTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			local myRoot = GetRoot(plr)
			if myRoot then
				StandOrigin = myRoot.CFrame
			end
			PlayAnim(13823324057,4,0)
			repeat
				pcall(function()
					if not GetRoot(plr):FindFirstChild("BreakVelocity") then
						pcall(function()
							local TempV = Velocity_Asset:Clone()
							TempV.Parent = GetRoot(plr)
						end)
					end
					local root = GetRoot(Players[TargetedPlayer])
					GetRoot(plr).CFrame = root.CFrame * CFrame.new(-3,1,0)
					GetRoot(plr).Velocity = Vector3.new(0,0,0)
				end)
				task.wait()
			until StandTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70)
			StopAnim()
			if GetRoot(plr):FindFirstChild("BreakVelocity") then
				GetRoot(plr).BreakVelocity:Destroy()
			end
			RestoreTargetOrigin(StandOrigin)
			StandOrigin = nil
		else
			RestoreTargetOrigin(StandOrigin)
			StandOrigin = nil
		end
	end
end)

BackpackTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(BackpackTarget_Button)
		if BackpackTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			local myRoot = GetRoot(plr)
			if myRoot then
				BackpackOrigin = myRoot.CFrame
			end
			repeat
				pcall(function()
					if not GetRoot(plr):FindFirstChild("BreakVelocity") then
						pcall(function()
							local TempV = Velocity_Asset:Clone()
							TempV.Parent = GetRoot(plr)
						end)
					end
					local root = GetRoot(Players[TargetedPlayer])
					plr.Character.Humanoid.Sit = true
					GetRoot(plr).CFrame = root.CFrame * CFrame.new(0,0,1.2) * CFrame.Angles(0, -3, 0)
					GetRoot(plr).Velocity = Vector3.new(0,0,0)
				end)
				task.wait()
			until BackpackTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70)
			if GetRoot(plr):FindFirstChild("BreakVelocity") then
				GetRoot(plr).BreakVelocity:Destroy()
			end
			RestoreTargetOrigin(BackpackOrigin)
			BackpackOrigin = nil
		else
			RestoreTargetOrigin(BackpackOrigin)
			BackpackOrigin = nil
		end
	end
end)

DragTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(DragTarget_Button)
		if DragTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			local myRoot = GetRoot(plr)
			if myRoot then
				DragOrigin = myRoot.CFrame
			end
			if OrbitTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
				ChangeToggleColor(OrbitTarget_Button)
			end
			repeat
				pcall(function()
					if not GetRoot(plr):FindFirstChild("BreakVelocity") then
						pcall(function()
							local TempV = Velocity_Asset:Clone()
							TempV.Parent = GetRoot(plr)
						end)
					end
					local root = GetRoot(Players[TargetedPlayer])
					GetRoot(plr).CFrame = root.CFrame * CFrame.new(0,10,7)
					GetRoot(plr).Velocity = Vector3.new(0,0,0)
				end)
				task.wait()
			until DragTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70)
			if GetRoot(plr):FindFirstChild("BreakVelocity") then
				GetRoot(plr).BreakVelocity:Destroy()
			end
			RestoreTargetOrigin(DragOrigin)
			DragOrigin = nil
		else
			RestoreTargetOrigin(DragOrigin)
			DragOrigin = nil
		end
	end
end)

OrbitTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		ChangeToggleColor(OrbitTarget_Button)
		if OrbitTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
			local myRoot = GetRoot(plr)
			if myRoot then
				OrbitOrigin = myRoot.CFrame
			end
			OrbitActive = true
			if DragTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
				ChangeToggleColor(DragTarget_Button)
			end
			task.spawn(function()
				local orbitStart = tick()
				local orbitDuration = 1.5
				while OrbitTarget_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) and OrbitActive do
					pcall(function()
						local targetPlayer = Players:FindFirstChild(TargetedPlayer)
						local targetRoot = targetPlayer and targetPlayer.Character and GetRoot(targetPlayer)
						local myRoot = GetRoot(plr)
						if myRoot then
							if not myRoot:FindFirstChild("BreakVelocity") then
								pcall(function()
									local TempV = Velocity_Asset:Clone()
									TempV.Parent = myRoot
								end)
							end
							if targetRoot then
								local radius = 10
								local yOffset = 10
								local orbitProgress = ((tick() - orbitStart) % orbitDuration) / orbitDuration
								local orbitAngle = orbitProgress * math.pi * 2
								local orbitPosition = targetRoot.Position + Vector3.new(math.cos(orbitAngle) * radius, yOffset, math.sin(orbitAngle) * radius)
								myRoot.CFrame = CFrame.new(orbitPosition, targetRoot.Position)
								myRoot.Velocity = Vector3.new(0, 0, 0)
								pcall(function()
									myRoot.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
									myRoot.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
								end)
							end
						end
					end)
					task.wait()
				end
				OrbitActive = false
				local myRoot = GetRoot(plr)
				if myRoot and myRoot:FindFirstChild("BreakVelocity") then
					myRoot.BreakVelocity:Destroy()
				end
				RestoreTargetOrigin(OrbitOrigin)
				OrbitOrigin = nil
			end)
		else
			OrbitActive = false
			local myRoot = GetRoot(plr)
			if myRoot and myRoot:FindFirstChild("BreakVelocity") then
				myRoot.BreakVelocity:Destroy()
			end
			RestoreTargetOrigin(OrbitOrigin)
			OrbitOrigin = nil
		end
	end
end)

TeleportTarget_Button.MouseButton1Click:Connect(function()
	if TargetedPlayer ~= nil then
		TeleportTO(0,0,0,Players[TargetedPlayer],"safe")
	end
end)

TargetName_Input.FocusLost:Connect(function()
	local LabelText = TargetName_Input.Text
	local LabelTarget = GetPlayer(LabelText)
	UpdateTarget(LabelTarget)
end)

--ANIMATIONS

VampireAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1083445855"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1083450166"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1083473930"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1083462077"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1083455352"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1083439238"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1083443587"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

HeroAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616111295"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616113536"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616122287"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616117076"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616115533"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616104706"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616108001"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

ZombieClassicAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616158929"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616160636"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616168032"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616163682"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616161997"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616156119"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616157476"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

MageAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=707742142"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=707855907"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=707897309"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=707861613"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=707853694"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=707826056"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=707829716"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

GhostAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616006778"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616008087"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616010382"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616013216"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616008936"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616003713"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616005863"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

ElderAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=845397899"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=845400520"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=845403856"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=845386501"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=845398858"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=845392038"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=845396048"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

LevitationAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=616006778"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=616008087"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=616013216"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=616010382"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616008936"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616003713"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616005863"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

AstronautAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=891621366"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=891633237"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=891667138"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=891636393"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=891627522"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=891609353"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=891617961"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

NinjaAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=656117400"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=656118341"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=656121766"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=656118852"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=656117878"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=656114359"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=656115606"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

WerewolfAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1083195517"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1083214717"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1083178339"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1083216690"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1083218792"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1083182000"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1083189019"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

CartoonAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=742637544"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=742638445"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=742640026"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=742638842"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=742637942"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=742636889"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=742637151"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

PirateAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=750781874"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=750782770"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=750785693"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=750783738"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=750782230"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=750779899"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=750780242"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

SneakyAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1132473842"
    Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1132477671"
    Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1132510133"
    Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1132494274"
    Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1132489853"
    Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1132461372"
    Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1132469004"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

ToyAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=782841498"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=782845736"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=782843345"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=782842708"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=782847020"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=782843869"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=782846423"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

KnightAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=657595757"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=657568135"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=657552124"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=657564596"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=658409194"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=658360781"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=657600338"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

--NEWS
ConfidentAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1069977950"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1069987858"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1070017263"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1070001516"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1069984524"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1069946257"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1069973677"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

PopstarAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1212900985"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1212900985"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1212980338"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1212980348"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1212954642"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1213044953"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1212900995"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

PrincessAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=941003647"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=941013098"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=941028902"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=941015281"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=941008832"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=940996062"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=941000007"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

CowboyAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1014390418"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1014398616"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1014421541"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1014401683"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1014394726"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1014380606"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1014384571"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

PatrolAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=1149612882"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=1150842221"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=1151231493"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=1150967949"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=1150944216"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=1148811837"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=1148863382"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

ZombieFEAnim_Button.MouseButton1Click:Connect(function()
	local Animate = plr.Character.Animate
	Animate.Disabled = true
	StopAnim()
	Animate.idle.Animation1.AnimationId = "http://www.roblox.com/asset/?id=3489171152"
	Animate.idle.Animation2.AnimationId = "http://www.roblox.com/asset/?id=3489171152"
	Animate.walk.WalkAnim.AnimationId = "http://www.roblox.com/asset/?id=3489174223"
	Animate.run.RunAnim.AnimationId = "http://www.roblox.com/asset/?id=3489173414"
	Animate.jump.JumpAnim.AnimationId = "http://www.roblox.com/asset/?id=616161997"
	Animate.climb.ClimbAnim.AnimationId = "http://www.roblox.com/asset/?id=616156119"
	Animate.fall.FallAnim.AnimationId = "http://www.roblox.com/asset/?id=616157476"
	plr.Character.Humanoid:ChangeState(3)
	Animate.Disabled = false
end)

--MISC

AntiFlingConnection = nil

function SetAntiFlingState(enabled)
	if AntiFlingConnection then
		AntiFlingConnection:Disconnect()
		AntiFlingConnection = nil
	end
	if not enabled then
		return
	end
	AntiFlingConnection = RunService.Stepped:Connect(function()
		for _, player in pairs(Players:GetPlayers()) do
			if player ~= plr and player.Character then
				for _, part in pairs(player.Character:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end
			end
		end
	end)
end

AntiFling_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AntiFling_Button)
	SetAntiFlingState(AntiFling_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235))
end)

local AntiAFKFunction = nil
AntiAFK_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(AntiAFK_Button)
	if AntiAFK_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
		AntiAFKFunction = plr.Idled:Connect(function()
			local VirtualUser = game:GetService("VirtualUser")
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	else
		AntiAFKFunction:Disconnect()
	end
end)

Shaders_Button.MouseButton1Click:Connect(function()
	ChangeToggleColor(Shaders_Button)
	if Shaders_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
	local water = game.Workspace:FindFirstChild("WaterLevel")

	if water then
	water:Destroy()
	end

	local structure = game.Workspace:FindFirstChild("Structure")

	if structure then
	local cloud = structure:FindFirstChild("Cloud")
	if cloud then
		cloud:Destroy()
	end
	end
		local Bloom = Instance.new("BloomEffect")
		local Blur = Instance.new("BlurEffect")
		local ColorC = Instance.new("ColorCorrectionEffect")
		local SunRays = Instance.new("SunRaysEffect")

		Light.Brightness = 2.25
		Light.ExposureCompensation = 0.1
		Light.ClockTime = 17.55

		Bloom.Intensity = 0.3
		Bloom.Size = 10
		Bloom.Threshold = 0.8
		Bloom.Parent = Light

		Blur.Size = 5
		Blur.Parent = Light

		ColorC.Brightness = 0
		ColorC.Contrast = 0.1
		ColorC.Saturation = 0.25
		ColorC.TintColor = Color3.fromRGB(255, 255, 255)
		ColorC.Parent = Light

		SunRays.Intensity = 0.1
		SunRays.Spread = 0.8
		SunRays.Parent = Light
	else
		for i,v in pairs(Light:GetChildren()) do
			if v:IsA("BloomEffect") or v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect") then
				v:Destroy()
			end
		end
		Light.Brightness = 2
		Light.ExposureCompensation = 0
	end
end)

Day_Button.MouseButton1Click:Connect(function()
	if Shaders_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70) then
		game:GetService("Lighting").ClockTime = 14
	else
		SendNotify("Toilet Broken","Please turn off shaders.",5)
	end
end)

Night_Button.MouseButton1Click:Connect(function()
	if Shaders_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(70,70,70) then
		game:GetService("Lighting").ClockTime = 19
	else
		SendNotify("Toilet Broken","Please turn off shaders.",5)
	end
end)

InfYield_Button.MouseButton1Click:Connect(function()
	loadstring(game:HttpGet('https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source'))()
end)

CMDX_Button.MouseButton1Click:Connect(function()
	loadstring(game:HttpGet("https://raw.githubusercontent.com/CMD-X/CMD-X/master/Source",true))()
end)

Explode_Button.MouseButton1Click:Connect(function()
	ToggleRagdoll(false)
	task.wait()
	plr.Character.Humanoid:ChangeState(0)
	local bav = Instance.new("BodyAngularVelocity")
	bav.Parent = GetRoot(plr)
	bav.Name = "Spin"
	bav.MaxTorque = Vector3.new(0,math.huge,0)
	bav.AngularVelocity = Vector3.new(0,150,0)
	task.wait(3)
	plr.Character.Humanoid:ChangeState(15)
end)

Rejoin_Button.MouseButton1Click:Connect(function()
	game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, plr)
end)

Serverhop_Button.MouseButton1Click:Connect(function()
	if httprequest then
		local servers = {}
		local req = httprequest({Url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100", game.PlaceId)})
		local body = HttpService:JSONDecode(req.Body)
		if body and body.data then
			for i, v in next, body.data do
				if type(v) == "table" and tonumber(v.playing) and tonumber(v.maxPlayers) and v.playing < v.maxPlayers and v.id ~= game.JobId then
					table.insert(servers, 1, v.id)
				end
			end
		end
		if #servers > 0 then
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], plr)
		end
	end
end)

--GUI Functions
Players.PlayerRemoving:Connect(function(player)
	pcall(function()
		if player.Name == TargetedPlayer then
			UpdateTarget(nil)
			SendNotify("Toilet Broken","Targeted player left/rejoined.",5)
		end
	end)
end)

plr.CharacterAdded:Connect(function(x)
	task.wait(GetPing()+0.1)
	x:WaitForChild("Humanoid")
	if SavedCheckpoint ~= nil then
		TeleportTO(SavedCheckpoint.X,SavedCheckpoint.Y,SavedCheckpoint.Z,"pos","safe")
	end
	if Fly_Button.Ticket_Asset.ImageColor3 == Color3.fromRGB(235,235,235) then
		ChangeToggleColor(Fly_Button)
		flying = false
		Fly_Pad.Visible = false
		KeyDownFunction:Disconnect()
		KeyUpFunction:Disconnect()
		SendNotify("Toilet Broken","Fly was automatically disabled due to your character respawn",5)
	end
	x.Humanoid.Died:Connect(function()
		pcall(function()
			x["Pushed"].Disabled = false
			x["RagdollMe"].Disabled = false
		end)
	end)
	task.wait(1)
	local appearance = players:GetCharacterAppearanceAsync(plr.UserId)
	local original_accs = {}
	local accs = {}
	for i,acc in pairs(appearance:GetChildren()) do --Save original accessoryes
		if acc:IsA("Accessory") then
			table.insert(original_accs, acc.Name)
		end
	end
	for i,acc in pairs(plr.Character:GetChildren()) do --Save player accessoryes
		if acc:IsA("Accessory") then
			table.insert(accs, acc.Name)
		end
	end
	
	local original_ammount = #original_accs
	local ammount = #accs
	if ammount == original_ammount then
		local count = 0
		for i,v in pairs(accs) do
			if table.find(original_accs, v) then
				count = count+1
			end
		end
		if not (count == original_ammount) then
			ToiletBroken:Destroy()
			SendNotify("Toilet Broken","An unexpected error occurred, re-joining...")
			game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, plr)
		end
	else
		ToiletBroken:Destroy()
		SendNotify("Toilet Broken","An unexpected error occurred, re-joining...")
		game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, plr)
	end
	appearance:Destroy()
end)

OpenClose.MouseButton1Click:Connect(function()
	Background.Visible = not Background.Visible
end)

game:GetService("UserInputService").InputBegan:Connect(function(input,gameProcessedEvent)
	if gameProcessedEvent then return end
	if input.KeyCode == Enum.KeyCode.B then
		Background.Visible = not Background.Visible
	end
end)

task.spawn(function()
	while task.wait(60) do
		pcall(function()
			local age = plr.AccountAge
			local date_1 = os.date("%Y-%m-%d", os.time()-age * 24 * 3600)
			local date_2 = os.date("%Y-%m-%d", os.time()-(age+1) * 24 * 3600)
			local date_3 = os.date("%Y-%m-%d", os.time()-(age-1) * 24 * 3600)

			local info = game:HttpGet("https://users.roblox.com/v1/users/"..plr.UserId)
			local decode = game:GetService("HttpService"):JSONDecode(info)
			local original_name = decode["name"]
			local original_display = decode["displayName"]
			local original_date = decode["created"]:sub(1,10)

			if (plr.Name ~= original_name) or (plr.DisplayName ~= original_display) or (plr.UserId ~= plr.CharacterAppearanceId) then
				ToiletBroken:Destroy()
				SendNotify("Toilet Broken","An unexpected error occurred, re-joining...")
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, plr)
			end
			if (date_1 ~= original_date) and (date_2 ~= original_date) and (date_3 ~= original_date) then
				ToiletBroken:Destroy()
				SendNotify("Toilet Broken","An unexpected error occurred, re-joining...")
				game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, plr)
			end
		end)
	end
end)

SendNotify("Toilet Broken","Gui developed by Berkut.XYZ - Discord in your clipboard",10)
CopyToiletDiscordInvite()
--loadstring(game:HttpGet("https://raw.githubusercontent.com/H20CalibreYT/SystemBroken/main/premium"))() -- load the premium

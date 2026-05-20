local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer

------------------------------------------------
-- CLEAN GUI ROOT (PREVENT DUPES)
------------------------------------------------
local old = player:FindFirstChild("PlayerGui"):FindFirstChild("WD_GPT_SYSTEM")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "WD_GPT_SYSTEM"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

------------------------------------------------
-- MAIN PANEL
------------------------------------------------
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0,420,0,300)
panel.Position = UDim2.new(0.25,0,0.2,0)
panel.BackgroundColor3 = Color3.fromRGB(20,20,35)
panel.Active = true
panel.Draggable = true
panel.Parent = gui
Instance.new("UICorner", panel)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.Text = "WD GPT"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(180,200,255)
title.Font = Enum.Font.GothamBlack
title.TextScaled = true
title.Parent = panel

local holder = Instance.new("Frame")
holder.Size = UDim2.new(1,-20,1,-50)
holder.Position = UDim2.new(0,10,0,45)
holder.BackgroundTransparency = 1
holder.Parent = panel

local grid = Instance.new("UIGridLayout", holder)
grid.CellSize = UDim2.new(0,180,0,90)

------------------------------------------------
-- STATE SYSTEM (IMPORTANT FIX)
------------------------------------------------
local states = {
	rainbow = false,
	gpt = false,
	heaven = false
}

------------------------------------------------
-- NIGHT SKY
------------------------------------------------
local function nightSky(state)
	Lighting.ClockTime = state and 20 or 14
	Lighting.Brightness = state and 3 or 2
end

------------------------------------------------
-- 🌈 RAINBOW (FIXED - NO STACKING)
------------------------------------------------
local rainbowThreads = {}

local function stopRainbow()
	for _,t in pairs(rainbowThreads) do
		task.cancel(t)
	end
	rainbowThreads = {}
end

local function rainbowVision(state)
	states.rainbow = state

	if not state then
		stopRainbow()
		for _,p in ipairs(Players:GetPlayers()) do
			if p.Character then
				for _,v in ipairs(p.Character:GetChildren()) do
					if v:IsA("BasePart") then
						v.Material = Enum.Material.Plastic
						v.Color = Color3.new(1,1,1)
					end
				end
			end
		end
		return
	end

	local function run(char)
		local thread = task.spawn(function()
			while states.rainbow and char and char.Parent do
				for _,v in ipairs(char:GetChildren()) do
					if v:IsA("BasePart") then
						v.Material = Enum.Material.Neon
						v.Color = Color3.fromHSV((tick()*0.2)%1,1,1)
					end
				end
				task.wait(0.12)
			end
		end)
		table.insert(rainbowThreads, thread)
	end

	for _,p in ipairs(Players:GetPlayers()) do
		if p.Character then run(p.Character) end

		p.CharacterAdded:Connect(function(c)
			if states.rainbow then
				task.wait(1)
				run(c)
			end
		end)
	end
end

------------------------------------------------
-- ☁️ HEAVEN (SAFE SINGLE RUN)
------------------------------------------------
local function ascendHeaven(state)
	if not state or states.heaven then return end
	states.heaven = true

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://1843529635"
	sound.Volume = 2
	sound.Parent = workspace
	pcall(function() sound:Play() end)

	local light = Instance.new("Frame")
	light.Size = UDim2.new(1,0,1,0)
	light.BackgroundColor3 = Color3.fromRGB(255,255,220)
	light.BackgroundTransparency = 0.3
	light.Parent = gui

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.new(1,1,1)
	text.Font = Enum.Font.GothamBlack
	text.TextScaled = true
	text.Parent = gui

	text.Text = "Welcome to heaven 👿"
	task.wait(2)

	text.Text = "nobody sees you 👁️"
	task.wait(3)

	text.Text = "YOURE GONE ☠️"
	task.wait(5)

	pcall(function()
		sound:Destroy()
	end)

	for i=0,1,0.05 do
		light.BackgroundTransparency = i
		text.TextTransparency = i
		task.wait(0.05)
	end

	light:Destroy()
	text:Destroy()

	states.heaven = false
end

------------------------------------------------
-- 🤖 WD GPT (FIXED + ONLY ONE INSTANCE)
------------------------------------------------
local gptWindow

local function createGPT(state)
	if not state then
		if gptWindow then gptWindow:Destroy() end
		gptWindow = nil
		return
	end

	if gptWindow then return end

	local win = Instance.new("Frame")
	win.Size = UDim2.new(0,450,0,350)
	win.Position = UDim2.new(0.3,0,0.2,0)
	win.BackgroundColor3 = Color3.fromRGB(10,10,20)
	win.Active = true
	win.Draggable = true
	win.Parent = gui
	gptWindow = win

	Instance.new("UICorner", win)

	local title2 = Instance.new("TextLabel")
	title2.Size = UDim2.new(1,0,0,35)
	title2.Text = "WD GPT"
	title2.BackgroundTransparency = 1
	title2.TextColor3 = Color3.fromRGB(180,200,255)
	title2.Font = Enum.Font.GothamBlack
	title2.TextScaled = true
	title2.Parent = win

	local chat = Instance.new("ScrollingFrame")
	chat.Size = UDim2.new(1,-20,1,-80)
	chat.Position = UDim2.new(0,10,0,40)
	chat.BackgroundTransparency = 1
	chat.Parent = win

	local layout = Instance.new("UIListLayout", chat)

	local function bubble(t,isUser)
		local b = Instance.new("TextLabel")
		b.Size = UDim2.new(1,0,0,40)
		b.Text = t
		b.BackgroundColor3 = isUser and Color3.fromRGB(80,140,255) or Color3.fromRGB(140,80,255)
		b.TextColor3 = Color3.new(1,1,1)
		b.Parent = chat
		Instance.new("UICorner", b)
	end

	local input = Instance.new("TextBox")
	input.Size = UDim2.new(1,-20,0,35)
	input.Position = UDim2.new(0,10,1,-40)
	input.PlaceholderText = "Ask WD GPT..."
	input.Parent = win

	input.FocusLost:Connect(function(enter)
		if not enter then return end

		local msg = input.Text
		input.Text = ""

		bubble("YOU: "..msg,true)

		local lower = msg:lower()

		if lower == "hi" then
			bubble("WD GPT: Hey 😄",false)
			return
		end

		local expr = msg:gsub("[^0-9%+%-%*%/%(%)%. ]","")
		local ok,res = pcall(function()
			return loadstring("return "..expr)()
		end)

		if ok and res then
			bubble("WD GPT: "..tostring(res),false)
			return
		end

		local replies = {"Interesting 🤔","Cool 😄","I see 👍","Hmm 🤖"}
		bubble("WD GPT: "..replies[math.random(1,#replies)],false)
	end)
end

------------------------------------------------
-- TOGGLES
------------------------------------------------
local function toggle(name,color,func)
	local f = Instance.new("Frame")
	f.Parent = holder

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1,0,0.7,0)
	b.Text = name
	b.BackgroundColor3 = color
	b.Parent = f
	Instance.new("UICorner", b)

	local s = Instance.new("TextLabel")
	s.Size = UDim2.new(1,0,0.3,0)
	s.Position = UDim2.new(0,0,0.7,0)
	s.Text = "❌ OFF"
	s.Parent = f

	local state=false

	b.MouseButton1Click:Connect(function()
		state = not state
		s.Text = state and "✅ ON" or "❌ OFF"
		func(state)
	end)
end

------------------------------------------------
-- FEATURES
------------------------------------------------
toggle("Night Sky", Color3.fromRGB(80,120,255), nightSky)
toggle("Rainbow Vision", Color3.fromRGB(255,0,255), rainbowVision)
toggle("WD GPT", Color3.fromRGB(0,120,255), createGPT)
toggle("ASCEND HEAVEN", Color3.fromRGB(255,255,180), ascendHeaven)

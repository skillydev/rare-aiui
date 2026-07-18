--[[
	RARE UI LIBRARY  —  v1.0.0 AI Generated
	A single-file, dependency-free Roblox UI library with a dark neon-purple
	aesthetic. Designed for script hubs / executor menus but works anywhere
	a LocalScript can run.

	QUICK START
	-----------
	local Rare = loadstring(game:HttpGet("PATH_TO_THIS_FILE"))()

	local Window = Rare:CreateWindow({ Name = "Rare", SubTitle = "Script Hub" })
	local Tab1 = Window:CreateTab("Main", "home")

	Tab1:AddButton({ Name = "Print Hello", Callback = function() print("hi") end })

	Tab1:AddToggle({
		Name = "Auto Farm", Default = false, Flag = "AutoFarm",
		Callback = function(value) print("AutoFarm:", value) end,
	})

	Tab1:AddSlider({
		Name = "Walk Speed", Min = 16, Max = 200, Increment = 1, Default = 16,
		Flag = "WalkSpeed", Callback = function(value) print(value) end,
	})

	Tab1:AddDropdown({
		Name = "Target", Options = { "Nearest", "Lowest HP", "Strongest" },
		Default = "Nearest", Flag = "Target",
		Callback = function(value) print(value) end,
	})

	Tab1:AddColorPicker({
		Name = "ESP Color", Default = Color3.fromRGB(155, 60, 255), Flag = "ESPColor",
		Callback = function(color) print(color) end,
	})

	Tab1:AddTextbox({
		Name = "Webhook", PlaceholderText = "Paste URL...",
		Callback = function(text) print(text) end,
	})

	Tab1:AddKeybind({
		Name = "Toggle UI", Default = Enum.KeyCode.RightControl,
		Callback = function() print("keybind fired") end,
	})

	Tab1:AddLabel("This is a label")
	Tab1:AddSection("Section Header")

	Rare:Notify({ Title = "Rare", Content = "Loaded successfully", Duration = 4 })

	See README.md in this repo for the full API reference.
--]]

local Rare = {}
Rare.__index = Rare
Rare.Flags = {}
Rare.Options = {}
Rare._Windows = {}

------------------------------------------------------------------
-- SERVICES
------------------------------------------------------------------
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------------
-- THEME
------------------------------------------------------------------
Rare.Theme = {
	Background   = Color3.fromRGB(10, 8, 16),
	Sidebar      = Color3.fromRGB(13, 10, 20),
	Topbar       = Color3.fromRGB(12, 9, 18),
	Element      = Color3.fromRGB(19, 15, 28),
	ElementHover = Color3.fromRGB(27, 20, 40),
	Stroke       = Color3.fromRGB(60, 40, 90),
	Accent       = Color3.fromRGB(155, 60, 255),
	AccentLight  = Color3.fromRGB(196, 130, 255),
	Text         = Color3.fromRGB(235, 230, 245),
	SubText      = Color3.fromRGB(150, 140, 170),
	Success      = Color3.fromRGB(90, 220, 140),
	Error        = Color3.fromRGB(255, 85, 100),
	Font         = Enum.Font.GothamBold,
	FontMedium   = Enum.Font.GothamMedium,
	FontRegular  = Enum.Font.Gotham,
}

------------------------------------------------------------------
-- UTILITIES
------------------------------------------------------------------
local function Create(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			inst[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function Tween(obj, props, time, style, dir)
	local tw = TweenService:Create(
		obj,
		TweenInfo.new(time or 0.22, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function Corner(radius)
	return Create("UICorner", { CornerRadius = UDim.new(0, radius or 8) })
end

local function Stroke(color, thickness, transparency)
	return Create("UIStroke", {
		Color = color or Rare.Theme.Stroke,
		Thickness = thickness or 1,
		Transparency = transparency or 0.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function Gradient(rotation, colorSeq, transSeq)
	return Create("UIGradient", {
		Rotation = rotation or 90,
		Color = colorSeq or ColorSequence.new(Rare.Theme.Accent, Rare.Theme.AccentLight),
		Transparency = transSeq,
	})
end

local function Padding(l, t, r, b)
	return Create("UIPadding", {
		PaddingLeft = UDim.new(0, l or 0),
		PaddingTop = UDim.new(0, t or l or 0),
		PaddingRight = UDim.new(0, r or l or 0),
		PaddingBottom = UDim.new(0, b or t or l or 0),
	})
end

local function MakeDraggable(dragHandle, targetFrame)
	local dragging, dragStart, startPos, dragInput

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

local function GetGuiParent()
	local container
	pcall(function()
		if gethui then
			container = gethui()
		end
	end)
	if not container then
		local ok = pcall(function() container = CoreGui end)
		if not ok or not container then
			container = LocalPlayer:WaitForChild("PlayerGui")
		end
	end
	return container
end

local function ProtectGui(screenGui)
	pcall(function()
		if syn and syn.protect_gui then
			syn.protect_gui(screenGui)
		elseif protectgui then
			protectgui(screenGui)
		end
	end)
end

------------------------------------------------------------------
-- NOTIFICATIONS
------------------------------------------------------------------
local NotifyHolder

local function EnsureNotifyHolder(screenGui)
	if NotifyHolder and NotifyHolder.Parent then return NotifyHolder end
	NotifyHolder = Create("Frame", {
		Name = "Notifications",
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.new(0, 300, 1, -32),
		Parent = screenGui,
	}, {
		Create("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	return NotifyHolder
end

function Rare:Notify(config)
	config = config or {}
	local screenGui = self._ScreenGui
	if not screenGui then return end
	local holder = EnsureNotifyHolder(screenGui)

	local Title = config.Title or "Notification"
	local Content = config.Content or ""
	local Duration = config.Duration or 4

	local card = Create("Frame", {
		BackgroundColor3 = Rare.Theme.Element,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Parent = holder,
	}, {
		Corner(10),
		Stroke(Rare.Theme.Accent, 1, 0.4),
		Padding(12, 10, 12, 10),
	})

	local bar = Create("Frame", {
		BackgroundColor3 = Rare.Theme.Accent,
		Size = UDim2.new(0, 3, 1, -20),
		Position = UDim2.new(0, 0, 0, 10),
		Parent = card,
	}, { Corner(2) })

	local titleLabel = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -12, 0, 18),
		Font = Rare.Theme.Font,
		Text = Title,
		TextColor3 = Rare.Theme.Text,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local contentLabel = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 20),
		Size = UDim2.new(1, -12, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Font = Rare.Theme.FontRegular,
		Text = Content,
		TextColor3 = Rare.Theme.SubText,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = card,
	})

	card.BackgroundTransparency = 1
	for _, d in ipairs(card:GetDescendants()) do
		if d:IsA("UIStroke") then d.Transparency = 1 end
	end

	Tween(card, { BackgroundTransparency = 0 }, 0.25)
	Tween(card:FindFirstChildOfClass("UIStroke"), { Transparency = 0.4 }, 0.25)

	task.delay(Duration, function()
		if not card or not card.Parent then return end
		Tween(card, { BackgroundTransparency = 1 }, 0.25)
		Tween(titleLabel, { TextTransparency = 1 }, 0.2)
		Tween(contentLabel, { TextTransparency = 1 }, 0.2)
		Tween(bar, { BackgroundTransparency = 1 }, 0.2)
		task.wait(0.3)
		card:Destroy()
	end)
end

------------------------------------------------------------------
-- WINDOW
------------------------------------------------------------------
function Rare:CreateWindow(config)
	config = config or {}
	local WindowName = config.Name or "Rare"
	local SubTitle = config.SubTitle or "Script Hub"
	local WinSize = config.Size or UDim2.fromOffset(580, 420)
	local ToggleKey = config.ToggleKey or Enum.KeyCode.RightControl

	local Window = setmetatable({}, Rare)
	Window.Tabs = {}
	Window._TabButtons = {}
	Window._CurrentTab = nil

	local guid = "Rare"
	pcall(function() guid = "Rare_" .. HttpService:GenerateGUID(false) end)

	local ScreenGui = Create("ScreenGui", {
		Name = guid,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		IgnoreGuiInset = true,
	})
	ScreenGui.Parent = GetGuiParent()
	ProtectGui(ScreenGui)
	Window._ScreenGui = ScreenGui
	self._ScreenGui = ScreenGui

	local Main = Create("Frame", {
		Name = "Main",
		BackgroundColor3 = Rare.Theme.Background,
		Position = UDim2.new(0.5, -WinSize.X.Offset / 2, 0.5, -WinSize.Y.Offset / 2),
		Size = WinSize,
		ClipsDescendants = true,
		Parent = ScreenGui,
	}, {
		Corner(12),
		Stroke(Rare.Theme.Stroke, 1, 0.35),
	})
	Window.Main = Main

	Create("Frame", {
		BackgroundColor3 = Rare.Theme.Accent,
		BackgroundTransparency = 0.3,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2),
		Parent = Main,
	}, { Gradient(0, ColorSequence.new(Rare.Theme.Accent, Color3.fromRGB(30, 20, 45))) })

	local Topbar = Create("Frame", {
		Name = "Topbar",
		BackgroundColor3 = Rare.Theme.Topbar,
		Size = UDim2.new(1, 0, 0, 46),
		Position = UDim2.new(0, 0, 0, 2),
		Parent = Main,
	}, {
		Create("Frame", {
			BackgroundColor3 = Rare.Theme.Stroke,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, -1),
		}),
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 5),
		Size = UDim2.new(0, 300, 0, 20),
		Font = Rare.Theme.Font,
		Text = WindowName,
		TextColor3 = Rare.Theme.Text,
		TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Topbar,
	})
	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 16, 0, 23),
		Size = UDim2.new(0, 300, 0, 16),
		Font = Rare.Theme.FontRegular,
		Text = SubTitle,
		TextColor3 = Rare.Theme.SubText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = Topbar,
	})

	local CloseBtn = Create("TextButton", {
		BackgroundColor3 = Rare.Theme.Element,
		Position = UDim2.new(1, -34, 0, 11),
		Size = UDim2.new(0, 24, 0, 24),
		Text = "×",
		TextColor3 = Rare.Theme.SubText,
		Font = Rare.Theme.Font,
		TextSize = 16,
		AutoButtonColor = false,
		Parent = Topbar,
	}, { Corner(6) })

	local MinBtn = Create("TextButton", {
		BackgroundColor3 = Rare.Theme.Element,
		Position = UDim2.new(1, -64, 0, 11),
		Size = UDim2.new(0, 24, 0, 24),
		Text = "—",
		TextColor3 = Rare.Theme.SubText,
		Font = Rare.Theme.Font,
		TextSize = 14,
		AutoButtonColor = false,
		Parent = Topbar,
	}, { Corner(6) })

	CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, { BackgroundColor3 = Rare.Theme.Error }, 0.15) end)
	CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, { BackgroundColor3 = Rare.Theme.Element }, 0.15) end)
	MinBtn.MouseEnter:Connect(function() Tween(MinBtn, { BackgroundColor3 = Rare.Theme.ElementHover }, 0.15) end)
	MinBtn.MouseLeave:Connect(function() Tween(MinBtn, { BackgroundColor3 = Rare.Theme.Element }, 0.15) end)

	CloseBtn.MouseButton1Click:Connect(function()
		Main.Visible = false
	end)

	local minimized = false
	local fullSize = WinSize
	MinBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		if minimized then
			Tween(Main, { Size = UDim2.new(0, fullSize.X.Offset, 0, 46) }, 0.28)
		else
			Tween(Main, { Size = fullSize }, 0.28)
		end
	end)

	MakeDraggable(Topbar, Main)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == ToggleKey then
			Main.Visible = not Main.Visible
		end
	end)

	local Sidebar = Create("Frame", {
		Name = "Sidebar",
		BackgroundColor3 = Rare.Theme.Sidebar,
		Position = UDim2.new(0, 0, 0, 48),
		Size = UDim2.new(0, 150, 1, -48),
		Parent = Main,
	}, {
		Create("Frame", {
			BackgroundColor3 = Rare.Theme.Stroke,
			BackgroundTransparency = 0.5,
			BorderSizePixel = 0,
			Size = UDim2.new(0, 1, 1, 0),
			Position = UDim2.new(1, -1, 0, 0),
		}),
	})

	local TabList = Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, -8),
		Position = UDim2.new(0, 0, 0, 8),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticCanvasSize.Y,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Rare.Theme.Accent,
		BorderSizePixel = 0,
		Parent = Sidebar,
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		Padding(8),
	})
	Window._TabList = TabList

	local ContentArea = Create("Frame", {
		Name = "Content",
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 150, 0, 48),
		Size = UDim2.new(1, -150, 1, -48),
		Parent = Main,
	})
	Window._ContentArea = ContentArea

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 1, -18),
		Font = Rare.Theme.FontRegular,
		Text = "RARE",
		TextColor3 = Rare.Theme.Stroke,
		TextTransparency = 0.3,
		TextSize = 10,
		Parent = Sidebar,
	})

	table.insert(Rare._Windows, Window)
	return Window
end

------------------------------------------------------------------
-- TABS
------------------------------------------------------------------
local Tab = {}
Tab.__index = Tab

function Rare_CreateTab(Window, Name, Icon)
	local isFirst = (#Window.Tabs == 0)

	local TabButton = Create("TextButton", {
		BackgroundColor3 = Rare.Theme.Element,
		BackgroundTransparency = isFirst and 0 or 1,
		Size = UDim2.new(1, 0, 0, 34),
		Text = "",
		AutoButtonColor = false,
		Parent = Window._TabList,
	}, { Corner(7) })

	Create("TextLabel", {
		Name = "Indicator",
		BackgroundColor3 = Rare.Theme.Accent,
		BackgroundTransparency = isFirst and 0 or 1,
		Size = UDim2.new(0, 3, 0, 16),
		Position = UDim2.new(0, 0, 0.5, -8),
		Text = "",
		Parent = TabButton,
	}, { Corner(2) })

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -16, 1, 0),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = isFirst and Rare.Theme.Text or Rare.Theme.SubText,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = TabButton,
	})

	local Page = Create("ScrollingFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticCanvasSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Rare.Theme.Accent,
		BorderSizePixel = 0,
		Visible = isFirst,
		Parent = Window._ContentArea,
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		Padding(16),
	})

	local TabObj = setmetatable({}, Tab)
	TabObj.Name = Name
	TabObj.Page = Page
	TabObj.Button = TabButton
	TabObj.Window = Window

	TabButton.MouseButton1Click:Connect(function()
		if Window._CurrentTab == TabObj then return end
		for _, t in ipairs(Window.Tabs) do
			local lbl = t.Button:FindFirstChildOfClass("TextLabel")
			Tween(t.Button, { BackgroundTransparency = 1 }, 0.18)
			Tween(t.Button.Indicator, { BackgroundTransparency = 1 }, 0.18)
			if lbl then Tween(lbl, { TextColor3 = Rare.Theme.SubText }, 0.18) end
			t.Page.Visible = false
		end
		Window._CurrentTab = TabObj
		Page.Visible = true
		Tween(TabButton, { BackgroundTransparency = 0 }, 0.18)
		Tween(TabButton.Indicator, { BackgroundTransparency = 0 }, 0.18)
		local myLbl = TabButton:FindFirstChildOfClass("TextLabel")
		if myLbl then Tween(myLbl, { TextColor3 = Rare.Theme.Text }, 0.18) end
	end)

	TabButton.MouseEnter:Connect(function()
		if Window._CurrentTab ~= TabObj then
			Tween(TabButton, { BackgroundTransparency = 0.6 }, 0.15)
		end
	end)
	TabButton.MouseLeave:Connect(function()
		if Window._CurrentTab ~= TabObj then
			Tween(TabButton, { BackgroundTransparency = 1 }, 0.15)
		end
	end)

	if isFirst then
		Window._CurrentTab = TabObj
	end

	table.insert(Window.Tabs, TabObj)
	return TabObj
end

function Rare:CreateTab(Name, Icon)
	return Rare_CreateTab(self, Name, Icon)
end

------------------------------------------------------------------
-- ELEMENT: BASE CARD HELPER
------------------------------------------------------------------
local function BaseCard(parent, height)
	return Create("Frame", {
		BackgroundColor3 = Rare.Theme.Element,
		Size = UDim2.new(1, 0, 0, height or 38),
		AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		Parent = parent,
	}, {
		Corner(8),
		Stroke(Rare.Theme.Stroke, 1, 0.6),
	})
end

------------------------------------------------------------------
-- ELEMENT: LABEL
------------------------------------------------------------------
function Tab:AddLabel(text)
	local card = BaseCard(self.Page, nil)
	card.BackgroundTransparency = 0.3
	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -24, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 12, 0, 8),
		Font = Rare.Theme.FontRegular,
		Text = text,
		TextColor3 = Rare.Theme.SubText,
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})
	Padding(0, 0, 0, 8).Parent = card
	local obj = { Instance = card }
	function obj:Set(newText)
		local lbl = card:FindFirstChildOfClass("TextLabel")
		if lbl then lbl.Text = newText end
	end
	return obj
end

------------------------------------------------------------------
-- ELEMENT: SECTION / DIVIDER
------------------------------------------------------------------
function Tab:AddSection(text)
	local holder = Create("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 26),
		Parent = self.Page,
	})
	Create("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		Position = UDim2.new(0, 0, 0, 0),
		Font = Rare.Theme.Font,
		Text = string.upper(text or "SECTION"),
		TextColor3 = Rare.Theme.AccentLight,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = holder,
	})
	Create("Frame", {
		BackgroundColor3 = Rare.Theme.Stroke,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 0, 22),
		Parent = holder,
	})
	return holder
end

------------------------------------------------------------------
-- ELEMENT: BUTTON
------------------------------------------------------------------
function Tab:AddButton(config)
	config = config or {}
	local Name = config.Name or "Button"
	local Callback = config.Callback or function() end

	local card = BaseCard(self.Page, 38)
	local btn = Create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})
	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -50, 1, 0),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})
	local arrow = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -30, 0, 0),
		Size = UDim2.new(0, 20, 1, 0),
		Font = Rare.Theme.Font,
		Text = "❯",
		TextColor3 = Rare.Theme.Accent,
		TextSize = 13,
		Parent = card,
	})

	btn.MouseEnter:Connect(function()
		Tween(card, { BackgroundColor3 = Rare.Theme.ElementHover }, 0.15)
		Tween(arrow, { Position = UDim2.new(1, -26, 0, 0) }, 0.15)
	end)
	btn.MouseLeave:Connect(function()
		Tween(card, { BackgroundColor3 = Rare.Theme.Element }, 0.15)
		Tween(arrow, { Position = UDim2.new(1, -30, 0, 0) }, 0.15)
	end)
	btn.MouseButton1Click:Connect(function()
		Tween(card, { BackgroundColor3 = Rare.Theme.Accent }, 0.08)
		task.wait(0.08)
		Tween(card, { BackgroundColor3 = Rare.Theme.ElementHover }, 0.15)
		local ok, err = pcall(Callback)
		if not ok then warn("[Rare] Button callback error: " .. tostring(err)) end
	end)

	return { Instance = card }
end

------------------------------------------------------------------
-- ELEMENT: TOGGLE
------------------------------------------------------------------
function Tab:AddToggle(config)
	config = config or {}
	local Name = config.Name or "Toggle"
	local Default = config.Default or false
	local Flag = config.Flag
	local Callback = config.Callback or function() end

	local card = BaseCard(self.Page, 38)
	local btn = Create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})
	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -60, 1, 0),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local track = Create("Frame", {
		BackgroundColor3 = Default and Rare.Theme.Accent or Color3.fromRGB(40, 34, 52),
		Position = UDim2.new(1, -44, 0.5, -9),
		Size = UDim2.new(0, 32, 0, 18),
		Parent = card,
	}, { Corner(9) })

	local knob = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Position = Default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
		Size = UDim2.new(0, 14, 0, 14),
		Parent = track,
	}, { Corner(7) })

	local state = Default

	local Toggle = { Instance = card }
	function Toggle:Set(value)
		state = value
		Tween(track, { BackgroundColor3 = state and Rare.Theme.Accent or Color3.fromRGB(40, 34, 52) }, 0.18)
		Tween(knob, { Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7) }, 0.18)
		if Flag then Rare.Flags[Flag] = state end
		local ok, err = pcall(Callback, state)
		if not ok then warn("[Rare] Toggle callback error: " .. tostring(err)) end
	end
	function Toggle:Get()
		return state
	end

	btn.MouseButton1Click:Connect(function()
		Toggle:Set(not state)
	end)
	btn.MouseEnter:Connect(function() Tween(card, { BackgroundColor3 = Rare.Theme.ElementHover }, 0.15) end)
	btn.MouseLeave:Connect(function() Tween(card, { BackgroundColor3 = Rare.Theme.Element }, 0.15) end)

	if Flag then
		Rare.Flags[Flag] = state
		Rare.Options[Flag] = Toggle
	end
	if Default then
		local ok, err = pcall(Callback, state)
		if not ok then warn("[Rare] Toggle init callback error: " .. tostring(err)) end
	end

	return Toggle
end

------------------------------------------------------------------
-- ELEMENT: SLIDER
------------------------------------------------------------------
function Tab:AddSlider(config)
	config = config or {}
	local Name = config.Name or "Slider"
	local Min = config.Min or 0
	local Max = config.Max or 100
	local Increment = config.Increment or 1
	local Default = config.Default or Min
	local Flag = config.Flag
	local Callback = config.Callback or function() end

	local card = BaseCard(self.Page, 46)

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 6),
		Size = UDim2.new(1, -80, 0, 16),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local valueLabel = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -66, 0, 6),
		Size = UDim2.new(0, 54, 0, 16),
		Font = Rare.Theme.FontMedium,
		Text = tostring(Default),
		TextColor3 = Rare.Theme.AccentLight,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = card,
	})

	local barBg = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(40, 34, 52),
		Position = UDim2.new(0, 12, 0, 30),
		Size = UDim2.new(1, -24, 0, 6),
		Parent = card,
	}, { Corner(3) })

	local fraction = (Default - Min) / math.max(Max - Min, 1e-6)
	local barFill = Create("Frame", {
		BackgroundColor3 = Rare.Theme.Accent,
		Size = UDim2.new(fraction, 0, 1, 0),
		Parent = barBg,
	}, { Corner(3), Gradient(0, ColorSequence.new(Rare.Theme.Accent, Rare.Theme.AccentLight)) })

	local knob = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(fraction, 0, 0.5, 0),
		Size = UDim2.new(0, 12, 0, 12),
		Parent = barBg,
	}, { Corner(6), Stroke(Rare.Theme.Accent, 2, 0) })

	local value = Default
	local dragging = false

	local function round(n, inc)
		return math.clamp(math.floor((n / inc) + 0.5) * inc, Min, Max)
	end

	local Slider = { Instance = card }
	function Slider:Set(newValue)
		value = round(newValue, Increment)
		local frac = (value - Min) / math.max(Max - Min, 1e-6)
		Tween(barFill, { Size = UDim2.new(frac, 0, 1, 0) }, 0.08)
		Tween(knob, { Position = UDim2.new(frac, 0, 0.5, 0) }, 0.08)
		valueLabel.Text = tostring(value)
		if Flag then Rare.Flags[Flag] = value end
		local ok, err = pcall(Callback, value)
		if not ok then warn("[Rare] Slider callback error: " .. tostring(err)) end
	end
	function Slider:Get()
		return value
	end

	local function updateFromInput(inputPos)
		local rel = (inputPos.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X
		rel = math.clamp(rel, 0, 1)
		Slider:Set(Min + rel * (Max - Min))
	end

	barBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateFromInput(input.Position)
		end
	end)
	barBg.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position)
		end
	end)

	if Flag then
		Rare.Flags[Flag] = value
		Rare.Options[Flag] = Slider
	end

	return Slider
end

------------------------------------------------------------------
-- ELEMENT: TEXTBOX
------------------------------------------------------------------
function Tab:AddTextbox(config)
	config = config or {}
	local Name = config.Name or "Textbox"
	local Placeholder = config.PlaceholderText or "Enter text..."
	local Flag = config.Flag
	local Callback = config.Callback or function() end

	local card = BaseCard(self.Page, 38)

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0.4, 0, 1, 0),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local inputBg = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(24, 19, 34),
		Position = UDim2.new(0.42, 0, 0.5, -12),
		Size = UDim2.new(0.56, -12, 0, 24),
		Parent = card,
	}, { Corner(6), Stroke(Rare.Theme.Stroke, 1, 0.4) })

	local box = Create("TextBox", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -16, 1, 0),
		Position = UDim2.new(0, 8, 0, 0),
		Font = Rare.Theme.FontRegular,
		PlaceholderText = Placeholder,
		Text = config.Default or "",
		TextColor3 = Rare.Theme.Text,
		PlaceholderColor3 = Rare.Theme.SubText,
		TextSize = 13,
		ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = inputBg,
	})

	local Textbox = { Instance = card }
	function Textbox:Set(text)
		box.Text = text
	end
	function Textbox:Get()
		return box.Text
	end

	box.FocusLost:Connect(function(enterPressed)
		if Flag then Rare.Flags[Flag] = box.Text end
		local ok, err = pcall(Callback, box.Text, enterPressed)
		if not ok then warn("[Rare] Textbox callback error: " .. tostring(err)) end
	end)

	if Flag then
		Rare.Flags[Flag] = box.Text
		Rare.Options[Flag] = Textbox
	end

	return Textbox
end

------------------------------------------------------------------
-- ELEMENT: KEYBIND
------------------------------------------------------------------
function Tab:AddKeybind(config)
	config = config or {}
	local Name = config.Name or "Keybind"
	local Default = config.Default or Enum.KeyCode.Unknown
	local Flag = config.Flag
	local Callback = config.Callback or function() end

	local card = BaseCard(self.Page, 38)

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -110, 1, 0),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = card,
	})

	local keyBtn = Create("TextButton", {
		BackgroundColor3 = Color3.fromRGB(24, 19, 34),
		Position = UDim2.new(1, -92, 0.5, -12),
		Size = UDim2.new(0, 80, 0, 24),
		Font = Rare.Theme.FontMedium,
		Text = Default and Default.Name or "None",
		TextColor3 = Rare.Theme.AccentLight,
		TextSize = 12,
		AutoButtonColor = false,
		Parent = card,
	}, { Corner(6), Stroke(Rare.Theme.Stroke, 1, 0.4) })

	local currentKey = Default
	local listening = false

	local Keybind = { Instance = card }
	function Keybind:Set(keyCode)
		currentKey = keyCode
		keyBtn.Text = keyCode and keyCode.Name or "None"
		if Flag then Rare.Flags[Flag] = keyCode end
	end
	function Keybind:Get()
		return currentKey
	end

	keyBtn.MouseButton1Click:Connect(function()
		listening = true
		keyBtn.Text = "..."
		Tween(keyBtn, { BackgroundColor3 = Rare.Theme.Accent }, 0.15)
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if listening and input.UserInputType == Enum.UserInputType.Keyboard then
			listening = false
			Keybind:Set(input.KeyCode)
			Tween(keyBtn, { BackgroundColor3 = Color3.fromRGB(24, 19, 34) }, 0.15)
			return
		end
		if processed then return end
		if not listening and currentKey and input.KeyCode == currentKey then
			local ok, err = pcall(Callback)
			if not ok then warn("[Rare] Keybind callback error: " .. tostring(err)) end
		end
	end)

	if Flag then
		Rare.Flags[Flag] = currentKey
		Rare.Options[Flag] = Keybind
	end

	return Keybind
end

------------------------------------------------------------------
-- ELEMENT: DROPDOWN
------------------------------------------------------------------
function Tab:AddDropdown(config)
	config = config or {}
	local Name = config.Name or "Dropdown"
	local Options = config.Options or {}
	local Multi = config.MultiSelect or false
	local Flag = config.Flag
	local Callback = config.Callback or function() end

	local selected = {}
	if Multi then
		for _, v in ipairs(config.Default or {}) do selected[v] = true end
	else
		selected = config.Default or Options[1]
	end

	local card = BaseCard(self.Page, 38)
	card.ClipsDescendants = true

	local header = Create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 38),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(0.5, 0, 0, 38),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})

	local function selectedText()
		if Multi then
			local list = {}
			for k, v in pairs(selected) do
				if v then table.insert(list, k) end
			end
			if #list == 0 then return "None" end
			return table.concat(list, ", ")
		else
			return tostring(selected or "None")
		end
	end

	local valueLabel = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(0.5, -34, 0, 38),
		Font = Rare.Theme.FontRegular,
		Text = selectedText(),
		TextColor3 = Rare.Theme.AccentLight,
		TextSize = 12,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = header,
	})

	local arrow = Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -26, 0, 0),
		Size = UDim2.new(0, 18, 0, 38),
		Font = Rare.Theme.Font,
		Text = "▾",
		TextColor3 = Rare.Theme.Accent,
		TextSize = 13,
		Rotation = 0,
		Parent = header,
	})

	local list = Create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 0, 40),
		Size = UDim2.new(1, -16, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = card,
	}, {
		Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local optionButtons = {}

	local Dropdown = { Instance = card }

	local function refreshVisuals()
		for optName, btnRow in pairs(optionButtons) do
			local isSel = Multi and selected[optName] or (not Multi and selected == optName)
			Tween(btnRow.Frame, { BackgroundColor3 = isSel and Rare.Theme.Accent or Color3.fromRGB(24, 19, 34) }, 0.15)
			btnRow.Label.TextColor3 = isSel and Color3.fromRGB(255, 255, 255) or Rare.Theme.SubText
		end
		valueLabel.Text = selectedText()
	end

	local function choose(optName)
		if Multi then
			selected[optName] = not selected[optName]
		else
			selected = optName
		end
		refreshVisuals()
		if Flag then Rare.Flags[Flag] = selected end
		local ok, err = pcall(Callback, selected)
		if not ok then warn("[Rare] Dropdown callback error: " .. tostring(err)) end
		if not Multi then
			task.delay(0.12, function()
				Dropdown:Close()
			end)
		end
	end

	for _, optName in ipairs(Options) do
		local row = Create("TextButton", {
			BackgroundColor3 = Color3.fromRGB(24, 19, 34),
			Size = UDim2.new(1, 0, 0, 28),
			Text = "",
			AutoButtonColor = false,
			Parent = list,
		}, { Corner(6) })
		local lbl = Create("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 10, 0, 0),
			Size = UDim2.new(1, -14, 1, 0),
			Font = Rare.Theme.FontRegular,
			Text = tostring(optName),
			TextColor3 = Rare.Theme.SubText,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = row,
		})
		row.MouseButton1Click:Connect(function() choose(optName) end)
		row.MouseEnter:Connect(function()
			local isSel = Multi and selected[optName] or (not Multi and selected == optName)
			if not isSel then Tween(row, { BackgroundColor3 = Rare.Theme.ElementHover }, 0.1) end
		end)
		row.MouseLeave:Connect(function()
			local isSel = Multi and selected[optName] or (not Multi and selected == optName)
			if not isSel then Tween(row, { BackgroundColor3 = Color3.fromRGB(24, 19, 34) }, 0.1) end
		end)
		optionButtons[optName] = { Frame = row, Label = lbl }
	end
	refreshVisuals()

	local open = false
	function Dropdown:Open()
		open = true
		card.AutomaticSize = Enum.AutomaticSize.Y
		Tween(arrow, { Rotation = 180 }, 0.18)
	end
	function Dropdown:Close()
		open = false
		card.AutomaticSize = Enum.AutomaticSize.None
		Tween(card, { Size = UDim2.new(1, 0, 0, 38) }, 0.18)
		Tween(arrow, { Rotation = 0 }, 0.18)
	end
	function Dropdown:Toggle()
		if open then self:Close() else self:Open() end
	end
	function Dropdown:Set(value)
		if Multi then
			selected = {}
			for _, v in ipairs(value) do selected[v] = true end
		else
			selected = value
		end
		refreshVisuals()
		if Flag then Rare.Flags[Flag] = selected end
	end
	function Dropdown:Get()
		return selected
	end
	function Dropdown:Refresh(newOptions)
		Options = newOptions
		for _, row in pairs(optionButtons) do row.Frame:Destroy() end
		optionButtons = {}
		for _, optName in ipairs(Options) do
			local row = Create("TextButton", {
				BackgroundColor3 = Color3.fromRGB(24, 19, 34),
				Size = UDim2.new(1, 0, 0, 28),
				Text = "",
				AutoButtonColor = false,
				Parent = list,
			}, { Corner(6) })
			local lbl = Create("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -14, 1, 0),
				Font = Rare.Theme.FontRegular,
				Text = tostring(optName),
				TextColor3 = Rare.Theme.SubText,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = row,
			})
			row.MouseButton1Click:Connect(function() choose(optName) end)
			optionButtons[optName] = { Frame = row, Label = lbl }
		end
		refreshVisuals()
	end

	header.MouseButton1Click:Connect(function() Dropdown:Toggle() end)

	if Flag then
		Rare.Flags[Flag] = selected
		Rare.Options[Flag] = Dropdown
	end

	return Dropdown
end

------------------------------------------------------------------
-- ELEMENT: COLOR PICKER
------------------------------------------------------------------
function Tab:AddColorPicker(config)
	config = config or {}
	local Name = config.Name or "Color Picker"
	local Default = config.Default or Color3.fromRGB(155, 60, 255)
	local Flag = config.Flag
	local Callback = config.Callback or function() end

	local card = BaseCard(self.Page, 38)
	card.ClipsDescendants = true

	local header = Create("TextButton", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 38),
		Text = "",
		AutoButtonColor = false,
		Parent = card,
	})

	Create("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -60, 0, 38),
		Font = Rare.Theme.FontMedium,
		Text = Name,
		TextColor3 = Rare.Theme.Text,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = header,
	})

	local swatch = Create("Frame", {
		BackgroundColor3 = Default,
		Position = UDim2.new(1, -44, 0.5, -11),
		Size = UDim2.new(0, 32, 0, 22),
		Parent = header,
	}, { Corner(6), Stroke(Rare.Theme.Stroke, 1, 0.3) })

	-- Expandable picker body
	local body = Create("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 40),
		Size = UDim2.new(1, -24, 0, 130),
		Parent = card,
	})

	local h, s, v = Color3.toHSV(Default)

	-- Saturation/Value box
	local svBox = Create("Frame", {
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		Size = UDim2.new(1, 0, 0, 100),
		ClipsDescendants = true,
		Parent = body,
	}, {
		Corner(6),
	})
	local svWhiteGradient = Gradient(
		0,
		ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
	)
	local svWhite = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		Size = UDim2.new(1, 0, 1, 0),
		Parent = svBox,
	}, { Corner(6), svWhiteGradient })

	local svBlackGradient = Gradient(
		90,
		ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0)),
		NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
	)
	local svBlack = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		Parent = svBox,
	}, { Corner(6), svBlackGradient })

	local svCursor = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(s, 0, 1 - v, 0),
		Size = UDim2.new(0, 10, 0, 10),
		ZIndex = 5,
		Parent = svBox,
	}, { Corner(5), Stroke(Color3.fromRGB(0, 0, 0), 2, 0) })

	-- Hue strip
	local hueBar = Create("Frame", {
		Position = UDim2.new(0, 0, 0, 108),
		Size = UDim2.new(1, 0, 0, 16),
		Parent = body,
	}, {
		Corner(6),
		Gradient(0, ColorSequence.new({
			ColorSequenceKeypoint.new(0.000, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.500, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 0, 0)),
		})),
	})
	local hueCursor = Create("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(h, 0, 0.5, 0),
		Size = UDim2.new(0, 5, 1, 4),
		ZIndex = 5,
		Parent = hueBar,
	}, { Corner(2), Stroke(Color3.fromRGB(0, 0, 0), 1, 0) })

	local current = Default
	local ColorPicker = { Instance = card }

	local function updateColor()
		current = Color3.fromHSV(h, s, v)
		swatch.BackgroundColor3 = current
		svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		if Flag then Rare.Flags[Flag] = current end
		local ok, err = pcall(Callback, current)
		if not ok then warn("[Rare] ColorPicker callback error: " .. tostring(err)) end
	end

	function ColorPicker:Set(color)
		h, s, v = Color3.toHSV(color)
		svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
		hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
		updateColor()
	end
	function ColorPicker:Get()
		return current
	end

	local draggingSV, draggingHue = false, false

	svBox.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSV = true
		end
	end)
	svBox.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSV = false
		end
	end)
	hueBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingHue = true
		end
	end)
	hueBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingHue = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		if draggingSV then
			local relX = math.clamp((input.Position.X - svBox.AbsolutePosition.X) / svBox.AbsoluteSize.X, 0, 1)
			local relY = math.clamp((input.Position.Y - svBox.AbsolutePosition.Y) / svBox.AbsoluteSize.Y, 0, 1)
			s, v = relX, 1 - relY
			svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
			updateColor()
		elseif draggingHue then
			local relX = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
			h = relX
			hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
			updateColor()
		end
	end)

	local open = false
	local closedHeight = 38
	local openHeight = 38 + 8 + 130
	card.Size = UDim2.new(1, 0, 0, closedHeight)
	body.Visible = false

	header.MouseButton1Click:Connect(function()
		open = not open
		body.Visible = true
		Tween(card, { Size = UDim2.new(1, 0, 0, open and openHeight or closedHeight) }, 0.2)
		if not open then
			task.delay(0.2, function()
				if not open then body.Visible = false end
			end)
		end
	end)

	if Flag then
		Rare.Flags[Flag] = current
		Rare.Options[Flag] = ColorPicker
	end

	return ColorPicker
end

------------------------------------------------------------------
-- MISC WINDOW HELPERS
------------------------------------------------------------------
function Rare:Destroy()
	if self._ScreenGui then
		self._ScreenGui:Destroy()
	end
end

function Rare:SetVisible(visible)
	if self.Main then
		self.Main.Visible = visible
	end
end

return Rare

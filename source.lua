--[[
	AURORA UI v3  -  original gradient UI library for Roblox (written from scratch)

	Window:  Library.new({ Title, Description, Logo, Keybind, Theme, Size, Profile, MobileButton })
	Tabs:    Window:NewTab({ Title, Icon, Description })
	Layout:  Tab:NewSection({ Title })              -- heading, returns a container
	Items:   :NewToggle  :NewButton  :NewSlider  :NewDropdown  :NewKeybind  :NewLabel
	Extras:  Library.Notification().new({ Title, Description, Duration, Icon })
	         Window:Toggle() / :Minimize() / :SetLogo(id) / :SetTitle(text) / :Notify({...}) / :Destroy()

	Logo / Icon accept a number (123456), a string ("123456") or a full "rbxassetid://123456".
	Theme: "Aurora" | "Green" | "Purple" | "Blue" | "Sunset"  or  { Tint, AccentA, AccentB }
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Library = {}
Library.__index = Library

local Container = {}
Container.__index = Container

--// THEME -------------------------------------------------------------------
local Presets = {
	Aurora = {
		Tint = Color3.fromRGB(17, 17, 32),
		AccentA = Color3.fromRGB(45, 212, 255),
		AccentB = Color3.fromRGB(168, 85, 247),
	},
	Green = {
		Tint = Color3.fromRGB(10, 28, 22),
		AccentA = Color3.fromRGB(16, 185, 129),
		AccentB = Color3.fromRGB(163, 230, 53),
	},
	Purple = {
		Tint = Color3.fromRGB(24, 16, 40),
		AccentA = Color3.fromRGB(139, 92, 246),
		AccentB = Color3.fromRGB(236, 72, 153),
	},
	Blue = {
		Tint = Color3.fromRGB(13, 22, 40),
		AccentA = Color3.fromRGB(56, 189, 248),
		AccentB = Color3.fromRGB(99, 102, 241),
	},
	Sunset = {
		Tint = Color3.fromRGB(30, 16, 18),
		AccentA = Color3.fromRGB(251, 146, 60),
		AccentB = Color3.fromRGB(244, 63, 94),
	},
}
Presets.Red = Presets.Sunset
Library.Themes = Presets

local Theme = {}

local function applyTheme(spec)
	local p = {}
	for k, v in pairs(Presets.Aurora) do
		p[k] = v
	end
	if type(spec) == "string" and Presets[spec] then
		for k, v in pairs(Presets[spec]) do
			p[k] = v
		end
	elseif type(spec) == "table" then
		for k, v in pairs(spec) do
			p[k] = v
		end
	end
	local black, white = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
	Theme.AccentA, Theme.AccentB = p.AccentA, p.AccentB
	Theme.BackgroundTop = p.Tint:Lerp(white, 0.04)
	Theme.BackgroundBottom = p.Tint:Lerp(black, 0.35)
	Theme.Card = p.Tint:Lerp(white, 0.08)
	Theme.Field = p.Tint:Lerp(black, 0.4)
	Theme.Text = p.Text or Color3.fromRGB(244, 246, 255)
	Theme.SubText = p.SubText or p.Tint:Lerp(white, 0.6)
end
applyTheme("Aurora")

--// HELPERS -----------------------------------------------------------------
local WHITE = Color3.new(1, 1, 1)

local function tween(obj, props, time, style, dir)
	local tw = TweenService:Create(
		obj,
		TweenInfo.new(time or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end

local function create(class, props, children)
	local obj = Instance.new(class)
	local parent
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		else
			obj[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = obj
	end
	obj.Parent = parent
	return obj
end

local function corner(parent, radius)
	return create("UICorner", { CornerRadius = UDim.new(0, radius), Parent = parent })
end

local function gradient(parent, rotation)
	return create("UIGradient", {
		Color = ColorSequence.new(Theme.AccentA, Theme.AccentB),
		Rotation = rotation or 0,
		Parent = parent,
	})
end

local function stroke(parent, thickness, transparency, withGradient)
	local s = create("UIStroke", {
		Thickness = thickness,
		Color = WHITE,
		Transparency = transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
	if withGradient then
		gradient(s, 0)
	end
	return s
end

local function label(props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 13
	l.TextColor3 = Theme.Text
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = ""
	for k, v in pairs(props) do
		if k ~= "Parent" then
			l[k] = v
		end
	end
	l.Parent = props.Parent
	return l
end

-- accepts 123456 / "123456" / "rbxassetid://123456" / any full url
local function asset(id)
	if id == nil or id == "" then
		return nil
	end
	if type(id) == "number" then
		return "rbxassetid://" .. tostring(id)
	end
	id = tostring(id)
	if id:match("^%d+$") then
		return "rbxassetid://" .. id
	end
	return id
end

local function mount(gui)
	local ok = pcall(function()
		gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
	end)
	if not ok or not gui.Parent then
		gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	end
end

local function fire(callback, ...)
	if type(callback) == "function" then
		task.spawn(callback, ...)
	end
end

local function isPress(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
	return input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch
end

local function decimalsOf(n)
	local s = string.format("%.8f", n):gsub("0+$", "")
	local d = s:match("%.(%d*)")
	return d and #d or 0
end

local function nextOrder(self)
	local root = self.Root
	root.Order += 1
	return root.Order
end

local CARD_BASE = 0.3
local STROKE_BASE = 0.82

-- glass card used by every component
local function newRow(self, height)
	local row = create("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = CARD_BASE,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(self),
		Parent = self.List,
	})
	corner(row, 12)
	local line = stroke(row, 1.2, STROKE_BASE, true)
	local scale = create("UIScale", { Parent = row })
	return row, scale, line
end

local function hoverable(row, line, hit, base)
	base = base or function()
		return STROKE_BASE
	end
	hit.MouseEnter:Connect(function()
		tween(line, { Transparency = math.max(base() - 0.3, 0.1) }, 0.25)
		tween(row, { BackgroundTransparency = CARD_BASE - 0.12 }, 0.25)
	end)
	hit.MouseLeave:Connect(function()
		tween(line, { Transparency = base() }, 0.3)
		tween(row, { BackgroundTransparency = CARD_BASE }, 0.3)
	end)
end

local function titleAndDesc(row, o, defaultTitle, rightPad)
	local hasDesc = o.Description and o.Description ~= ""
	label({
		Text = o.Title or defaultTitle,
		Font = Enum.Font.GothamBold,
		Position = UDim2.new(0, 14, 0, hasDesc and 10 or 0),
		Size = UDim2.new(1, -rightPad, 0, hasDesc and 18 or row.Size.Y.Offset),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if hasDesc then
		label({
			Text = o.Description,
			TextSize = 11,
			TextColor3 = Theme.SubText,
			Position = UDim2.new(0, 14, 0, 29),
			Size = UDim2.new(1, -rightPad, 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
	end
	return hasDesc
end

--// WINDOW ------------------------------------------------------------------
local TAB_SIZE, TAB_GAP, RAIL_PAD = 40, 6, 8

function Library.new(opts)
	opts = opts or {}
	applyTheme(opts.Theme)

	local self = setmetatable({
		Tabs = {},
		Current = nil,
		Visible = true,
		Minimized = false,
		Connections = {},
	}, Library)

	local gui = create("ScreenGui", {
		Name = "AuroraUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	})
	mount(gui)
	self.Gui = gui

	local fullSize = opts.Size or UDim2.fromOffset(640, 410)
	self.FullSize = fullSize

	-- NOTE: no UIGradient may sit directly under a CanvasGroup (it would tint
	-- everything inside it), so the background lives in its own child frame.
	local main = create("CanvasGroup", {
		Name = "Main",
		Size = fullSize,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 1,
		Parent = gui,
	})
	corner(main, 18)
	local scale = create("UIScale", { Scale = 0.88, Parent = main })
	local border = create("UIStroke", {
		Thickness = 1.5,
		Color = WHITE,
		Transparency = 0.2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = main,
	})
	local borderGradient = gradient(border, 0)
	self.Main, self.Scale = main, scale

	-- background + aurora glows
	local bg = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.03,
		BorderSizePixel = 0,
		Parent = main,
	})
	create("UIGradient", {
		Color = ColorSequence.new(Theme.BackgroundTop, Theme.BackgroundBottom),
		Rotation = 90,
		Parent = bg,
	})
	local function glow(anchor, pos, rot)
		local g = create("Frame", {
			Size = UDim2.fromOffset(380, 270),
			AnchorPoint = anchor,
			Position = pos,
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = main,
		})
		local gg = gradient(g, rot)
		gg.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.8),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
	glow(Vector2.new(0, 0), UDim2.fromScale(0, 0), 35)
	glow(Vector2.new(1, 1), UDim2.fromScale(1, 1), 215)

	--// header
	local topbar = create("Frame", {
		Name = "Topbar",
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		Parent = main,
	})
	local logo = create("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(30, 30),
		Position = UDim2.new(0, 14, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		Parent = topbar,
	})
	corner(logo, 8)
	local title = label({
		Text = opts.Title or "AURORA",
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		TextColor3 = WHITE,
		Size = UDim2.new(0.6, 0, 0, 22),
		Parent = topbar,
	})
	gradient(title, 0)
	local desc = label({
		Text = opts.Description or "",
		TextSize = 11,
		TextColor3 = Theme.SubText,
		Size = UDim2.new(0.5, 0, 0, 12),
		Visible = false,
		Parent = topbar,
	})
	self.TitleLabel, self.Logo = title, logo

	local function layoutHeader()
		local x = logo.Visible and 52 or 16
		local hasDesc = desc.Text ~= ""
		title.AnchorPoint = Vector2.new(0, hasDesc and 0 or 0.5)
		title.Position = UDim2.new(0, x, 0, hasDesc and 8 or 26)
		desc.Position = UDim2.new(0, x, 0, 30)
		desc.Visible = hasDesc
	end
	function self:SetLogo(id)
		local img = asset(id)
		logo.Image = img or ""
		logo.Visible = img ~= nil
		if self.MobileLogo then
			self.MobileLogo.Image = img or ""
		end
		layoutHeader()
	end
	function self:SetTitle(text)
		title.Text = tostring(text)
		layoutHeader()
	end
	self:SetLogo(opts.Logo)

	local function topButton(text, xOff)
		local b = create("TextButton", {
			Text = text,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0.5,
			Size = UDim2.fromOffset(28, 28),
			Position = UDim2.new(1, xOff, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			AutoButtonColor = false,
			Parent = topbar,
		})
		corner(b, 14)
		b.MouseEnter:Connect(function()
			tween(b, { BackgroundTransparency = 0, TextColor3 = Theme.Text }, 0.2)
		end)
		b.MouseLeave:Connect(function()
			tween(b, { BackgroundTransparency = 0.5, TextColor3 = Theme.SubText }, 0.2)
		end)
		return b
	end
	local closeBtn = topButton("×", -14)
	local minBtn = topButton("–", -48)
	self.MinButton = minBtn
	closeBtn.MouseButton1Click:Connect(function()
		self:Toggle(false)
	end)
	minBtn.MouseButton1Click:Connect(function()
		self:Minimize()
	end)

	--// icon rail with a sliding gradient highlight
	local rail = create("Frame", {
		Position = UDim2.fromOffset(10, 56),
		Size = UDim2.new(0, 56, 1, -66),
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = 0.5,
		BorderSizePixel = 0,
		Parent = main,
	})
	corner(rail, 16)
	stroke(rail, 1, 0.85, true)

	local indicator = create("Frame", {
		Size = UDim2.fromOffset(TAB_SIZE, TAB_SIZE),
		Position = UDim2.fromOffset(RAIL_PAD, RAIL_PAD),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = rail,
	})
	corner(indicator, 12)
	gradient(indicator, 45)
	self.Indicator = indicator

	local tabHolder = create("Frame", {
		Position = UDim2.fromOffset(RAIL_PAD, RAIL_PAD),
		Size = UDim2.new(0, TAB_SIZE, 1, -(RAIL_PAD * 2 + 44)),
		BackgroundTransparency = 1,
		Parent = rail,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, TAB_GAP),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = tabHolder,
	})
	self.TabHolder = tabHolder

	local avatar
	if opts.Profile ~= false then
		local lp = Players.LocalPlayer
		avatar = create("ImageLabel", {
			Size = UDim2.fromOffset(36, 36),
			Position = UDim2.new(0, 10, 1, -44),
			BackgroundColor3 = Theme.Field,
			BorderSizePixel = 0,
			Parent = rail,
		})
		corner(avatar, 18)
		stroke(avatar, 1.5, 0, true)
		task.spawn(function()
			if not lp then
				return
			end
			local ok, img = pcall(function()
				return Players:GetUserThumbnailAsync(
					lp.UserId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
			end)
			if ok and avatar.Parent then
				avatar.Image = img
			end
		end)
	end

	--// content area
	self.Content = create("Frame", {
		Position = UDim2.fromOffset(78, 58),
		Size = UDim2.new(1, -90, 1, -68),
		BackgroundTransparency = 1,
		Parent = main,
	})

	--// tooltip for the icon rail (created last so it sits on top)
	local tip = create("CanvasGroup", {
		Size = UDim2.fromOffset(80, 26),
		BackgroundColor3 = Theme.Card,
		GroupTransparency = 1,
		Visible = false,
		Parent = main,
	})
	corner(tip, 8)
	stroke(tip, 1, 0.5, true)
	local tipLabel = label({
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = tip,
	})
	local tipToken = 0
	function self:HookTip(btn, text)
		btn.MouseEnter:Connect(function()
			tipToken += 1
			local w = TextService:GetTextSize(text, 12, Enum.Font.GothamBold, Vector2.new(300, 20)).X + 24
			tipLabel.Text = text
			tip.Size = UDim2.fromOffset(w, 26)
			local y = btn.AbsolutePosition.Y - main.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2 - 13
			tip.Position = UDim2.fromOffset(66, y)
			tip.Visible = true
			tween(tip, { GroupTransparency = 0, Position = UDim2.fromOffset(74, y) }, 0.25)
		end)
		btn.MouseLeave:Connect(function()
			tipToken += 1
			local mine = tipToken
			tween(tip, { GroupTransparency = 1 }, 0.15).Completed:Once(function()
				if mine == tipToken then
					tip.Visible = false
				end
			end)
		end)
	end
	if avatar then
		local lp = Players.LocalPlayer
		if lp then
			local hit = create("TextButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Text = "",
				Parent = avatar,
			})
			self:HookTip(hit, lp.DisplayName .. "  @" .. lp.Name)
		end
	end

	--// dragging (smooth)
	local dragging, dragStart, startPos
	topbar.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging, dragStart, startPos = true, input.Position, main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	table.insert(
		self.Connections,
		UserInputService.InputChanged:Connect(function(input)
			if dragging and isMove(input) then
				local d = input.Position - dragStart
				tween(main, {
					Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + d.X,
						startPos.Y.Scale,
						startPos.Y.Offset + d.Y
					),
				}, 0.09, Enum.EasingStyle.Linear)
			end
		end)
	)

	--// show / hide key (defaults to LeftControl so you can always bring it back)
	local toggleKey = opts.Keybind or Enum.KeyCode.LeftControl
	table.insert(
		self.Connections,
		UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == toggleKey then
				self:Toggle()
			end
		end)
	)

	--// floating button for touch devices
	if opts.MobileButton ~= false and UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local mb = create("ImageButton", {
			Size = UDim2.fromOffset(44, 44),
			Position = UDim2.fromOffset(12, 70),
			BackgroundColor3 = Theme.BackgroundBottom,
			Image = asset(opts.Logo) or "",
			AutoButtonColor = false,
			Parent = gui,
		})
		corner(mb, 22)
		stroke(mb, 2, 0, true)
		mb.MouseButton1Click:Connect(function()
			self:Toggle()
		end)
		self.MobileLogo = mb
	end

	--// slowly rotating gradient border (cheap)
	table.insert(
		self.Connections,
		RunService.Heartbeat:Connect(function()
			borderGradient.Rotation = (os.clock() * 40) % 360
		end)
	)

	--// intro
	tween(scale, { Scale = 1 }, 0.6, Enum.EasingStyle.Back)
	tween(main, { GroupTransparency = 0 }, 0.4)

	return self
end

function Library:Toggle(state)
	if state == nil then
		state = not self.Visible
	end
	self.Visible = state
	if state then
		self.Main.Visible = true
		tween(self.Scale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
		tween(self.Main, { GroupTransparency = 0 }, 0.3)
	else
		tween(self.Scale, { Scale = 0.9 }, 0.3)
		local t = tween(self.Main, { GroupTransparency = 1 }, 0.25)
		t.Completed:Once(function()
			if not self.Visible then
				self.Main.Visible = false
			end
		end)
	end
end

function Library:Minimize(state)
	if state == nil then
		state = not self.Minimized
	end
	if state == self.Minimized then
		return
	end
	self.Minimized = state
	local main = self.Main
	local pos = main.Position
	if state then
		self.FullH = main.AbsoluteSize.Y
		local shift = (self.FullH - 52) / 2
		tween(main, {
			Size = UDim2.new(self.FullSize.X.Scale, self.FullSize.X.Offset, 0, 52),
			Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset - shift),
		}, 0.5)
		self.MinButton.Text = "□"
	else
		local shift = ((self.FullH or 410) - 52) / 2
		tween(main, {
			Size = self.FullSize,
			Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + shift),
		}, 0.5, Enum.EasingStyle.Back)
		self.MinButton.Text = "–"
	end
end

function Library:Notify(o)
	return Library.Notification().new(o)
end

function Library:Destroy()
	for _, c in ipairs(self.Connections) do
		c:Disconnect()
	end
	self.Gui:Destroy()
end

--// TABS --------------------------------------------------------------------
local function activateTab(window, tab)
	if window.Current == tab then
		return
	end
	local old = window.Current
	local target = UDim2.fromOffset(RAIL_PAD, RAIL_PAD + (tab.Index - 1) * (TAB_SIZE + TAB_GAP))
	if old then
		old.Page.Visible = false
		old.SetColor(Theme.SubText)
	else
		window.Indicator.Position = target
	end
	window.Current = tab
	tween(window.Indicator, { Position = target, BackgroundTransparency = 0.1 }, 0.5, Enum.EasingStyle.Back)
	tab.SetColor(WHITE)

	tab.Page.Position = UDim2.fromOffset(0, 16)
	tab.Page.GroupTransparency = 1
	tab.Page.Visible = true
	tween(tab.Page, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }, 0.45)
end

function Library:NewTab(o)
	o = o or {}
	local tab = setmetatable({ Window = self, Order = 0, Index = #self.Tabs + 1 }, Container)
	tab.Root = tab

	local button = create("TextButton", {
		Size = UDim2.fromOffset(TAB_SIZE, TAB_SIZE),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = tab.Index,
		Parent = self.TabHolder,
	})

	local setColor
	local img = asset(o.Icon)
	if img then
		local ic = create("ImageLabel", {
			BackgroundTransparency = 1,
			Image = img,
			Size = UDim2.fromOffset(22, 22),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = Theme.SubText,
			Parent = button,
		})
		setColor = function(c)
			tween(ic, { ImageColor3 = c }, 0.25)
		end
	else
		local g = label({
			Text = string.upper(string.sub(o.Title or "?", 1, 1)),
			Font = Enum.Font.GothamBold,
			TextSize = 17,
			TextColor3 = Theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromScale(1, 1),
			Parent = button,
		})
		setColor = function(c)
			tween(g, { TextColor3 = c }, 0.25)
		end
	end
	tab.SetColor = setColor

	button.MouseEnter:Connect(function()
		if self.Current ~= tab then
			setColor(Theme.Text)
		end
	end)
	button.MouseLeave:Connect(function()
		if self.Current ~= tab then
			setColor(Theme.SubText)
		end
	end)
	self:HookTip(button, o.Title or "Tab")

	-- page: heading + scrolling list
	local page = create("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = self.Content,
	})
	local heading = label({
		Text = o.Title or "Tab",
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextColor3 = WHITE,
		Position = UDim2.fromOffset(2, 0),
		Size = UDim2.new(1, -8, 0, 26),
		Parent = page,
	})
	gradient(heading, 0)
	local top = 34
	if o.Description and o.Description ~= "" then
		label({
			Text = o.Description,
			TextSize = 12,
			TextColor3 = Theme.SubText,
			Position = UDim2.fromOffset(2, 26),
			Size = UDim2.new(1, -8, 0, 16),
			Parent = page,
		})
		top = 48
	end

	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(0, top),
		Size = UDim2.new(1, 0, 1, -top),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = Theme.AccentA,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = page,
	})
	create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })
	create("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = list })

	tab.List, tab.Page, tab.Button = list, page, button
	table.insert(self.Tabs, tab)

	button.MouseButton1Click:Connect(function()
		activateTab(self, tab)
	end)
	if #self.Tabs == 1 then
		activateTab(self, tab)
	end
	return tab
end

--// SECTION HEADING ---------------------------------------------------------
-- Returns a container you can add items to (items still land in the same tab list, in order)
function Container:NewSection(o)
	if type(o) == "string" then
		o = { Title = o }
	end
	o = o or {}
	local section = setmetatable({ Window = self.Window, Root = self.Root, List = self.List }, Container)
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(self),
		Parent = self.List,
	})
	local bar = create("Frame", {
		Size = UDim2.fromOffset(4, 14),
		Position = UDim2.new(0, 2, 1, -8),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = wrap,
	})
	corner(bar, 2)
	gradient(bar, 90)
	label({
		Text = o.Title or "Section",
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -14, 1, -2),
		TextYAlignment = Enum.TextYAlignment.Bottom,
		Parent = wrap,
	})
	return section
end

--// LABEL -------------------------------------------------------------------
function Container:NewLabel(text)
	if type(text) == "table" then
		text = text.Title or text.Text
	end
	local l = label({
		Text = tostring(text or ""),
		TextSize = 12,
		TextColor3 = Theme.SubText,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, -4, 0, 0),
		LayoutOrder = nextOrder(self),
		Parent = self.List,
	})
	local api = {}
	function api:Set(t)
		l.Text = tostring(t)
	end
	return api
end
Container.NewTitle = Container.NewLabel -- compatibility

--// BUTTON (gradient filled) -------------------------------------------------
function Container:NewButton(o)
	o = o or {}
	local hasDesc = o.Description and o.Description ~= ""
	local row, scale, line = newRow(self, hasDesc and 54 or 40)

	-- turn the card into a gradient button face
	row.BackgroundColor3 = WHITE
	row.BackgroundTransparency = 0.18
	line.Transparency = 1
	local faceGradient = gradient(row, 0)

	label({
		Text = o.Title or "Button",
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.new(0, 0, 0, hasDesc and 8 or 0),
		Size = UDim2.new(1, 0, 0, hasDesc and 20 or 40),
		Parent = row,
	})
	if hasDesc then
		label({
			Text = o.Description,
			TextSize = 11,
			TextColor3 = WHITE,
			TextTransparency = 0.25,
			TextXAlignment = Enum.TextXAlignment.Center,
			Position = UDim2.new(0, 0, 0, 28),
			Size = UDim2.new(1, 0, 0, 16),
			Parent = row,
		})
	end

	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	hit.MouseEnter:Connect(function()
		tween(row, { BackgroundTransparency = 0 }, 0.25)
		tween(faceGradient, { Rotation = 30 }, 0.5)
	end)
	hit.MouseLeave:Connect(function()
		tween(row, { BackgroundTransparency = 0.18 }, 0.3)
		tween(faceGradient, { Rotation = 0 }, 0.5)
	end)
	hit.MouseButton1Down:Connect(function()
		tween(scale, { Scale = 0.97 }, 0.12)
	end)
	hit.MouseButton1Up:Connect(function()
		tween(scale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
	end)
	hit.MouseButton1Click:Connect(function()
		tween(row, { BackgroundTransparency = 0.45 }, 0.08).Completed:Once(function()
			tween(row, { BackgroundTransparency = 0 }, 0.35)
		end)
		fire(o.Callback)
	end)
end

--// TOGGLE ------------------------------------------------------------------
function Container:NewToggle(o)
	o = o or {}
	local state = o.Default or false
	local hasDesc = o.Description and o.Description ~= ""
	local row, _, line = newRow(self, hasDesc and 54 or 40)
	titleAndDesc(row, o, "Toggle", 84)

	local switch = create("Frame", {
		Size = UDim2.fromOffset(44, 24),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
		Parent = row,
	})
	corner(switch, 12)
	local fill = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = switch,
	})
	corner(fill, 12)
	gradient(fill, 0)
	local knob = create("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(0, 3, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Theme.Text,
		BorderSizePixel = 0,
		Parent = switch,
	})
	corner(knob, 9)
	local knobScale = create("UIScale", { Parent = knob })

	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	local function lineBase()
		return state and 0.45 or STROKE_BASE
	end
	hoverable(row, line, hit, lineBase)
	hit.MouseButton1Down:Connect(function()
		tween(knobScale, { Scale = 1.15 }, 0.12)
	end)
	hit.MouseButton1Up:Connect(function()
		tween(knobScale, { Scale = 1 }, 0.25, Enum.EasingStyle.Back)
	end)

	local api = {}
	local function render(animate)
		local t = animate and 0.35 or 0
		tween(fill, { BackgroundTransparency = state and 0 or 1 }, t)
		tween(line, { Transparency = lineBase() }, t)
		tween(knob, {
			Position = state and UDim2.new(1, -21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
		}, t, Enum.EasingStyle.Back)
	end
	function api:Set(v, silent)
		state = v and true or false
		render(true)
		if not silent then
			fire(o.Callback, state)
		end
	end
	function api:Get()
		return state
	end

	hit.MouseButton1Click:Connect(function()
		api:Set(not state)
	end)
	render(false)
	if state then
		fire(o.Callback, state)
	end
	return api
end

--// SLIDER (decimals + floating value bubble) --------------------------------
-- Increment = 0.1 (or Decimals = 2) -> step size + decimals shown.
-- Click the number chip to type an exact value.
function Container:NewSlider(o)
	o = o or {}
	local min, max = o.Min or 0, o.Max or 100
	local inc = o.Increment or (o.Decimals and 10 ^ -o.Decimals) or 1
	local decimals = o.Decimals or decimalsOf(inc)
	local mult = 10 ^ decimals
	local window = self.Window

	local function fmt(v)
		return string.format("%." .. decimals .. "f", v)
	end

	local value = math.clamp(o.Default or min, min, max)
	local row, _, line = newRow(self, 68)
	label({
		Text = o.Title or "Slider",
		Font = Enum.Font.GothamBold,
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -100, 0, 24),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})

	local box = create("TextBox", {
		Text = fmt(value),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Theme.Text,
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.2,
		ClearTextOnFocus = true,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(64, 24),
		Parent = row,
	})
	corner(box, 8)
	local boxLine = stroke(box, 1, 0.8, true)

	local hit = create("TextButton", {
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 36),
		Size = UDim2.new(1, -28, 0, 28),
		Parent = row,
	})
	hoverable(row, line, hit)
	local track = create("Frame", {
		Position = UDim2.fromScale(0, 0.5),
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.new(1, 0, 0, 8),
		BackgroundColor3 = Theme.Field,
		BorderSizePixel = 0,
		Parent = hit,
	})
	corner(track, 4)
	local function alphaOf(v)
		if max == min then
			return 0
		end
		return (v - min) / (max - min)
	end
	local fill = create("Frame", {
		Size = UDim2.fromScale(alphaOf(value), 1),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = track,
	})
	corner(fill, 4)
	gradient(fill, 0)
	local knob = create("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromScale(1, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = fill,
	})
	corner(knob, 8)
	local knobRing = stroke(knob, 2.5, 1, true)

	-- floating bubble that shows the value while dragging
	local bubble = create("Frame", {
		Size = UDim2.fromOffset(54, 22),
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 0, -2),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = knob,
	})
	corner(bubble, 7)
	gradient(bubble, 0)
	local bubbleText = label({
		Text = fmt(value),
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = bubble,
	})

	local api = {}
	local function setValue(v, silent)
		v = min + math.floor((v - min) / inc + 0.5) * inc
		v = math.floor(v * mult + 0.5) / mult
		v = math.clamp(v, min, max)
		tween(fill, { Size = UDim2.fromScale(alphaOf(v), 1) }, 0.12, Enum.EasingStyle.Quad)
		local changed = v ~= value
		value = v
		box.Text = fmt(value)
		bubbleText.Text = fmt(value)
		if changed and not silent then
			fire(o.Callback, value)
		end
	end
	function api:Set(v, silent)
		setValue(v, silent)
	end
	function api:Get()
		return value
	end

	box.Focused:Connect(function()
		tween(boxLine, { Transparency = 0.1 }, 0.2)
	end)
	box.FocusLost:Connect(function()
		tween(boxLine, { Transparency = 0.8 }, 0.25)
		local n = tonumber(box.Text)
		if n then
			setValue(n)
		else
			box.Text = fmt(value)
		end
	end)

	local function fromX(x)
		local a = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
		setValue(min + a * (max - min))
	end

	local dragging = false
	hit.InputBegan:Connect(function(input)
		if isPress(input) then
			dragging = true
			tween(knob, { Size = UDim2.fromOffset(20, 20) }, 0.2, Enum.EasingStyle.Back)
			tween(knobRing, { Transparency = 0 }, 0.2)
			tween(bubble, { BackgroundTransparency = 0.05, Position = UDim2.new(0.5, 0, 0, -6) }, 0.25, Enum.EasingStyle.Back)
			tween(bubbleText, { TextTransparency = 0 }, 0.2)
			fromX(input.Position.X)
		end
	end)
	table.insert(
		window.Connections,
		UserInputService.InputEnded:Connect(function(input)
			if dragging and isPress(input) then
				dragging = false
				tween(knob, { Size = UDim2.fromOffset(16, 16) }, 0.25, Enum.EasingStyle.Back)
				tween(knobRing, { Transparency = 1 }, 0.25)
				tween(bubble, { BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0, -2) }, 0.2)
				tween(bubbleText, { TextTransparency = 1 }, 0.15)
			end
		end)
	)
	table.insert(
		window.Connections,
		UserInputService.InputChanged:Connect(function(input)
			if dragging and isMove(input) then
				fromX(input.Position.X)
			end
		end)
	)

	if o.Default ~= nil then
		fire(o.Callback, value)
	end
	return api
end

--// KEYBIND -----------------------------------------------------------------
-- Callback fires when the bound key is pressed. Optional Changed(key) fires on rebind.
function Container:NewKeybind(o)
	o = o or {}
	local key = o.Default or Enum.KeyCode.Unknown
	local listening = false
	local window = self.Window

	local hasDesc = o.Description and o.Description ~= ""
	local row, _, line = newRow(self, hasDesc and 54 or 40)
	titleAndDesc(row, o, "Keybind", 130)

	local button = create("TextButton", {
		Text = key.Name,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		TextColor3 = Theme.SubText,
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.2,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(92, 26),
		Position = UDim2.new(1, -12, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Parent = row,
	})
	corner(button, 8)
	local chip = stroke(button, 1.2, 0.8, true)
	hoverable(row, line, button)

	button.MouseButton1Click:Connect(function()
		listening = true
		button.Text = "press a key…"
		tween(chip, { Transparency = 0 }, 0.2)
		tween(button, { TextColor3 = Theme.Text }, 0.2)
	end)

	local api = {}
	function api:Set(k)
		key = k
		button.Text = k.Name
	end
	function api:Get()
		return key
	end

	table.insert(
		window.Connections,
		UserInputService.InputBegan:Connect(function(input, processed)
			if listening and input.UserInputType == Enum.UserInputType.Keyboard then
				listening = false
				if input.KeyCode ~= Enum.KeyCode.Escape then
					key = input.KeyCode
					fire(o.Changed, key)
				end
				button.Text = key.Name
				tween(chip, { Transparency = 0.8 }, 0.25)
				tween(button, { TextColor3 = Theme.SubText }, 0.25)
			elseif not processed and not listening and input.KeyCode == key and key ~= Enum.KeyCode.Unknown then
				fire(o.Callback, key)
			end
		end)
	)
	return api
end

--// DROPDOWN ----------------------------------------------------------------
function Container:NewDropdown(o)
	o = o or {}
	local data = o.Data or {}
	local current = o.Default
	local open = false
	local ITEM_H, GAP, COLLAPSED = 30, 4, 72

	local container = create("Frame", {
		Size = UDim2.new(1, 0, 0, COLLAPSED),
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = CARD_BASE,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = nextOrder(self),
		Parent = self.List,
	})
	corner(container, 12)
	local line = stroke(container, 1.2, STROKE_BASE, true)

	label({
		Text = o.Title or "Dropdown",
		Font = Enum.Font.GothamBold,
		Position = UDim2.fromOffset(14, 8),
		Size = UDim2.new(1, -28, 0, 20),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = container,
	})

	local field = create("TextButton", {
		Position = UDim2.fromOffset(10, 34),
		Size = UDim2.new(1, -20, 0, 30),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.15,
		Text = "",
		AutoButtonColor = false,
		Parent = container,
	})
	corner(field, 9)
	local fieldLine = stroke(field, 1.2, 0.75, true)
	local valueLabel = label({
		Text = current ~= nil and tostring(current) or "Select…",
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(1, -40, 1, 0),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = field,
	})
	local arrow = label({
		Text = "›",
		Font = Enum.Font.GothamBold,
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -16, 0.5, -1),
		Size = UDim2.fromOffset(20, 20),
		Rotation = 90,
		Parent = field,
	})
	gradient(arrow, 0)

	field.MouseEnter:Connect(function()
		tween(fieldLine, { Transparency = open and 0 or 0.4 }, 0.2)
	end)
	field.MouseLeave:Connect(function()
		tween(fieldLine, { Transparency = open and 0.15 or 0.75 }, 0.25)
	end)

	local list = create("ScrollingFrame", {
		Position = UDim2.fromOffset(10, COLLAPSED),
		Size = UDim2.new(1, -20, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = Theme.AccentA,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = container,
	})
	create("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder, Parent = list })

	local buttons = {}
	local api = {}

	local function listHeight()
		return math.min(#data, 5) * (ITEM_H + GAP)
	end

	local function paint()
		for _, entry in ipairs(buttons) do
			local selected = entry.item == current
			tween(entry.button, {
				TextColor3 = selected and WHITE or Theme.SubText,
				BackgroundTransparency = selected and 0.35 or 1,
			}, 0.2)
			tween(entry.dot, { BackgroundTransparency = selected and 0 or 1 }, 0.25)
		end
		valueLabel.Text = current ~= nil and tostring(current) or "Select…"
	end

	local function setOpen(state)
		open = state
		local h = listHeight()
		tween(container, { Size = UDim2.new(1, 0, 0, state and (COLLAPSED + h + 8) or COLLAPSED) }, 0.4)
		tween(list, { Size = UDim2.new(1, -20, 0, h) }, 0.4)
		tween(arrow, { Rotation = state and -90 or 90 }, 0.4, Enum.EasingStyle.Back)
		tween(line, { Transparency = state and 0.45 or STROKE_BASE }, 0.3)
		tween(fieldLine, { Transparency = state and 0.15 or 0.75 }, 0.3)
	end

	local function rebuild()
		for _, entry in ipairs(buttons) do
			entry.button:Destroy()
		end
		buttons = {}
		for i, item in ipairs(data) do
			local b = create("TextButton", {
				Size = UDim2.new(1, -4, 0, ITEM_H),
				BackgroundColor3 = Theme.Field,
				BackgroundTransparency = 1,
				Text = tostring(item),
				Font = Enum.Font.GothamMedium,
				TextSize = 12,
				TextColor3 = Theme.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
				AutoButtonColor = false,
				LayoutOrder = i,
				Parent = list,
			})
			corner(b, 8)
			create("UIPadding", { PaddingLeft = UDim.new(0, 28), Parent = b })
			local dot = create("Frame", {
				Size = UDim2.fromOffset(8, 8),
				Position = UDim2.new(0, -18, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Parent = b,
			})
			corner(dot, 4)
			gradient(dot, 45)
			b.MouseEnter:Connect(function()
				if item ~= current then
					tween(b, { TextColor3 = Theme.Text, BackgroundTransparency = 0.6 }, 0.15)
				end
			end)
			b.MouseLeave:Connect(function()
				if item ~= current then
					tween(b, { TextColor3 = Theme.SubText, BackgroundTransparency = 1 }, 0.15)
				end
			end)
			b.MouseButton1Click:Connect(function()
				api:Set(item)
				setOpen(false)
			end)
			table.insert(buttons, { button = b, item = item, dot = dot })
		end
		paint()
		if open then
			setOpen(true)
		end
	end

	function api:Set(item, silent)
		current = item
		paint()
		if not silent then
			fire(o.Callback, item)
		end
	end
	function api:Get()
		return current
	end
	function api:Refresh(newData)
		data = newData or {}
		rebuild()
	end

	field.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	rebuild()
	if current ~= nil then
		fire(o.Callback, current)
	end
	return api
end

--// NOTIFICATIONS -----------------------------------------------------------
local NotifyHolder
local notifyCount = 0

local function getHolder()
	if NotifyHolder and NotifyHolder.Parent then
		return NotifyHolder
	end
	local gui = create("ScreenGui", {
		Name = "AuroraNotifications",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 100,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	mount(gui)
	NotifyHolder = create("Frame", {
		Size = UDim2.new(0, 300, 1, -32),
		Position = UDim2.new(1, -16, 1, -16),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	create("UIListLayout", {
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		Parent = NotifyHolder,
	})
	return NotifyHolder
end

function Library.Notification()
	local N = {}

	function N.new(o)
		o = o or {}
		local duration = o.Duration or 4
		notifyCount += 1

		local wrapper = create("Frame", {
			Size = UDim2.new(1, 0, 0, 68),
			BackgroundTransparency = 1,
			LayoutOrder = notifyCount,
			Parent = getHolder(),
		})
		local card = create("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.new(1, 40, 0, 0),
			BackgroundColor3 = Theme.BackgroundBottom,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = wrapper,
		})
		corner(card, 14)
		stroke(card, 1.2, 0.45, true)

		-- vertical accent bar on the left
		local accent = create("Frame", {
			Size = UDim2.new(0, 4, 1, 0),
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = card,
		})
		gradient(accent, 90)

		local textX = 18
		local img = asset(o.Icon)
		if img then
			create("ImageLabel", {
				BackgroundTransparency = 1,
				Image = img,
				Size = UDim2.fromOffset(24, 24),
				Position = UDim2.new(0, 18, 0.5, -2),
				AnchorPoint = Vector2.new(0, 0.5),
				Parent = card,
			})
			textX = 54
		end
		label({
			Text = o.Title or "Notification",
			Font = Enum.Font.GothamBold,
			Position = UDim2.new(0, textX, 0, 10),
			Size = UDim2.new(1, -textX - 10, 0, 18),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = card,
		})
		label({
			Text = o.Description or "",
			TextSize = 12,
			TextColor3 = Theme.SubText,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.new(0, textX, 0, 29),
			Size = UDim2.new(1, -textX - 10, 0, 28),
			Parent = card,
		})

		local bar = create("Frame", {
			Size = UDim2.new(1, 0, 0, 3),
			Position = UDim2.new(0, 0, 1, -3),
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = card,
		})
		gradient(bar, 0)

		tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.6, Enum.EasingStyle.Back)
		tween(bar, { Size = UDim2.new(0, 0, 0, 3) }, duration, Enum.EasingStyle.Linear)

		local closed = false
		local function dismiss()
			if closed then
				return
			end
			closed = true
			tween(card, { Position = UDim2.new(1, 40, 0, 0) }, 0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
				.Completed:Once(function()
					tween(wrapper, { Size = UDim2.new(1, 0, 0, 0) }, 0.25).Completed:Once(function()
						wrapper:Destroy()
					end)
				end)
		end
		task.delay(duration, dismiss)

		local click = create("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			Parent = card,
		})
		click.MouseButton1Click:Connect(dismiss)

		return { Close = dismiss }
	end

	return N
end

return Library

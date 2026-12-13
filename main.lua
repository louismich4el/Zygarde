local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Library = {}
Library.__index = Library

local Container = {}
Container.__index = Container

local Presets = {
	Zygarde = {
		Tint = Color3.fromRGB(6, 24, 16),
		AccentA = Color3.fromRGB(0, 235, 120),
		AccentB = Color3.fromRGB(170, 255, 50),
		Text = Color3.fromRGB(236, 255, 244),
		SubText = Color3.fromRGB(146, 212, 174),
	},
	Cyberware = {
		Tint = Color3.fromRGB(34, 8, 10),
		AccentA = Color3.fromRGB(255, 40, 56),
		AccentB = Color3.fromRGB(255, 196, 0),
		Text = Color3.fromRGB(255, 228, 224),
		SubText = Color3.fromRGB(92, 214, 210),
	},
	Sakura = {
		Tint = Color3.fromRGB(36, 16, 26),
		AccentA = Color3.fromRGB(240, 98, 168),
		AccentB = Color3.fromRGB(251, 176, 214),
		Text = Color3.fromRGB(255, 240, 247),
		SubText = Color3.fromRGB(222, 160, 190),
	},
	Crimson = {
		Tint = Color3.fromRGB(30, 8, 12),
		AccentA = Color3.fromRGB(200, 16, 46),
		AccentB = Color3.fromRGB(251, 113, 133),
		Text = Color3.fromRGB(255, 236, 238),
		SubText = Color3.fromRGB(214, 150, 160),
	},
	Aurora = {
		Tint = Color3.fromRGB(14, 16, 28),
		AccentA = Color3.fromRGB(45, 212, 255),
		AccentB = Color3.fromRGB(168, 85, 247),
		Text = Color3.fromRGB(238, 244, 255),
		SubText = Color3.fromRGB(150, 170, 214),
	},
	Ocean = {
		Tint = Color3.fromRGB(8, 22, 34),
		AccentA = Color3.fromRGB(14, 165, 233),
		AccentB = Color3.fromRGB(45, 212, 191),
		Text = Color3.fromRGB(232, 248, 255),
		SubText = Color3.fromRGB(120, 184, 206),
	},
	Midnight = {
		Tint = Color3.fromRGB(10, 10, 22),
		AccentA = Color3.fromRGB(129, 140, 248),
		AccentB = Color3.fromRGB(196, 181, 253),
		Text = Color3.fromRGB(238, 238, 255),
		SubText = Color3.fromRGB(150, 150, 196),
	},
	Sunset = {
		Tint = Color3.fromRGB(28, 14, 16),
		AccentA = Color3.fromRGB(251, 146, 60),
		AccentB = Color3.fromRGB(244, 63, 94),
		Text = Color3.fromRGB(255, 242, 232),
		SubText = Color3.fromRGB(214, 168, 140),
	},
	Purple = {
		Tint = Color3.fromRGB(20, 14, 34),
		AccentA = Color3.fromRGB(139, 92, 246),
		AccentB = Color3.fromRGB(236, 72, 153),
		Text = Color3.fromRGB(246, 238, 255),
		SubText = Color3.fromRGB(186, 160, 222),
	},
	Blue = {
		Tint = Color3.fromRGB(11, 19, 36),
		AccentA = Color3.fromRGB(56, 189, 248),
		AccentB = Color3.fromRGB(99, 102, 241),
		Text = Color3.fromRGB(234, 244, 255),
		SubText = Color3.fromRGB(132, 170, 214),
	},
	Gold = {
		Tint = Color3.fromRGB(28, 22, 8),
		AccentA = Color3.fromRGB(245, 158, 11),
		AccentB = Color3.fromRGB(253, 224, 71),
		Text = Color3.fromRGB(255, 248, 226),
		SubText = Color3.fromRGB(206, 184, 120),
	},
	Mono = {
		Tint = Color3.fromRGB(18, 18, 20),
		AccentA = Color3.fromRGB(148, 153, 163),
		AccentB = Color3.fromRGB(226, 229, 234),
		Text = Color3.fromRGB(245, 245, 247),
		SubText = Color3.fromRGB(160, 162, 168),
	},
}
Presets.Green = Presets.Zygarde
Presets.Red = Presets.Crimson
Library.Themes = Presets
Library.ThemeNames = { "Zygarde", "Cyberware", "Sakura", "Crimson", "Aurora", "Ocean", "Midnight", "Sunset", "Purple", "Blue", "Gold", "Mono" }

local Theme = {}

local function applyTheme(spec)
	local p = {}
	for k, v in pairs(Presets.Zygarde) do
		if k ~= "Text" and k ~= "SubText" then
			p[k] = v
		end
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
	Theme.BackgroundTop = p.Tint:Lerp(white, 0.05)
	Theme.BackgroundBottom = p.Tint:Lerp(black, 0.3)
	Theme.Card = p.Tint:Lerp(p.AccentA, 0.08):Lerp(white, 0.12)
	Theme.Field = p.Tint:Lerp(black, 0.45)
	Theme.Text = p.Text or Color3.fromRGB(244, 246, 250)
	Theme.SubText = p.SubText or p.Tint:Lerp(white, 0.66)
end
applyTheme("Zygarde")

local WHITE = Color3.new(1, 1, 1)
local DANGER_A, DANGER_B = Color3.fromRGB(239, 68, 68), Color3.fromRGB(251, 113, 133)
local CARD_BASE = 0.55
local STROKE_BASE = 0.78
local TAB_SIZE, TAB_GAP, RAIL_PAD = 40, 6, 8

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
	l.TextSize = 14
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

local LUCIDE_URL = "https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"
local lucideLib

local function getLucide()
	if lucideLib == nil then
		local ok, lib = pcall(function()
			return loadstring(game:HttpGet(LUCIDE_URL))()
		end)
		lucideLib = (ok and type(lib) == "table") and lib or false
	end
	return lucideLib or nil
end

local function applyIcon(image, spec)
	if spec == nil or spec == "" then
		return false
	end
	if type(spec) == "string" and spec:match("^[%a][%w%-]*$") then
		local lib = getLucide()
		local data = lib and lib.GetAsset(spec)
		if data and data.Url then
			image.Image = data.Url
			if data.ImageRectSize then
				image.ImageRectSize = data.ImageRectSize
				image.ImageRectOffset = data.ImageRectOffset
			end
			return true
		end
		return false
	end
	local img = asset(spec)
	if img then
		image.Image = img
		return true
	end
	return false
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
	local target = self.CurrentSection or self
	target.Order = target.Order + 1
	return (target.Base or 0) + target.Order
end

local function collectFade(root)
	local items = {}
	local function add(obj, prop)
		local v = obj[prop]
		if v < 1 then
			items[#items + 1] = { obj = obj, prop = prop, value = v }
		end
	end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiObject") then
			add(d, "BackgroundTransparency")
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				add(d, "TextTransparency")
			elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
				add(d, "ImageTransparency")
			elseif d:IsA("ScrollingFrame") then
				add(d, "ScrollBarImageTransparency")
			end
		elseif d:IsA("UIStroke") then
			add(d, "Transparency")
		end
	end
	return items
end

local function fadeIn(items, time)
	for _, it in ipairs(items) do
		if it.obj.Parent then
			it.obj[it.prop] = 1
			tween(it.obj, { [it.prop] = it.value }, time)
		end
	end
end

local function fadeOut(items, time)
	for _, it in ipairs(items) do
		if it.obj.Parent then
			tween(it.obj, { [it.prop] = 1 }, time)
		end
	end
end

local function restore(items)
	for _, it in ipairs(items) do
		if it.obj.Parent then
			it.obj[it.prop] = it.value
		end
	end
end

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
	local line = stroke(row, 1, STROKE_BASE, true)
	return row, line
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
		Position = UDim2.new(0, 14, 0, hasDesc and 9 or 0),
		Size = UDim2.new(1, -rightPad, 0, hasDesc and 20 or row.Size.Y.Offset),
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = row,
	})
	if hasDesc then
		label({
			Text = o.Description,
			TextSize = 12,
			TextColor3 = Theme.SubText,
			Position = UDim2.new(0, 14, 0, 29),
			Size = UDim2.new(1, -rightPad, 0, 16),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = row,
		})
	end
	return hasDesc
end

local function isPhone(vp)
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return true
	end
	return math.min(vp.X, vp.Y) < 500
end

local function fitScale(vp, size, opts)
	local userScale = opts.Scale or 1
	if opts.AutoScale == false then
		return userScale
	end
	local w, h = size.X.Offset, size.Y.Offset
	if size.X.Scale ~= 0 or size.Y.Scale ~= 0 or w <= 0 or h <= 0 then
		return userScale
	end
	local fit = math.min(1, (vp.X - 24) / w, (vp.Y - 24) / h)
	return math.max(fit, 0.5) * userScale
end

function Library.new(opts)
	if type(opts) == "string" then
		opts = { Title = opts }
	end
	opts = opts or {}
	applyTheme(opts.Theme)
	local baseName = opts.Name or "ZygardeUI"

	local self = setmetatable({
		Tabs = {},
		Current = nil,
		State = "open",
		WindowShown = true,
		BoxShown = false,
		Connections = {},
		Anonymous = opts.Anonymous == true,
		NameRefresh = {},
		Flags = {},
		ThemeName = (type(opts.Theme) == "string" and opts.Theme) or (opts.Theme == nil and "Zygarde") or "Custom",
	}, Library)

	local gui = create("ScreenGui", {
		Name = baseName,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	})
	mount(gui)
	self.Gui = gui

	local camera = workspace.CurrentCamera
	local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local phone = isPhone(vp)
	local fullSize = opts.Size or (phone and UDim2.fromOffset(560, 340) or UDim2.fromOffset(660, 420))
	self.FullSize = fullSize
	self.IsPhone = phone
	self.BaseScale = fitScale(vp, fullSize, opts)

	local main = create("Frame", {
		Name = "Main",
		Size = fullSize,
		Position = UDim2.fromOffset(math.floor(vp.X / 2), math.floor(vp.Y / 2)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = gui,
	})
	corner(main, 18)
	local scale = create("UIScale", { Scale = self.BaseScale * 0.92, Parent = main })
	local border = create("UIStroke", {
		Thickness = 1.2,
		Color = WHITE,
		Transparency = 0.45,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = main,
	})
	local borderGradient = gradient(border, 0)
	self.Main, self.Scale = main, scale

	local bg = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = opts.Transparency or 0,
		BorderSizePixel = 0,
		Parent = main,
	})
	corner(bg, 18)
	create("UIGradient", {
		Color = ColorSequence.new(Theme.BackgroundTop, Theme.BackgroundBottom),
		Rotation = 90,
		Parent = bg,
	})

	local wash = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = main,
	})
	corner(wash, 18)
	local washGradient = gradient(wash, 35)
	washGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.8),
		NumberSequenceKeypoint.new(1, 0.95),
	})

	local rule = create("Frame", {
		Size = UDim2.new(1, -28, 0, 1),
		Position = UDim2.fromOffset(14, 51),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.55,
		BorderSizePixel = 0,
		Parent = main,
	})
	gradient(rule, 0)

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
		Text = opts.Title or "Zygarde",
		Font = Enum.Font.GothamBold,
		TextSize = 17,
		TextColor3 = WHITE,
		Size = UDim2.new(0.6, 0, 0, 22),
		Parent = topbar,
	})
	gradient(title, 0)
	local desc = label({
		Text = opts.Description or "",
		TextSize = 12,
		TextColor3 = Theme.SubText,
		Size = UDim2.new(0.5, 0, 0, 14),
		Visible = false,
		Parent = topbar,
	})
	self.TitleLabel, self.Logo = title, logo

	local function layoutHeader()
		local x = logo.Visible and 52 or 16
		local hasDesc = desc.Text ~= ""
		title.AnchorPoint = Vector2.new(0, hasDesc and 0 or 0.5)
		title.Position = UDim2.new(0, x, 0, hasDesc and 7 or 26)
		desc.Position = UDim2.new(0, x, 0, 29)
		desc.Visible = hasDesc
	end
	function self:SetLogo(id)
		local img = asset(id)
		Library.NotificationIcon = img
		logo.Image = img or ""
		logo.Visible = img ~= nil
		local parts = self.BoxParts
		if parts then
			parts.logo.Image = img or ""
			parts.logo.Visible = img ~= nil
			parts.letter.Visible = img == nil
		end
		layoutHeader()
	end
	function self:SetTitle(text)
		title.Text = tostring(text)
		local parts = self.BoxParts
		if parts then
			parts.letter.Text = string.upper(string.sub(title.Text, 1, 1))
		end
		layoutHeader()
	end
	self:SetLogo(opts.Logo)

	local function topButton(text, xOff)
		local b = create("TextButton", {
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 17,
			TextColor3 = Theme.SubText,
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0.7,
			Size = UDim2.fromOffset(28, 28),
			Position = UDim2.new(1, xOff, 0.5, 0),
			AnchorPoint = Vector2.new(1, 0.5),
			AutoButtonColor = false,
			Parent = topbar,
		})
		corner(b, 14)
		b.MouseEnter:Connect(function()
			tween(b, { BackgroundTransparency = 0.2, TextColor3 = Theme.Text }, 0.2)
		end)
		b.MouseLeave:Connect(function()
			tween(b, { BackgroundTransparency = 0.7, TextColor3 = Theme.SubText }, 0.2)
		end)
		return b
	end
	local closeBtn = topButton("×", -14)
	local minBtn = topButton("–", -48)
	closeBtn.MouseButton1Click:Connect(function()
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
			self:SetState("box")
		else
			self:SetState("hidden")
		end
	end)
	minBtn.MouseButton1Click:Connect(function()
		self:SetState("box")
	end)

	local rail = create("Frame", {
		Position = UDim2.fromOffset(10, 56),
		Size = UDim2.new(0, 56, 1, -66),
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = 0.65,
		BorderSizePixel = 0,
		Parent = main,
	})
	corner(rail, 16)
	stroke(rail, 1, 0.88, true)
	self.Rail = rail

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
		stroke(avatar, 1.5, 0.15, true)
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

	self.Content = create("Frame", {
		Position = UDim2.fromOffset(78, 58),
		Size = UDim2.new(1, -90, 1, -68),
		BackgroundTransparency = 1,
		Parent = main,
	})

	local tip = create("Frame", {
		Size = UDim2.fromOffset(80, 28),
		BackgroundColor3 = Theme.BackgroundBottom,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Parent = main,
	})
	corner(tip, 8)
	local tipStroke = stroke(tip, 1, 1, true)
	local tipLabel = label({
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = tip,
	})
	local tipToken = 0
	function self:HookTip(btn, text)
		btn.MouseEnter:Connect(function()
			tipToken += 1
			local shown = type(text) == "function" and text() or text
			local w = TextService:GetTextSize(shown, 13, Enum.Font.GothamBold, Vector2.new(300, 20)).X + 26
			tipLabel.Text = shown
			tip.Size = UDim2.fromOffset(w, 28)
			local y = math.floor(btn.AbsolutePosition.Y - main.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2 - 14)
			tip.Position = UDim2.fromOffset(66, y)
			tip.Visible = true
			tween(tip, { BackgroundTransparency = 0.1, Position = UDim2.fromOffset(74, y) }, 0.25)
			tween(tipStroke, { Transparency = 0.5 }, 0.25)
			tween(tipLabel, { TextTransparency = 0 }, 0.25)
		end)
		btn.MouseLeave:Connect(function()
			tipToken += 1
			local mine = tipToken
			tween(tip, { BackgroundTransparency = 1 }, 0.15)
			tween(tipStroke, { Transparency = 1 }, 0.15)
			tween(tipLabel, { TextTransparency = 1 }, 0.15).Completed:Once(function()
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
			self:HookTip(hit, function()
				return self:GetDisplayName() .. "  @" .. self:GetUsername()
			end)
		end
	end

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
						startPos.X.Offset + math.floor(d.X),
						startPos.Y.Scale,
						startPos.Y.Offset + math.floor(d.Y)
					),
				}, 0.09, Enum.EasingStyle.Linear)
			end
		end)
	)

	self.ToggleKey = opts.Keybind or Enum.KeyCode.LeftControl
	table.insert(
		self.Connections,
		UserInputService.InputBegan:Connect(function(input, processed)
			if not processed and input.KeyCode == self.ToggleKey then
				if self.State == "open" then
					self:SetState("box")
				else
					self:SetState("open")
				end
			end
		end)
	)

	local BOX = 52
	local box = create("Frame", {
		Name = "Box",
		Size = UDim2.fromOffset(BOX, BOX),
		Position = UDim2.fromOffset(16, 80),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Visible = false,
		Parent = gui,
	})
	corner(box, 16)
	create("UIGradient", {
		Color = ColorSequence.new(Theme.BackgroundTop, Theme.BackgroundBottom),
		Rotation = 90,
		Parent = box,
	})
	local boxScale = create("UIScale", { Scale = 0.4, Parent = box })
	local boxRing = stroke(box, 2, 0.1, true)
	local boxRingGradient = boxRing:FindFirstChildOfClass("UIGradient")
	local boxLogo = create("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(34, 34),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		Parent = box,
	})
	corner(boxLogo, 9)
	local boxLetter = label({
		Text = string.upper(string.sub(title.Text, 1, 1)),
		Font = Enum.Font.GothamBold,
		TextSize = 24,
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.fromScale(1, 1),
		Parent = box,
	})
	gradient(boxLetter, 45)
	local boxHit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = box,
	})
	self.BoxParts = { frame = box, scale = boxScale, ring = boxRing, logo = boxLogo, letter = boxLetter }
	self:SetLogo(opts.Logo)

	local boxDrag = { active = false, moved = false }
	boxHit.InputBegan:Connect(function(input)
		if isPress(input) then
			boxDrag.active, boxDrag.moved = true, false
			boxDrag.start, boxDrag.pos = input.Position, box.Position
			tween(boxScale, { Scale = 0.94 }, 0.1)
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End and boxDrag.active then
					boxDrag.active = false
					tween(boxScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
					if not boxDrag.moved then
						self:SetState("open")
					end
				end
			end)
		end
	end)
	boxHit.MouseEnter:Connect(function()
		if not boxDrag.active then
			tween(boxScale, { Scale = 1.08 }, 0.2, Enum.EasingStyle.Back)
		end
	end)
	boxHit.MouseLeave:Connect(function()
		if not boxDrag.active then
			tween(boxScale, { Scale = 1 }, 0.25)
		end
	end)
	table.insert(
		self.Connections,
		UserInputService.InputChanged:Connect(function(input)
			if boxDrag.active and isMove(input) then
				local d = input.Position - boxDrag.start
				if d.Magnitude > 6 then
					boxDrag.moved = true
				end
				if boxDrag.moved then
					local cam = workspace.CurrentCamera
					local size = cam and cam.ViewportSize or Vector2.new(1280, 720)
					local x = math.clamp(boxDrag.pos.X.Offset + math.floor(d.X), 0, size.X - BOX)
					local y = math.clamp(boxDrag.pos.Y.Offset + math.floor(d.Y), 0, size.Y - BOX)
					tween(box, { Position = UDim2.fromOffset(x, y) }, 0.09, Enum.EasingStyle.Linear)
				end
			end
		end)
	)

	table.insert(
		self.Connections,
		RunService.Heartbeat:Connect(function()
			borderGradient.Rotation = (os.clock() * 25) % 360
			boxRingGradient.Rotation = (os.clock() * 60) % 360
		end)
	)

	local folderName = opts.ConfigFolder
	if not folderName then
		folderName = string.gsub(title.Text, "[^%w_%- ]", "")
	end
	if folderName == "" then
		folderName = "UILibrary"
	end
	self.ConfigSupported = type(writefile) == "function"
		and type(readfile) == "function"
		and type(isfile) == "function"
		and type(isfolder) == "function"
		and type(makefolder) == "function"
		and type(listfiles) == "function"
	self.ConfigDir = folderName .. "/configs"
	self.AutoPath = folderName .. "/autoload.txt"
	self.WhitelistCallback = opts.OnWhitelistChanged
	if opts.Dashboard then
		self:Dashboard(type(opts.Dashboard) == "table" and opts.Dashboard or nil)
	end
	self:BuildSettings()
	if self.ConfigSupported then
		task.defer(function()
			self:LoadAutoConfig()
		end)
	end

	fadeIn(collectFade(main), 0.45)
	tween(scale, { Scale = self.BaseScale }, 0.6, Enum.EasingStyle.Back)

	if camera then
		table.insert(
			self.Connections,
			camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local size = camera.ViewportSize
				local center = UDim2.fromOffset(math.floor(size.X / 2), math.floor(size.Y / 2))
				self.BaseScale = fitScale(size, fullSize, opts)
				main.Position = center
				if self.OpenPos then
					self.OpenPos = center
				end
				if self.WindowShown then
					tween(scale, { Scale = self.BaseScale }, 0.3)
				end
			end)
		)
	end

	return self
end

local BOX_SIZE = 52

local function placeBox(self, x, y)
	local camera = workspace.CurrentCamera
	local size = camera and camera.ViewportSize or Vector2.new(1280, 720)
	x = math.clamp(math.floor(x), 0, size.X - BOX_SIZE)
	y = math.clamp(math.floor(y), 0, size.Y - BOX_SIZE)
	self.BoxParts.frame.Position = UDim2.fromOffset(x, y)
end

local function boxCenter(self)
	local p = self.BoxParts.frame.Position
	return UDim2.fromOffset(p.X.Offset + BOX_SIZE / 2, p.Y.Offset + BOX_SIZE / 2)
end

local function showBox(self)
	if self.BoxShown then
		return
	end
	self.BoxShown = true
	self.BoxToken = (self.BoxToken or 0) + 1
	local b = self.BoxParts
	b.frame.Visible = true
	b.scale.Scale = 0.4
	b.frame.BackgroundTransparency = 1
	b.ring.Transparency = 1
	b.logo.ImageTransparency = 1
	b.letter.TextTransparency = 1
	tween(b.scale, { Scale = 1 }, 0.5, Enum.EasingStyle.Back)
	tween(b.frame, { BackgroundTransparency = 0 }, 0.3)
	tween(b.ring, { Transparency = 0.1 }, 0.3)
	tween(b.logo, { ImageTransparency = 0 }, 0.3)
	tween(b.letter, { TextTransparency = 0 }, 0.3)
end

local function hideBox(self)
	if not self.BoxShown then
		return
	end
	self.BoxShown = false
	self.BoxToken = (self.BoxToken or 0) + 1
	local token = self.BoxToken
	local b = self.BoxParts
	tween(b.scale, { Scale = 0.4 }, 0.25)
	tween(b.frame, { BackgroundTransparency = 1 }, 0.25)
	tween(b.ring, { Transparency = 1 }, 0.25)
	tween(b.logo, { ImageTransparency = 1 }, 0.25)
	tween(b.letter, { TextTransparency = 1 }, 0.25)
	task.delay(0.3, function()
		if self.BoxToken == token and not self.BoxShown then
			b.frame.Visible = false
		end
	end)
end

local function showWindow(self, center)
	if self.WindowShown then
		return
	end
	self.WindowShown = true
	self.HideToken = (self.HideToken or 0) + 1
	local main = self.Main
	main.Visible = true
	if self.Fading then
		for _, it in ipairs(self.Fading) do
			if it.obj.Parent then
				tween(it.obj, { [it.prop] = it.value }, 0.35)
			end
		end
		self.Fading = nil
	else
		fadeIn(collectFade(main), 0.4)
	end
	if center then
		main.Position = center
		self.Scale.Scale = self.BaseScale * 0.12
	end
	tween(main, { Position = self.OpenPos or main.Position }, 0.55)
	tween(self.Scale, { Scale = self.BaseScale }, 0.55, Enum.EasingStyle.Back)
end

local function hideWindow(self, center)
	if not self.WindowShown then
		return
	end
	self.WindowShown = false
	local main = self.Main
	self.OpenPos = main.Position
	self.Fading = collectFade(main)
	fadeOut(self.Fading, 0.3)
	if center then
		tween(main, { Position = center }, 0.4)
		tween(self.Scale, { Scale = self.BaseScale * 0.12 }, 0.4)
	else
		tween(self.Scale, { Scale = self.BaseScale * 0.94 }, 0.3)
	end
	self.HideToken = (self.HideToken or 0) + 1
	local token = self.HideToken
	task.delay(0.45, function()
		if self.HideToken == token and not self.WindowShown and self.Fading then
			restore(self.Fading)
			self.Fading = nil
			main.Visible = false
			main.Position = self.OpenPos
			self.Scale.Scale = self.BaseScale * 0.92
		end
	end)
end

function Library:SetState(state)
	local prev = self.State
	if state == prev then
		return
	end
	self.State = state
	if state == "open" then
		local center
		if prev == "box" then
			center = boxCenter(self)
		end
		hideBox(self)
		showWindow(self, center)
	elseif state == "box" then
		if prev == "open" then
			local ap = self.Main.AbsolutePosition
			placeBox(self, ap.X + 10, ap.Y + 10)
			hideWindow(self, boxCenter(self))
			task.delay(0.25, function()
				if self.State == "box" then
					showBox(self)
				end
			end)
		else
			showBox(self)
		end
	else
		if prev == "open" then
			hideWindow(self, nil)
		else
			hideBox(self)
		end
	end
end

function Library:Toggle(state)
	if state == nil then
		state = self.State ~= "open"
	end
	self:SetState(state and "open" or "hidden")
end

function Library:Minimize(state)
	if state == nil then
		state = self.State == "open"
	end
	self:SetState(state and "box" or "open")
end

function Library:Notify(o)
	return Library.Notification().new(o)
end

function Library:Destroy()
	Library.NotificationIcon = nil
	for _, c in ipairs(self.Connections) do
		c:Disconnect()
	end
	self.Gui:Destroy()
end

local function slotOf(window, tab)
	if tab.IsSettings then
		return #window.Tabs + 1
	end
	return tab.Index
end

local function slotPosition(window, tab)
	return UDim2.fromOffset(RAIL_PAD, RAIL_PAD + (slotOf(window, tab) - 1) * (TAB_SIZE + TAB_GAP))
end

local function activateTab(window, tab)
	if window.Current == tab then
		return
	end
	local old = window.Current
	local target = slotPosition(window, tab)
	if old then
		old.Page.Visible = false
		old.SetColor(Theme.SubText)
	else
		window.Indicator.Position = target
	end
	window.Current = tab
	tween(window.Indicator, { Position = target, BackgroundTransparency = 0.15 }, 0.5, Enum.EasingStyle.Back)
	tab.SetColor(WHITE)

	tab.Page.Position = UDim2.fromOffset(0, 16)
	tab.Page.Visible = true
	fadeIn(collectFade(tab.Page), 0.45)
	tween(tab.Page, { Position = UDim2.fromOffset(0, 0) }, 0.45)
end

local function createTab(window, o, isSettings)
	o = o or {}
	local tab = setmetatable({
		Window = window,
		Order = 0,
		Index = isSettings and 0 or (#window.Tabs + 1),
		IsSettings = isSettings or false,
		Title = o.Title or "Tab",
		NoAutoFlag = isSettings or false,
	}, Container)
	tab.Root = tab

	local button = create("TextButton", {
		Size = UDim2.fromOffset(TAB_SIZE, TAB_SIZE),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		LayoutOrder = isSettings and 1000 or tab.Index,
		Parent = window.TabHolder,
	})

	local setColor
	local ic = create("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(22, 22),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = Theme.SubText,
		Parent = button,
	})
	if applyIcon(ic, o.Icon) then
		setColor = function(c)
			tween(ic, { ImageColor3 = c }, 0.25)
		end
	else
		ic:Destroy()
		local g = label({
			Text = string.upper(string.sub(o.Title or "?", 1, 1)),
			Font = Enum.Font.GothamBold,
			TextSize = 18,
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
		if window.Current ~= tab then
			setColor(Theme.Text)
		end
	end)
	button.MouseLeave:Connect(function()
		if window.Current ~= tab then
			setColor(Theme.SubText)
		end
	end)
	window:HookTip(button, o.Title or "Tab")

	local page = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = false,
		Parent = window.Content,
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
	create("UIPadding", {
		PaddingLeft = UDim.new(0, 2),
		PaddingTop = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		Parent = list,
	})

	tab.List, tab.Page, tab.TabButton = list, page, button
	if not isSettings then
		table.insert(window.Tabs, tab)
	end

	button.MouseButton1Click:Connect(function()
		activateTab(window, tab)
	end)
	if not isSettings then
		if window.Current then
			tween(window.Indicator, { Position = slotPosition(window, window.Current) }, 0.4, Enum.EasingStyle.Back)
		else
			activateTab(window, tab)
		end
	end
	return tab
end

function Library:NewTab(o)
	return createTab(self, o, false)
end

function Library:Tab(title, icon, description)
	return self:NewTab({ Title = title, Icon = icon, Description = description })
end

local function registerFlag(container, o, kind, api)
	local flag = o.Flag
	if flag == false then
		return
	end
	local window = container.Window
	if not flag then
		local root = container.Root
		if root.NoAutoFlag then
			return
		end
		local base = root.Title .. "/" .. (o.Title or kind)
		flag = base
		local n = 1
		while window.Flags[flag] do
			n += 1
			flag = base .. " " .. n
		end
	end
	api.Kind = kind
	window.Flags[flag] = api
end

local function cleanName(text)
	text = string.gsub(tostring(text or ""), "[^%w_%- ]", "")
	text = string.gsub(text, "^%s+", "")
	text = string.gsub(text, "%s+$", "")
	return text
end

local function ensureFolder(path)
	local current = ""
	for part in string.gmatch(path, "[^/]+") do
		current = current == "" and part or (current .. "/" .. part)
		if not isfolder(current) then
			makefolder(current)
		end
	end
end

local function paletteList()
	local a, b = Theme.AccentA, Theme.AccentB
	return {
		a,
		b,
		Theme.BackgroundTop,
		Theme.BackgroundBottom,
		Theme.Card,
		Theme.Field,
		Theme.Text,
		Theme.SubText,
		a:Lerp(Theme.Field, 0.5),
		b:Lerp(Theme.Field, 0.5),
		DANGER_A:Lerp(Theme.Field, 0.45),
		DANGER_B:Lerp(Theme.Field, 0.45),
	}
end

local function mapColor(color, old, new)
	for i = 1, #old do
		if color == old[i] then
			return new[i]
		end
	end
	return color
end

local function recolor(root, old, new)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("UIGradient") then
			local list, changed = {}, false
			for i, kp in ipairs(d.Color.Keypoints) do
				local c = mapColor(kp.Value, old, new)
				if c ~= kp.Value then
					changed = true
				end
				list[i] = ColorSequenceKeypoint.new(kp.Time, c)
			end
			if changed then
				d.Color = ColorSequence.new(list)
			end
		elseif d:IsA("UIStroke") then
			d.Color = mapColor(d.Color, old, new)
		elseif d:IsA("GuiObject") then
			d.BackgroundColor3 = mapColor(d.BackgroundColor3, old, new)
			if d:IsA("TextBox") then
				d.TextColor3 = mapColor(d.TextColor3, old, new)
				d.PlaceholderColor3 = mapColor(d.PlaceholderColor3, old, new)
			elseif d:IsA("TextLabel") or d:IsA("TextButton") then
				d.TextColor3 = mapColor(d.TextColor3, old, new)
			elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
				d.ImageColor3 = mapColor(d.ImageColor3, old, new)
			elseif d:IsA("ScrollingFrame") then
				d.ScrollBarImageColor3 = mapColor(d.ScrollBarImageColor3, old, new)
			end
		end
	end
end

function Library:SetTheme(spec)
	if type(spec) == "string" and not Presets[spec] then
		return false
	end
	local old = paletteList()
	applyTheme(spec)
	recolor(self.Gui, old, paletteList())
	self.ThemeName = type(spec) == "string" and spec or "Custom"
	if self.ThemeDropdown and type(spec) == "string" then
		self.ThemeDropdown:Set(spec, true)
	end
	return true
end

function Library:GetTheme()
	return self.ThemeName
end

function Library:ListConfigs()
	local names = {}
	if not self.ConfigSupported then
		return names
	end
	pcall(function()
		ensureFolder(self.ConfigDir)
		for _, path in ipairs(listfiles(self.ConfigDir)) do
			local name = string.match(path, "([^/\\]+)%.json$")
			if name then
				names[#names + 1] = name
			end
		end
	end)
	table.sort(names)
	return names
end

function Library:SaveConfig(name)
	name = cleanName(name)
	if not self.ConfigSupported or name == "" then
		return false
	end
	local data = { flags = {}, togglekey = self.ToggleKey.Name }
	if type(self.ThemeName) == "string" and Presets[self.ThemeName] then
		data.theme = self.ThemeName
	end
	for flag, api in pairs(self.Flags) do
		local value = api:Get()
		if api.Kind == "key" then
			value = value and value.Name
		end
		data.flags[flag] = value
	end
	local ok = pcall(function()
		ensureFolder(self.ConfigDir)
		writefile(self.ConfigDir .. "/" .. name .. ".json", HttpService:JSONEncode(data))
	end)
	return ok
end

function Library:LoadConfig(name)
	name = cleanName(name)
	if not self.ConfigSupported or name == "" then
		return false
	end
	local path = self.ConfigDir .. "/" .. name .. ".json"
	local ok, data = pcall(function()
		if not isfile(path) then
			return nil
		end
		return HttpService:JSONDecode(readfile(path))
	end)
	if not ok or type(data) ~= "table" then
		return false
	end
	if type(data.theme) == "string" and Presets[data.theme] then
		self:SetTheme(data.theme)
		if self.ThemeDropdown then
			self.ThemeDropdown:Set(data.theme, true)
		end
	end
	if type(data.togglekey) == "string" then
		local okKey, keyCode = pcall(function()
			return Enum.KeyCode[data.togglekey]
		end)
		if okKey and keyCode then
			self.ToggleKey = keyCode
			if self.ToggleKeybind then
				self.ToggleKeybind:Set(keyCode)
			end
		end
	end
	for flag, value in pairs(data.flags or {}) do
		local api = self.Flags[flag]
		if api then
			if api.Kind == "key" then
				local okKey, keyCode = pcall(function()
					return Enum.KeyCode[value]
				end)
				if okKey and keyCode then
					api:Set(keyCode)
				end
			else
				api:Set(value)
			end
		end
	end
	return true
end

function Library:DeleteConfig(name)
	name = cleanName(name)
	if not self.ConfigSupported or name == "" or type(delfile) ~= "function" then
		return false
	end
	local ok = pcall(function()
		delfile(self.ConfigDir .. "/" .. name .. ".json")
	end)
	return ok
end

function Library:SetAutoload(name)
	if not self.ConfigSupported then
		return false
	end
	local ok = pcall(function()
		ensureFolder(string.match(self.AutoPath, "^(.*)/[^/]+$") or "")
		if name then
			writefile(self.AutoPath, cleanName(name))
		elseif isfile(self.AutoPath) then
			if type(delfile) == "function" then
				delfile(self.AutoPath)
			else
				writefile(self.AutoPath, "")
			end
		end
	end)
	return ok
end

function Library:GetAutoload()
	if not self.ConfigSupported then
		return nil
	end
	local name
	pcall(function()
		if isfile(self.AutoPath) then
			name = cleanName(readfile(self.AutoPath))
		end
	end)
	if not name or name == "" then
		return nil
	end
	return name
end

function Library:LoadAutoConfig()
	local name = self:GetAutoload()
	if not name then
		return false
	end
	local loaded = self:LoadConfig(name)
	if loaded and self.ConfigUI then
		self.ConfigUI.list:Refresh(self:ListConfigs())
		self.ConfigUI.list:Set(name, true)
		self.ConfigUI.sync()
	end
	return loaded
end

local STAT_GREEN = Color3.fromRGB(74, 222, 128)
local STAT_YELLOW = Color3.fromRGB(250, 204, 21)
local STAT_RED = Color3.fromRGB(248, 113, 113)

local function formatDuration(seconds)
	seconds = math.floor(seconds)
	local hours = math.floor(seconds / 3600)
	local minutes = math.floor((seconds % 3600) / 60)
	if hours > 0 then
		return string.format("%dh %02dm", hours, minutes)
	end
	return string.format("%dm %02ds", minutes, seconds % 60)
end

local function escapeRich(text)
	return (string.gsub(text, "[&<>\"']", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;",
		['"'] = "&quot;",
		["'"] = "&apos;",
	}))
end

local function rgbOf(color)
	return string.format("rgb(%d,%d,%d)", math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255))
end

local function localTime(token, fallback, offset)
	if offset then
		local okOffset, textOffset = pcall(function()
			return DateTime.fromUnixTimestamp(DateTime.now().UnixTimestamp + offset * 3600):FormatUniversalTime(token, "en-us")
		end)
		if okOffset and type(textOffset) == "string" then
			return textOffset
		end
	end
	local ok, text = pcall(function()
		return DateTime.now():FormatLocalTime(token, "en-us")
	end)
	if ok and type(text) == "string" then
		return text
	end
	return os.date(fallback)
end

local function getPing()
	local ok, value = pcall(function()
		return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()
	end)
	if ok and type(value) == "number" then
		return value
	end
	local ok2, seconds = pcall(function()
		return Players.LocalPlayer:GetNetworkPing()
	end)
	if ok2 and type(seconds) == "number" then
		return seconds * 2000
	end
	return nil
end

local function getDevice()
	if UserInputService.VREnabled then
		return "VR"
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "Mobile"
	end
	if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then
		return "Console"
	end
	return "PC"
end

local function getPeriod(hour)
	if hour >= 5 and hour < 12 then
		return "Morning", "Good morning", "Hope your morning is off to a good start."
	elseif hour >= 12 and hour < 17 then
		return "Afternoon", "Good afternoon", "Hope your afternoon is going well."
	elseif hour >= 17 and hour < 21 then
		return "Evening", "Good evening", "Hope your evening is a chill one."
	end
	return "Night", "Good night", "Hope you get some rest soon."
end

function Library:GetDisplayName()
	local player = Players.LocalPlayer
	local name = player and player.DisplayName or "Player"
	if self.Anonymous then
		return string.rep("*", #name)
	end
	return name
end

function Library:GetUsername()
	local player = Players.LocalPlayer
	local name = player and player.Name or "Player"
	if self.Anonymous then
		return string.rep("*", #name)
	end
	return name
end

function Library:IsAnonymous()
	return self.Anonymous
end

function Library:SetAnonymous(state)
	self.Anonymous = state and true or false
	for _, refresh in ipairs(self.NameRefresh) do
		refresh()
	end
	if self.AnonymousToggle and self.AnonymousToggle:Get() ~= self.Anonymous then
		self.AnonymousToggle:Set(self.Anonymous, true)
	end
end

function Library:Dashboard(o)
	if self.DashboardTab then
		return self.DashboardTab
	end
	o = o or {}
	local localPlayer = Players.LocalPlayer
	local tab = createTab(self, {
		Title = o.Title or "Dashboard",
		Icon = o.Icon or "layout-dashboard",
	}, false)
	self.DashboardTab = tab

	local hero = create("Frame", {
		Size = UDim2.new(1, 0, 0, 120),
		BackgroundColor3 = Theme.Card,
		BackgroundTransparency = CARD_BASE,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(tab),
		Parent = tab.List,
	})
	corner(hero, 12)
	stroke(hero, 1.2, STROKE_BASE, true)
	local heroWash = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = hero,
	})
	corner(heroWash, 12)
	local heroGradient = gradient(heroWash, 160)
	heroGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.97),
		NumberSequenceKeypoint.new(1, 0.82),
	})

	local greetingIcon = create("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.fromOffset(18, 15),
		ImageColor3 = Theme.SubText,
		Visible = false,
		Parent = hero,
	})
	local greeting = label({
		Text = "Hello",
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		RichText = true,
		TextColor3 = Theme.SubText,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.fromOffset(18, 14),
		Size = UDim2.new(1, -250, 0, 18),
		Parent = hero,
	})

	local timeLabel = label({
		Text = "00:00",
		Font = Enum.Font.GothamBold,
		TextSize = 44,
		RichText = true,
		TextColor3 = WHITE,
		Position = UDim2.fromOffset(18, 36),
		Size = UDim2.fromOffset(260, 52),
		Parent = hero,
	})
	gradient(timeLabel, 0)
	local dateLabel = label({
		Text = "",
		TextSize = 12,
		TextColor3 = Theme.SubText,
		Position = UDim2.fromOffset(18, 90),
		Size = UDim2.new(1, -250, 0, 16),
		Parent = hero,
	})

	local meters = create("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -18, 0, 16),
		Size = UDim2.new(0, 200, 1, -32),
		Parent = hero,
	})

	local function meter(y, title)
		label({
			Text = title,
			TextSize = 12,
			TextColor3 = Theme.SubText,
			Position = UDim2.fromOffset(0, y),
			Size = UDim2.new(0.5, 0, 0, 16),
			Parent = meters,
		})
		local value = label({
			Text = "-",
			Font = Enum.Font.GothamBold,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.new(0.5, 0, 0, y),
			Size = UDim2.new(0.5, 0, 0, 16),
			Parent = meters,
		})
		local track = create("Frame", {
			Position = UDim2.fromOffset(0, y + 22),
			Size = UDim2.new(1, 0, 0, 6),
			BackgroundColor3 = Theme.Field,
			BackgroundTransparency = 0.2,
			BorderSizePixel = 0,
			Parent = meters,
		})
		corner(track, 3)
		local fill = create("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = track,
		})
		corner(fill, 3)
		gradient(fill, 0)
		return value, fill
	end

	local pingValue, pingFill = meter(8, "Ping")
	local fpsValue, fpsFill = meter(56, "FPS")

	local cards = create("Frame", {
		Size = UDim2.new(1, 0, 0, 124),
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(tab),
		Parent = tab.List,
	})
	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = cards,
	})

	local function infoCard(order, title)
		local card = create("Frame", {
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = CARD_BASE,
			BorderSizePixel = 0,
			LayoutOrder = order,
			Parent = cards,
		})
		corner(card, 12)
		stroke(card, 1.2, STROKE_BASE, true)
		local bar = create("Frame", {
			Size = UDim2.fromOffset(3, 14),
			Position = UDim2.fromOffset(14, 14),
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = card,
		})
		corner(bar, 2)
		gradient(bar, 90)
		label({
			Text = title,
			Font = Enum.Font.GothamBold,
			Position = UDim2.fromOffset(26, 8),
			Size = UDim2.new(1, -40, 0, 26),
			Parent = card,
		})
		local count = 0
		return function(name)
			count += 1
			local y = 36 + (count - 1) * 28
			if count > 1 then
				create("Frame", {
					Size = UDim2.new(1, -28, 0, 1),
					Position = UDim2.fromOffset(14, y),
					BackgroundColor3 = WHITE,
					BackgroundTransparency = 0.9,
					BorderSizePixel = 0,
					Parent = card,
				})
			end
			label({
				Text = name,
				TextSize = 12,
				TextColor3 = Theme.SubText,
				Position = UDim2.fromOffset(14, y),
				Size = UDim2.new(0.5, -14, 0, 28),
				Parent = card,
			})
			return label({
				Text = "-",
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Position = UDim2.new(0.5, 0, 0, y),
				Size = UDim2.new(0.5, -14, 0, 28),
				Parent = card,
			})
		end
	end

	local addServer = infoCard(1, "Server")
	local playersValue = addServer("Players")
	local uptimeValue = addServer("Uptime")
	local regionValue = addServer("Region")

	local addYou = infoCard(2, "You")
	local sessionValue = addYou("Session")
	local ageValue = addYou("Account age")
	local deviceValue = addYou("Device")

	local sessionStart = os.clock()
	local frames, accumulated, fps = 0, 0, 0
	table.insert(
		self.Connections,
		RunService.Heartbeat:Connect(function(dt)
			frames += 1
			accumulated += dt
		end)
	)

	regionValue.Text = "..."
	task.spawn(function()
		local ok, code = pcall(function()
			return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(localPlayer)
		end)
		if ok and type(code) == "string" and code ~= "" then
			regionValue.Text = code
			return
		end
		local locale = game:GetService("LocalizationService").RobloxLocaleId
		regionValue.Text = string.upper(string.match(locale, "%-(%a+)$") or "N/A")
	end)

	deviceValue.Text = getDevice()
	local okAge, age = pcall(function()
		return localPlayer.AccountAge
	end)
	ageValue.Text = okAge and (age .. " days") or "-"

	local greetingWord = "Hello"
	local function updateGreeting()
		greeting.Text = string.format(
			'%s, <font color="%s"><b>%s</b></font>',
			greetingWord,
			rgbOf(Theme.Text),
			escapeRich(self:GetDisplayName())
		)
	end

	local periodIcons = { Morning = "sunrise", Afternoon = "sun", Evening = "sunset", Night = "moon" }
	local lastIcon
	local function setPeriodIcon(name)
		if name == lastIcon then
			return
		end
		lastIcon = name
		greetingIcon.ImageRectOffset = Vector2.new(0, 0)
		greetingIcon.ImageRectSize = Vector2.new(0, 0)
		local ok = applyIcon(greetingIcon, periodIcons[name])
		greetingIcon.Visible = ok
		greeting.Position = UDim2.fromOffset(ok and 40 or 18, 14)
	end
	table.insert(self.NameRefresh, updateGreeting)

	local function update()
		local offset = o.UTCOffset
		local hour = tonumber(localTime("H", "%H", offset)) or 12
		local periodName, word = getPeriod(hour)
		greetingWord = word
		setPeriodIcon(periodName)
		updateGreeting()

		local colon = (math.floor(os.clock() * 2) % 2 == 0) and ":" or '<font transparency="0.65">:</font>'
		timeLabel.Text = string.format(
			'%s%s%s<font size="18" transparency="0.35">:%s</font>',
			localTime("HH", "%H", offset),
			colon,
			localTime("mm", "%M", offset),
			localTime("ss", "%S", offset)
		)
		dateLabel.Text = localTime("dddd, D MMMM YYYY", "%A, %d %B %Y", offset)

		local ping = getPing()
		if ping then
			pingValue.Text = math.floor(ping + 0.5) .. " ms"
			pingValue.TextColor3 = ping < 80 and STAT_GREEN or (ping < 150 and STAT_YELLOW or STAT_RED)
			tween(pingFill, { Size = UDim2.fromScale(math.max(1 - math.clamp(ping / 250, 0, 1), 0.04), 1) }, 0.4)
		else
			pingValue.Text = "-"
			pingValue.TextColor3 = Theme.Text
			tween(pingFill, { Size = UDim2.fromScale(0, 1) }, 0.4)
		end

		if accumulated > 0 then
			fps = frames / accumulated
			frames, accumulated = 0, 0
		end
		fpsValue.Text = math.floor(fps + 0.5) .. ""
		fpsValue.TextColor3 = fps >= 55 and STAT_GREEN or (fps >= 30 and STAT_YELLOW or STAT_RED)
		tween(fpsFill, { Size = UDim2.fromScale(math.max(math.clamp(fps / 144, 0, 1), 0.04), 1) }, 0.4)

		playersValue.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
		uptimeValue.Text = formatDuration(workspace.DistributedGameTime)
		sessionValue.Text = formatDuration(os.clock() - sessionStart)
	end

	pcall(update)
	task.spawn(function()
		while self.Gui.Parent do
			task.wait(0.5)
			if self.WindowShown and tab.Page.Visible then
				pcall(update)
			end
		end
	end)

	return tab
end

function Library:IsWhitelisted(player)
	return self.PlayerWhitelist ~= nil and self.PlayerWhitelist:Has(player)
end
Library.Whitelisted = Library.IsWhitelisted

function Library:GetWhitelist()
	if self.PlayerWhitelist then
		return self.PlayerWhitelist:Get()
	end
	return {}
end

function Library:AddWhitelist(name)
	if self.PlayerWhitelist then
		self.PlayerWhitelist:Add(name)
	end
end

function Library:RemoveWhitelist(name)
	if self.PlayerWhitelist then
		self.PlayerWhitelist:Remove(name)
	end
end

function Library:SetWhitelist(list, silent)
	if self.PlayerWhitelist then
		self.PlayerWhitelist:Set(list, silent)
	end
end

function Library:ClearWhitelist()
	self:SetWhitelist({})
end

function Library:BuildSettings()
	local tab = createTab(self, {
		Title = "Settings",
		Description = "appearance, interface and configuration",
		Icon = "settings",
	}, true)
	self.SettingsTab = tab

	local appearance = tab:NewSection({ Title = "Appearance" })
	self.ThemeDropdown = appearance:NewDropdown({
		Title = "Theme",
		Data = Library.ThemeNames,
		Default = self.ThemeName ~= "Custom" and self.ThemeName or nil,
		Callback = function(name)
			if name ~= self.ThemeName then
				self:SetTheme(name)
			end
		end,
	})

	local interface = tab:NewSection({ Title = "Interface" })
	self.ToggleKeybind = interface:NewKeybind({
		Title = "Toggle UI key",
		Description = "Shrinks the window to the logo box, press again to open it",
		Default = self.ToggleKey,
		Changed = function(key)
			self.ToggleKey = key
		end,
	})
	self.AnonymousToggle = interface:NewToggle({
		Title = "Anonymous mode",
		Description = "Hides your username in the UI and shows stars instead",
		Default = self.Anonymous,
		Flag = "__anonymous",
		Callback = function(state)
			self:SetAnonymous(state)
		end,
	})
	interface:NewButton({
		Title = "Minimize to logo box",
		Callback = function()
			self:SetState("box")
		end,
	})
	interface:NewButton({
		Title = "Destroy UI",
		Description = "Removes the window completely",
		Style = "Danger",
		Callback = function()
			self:Destroy()
		end,
	})

	local whitelist = tab:NewSection({ Title = "Whitelist" })
	whitelist:NewLabel("Players selected here are skipped by scripts that check Window:IsWhitelisted(player).")
	self.PlayerWhitelist = whitelist:NewPlayerList({
		Title = "Whitelisted players",
		Flag = "__whitelist",
		Callback = function(list)
			fire(self.WhitelistCallback, list)
		end,
	})

	whitelist:NewButton({
		Title = "Clear whitelist",
		Description = "Removes every player from the list",
		Style = "Danger",
		Callback = function()
			local count = #self:GetWhitelist()
			if count == 0 then
				self:Notify({ Title = "Whitelist", Description = "The whitelist is already empty", Duration = 3 })
			else
				self:ClearWhitelist()
				self:Notify({
					Title = "Whitelist",
					Description = "Removed " .. count .. (count == 1 and " player" or " players"),
					Duration = 3,
				})
			end
		end,
	})

	local config = tab:NewSection({ Title = "Configuration" })
	if not self.ConfigSupported then
		config:NewLabel("Saving configs needs an executor with file support, which is not available here.")
		return
	end

	local function say(text)
		self:Notify({ Title = "Configuration", Description = text, Duration = 3 })
	end

	local nameBox = config:NewTextbox({
		Title = "Config name",
		Placeholder = "my-config",
	})
	local list = config:NewDropdown({
		Title = "Saved configs",
		Data = self:ListConfigs(),
	})
	local autoDropdown

	local function sync()
		local names = { "None" }
		for _, n in ipairs(self:ListConfigs()) do
			names[#names + 1] = n
		end
		autoDropdown:Refresh(names)
		autoDropdown:Set(self:GetAutoload() or "None", true)
	end

	config:NewButton({
		Title = "Create config",
		Description = "Saves every flagged component under the name above",
		Callback = function()
			local name = cleanName(nameBox:Get())
			if name == "" then
				say("Type a config name first")
			elseif self:SaveConfig(name) then
				list:Refresh(self:ListConfigs())
				list:Set(name, true)
				sync()
				say("Saved " .. name)
			else
				say("Could not save " .. name)
			end
		end,
	})
	config:NewButton({
		Title = "Load selected",
		Callback = function()
			local name = list:Get()
			if not name then
				say("Select a config first")
			elseif self:LoadConfig(name) then
				say("Loaded " .. name)
			else
				say("Could not load " .. name)
			end
		end,
	})
	config:NewButton({
		Title = "Overwrite selected",
		Callback = function()
			local name = list:Get()
			if not name then
				say("Select a config first")
			elseif self:SaveConfig(name) then
				say("Overwrote " .. name)
			else
				say("Could not save " .. name)
			end
		end,
	})
	config:NewButton({
		Title = "Delete selected",
		Style = "Danger",
		Callback = function()
			local name = list:Get()
			if not name then
				say("Select a config first")
			elseif self:DeleteConfig(name) then
				if self:GetAutoload() == name then
					self:SetAutoload(nil)
				end
				list:Refresh(self:ListConfigs())
				list:Set(nil, true)
				sync()
				say("Deleted " .. name)
			else
				say("Could not delete " .. name)
			end
		end,
	})
	config:NewButton({
		Title = "Refresh list",
		Callback = function()
			list:Refresh(self:ListConfigs())
			sync()
		end,
	})

	config:NewLabel("Autoload applies the chosen config every time the script starts.")
	autoDropdown = config:NewDropdown({
		Title = "Autoload config",
		Data = { "None" },
		Callback = function(name)
			if name == "None" then
				self:SetAutoload(nil)
				say("Autoload turned off")
			else
				self:SetAutoload(name)
				say("Autoload set to " .. name)
			end
		end,
	})
	sync()
	self.ConfigUI = { list = list, sync = sync }
end

function Container:NewSection(o)
	if type(o) == "string" then
		o = { Title = o }
	end
	o = o or {}
	local root = self.Root
	root.SectionCount = (root.SectionCount or 0) + 1
	local base = root.SectionCount * 10000
	local section = setmetatable({
		Window = self.Window,
		Root = root,
		List = self.List,
		Order = 0,
		Base = base,
	}, Container)
	root.CurrentSection = section
	local wrap = create("Frame", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		LayoutOrder = base,
		Parent = self.List,
	})
	local bar = create("Frame", {
		Size = UDim2.fromOffset(3, 14),
		Position = UDim2.fromOffset(2, 22),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = wrap,
	})
	corner(bar, 2)
	gradient(bar, 90)
	local headingText = label({
		Text = o.Title or "Section",
		Font = Enum.Font.GothamBold,
		TextColor3 = WHITE,
		Position = UDim2.fromOffset(14, 11),
		Size = UDim2.new(1, -14, 0, 22),
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = wrap,
	})
	gradient(headingText, 0)
	return section
end

function Container:NewLabel(text)
	if type(text) == "table" then
		text = text.Title or text.Text
	end
	local l = label({
		Text = tostring(text or ""),
		TextSize = 13,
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
Container.NewTitle = Container.NewLabel

function Container:NewButton(o)
	o = o or {}
	local hasDesc = o.Description and o.Description ~= ""
	local style = o.Style or "Default"
	local filled = style == "Solid" or style == "Danger"
	local row, line = newRow(self, hasDesc and 54 or 40)
	local scale = create("UIScale", { Parent = row })
	local baseWash = filled and 0.1 or 0.78
	local hoverWash = filled and 0 or 0.55
	local baseLine = 0.6
	local hoverLine = filled and 0.25 or 0.2
	line.Transparency = baseLine
	local fillA, fillB
	if style == "Solid" then
		fillA = Theme.AccentA:Lerp(Theme.Field, 0.5)
		fillB = Theme.AccentB:Lerp(Theme.Field, 0.5)
	elseif style == "Danger" then
		local redA, redB = DANGER_A, DANGER_B
		fillA = redA:Lerp(Theme.Field, 0.45)
		fillB = redB:Lerp(Theme.Field, 0.45)
		local lineGradient = line:FindFirstChildOfClass("UIGradient")
		if lineGradient then
			lineGradient.Color = ColorSequence.new(redA, redB)
		end
	end

	local wash = create("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = WHITE,
		BackgroundTransparency = baseWash,
		BorderSizePixel = 0,
		Parent = row,
	})
	corner(wash, 12)
	local washGradient = gradient(wash, 0)
	if fillA then
		washGradient.Color = ColorSequence.new(fillA, fillB)
	end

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
			TextSize = 12,
			TextColor3 = filled and Theme.Text or Theme.SubText,
			TextTransparency = filled and 0.25 or 0,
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
		tween(wash, { BackgroundTransparency = hoverWash }, 0.25)
		tween(line, { Transparency = hoverLine }, 0.25)
		tween(washGradient, { Rotation = 30 }, 0.5)
	end)
	hit.MouseLeave:Connect(function()
		tween(wash, { BackgroundTransparency = baseWash }, 0.3)
		tween(line, { Transparency = baseLine }, 0.3)
		tween(washGradient, { Rotation = 0 }, 0.5)
	end)
	hit.MouseButton1Down:Connect(function()
		tween(scale, { Scale = 0.97 }, 0.12)
	end)
	hit.MouseButton1Up:Connect(function()
		tween(scale, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
	end)
	hit.MouseButton1Click:Connect(function()
		tween(wash, { BackgroundTransparency = filled and 0.3 or 0.4 }, 0.08).Completed:Once(function()
			tween(wash, { BackgroundTransparency = hoverWash }, 0.35)
		end)
		fire(o.Callback)
	end)
end

function Container:NewToggle(o)
	o = o or {}
	local state = o.Default or false
	local hasDesc = o.Description and o.Description ~= ""
	local row, line = newRow(self, hasDesc and 54 or 40)
	titleAndDesc(row, o, "Toggle", 84)

	local switch = create("Frame", {
		Size = UDim2.fromOffset(44, 24),
		Position = UDim2.new(1, -14, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.2,
		BorderSizePixel = 0,
		Parent = row,
	})
	corner(switch, 12)
	stroke(switch, 1, 0.85, false)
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
	create("UIStroke", {
		Thickness = 1,
		Color = Color3.new(0, 0, 0),
		Transparency = 0.6,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = knob,
	})
	local knobScale = create("UIScale", { Parent = knob })

	local hit = create("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		Parent = row,
	})
	local function lineBase()
		return state and 0.35 or STROKE_BASE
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
	registerFlag(self, o, "toggle", api)
	return api
end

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
	local row, line = newRow(self, 68)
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
		TextSize = 13,
		TextColor3 = Theme.Text,
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		ClearTextOnFocus = true,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 8),
		Size = UDim2.fromOffset(64, 24),
		Parent = row,
	})
	corner(box, 8)
	local boxLine = stroke(box, 1, 0.85, true)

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
		Size = UDim2.new(1, 0, 0, 6),
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		Parent = hit,
	})
	corner(track, 3)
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
	corner(fill, 3)
	gradient(fill, 0)
	local knob = create("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.fromScale(1, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Parent = fill,
	})
	corner(knob, 7)
	local knobRing = stroke(knob, 2.5, 1, true)

	local bubble = create("Frame", {
		Size = UDim2.fromOffset(56, 24),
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
		TextSize = 12,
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
		tween(boxLine, { Transparency = 0.85 }, 0.25)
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
			self.List.ScrollingEnabled = false
			tween(knob, { Size = UDim2.fromOffset(18, 18) }, 0.2, Enum.EasingStyle.Back)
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
				self.List.ScrollingEnabled = true
				tween(knob, { Size = UDim2.fromOffset(14, 14) }, 0.25, Enum.EasingStyle.Back)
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
	registerFlag(self, o, "slider", api)
	return api
end

function Container:NewKeybind(o)
	o = o or {}
	local key = o.Default or Enum.KeyCode.Unknown
	local listening = false
	local window = self.Window

	local hasDesc = o.Description and o.Description ~= ""
	local row, line = newRow(self, hasDesc and 54 or 40)
	titleAndDesc(row, o, "Keybind", 140)

	local button = create("TextButton", {
		Text = key.Name,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Theme.SubText,
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		AutoButtonColor = false,
		Size = UDim2.fromOffset(100, 26),
		Position = UDim2.new(1, -12, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Parent = row,
	})
	corner(button, 8)
	local chip = stroke(button, 1, 0.85, true)
	hoverable(row, line, button)

	button.MouseButton1Click:Connect(function()
		listening = true
		button.Text = "press a key..."
		tween(chip, { Transparency = 0.1 }, 0.2)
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
				tween(chip, { Transparency = 0.85 }, 0.25)
				tween(button, { TextColor3 = Theme.SubText }, 0.25)
			elseif not processed and not listening and input.KeyCode == key and key ~= Enum.KeyCode.Unknown then
				fire(o.Callback, key)
			end
		end)
	)
	registerFlag(self, o, "key", api)
	return api
end

function Container:NewTextbox(o)
	o = o or {}
	local hasDesc = o.Description and o.Description ~= ""
	local row, line = newRow(self, hasDesc and 54 or 40)
	titleAndDesc(row, o, "Textbox", 210)

	local box = create("TextBox", {
		Text = tostring(o.Default or ""),
		PlaceholderText = o.Placeholder or "",
		PlaceholderColor3 = Theme.SubText,
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = Theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = o.ClearOnFocus == true,
		ClipsDescendants = true,
		BackgroundColor3 = Theme.Field,
		BackgroundTransparency = 0.35,
		Size = UDim2.fromOffset(186, 26),
		Position = UDim2.new(1, -12, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Parent = row,
	})
	corner(box, 8)
	create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = box })
	local chip = stroke(box, 1, 0.85, true)
	hoverable(row, line, box)

	box.Focused:Connect(function()
		tween(chip, { Transparency = 0.1 }, 0.2)
	end)

	local api = {}
	function api:Set(v, silent)
		box.Text = tostring(v or "")
		if not silent then
			fire(o.Callback, box.Text)
		end
	end
	function api:Get()
		return box.Text
	end
	box.FocusLost:Connect(function(enterPressed)
		tween(chip, { Transparency = 0.85 }, 0.25)
		fire(o.Callback, box.Text, enterPressed)
	end)

	registerFlag(self, o, "text", api)
	return api
end

function Container:NewDropdown(o)
	o = o or {}
	local data = o.Data or {}
	local multi = o.Multi == true
	local current = o.Default
	local chosen = {}
	if multi then
		current = nil
		local defaults = type(o.Default) == "table" and o.Default or (o.Default ~= nil and { o.Default } or {})
		for _, v in ipairs(defaults) do
			chosen[v] = true
		end
	end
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
	local line = stroke(container, 1, STROKE_BASE, true)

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
		BackgroundTransparency = 0.3,
		Text = "",
		AutoButtonColor = false,
		Parent = container,
	})
	corner(field, 9)
	local fieldLine = stroke(field, 1, 0.82, true)
	local valueLabel = label({
		Text = "Select...",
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
		tween(fieldLine, { Transparency = open and 0.05 or 0.45 }, 0.2)
	end)
	field.MouseLeave:Connect(function()
		tween(fieldLine, { Transparency = open and 0.2 or 0.82 }, 0.25)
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

	local function selectedList()
		local out = {}
		for _, item in ipairs(data) do
			if chosen[item] then
				out[#out + 1] = item
			end
		end
		return out
	end

	local function isSelected(item)
		if multi then
			return chosen[item] == true
		end
		return item == current
	end

	local function listHeight()
		return math.min(#data, 5) * (ITEM_H + GAP)
	end

	local function paint()
		for _, entry in ipairs(buttons) do
			local selected = isSelected(entry.item)
			tween(entry.button, {
				TextColor3 = selected and WHITE or Theme.SubText,
				BackgroundTransparency = selected and 0.5 or 1,
			}, 0.2)
			tween(entry.dot, { BackgroundTransparency = selected and 0 or 1 }, 0.25)
		end
		if multi then
			local names = {}
			for i, item in ipairs(selectedList()) do
				names[i] = tostring(item)
			end
			valueLabel.Text = #names > 0 and table.concat(names, ", ") or "None selected"
		else
			valueLabel.Text = current ~= nil and tostring(current) or "Select..."
		end
	end

	local function setOpen(state)
		open = state
		local h = listHeight()
		tween(container, { Size = UDim2.new(1, 0, 0, state and (COLLAPSED + h + 8) or COLLAPSED) }, 0.4)
		tween(list, { Size = UDim2.new(1, -20, 0, h) }, 0.4)
		tween(arrow, { Rotation = state and -90 or 90 }, 0.4, Enum.EasingStyle.Back)
		tween(line, { Transparency = state and 0.5 or STROKE_BASE }, 0.3)
		tween(fieldLine, { Transparency = state and 0.2 or 0.82 }, 0.3)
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
				TextSize = 13,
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
				if not isSelected(item) then
					tween(b, { TextColor3 = Theme.Text, BackgroundTransparency = 0.7 }, 0.15)
				end
			end)
			b.MouseLeave:Connect(function()
				if not isSelected(item) then
					tween(b, { TextColor3 = Theme.SubText, BackgroundTransparency = 1 }, 0.15)
				end
			end)
			b.MouseButton1Click:Connect(function()
				if multi then
					chosen[item] = not chosen[item] or nil
					paint()
					fire(o.Callback, selectedList())
				else
					api:Set(item)
					setOpen(false)
				end
			end)
			table.insert(buttons, { button = b, item = item, dot = dot })
		end
		paint()
		if open then
			setOpen(true)
		end
	end

	function api:Set(item, silent)
		if multi then
			chosen = {}
			local values = type(item) == "table" and item or (item ~= nil and { item } or {})
			for _, v in ipairs(values) do
				chosen[v] = true
			end
			paint()
			if not silent then
				fire(o.Callback, selectedList())
			end
			return
		end
		current = item
		paint()
		if not silent then
			fire(o.Callback, item)
		end
	end
	function api:Get()
		if multi then
			return selectedList()
		end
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
	if multi then
		if o.Default ~= nil then
			fire(o.Callback, selectedList())
		end
	elseif current ~= nil then
		fire(o.Callback, current)
	end
	registerFlag(self, o, "dropdown", api)
	return api
end

function Container:NewPlayerList(o)
	o = o or {}
	local window = self.Window
	local localPlayer = Players.LocalPlayer
	local selected = {}
	for _, name in ipairs(o.Default or {}) do
		selected[tostring(name)] = true
	end

	local function sortNames(list)
		table.sort(list, function(x, y)
			return string.lower(x) < string.lower(y)
		end)
		return list
	end

	local function selectedArray()
		local out = {}
		for name in pairs(selected) do
			out[#out + 1] = name
		end
		return sortNames(out)
	end

	local function names()
		local out, seen = {}, {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= localPlayer then
				out[#out + 1] = player.Name
				seen[player.Name] = true
			end
		end
		for name in pairs(selected) do
			if not seen[name] then
				out[#out + 1] = name
			end
		end
		return sortNames(out)
	end

	local dropdown = self:NewDropdown({
		Title = o.Title or "Whitelisted players",
		Data = names(),
		Multi = true,
		Flag = false,
		Callback = function(list)
			selected = {}
			for _, name in ipairs(list) do
				selected[name] = true
			end
			fire(o.Callback, selectedArray())
		end,
	})

	local function refresh()
		dropdown:Refresh(names())
		dropdown:Set(selectedArray(), true)
	end
	refresh()

	table.insert(window.Connections, Players.PlayerAdded:Connect(refresh))
	table.insert(
		window.Connections,
		Players.PlayerRemoving:Connect(function()
			task.delay(0.5, refresh)
		end)
	)

	local api = {}
	function api:Get()
		return selectedArray()
	end
	function api:Has(player)
		local name = typeof(player) == "Instance" and player.Name or tostring(player)
		return selected[name] == true
	end
	function api:Set(list, silent)
		selected = {}
		for _, name in ipairs(type(list) == "table" and list or {}) do
			selected[tostring(name)] = true
		end
		refresh()
		if not silent then
			fire(o.Callback, selectedArray())
		end
	end
	function api:Add(name)
		selected[tostring(name)] = true
		refresh()
	end
	function api:Remove(name)
		selected[tostring(name)] = nil
		refresh()
	end
	function api:Refresh()
		refresh()
	end

	registerFlag(self, o, "dropdown", api)
	return api
end

function Container:Section(title)
	return self:NewSection({ Title = title })
end

function Container:Label(text)
	return self:NewLabel(text)
end

function Container:Toggle(title, default, callback)
	return self:NewToggle({ Title = title, Default = default, Callback = callback })
end

function Container:Button(title, callback, style)
	return self:NewButton({ Title = title, Callback = callback, Style = style })
end

function Container:Slider(title, min, max, default, callback, step)
	return self:NewSlider({
		Title = title,
		Min = min,
		Max = max,
		Default = default,
		Increment = step,
		Callback = callback,
	})
end

function Container:Dropdown(title, list, default, callback)
	return self:NewDropdown({ Title = title, Data = list, Default = default, Callback = callback })
end

function Container:MultiDropdown(title, list, defaults, callback)
	return self:NewDropdown({ Title = title, Data = list, Default = defaults, Multi = true, Callback = callback })
end

function Container:Keybind(title, key, callback)
	return self:NewKeybind({ Title = title, Default = key, Callback = callback })
end

function Container:Textbox(title, placeholder, callback)
	return self:NewTextbox({ Title = title, Placeholder = placeholder, Callback = callback })
end

function Container:PlayerList(title, callback)
	return self:NewPlayerList({ Title = title, Callback = callback })
end

local NotifyHolder
local notifyCount = 0

local function getHolder()
	if NotifyHolder and NotifyHolder.Parent then
		return NotifyHolder
	end
	local gui = create("ScreenGui", {
		Name = "ZygardeNotifications",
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
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Parent = wrapper,
		})
		corner(card, 14)
		stroke(card, 1, 0.5, true)

		local textX = 18
		local iconSpec = o.Icon
		if iconSpec == nil or iconSpec == "" then
			iconSpec = Library.NotificationIcon
		end
		if iconSpec then
			local ic = create("ImageLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.fromOffset(28, 28),
				Position = UDim2.new(0, 16, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				Parent = card,
			})
			corner(ic, 6)
			if applyIcon(ic, iconSpec) then
				textX = 54
			else
				ic:Destroy()
			end
		end
		label({
			Text = o.Title or "Notification",
			Font = Enum.Font.GothamBold,
			Position = UDim2.new(0, textX, 0, 9),
			Size = UDim2.new(1, -textX - 10, 0, 20),
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = card,
		})
		label({
			Text = o.Description or "",
			TextSize = 12,
			TextColor3 = Theme.SubText,
			TextWrapped = true,
			TextYAlignment = Enum.TextYAlignment.Top,
			Position = UDim2.new(0, textX, 0, 30),
			Size = UDim2.new(1, -textX - 10, 0, 26),
			Parent = card,
		})

		local bar = create("Frame", {
			Size = UDim2.new(1, -28, 0, 3),
			Position = UDim2.new(0, 14, 1, -9),
			BackgroundColor3 = WHITE,
			BorderSizePixel = 0,
			Parent = card,
		})
		corner(bar, 2)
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

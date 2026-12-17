print("GlassUI: starting")

local ok, err = pcall(function()
	if _G and _G.GlassUI_Unload then pcall(_G.GlassUI_Unload) end

	local function svc(n)
		local o, s = pcall(function() return game:GetService(n) end)
		return o and s or nil
	end
	local Players = svc("Players")
	local UIS = svc("UserInputService")
	local TweenService = svc("TweenService")
	local Lighting = svc("Lighting")
	local HttpService = svc("HttpService")
	local InsertService = svc("InsertService")
	local MarketplaceService = svc("MarketplaceService")

	local lp = Players.LocalPlayer
	local playerGui = lp:WaitForChild("PlayerGui")
	local C = Color3.fromRGB
	local spawnFn = (task and task.spawn) or spawn
	local waitFn = (task and task.wait) or wait
	local quick = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	local old = playerGui:FindFirstChild("GlassUI")
	if old then old:Destroy() end
	if Lighting then
		local ob = Lighting:FindFirstChild("GlassBlur")
		if ob then ob:Destroy() end
	end

	local conns = {}
	local function connect(sig, fn)
		local c = sig:Connect(fn)
		conns[#conns + 1] = c
		return c
	end

	local Controls, Status = {}, {}

	-- =====================================================
	-- THEME DATA
	-- =====================================================
	local function F(n)
		local o, v = pcall(function() return Enum.Font[n] end)
		return o and v or Enum.Font.Gotham
	end
	local FAMILIES = {
		["Gotham"] = {m = F("GothamMedium"), b = F("GothamBold"), k = F("GothamBlack")},
		["Montserrat"] = {m = F("MontserratMedium"), b = F("MontserratBold"), k = F("MontserratBold")},
		["Source Sans"] = {m = F("SourceSans"), b = F("SourceSansBold"), k = F("SourceSansBold")},
		["Nunito"] = {m = F("Nunito"), b = F("Nunito"), k = F("Nunito")},
		["Ubuntu"] = {m = F("Ubuntu"), b = F("Ubuntu"), k = F("Ubuntu")},
		["Arial"] = {m = F("Arial"), b = F("ArialBold"), k = F("ArialBold")},
	}
	local FAMILY_NAMES = {"Gotham", "Montserrat", "Source Sans", "Nunito", "Ubuntu", "Arial"}

	local COLOR_KEYS = {"window", "windowTrans", "gradient", "panel", "panelTrans", "card", "cardTrans",
		"field", "fieldTrans", "text", "muted", "accent", "toggleOff", "knob", "stroke", "strokeTrans",
		"blur", "blurSize"}
	local COLOR_SET = {}
	for _, k in ipairs(COLOR_KEYS) do COLOR_SET[k] = true end

	local presets = {}
	presets["Midnight"] = {
		window = C(22, 27, 40), windowTrans = 0.06, gradient = 0.55,
		panel = C(15, 19, 29), panelTrans = 0.1, card = C(19, 24, 36), cardTrans = 0.1,
		field = C(255, 255, 255), fieldTrans = 0.93,
		text = C(226, 231, 245), muted = C(118, 127, 152), accent = C(78, 124, 245),
		toggleOff = C(58, 64, 82), knob = C(255, 255, 255),
		stroke = C(255, 255, 255), strokeTrans = 0.86, blur = false, blurSize = 14,
	}
	local function def(name, t)
		local full = {}
		for k, v in pairs(presets["Midnight"]) do full[k] = v end
		for k, v in pairs(t) do full[k] = v end
		presets[name] = full
	end
	def("Liquid Glass", {
		window = C(150, 180, 230), windowTrans = 0.68, gradient = 0.35,
		panel = C(255, 255, 255), panelTrans = 0.93, card = C(255, 255, 255), cardTrans = 0.9,
		fieldTrans = 0.86, text = C(255, 255, 255), muted = C(214, 224, 243), accent = C(130, 190, 255),
		toggleOff = C(120, 135, 170), strokeTrans = 0.55, blur = true, blurSize = 16,
	})
	def("Clear Glass", {
		window = C(255, 255, 255), windowTrans = 0.9, gradient = 0,
		panel = C(255, 255, 255), panelTrans = 0.96, card = C(255, 255, 255), cardTrans = 0.94,
		fieldTrans = 0.9, text = C(255, 255, 255), muted = C(200, 208, 224), accent = C(170, 210, 255),
		toggleOff = C(110, 120, 140), strokeTrans = 0.5, blur = true, blurSize = 10,
	})
	def("Aurora", {
		window = C(34, 26, 58), panel = C(22, 17, 40), card = C(30, 24, 52),
		text = C(236, 230, 255), muted = C(150, 138, 185), accent = C(170, 92, 255), toggleOff = C(66, 58, 96),
	})
	def("Crimson", {
		window = C(40, 20, 25), panel = C(26, 13, 16), card = C(34, 17, 21),
		text = C(250, 232, 234), muted = C(160, 120, 126), accent = C(255, 72, 92), toggleOff = C(84, 52, 58),
	})
	def("Emerald", {
		window = C(18, 40, 34), panel = C(10, 24, 21), card = C(16, 36, 31),
		text = C(226, 248, 240), muted = C(112, 156, 140), accent = C(52, 211, 153), toggleOff = C(48, 76, 68),
	})
	def("Sakura", {
		window = C(52, 30, 44), panel = C(34, 20, 30), card = C(42, 25, 37),
		text = C(255, 236, 246), muted = C(176, 130, 156), accent = C(255, 128, 184), toggleOff = C(92, 58, 80),
	})
	def("Monochrome", {
		window = C(34, 34, 36), panel = C(17, 17, 18), card = C(22, 22, 24),
		text = C(235, 235, 235), muted = C(125, 125, 130), accent = C(205, 205, 210),
		toggleOff = C(62, 62, 66), knob = C(20, 20, 22),
	})
	def("Light", {
		window = C(238, 241, 248), windowTrans = 0.04, gradient = 0.08,
		panel = C(250, 251, 254), panelTrans = 0.05, card = C(255, 255, 255), cardTrans = 0,
		field = C(0, 0, 0), fieldTrans = 0.94, text = C(28, 33, 48), muted = C(122, 130, 150),
		accent = C(52, 108, 245), toggleOff = C(196, 202, 216),
		stroke = C(0, 0, 0), strokeTrans = 0.88,
	})
	local presetOrder = {"Midnight", "Liquid Glass", "Clear Glass", "Aurora", "Crimson", "Emerald", "Sakura", "Monochrome", "Light"}

	local T = {radius = 18, family = "Gotham", sizeOffset = 0, uiScale = 1, menuKey = "F4", preset = "Midnight"}
	for _, k in ipairs(COLOR_KEYS) do T[k] = presets["Midnight"][k] end

	-- =====================================================
	-- BINDING SYSTEM (everything restyles itself from T)
	-- =====================================================
	local binds = {}
	local blurFx
	local updateBlur = function() end
	local function bind(fn)
		binds[#binds + 1] = fn
		pcall(fn)
	end
	local function applyTheme()
		for i = 1, #binds do pcall(binds[i]) end
		pcall(updateBlur)
	end
	local function applyPreset(name)
		local p = presets[name]
		if not p then return end
		for _, k in ipairs(COLOR_KEYS) do T[k] = p[k] end
		T.preset = name
		applyTheme()
	end

	local function toHex(c)
		return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
	end
	local function fromHex(s)
		local h = tostring(s or ""):match("^%s*#?(%x%x%x%x%x%x)%s*$")
		if not h then return nil end
		return C(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16))
	end

	local function exportTheme()
		local t = {}
		for _, k in ipairs(COLOR_KEYS) do
			local v = T[k]
			if typeof(v) == "Color3" then t[k] = toHex(v) else t[k] = v end
		end
		t.radius, t.family, t.sizeOffset, t.uiScale = T.radius, T.family, T.sizeOffset, T.uiScale
		return HttpService:JSONEncode(t)
	end
	local function importTheme(str)
		local okd, t = pcall(function() return HttpService:JSONDecode(str) end)
		if not okd or type(t) ~= "table" then return false end
		for _, k in ipairs(COLOR_KEYS) do
			local v = t[k]
			if type(v) == "string" then
				local c = fromHex(v)
				if c then T[k] = c end
			elseif type(v) == "number" or type(v) == "boolean" then
				T[k] = v
			end
		end
		if type(t.radius) == "number" then T.radius = t.radius end
		if type(t.sizeOffset) == "number" then T.sizeOffset = t.sizeOffset end
		if type(t.uiScale) == "number" then T.uiScale = math.clamp(t.uiScale, 0.7, 1.3) end
		if t.family and FAMILIES[t.family] then T.family = t.family end
		T.preset = "Custom"
		applyTheme()
		return true
	end

	-- =====================================================
	-- UI HELPERS
	-- =====================================================
	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end
	local SURF = {window = {"window", "windowTrans"}, panel = {"panel", "panelTrans"},
		card = {"card", "cardTrans"}, field = {"field", "fieldTrans"}}
	local function surface(o, role)
		local a = SURF[role]
		bind(function()
			o.BackgroundColor3 = T[a[1]]
			o.BackgroundTransparency = T[a[2]]
		end)
	end
	local function corner(o, off)
		local c = new("UICorner", {}, o)
		bind(function() c.CornerRadius = UDim.new(0, math.max(0, T.radius + off)) end)
		return c
	end
	local function pill(o)
		new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, o)
	end
	local function stroke(o, off, thick, colorKey)
		local s = new("UIStroke", {Thickness = thick or 1}, o)
		pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
		bind(function()
			s.Color = T[colorKey or "stroke"]
			s.Transparency = math.min(1, T.strokeTrans + off)
		end)
		return s
	end
	local function fontOf(w)
		local fam = FAMILIES[T.family] or FAMILIES["Gotham"]
		return fam[w or "m"]
	end
	local function styleText(o, weight, base, role)
		bind(function()
			o.Font = fontOf(weight)
			o.TextSize = base + T.sizeOffset
			o.TextColor3 = (role == "muted") and T.muted or T.text
		end)
	end
	local function label(parent, text, props, weight, role)
		props = props or {}
		local base = props.TextSize or 13
		local p = {BackgroundTransparency = 1, BorderSizePixel = 0, Text = text, TextXAlignment = Enum.TextXAlignment.Left}
		for k, v in pairs(props) do p[k] = v end
		local l = new("TextLabel", p, parent)
		styleText(l, weight or "m", base, role)
		return l
	end
	local function line(parent, props)
		local l = new("Frame", props, parent)
		l.BorderSizePixel = 0
		bind(function()
			l.BackgroundColor3 = T.stroke
			l.BackgroundTransparency = math.min(1, T.strokeTrans + 0.08)
		end)
		return l
	end
	local function makeBox(parent, w, placeholder, pos)
		local f = new("Frame", {Size = UDim2.fromOffset(w, 24), Position = pos, BorderSizePixel = 0}, parent)
		surface(f, "field")
		corner(f, -11)
		local s = stroke(f, 0.07)
		local tb = new("TextBox", {
			Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), BackgroundTransparency = 1,
			Text = "", PlaceholderText = placeholder or "", ClearTextOnFocus = false, BorderSizePixel = 0,
			TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true,
		}, f)
		bind(function()
			tb.Font = fontOf("m")
			tb.TextSize = 12 + T.sizeOffset
			tb.TextColor3 = T.text
			tb.PlaceholderColor3 = T.muted
		end)
		tb.Focused:Connect(function() s.Color = T.accent; s.Transparency = 0.25 end)
		tb.FocusLost:Connect(function() s.Color = T.stroke; s.Transparency = math.min(1, T.strokeTrans + 0.07) end)
		return f, tb
	end

	-- =====================================================
	-- ROOT WINDOW
	-- =====================================================
	local gui = new("ScreenGui", {Name = "GlassUI", ResetOnSpawn = false}, playerGui)
	local window = new("Frame", {
		Size = UDim2.fromOffset(860, 580), Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0,
	}, gui)
	surface(window, "window")
	corner(window, 0)
	stroke(window, 0, 1.2)
	local scaleObj = new("UIScale", {}, window)
	bind(function() scaleObj.Scale = T.uiScale end)
	local grad = new("UIGradient", {Rotation = 90}, window)
	bind(function()
		local s = 1 - T.gradient
		grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(s, s, s))
	end)

	updateBlur = function()
		if not Lighting then return end
		if T.blur and window.Visible then
			if not blurFx or not blurFx.Parent then
				blurFx = Instance.new("BlurEffect")
				blurFx.Name = "GlassBlur"
				blurFx.Parent = Lighting
			end
			blurFx.Enabled = true
			blurFx.Size = T.blurSize
		elseif blurFx and blurFx.Parent then
			blurFx.Enabled = false
		end
	end

	-- dropdown popup
	local popup, blocker
	local function closePopup()
		if popup then popup:Destroy(); popup = nil end
		if blocker then blocker:Destroy(); blocker = nil end
	end
	local function openDropdown(anchor, options, current, onPick)
		closePopup()
		local s = T.uiScale
		local rel = (anchor.AbsolutePosition - window.AbsolutePosition) / s
		local aw, ah = anchor.AbsoluteSize.X / s, anchor.AbsoluteSize.Y / s
		local itemH, pad = 26, 4
		local h = math.min(#options, 7) * itemH + pad * 2
		local y = rel.Y + ah + 4
		if y + h > window.AbsoluteSize.Y / s - 4 then y = math.max(4, rel.Y - h - 4) end
		local lum = 0.299 * T.text.R + 0.587 * T.text.G + 0.114 * T.text.B
		local bg = (lum > 0.5) and T.window:Lerp(Color3.new(0, 0, 0), 0.55) or T.window:Lerp(Color3.new(1, 1, 1), 0.55)

		blocker = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, ZIndex = 90}, window)
		blocker.MouseButton1Click:Connect(closePopup)
		popup = new("ScrollingFrame", {
			Size = UDim2.fromOffset(aw, h), Position = UDim2.fromOffset(rel.X, y), BackgroundColor3 = bg,
			BackgroundTransparency = 0.02, BorderSizePixel = 0, ScrollBarThickness = 2,
			CanvasSize = UDim2.new(0, 0, 0, #options * itemH + pad * 2), ZIndex = 100,
		}, popup and popup or window)
		new("UICorner", {CornerRadius = UDim.new(0, math.max(2, T.radius - 10))}, popup)
		local ps = new("UIStroke", {Color = T.stroke, Transparency = math.min(1, T.strokeTrans + 0.05), Thickness = 1}, popup)
		pcall(function() ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
		for n, opt in ipairs(options) do
			local b = new("TextButton", {
				Size = UDim2.new(1, -8, 0, itemH), Position = UDim2.fromOffset(4, pad + (n - 1) * itemH),
				BackgroundColor3 = T.accent, BackgroundTransparency = 1, Text = tostring(opt),
				Font = fontOf("m"), TextSize = 12 + T.sizeOffset, AutoButtonColor = false, BorderSizePixel = 0,
				TextColor3 = (opt == current) and T.accent or T.text, TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 101,
			}, popup)
			new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
			new("UICorner", {CornerRadius = UDim.new(0, math.max(2, T.radius - 12))}, b)
			b.MouseEnter:Connect(function() TweenService:Create(b, quick, {BackgroundTransparency = 0.82}):Play() end)
			b.MouseLeave:Connect(function() TweenService:Create(b, quick, {BackgroundTransparency = 1}):Play() end)
			b.MouseButton1Click:Connect(function()
				closePopup()
				onPick(opt)
			end)
		end
	end

	-- =====================================================
	-- SIDEBAR
	-- =====================================================
	label(window, "GL", {Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(18, 16), TextSize = 20}, "k")
	label(window, "Glass", {Size = UDim2.fromOffset(110, 16), Position = UDim2.fromOffset(56, 17), TextSize = 14}, "b")
	label(window, "Utilities", {Size = UDim2.fromOffset(110, 12), Position = UDim2.fromOffset(56, 33), TextSize = 10}, "m", "muted")

	local pages, tabs, current = {}, {}, nil

	local function sectionLabel(text, y)
		label(window, text, {Size = UDim2.fromOffset(150, 14), Position = UDim2.fromOffset(20, y), TextSize = 10}, "b", "muted")
	end

	local function selectTab(name)
		current = name
		closePopup()
		for n, t in pairs(tabs) do
			local active = (n == name)
			TweenService:Create(t.btn, quick, {BackgroundTransparency = active and 0.9 or 1,
				TextColor3 = active and T.text or T.muted}):Play()
			TweenService:Create(t.dot, quick, {BackgroundColor3 = active and T.accent or T.muted}):Play()
			pages[n].Visible = active
		end
	end

	local function addTab(name, y)
		local btn = new("TextButton", {
			Size = UDim2.fromOffset(170, 34), Position = UDim2.fromOffset(10, y), BackgroundTransparency = 1,
			Text = name, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, BorderSizePixel = 0,
		}, window)
		corner(btn, -9)
		new("UIPadding", {PaddingLeft = UDim.new(0, 38)}, btn)
		styleText(btn, "m", 13, "muted")
		local dot = new("Frame", {Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, -26, 0.5, -6), BorderSizePixel = 0}, btn)
		new("UICorner", {CornerRadius = UDim.new(0, 4)}, dot)
		bind(function()
			local active = (current == name)
			btn.BackgroundColor3 = T.text
			btn.BackgroundTransparency = active and 0.9 or 1
			btn.TextColor3 = active and T.text or T.muted
			dot.BackgroundColor3 = active and T.accent or T.muted
		end)
		btn.MouseButton1Click:Connect(function() selectTab(name) end)
		btn.MouseEnter:Connect(function()
			if current ~= name then TweenService:Create(btn, quick, {BackgroundTransparency = 0.95}):Play() end
		end)
		btn.MouseLeave:Connect(function()
			if current ~= name then TweenService:Create(btn, quick, {BackgroundTransparency = 1}):Play() end
		end)
		tabs[name] = {btn = btn, dot = dot}
	end

	sectionLabel("PROFILE", 78)
	addTab("Avatar", 98)
	addTab("Accessories", 136)
	addTab("Legit", 174)
	sectionLabel("COMMON", 228)
	addTab("Personalization", 248)
	addTab("Inventory", 286)
	addTab("Miscellaneous", 324)

	local av = new("Frame", {Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 18, 1, -52), BorderSizePixel = 0}, window)
	pill(av)
	bind(function() av.BackgroundColor3 = T.accent end)
	local initial = label(av, string.upper(string.sub(lp.Name, 1, 1)),
		{Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 14}, "b")
	bind(function() initial.TextColor3 = T.knob end)
	label(window, lp.Name, {Size = UDim2.fromOffset(120, 14), Position = UDim2.new(0, 58, 1, -50), TextSize = 12}, "b")
	label(window, "Free build", {Size = UDim2.fromOffset(110, 12), Position = UDim2.new(0, 58, 1, -34), TextSize = 10}, "m", "muted")

	-- =====================================================
	-- CONTENT PANEL + TOP BAR
	-- =====================================================
	local content = new("Frame", {Size = UDim2.new(1, -204, 1, -16), Position = UDim2.fromOffset(196, 8), BorderSizePixel = 0}, window)
	surface(content, "panel")
	corner(content, -4)
	stroke(content, 0.06)

	local topbar = new("Frame", {Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, BorderSizePixel = 0, Active = true}, content)
	line(topbar, {Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0)})

	local function topPill(x, w, dynamic, text)
		local p = new("Frame", {Size = UDim2.fromOffset(w, 30), Position = UDim2.fromOffset(x, 10), BorderSizePixel = 0}, topbar)
		surface(p, "field")
		corner(p, -9)
		stroke(p, 0.07)
		local l = label(p, text or "", {Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(14, 0), TextSize = 13})
		if dynamic then bind(function() l.Text = T.preset end) end
		label(p, ">", {Size = UDim2.fromOffset(16, 30), Position = UDim2.new(1, -24, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, Rotation = 90}, "b", "muted")
	end
	topPill(14, 130, true)
	topPill(154, 100, false, "Global")

	local search = new("Frame", {Size = UDim2.fromOffset(150, 30), Position = UDim2.new(1, -164, 0, 10), BorderSizePixel = 0}, topbar)
	surface(search, "field")
	corner(search, -9)
	stroke(search, 0.07)
	label(search, "Search...", {Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(14, 0), TextSize = 12}, "m", "muted")

	-- =====================================================
	-- ROW BUILDERS
	-- =====================================================
	local ROW = 34

	local function makeRow(parent, i, total, d)
		local text, kind, cfg = d[1], d[2], d[3] or {}
		local row = new("Frame", {Size = UDim2.new(1, 0, 0, ROW), Position = UDim2.new(0, 0, 0, (i - 1) * ROW),
			BackgroundTransparency = 1, BorderSizePixel = 0}, parent)
		local lbl
		if kind ~= "button" then
			lbl = label(row, text, {Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(14, 0)})
			if cfg.input then lbl.Size = UDim2.new(0, 112, 1, 0) end
		end
		if i < total then
			line(row, {Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, -1)})
		end

		local state = cfg.default
		local get = cfg.get or (cfg.key and function() return T[cfg.key] end) or function() return state end
		local set = cfg.set or (cfg.key and function(v)
			T[cfg.key] = v
			if COLOR_SET[cfg.key] then T.preset = "Custom" end
			applyTheme()
		end) or function(v)
			state = v
			if cfg.onChange then cfg.onChange(v) end
		end
		local ctl = {}
		if cfg.id then Controls[cfg.id] = ctl end

		if kind == "toggle" then
			local track = new("Frame", {Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -50, 0.5, -10), BorderSizePixel = 0}, row)
			pill(track)
			local knob = new("Frame", {Size = UDim2.fromOffset(14, 14), BorderSizePixel = 0}, track)
			pill(knob)
			local hit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ""}, track)
			local last
			local function refresh()
				local on = get() and true or false
				local col = on and T.accent or T.toggleOff
				local pos = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
				knob.BackgroundColor3 = T.knob
				if last == nil then
					track.BackgroundColor3 = col
					knob.Position = pos
				elseif on ~= last then
					TweenService:Create(track, quick, {BackgroundColor3 = col}):Play()
					TweenService:Create(knob, quick, {Position = pos}):Play()
				else
					track.BackgroundColor3 = col
				end
				last = on
			end
			ctl.refresh = refresh
			bind(refresh)
			hit.MouseButton1Click:Connect(function()
				set(not get())
				refresh()
			end)
			if cfg.input then
				local w = cfg.input.width or 100
				local _, tb = makeBox(row, w, cfg.input.placeholder, UDim2.new(1, -(58 + w), 0.5, -12))
				ctl.box = tb
				if cfg.input.onEnter then
					tb.FocusLost:Connect(function(enter) if enter then cfg.input.onEnter(tb.Text) end end)
				end
			end

		elseif kind == "dropdown" then
			local w = cfg.width or 112
			local dd = new("TextButton", {Size = UDim2.fromOffset(w, 24), Position = UDim2.new(1, -(w + 14), 0.5, -12),
				Text = "", AutoButtonColor = false, BorderSizePixel = 0}, row)
			surface(dd, "field")
			corner(dd, -11)
			stroke(dd, 0.07)
			local val = label(dd, "", {Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(10, 0), TextSize = 12,
				TextTruncate = Enum.TextTruncate.AtEnd})
			label(dd, ">", {Size = UDim2.fromOffset(16, 24), Position = UDim2.new(1, -20, 0, 0),
				TextXAlignment = Enum.TextXAlignment.Center, TextSize = 10, Rotation = 90}, "b", "muted")
			local function refresh() val.Text = tostring(get()) end
			ctl.refresh = refresh
			bind(refresh)
			dd.MouseButton1Click:Connect(function()
				openDropdown(dd, cfg.options, get(), function(o) set(o); refresh() end)
			end)

		elseif kind == "slider" then
			local mn, mx = cfg.min or 0, cfg.max or 1
			local fmt = cfg.format or function(v) return string.format("%.2f", v) end
			local box = new("Frame", {Size = UDim2.fromOffset(46, 22), Position = UDim2.new(1, -60, 0.5, -11), BorderSizePixel = 0}, row)
			surface(box, "field")
			corner(box, -12)
			local valLbl = label(box, "", {Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11})
			local track = new("Frame", {Size = UDim2.fromOffset(72, 3), Position = UDim2.new(1, -142, 0.5, -1), BorderSizePixel = 0}, row)
			pill(track)
			local fill = new("Frame", {Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0}, track)
			pill(fill)
			local knob = new("Frame", {Size = UDim2.fromOffset(10, 10), BorderSizePixel = 0}, track)
			pill(knob)
			local hit = new("TextButton", {Size = UDim2.new(1, 12, 0, 22), Position = UDim2.new(0, -6, 0.5, -11),
				BackgroundTransparency = 1, Text = ""}, track)
			local pending
			local function refresh()
				local v = pending
				if v == nil then v = tonumber(get()) or mn end
				local rel = math.clamp((v - mn) / (mx - mn), 0, 1)
				fill.Size = UDim2.new(rel, 0, 1, 0)
				knob.Position = UDim2.new(rel, -5, 0.5, -5)
				valLbl.Text = fmt(v)
				track.BackgroundColor3 = T.text
				track.BackgroundTransparency = 0.85
				fill.BackgroundColor3 = T.accent
				knob.BackgroundColor3 = T.text
			end
			ctl.refresh = refresh
			bind(refresh)
			local dragging = false
			local function fromX(x)
				local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				local v = mn + (mx - mn) * rel
				if cfg.step then v = math.floor(v / cfg.step + 0.5) * cfg.step end
				if cfg.deferred then pending = v else set(v) end
				refresh()
			end
			hit.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					closePopup()
					fromX(inp.Position.X)
				end
			end)
			connect(UIS.InputChanged, function(inp)
				if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
					fromX(inp.Position.X)
				end
			end)
			connect(UIS.InputEnded, function(inp)
				if dragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
					dragging = false
					if pending ~= nil then
						local p = pending
						pending = nil
						set(p)
						refresh()
					end
				end
			end)

		elseif kind == "color" then
			local sw = new("Frame", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -122, 0.5, -8), BorderSizePixel = 0}, row)
			pill(sw)
			stroke(sw, 0.1)
			local _, tb = makeBox(row, 84, "#FFFFFF", UDim2.new(1, -98, 0.5, -12))
			local function refresh()
				local c = get()
				sw.BackgroundColor3 = c
				tb.Text = toHex(c)
			end
			ctl.refresh = refresh
			bind(refresh)
			tb.FocusLost:Connect(function()
				local c = fromHex(tb.Text)
				if c then set(c) end
				refresh()
			end)

		elseif kind == "swatches" then
			local cols = cfg.colors
			for n = 1, #cols do
				local s = new("TextButton", {Size = UDim2.fromOffset(16, 16),
					Position = UDim2.new(1, -(14 + (#cols - n) * 22 + 16), 0.5, -8),
					BackgroundColor3 = cols[n], Text = "", AutoButtonColor = false, BorderSizePixel = 0}, row)
				pill(s)
				local st = stroke(s, 0, 1.5, "text")
				bind(function()
					local c = get()
					local near = math.abs(c.R - cols[n].R) + math.abs(c.G - cols[n].G) + math.abs(c.B - cols[n].B) < 0.03
					st.Transparency = near and 0.05 or 1
				end)
				s.MouseButton1Click:Connect(function() set(cols[n]) end)
			end

		elseif kind == "arrow" then
			local arr = label(row, ">", {Size = UDim2.fromOffset(16, ROW), Position = UDim2.new(1, -30, 0, 0),
				TextXAlignment = Enum.TextXAlignment.Center, TextSize = 12}, "b", "muted")
			local hit = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 2}, row)
			hit.MouseEnter:Connect(function() arr.TextColor3 = T.accent end)
			hit.MouseLeave:Connect(function() arr.TextColor3 = T.muted end)
			hit.MouseButton1Click:Connect(function() if cfg.onClick then cfg.onClick() end end)

		elseif kind == "button" then
			local b = new("TextButton", {Size = UDim2.new(1, -28, 0, 26), Position = UDim2.fromOffset(14, 4), Text = text,
				AutoButtonColor = false, BorderSizePixel = 0}, row)
			corner(b, -10)
			styleText(b, "b", 13)
			bind(function()
				b.BackgroundColor3 = T.accent
				b.TextColor3 = T.knob
			end)
			b.MouseEnter:Connect(function() TweenService:Create(b, quick, {BackgroundTransparency = 0.12}):Play() end)
			b.MouseLeave:Connect(function() TweenService:Create(b, quick, {BackgroundTransparency = 0}):Play() end)
			b.MouseButton1Click:Connect(function()
				b.BackgroundTransparency = 0.45
				TweenService:Create(b, quick, {BackgroundTransparency = 0}):Play()
				if cfg.onClick then cfg.onClick() end
			end)

		elseif kind == "input" then
			local w = cfg.width or 150
			local _, tb = makeBox(row, w, cfg.placeholder, UDim2.new(1, -(w + 14), 0.5, -12))
			ctl.box = tb
			if cfg.onEnter then
				tb.FocusLost:Connect(function(enter) if enter then cfg.onEnter(tb.Text) end end)
			end

		elseif kind == "status" then
			local isErr = false
			local l = label(row, cfg.text or "", {Size = UDim2.new(0.55, -14, 1, 0), Position = UDim2.new(0.45, 0, 0, 0),
				TextXAlignment = Enum.TextXAlignment.Right, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd}, "m", "muted")
			bind(function() l.TextColor3 = isErr and C(255, 105, 105) or T.muted end)
			if cfg.id then
				Status[cfg.id] = function(t, e)
					l.Text = tostring(t)
					isErr = e and true or false
					l.TextColor3 = isErr and C(255, 105, 105) or T.muted
				end
			end
		end
	end

	local function section(parent, y, title, rows)
		label(parent, string.upper(title), {Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(4, y), TextSize = 10}, "b", "muted")
		local body = new("Frame", {Size = UDim2.new(1, 0, 0, #rows * ROW), Position = UDim2.fromOffset(0, y + 22), BorderSizePixel = 0}, parent)
		surface(body, "card")
		corner(body, -7)
		stroke(body, 0.06)
		for i, d in ipairs(rows) do makeRow(body, i, #rows, d) end
		return y + 22 + #rows * ROW + 14
	end

	local function buildPage(name, def)
		local page = new("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, -58), Position = UDim2.fromOffset(0, 51), BackgroundTransparency = 1,
			BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), Visible = false,
		}, content)
		bind(function() page.ScrollBarImageColor3 = T.muted end)
		pages[name] = page
		page:GetPropertyChangedSignal("CanvasPosition"):Connect(closePopup)

		if def.placeholder then
			label(page, def.placeholder, {Size = UDim2.new(1, 0, 0, 200), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 16}, "b", "muted")
			return
		end
		local left = new("Frame", {Position = UDim2.fromOffset(14, 12), Size = UDim2.new(0.5, -21, 0, 10), BackgroundTransparency = 1}, page)
		local right = new("Frame", {Position = UDim2.new(0.5, 7, 0, 12), Size = UDim2.new(0.5, -21, 0, 10), BackgroundTransparency = 1}, page)
		local yl, yr = 0, 0
		for _, s in ipairs(def.left or {}) do yl = section(left, yl, s[1], s[2]) end
		for _, s in ipairs(def.right or {}) do yr = section(right, yr, s[1], s[2]) end
		page.CanvasSize = UDim2.new(0, 0, 0, math.max(yl, yr) + 24)
	end

	local function setStatus(id, text, isErr)
		print("GlassUI: " .. tostring(text))
		if Status[id] then Status[id](text, isErr) end
	end

	-- =====================================================
	-- AVATAR LOGIC (all client sided)
	-- =====================================================
	local Avatar, Kork, Head = {on = false}, {on = false}, {on = false}
	local Added = {}
	local Acc = {keep = true}

	local function getChar()
		local c = lp.Character
		if not c then return end
		local h = c:FindFirstChildOfClass("Humanoid")
		if not h then return end
		return c, h
	end

	local function resolveUser(text)
		text = tostring(text or "")
		local id = tonumber(text:match("^%s*(%d+)%s*$"))
		if id then return id end
		local name = text:match("^%s*([%w_]+)%s*$")
		if name then
			local o, r = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
			if o then return r end
		end
	end

	local APPEAR = {"Accessory", "Shirt", "Pants", "ShirtGraphic", "BodyColors"}
	local function isAppearance(v)
		for _, c in ipairs(APPEAR) do if v:IsA(c) then return true end end
		return false
	end
	local function takeSnapshot(char)
		local snap = {items = {}}
		for _, v in ipairs(char:GetChildren()) do
			if isAppearance(v) then
				local o, cl = pcall(function() return v:Clone() end)
				if o and cl then snap.items[#snap.items + 1] = cl end
			end
		end
		local head = char:FindFirstChild("Head")
		local f = head and head:FindFirstChildOfClass("Decal")
		snap.face = f and f.Texture
		return snap
	end

	-- Korblox
	local KPARTS = {
		{name = "RightUpperLeg", mesh = "http://www.roblox.com/asset/?id=902942096", tex = "http://roblox.com/asset/?id=902843398", hide = false},
		{name = "RightLowerLeg", mesh = "http://www.roblox.com/asset/?id=902942093", hide = true},
		{name = "RightFoot", mesh = "http://www.roblox.com/asset/?id=902942089", hide = true},
	}
	local function doKorblox(on)
		local char, hum = getChar()
		if not char then return false end
		if on then
			if char:FindFirstChild("RightUpperLeg") then
				local o, e = pcall(function()
					if not Kork.orig then
						Kork.orig = {}
						for _, p in ipairs(KPARTS) do
							local part = char:FindFirstChild(p.name)
							if part then Kork.orig[p.name] = {part.MeshId, part.TextureID, part.Transparency} end
						end
					end
					for _, p in ipairs(KPARTS) do
						local part = char:FindFirstChild(p.name)
						if part then
							part.MeshId = p.mesh
							if p.tex then part.TextureID = p.tex end
							if p.hide then part.Transparency = 1 end
						end
					end
				end)
				if o then Kork.method = "mesh"; return true end
				print("GlassUI: korblox mesh method failed: " .. tostring(e))
			end
			local o2, e2 = pcall(function()
				local d = hum:GetAppliedDescription()
				if Kork.origLeg == nil then Kork.origLeg = d.RightLeg end
				d.RightLeg = 139607718
				hum:ApplyDescription(d)
			end)
			if o2 then Kork.method = "desc"; return true end
			print("GlassUI: korblox description method failed: " .. tostring(e2))
			return false
		else
			if Kork.method == "mesh" and Kork.orig then
				for name, v in pairs(Kork.orig) do
					local part = char:FindFirstChild(name)
					if part then pcall(function() part.MeshId = v[1]; part.TextureID = v[2]; part.Transparency = v[3] end) end
				end
			elseif Kork.method == "desc" then
				pcall(function()
					local d = hum:GetAppliedDescription()
					d.RightLeg = Kork.origLeg or 0
					hum:ApplyDescription(d)
				end)
			end
			Kork.method, Kork.orig, Kork.origLeg = nil, nil, nil
			return true
		end
	end

	-- Headless
	local function doHeadless(on)
		local char = getChar()
		if not char then return false end
		local head = char:FindFirstChild("Head")
		if not head then return false end
		if on then
			if not Head.orig then
				Head.orig = {head = head.Transparency, decals = {}}
				for _, d in ipairs(head:GetDescendants()) do
					if d:IsA("Decal") then Head.orig.decals[d] = d.Transparency end
				end
			end
			head.Transparency = 1
			for _, d in ipairs(head:GetDescendants()) do
				if d:IsA("Decal") then d.Transparency = 1 end
			end
		else
			if Head.orig then
				head.Transparency = Head.orig.head
				for d, t in pairs(Head.orig.decals) do
					if d.Parent then d.Transparency = t end
				end
			else
				head.Transparency = 0
				for _, d in ipairs(head:GetDescendants()) do
					if d:IsA("Decal") then d.Transparency = 0 end
				end
			end
			Head.orig = nil
		end
		return true
	end

	local function reapplyExtras()
		if Kork.on then doKorblox(true) end
		if Head.on then doHeadless(true) end
	end

	-- Avatar changer
	local function applyAvatar()
		local char, hum = getChar()
		if not char then setStatus("avatar", "No character found", true) return false end
		local box = Controls.avatarToggle and Controls.avatarToggle.box
		local id = resolveUser(box and box.Text)
		if not id then setStatus("avatar", "Invalid user ID / name", true) return false end
		setStatus("avatar", "Loading...")

		if Avatar.method == nil then
			Avatar.snap = takeSnapshot(char)
			local o, d = pcall(function() return hum:GetAppliedDescription() end)
			Avatar.original = o and d or nil
		end

		local o, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(id) end)
		if o and desc then
			local o2, e2 = pcall(function() hum:ApplyDescription(desc) end)
			if o2 then
				Avatar.method = "desc"
				Kork.orig, Head.orig = nil, nil
				reapplyExtras()
				setStatus("avatar", "Applied: " .. id)
				return true
			end
			print("GlassUI: ApplyDescription failed: " .. tostring(e2))
		end

		local o3, e3 = pcall(function()
			local model = Players:GetCharacterAppearanceAsync(id)
			for _, v in ipairs(char:GetChildren()) do
				if isAppearance(v) then v:Destroy() end
			end
			for _, v in ipairs(model:GetChildren()) do
				if v:IsA("Accessory") then hum:AddAccessory(v)
				elseif isAppearance(v) then v.Parent = char end
			end
			local head = char:FindFirstChild("Head")
			local mHead = model:FindFirstChild("Head")
			local face = head and head:FindFirstChildOfClass("Decal")
			local mFace = mHead and mHead:FindFirstChildOfClass("Decal")
			if face and mFace then face.Texture = mFace.Texture end
		end)
		if o3 then
			Avatar.method = "manual"
			reapplyExtras()
			setStatus("avatar", "Applied: " .. id)
			return true
		end
		print("GlassUI: manual avatar method failed: " .. tostring(e3))
		setStatus("avatar", "Could not load avatar", true)
		return false
	end

	local function restoreAvatar()
		local char, hum = getChar()
		if char and Avatar.method == "desc" and Avatar.original then
			pcall(function() hum:ApplyDescription(Avatar.original) end)
			Kork.orig, Head.orig = nil, nil
		elseif char and Avatar.method == "manual" and Avatar.snap then
			pcall(function()
				for _, v in ipairs(char:GetChildren()) do
					if isAppearance(v) then v:Destroy() end
				end
				for _, v in ipairs(Avatar.snap.items) do
					if v:IsA("Accessory") then hum:AddAccessory(v) else v.Parent = char end
				end
				local head = char:FindFirstChild("Head")
				local f = head and head:FindFirstChildOfClass("Decal")
				if f and Avatar.snap.face then f.Texture = Avatar.snap.face end
			end)
		end
		Avatar.method, Avatar.original, Avatar.snap = nil, nil, nil
		reapplyExtras()
		setStatus("avatar", "Restored original avatar")
	end

	local function runAvatar()
		spawnFn(function()
			if not applyAvatar() then
				Avatar.on = false
				if Controls.avatarToggle then Controls.avatarToggle.refresh() end
			end
		end)
	end

	-- Accessories
	local ACC_TYPES = {[8] = "Hat", [41] = "Hair", [42] = "Face", [43] = "Neck", [44] = "Shoulder", [45] = "Front", [46] = "Back", [47] = "Waist"}

	local function loadAccessory(id)
		local sources = {
			function() return InsertService and InsertService:LoadAsset(id) end,
			function() local r = game:GetObjects("rbxassetid://" .. id); return r and r[1] end,
		}
		for _, src in ipairs(sources) do
			local o, model = pcall(src)
			if o and model then
				local acc = model:IsA("Accessory") and model or model:FindFirstChildWhichIsA("Accessory", true)
				if acc then
					acc.Parent = nil
					if model ~= acc then pcall(function() model:Destroy() end) end
					return acc
				end
			end
		end
	end

	local function addAccessory(id)
		local char, hum = getChar()
		if not char then setStatus("acc", "No character found", true) return false end
		local acc = loadAccessory(id)
		if acc then
			local o = pcall(function() hum:AddAccessory(acc) end)
			if not o then o = pcall(function() acc.Parent = char end) end
			if o then
				Added[#Added + 1] = {id = id, inst = acc}
				return true
			end
		end
		local o, e = pcall(function()
			local d = hum:GetAppliedDescription()
			local list = d:GetAccessories(true)
			local atype = Enum.AccessoryType.Hat
			if MarketplaceService then
				local okp, info = pcall(function() return MarketplaceService:GetProductInfo(id) end)
				if okp and info and ACC_TYPES[info.AssetTypeId] then
					atype = Enum.AccessoryType[ACC_TYPES[info.AssetTypeId]]
				end
			end
			list[#list + 1] = {AssetId = id, AccessoryType = atype, Order = #list + 1, Puffiness = 1, IsLayered = false}
			d:SetAccessories(list, true)
			hum:ApplyDescription(d)
		end)
		if o then
			Added[#Added + 1] = {id = id}
			return true
		end
		print("GlassUI: accessory description method failed: " .. tostring(e))
		return false
	end

	local function removeEntry(e)
		if e.inst then
			pcall(function() e.inst:Destroy() end)
		else
			local _, hum = getChar()
			if hum then
				pcall(function()
					local d = hum:GetAppliedDescription()
					local list = d:GetAccessories(true)
					for i = #list, 1, -1 do
						if list[i].AssetId == e.id then table.remove(list, i) break end
					end
					d:SetAccessories(list, true)
					hum:ApplyDescription(d)
				end)
			end
		end
	end

	local function doAdd()
		local box = Controls.accId and Controls.accId.box
		local id = tonumber(tostring(box and box.Text or ""):match("%d+"))
		if not id then setStatus("acc", "Enter an accessory ID", true) return end
		setStatus("acc", "Adding...")
		spawnFn(function()
			if addAccessory(id) then
				setStatus("acc", "Added: " .. id .. " (" .. #Added .. " total)")
			else
				setStatus("acc", "Failed to add " .. id, true)
			end
		end)
	end

	local function removeLast()
		local e = table.remove(Added)
		if not e then setStatus("acc", "Nothing to remove", true) return end
		spawnFn(function()
			removeEntry(e)
			setStatus("acc", "Removed: " .. e.id)
		end)
	end
	local function removeAllAdded()
		local list = Added
		Added = {}
		spawnFn(function()
			for _, e in ipairs(list) do removeEntry(e) end
			setStatus("acc", "Removed " .. #list .. " added")
		end)
	end
	local function stripAll()
		local char = getChar()
		if not char then return end
		for _, v in ipairs(char:GetChildren()) do
			if v:IsA("Accessory") then v:Destroy() end
		end
		Added = {}
		setStatus("acc", "All accessories removed")
	end

	-- Respawn handling
	connect(lp.CharacterAdded, function(char)
		Avatar.method, Avatar.original, Avatar.snap = nil, nil, nil
		Kork.method, Kork.orig, Kork.origLeg, Head.orig = nil, nil, nil, nil
		spawnFn(function()
			local hum = char:WaitForChild("Humanoid", 10)
			if not hum then return end
			waitFn(1.5)
			if Avatar.on then applyAvatar() else reapplyExtras() end
			local ids = {}
			for _, e in ipairs(Added) do ids[#ids + 1] = e.id end
			Added = {}
			if Acc.keep then
				for _, id in ipairs(ids) do addAccessory(id) end
			end
		end)
	end)

	-- Theme actions
	local slotSel, slots = "1", {}
	local function doExport()
		local o, s = pcall(exportTheme)
		if not o then setStatus("theme", "Export unavailable here", true) return end
		Controls.themeCode.box.Text = s
		local copied = pcall(function() setclipboard(s) end)
		setStatus("theme", copied and "Copied to clipboard" or "Code placed in box")
	end
	local function doImport()
		local good = importTheme(Controls.themeCode.box.Text)
		setStatus("theme", good and "Theme imported" or "Invalid theme code", not good)
	end
	local function resetTheme()
		applyPreset("Midnight")
		T.radius, T.family, T.sizeOffset, T.uiScale = 18, "Gotham", 0, 1
		applyTheme()
		setStatus("theme", "Theme reset")
	end

	local function unload()
		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		closePopup()
		if blurFx then pcall(function() blurFx:Destroy() end) end
		pcall(function() gui:Destroy() end)
		if _G then _G.GlassUI_Unload = nil end
	end
	if _G then _G.GlassUI_Unload = unload end

	local pct = function(v) return string.format("%d%%", math.floor(v * 100 + 0.5)) end
	local int = function(v) return string.format("%d", math.floor(v + 0.5)) end
	local KEYS = {"F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "Insert", "Delete", "Home", "End", "RightShift", "RightControl", "Backquote"}

	-- =====================================================
	-- PAGES
	-- =====================================================
	buildPage("Avatar", {
		left = {
			{"Appearance", {
				{"Avatar Changer", "toggle", {
					id = "avatarToggle", input = {placeholder = "User ID", width = 100, onEnter = function()
						if Avatar.on then runAvatar() end
					end},
					get = function() return Avatar.on end,
					set = function(v)
						Avatar.on = v
						if v then runAvatar() else spawnFn(restoreAvatar) end
					end,
				}},
				{"Korblox", "toggle", {
					id = "korblox",
					get = function() return Kork.on end,
					set = function(v)
						Kork.on = v
						spawnFn(function()
							local good = doKorblox(v)
							if v and not good then
								Kork.on = false
								Controls.korblox.refresh()
								setStatus("avatar", "Korblox failed", true)
							end
						end)
					end,
				}},
				{"Headless", "toggle", {
					id = "headless",
					get = function() return Head.on end,
					set = function(v)
						Head.on = v
						spawnFn(function()
							local good = doHeadless(v)
							if v and not good then
								Head.on = false
								Controls.headless.refresh()
								setStatus("avatar", "Headless failed", true)
							end
						end)
					end,
				}},
			}},
		},
		right = {
			{"Status", {
				{"Avatar", "status", {id = "avatar", text = "Idle"}},
			}},
		},
	})

	buildPage("Accessories", {
		left = {
			{"Add Accessory", {
				{"Accessory ID", "input", {id = "accId", placeholder = "Asset ID", width = 140, onEnter = function() doAdd() end}},
				{"Add Accessory", "button", {onClick = doAdd}},
				{"Status", "status", {id = "acc", text = "Idle"}},
			}},
		},
		right = {
			{"Manage", {
				{"Remove Last Added", "arrow", {onClick = removeLast}},
				{"Remove All Added", "arrow", {onClick = removeAllAdded}},
				{"Strip All Accessories", "arrow", {onClick = stripAll}},
				{"Keep After Respawn", "toggle", {default = true, onChange = function(v) Acc.keep = v end}},
			}},
		},
	})

	buildPage("Legit", {placeholder = "Coming soon"})

	buildPage("Personalization", {
		left = {
			{"Theme", {
				{"Preset", "dropdown", {options = presetOrder, key = "preset", set = function(v) applyPreset(v) end}},
				{"Accent", "swatches", {key = "accent", colors = {
					C(78, 124, 245), C(170, 92, 255), C(255, 92, 124), C(60, 210, 160),
					C(255, 160, 60), C(60, 200, 240), C(255, 72, 72), C(235, 235, 235),
				}}},
				{"Accent Hue", "slider", {min = 0, max = 1, format = pct,
					get = function() local h = T.accent:ToHSV() return h end,
					set = function(v)
						local _, s, vv = T.accent:ToHSV()
						T.accent = Color3.fromHSV(v, math.max(s, 0.55), math.max(vv, 0.85))
						T.preset = "Custom"
						applyTheme()
					end}},
				{"Blur Background", "toggle", {key = "blur"}},
				{"Blur Amount", "slider", {key = "blurSize", min = 0, max = 40, step = 1, format = int}},
			}},
			{"Surface", {
				{"Window Transparency", "slider", {key = "windowTrans", min = 0, max = 1, step = 0.01, format = pct}},
				{"Panel Transparency", "slider", {key = "panelTrans", min = 0, max = 1, step = 0.01, format = pct}},
				{"Card Transparency", "slider", {key = "cardTrans", min = 0, max = 1, step = 0.01, format = pct}},
				{"Field Transparency", "slider", {key = "fieldTrans", min = 0, max = 1, step = 0.01, format = pct}},
				{"Outline Transparency", "slider", {key = "strokeTrans", min = 0, max = 1, step = 0.01, format = pct}},
				{"Gradient Strength", "slider", {key = "gradient", min = 0, max = 1, step = 0.01, format = pct}},
			}},
			{"Shape & Text", {
				{"Corner Radius", "slider", {key = "radius", min = 0, max = 28, step = 1, format = int}},
				{"Menu Scale", "slider", {key = "uiScale", min = 0.7, max = 1.3, step = 0.05, deferred = true}},
				{"Font", "dropdown", {key = "family", options = FAMILY_NAMES}},
				{"Text Size", "slider", {key = "sizeOffset", min = -2, max = 4, step = 1, format = int}},
			}},
		},
		right = {
			{"Colors", {
				{"Accent", "color", {key = "accent"}},
				{"Window", "color", {key = "window"}},
				{"Panel", "color", {key = "panel"}},
				{"Card", "color", {key = "card"}},
				{"Fields", "color", {key = "field"}},
				{"Text", "color", {key = "text"}},
				{"Muted Text", "color", {key = "muted"}},
				{"Toggle Off", "color", {key = "toggleOff"}},
				{"Knob / Button Text", "color", {key = "knob"}},
				{"Outline", "color", {key = "stroke"}},
			}},
			{"Share & Save", {
				{"Theme Code", "input", {id = "themeCode", placeholder = "Paste code", width = 140}},
				{"Export Theme", "arrow", {onClick = doExport}},
				{"Import Theme", "arrow", {onClick = doImport}},
				{"Slot", "dropdown", {options = {"1", "2", "3"}, default = "1", width = 70, onChange = function(v) slotSel = v end}},
				{"Save To Slot", "arrow", {onClick = function()
					local o, s = pcall(exportTheme)
					if o then slots[slotSel] = s; setStatus("theme", "Saved to slot " .. slotSel)
					else setStatus("theme", "Save unavailable", true) end
				end}},
				{"Load Slot", "arrow", {onClick = function()
					if slots[slotSel] and importTheme(slots[slotSel]) then setStatus("theme", "Loaded slot " .. slotSel)
					else setStatus("theme", "Slot " .. slotSel .. " is empty", true) end
				end}},
				{"Reset Theme", "arrow", {onClick = resetTheme}},
				{"Status", "status", {id = "theme", text = "Ready"}},
			}},
		},
	})

	buildPage("Inventory", {
		left = {
			{"Items", {
				{"Category", "dropdown", {options = {"All", "Hats", "Tools", "Gear"}, default = "All"}},
				{"Sort By", "dropdown", {options = {"Recent", "Name", "Rarity"}, default = "Recent"}},
				{"Equipped Only", "toggle", {default = false}},
				{"Refresh", "arrow", {}},
			}},
		},
		right = {
			{"Quick Access", {
				{"Hats", "arrow", {}},
				{"Tools", "arrow", {}},
				{"Gear", "arrow", {}},
				{"Emotes", "arrow", {}},
			}},
		},
	})

	buildPage("Miscellaneous", {
		left = {
			{"Interface", {
				{"Menu Key", "dropdown", {key = "menuKey", options = KEYS, width = 100}},
				{"Reset Position", "arrow", {onClick = function() window.Position = UDim2.fromScale(0.5, 0.5) end}},
				{"Reset Theme", "arrow", {onClick = resetTheme}},
				{"Unload UI", "arrow", {onClick = unload}},
			}},
		},
		right = {
			{"About", {
				{"Version", "status", {text = "1.0"}},
				{"Mode", "status", {text = "Client sided"}},
			}},
		},
	})

	-- =====================================================
	-- DRAGGING + TOGGLE KEY
	-- =====================================================
	local dragging, dragStart, startPos = false, nil, nil
	topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = window.Position
			closePopup()
		end
	end)
	connect(UIS.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	connect(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	connect(UIS.InputBegan, function(input)
		if input.KeyCode.Name == T.menuKey then
			window.Visible = not window.Visible
			closePopup()
			pcall(updateBlur)
		end
	end)

	selectTab("Avatar")
	applyTheme()
	print("GlassUI: loaded, press " .. T.menuKey .. " to toggle")
end)

if not ok then
	warn("GlassUI error: " .. tostring(err))
	print("GlassUI error: " .. tostring(err))
end

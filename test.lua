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
		"blur", "blurSize", "glow", "radius", "sizeOffset"}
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
		glow = 0, radius = 18, sizeOffset = 0,
	}
	local function def(name, t)
		local full = {}
		for k, v in pairs(presets["Midnight"]) do full[k] = v end
		for k, v in pairs(t) do full[k] = v end
		presets[name] = full
	end
	def("Liquid Glass", {
		window = C(16, 19, 38), windowTrans = 0.3, gradient = 0.3,
		panel = C(22, 26, 52), panelTrans = 0.6,
		card = C(34, 40, 78), cardTrans = 0.55,
		fieldTrans = 0.9,
		text = C(242, 245, 255), muted = C(150, 160, 198), accent = C(116, 124, 255),
		toggleOff = C(66, 72, 112),
		stroke = C(150, 160, 255), strokeTrans = 0.62,
		blur = true, blurSize = 18, glow = 0.65, radius = 16, sizeOffset = 1,
	})
	def("Clear Glass", {
		window = C(12, 14, 28), windowTrans = 0.5, gradient = 0.2,
		panel = C(255, 255, 255), panelTrans = 0.94, card = C(255, 255, 255), cardTrans = 0.92,
		fieldTrans = 0.88, text = C(255, 255, 255), muted = C(190, 198, 222), accent = C(130, 175, 255),
		toggleOff = C(90, 100, 130), stroke = C(255, 255, 255), strokeTrans = 0.6,
		blur = true, blurSize = 12, glow = 0.4, radius = 16, sizeOffset = 1,
	})
	def("Aurora", {
		window = C(34, 26, 58), panel = C(22, 17, 40), card = C(30, 24, 52),
		text = C(236, 230, 255), muted = C(150, 138, 185), accent = C(170, 92, 255), toggleOff = C(66, 58, 96),
		glow = 0.3,
	})
	def("Crimson", {
		window = C(40, 20, 25), panel = C(26, 13, 16), card = C(34, 17, 21),
		text = C(250, 232, 234), muted = C(160, 120, 126), accent = C(255, 72, 92), toggleOff = C(84, 52, 58),
		glow = 0.3,
	})
	def("Emerald", {
		window = C(18, 40, 34), panel = C(10, 24, 21), card = C(16, 36, 31),
		text = C(226, 248, 240), muted = C(112, 156, 140), accent = C(52, 211, 153), toggleOff = C(48, 76, 68),
		glow = 0.3,
	})
	def("Sakura", {
		window = C(52, 30, 44), panel = C(34, 20, 30), card = C(42, 25, 37),
		text = C(255, 236, 246), muted = C(176, 130, 156), accent = C(255, 128, 184), toggleOff = C(92, 58, 80),
		glow = 0.3,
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

	local T = {family = "Gotham", uiScale = 1, menuKey = "F4", preset = "Midnight"}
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
		t.family, t.uiScale = T.family, T.uiScale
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
	-- ROOT, GLOW AND WINDOW
	-- =====================================================
	local gui = new("ScreenGui", {Name = "GlassUI", ResetOnSpawn = false, IgnoreGuiInset = true}, playerGui)
	local root = new("Frame", {
		Size = UDim2.fromOffset(860, 580), Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, BorderSizePixel = 0,
	}, gui)
	local scaleObj = new("UIScale", {}, root)
	bind(function() scaleObj.Scale = T.uiScale end)

	-- glow: stacked soft rings behind the window, tinted by the accent
	local RINGS, STEP = 10, 3
	local rings = {}
	for i = 1, RINGS do
		local off = STEP * (i - 1)
		local r = new("Frame", {
			Size = UDim2.new(1, off * 2, 1, off * 2), Position = UDim2.fromOffset(-off, -off),
			BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
		}, root)
		local c = new("UICorner", {}, r)
		local s = new("UIStroke", {Thickness = STEP}, r)
		pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
		rings[i] = {c = c, s = s}
	end
	bind(function()
		for i, r in ipairs(rings) do
			r.c.CornerRadius = UDim.new(0, math.max(0, T.radius + STEP * (i - 1)))
			r.s.Color = T.accent
			local a = T.glow * 0.34 * (1 - (i - 1) / RINGS) ^ 2
			r.s.Transparency = 1 - math.clamp(a, 0, 1)
		end
	end)

	local window = new("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ZIndex = 2}, root)
	surface(window, "window")
	corner(window, 0)
	stroke(window, 0, 1.2)
	local grad = new("UIGradient", {Rotation = 90}, window)
	bind(function()
		local s = 1 - T.gradient
		grad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(s, s, s))
	end)

	updateBlur = function()
		if not Lighting then return end
		if T.blur and root.Visible then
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

	-- =====================================================
	-- POPUPS (dropdown + color picker)
	-- =====================================================
	local popup, blocker, pickerDrag
	local function closePopup()
		pickerDrag = nil
		if popup then popup:Destroy(); popup = nil end
		if blocker then blocker:Destroy(); blocker = nil end
	end
	local function pointerOf(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			return Vector2.new(input.Position.X, input.Position.Y)
		end
		return UIS:GetMouseLocation()
	end
	local function makePopup(anchor, w, h, alignRight)
		closePopup()
		local s = T.uiScale
		local rel = (anchor.AbsolutePosition - window.AbsolutePosition) / s
		local aw, ah = anchor.AbsoluteSize.X / s, anchor.AbsoluteSize.Y / s
		local winW, winH = window.AbsoluteSize.X / s, window.AbsoluteSize.Y / s
		local x = alignRight and (rel.X + aw - w) or rel.X
		x = math.clamp(x, 4, math.max(4, winW - w - 4))
		local y = rel.Y + ah + 4
		if y + h > winH - 4 then y = math.max(4, rel.Y - h - 4) end
		local lum = 0.299 * T.text.R + 0.587 * T.text.G + 0.114 * T.text.B
		local bg = (lum > 0.5) and T.window:Lerp(Color3.new(0, 0, 0), 0.55) or T.window:Lerp(Color3.new(1, 1, 1), 0.55)

		blocker = new("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
			AutoButtonColor = false, ZIndex = 90}, window)
		blocker.MouseButton1Click:Connect(closePopup)
		popup = new("Frame", {
			Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y), BackgroundColor3 = bg,
			BackgroundTransparency = 0.02, BorderSizePixel = 0, Active = true, ZIndex = 100,
		}, window)
		new("UICorner", {CornerRadius = UDim.new(0, math.max(4, T.radius - 8))}, popup)
		local ps = new("UIStroke", {Color = T.stroke, Transparency = math.min(1, T.strokeTrans + 0.05), Thickness = 1}, popup)
		pcall(function() ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
		return popup
	end

	local function openDropdown(anchor, options, current, onPick)
		local itemH, pad = 26, 4
		local h = math.min(#options, 7) * itemH + pad * 2
		local p = makePopup(anchor, anchor.AbsoluteSize.X / T.uiScale, h, false)
		local sf = new("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
			CanvasSize = UDim2.new(0, 0, 0, #options * itemH + pad * 2), ZIndex = 101,
		}, p)
		for n, opt in ipairs(options) do
			local b = new("TextButton", {
				Size = UDim2.new(1, -8, 0, itemH), Position = UDim2.fromOffset(4, pad + (n - 1) * itemH),
				BackgroundColor3 = T.accent, BackgroundTransparency = 1, Text = tostring(opt),
				Font = fontOf("m"), TextSize = 12 + T.sizeOffset, AutoButtonColor = false, BorderSizePixel = 0,
				TextColor3 = (opt == current) and T.accent or T.text, TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 102,
			}, sf)
			new("UIPadding", {PaddingLeft = UDim.new(0, 8)}, b)
			new("UICorner", {CornerRadius = UDim.new(0, math.max(3, T.radius - 12))}, b)
			b.MouseEnter:Connect(function() TweenService:Create(b, quick, {BackgroundTransparency = 0.82}):Play() end)
			b.MouseLeave:Connect(function() TweenService:Create(b, quick, {BackgroundTransparency = 1}):Play() end)
			b.MouseButton1Click:Connect(function()
				closePopup()
				onPick(opt)
			end)
		end
	end

	local function openColorPicker(anchor, getC, setC)
		local W, H = 196, 184
		local p = makePopup(anchor, W, H, true)
		local h, s, v = getC():ToHSV()
		local white = Color3.new(1, 1, 1)

		local sv = new("Frame", {
			Size = UDim2.fromOffset(W - 20, 120), Position = UDim2.fromOffset(10, 10),
			BackgroundColor3 = Color3.fromHSV(h, 1, 1), BorderSizePixel = 0, Active = true, ZIndex = 101,
		}, p)
		new("UICorner", {CornerRadius = UDim.new(0, 8)}, sv)
		local wl = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 102}, sv)
		new("UICorner", {CornerRadius = UDim.new(0, 8)}, wl)
		new("UIGradient", {Transparency = NumberSequence.new(0, 1)}, wl)
		local bl = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 103}, sv)
		new("UICorner", {CornerRadius = UDim.new(0, 8)}, bl)
		new("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(1, 0)}, bl)
		local cur = new("Frame", {Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 104}, sv)
		pill(cur)
		new("UIStroke", {Color = white, Thickness = 2}, cur)

		local hue = new("Frame", {
			Size = UDim2.fromOffset(W - 20, 12), Position = UDim2.fromOffset(10, 140),
			BackgroundColor3 = white, BorderSizePixel = 0, Active = true, ZIndex = 101,
		}, p)
		pill(hue)
		local kps = {}
		for i = 0, 6 do
			kps[#kps + 1] = ColorSequenceKeypoint.new(i / 6, (i == 6) and Color3.new(1, 0, 0) or Color3.fromHSV(i / 6, 1, 1))
		end
		new("UIGradient", {Color = ColorSequence.new(kps)}, hue)
		local hcur = new("Frame", {Size = UDim2.fromOffset(6, 18), BackgroundColor3 = white, BorderSizePixel = 0, ZIndex = 102}, hue)
		new("UICorner", {CornerRadius = UDim.new(0, 3)}, hcur)
		new("UIStroke", {Color = Color3.new(0, 0, 0), Transparency = 0.6, Thickness = 1}, hcur)

		local prev = new("Frame", {
			Size = UDim2.fromOffset(W - 20, 12), Position = UDim2.fromOffset(10, 162),
			BorderSizePixel = 0, ZIndex = 101,
		}, p)
		pill(prev)

		local function update(push)
			sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			cur.Position = UDim2.new(s, -6, 1 - v, -6)
			hcur.Position = UDim2.new(h, -3, 0.5, -9)
			local c = Color3.fromHSV(h, s, v)
			prev.BackgroundColor3 = c
			if push then setC(c) end
		end
		local function svFrom(pos)
			s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
			v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
			update(true)
		end
		local function hueFrom(pos)
			h = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.9999)
			update(true)
		end
		local function begin(fn)
			return function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					pickerDrag = fn
					fn(pointerOf(inp))
				end
			end
		end
		sv.InputBegan:Connect(begin(svFrom))
		hue.InputBegan:Connect(begin(hueFrom))
		update(false)
	end

	-- =====================================================
	-- ICONS (drawn from shapes, no asset IDs needed)
	-- =====================================================
	local function buildIcon(parent, kind)
		local box = new("Frame", {Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1, BorderSizePixel = 0}, parent)
		local parts = {}
		local function rad(f, r)
			if r == true then
				new("UICorner", {CornerRadius = UDim.new(0.5, 0)}, f)
			elseif r and r > 0 then
				new("UICorner", {CornerRadius = UDim.new(0, r)}, f)
			end
		end
		local function outline(par, x, y, w, h, r, rot)
			local f = new("Frame", {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
				BackgroundTransparency = 1, BorderSizePixel = 0, Rotation = rot or 0}, par)
			rad(f, r)
			local s = new("UIStroke", {Thickness = 1.5}, f)
			parts[#parts + 1] = {s, "Color"}
			return f
		end
		local function solid(par, x, y, w, h, r, rot)
			local f = new("Frame", {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
				BorderSizePixel = 0, Rotation = rot or 0}, par)
			rad(f, r)
			parts[#parts + 1] = {f, "BackgroundColor3"}
			return f
		end
		local function clip(x, y, w, h)
			return new("Frame", {Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
				BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true}, box)
		end

		if kind == "person" then
			box.ClipsDescendants = true
			outline(box, 5, 2, 8, 8, true)
			outline(box, 3, 14, 12, 12, true)
		elseif kind == "glasses" then
			outline(box, 1.5, 6, 6, 6, true)
			outline(box, 10.5, 6, 6, 6, true)
		elseif kind == "mouse" then
			outline(box, 4, 2, 10, 14, 5)
			solid(box, 8, 5, 2, 4, 1)
		elseif kind == "image" then
			local rect = outline(box, 2, 3, 14, 12, 3)
			rect.ClipsDescendants = true
			solid(rect, 2, 2, 3, 3, true)
			solid(rect, 3, 6, 8, 8, 0, 45)
			solid(rect, 8, 8, 6, 6, 0, 45)
		elseif kind == "layers" then
			outline(box, 5.5, 2, 7, 7, 0, 45)
			local c1 = clip(0, 8.5, 18, 7)
			outline(c1, 5.5, -3.5, 7, 7, 0, 45)
			local c2 = clip(0, 11.5, 18, 7)
			outline(c2, 5.5, -3.5, 7, 7, 0, 45)
		elseif kind == "sliders" then
			solid(box, 2, 3, 14, 2, 1)
			solid(box, 2, 8, 14, 2, 1)
			solid(box, 2, 13, 14, 2, 1)
			solid(box, 10, 1.5, 5, 5, true)
			solid(box, 3, 6.5, 5, 5, true)
			solid(box, 9, 11.5, 5, 5, true)
		end

		local function setColor(col, animate)
			for _, p in ipairs(parts) do
				if animate then
					TweenService:Create(p[1], quick, {[p[2]] = col}):Play()
				else
					p[1][p[2]] = col
				end
			end
		end
		return {box = box, setColor = setColor}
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
			TweenService:Create(t.btn, quick, {
				BackgroundColor3 = T.accent,
				BackgroundTransparency = active and 0.82 or 1,
				TextColor3 = active and T.text or T.muted,
			}):Play()
			t.icon.setColor(active and T.accent or T.muted, true)
			pages[n].Visible = active
		end
	end

	local function addTab(name, y, iconKind)
		local btn = new("TextButton", {
			Size = UDim2.fromOffset(170, 34), Position = UDim2.fromOffset(10, y), BackgroundTransparency = 1,
			Text = name, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, BorderSizePixel = 0,
		}, window)
		corner(btn, -9)
		new("UIPadding", {PaddingLeft = UDim.new(0, 38)}, btn)
		styleText(btn, "m", 13, "muted")
		local icon = buildIcon(btn, iconKind)
		icon.box.Position = UDim2.new(0, -26, 0.5, -9)
		bind(function()
			local active = (current == name)
			btn.BackgroundColor3 = T.accent
			btn.BackgroundTransparency = active and 0.82 or 1
			btn.TextColor3 = active and T.text or T.muted
			icon.setColor(active and T.accent or T.muted)
		end)
		btn.MouseButton1Click:Connect(function() selectTab(name) end)
		btn.MouseEnter:Connect(function()
			if current ~= name then TweenService:Create(btn, quick, {BackgroundTransparency = 0.92}):Play() end
		end)
		btn.MouseLeave:Connect(function()
			if current ~= name then TweenService:Create(btn, quick, {BackgroundTransparency = 1}):Play() end
		end)
		tabs[name] = {btn = btn, icon = icon}
	end

	sectionLabel("PROFILE", 78)
	addTab("Avatar", 98, "person")
	addTab("Accessories", 136, "glasses")
	addTab("Legit", 174, "mouse")
	sectionLabel("COMMON", 228)
	addTab("Personalization", 248, "image")
	addTab("Inventory", 286, "layers")
	addTab("Miscellaneous", 324, "sliders")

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
			lbl = label(row, text, {Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(14, 0),
				TextTruncate = Enum.TextTruncate.AtEnd})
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
			local sw = new("TextButton", {Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -58, 0.5, -11),
				Text = "", AutoButtonColor = false, BorderSizePixel = 0}, row)
			corner(sw, -11)
			local sws = new("UIStroke", {Color = Color3.new(1, 1, 1), Transparency = 0.75, Thickness = 1}, sw)
			pcall(function() sws.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
			local function refresh() sw.BackgroundColor3 = get() end
			ctl.refresh = refresh
			bind(refresh)
			sw.MouseEnter:Connect(function() sws.Transparency = 0.3 end)
			sw.MouseLeave:Connect(function() sws.Transparency = 0.75 end)
			sw.MouseButton1Click:Connect(function()
				openColorPicker(sw, get, function(c) set(c) end)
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

	local function isAdded(v)
		for _, e in ipairs(Added) do
			if e.inst == v then return true end
		end
		return false
	end
	local APPEAR = {"Accessory", "Shirt", "Pants", "ShirtGraphic", "BodyColors"}
	local function isAppearance(v)
		if isAdded(v) then return false end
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

	local function attachAcc(hum, acc)
		local good = pcall(function() hum:AddAccessory(acc) end)
		if not good then good = pcall(function() acc.Parent = hum.Parent end) end
		return good
	end
	local function removeLooseAccessories(char)
		for _, v in ipairs(char:GetChildren()) do
			if v:IsA("Accessory") and not isAdded(v) then v:Destroy() end
		end
	end
	local ACC_FIELDS = {"HatAccessory", "HairAccessory", "FaceAccessory", "NeckAccessory",
		"ShouldersAccessory", "FrontAccessory", "BackAccessory", "WaistAccessory"}
	local function clearDescAccessories(d)
		pcall(function() d:SetAccessories({}, true) end)
		for _, f in ipairs(ACC_FIELDS) do pcall(function() d[f] = "" end) end
	end

	-- Accessory loading (used by the avatar changer and the Accessories tab)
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

	-- Finds the target player's accessories (hair, hats, etc) using up to 3 methods
	local function getAccessoryModels(id, fullDesc, accList, hum)
		local list = {}
		local o, model = pcall(function() return Players:GetCharacterAppearanceAsync(id) end)
		if o and model then
			for _, v in ipairs(model:GetChildren()) do
				if v:IsA("Accessory") then list[#list + 1] = v end
			end
		end
		if #list > 0 then return list, "appearance" end

		if fullDesc then
			local o2, m2 = pcall(function() return Players:CreateHumanoidModelFromDescription(fullDesc, hum.RigType) end)
			if o2 and m2 then
				for _, v in ipairs(m2:GetDescendants()) do
					if v:IsA("Accessory") then list[#list + 1] = v end
				end
			end
		end
		if #list > 0 then return list, "model" end

		for _, a in ipairs(accList) do
			local acc = loadAccessory(a.AssetId)
			if acc then list[#list + 1] = acc end
		end
		return list, "assets"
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

		local fullDesc, accList, applied = nil, {}, false
		local o, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserId(id) end)
		if o and desc then
			pcall(function() fullDesc = desc:Clone() end)
			pcall(function() accList = desc:GetAccessories(true) end)
			-- the engine can't load accessory models on the client, so those are added manually below
			clearDescAccessories(desc)
			local o2, e2 = pcall(function() hum:ApplyDescription(desc) end)
			if o2 then
				applied = true
				Avatar.method = "desc"
			else
				print("GlassUI: ApplyDescription failed: " .. tostring(e2))
			end
		end

		if not applied then
			local o3, e3 = pcall(function()
				local model = Players:GetCharacterAppearanceAsync(id)
				for _, v in ipairs(char:GetChildren()) do
					if isAppearance(v) and not v:IsA("Accessory") then v:Destroy() end
				end
				for _, v in ipairs(model:GetChildren()) do
					if isAppearance(v) and not v:IsA("Accessory") then v.Parent = char end
				end
				local head = char:FindFirstChild("Head")
				local mHead = model:FindFirstChild("Head")
				local face = head and head:FindFirstChildOfClass("Decal")
				local mFace = mHead and mHead:FindFirstChildOfClass("Decal")
				if face and mFace then face.Texture = mFace.Texture end
			end)
			if not o3 then
				print("GlassUI: manual avatar method failed: " .. tostring(e3))
				setStatus("avatar", "Could not load avatar", true)
				return false
			end
			Avatar.method = "manual"
		end

		Kork.orig, Head.orig = nil, nil

		local models, how = getAccessoryModels(id, fullDesc, accList, hum)
		local n = 0
		if #models > 0 then
			removeLooseAccessories(char)
			for _, acc in ipairs(models) do
				if attachAcc(hum, acc) then n = n + 1 end
			end
		end
		reapplyExtras()

		if n == 0 and #accList > 0 then
			setStatus("avatar", "Applied " .. id .. " (accessories failed)", true)
		else
			setStatus("avatar", "Applied " .. id .. " (" .. n .. " accessories)")
		end
		print("GlassUI: accessory source: " .. tostring(how))
		return true
	end

	local function restoreAvatar()
		local char, hum = getChar()
		if char and Avatar.method ~= nil then
			if Avatar.method == "desc" and Avatar.original then
				pcall(function()
					clearDescAccessories(Avatar.original)
					hum:ApplyDescription(Avatar.original)
				end)
			end
			if Avatar.snap then
				pcall(function()
					if Avatar.method == "manual" then
						for _, v in ipairs(char:GetChildren()) do
							if isAppearance(v) and not v:IsA("Accessory") then v:Destroy() end
						end
					end
					removeLooseAccessories(char)
					for _, v in ipairs(Avatar.snap.items) do
						if v:IsA("Accessory") then
							attachAcc(hum, v)
						elseif Avatar.method == "manual" then
							v.Parent = char
						end
					end
					if Avatar.method == "manual" then
						local head = char:FindFirstChild("Head")
						local f = head and head:FindFirstChildOfClass("Decal")
						if f and Avatar.snap.face then f.Texture = Avatar.snap.face end
					end
				end)
			end
			Kork.orig, Head.orig = nil, nil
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

	-- Accessories tab
	local ACC_TYPES = {[8] = "Hat", [41] = "Hair", [42] = "Face", [43] = "Neck", [44] = "Shoulder", [45] = "Front", [46] = "Back", [47] = "Waist"}

	local function addAccessory(id)
		local char, hum = getChar()
		if not char then setStatus("acc", "No character found", true) return false end
		local acc = loadAccessory(id)
		if acc and attachAcc(hum, acc) then
			Added[#Added + 1] = {id = id, inst = acc}
			return true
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
			local ids = {}
			for _, e in ipairs(Added) do ids[#ids + 1] = e.id end
			Added = {}
			if Avatar.on then applyAvatar() else reapplyExtras() end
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
		T.family, T.uiScale = "Gotham", 1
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
				{"Glow Strength", "slider", {key = "glow", min = 0, max = 1, step = 0.01, format = pct}},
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
				{"Reset Position", "arrow", {onClick = function() root.Position = UDim2.fromScale(0.5, 0.5) end}},
				{"Reset Theme", "arrow", {onClick = resetTheme}},
				{"Unload UI", "arrow", {onClick = unload}},
			}},
		},
		right = {
			{"About", {
				{"Version", "status", {text = "1.1"}},
				{"Mode", "status", {text = "Client sided"}},
			}},
		},
	})

	-- =====================================================
	-- DRAGGING + COLOR PICKER DRAG + TOGGLE KEY
	-- =====================================================
	local dragging, dragStart, startPos = false, nil, nil
	topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = root.Position
			closePopup()
		end
	end)
	connect(UIS.InputChanged, function(input)
		local moving = input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
		if not moving then return end
		if pickerDrag then pickerDrag(pointerOf(input)) end
		if dragging then
			local d = input.Position - dragStart
			root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	connect(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
			pickerDrag = nil
		end
	end)
	connect(UIS.InputBegan, function(input)
		if input.KeyCode.Name == T.menuKey then
			root.Visible = not root.Visible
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

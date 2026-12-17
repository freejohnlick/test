print("GlassUI: starting")

local ok, err = pcall(function()
	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")

	local TOGGLE_KEY = Enum.KeyCode.F4
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")

	local old = playerGui:FindFirstChild("GlassUI")
	if old then old:Destroy() end

	-- Theme
	local WINDOW = Color3.fromRGB(10, 13, 20)
	local PANEL  = Color3.fromRGB(15, 19, 29)
	local CARD   = Color3.fromRGB(19, 24, 36)
	local TEXT   = Color3.fromRGB(226, 231, 245)
	local MUTED  = Color3.fromRGB(118, 127, 152)
	local ACCENT = Color3.fromRGB(78, 124, 245)
	local WHITE  = Color3.fromRGB(255, 255, 255)
	local ROW    = 34

	local quick = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

	-- Helpers
	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end
	local function corner(o, r)
		new("UICorner", {CornerRadius = UDim.new(0, r)}, o)
	end
	local function stroke(o, trans, thick, color)
		return new("UIStroke", {Color = color or WHITE, Transparency = trans, Thickness = thick or 1}, o)
	end
	local function label(parent, text, props)
		local p = {
			BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamMedium,
			TextSize = 13, TextColor3 = TEXT, TextXAlignment = Enum.TextXAlignment.Left,
		}
		for k, v in pairs(props or {}) do p[k] = v end
		return new("TextLabel", p, parent)
	end

	-- Root
	local gui = new("ScreenGui", {Name = "GlassUI", ResetOnSpawn = false}, playerGui)

	local window = new("Frame", {
		Size = UDim2.fromOffset(820, 560),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WINDOW,
		BackgroundTransparency = 0.06,
		BorderSizePixel = 0,
	}, gui)
	corner(window, 18)
	stroke(window, 0.86, 1.2)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(Color3.fromRGB(26, 31, 46), Color3.fromRGB(8, 10, 16)),
	}, window)

	-- Sidebar
	label(window, "GL", {
		Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(18, 16),
		Font = Enum.Font.GothamBlack, TextSize = 20,
	})
	label(window, "Glass", {
		Size = UDim2.fromOffset(110, 16), Position = UDim2.fromOffset(56, 17),
		Font = Enum.Font.GothamBold, TextSize = 14,
	})
	label(window, "Sandbox UI", {
		Size = UDim2.fromOffset(110, 12), Position = UDim2.fromOffset(56, 33),
		TextSize = 10, TextColor3 = MUTED,
	})

	local pages, tabs = {}, {}
	local current

	local function sectionLabel(text, y)
		label(window, text, {
			Size = UDim2.fromOffset(150, 14), Position = UDim2.fromOffset(20, y),
			Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = MUTED,
		})
	end

	local function selectTab(name)
		if current == name then return end
		current = name
		for n, t in pairs(tabs) do
			local active = (n == name)
			TweenService:Create(t.btn, quick, {BackgroundTransparency = active and 0.9 or 1}):Play()
			TweenService:Create(t.btn, quick, {TextColor3 = active and TEXT or MUTED}):Play()
			TweenService:Create(t.dot, quick, {BackgroundColor3 = active and ACCENT or MUTED}):Play()
			pages[n].Visible = active
		end
	end

	local function addTab(name, y)
		local btn = new("TextButton", {
			Size = UDim2.fromOffset(170, 34), Position = UDim2.fromOffset(10, y),
			BackgroundColor3 = WHITE, BackgroundTransparency = 1,
			Text = name, Font = Enum.Font.GothamMedium, TextSize = 13,
			TextColor3 = MUTED, TextXAlignment = Enum.TextXAlignment.Left,
			AutoButtonColor = false, BorderSizePixel = 0,
		}, window)
		corner(btn, 9)
		new("UIPadding", {PaddingLeft = UDim.new(0, 38)}, btn)
		local dot = new("Frame", {
			Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, -26, 0.5, -6),
			BackgroundColor3 = MUTED, BorderSizePixel = 0,
		}, btn)
		corner(dot, 4)
		btn.MouseButton1Click:Connect(function() selectTab(name) end)
		btn.MouseEnter:Connect(function()
			if current ~= name then
				TweenService:Create(btn, quick, {BackgroundTransparency = 0.95}):Play()
			end
		end)
		btn.MouseLeave:Connect(function()
			if current ~= name then
				TweenService:Create(btn, quick, {BackgroundTransparency = 1}):Play()
			end
		end)
		tabs[name] = {btn = btn, dot = dot}
	end

	sectionLabel("PROFILE", 78)
	addTab("Avatar", 98)
	addTab("Legit", 136)
	sectionLabel("COMMON", 190)
	addTab("Personalization", 210)
	addTab("Inventory", 248)
	addTab("Miscellaneous", 286)

	-- Profile footer
	local av = new("Frame", {
		Size = UDim2.fromOffset(32, 32), Position = UDim2.new(0, 18, 1, -52),
		BackgroundColor3 = ACCENT, BorderSizePixel = 0,
	}, window)
	corner(av, 16)
	label(av, string.upper(string.sub(player.Name, 1, 1)), {
		Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
		Font = Enum.Font.GothamBold, TextSize = 14,
	})
	label(window, player.Name, {
		Size = UDim2.fromOffset(110, 14), Position = UDim2.new(0, 58, 1, -50),
		Font = Enum.Font.GothamBold, TextSize = 12,
	})
	label(window, "Free build", {
		Size = UDim2.fromOffset(110, 12), Position = UDim2.new(0, 58, 1, -34),
		TextSize = 10, TextColor3 = MUTED,
	})

	-- Content panel
	local content = new("Frame", {
		Size = UDim2.new(1, -204, 1, -16), Position = UDim2.fromOffset(196, 8),
		BackgroundColor3 = PANEL, BackgroundTransparency = 0.1, BorderSizePixel = 0,
	}, window)
	corner(content, 14)
	stroke(content, 0.92, 1)

	-- Top bar
	local topbar = new("Frame", {
		Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1,
		BorderSizePixel = 0, Active = true,
	}, content)
	new("Frame", {
		Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, BorderSizePixel = 0,
	}, topbar)

	local function pill(text, x, w)
		local p = new("Frame", {
			Size = UDim2.fromOffset(w, 30), Position = UDim2.fromOffset(x, 10),
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, BorderSizePixel = 0,
		}, topbar)
		corner(p, 9)
		stroke(p, 0.93, 1)
		label(p, text, {
			Size = UDim2.new(1, -34, 1, 0), Position = UDim2.fromOffset(14, 0), TextSize = 13,
		})
		label(p, ">", {
			Size = UDim2.fromOffset(16, 30), Position = UDim2.new(1, -24, 0, 0),
			TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = MUTED,
			Font = Enum.Font.GothamBold, TextSize = 11, Rotation = 90,
		})
	end
	pill("Default", 14, 130)
	pill("Global", 154, 100)

	local search = new("Frame", {
		Size = UDim2.fromOffset(150, 30), Position = UDim2.new(1, -164, 0, 10),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, BorderSizePixel = 0,
	}, topbar)
	corner(search, 9)
	stroke(search, 0.93, 1)
	label(search, "Search...", {
		Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(14, 0),
		TextSize = 12, TextColor3 = MUTED,
	})

	-- Row builders
	local function makeRow(parent, i, total, d)
		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, ROW), Position = UDim2.new(0, 0, 0, (i - 1) * ROW),
			BackgroundTransparency = 1, BorderSizePixel = 0,
		}, parent)
		label(row, d[1], {Size = UDim2.new(0.5, 0, 1, 0), Position = UDim2.fromOffset(14, 0)})
		if i < total then
			new("Frame", {
				Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, -1),
				BackgroundColor3 = WHITE, BackgroundTransparency = 0.94, BorderSizePixel = 0,
			}, row)
		end

		local kind = d[2]
		if kind == "toggle" then
			local on = d[3]
			local track = new("Frame", {
				Size = UDim2.fromOffset(36, 20), Position = UDim2.new(1, -50, 0.5, -10),
				BackgroundColor3 = on and ACCENT or Color3.fromRGB(58, 64, 82), BorderSizePixel = 0,
			}, row)
			corner(track, 10)
			local knob = new("Frame", {
				Size = UDim2.fromOffset(14, 14),
				Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
				BackgroundColor3 = WHITE, BorderSizePixel = 0,
			}, track)
			corner(knob, 7)
			local hit = new("TextButton", {
				Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
			}, track)
			hit.MouseButton1Click:Connect(function()
				on = not on
				TweenService:Create(track, quick, {
					BackgroundColor3 = on and ACCENT or Color3.fromRGB(58, 64, 82)
				}):Play()
				TweenService:Create(knob, quick, {
					Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
				}):Play()
			end)

		elseif kind == "dropdown" then
			local dd = new("Frame", {
				Size = UDim2.fromOffset(112, 24), Position = UDim2.new(1, -126, 0.5, -12),
				BackgroundColor3 = WHITE, BackgroundTransparency = 0.93, BorderSizePixel = 0,
			}, row)
			corner(dd, 7)
			stroke(dd, 0.94, 1)
			label(dd, d[3], {
				Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(10, 0), TextSize = 12,
			})
			label(dd, ">", {
				Size = UDim2.fromOffset(16, 24), Position = UDim2.new(1, -20, 0, 0),
				TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = MUTED,
				Font = Enum.Font.GothamBold, TextSize = 10, Rotation = 90,
			})

		elseif kind == "slider" then
			local box = new("Frame", {
				Size = UDim2.fromOffset(46, 22), Position = UDim2.new(1, -60, 0.5, -11),
				BackgroundColor3 = WHITE, BackgroundTransparency = 0.93, BorderSizePixel = 0,
			}, row)
			corner(box, 6)
			label(box, d[4], {
				Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11,
			})
			local track = new("Frame", {
				Size = UDim2.fromOffset(84, 3), Position = UDim2.new(1, -154, 0.5, -1),
				BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0,
			}, row)
			corner(track, 2)
			local fill = new("Frame", {
				Size = UDim2.new(d[3], 0, 1, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0,
			}, track)
			corner(fill, 2)
			local knob = new("Frame", {
				Size = UDim2.fromOffset(10, 10), Position = UDim2.new(d[3], -5, 0.5, -5),
				BackgroundColor3 = WHITE, BorderSizePixel = 0,
			}, track)
			corner(knob, 5)

		elseif kind == "arrow" then
			label(row, ">", {
				Size = UDim2.fromOffset(16, ROW), Position = UDim2.new(1, -30, 0, 0),
				TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = MUTED,
				Font = Enum.Font.GothamBold, TextSize = 12,
			})

		elseif kind == "swatches" then
			local cols = {
				Color3.fromRGB(78, 124, 245), Color3.fromRGB(170, 92, 255),
				Color3.fromRGB(255, 92, 124), Color3.fromRGB(60, 210, 160),
			}
			for n = 1, #cols do
				local s = new("Frame", {
					Size = UDim2.fromOffset(16, 16),
					Position = UDim2.new(1, -(14 + (#cols - n) * 22 + 16), 0.5, -8),
					BackgroundColor3 = cols[n], BorderSizePixel = 0,
				}, row)
				corner(s, 8)
				if n == 1 then stroke(s, 0.2, 1.5) end
			end
		end
	end

	local function section(parent, y, title, rows)
		local h = #rows * ROW
		label(parent, string.upper(title), {
			Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(4, y),
			Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = MUTED,
		})
		local body = new("Frame", {
			Size = UDim2.new(1, 0, 0, h), Position = UDim2.fromOffset(0, y + 22),
			BackgroundColor3 = CARD, BackgroundTransparency = 0.1, BorderSizePixel = 0,
		}, parent)
		corner(body, 11)
		stroke(body, 0.92, 1)
		for i, d in ipairs(rows) do makeRow(body, i, #rows, d) end
		return y + 22 + h + 14
	end

	local function buildPage(name, def)
		local page = new("Frame", {
			Size = UDim2.new(1, 0, 1, -51), Position = UDim2.fromOffset(0, 51),
			BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
		}, content)
		pages[name] = page

		if def.placeholder then
			label(page, def.placeholder, {
				Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center,
				Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = MUTED,
			})
			return
		end

		local left = new("Frame", {
			Size = UDim2.new(0.5, -21, 1, -12), Position = UDim2.new(0, 14, 0, 12),
			BackgroundTransparency = 1,
		}, page)
		local right = new("Frame", {
			Size = UDim2.new(0.5, -21, 1, -12), Position = UDim2.new(0.5, 7, 0, 12),
			BackgroundTransparency = 1,
		}, page)

		local y = 0
		for _, s in ipairs(def.left or {}) do y = section(left, y, s[1], s[2]) end
		y = 0
		for _, s in ipairs(def.right or {}) do y = section(right, y, s[1], s[2]) end
	end

	-- Pages (placeholders only, nothing is wired up)
	buildPage("Avatar", {
		left = {
			{"Main", {
				{"Enabled", "toggle", true},
				{"Show Nametag", "toggle", true},
				{"Rig Type", "dropdown", "R15"},
				{"Body Scale", "slider", 0.5, "1.0"},
				{"Animation Pack", "dropdown", "Default"},
			}},
			{"Selection", {
				{"Outfit", "dropdown", "Current"},
				{"Keep Accessories", "toggle", true},
				{"Head Size", "slider", 0.5, "1.0"},
				{"Show Hats", "toggle", false},
			}},
		},
		right = {
			{"Appearance", {
				{"Skin Tone", "dropdown", "Original"},
				{"Face", "dropdown", "Default"},
				{"Hide Shirt", "toggle", false},
				{"Hide Pants", "toggle", false},
				{"Hide Accessories", "toggle", false},
			}},
			{"Presets", {
				{"Save Preset", "arrow"},
				{"Load Preset", "arrow"},
				{"Reset Avatar", "arrow"},
			}},
		},
	})

	buildPage("Legit", {placeholder = "Coming soon"})

	buildPage("Personalization", {
		left = {
			{"Theme", {
				{"Theme", "dropdown", "Midnight"},
				{"Accent", "swatches"},
				{"Transparency", "slider", 0.2, "20%"},
				{"Corner Radius", "slider", 0.6, "18"},
				{"Blur Background", "toggle", true},
			}},
			{"Text", {
				{"Font", "dropdown", "Gotham"},
				{"Text Size", "slider", 0.5, "13"},
			}},
		},
		right = {
			{"Presets", {
				{"Midnight", "arrow"},
				{"Aurora", "arrow"},
				{"Crimson", "arrow"},
				{"Monochrome", "arrow"},
			}},
			{"Custom", {
				{"Create Theme", "arrow"},
				{"Import Theme", "arrow"},
				{"Export Theme", "arrow"},
			}},
		},
	})

	buildPage("Inventory", {
		left = {
			{"Items", {
				{"Category", "dropdown", "All"},
				{"Sort By", "dropdown", "Recent"},
				{"Equipped Only", "toggle", false},
				{"Refresh", "arrow"},
			}},
		},
		right = {
			{"Quick Access", {
				{"Hats", "arrow"},
				{"Tools", "arrow"},
				{"Gear", "arrow"},
				{"Emotes", "arrow"},
			}},
		},
	})

	buildPage("Miscellaneous", {
		left = {
			{"Interface", {
				{"Menu Key", "dropdown", "F4"},
				{"Watermark", "toggle", true},
				{"Keybind List", "toggle", false},
				{"Menu Scale", "slider", 0.5, "100%"},
			}},
		},
		right = {
			{"Config", {
				{"Save Config", "arrow"},
				{"Load Config", "arrow"},
				{"Reset Config", "arrow"},
			}},
			{"About", {
				{"Version", "dropdown", "1.0"},
				{"Credits", "arrow"},
			}},
		},
	})

	selectTab("Avatar")

	-- Dragging
	local dragging, dragStart, startPos = false, nil, nil
	topbar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = window.Position
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			window.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y
			)
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	-- F4 toggle
	UIS.InputBegan:Connect(function(input)
		if input.KeyCode == TOGGLE_KEY then
			window.Visible = not window.Visible
		end
	end)

	print("GlassUI: loaded, press F4 to toggle")
end)

if not ok then
	warn("GlassUI error: " .. tostring(err))
	print("GlassUI error: " .. tostring(err))
end

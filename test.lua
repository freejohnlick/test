local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local TOGGLE_KEY = Enum.KeyCode.F4

-- Cleanup old copy
local parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
if parent:FindFirstChild("GlassUI") then parent.GlassUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "GlassUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = parent

-- Main glass panel
local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(380, 84)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = Color3.fromRGB(18, 20, 28)
panel.BackgroundTransparency = 0.25
panel.BorderSizePixel = 0
panel.Parent = gui

Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 22)

local panelStroke = Instance.new("UIStroke", panel)
panelStroke.Color = Color3.fromRGB(255, 255, 255)
panelStroke.Transparency = 0.82
panelStroke.Thickness = 1.2

local panelGrad = Instance.new("UIGradient", panel)
panelGrad.Rotation = 90
panelGrad.Color = ColorSequence.new(Color3.fromRGB(40, 46, 64), Color3.fromRGB(14, 16, 24))
panelGrad.Transparency = NumberSequence.new(0.1, 0.3)

local pad = Instance.new("UIPadding", panel)
pad.PaddingLeft = UDim.new(0, 16)
pad.PaddingRight = UDim.new(0, 16)
pad.PaddingTop = UDim.new(0, 16)
pad.PaddingBottom = UDim.new(0, 16)

-- Text box
local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -110, 1, 0)
box.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
box.BackgroundTransparency = 0.92
box.Text = ""
box.PlaceholderText = "Enter value..."
box.PlaceholderColor3 = Color3.fromRGB(140, 148, 170)
box.TextColor3 = Color3.fromRGB(240, 244, 255)
box.Font = Enum.Font.GothamBold
box.TextSize = 15
box.TextXAlignment = Enum.TextXAlignment.Left
box.ClearTextOnFocus = false
box.BorderSizePixel = 0
box.Parent = panel

Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)
local boxPad = Instance.new("UIPadding", box)
boxPad.PaddingLeft = UDim.new(0, 14)
boxPad.PaddingRight = UDim.new(0, 14)

local boxStroke = Instance.new("UIStroke", box)
boxStroke.Color = Color3.fromRGB(255, 255, 255)
boxStroke.Transparency = 0.88
boxStroke.Thickness = 1

-- Apply button
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 96, 1, 0)
btn.Position = UDim2.new(1, -96, 0, 0)
btn.BackgroundColor3 = Color3.fromRGB(64, 156, 255)
btn.Text = "Apply"
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.AutoButtonColor = false
btn.BorderSizePixel = 0
btn.Parent = panel

Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 14)

local btnGrad = Instance.new("UIGradient", btn)
btnGrad.Rotation = 90
btnGrad.Color = ColorSequence.new(Color3.fromRGB(90, 178, 255), Color3.fromRGB(40, 120, 235))

local btnStroke = Instance.new("UIStroke", btn)
btnStroke.Color = Color3.fromRGB(255, 255, 255)
btnStroke.Transparency = 0.7
btnStroke.Thickness = 1

-- Smooth hover / focus animations (visual only)
local info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
btn.MouseEnter:Connect(function()
	TweenService:Create(btn, info, {BackgroundColor3 = Color3.fromRGB(110, 190, 255)}):Play()
end)
btn.MouseLeave:Connect(function()
	TweenService:Create(btn, info, {BackgroundColor3 = Color3.fromRGB(64, 156, 255)}):Play()
end)
box.Focused:Connect(function()
	TweenService:Create(boxStroke, info, {Transparency = 0.4, Color = Color3.fromRGB(90, 178, 255)}):Play()
end)
box.FocusLost:Connect(function()
	TweenService:Create(boxStroke, info, {Transparency = 0.88, Color = Color3.fromRGB(255, 255, 255)}):Play()
end)

-- Apply does nothing yet
btn.MouseButton1Click:Connect(function() end)

-- F4 toggle with fade/scale animation
local open = true
local fullSize = panel.Size

local function setOpen(state)
	open = state
	if state then
		panel.Visible = true
		panel.Size = UDim2.fromOffset(fullSize.X.Offset * 0.92, fullSize.Y.Offset * 0.92)
		TweenService:Create(panel, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{Size = fullSize}):Play()
	else
		local t = TweenService:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{Size = UDim2.fromOffset(fullSize.X.Offset * 0.92, fullSize.Y.Offset * 0.92)})
		t:Play()
		t.Completed:Connect(function()
			if not open then panel.Visible = false end
		end)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == TOGGLE_KEY then
		setOpen(not open)
	end
end)

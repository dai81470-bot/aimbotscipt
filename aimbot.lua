local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lplr = Players.LocalPlayer
local lcamera = workspace.CurrentCamera

-- Trạng thái các công tắc
local options = {
	Name = true,
	HP = true,
	Distance = true,
	Activity = true,
	AimLock = false, -- Mặc định TẮT lock camera
}

local maxLockDistance = 150 -- Khoảng cách tối đa để lock (studs)

-- ===== Menu =====
local gui = Instance.new("ScreenGui")
gui.Name = "AdminMenu"
gui.ResetOnSpawn = false
gui.Parent = lplr:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 235)
frame.Position = UDim2.new(0, 20, 0.5, -117)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "Admin Panel (RightShift: ẩn/hiện)"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Font = Enum.Font.SourceSansBold
title.Parent = frame

local function addToggle(key, label, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 34)
	btn.Position = UDim2.new(0, 10, 0, 36 + (order - 1) * 38)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.SourceSansBold
	btn.TextSize = 16
	btn.BorderSizePixel = 0
	btn.Parent = frame

	local function refresh()
		local on = options[key]
		btn.Text = label .. ": " .. (on and "BẬT" or "TẮT")
		btn.BackgroundColor3 = on and Color3.fromRGB(50, 170, 50) or Color3.fromRGB(190, 50, 50)
	end

	btn.MouseButton1Click:Connect(function()
		options[key] = not options[key]
		refresh()
	end)
	refresh()
end

addToggle("Name", "Tên", 1)
addToggle("HP", "HP", 2)
addToggle("Distance", "Khoảng cách", 3)
addToggle("Activity", "Hoạt động", 4)
addToggle("AimLock", "Lock Body", 5)

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		frame.Visible = not frame.Visible
	end
end)

-- ===== Hỗ trợ lấy bộ phận cơ thể & tìm mục tiêu gần nhất =====
local function getBodyPart(char)
	return char:FindFirstChild("HumanoidRootPart")
		or char:FindFirstChild("UpperTorso")
		or char:FindFirstChild("Torso")
end

local function getClosestBodyTarget()
	local myChar = lplr.Character
	local myRoot = myChar and getBodyPart(myChar)
	if not myRoot then return nil end

	local bestDist = math.huge
	local bestPart = nil

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= lplr and plr.Character then
			local char = plr.Character
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			local bodyPart = getBodyPart(char)

			if humanoid and humanoid.Health > 0 and bodyPart then
				local dist = (bodyPart.Position - myRoot.Position).Magnitude
				if dist <= maxLockDistance and dist < bestDist then
					bestDist = dist
					bestPart = bodyPart
				end
			end
		end
	end

	return bestPart
end

-- Vòng lặp Lock Camera mượt mỗi khung hình
RunService.RenderStepped:Connect(function()
	if not options.AimLock then return end
	local targetBody = getClosestBodyTarget()
	if targetBody then
		lcamera.CFrame = CFrame.new(lcamera.CFrame.Position, targetBody.Position)
	end
end)

-- ===== Nhãn trên đầu người chơi (ESP) =====
local labels = {} -- [userId] = TextLabel

local function makeLabel(plr)
	local head = plr.Character and plr.Character:FindFirstChild("Head")
	if not head then return nil end

	local bb = Instance.new("BillboardGui")
	bb.Name = "AdminInfo"
	bb.Adornee = head
	bb.AlwaysOnTop = true
	bb.Size = UDim2.new(0, 180, 0, 60)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.Parent = head

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 1, 0)
	l.BackgroundTransparency = 1
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.3
	l.TextScaled = true
	l.Font = Enum.Font.SourceSansBold
	l.Parent = bb
	return l
end

local function getActivity(humanoid)
	if humanoid.Health <= 0 then
		return "Đã chết"
	elseif humanoid.Sit then
		return "Đang ngồi"
	elseif humanoid.MoveDirection.Magnitude > 0 then
		return "Đang di chuyển"
	else
		return "Đứng yên"
	end
end

local function buildText(name, hp, maxHp, dist, activity)
	local lines = {}
	if options.Name then table.insert(lines, name) end

	local stat = {}
	if options.HP then
		table.insert(stat, string.format("HP: %d/%d", hp, maxHp))
	end
	if options.Distance then
		table.insert(stat, string.format("%d studs", dist))
	end
	if #stat > 0 then table.insert(lines, table.concat(stat, " | ")) end

	if options.Activity then table.insert(lines, activity) end
	return table.concat(lines, "\n")
end

-- ===== Vòng cập nhật ESP (tự đọc từ client, không cần Remote) =====
task.spawn(function()
	while true do
		local myRoot = lplr.Character and getBodyPart(lplr.Character)
		local seen = {}

		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= lplr and plr.Character then
				local char = plr.Character
				local humanoid = char:FindFirstChildOfClass("Humanoid")
				local head = char:FindFirstChild("Head")
				local bodyPart = getBodyPart(char)

				if humanoid and head and bodyPart and myRoot then
					seen[plr.UserId] = true
					local l = labels[plr.UserId]
					if not l or not l.Parent or l.Parent.Adornee ~= head then
						l = makeLabel(plr)
						labels[plr.UserId] = l
					end
					if l then
						local dist = (bodyPart.Position - myRoot.Position).Magnitude
						local text = buildText(
							plr.Name,
							math.floor(humanoid.Health),
							math.floor(humanoid.MaxHealth),
							dist,
							getActivity(humanoid)
						)
						l.Text = text
						l.Parent.Enabled = text ~= ""
					end
				end
			end
		end

		for uid, l in pairs(labels) do
			if not seen[uid] then
				if l and l.Parent then l.Parent:Destroy() end
				labels[uid] = nil
			end
		end

		task.wait(0.25)
	end
end)

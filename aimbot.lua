local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	camera = workspace.CurrentCamera
end)

-- CẤU HÌNH
local TAM_NHAM = 350 -- studs
local XOAY_MAT_KHI_NHAM_SKILL = true

-- Trọng số ưu tiên: điểm càng thấp càng ưu tiên (vừa gần, vừa thấp máu)
local TRONG_SO_KHOANG_CACH = 1.0 -- mức độ ưu tiên theo khoảng cách
local TRONG_SO_MAU = 1.5         -- mức độ ưu tiên theo máu thấp

local tuyChon = {
	Ten = true,
	Mau = true,
	KhoangCach = true,
	KhoaCamera = false,
	NhamKyNang = false,
}

-- BẢNG MÀU
local TIM = Color3.fromRGB(155, 90, 255)
local XANH_NGOC = Color3.fromRGB(0, 220, 255)
local NEN_TOI = Color3.fromRGB(18, 18, 29)
local NEN_NUT = Color3.fromRGB(27, 27, 43)
local TRANG = Color3.fromRGB(245, 245, 255)

-- GIAO DIỆN
local gui = Instance.new("ScreenGui")
gui.Name = "BangDieuKhienGenZ"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- ICON NHỎ BẬT / TẮT MENU
local nutIcon = Instance.new("TextButton")
nutIcon.Name = "NutBatTatMenu"
nutIcon.Size = UDim2.new(0, 44, 0, 44)
nutIcon.Position = UDim2.new(0, 25, 0.5, -196)
nutIcon.BackgroundColor3 = NEN_TOI
nutIcon.TextColor3 = XANH_NGOC
nutIcon.TextSize = 20
nutIcon.Font = Enum.Font.GothamBlack
nutIcon.Text = "✦"
nutIcon.AutoButtonColor = false
nutIcon.Active = true
nutIcon.Draggable = true
nutIcon.Parent = gui

local gocIcon = Instance.new("UICorner")
gocIcon.CornerRadius = UDim.new(1, 0)
gocIcon.Parent = nutIcon

local vienIcon = Instance.new("UIStroke")
vienIcon.Color = XANH_NGOC
vienIcon.Thickness = 2
vienIcon.Transparency = 0.2
vienIcon.Parent = nutIcon

-- KHUNG MENU CHÍNH
local khung = Instance.new("Frame")
khung.Size = UDim2.new(0, 270, 0, 292)
khung.Position = UDim2.new(0, 25, 0.5, -146)
khung.BackgroundColor3 = NEN_TOI
khung.BorderSizePixel = 0
khung.Active = true
khung.Draggable = true
khung.Parent = gui

local boGoc = Instance.new("UICorner")
boGoc.CornerRadius = UDim.new(0, 14)
boGoc.Parent = khung

local vienKhung = Instance.new("UIStroke")
vienKhung.Color = TIM
vienKhung.Thickness = 2
vienKhung.Transparency = 0.15
vienKhung.Parent = khung

local chuyenMau = Instance.new("UIGradient")
chuyenMau.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 25, 60)),
	ColorSequenceKeypoint.new(1, NEN_TOI),
})
chuyenMau.Rotation = 45
chuyenMau.Parent = khung

-- NÚT X NHỎ GÓC PHẢI TRÊN MENU ĐỂ TẮT NHANH
local nutDongNhanh = Instance.new("TextButton")
nutDongNhanh.Name = "NutDongNhanh"
nutDongNhanh.Size = UDim2.new(0, 28, 0, 28)
nutDongNhanh.Position = UDim2.new(1, -38, 0, 10)
nutDongNhanh.BackgroundColor3 = NEN_NUT
nutDongNhanh.TextColor3 = TRANG
nutDongNhanh.TextSize = 14
nutDongNhanh.Font = Enum.Font.GothamBlack
nutDongNhanh.Text = "✕"
nutDongNhanh.AutoButtonColor = false
nutDongNhanh.Parent = khung

local gocDong = Instance.new("UICorner")
gocDong.CornerRadius = UDim.new(0, 8)
gocDong.Parent = nutDongNhanh

local vienDong = Instance.new("UIStroke")
vienDong.Color = TIM
vienDong.Transparency = 0.45
vienDong.Parent = nutDongNhanh

local function capNhatHienThiMenu(trangThai)
	khung.Visible = trangThai
	if khung.Visible then
		nutIcon.Text = "✦"
		nutIcon.TextColor3 = XANH_NGOC
		vienIcon.Color = XANH_NGOC
	else
		nutIcon.Text = "☰"
		nutIcon.TextColor3 = TRANG
		vienIcon.Color = TIM
	end
end

nutIcon.MouseButton1Click:Connect(function()
	capNhatHienThiMenu(not khung.Visible)
end)

nutDongNhanh.MouseButton1Click:Connect(function()
	capNhatHienThiMenu(false)
end)

-- TIÊU ĐỀ
local tieuDe = Instance.new("TextLabel")
tieuDe.Size = UDim2.new(1, -55, 0, 42)
tieuDe.Position = UDim2.new(0, 10, 0, 8)
tieuDe.BackgroundTransparency = 1
tieuDe.Text = "✦ BẢNG ĐIỀU KHIỂN"
tieuDe.TextColor3 = XANH_NGOC
tieuDe.TextSize = 20
tieuDe.Font = Enum.Font.GothamBlack
tieuDe.TextXAlignment = Enum.TextXAlignment.Left
tieuDe.Parent = khung

local moTaPhu = Instance.new("TextLabel")
moTaPhu.Size = UDim2.new(1, -20, 0, 20)
moTaPhu.Position = UDim2.new(0, 10, 0, 45)
moTaPhu.BackgroundTransparency = 1
moTaPhu.Text = "HỖ TRỢ NGƯỜI CHƠI  •  CTRL HOẶC ICON ĐỂ ẨN/HIỆN"
moTaPhu.TextColor3 = Color3.fromRGB(160, 160, 190)
moTaPhu.TextSize = 9
moTaPhu.Font = Enum.Font.GothamBold
moTaPhu.TextXAlignment = Enum.TextXAlignment.Left
moTaPhu.Parent = khung

local function taoNut(chu, viTriY, mauVien)
	local nut = Instance.new("TextButton")
	nut.Size = UDim2.new(1, -24, 0, 38)
	nut.Position = UDim2.new(0, 12, 0, viTriY)
	nut.BackgroundColor3 = NEN_NUT
	nut.TextColor3 = TRANG
	nut.TextSize = 14
	nut.Font = Enum.Font.GothamBold
	nut.Text = chu
	nut.AutoButtonColor = false
	nut.Parent = khung

	local gocNut = Instance.new("UICorner")
	gocNut.CornerRadius = UDim.new(0, 9)
	gocNut.Parent = nut

	local vienNut = Instance.new("UIStroke")
	vienNut.Color = mauVien or TIM
	vienNut.Transparency = 0.45
	vienNut.Parent = nut

	nut.MouseEnter:Connect(function()
		nut.BackgroundColor3 = Color3.fromRGB(48, 42, 70)
	end)

	nut.MouseLeave:Connect(function()
		nut.BackgroundColor3 = NEN_NUT
	end)

	return nut
end

local function themCongTac(khoa, nhan, viTriY, mauNhan)
	local nut = taoNut("", viTriY, mauNhan or TIM)

	local function capNhatTrangThai()
		if tuyChon[khoa] then
			nut.Text = "●  " .. nhan .. "     [BẬT]"
			nut.TextColor3 = XANH_NGOC
		else
			nut.Text = "○  " .. nhan .. "     [TẮT]"
			nut.TextColor3 = TRANG
		end
	end

	nut.MouseButton1Click:Connect(function()
		tuyChon[khoa] = not tuyChon[khoa]
		capNhatTrangThai()
	end)

	capNhatTrangThai()
	return nut
end

themCongTac("Ten", "HIỆN TÊN", 76)
themCongTac("Mau", "HIỆN MÁU", 120)
themCongTac("KhoangCach", "HIỆN KHOẢNG CÁCH", 164)
themCongTac("KhoaCamera", "KHÓA CAMERA MỤC TIÊU", 208)
themCongTac("NhamKyNang", "NHẮM KỸ NĂNG (GẦN + ÍT MÁU)", 252, XANH_NGOC)

UIS.InputBegan:Connect(function(input, daXuLy)
	if daXuLy then return end
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		capNhatHienThiMenu(not khung.Visible)
	end
end)

local function layThongTinNhanVat(nhanVat)
	if not nhanVat then return nil, nil, nil end
	local humanoid = nhanVat:FindFirstChildOfClass("Humanoid")
	local root = nhanVat:FindFirstChild("HumanoidRootPart")
		or nhanVat:FindFirstChild("UpperTorso")
		or nhanVat:FindFirstChild("Torso")
	return nhanVat, humanoid, root
end

-- Ưu tiên người vừa gần vị trí nhân vật của bạn, vừa có lượng máu thấp hơn
local function timMucTieuGanVaItMau(tamToiDa)
	local _, humanoidCuaToi, rootCuaToi = layThongTinNhanVat(player.Character)
	if not humanoidCuaToi or humanoidCuaToi.Health <= 0 or not rootCuaToi then
		return nil, nil
	end

	local boPhanTotNhat = nil
	local diemTotNhat = math.huge

	for _, nguoiChoi in ipairs(Players:GetPlayers()) do
		if nguoiChoi ~= player then
			local char, humanoid, root = layThongTinNhanVat(nguoiChoi.Character)
			if char and humanoid and humanoid.Health > 0 and root then
				local khoangCach = (root.Position - rootCuaToi.Position).Magnitude
				if khoangCach <= tamToiDa then
					local mauToiDa = math.max(humanoid.MaxHealth, 1)
					local khoangCachChuan = khoangCach / math.max(tamToiDa, 1)
					local tyLeMau = humanoid.Health / mauToiDa
					local diem = (khoangCachChuan * TRONG_SO_KHOANG_CACH) + (tyLeMau * TRONG_SO_MAU)

					if diem < diemTotNhat then
						diemTotNhat = diem
						boPhanTotNhat = root
					end
				end
			end
		end
	end

	return boPhanTotNhat, rootCuaToi
end

RunService:BindToRenderStep("NhamMucTieuGenZ", Enum.RenderPriority.Camera.Value + 1, function()
	if not camera then return end
	if not tuyChon.KhoaCamera and not tuyChon.NhamKyNang then return end

	local mucTieu, rootCuaToi = timMucTieuGanVaItMau(TAM_NHAM)
	if not mucTieu then return end

	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, mucTieu.Position)

	if tuyChon.NhamKyNang and XOAY_MAT_KHI_NHAM_SKILL and rootCuaToi and rootCuaToi:IsA("BasePart") then
		local viTriNgang = Vector3.new(mucTieu.Position.X, rootCuaToi.Position.Y, mucTieu.Position.Z)
		if (viTriNgang - rootCuaToi.Position).Magnitude > 0.05 then
			rootCuaToi.CFrame = CFrame.lookAt(rootCuaToi.Position, viTriNgang)
		end
	end
end)

-- HIỂN THỊ THÔNG TIN TRÊN ĐẦU NGƯỜI CHƠI
local danhSachNhan = {}

local function xoaNhan(userId)
	local nhanCu = danhSachNhan[userId]
	if nhanCu then
		if nhanCu.Parent then
			nhanCu.Parent:Destroy()
		end
		danhSachNhan[userId] = nil
	end
end

local function taoNhan(nhanVat)
	local dau = nhanVat:FindFirstChild("Head")
	if not dau then return nil end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "NhanHienThi_GenZ"
	billboard.Adornee = dau
	billboard.AlwaysOnTop = true
	billboard.Size = UDim2.new(0, 300, 0, 105)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.Parent = dau

	local chuHienThi = Instance.new("TextLabel")
	chuHienThi.Size = UDim2.new(1, 0, 1, 0)
	chuHienThi.BackgroundTransparency = 1
	chuHienThi.TextColor3 = TRANG
	chuHienThi.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	chuHienThi.TextStrokeTransparency = 0.1
	chuHienThi.TextScaled = false
	chuHienThi.TextSize = 26
	chuHienThi.Font = Enum.Font.GothamBlack
	chuHienThi.Parent = billboard

	return chuHienThi
end

local function dinhDangKhoangCach(studs)
	local met = studs * 0.28
	if met >= 1000 then
		return string.format("%.2f km", met / 1000)
	end
	return string.format("%.0f m", met)
end

local function ghepNoiDungNhan(ten, mau, mauToiDa, khoangCach)
	local cacDong = {}
	if tuyChon.Ten then table.insert(cacDong, ten) end
	if tuyChon.Mau then table.insert(cacDong, "Máu: " .. mau .. "/" .. mauToiDa) end
	if tuyChon.KhoangCach then table.insert(cacDong, dinhDangKhoangCach(khoangCach)) end
	return table.concat(cacDong, "\n")
end

Players.PlayerRemoving:Connect(function(nguoiChoi)
	xoaNhan(nguoiChoi.UserId)
end)

task.spawn(function()
	while true do
		local _, _, rootCuaToi = layThongTinNhanVat(player.Character)
		local nguoiHienTai = {}

		if rootCuaToi then
			for _, nguoiChoi in ipairs(Players:GetPlayers()) do
				if nguoiChoi ~= player then
					local char, humanoid, root = layThongTinNhanVat(nguoiChoi.Character)
					local dau = char and char:FindFirstChild("Head")

					if char and humanoid and dau and root and humanoid.Health > 0 then
						nguoiHienTai[nguoiChoi.UserId] = true

						local nhan = danhSachNhan[nguoiChoi.UserId]
						if not nhan or not nhan.Parent or nhan.Parent.Adornee ~= dau then
							xoaNhan(nguoiChoi.UserId)
							nhan = taoNhan(char)
							danhSachNhan[nguoiChoi.UserId] = nhan
						end

						if nhan and nhan.Parent then
							local khoangCach = (root.Position - rootCuaToi.Position).Magnitude
							nhan.Text = ghepNoiDungNhan(
								nguoiChoi.Name,
								math.floor(humanoid.Health),
								math.floor(humanoid.MaxHealth),
								khoangCach
							)
							nhan.Parent.Enabled = nhan.Text ~= ""
						end
					end
				end
			end
		end

		for userId in pairs(danhSachNhan) do
			if not nguoiHienTai[userId] then
				xoaNhan(userId)
			end
		end

		task.wait(0.2)
	end
end)

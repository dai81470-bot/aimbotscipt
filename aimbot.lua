local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	camera = workspace.CurrentCamera
end)

-- CẤU HÌNH
local PHIM_KY_NANG = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }
local TAM_NHAM = 350 -- studs
local XOAY_MAT_KHI_DUNG_SKILL = true
local TU_DONG_BAM_KY_NANG = false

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

local khung = Instance.new("Frame")
khung.Size = UDim2.new(0, 270, 0, 335)
khung.Position = UDim2.new(0, 25, 0.5, -167)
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

-- TIÊU ĐỀ
local tieuDe = Instance.new("TextLabel")
tieuDe.Size = UDim2.new(1, -20, 0, 42)
tieuDe.Position = UDim2.new(0, 10, 0, 8)
tieuDe.BackgroundTransparency = 1
tieuDe.Text = "✦ BẢNG ĐIỀU KHIỂN"
tieuDe.TextColor3 = XANH_NGOC
tieuDe.TextSize = 22
tieuDe.Font = Enum.Font.GothamBlack
tieuDe.TextXAlignment = Enum.TextXAlignment.Left
tieuDe.Parent = khung

local moTaPhu = Instance.new("TextLabel")
moTaPhu.Size = UDim2.new(1, -20, 0, 20)
moTaPhu.Position = UDim2.new(0, 10, 0, 45)
moTaPhu.BackgroundTransparency = 1
moTaPhu.Text = "HỖ TRỢ NGƯỜI CHƠI  •  BẤM CTRL ĐỂ ẨN/HIỆN"
moTaPhu.TextColor3 = Color3.fromRGB(160, 160, 190)
moTaPhu.TextSize = 10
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
themCongTac("NhamKyNang", "NHẮM GẦN + ÍT MÁU", 252, XANH_NGOC)

local dangBamKyNang = false
local nutTungKyNang = taoNut("⚡   tung kỹ năng ngay", 294, XANH_NGOC)
nutTungKyNang.Text = "⚡  TUNG KỸ NĂNG NGAY"
nutTungKyNang.TextColor3 = XANH_NGOC

local function tungChuoiKyNang()
	if dangBamKyNang then return end
	dangBamKyNang = true

	task.spawn(function()
		for _, maPhim in ipairs(PHIM_KY_NANG) do
			VirtualInputManager:SendKeyEvent(true, maPhim, false, game)
			task.wait(0.05)
			VirtualInputManager:SendKeyEvent(false, maPhim, false, game)
			task.wait(0.12)
		end
		dangBamKyNang = false
	end)
end

nutTungKyNang.MouseButton1Click:Connect(tungChuoiKyNang)

UIS.InputBegan:Connect(function(input, daXuLy)
	if daXuLy then return end
	if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
		khung.Visible = not khung.Visible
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

local lanTuDongBamCuoi = 0
RunService:BindToRenderStep("NhamMucTieuGenZ", Enum.RenderPriority.Camera.Value + 1, function()
	if not camera then return end
	if not tuyChon.KhoaCamera and not tuyChon.NhamKyNang then return end

	local mucTieu, rootCuaToi = timMucTieuGanVaItMau(TAM_NHAM)
	if not mucTieu then return end

	camera.CFrame = CFrame.lookAt(camera.CFrame.Position, mucTieu.Position)

	if tuyChon.NhamKyNang and XOAY_MAT_KHI_DUNG_SKILL and rootCuaToi and rootCuaToi:IsA("BasePart") then
		local viTriNgang = Vector3.new(mucTieu.Position.X, rootCuaToi.Position.Y, mucTieu.Position.Z)
		if (viTriNgang - rootCuaToi.Position).Magnitude > 0.05 then
			rootCuaToi.CFrame = CFrame.lookAt(rootCuaToi.Position, viTriNgang)
		end
	end

	if tuyChon.NhamKyNang and TU_DONG_BAM_KY_NANG and (os.clock() - lanTuDongBamCuoi) > 1 then
		lanTuDongBamCuoi = os.clock()
		tungChuoiKyNang()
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

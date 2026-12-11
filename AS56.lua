-- ชื่อสคริปต์: ASRI (LocalScript)
-- วางไว้ที่: StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

-- ==========================================
-- ตั้งค่าที่ปรับได้ (ปรับตัวเลขตรงนี้ได้เลย)
-- ==========================================
local ASRI_Config = {
	ScriptName = "ASRI",

	-- 1. ระบบบิน (Fly)
	FlyEnabled = true,
	FlySpeed = 60,        -- ปรับความเร็วในการบิน
	FlyToggleKey = Enum.KeyCode.F, -- กด F เพื่อเปิด/ปิดบิน

	-- 2. ระบบวิ่งเร็ว (WalkSpeed)
	SpeedEnabled = true,
	WalkSpeed = 45,       -- ปรับความเร็วในการวิ่ง (ค่าปกติของ Roblox คือ 16)
	SpeedToggleKey = Enum.KeyCode.G, -- กด G เพื่อเปิด/ปิดวิ่งเร็ว

	-- 3. ระบบเก็บไข่ (Auto Collect Eggs)
	AutoCollectEggs = true,
	CollectInterval = 0.25, -- ปรับความถี่ในการเก็บ (วินาที ยิ่งน้อยยิ่งเก็บถี่)
	CollectRadius = 150,    -- ปรับระยะห่างสูงสุดที่ดึง/เก็บไข่ (studs)
	EggsFolderPath = { "Eggs" }, -- ชื่อโฟลเดอร์เก็บไข่ใน Workspace (ปรับได้ เช่น {"SpawnedEggs"} หรือ {"World", "Eggs"})
	EggCollectEventName = "CollectEgg", -- ชื่อ RemoteEvent/RemoteFunction ถ้าเกมใช้ Event ในการเก็บ
}

-- ==========================================
-- ตัวแปรภายในระบบ
-- ==========================================
local flying = false
local speedActive = false
local collectingEggs = ASRI_Config.AutoCollectEggs
local bodyVelocity = nil
local bodyGyro = nil

local function getCharacterParts()
	local character = player.Character or player.CharacterAdded:Wait()
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, rootPart
end

-- ==========================================
-- ฟังก์ชันวิ่งเร็ว (ปรับได้)
-- ==========================================
local function applySpeed()
	local _, humanoid = getCharacterParts()
	if not humanoid then return end
	if speedActive then
		humanoid.WalkSpeed = ASRI_Config.WalkSpeed
	else
		humanoid.WalkSpeed = 16
	end
end

-- ==========================================
-- ฟังก์ชันบิน (ปรับได้)
-- ==========================================
local function stopFlying()
	flying = false
	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end
	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
	local _, humanoid = getCharacterParts()
	if humanoid then
		humanoid.PlatformStand = false
	end
end

local function startFlying()
	local _, humanoid, rootPart = getCharacterParts()
	if not humanoid or not rootPart then return end

	stopFlying()
	flying = true
	humanoid.PlatformStand = true

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.Name = "ASRI_FlyVelocity"
	bodyVelocity.Max
  

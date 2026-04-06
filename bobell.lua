--[[
    █▄▄ █▀█ █▄▄ █▀▀ █░░ █░░   █░█ █░█ █▄▄
    █▄█ █▄█ █▄█ ██▄ █▄▄ █▄▄   █▀█ █▄█ █▄█
    NAME: BOBELL HUB - SUPREME
    DEVELOPER: tongnhatminh00
    EXECUTOR: VELOCITY (MOBILE)
--]]

-- // 1. KHỞI TẠO VÀ CHỐNG CRASH
if not game:IsLoaded() then game.Loaded:Wait() end
if _G.BobellLoaded then return end
_G.BobellLoaded = true

-- // 2. CẤU HÌNH TOÀN CỤC (GLOBAL CONFIG)
getgenv().Bobell = {
    Farm = false,
    BringMob = true,
    FastAttack = true,
    Weapon = "Melee",
    Distance = 25,
    -- Sea & Raid
    AutoSea = false,
    AutoRaid = false,
    AutoAwaken = false,
    Chip = "Flame"
}

-- // 3. CÁC BIẾN HỆ THỐNG
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local VU = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")

-- // 4. THƯ VIỆN GIAO DIỆN (UI LIBRARY)
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("BOBELL HUB - BLOX FRUITS", "Midnight")

-- // 5. HÀM HỖ TRỢ (UTILITIES)
local function GetWeapon()
    local Tool = LP.Backpack:FindFirstChild(getgenv().Bobell.Weapon) or LP.Character:FindFirstChild(getgenv().Bobell.Weapon)
    if Tool then LP.Character.Humanoid:EquipTool(Tool) end
end

local function FastAttackLogic()
    spawn(function()
        while task.wait() do
            if getgenv().Bobell.FastAttack and (getgenv().Bobell.Farm or getgenv().Bobell.AutoRaid) then
                pcall(function()
                    CommF:InvokeServer("Attack", {})
                    VU:CaptureController()
                    VU:ClickButton1(Vector2.new(0,0))
                end)
            end
        end
    end)
end

-- // 6. XÂY DỰNG GIAO DIỆN MENU
local MainTab = Window:NewTab("Auto Farm")
local FarmSec = MainTab:NewSection("Leveling Controller")

FarmSec:NewToggle("Auto Farm Level", "Bắt đầu cày cấp", function(v)
    getgenv().Bobell.Farm = v
    if v then FastAttackLogic() end
end)

FarmSec:NewToggle("Gom Quái (Bring Mob)", "Gom quái cực chuẩn", function(v)
    getgenv().Bobell.BringMob = v
end)

FarmSec:NewDropdown("Vũ Khí Farm", "Chọn vũ khí của bạn", {"Melee", "Sword", "Fruit"}, function(v)
    getgenv().Bobell.Weapon = v
end)

-- --- [TAB SEA EVENTS] ---
local SeaTab = Window:NewTab("Sea Events")
local SeaSec = SeaTab:NewSection("Săn Boss Biển")

SeaSec:NewToggle("Auto Sea Beast", "Tự động đánh Sea Beast", function(v)
    getgenv().Bobell.AutoSea = v
end)

-- --- [TAB RAID] ---
local RaidTab = Window:NewTab("Auto Raid")
local RaidSec = RaidTab:NewSection("Dungeon Logic")

RaidSec:NewDropdown("Chọn Chip Raid", "Chọn loại chip muốn mua", {"Flame", "Ice", "Light", "Buddha", "Magma"}, function(v)
    getgenv().Bobell.Chip = v
end)

RaidSec:NewToggle("Auto Raid Full", "Tự động mua Chip & Farm Raid", function(v)
    getgenv().Bobell.AutoRaid = v
end)

RaidSec:NewToggle("Auto Thức Tỉnh", "Tự động thức tỉnh sau khi thắng", function(v)
    getgenv().Bobell.AutoAwaken = v
end)

-- // 7. VÒNG LẶP ĐIỀU HÀNH CHÍNH (MAIN LOOP)
spawn(function()
    while task.wait(0.1) do
        -- Logic Auto Farm
        if getgenv().Bobell.Farm then
            pcall(function()
                local Target = nil
                for _, v in pairs(Workspace.Enemies:GetChildren()) do
                    if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        Target = v
                        break
                    end
                end
                
                if Target then
                    -- Gom quái
                    if getgenv().Bobell.BringMob then
                        Target.HumanoidRootPart.CFrame = LP.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
                        Target.HumanoidRootPart.CanCollide = false
                    end
                    -- Bay tới quái
                    LP.Character.HumanoidRootPart.CFrame = Target.HumanoidRootPart.CFrame * CFrame.new(0, getgenv().Bobell.Distance, 0)
                    GetWeapon()
                end
            end)
        end

        -- Logic Auto Raid
        if getgenv().Bobell.AutoRaid then
            pcall(function()
                if not LP.Backpack:FindFirstChild("Special Microchip") and not LP.Character:FindFirstChild("Special Microchip") then
                    CommF:InvokeServer("BlackbeardReward", getgenv().Bobell.Chip, "2")
                end
                if getgenv().Bobell.AutoAwaken then CommF:InvokeServer("AwakenFruit") end
            end)
        end
    end
end)

Library:Notify("BOBELL HUB", "Đã tải thành công!", 5)

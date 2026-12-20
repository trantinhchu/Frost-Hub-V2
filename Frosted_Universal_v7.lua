local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")
local GuiParent = (gethui and gethui()) or game:GetService("CoreGui") or pg

local _env = (typeof(getgenv) == "function" and getgenv()) or _G
if type(_env.FROST_HUB_CLEANUP) == "function" then
    pcall(_env.FROST_HUB_CLEANUP)
end
if GuiParent:FindFirstChild("FROST_HUB_UI") then
    GuiParent:FindFirstChild("FROST_HUB_UI"):Destroy()
end

local Connections = {}
local function TrackConn(conn)
    if conn then table.insert(Connections, conn) end
    return conn
end

local FISHMAN_ENTRY = CFrame.new(61128.38, 18.88, 1579.15)
local CHESTS_FOLDER_NAME = "Chests"

local bossList = {
    "Gorilla King", "The Gorilla King", "Bobby", "Yeti", "Flamingo", "Diamond",
    "Fishman Lord", "Warden", "Chief Warden", "Thunder God", "MobBoss", "Mob Leader",
    "Vice Admiral", "Saber Expert" , "Wysper", "Magma Admiral", "Cyborg",
    "The Saw", "Greybeard", "Swan", "Don Swan", "Darkbeard", "Order", "Jeremy", "Fajita",
    "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper"
}

local bossSpawns = {
    ["The Gorilla King"] = Vector3.new(-1128, 6, -451),
    ["Gorilla King"]     = Vector3.new(-1128, 6, -451),
    ["Bobby"]            = Vector3.new(-1131, 14, 4380),
    ["Yeti"]             = Vector3.new(1190, 105, -1626),
    ["Mob Leader"]       = Vector3.new(-2850, 7, 5350),
    ["Vice Admiral"]     = Vector3.new(-4989, 19, 3947),
    ["Saber Expert"]     = Vector3.new(-1458, 29, -464),
    ["Warden"]           = Vector3.new(4850, 5, 740),
    ["Chief Warden"]     = Vector3.new(4850, 5, 740),
    ["Swan"]             = Vector3.new(4850, 5, 740),
    ["Magma Admiral"]    = Vector3.new(-5530, 12, 8515),
    ["Fishman Lord"]     = Vector3.new(61120, 18, 1569),
    ["Wysper"]           = Vector3.new(-7925, 5545, -636),
    ["Thunder God"]      = Vector3.new(-7748, 5606, -2305),
    ["Cyborg"]           = Vector3.new(6094, 70, 3819)
}

local stages = {
    { minLv = 0,   maxLv = 9,   island = "Marine Starter (0+)",  mob = "Trainee",              t = "MarineQuest",    n = 1, npc = "Marine Leader",          pos = Vector3.new(-2699.2, 20.8, 2112.8) },
    { minLv = 10,  maxLv = 14,  island = "Jungle (10+)",         mob = "Monkey",               t = "JungleQuest",    n = 1, npc = "Bandit Quest Giver",     pos = Vector3.new(-1611.1, 16.2, 133.8) },
    { minLv = 15,  maxLv = 29,  island = "Jungle Gorilla (15+)", mob = "Gorilla",              t = "JungleQuest",    n = 2, npc = "Bandit Quest Giver",     pos = Vector3.new(-1611.1, 16.2, 133.8) },
    { minLv = 30,  maxLv = 39,  island = "Pirate Village (30+)", mob = "Pirate",               t = "BuggyQuest1",    n = 1, npc = "Pirate Adventurer",      pos = Vector3.new(-1141.1, 4.1, 3831.6) },
    { minLv = 40,  maxLv = 59,  island = "Pirate Brute (40+)",   mob = "Brute",                t = "BuggyQuest1",    n = 2, npc = "Pirate Adventurer",      pos = Vector3.new(-1141.1, 4.1, 3831.6) },
    { minLv = 60,  maxLv = 69,  island = "Desert Bandit (60+)",  mob = "Desert Bandit",        t = "DesertQuest",    n = 1, npc = "Desert Adventurer",      pos = Vector3.new(894.5, 5.1, 4392.4) },
    { minLv = 70,  maxLv = 89,  island = "Desert Officer (70+)", mob = "Desert Officer",       t = "DesertQuest",    n = 2, npc = "Desert Adventurer",      pos = Vector3.new(894.5, 5.1, 4392.4) },
    { minLv = 90,  maxLv = 99,  island = "Snow Village (90+)",   mob = "Snow Bandit",          t = "SnowQuest",      n = 1, npc = "Villager",               pos = Vector3.new(1316.2, 88.8, -1396.5) },
    { minLv = 100, maxLv = 119, island = "Snowman (100+)",       mob = "Snowman",              t = "SnowQuest",      n = 2, npc = "Villager",               pos = Vector3.new(1190.1, 104.5, -1626.6) },
    { minLv = 120, maxLv = 149, island = "Marine Fortress (120+)",mob = "Chief Petty Officer", t = "MarineQuest2",   n = 1, npc = "Marine",                 pos = Vector3.new(-4989.3, 19.3, 3947.6) },
    { minLv = 150, maxLv = 174, island = "Skypiea Lower (150+)", mob = "Sky Bandit",           t = "SkyQuest",       n = 1, npc = "Sky Adventurer",         pos = Vector3.new(-4945.0, 276.8, -2784.9) },
    { minLv = 175, maxLv = 249, island = "Skypiea Dark (175+)",  mob = "Dark Master",          t = "SkyQuest",       n = 2, npc = "Sky Adventurer",         pos = Vector3.new(-4945.0, 276.8, -2784.9) },
    { minLv = 250, maxLv = 274, island = "Colosseum (250+)",     mob = "Toga Warrior",         t = "ColosseumQuest", n = 1, npc = "Colosseum Quest Giver",  pos = Vector3.new(-1673.0, 6.0, -2683.6) },
    { minLv = 275, maxLv = 299, island = "Colosseum Glad (275+)",mob = "Gladiator",            t = "ColosseumQuest", n = 2, npc = "Colosseum Quest Giver",  pos = Vector3.new(-1673.0, 6.0, -2683.6) },
    { minLv = 300, maxLv = 324, island = "Magma Village (300+)", mob = "Military Soldier",     t = "MagmaQuest",     n = 1, npc = "Military Quest Giver",   pos = Vector3.new(-5316.0, 12.0, 8515.0) },
    { minLv = 325, maxLv = 374, island = "Magma Spy (325+)",     mob = "Military Spy",         t = "MagmaQuest",     n = 2, npc = "Military Quest Giver",   pos = Vector3.new(-5316.0, 12.0, 8515.0) },
    { minLv = 375, maxLv = 399, island = "Fishman Island (375+)",mob = "Fishman Warrior",      t = "FishmanQuest",   n = 1, npc = "King Neptune",           pos = Vector3.new(60788.9, 17.2, 1526.1) },
    { minLv = 400, maxLv = 449, island = "Fishman Cmd (400+)",   mob = "Fishman Commando",     t = "FishmanQuest",   n = 2, npc = "King Neptune",           pos = Vector3.new(61785.9, 17.3, 1284.1) },
    { minLv = 450, maxLv = 474, island = "Upper Sky 1 (450+)",   mob = "God's Guard",          t = "SkyExp1Quest",   n = 1, npc = "Sky Exp Quest Giver",    pos = Vector3.new(-4721.8, 846.0, -1951.6) },
    { minLv = 475, maxLv = 524, island = "Shanda (475+)",        mob = "Shanda",               t = "SkyExp1Quest",   n = 2, npc = "Sky Exp Quest Giver",    pos = Vector3.new(-7859.0, 5544.2, -381.4) },
    { minLv = 525, maxLv = 549, island = "Upper Sky 2 (525+)",   mob = "Royal Squad",          t = "SkyExp2Quest",   n = 1, npc = "Sky Exp Quest Giver 2",  pos = Vector3.new(-7906.8, 5636.0, -1413.2) },
    { minLv = 550, maxLv = 624, island = "Royal Soldier (550+)", mob = "Royal Soldier",        t = "SkyExp2Quest",   n = 2, npc = "Sky Exp Quest Giver 2",  pos = Vector3.new(-7906.8, 5636.0, -1413.2) },
    { minLv = 625, maxLv = 750, island = "Fountain City (625+)", mob = "Galley Pirate",        t = "FountainQuest",  n = 1, npc = "Freezeburg Quest Giver", pos = Vector3.new(5483.1, 53.2, 4059.3) },
}

local State = {
    FarmEnabled = false,
    FarmMode = "Farm Level",
    AutoFarmBoss = false,
    SelectedBoss = "Tất cả Boss (Auto)",
    SelectedTool = "Auto",
    AutoChest = false,
    ChestMode = "TP Chest đến người",
    AutoFruit = false,
    NoCameraShake = false,
    HideAttackAnim = false,
    AutoFarmPlayer = false,
    AutoMastery = false,
    AutoMaxAllMastery = false,
    MaxMasteryTarget = 600,
    MasteryTargetType = "Trái Ác Quỷ (Fruit)",
    MasteryChipFirst = false,
    MasteryKillPercent = 35,
    MasteryKeys = { Z = true, X = true, C = true, V = true },
    MasteryAimPos = nil,
    AutoCandyRoll = false,
    AutoStat = false,
    StatAmount = 50,
    Stats = { Melee = true, Defense = false, Sword = false, Gun = false, ["Blox Fruit"] = false },
    NoCooldown = false,
    SkillAim = false,
    FastAttack = true,
    FastAttackDelay = 0.5,
    CandyMaxLevel = 99,
    FarmHeight = 6,
    FlySpeed = 300,
    TravelMode = "Instant (TP)",
    FlyToIsland = false,
    FlyToPlayer = false,
    FlyToCandyNpc = false,
    CandyNpcTarget = nil,
    SelectedIsland = stages[1],
    SelectedPlayer = nil,
    ESP_Player = false,
    ESP_Boss = false,
    Language = "VI",
    PlatformMode = "Auto",
    MenuOpen = true,
    ActiveMobHum = nil
}

local CONFIG_FILE = "FrostHub_Config.json"
local SavedConfigMemory = nil
local UIRegistry = {
    Tabs = {},
    Toggles = {},
    Steppers = {},
    Dropdowns = {},
    Buttons = {},
    InfoBoxes = {}
}

local TextDict = {
    VI = {
        top_title = "FROST HUB [PC/Mobile]",
        status_ready = "Sẵn sàng",
        tab_farm = "CÀY",
        tab_mastery = "MASTERY",
        tab_stats = "CHỈ SỐ",
        tab_candy = "SỰ KIỆN",
        tab_config = "CẤU HÌNH",
        tab_island = "ĐẢO & TP",
        tab_combat = "CHIẾN ĐẤU",
        tab_shop = "SHOP",
        tab_esp = "ESP",
        tab_utils = "TIỆN ÍCH",
        tab_info = "INFO",
        lbl_auto_farm = "Bật Auto Farm",
        lbl_farm_mode = "Chế Độ Farm",
        lbl_auto_boss = "Auto Farm Boss",
        lbl_select_boss = "Chọn Boss",
        lbl_select_tool = "Chọn Vũ Khí",
        lbl_fast_attack = "Fast Attack",
        lbl_auto_chest = "Auto Farm Chest",
        lbl_chest_mode = "Chế Độ Chest",
        lbl_auto_fruit = "Tự Động Nhặt Fruit",
        lbl_auto_mastery = "Bật Auto Farm Mastery (Z/X/C/V)",
        lbl_auto_max_all = "Cày Max Mastery Tất Cả Kiếm/Võ",
        lbl_max_mastery_target = "Mục Tiêu Mastery",
        lbl_mastery_type = "Loại Vũ Khí Mastery",
        lbl_mastery_chip = "Đánh Melee trước (HP yếu mới đổi)",
        lbl_mastery_pct = "Máu Đổi Tool",
        lbl_auto_stat = "Auto Nâng Chỉ Số",
        lbl_stat_amount = "Số Điểm Nâng",
        lbl_candy_maxlv = "Level Quái Tối Đa",
        lbl_auto_candy_roll = "Auto Roll Trái Bằng Kẹo",
        lbl_candy_roll_btn = "Roll Trái Bằng Kẹo (1 lần)",
        lbl_candy_2x_btn = "Mua 2x EXP Bằng Kẹo",
        lbl_candy_refund_btn = "Đổi Stat (Reset Stats) Bằng Kẹo",
        lbl_candy_fly_btn = "TP Đến NPC Sự Kiện Kẹo",
        lbl_candy_scan_btn = "Quét Remote & NPC Kẹo",
        lbl_candy_default_log = "Trạng thái Kẹo: Sẵn sàng.",
        lbl_farm_height = "Độ Cao Farm",
        lbl_fly_speed = "Tốc Độ Di Chuyển",
        lbl_fast_delay = "Delay Fast Attack",
        lbl_language = "Ngôn Ngữ",
        lbl_platform_mode = "Giao Diện (PC/Mobile)",
        lbl_cfg_save = "Lưu Config (Save)",
        lbl_cfg_use = "Dùng Config (Use)",
        lbl_cfg_ready = "Config: Chưa lưu lần nào trong phiên này.",
        lbl_travel_mode = "Cách Di Chuyển",
        lbl_select_island = "Chọn Đảo",
        lbl_fly_island = "TP Đến Đảo Đã Chọn",
        lbl_select_player = "Chọn Player",
        lbl_fly_player = "TP Đến Player Đã Chọn",
        lbl_skill_aim = "Aim Chiêu (Skill Aim)",
        lbl_no_cd = "No Cooldown Skill",
        lbl_auto_player = "Auto Farm Player (All Skill + Ken)",
        lbl_esp_player = "ESP Người Chơi",
        lbl_esp_boss = "ESP Boss",
        lbl_fix_lag = "Fix Lag (FPS Boost)",
        lbl_redeem_codes = "Tự Động Nhập Tất Cả Code",
        lbl_no_shake = "Loại Bỏ Camera Shake",
        lbl_hide_anim = "Ẩn Hiệu Ứng Hoạt Ảnh Đánh (Client)",
        lbl_select_sword = "Chọn Kiếm Mua",
        lbl_buy_sword = "Mua Kiếm Đã Chọn",
        lbl_select_gun = "Chọn Súng Mua",
        lbl_buy_gun = "Mua Súng Đã Chọn",
        lbl_random_fruit = "Random Trái Ác Quỷ (Từ Xa)"
    },
    EN = {
        top_title = "FROST HUB [PC/Mobile]",
        status_ready = "Ready",
        tab_farm = "FARM",
        tab_mastery = "MASTERY",
        tab_stats = "STATS",
        tab_candy = "EVENT",
        tab_config = "CONFIG",
        tab_island = "ISLAND & TP",
        tab_combat = "COMBAT",
        tab_shop = "SHOP",
        tab_esp = "ESP",
        tab_utils = "UTILS",
        tab_info = "INFO",
        lbl_auto_farm = "Enable Auto Farm",
        lbl_farm_mode = "Farm Mode",
        lbl_auto_boss = "Auto Farm Boss",
        lbl_select_boss = "Select Boss",
        lbl_select_tool = "Select Weapon",
        lbl_fast_attack = "Fast Attack",
        lbl_auto_chest = "Auto Farm Chest",
        lbl_chest_mode = "Chest Mode",
        lbl_auto_fruit = "Auto Collect Fruit",
        lbl_auto_mastery = "Enable Auto Farm Mastery (Z/X/C/V)",
        lbl_auto_max_all = "Max Mastery All Swords/Melee",
        lbl_max_mastery_target = "Max Mastery Target",
        lbl_mastery_type = "Mastery Weapon Type",
        lbl_mastery_chip = "Chip With Melee First",
        lbl_mastery_pct = "Switch HP Threshold",
        lbl_auto_stat = "Auto Upgrade Stats",
        lbl_stat_amount = "Stat Points",
        lbl_candy_maxlv = "Max Mob Level",
        lbl_auto_candy_roll = "Auto Candy Fruit Roll",
        lbl_candy_roll_btn = "Roll Candy Fruit (1x)",
        lbl_candy_2x_btn = "Buy 2x EXP (Candy)",
        lbl_candy_refund_btn = "Stat Refund (Candy)",
        lbl_candy_fly_btn = "TP To Candy Event NPC",
        lbl_candy_scan_btn = "Scan Candy Remotes & NPC",
        lbl_candy_default_log = "Candy Status: Ready.",
        lbl_farm_height = "Farm Height",
        lbl_fly_speed = "Move Speed",
        lbl_fast_delay = "Fast Attack Delay",
        lbl_language = "Language",
        lbl_platform_mode = "UI Layout (PC/Mobile)",
        lbl_cfg_save = "Save Config",
        lbl_cfg_use = "Use Config",
        lbl_cfg_ready = "Config: No saved config loaded yet.",
        lbl_travel_mode = "Travel Mode",
        lbl_select_island = "Select Island",
        lbl_fly_island = "TP To Selected Island",
        lbl_select_player = "Select Player",
        lbl_fly_player = "TP To Selected Player",
        lbl_skill_aim = "Skill Aim",
        lbl_no_cd = "No Cooldown Skill",
        lbl_auto_player = "Auto Target Player (All Skill + Ken)",
        lbl_esp_player = "Player ESP",
        lbl_esp_boss = "Boss ESP",
        lbl_fix_lag = "Fix Lag (FPS Boost)",
        lbl_redeem_codes = "Auto Redeem All Codes",
        lbl_no_shake = "Remove Camera Shake",
        lbl_hide_anim = "Hide Attack Animations (Client)",
        lbl_select_sword = "Select Sword",
        lbl_buy_sword = "Buy Selected Sword",
        lbl_select_gun = "Select Gun",
        lbl_buy_gun = "Buy Selected Gun",
        lbl_random_fruit = "Random Fruit (Remote)"
    }
}

local function tr(key, fallback)
    local dict = TextDict[State.Language] or TextDict.VI
    return dict[key] or fallback or key
end

local Theme = {
    GlassBg = Color3.fromRGB(10, 14, 24),
    GlassCard = Color3.fromRGB(20, 28, 46),
    Cyan = Color3.fromRGB(110, 230, 255),
    Blue = Color3.fromRGB(85, 145, 255),
    IceWhite = Color3.fromRGB(220, 245, 255),
    Text = Color3.fromRGB(248, 251, 255),
    Muted = Color3.fromRGB(185, 200, 225)
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FROST_HUB_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local function detectIsMobile()
    if State.PlatformMode == "Mobile" then return true end
    if State.PlatformMode == "PC" then return false end
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function getTargetMenuMetrics()
    local mobile = detectIsMobile()
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    if mobile then
        local w = math.floor(math.clamp(vp.X * 0.88, 320, 460))
        local h = math.floor(math.clamp(vp.Y * 0.72, 230, 305))
        return true, UDim2.new(0, w, 0, h), UDim2.new(0.5, -math.floor(w / 2), 0.10, 0), 44, 98
    else
        return false, UDim2.new(0, 540, 0, 345), UDim2.new(1, -560, 0.5, -172), 40, 114
    end
end

local function SetFont(obj, isBold)
    obj.Font = isBold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    pcall(function()
        obj.FontFace = Font.fromName("Montserrat", isBold and Enum.FontWeight.Bold or Enum.FontWeight.SemiBold)
    end)
    obj.TextStrokeColor3 = Color3.fromRGB(5, 8, 16)
    obj.TextStrokeTransparency = 0.72
end

local function ApplyGradientGlow(obj)
    local g = Instance.new("UIGradient", obj)
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(55, 165, 255)),
        ColorSequenceKeypoint.new(0.35, Color3.fromRGB(115, 225, 255)),
        ColorSequenceKeypoint.new(0.70, Color3.fromRGB(205, 242, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 255, 255))
    })
    return g
end

local LoadFrame = Instance.new("Frame")
LoadFrame.Size = UDim2.new(0, 310, 0, 140)
LoadFrame.Position = UDim2.new(0.5, -155, 0.5, -70)
LoadFrame.BackgroundColor3 = Theme.GlassBg
LoadFrame.BackgroundTransparency = 0.32
LoadFrame.ClipsDescendants = true
LoadFrame.Parent = ScreenGui
Instance.new("UICorner", LoadFrame).CornerRadius = UDim.new(0, 16)
local lStroke = Instance.new("UIStroke", LoadFrame)
lStroke.Color = Color3.new(1, 1, 1)
lStroke.Thickness = 2.2
lStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
lStroke.LineJoinMode = Enum.LineJoinMode.Round
local lGrad = ApplyGradientGlow(lStroke)

local LoadTitle = Instance.new("TextLabel", LoadFrame)
LoadTitle.Size = UDim2.new(1, 0, 0, 38)
LoadTitle.Position = UDim2.new(0, 0, 0, 20)
LoadTitle.BackgroundTransparency = 1
LoadTitle.Text = "FROST HUB"
LoadTitle.TextSize = 21
LoadTitle.TextColor3 = Theme.Cyan
SetFont(LoadTitle, true)

local LoadSub = Instance.new("TextLabel", LoadFrame)
LoadSub.Size = UDim2.new(1, 0, 0, 20)
LoadSub.Position = UDim2.new(0, 0, 0, 58)
LoadSub.BackgroundTransparency = 1
LoadSub.Text = "Đang khởi tạo... 0%"
LoadSub.TextSize = 11.5
LoadSub.TextColor3 = Theme.Text
SetFont(LoadSub, false)

local BarBg = Instance.new("Frame", LoadFrame)
BarBg.Size = UDim2.new(0.8, 0, 0, 7)
BarBg.Position = UDim2.new(0.1, 0, 0, 96)
BarBg.BackgroundColor3 = Color3.fromRGB(25, 35, 58)
BarBg.BackgroundTransparency = 0.3
Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

local BarFill = Instance.new("Frame", BarBg)
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = Theme.Cyan
Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)
ApplyGradientGlow(BarFill)

for i = 1, 100, 10 do
    lGrad.Rotation = (lGrad.Rotation + 18) % 360
    BarFill.Size = UDim2.new(i / 100, 0, 1, 0)
    LoadSub.Text = string.format("Đang khởi tạo... %d%%", i)
    task.wait(0.015)
end
LoadSub.Text = "Sẵn sàng!"
task.wait(0.12)
local fadeOut = TweenService:Create(LoadFrame, TweenInfo.new(0.18), {Size = UDim2.new(0, 0, 0, 0)})
fadeOut:Play()
fadeOut.Completed:Wait()
LoadFrame:Destroy()

local function ClampGuiToViewport(guiObject, targetPos)
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local size = guiObject.AbsoluteSize
    local w = (size.X > 0) and size.X or guiObject.Size.X.Offset
    local h = (size.Y > 0) and size.Y or guiObject.Size.Y.Offset
    local absX = targetPos.X.Scale * vp.X + targetPos.X.Offset
    local absY = targetPos.Y.Scale * vp.Y + targetPos.Y.Offset
    local pad = 6
    local maxX = math.max(pad, vp.X - w - pad)
    local maxY = math.max(pad, vp.Y - h - pad)
    return UDim2.new(0, math.floor(math.clamp(absX, pad, maxX)), 0, math.floor(math.clamp(absY, pad, maxY)))
end

local function MakeDraggable(guiObject, dragHandle, onMovedCallback)
    dragHandle = dragHandle or guiObject
    local dragging = false
    local activeInput = nil
    local dragStart = nil
    local startAbs = nil
    local moved = false
    local dragTween = nil
    local endConn = nil

    local function stopDrag()
        if not dragging then return end
        dragging = false
        activeInput = nil
        if endConn then
            endConn:Disconnect()
            endConn = nil
        end
        if onMovedCallback then onMovedCallback(moved) end
    end

    TrackConn(dragHandle.InputBegan:Connect(function(input)
        if dragging then return end
        local isMouse = (input.UserInputType == Enum.UserInputType.MouseButton1)
        local isTouch = (input.UserInputType == Enum.UserInputType.Touch)
        if isMouse or isTouch then
            dragging = true
            activeInput = input
            moved = false
            dragStart = input.Position
            startAbs = guiObject.AbsolutePosition
            if endConn then endConn:Disconnect() end
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    stopDrag()
                end
            end)
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if not dragging or not dragStart or not startAbs then return end
        local matches = (input == activeInput)
            or (activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
        if not matches then return end

        local delta = input.Position - dragStart
        if delta.Magnitude > 5 then moved = true end
        local rawTarget = UDim2.new(0, startAbs.X + delta.X, 0, startAbs.Y + delta.Y)
        local clamped = ClampGuiToViewport(guiObject, rawTarget)
        if dragTween then dragTween:Cancel() end
        dragTween = TweenService:Create(guiObject, TweenInfo.new(0.05, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Position = clamped })
        dragTween:Play()
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and input == activeInput then
            stopDrag()
        end
    end))
end

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 40, 0, 40)
ToggleBtn.Position = UDim2.new(0.03, 0, 0.22, 0)
ToggleBtn.BackgroundColor3 = Theme.GlassBg
ToggleBtn.BackgroundTransparency = 0.25
ToggleBtn.Text = "❄️"
ToggleBtn.TextSize = 19
ToggleBtn.TextColor3 = Theme.Cyan
ToggleBtn.AutoButtonColor = false
ToggleBtn.ZIndex = 20
ToggleBtn.Parent = ScreenGui
SetFont(ToggleBtn, true)
Instance.new("UIAspectRatioConstraint", ToggleBtn).AspectRatio = 1
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0.5, 0)

local tStroke = Instance.new("UIStroke", ToggleBtn)
tStroke.Color = Color3.new(1, 1, 1)
tStroke.Thickness = 2.4
tStroke.Transparency = 0.08
tStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
tStroke.LineJoinMode = Enum.LineJoinMode.Round
local tGrad = ApplyGradientGlow(tStroke)

local toggleJustDragged = false
MakeDraggable(ToggleBtn, ToggleBtn, function(didMove)
    toggleJustDragged = didMove
end)

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 540, 0, 345)
MainFrame.Position = UDim2.new(1, -560, 0.5, -172)
MainFrame.BackgroundColor3 = Theme.GlassBg
MainFrame.BackgroundTransparency = 0.34
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 14)

local mStroke = Instance.new("UIStroke", MainFrame)
mStroke.Color = Color3.new(1, 1, 1)
mStroke.Thickness = 2.2
mStroke.Transparency = 0.12
mStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
mStroke.LineJoinMode = Enum.LineJoinMode.Round
local mGrad = ApplyGradientGlow(mStroke)

local SnowLayer = Instance.new("Frame")
SnowLayer.Name = "SnowParticles"
SnowLayer.Size = UDim2.new(1, 0, 1, 0)
SnowLayer.BackgroundTransparency = 1
SnowLayer.ClipsDescendants = true
SnowLayer.Active = false
SnowLayer.ZIndex = 0
SnowLayer.Parent = MainFrame

local snowParticles = {}
local snowCount = detectIsMobile() and 6 or 8
math.randomseed(os.time())
for i = 1, snowCount do
    local sz = math.random(2, 4)
    local flake = Instance.new("Frame")
    flake.Size = UDim2.new(0, sz, 0, sz)
    flake.Position = UDim2.new(math.random() * 0.96, 0, math.random() * 0.96, 0)
    flake.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(190, 225, 255) or Color3.fromRGB(255, 255, 255)
    flake.BackgroundTransparency = 0.45 + math.random() * 0.25
    flake.BorderSizePixel = 0
    flake.Active = false
    flake.ZIndex = 0
    flake.Parent = SnowLayer
    Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)
    table.insert(snowParticles, {
        obj = flake,
        x = flake.Position.X.Scale,
        y = flake.Position.Y.Scale,
        speed = 0.06 + math.random() * 0.08,
        drift = 0.01 + math.random() * 0.015,
        phase = math.random() * math.pi * 2
    })
end

task.spawn(function()
    local elapsed = 0
    while ScreenGui.Parent do
        local stepDt = task.wait(MainFrame.Visible and 0.08 or 0.45)
        if MainFrame.Visible then
            elapsed = elapsed + stepDt
            for _, p in ipairs(snowParticles) do
                p.y = p.y + p.speed * stepDt
                if p.y > 1.03 then
                    p.y = -0.04
                    p.x = math.random() * 0.96
                end
                local sx = math.clamp(p.x + math.sin(elapsed * 1.1 + p.phase) * p.drift, 0.01, 0.98)
                p.obj.Position = UDim2.new(sx, 0, p.y, 0)
            end
        end
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        local waitTime = MainFrame.Visible and 0.08 or 0.35
        task.wait(waitTime)
        local rot = (mGrad.Rotation + 2) % 360
        mGrad.Rotation = rot
        tGrad.Rotation = (rot * 1.4) % 360
    end
end)

local function SetMenuOpen(openState)
    State.MenuOpen = openState
    local _, targetSize = getTargetMenuMetrics()
    if State.MenuOpen then
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, math.max(260, targetSize.X.Offset - 40), 0, math.max(190, targetSize.Y.Offset - 30))
        TweenService:Create(MainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = targetSize }):Play()
    else
        local tw = TweenService:Create(MainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) })
        tw:Play()
        tw.Completed:Connect(function()
            if not State.MenuOpen then MainFrame.Visible = false end
        end)
    end
end

ToggleBtn.Activated:Connect(function()
    if toggleJustDragged then
        toggleJustDragged = false
        return
    end
    SetMenuOpen(not State.MenuOpen)
end)

TrackConn(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
        SetMenuOpen(not State.MenuOpen)
    end
end))

local function isPointerOverMenu()
    local ok, mPos = pcall(function() return UserInputService:GetMouseLocation() end)
    if not ok or not mPos then return false end
    local function inside(gui)
        if not gui or not gui.Visible then return false end
        local p = gui.AbsolutePosition
        local s = gui.AbsoluteSize
        return mPos.X >= p.X and mPos.X <= (p.X + s.X) and mPos.Y >= p.Y and mPos.Y <= (p.Y + s.Y)
    end
    return inside(MainFrame) or inside(ToggleBtn)
end

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 36)
TopBar.BackgroundColor3 = Theme.GlassCard
TopBar.BackgroundTransparency = 0.52
TopBar.Active = true
TopBar.ZIndex = 12
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 14)
MakeDraggable(MainFrame, TopBar)

local TopTitle = Instance.new("TextLabel")
TopTitle.Size = UDim2.new(1, -206, 1, 0)
TopTitle.Position = UDim2.new(0, 12, 0, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Text = detectIsMobile() and "FROST HUB [Mobile]" or "FROST HUB [PC • RightShift]"
TopTitle.TextSize = 12.5
TopTitle.TextColor3 = Theme.Cyan
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.TextTruncate = Enum.TextTruncate.AtEnd
TopTitle.Active = false
TopTitle.Parent = TopBar
SetFont(TopTitle, true)

local StatusPill = Instance.new("TextLabel")
StatusPill.Size = UDim2.new(0, 180, 0, 22)
StatusPill.Position = UDim2.new(1, -188, 0.5, -11)
StatusPill.BackgroundColor3 = Theme.GlassCard
StatusPill.BackgroundTransparency = 0.42
StatusPill.Text = "Sẵn sàng"
StatusPill.TextSize = 10.5
StatusPill.TextColor3 = Theme.Text
StatusPill.TextTruncate = Enum.TextTruncate.AtEnd
StatusPill.Active = false
StatusPill.Parent = TopBar
SetFont(StatusPill, false)
Instance.new("UICorner", StatusPill).CornerRadius = UDim.new(1, 0)
local spStroke = Instance.new("UIStroke", StatusPill)
spStroke.Color = Theme.Cyan
spStroke.Transparency = 0.35

local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 114, 1, -44)
Sidebar.Position = UDim2.new(0, 6, 0, 40)
Sidebar.BackgroundColor3 = Theme.GlassCard
Sidebar.BackgroundTransparency = 0.55
Sidebar.ScrollBarThickness = 2
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.Active = true
Sidebar.ZIndex = 12
Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)
Instance.new("UIListLayout", Sidebar).Padding = UDim.new(0, 3)

local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, -130, 1, -46)
PageContainer.Position = UDim2.new(0, 124, 0, 41)
PageContainer.BackgroundTransparency = 1
PageContainer.ZIndex = 12
PageContainer.Parent = MainFrame

local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Size = UDim2.new(0, 18, 0, 18)
ResizeHandle.Position = UDim2.new(1, -20, 1, -20)
ResizeHandle.BackgroundColor3 = Theme.Cyan
ResizeHandle.BackgroundTransparency = 0.55
ResizeHandle.Text = "◢"
ResizeHandle.TextSize = 11
ResizeHandle.TextColor3 = Theme.Text
ResizeHandle.AutoButtonColor = false
ResizeHandle.ZIndex = 25
ResizeHandle.Parent = MainFrame
Instance.new("UICorner", ResizeHandle).CornerRadius = UDim.new(0, 5)
SetFont(ResizeHandle, true)

local resizing, resizeInput, resizeStart, startSize, resizeEndConn = false, nil, nil, nil, nil
local function stopResize()
    resizing = false
    resizeInput = nil
    if resizeEndConn then
        resizeEndConn:Disconnect()
        resizeEndConn = nil
    end
end

TrackConn(ResizeHandle.InputBegan:Connect(function(input)
    if resizing then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        resizing = true
        resizeInput = input
        resizeStart = input.Position
        startSize = MainFrame.AbsoluteSize
        if resizeEndConn then resizeEndConn:Disconnect() end
        resizeEndConn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                stopResize()
            end
        end)
    end
end))

TrackConn(UserInputService.InputChanged:Connect(function(input)
    if not resizing or not resizeStart or not startSize then return end
    local matches = (input == resizeInput)
        or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
    if not matches then return end

    local delta = input.Position - resizeStart
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local absPos = MainFrame.AbsolutePosition
    local maxW = math.max(300, vp.X - absPos.X - 6)
    local maxH = math.max(210, vp.Y - absPos.Y - 6)
    local newW = math.floor(math.clamp(startSize.X + delta.X, 300, maxW))
    local newH = math.floor(math.clamp(startSize.Y + delta.Y, 210, maxH))
    MainFrame.Size = UDim2.new(0, newW, 0, newH)
end))

TrackConn(UserInputService.InputEnded:Connect(function(input)
    if resizing and input == resizeInput then
        stopResize()
    end
end))

local UIAnimFast = TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local UIAnimSmooth = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local function EnsureUIScale(guiObj)
    local sc = guiObj:FindFirstChildOfClass("UIScale")
    if not sc then
        sc = Instance.new("UIScale")
        sc.Scale = 1
        sc.Parent = guiObj
    end
    return sc
end

local function BindButtonAnim(btn)
    local sc = EnsureUIScale(btn)
    btn.MouseEnter:Connect(function()
        TweenService:Create(sc, UIAnimFast, { Scale = 1.03 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play()
    end)
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(sc, UIAnimFast, { Scale = 0.96 }):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play()
    end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play()
        end
    end)
end

local function PulseCardAnim(card)
    local sc = EnsureUIScale(card)
    sc.Scale = 0.97
    TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play()
end

BindButtonAnim(ToggleBtn)

local Pages, TabButtons = {}, {}
local function CreateTab(name, trKey)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 28)
    btn.BackgroundColor3 = Theme.GlassCard
    btn.BackgroundTransparency = 0.78
    btn.Text = "  " .. (trKey and tr(trKey, name) or name)
    btn.TextSize = 10.5
    btn.TextColor3 = Theme.Muted
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Sidebar
    SetFont(btn, true)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)
    if trKey then table.insert(UIRegistry.Tabs, { btn = btn, key = trKey, fallback = name }) end

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Cyan
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = PageContainer
    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    BindButtonAnim(btn)
    btn.Activated:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        for _, b in pairs(TabButtons) do
            TweenService:Create(b, UIAnimFast, { BackgroundTransparency = 0.78, TextColor3 = Theme.Muted }):Play()
        end
        page.Visible = true
        local pScale = EnsureUIScale(page)
        pScale.Scale = 0.96
        TweenService:Create(pScale, UIAnimSmooth, { Scale = 1.0 }):Play()
        TweenService:Create(btn, UIAnimFast, { BackgroundTransparency = 0.35, TextColor3 = Theme.Cyan }):Play()
    end)
    Pages[name] = page
    TabButtons[name] = btn
    return page
end

local function AddToggle(page, title, initOn, callback, trKey, stateGetter)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 36)
    card.BackgroundColor3 = Theme.GlassCard
    card.BackgroundTransparency = 0.48
    card.Parent = page
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", card)
    st.Color = initOn and Theme.Cyan or Theme.Blue
    st.Transparency = initOn and 0.2 or 0.6

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -54, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = trKey and tr(trKey, title) or title
    lbl.TextSize = 11
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card
    SetFont(lbl, false)

    local sw = Instance.new("TextButton")
    sw.Size = UDim2.new(0, 42, 0, 20)
    sw.Position = UDim2.new(1, -48, 0.5, -10)
    sw.BackgroundColor3 = initOn and Theme.Cyan or Color3.fromRGB(40, 50, 74)
    sw.Text = initOn and "ON" or "OFF"
    sw.TextSize = 9.5
    sw.TextColor3 = initOn and Theme.GlassBg or Theme.Muted
    sw.Parent = card
    SetFont(sw, true)
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local on = initOn
    local function setVisual(newState)
        on = newState
        sw.Text = on and "ON" or "OFF"
        TweenService:Create(sw, TweenInfo.new(0.14), {
            BackgroundColor3 = on and Theme.Cyan or Color3.fromRGB(40, 50, 74),
            TextColor3 = on and Theme.GlassBg or Theme.Muted
        }):Play()
        st.Color = on and Theme.Cyan or Theme.Blue
        st.Transparency = on and 0.2 or 0.6
    end

    BindButtonAnim(sw)
    sw.Activated:Connect(function()
        PulseCardAnim(card)
        setVisual(not on)
        callback(on)
    end)

    table.insert(UIRegistry.Toggles, {
        lbl = lbl,
        key = trKey,
        fallback = title,
        setVisual = setVisual,
        getter = stateGetter
    })
end

local function AddButton(page, title, callback, trKey)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -6, 0, 34)
    b.BackgroundColor3 = Theme.GlassCard
    b.BackgroundTransparency = 0.42
    b.Text = trKey and tr(trKey, title) or title
    b.TextSize = 11
    b.TextColor3 = Theme.Cyan
    b.Parent = page
    SetFont(b, true)
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", b)
    st.Color = Theme.Cyan
    st.Transparency = 0.45
    BindButtonAnim(b)
    b.Activated:Connect(callback)
    if trKey then table.insert(UIRegistry.Buttons, { btn = b, key = trKey, fallback = title }) end
    return b
end

local function AddStepper(page, title, initVal, step, minV, maxV, unit, callback, trKey, stateGetter)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 36)
    card.BackgroundColor3 = Theme.GlassCard
    card.BackgroundTransparency = 0.48
    card.Parent = page
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", card)
    st.Color = Theme.Blue
    st.Transparency = 0.6

    local val = initVal
    local function getTitle()
        return trKey and tr(trKey, title) or title
    end
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -72, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = getTitle() .. ": " .. val .. " " .. unit
    lbl.TextSize = 11
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = card
    SetFont(lbl, false)

    local function setVisual(newVal)
        val = math.clamp(newVal, minV, maxV)
        lbl.Text = getTitle() .. ": " .. val .. " " .. unit
    end

    local function mk(txt, xOff, d)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 26, 0, 22)
        b.Position = UDim2.new(1, xOff, 0.5, -11)
        b.BackgroundColor3 = Color3.fromRGB(40, 50, 74)
        b.Text = txt
        b.TextSize = 13
        b.TextColor3 = Theme.Cyan
        b.Parent = card
        SetFont(b, true)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.Activated:Connect(function()
            setVisual(val + d)
            callback(val)
        end)
    end
    mk("-", -60, -step)
    mk("+", -30, step)

    table.insert(UIRegistry.Steppers, {
        lbl = lbl,
        key = trKey,
        fallback = title,
        unit = unit,
        setVisual = setVisual,
        getter = stateGetter
    })
end

local function AddCollapsibleDropdown(page, headerText, getItemsFunc, getLabel, onSelect, trKey, labelGetter)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, -6, 0, 36)
    wrap.BackgroundColor3 = Theme.GlassCard
    wrap.BackgroundTransparency = 0.48
    wrap.ClipsDescendants = true
    wrap.Parent = page
    Instance.new("UICorner", wrap).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", wrap)
    st.Color = Theme.Blue
    st.Transparency = 0.5

    local items = getItemsFunc()
    local currentLabel = (labelGetter and labelGetter()) or (items[1] and getLabel(items[1]) or "Trống")

    local function getHdr()
        return trKey and tr(trKey, headerText) or headerText
    end

    local hdrBtn = Instance.new("TextButton")
    hdrBtn.Size = UDim2.new(1, 0, 0, 36)
    hdrBtn.BackgroundTransparency = 1
    hdrBtn.Text = "  " .. getHdr() .. ": " .. currentLabel .. " [v]"
    hdrBtn.TextSize = 11
    hdrBtn.TextColor3 = Theme.Cyan
    hdrBtn.TextXAlignment = Enum.TextXAlignment.Left
    hdrBtn.Parent = wrap
    SetFont(hdrBtn, true)

    hdrBtn.TextTruncate = Enum.TextTruncate.AtEnd
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(1, -12, 0, 112)
    container.Position = UDim2.new(0, 6, 0, 38)
    container.BackgroundTransparency = 1
    container.ScrollBarThickness = 3
    container.ScrollBarImageColor3 = Theme.Cyan
    container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    container.CanvasSize = UDim2.new(0, 0, 0, 0)
    container.Parent = wrap
    Instance.new("UIListLayout", container).Padding = UDim.new(0, 4)

    local open = false
    local expandedH = 152

    local function setOpen(state)
        open = state
        hdrBtn.Text = "  " .. getHdr() .. ": " .. currentLabel .. (open and " [^]" or " [v]")
        TweenService:Create(wrap, open and UIAnimSmooth or UIAnimFast, {
            Size = UDim2.new(1, -6, 0, open and expandedH or 36)
        }):Play()
    end

    table.insert(UIRegistry.Dropdowns, {
        refresh = function()
            if labelGetter then
                local v = labelGetter()
                if v and v ~= "" then currentLabel = v end
            end
            hdrBtn.Text = "  " .. getHdr() .. ": " .. currentLabel .. (open and " [^]" or " [v]")
        end
    })

    local function rebuildList()
        for _, ch in ipairs(container:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local list = getItemsFunc()
        local listH = math.min(math.max(32, #list * 32), 112)
        expandedH = 42 + listH
        container.Size = UDim2.new(1, -12, 0, listH)
        for _, item in ipairs(list) do
            local lblText = getLabel(item)
            local isSel = (lblText == currentLabel)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1, -4, 0, 28)
            b.BackgroundColor3 = isSel and Theme.Cyan or Color3.fromRGB(35, 44, 68)
            b.BackgroundTransparency = isSel and 0.35 or 0.42
            b.Text = (isSel and "  [X] " or "  [ ] ") .. lblText
            b.TextSize = 10.5
            b.TextColor3 = isSel and Theme.GlassBg or Theme.Text
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.Active = true
            b.Parent = container
            SetFont(b, isSel)
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            b.Activated:Connect(function()
                currentLabel = lblText
                onSelect(item)
                setOpen(false)
            end)
        end
    end

    rebuildList()
    hdrBtn.Activated:Connect(function()
        if not open then rebuildList() end
        setOpen(not open)
    end)
end

local function AddInfoBox(page, initialText)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -6, 0, 56)
    lbl.BackgroundColor3 = Theme.GlassCard
    lbl.BackgroundTransparency = 0.52
    lbl.Text = initialText
    lbl.TextSize = 10
    lbl.TextColor3 = Theme.Muted
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.Parent = page
    SetFont(lbl, false)
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 8)
    local pad = Instance.new("UIPadding", lbl)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.PaddingTop = UDim.new(0, 6)
    return lbl
end

local TabFarm    = CreateTab("CÀY", "tab_farm")
local TabMastery = CreateTab("MASTERY", "tab_mastery")
local TabStats   = CreateTab("CHỈ SỐ", "tab_stats")
local TabCandy   = CreateTab("SỰ KIỆN", "tab_candy")
local TabConfig  = CreateTab("CẤU HÌNH", "tab_config")
local TabIsland  = CreateTab("ĐẢO & TP", "tab_island")
local TabCombat  = CreateTab("CHIẾN ĐẤU", "tab_combat")
local TabShop    = CreateTab("SHOP", "tab_shop")
local TabESP     = CreateTab("ESP", "tab_esp")
local TabUtils   = CreateTab("TIỆN ÍCH", "tab_utils")
local TabInfo    = CreateTab("INFO", "tab_info")

Pages["CÀY"].Visible = true
TabButtons["CÀY"].BackgroundTransparency = 0.35
TabButtons["CÀY"].TextColor3 = Theme.Cyan

local cachedSkillTables, lastCacheTime, cdBusy = {}, 0, false
local function isSkillCdField(k)
    if type(k) ~= "string" or k == "BasicAttackCooldown" then return false end
    local low = string.lower(k)
    if string.find(low, "basicattack", 1, true) or string.find(low, "m1", 1, true) then return false end
    return k == "Cooldown" or k == "cD" or string.find(low, "cooldown", 1, true)
end

local function hasSkillCdSignature(tbl)
    if type(tbl) ~= "table" then return false end
    for k, v in pairs(tbl) do
        if isSkillCdField(k) then return true end
        if type(k) == "string" and type(v) == "function" then
            local low = string.lower(k)
            if low == "getcooldown" or low == "geteffectivecooldown" or low == "setcooldown" or low == "startcooldownafteraction" or low == "getpcd" then
                return true
            end
        end
    end
    return false
end

local function rebuildSkillTableCache()
    if type(getgc) ~= "function" then return end
    local ok, gcList = pcall(getgc, true)
    if not ok or type(gcList) ~= "table" then return end
    local found, seen, count = {}, {}, 0
    for _, obj in ipairs(gcList) do
        if type(obj) == "table" and not seen[obj] then
            seen[obj] = true
            local isFrozen = (table.isfrozen and table.isfrozen(obj)) or false
            if not isFrozen and hasSkillCdSignature(obj) then
                table.insert(found, obj)
            end
            count = count + 1
            if count % 450 == 0 then task.wait() end
        end
    end
    cachedSkillTables, lastCacheTime = found, os.clock()
end

local function zeroSkillCooldowns()
    if cdBusy then return end
    cdBusy = true
    local ok = pcall(function()
        if #cachedSkillTables == 0 or (os.clock() - lastCacheTime >= 20) then
            rebuildSkillTableCache()
        end
        for i = #cachedSkillTables, 1, -1 do
            local tbl = cachedSkillTables[i]
            if type(tbl) == "table" and not (table.isfrozen and table.isfrozen(tbl)) then
                for k, v in pairs(tbl) do
                    if isSkillCdField(k) then
                        if type(v) == "number" and v > 0 then
                            pcall(rawset, tbl, k, 0)
                        elseif type(v) == "boolean" and v == true then
                            pcall(rawset, tbl, k, false)
                        end
                    end
                end
            else
                table.remove(cachedSkillTables, i)
            end
        end
    end)
    cdBusy = false
    if not ok then
        StatusPill.Text = "NoCD bỏ qua lỗi tạm"
    end
end

local function getLv()
    local data = lp:FindFirstChild("Data")
    local v = (data and data:FindFirstChild("Level")) or lp:FindFirstChild("Level")
    if v and v:IsA("ValueBase") and tonumber(v.Value) then return tonumber(v.Value) end
    local attr = tonumber(lp:GetAttribute("Level"))
    if attr then return attr end
    local mainGui = pg:FindFirstChild("Main")
    if mainGui then
        local lvLbl = mainGui:FindFirstChild("Level", true)
        if lvLbl and lvLbl:IsA("TextLabel") then
            local m = string.match(lvLbl.Text, "Lv%.?%s*(%d+)")
            if m then return tonumber(m) end
        end
    end
    for _, gui in ipairs(pg:GetDescendants()) do
        if gui:IsA("TextLabel") and gui.Visible and not gui:IsDescendantOf(ScreenGui) then
            local full = string.lower(gui:GetFullName())
            if not string.find(full, "quest", 1, true) and not string.find(full, "npc", 1, true) then
                local m = string.match(gui.Text, "^%s*[Ll][Vv]%.?%s*(%d+)%s*$")
                if m then return tonumber(m) end
            end
        end
    end
    return 1
end

local function getStage(lv)
    local cLv = math.clamp(lv, 0, 750)
    for _, s in ipairs(stages) do
        if cLv >= s.minLv and cLv <= s.maxLv then return s end
    end
    return stages[#stages]
end

local function hasQuest()
    local q = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Quest")
    if not q or not q.Visible then return false end
    local lbl = q:FindFirstChild("Container") and q.Container:FindFirstChild("QuestTitle") and q.Container.QuestTitle:FindFirstChild("Title")
    return lbl and lbl:IsA("TextLabel") and string.gsub(lbl.Text, "^%s*(.-)%s*$", "%1") ~= ""
end

local function getQuestNpcPos(stage, fromPos)
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs and stage.npc then
        local bestPos, bestDist, low = nil, math.huge, string.lower(stage.npc)
        for _, m in ipairs(npcs:GetChildren()) do
            if m:IsA("Model") and string.find(string.lower(m.Name), low, 1, true) then
                local r = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head") or m.PrimaryPart
                if r then
                    local d = (r.Position - (fromPos or stage.pos)).Magnitude
                    if d < bestDist then bestDist, bestPos = d, r.Position end
                end
            end
        end
        if bestPos then return bestPos end
    end
    return stage.pos
end

local function tpTo(hrp, goalPos, lookDown90, dt)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    local curInFish, goalInFish = hrp.Position.X > 50000, goalPos.X > 50000
    if goalInFish and not curInFish then
        hrp.CFrame = FISHMAN_ENTRY
        return false
    end

    if State.TravelMode ~= "Instant (TP)" then
        local delta = goalPos - hrp.Position
        if delta.Magnitude > 6 then
            local spd = math.clamp(State.FlySpeed, 100, 400)
            local stepDt = math.clamp(dt or 0.03, 0.005, 0.05)
            local nextPos = hrp.Position + (delta.Unit * math.min(delta.Magnitude, spd * stepDt))
            hrp.CFrame = CFrame.new(nextPos)
            return false
        end
    end

    hrp.CFrame = CFrame.new(goalPos)
    return true
end

local bossNameLookup = {}
for _, b in ipairs(bossList) do
    bossNameLookup[string.lower(b)] = true
end

local function normalizeMobName(rawName)
    local s = string.lower(tostring(rawName or ""))
    s = string.gsub(s, "%b[]", "")
    s = string.gsub(s, "%b()", "")
    s = string.gsub(s, "^%s+", "")
    s = string.gsub(s, "%s+$", "")
    s = string.gsub(s, "%s+", " ")
    return s
end

local regularStageMobLookup = {}
for _, stg in ipairs(stages) do
    regularStageMobLookup[normalizeMobName(stg.mob)] = true
end
regularStageMobLookup["galley pirate"] = true
regularStageMobLookup["gallery pirate"] = true
regularStageMobLookup["gallery private"] = true

local function isBossModel(model, specificBoss)
    if not model or not model:IsA("Model") then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local cleanName = normalizeMobName(model.Name)
    if cleanName == "" then return false end

    -- Never treat regular stage mobs (e.g. Galley Pirate) as bosses
    if regularStageMobLookup[cleanName] and not bossNameLookup[cleanName] then
        return false
    end

    if specificBoss and specificBoss ~= "Tất cả Boss (Auto)" then
        local targetClean = normalizeMobName(specificBoss)
        return cleanName == targetClean
    end

    if bossNameLookup[cleanName] then
        return true
    end
    if string.find(string.lower(model.Name), "[boss]", 1, true) then
        return true
    end
    if model:GetAttribute("IsBoss") == true then
        return true
    end
    local bossTag = model:FindFirstChild("Boss")
    if bossTag and bossTag:IsA("BoolValue") and bossTag.Value == true then
        return true
    end
    return false
end

local mobLevelCache = setmetatable({}, { __mode = "k" })
local function getMobLevel(model)
    if not model or not model:IsA("Model") then return nil end
    local cachedLv = mobLevelCache[model]
    if cachedLv ~= nil then
        return (cachedLv == -1) and nil or cachedLv
    end
    local attrLv = tonumber(model:GetAttribute("Level"))
    if attrLv then return attrLv end
    local lvObj = model:FindFirstChild("Level")
    if lvObj and lvObj:IsA("ValueBase") and tonumber(lvObj.Value) then
        return tonumber(lvObj.Value)
    end
    local nameLv = string.match(model.Name, "[Ll][Vv]%.?%s*(%d+)")
    if nameLv then return tonumber(nameLv) end
    for _, d in ipairs(model:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text ~= "" then
            local uiLv = string.match(d.Text, "[Ll][Vv]%.?%s*(%d+)")
            if uiLv then return tonumber(uiLv) end
        end
    end
    local lowName = string.lower(model.Name)
    local bestLen, bestMaxLv = 0, nil
    for _, s in ipairs(stages) do
        local sMob = string.lower(s.mob)
        if string.find(lowName, sMob, 1, true) and #sMob > bestLen then
            bestLen = #sMob
            bestMaxLv = s.maxLv
        end
    end
    mobLevelCache[model] = bestMaxLv or -1
    return bestMaxLv
end

local function getCandyStage(fromPos, maxLevel)
    local bestStage, bestDist = nil, math.huge
    for _, s in ipairs(stages) do
        if s.maxLv <= maxLevel then
            local d = (s.pos - fromPos).Magnitude
            if d < bestDist then
                bestDist = d
                bestStage = s
            end
        end
    end
    return bestStage
end

local function findMob(filterName, isBossMode, fromPos, maxLevel)
    local containers = {}
    if isBossMode then
        local bf = Workspace:FindFirstChild("Bosses")
        if bf then table.insert(containers, bf) end
        local ef = Workspace:FindFirstChild("Enemies")
        if ef then table.insert(containers, ef) end
        local mf = Workspace:FindFirstChild("Mobs")
        if mf then table.insert(containers, mf) end
        table.insert(containers, Workspace)
    else
        local ef = Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("Mobs") or Workspace
        table.insert(containers, ef)
    end

    local bestM, bestR, bestD = nil, nil, math.huge
    for _, container in ipairs(containers) do
        for _, m in ipairs(container:GetChildren()) do
            if m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m) then
                local hum = m:FindFirstChildOfClass("Humanoid")
                local root = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                if hum and root and hum.Health > 0 then
                    local match = false
                    if isBossMode then
                        match = isBossModel(m, State.SelectedBoss)
                    elseif maxLevel then
                        if not isBossModel(m, "Tất cả Boss (Auto)") then
                            local mobLv = getMobLevel(m)
                            match = (mobLv ~= nil and mobLv <= maxLevel)
                        end
                    elseif filterName then
                        if not isBossModel(m, "Tất cả Boss (Auto)") then
                            local mNorm = normalizeMobName(m.Name)
                            local fNorm = normalizeMobName(filterName)
                            match = (mNorm == fNorm) or (string.find(mNorm, fNorm, 1, true) ~= nil)
                        end
                    else
                        match = not isBossModel(m, "Tất cả Boss (Auto)")
                    end
                    if match then
                        local d = (root.Position - fromPos).Magnitude
                        if d < bestD then bestD, bestM, bestR = d, m, root end
                    end
                end
            end
        end
        if bestM and isBossMode then break end
    end
    return bestM, bestR
end

local function getBossChoices()
    local list = {"Tất cả Boss (Auto)"}
    local seen = {}
    local function addName(n)
        if not seen[n] then seen[n] = true; table.insert(list, n) end
    end
    local ef = Workspace:FindFirstChild("Enemies")
    if ef then
        for _, m in ipairs(ef:GetChildren()) do
            if isBossModel(m, "Tất cả Boss (Auto)") then addName(m.Name) end
        end
    end
    for _, b in ipairs(bossList) do addName(b) end
    return list
end

local function getNearestAimTarget()
    if State.MasteryAimPos then return { CFrame = CFrame.new(State.MasteryAimPos), Position = State.MasteryAimPos } end
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local bestR, bestD = nil, 250
    local ef = Workspace:FindFirstChild("Enemies")
    if ef then
        for _, m in ipairs(ef:GetChildren()) do
            local hum = m:FindFirstChildOfClass("Humanoid")
            local r = m:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and r then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bestD then bestD, bestR = d, r end
            end
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and r then
                local d = (r.Position - hrp.Position).Magnitude
                if d < bestD then bestD, bestR = d, r end
            end
        end
    end
    return bestR
end

pcall(function()
    if typeof(hookmetamethod) == "function" then
        local mouse = lp:GetMouse()
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if (State.SkillAim or (State.AutoMastery and State.MasteryAimPos)) and self == mouse and (key == "Hit" or key == "Target") then
                local t = getNearestAimTarget()
                if t then
                    if key == "Hit" then return t.CFrame end
                    if typeof(t) == "Instance" then return t end
                end
            end
            return oldIndex(self, key)
        end)
    end
end)

local TOOL_CATEGORIES = {
    ["Võ (Melee)"] = true,
    ["Kiếm (Sword)"] = true,
    ["Trái Ác Quỷ (Fruit)"] = true,
    ["Súng (Gun)"] = true
}

local function getInventoryTools()
    local list = {"Auto", "Kiếm (Sword)", "Trái Ác Quỷ (Fruit)", "Võ (Melee)", "Súng (Gun)"}
    local seen = {}
    for _, v in ipairs(list) do seen[v] = true end
    local function scan(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and not seen[t.Name] then
                seen[t.Name] = true
                table.insert(list, t.Name)
            end
        end
    end
    scan(lp.Character)
    scan(lp:FindFirstChildOfClass("Backpack"))
    return list
end

local function matchToolCategory(tool, category)
    if not tool or not tool:IsA("Tool") then return false end
    local tip = string.lower(tostring(tool.ToolTip or ""))
    local tAttr = string.lower(tostring(tool:GetAttribute("Type") or tool:GetAttribute("Category") or ""))
    local name = string.lower(tool.Name)
    if category == "Trái Ác Quỷ (Fruit)" then
        return string.find(tip, "fruit", 1, true) ~= nil or string.find(tAttr, "fruit", 1, true) ~= nil
            or string.find(name, "fruit", 1, true) ~= nil
    elseif category == "Kiếm (Sword)" then
        return string.find(tip, "sword", 1, true) ~= nil or string.find(tAttr, "sword", 1, true) ~= nil
            or string.find(name, "blade", 1, true) ~= nil or string.find(name, "katana", 1, true) ~= nil or string.find(name, "sword", 1, true) ~= nil
    elseif category == "Võ (Melee)" then
        return string.find(tip, "melee", 1, true) ~= nil or string.find(tAttr, "melee", 1, true) ~= nil
            or string.find(name, "combat", 1, true) ~= nil or string.find(name, "electric", 1, true) ~= nil
            or string.find(name, "black leg", 1, true) ~= nil or string.find(name, "karate", 1, true) ~= nil
    elseif category == "Súng (Gun)" then
        return string.find(tip, "gun", 1, true) ~= nil or string.find(tAttr, "gun", 1, true) ~= nil
            or string.find(name, "gun", 1, true) ~= nil or string.find(name, "rifle", 1, true) ~= nil or string.find(name, "slingshot", 1, true) ~= nil
    end
    return false
end

local function collectAllTools()
    local tools = {}
    local char = lp.Character
    local bp = lp:FindFirstChildOfClass("Backpack")
    if char then
        for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end
    end
    if bp then
        for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") then table.insert(tools, t) end end
    end
    return tools
end

local function findToolBySelection(all, selection)
    if TOOL_CATEGORIES[selection] then
        for _, t in ipairs(all) do
            if matchToolCategory(t, selection) then return t end
        end
        return nil
    end
    local lowSel = string.lower(selection)
    for _, t in ipairs(all) do
        if t.Name == selection then return t end
    end
    for _, t in ipairs(all) do
        if string.lower(t.Name) == lowSel then return t end
    end
    return nil
end

local function getToolMastery(tool)
    if not tool or not tool:IsA("Tool") then return 0 end
    local attrM = tonumber(tool:GetAttribute("Mastery") or tool:GetAttribute("Level"))
    if attrM then return attrM end
    local lvVal = tool:FindFirstChild("Mastery") or tool:FindFirstChild("Level")
    if lvVal and lvVal:IsA("ValueBase") and tonumber(lvVal.Value) then
        return tonumber(lvVal.Value)
    end
    local tipNum = string.match(tostring(tool.ToolTip or ""), "(%d+)")
    if tipNum and string.find(string.lower(tostring(tool.ToolTip or "")), "mastery", 1, true) then
        return tonumber(tipNum) or 0
    end
    if lp.Character and tool.Parent == lp.Character then
        local mainGui = pg:FindFirstChild("Main")
        local skills = mainGui and mainGui:FindFirstChild("Skills")
        if skills then
            local titleLbl = skills:FindFirstChild("Title")
            local mLbl = skills:FindFirstChild("Mastery", true) or (titleLbl and titleLbl.Parent and titleLbl.Parent:FindFirstChild("Level", true))
            if mLbl and mLbl:IsA("TextLabel") then
                local parsed = string.match(mLbl.Text, "(%d+)")
                if parsed then return tonumber(parsed) or 0 end
            end
        end
    end
    return 0
end

local function pickNextMaxMasteryTool(allTools)
    local candidates = {}
    for _, t in ipairs(allTools) do
        if matchToolCategory(t, "Kiếm (Sword)") or matchToolCategory(t, "Võ (Melee)") then
            table.insert(candidates, t)
        end
    end
    for _, t in ipairs(candidates) do
        if getToolMastery(t) < State.MaxMasteryTarget then
            return t, false
        end
    end
    return candidates[1], true
end

local function equipSpecificOrCategory(char, hum, wantMasteryTool)
    local all = collectAllTools()

    if State.AutoMaxAllMastery then
        local nextTool, allMaxed = pickNextMaxMasteryTool(all)
        if nextTool then
            if nextTool.Parent ~= char then pcall(hum.EquipTool, hum, nextTool) end
            if allMaxed then
                StatusPill.Text = "Kiếm/Võ đã Max " .. tostring(State.MaxMasteryTarget) .. "!"
            end
            return nextTool
        end
    end

    if State.AutoMastery and State.MasteryChipFirst and not wantMasteryTool then
        for _, t in ipairs(all) do
            if matchToolCategory(t, "Võ (Melee)") then
                if t.Parent ~= char then pcall(hum.EquipTool, hum, t) end
                return t
            end
        end
    end

    if wantMasteryTool and State.MasteryTargetType ~= "Dùng Vũ Khí Đang Chọn" then
        for _, t in ipairs(all) do
            if matchToolCategory(t, State.MasteryTargetType) then
                if t.Parent ~= char then pcall(hum.EquipTool, hum, t) end
                return t
            end
        end
    end

    if State.SelectedTool and State.SelectedTool ~= "Auto" then
        local chosen = findToolBySelection(all, State.SelectedTool)
        if chosen then
            if chosen.Parent ~= char then pcall(hum.EquipTool, hum, chosen) end
            return chosen
        end
    end

    local anyHeld = char:FindFirstChildOfClass("Tool")
    if anyHeld then return anyHeld end

    for _, t in ipairs(all) do
        if matchToolCategory(t, "Võ (Melee)") then
            pcall(hum.EquipTool, hum, t)
            return t
        end
    end

    local firstTool = all[1]
    if firstTool then pcall(hum.EquipTool, hum, firstTool) end
    return firstTool
end

local attackRemoteNames = {"M1Remote", "M1", "Attack", "LeftClickRemote", "Swing", "Hit"}
local function getToolAttackRemote(tool)
    if not tool then return nil end
    for _, rName in ipairs(attackRemoteNames) do
        local r = tool:FindFirstChild(rName)
        if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then return r end
    end
    for _, obj in ipairs(tool:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local low = string.lower(obj.Name)
            if string.find(low, "m1", 1, true) or string.find(low, "attack", 1, true) or string.find(low, "swing", 1, true) then
                return obj
            end
        end
    end
    return nil
end

local function collectNearbyHitTargets(originPos, maxRange)
    local hitList = {}
    local mainHead = nil
    local seen = {}
    local containers = {
        Workspace:FindFirstChild("Enemies"),
        Workspace:FindFirstChild("Mobs"),
        Workspace:FindFirstChild("Bosses")
    }
    for _, ef in ipairs(containers) do
        if ef then
            for _, m in ipairs(ef:GetChildren()) do
                if not seen[m] and m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m) then
                    local hum = m:FindFirstChildOfClass("Humanoid")
                    local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                    local h = m:FindFirstChild("Head") or r
                    if hum and r and h and hum.Health > 0 and (r.Position - originPos).Magnitude <= maxRange then
                        seen[m] = true
                        if not mainHead then mainHead = h end
                        table.insert(hitList, { m, h })
                    end
                end
            end
        end
    end
    return mainHead, hitList
end

local function fireToolCM1(tool)
    if not tool then return end
    local ev = tool:FindFirstChild("RemoteEvent")
    if ev and ev:IsA("RemoteEvent") then
        pcall(ev.FireServer, ev, "CM1", 1)
    end
end

local function performAttack(tool, targetMob, targetRoot)
    if not tool then return end

    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local aimDir = (hrp and targetRoot and (targetRoot.Position - hrp.Position).Magnitude > 0.1)
        and (targetRoot.Position - hrp.Position).Unit
        or Vector3.new(0, -1, 0)

    fireToolCM1(tool)

    local leftClick = tool:FindFirstChild("LeftClickRemote")
    if leftClick and leftClick:IsA("RemoteEvent") then
        pcall(leftClick.FireServer, leftClick, aimDir, 1)
    end

    local rem = getToolAttackRemote(tool)
    if rem and rem ~= leftClick then
        if rem:IsA("RemoteEvent") then
            pcall(rem.FireServer, rem, aimDir)
        elseif rem:IsA("RemoteFunction") then
            task.spawn(function() pcall(rem.InvokeServer, rem, aimDir) end)
        end
    end

    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    if net and hrp then
        local regAtk = net:FindFirstChild("RE/RegisterAttack")
        local regHit = net:FindFirstChild("RE/RegisterHit")
        if regAtk and regAtk:IsA("RemoteEvent") then
            pcall(regAtk.FireServer, regAtk, 0)
        end
        if regHit and regHit:IsA("RemoteEvent") then
            local mainHead, hitList = collectNearbyHitTargets(hrp.Position, 65)
            if not mainHead and targetMob and targetRoot then
                mainHead = targetMob:FindFirstChild("Head") or targetRoot
                hitList = { { targetMob, mainHead } }
            end
            if mainHead and #hitList > 0 then
                pcall(regHit.FireServer, regHit, mainHead, hitList)
            end
        end
    end

    pcall(function() tool:Activate() end)

    if not detectIsMobile() and not isPointerOverMenu() then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end)
    end
end

local function tryFireGuiSkillButton(keyLetter)
    if typeof(firesignal) ~= "function" then return end
    local tag = "[" .. string.upper(keyLetter) .. "]"
    for _, lbl in ipairs(pg:GetDescendants()) do
        if lbl:IsA("TextLabel") and string.find(lbl.Text, tag, 1, true) then
            local scope = lbl.Parent
            if scope and scope.Parent and not scope.Parent:IsA("ScreenGui") then
                scope = scope.Parent
            end
            if scope then
                if scope:IsA("GuiButton") and scope.Visible then
                    pcall(firesignal, scope.Activated)
                    pcall(firesignal, scope.MouseButton1Click)
                    return
                end
                for _, btn in ipairs(scope:GetDescendants()) do
                    if btn:IsA("GuiButton") and btn.Visible then
                        local btxt = btn:IsA("TextButton") and string.lower(btn.Text) or ""
                        if btxt == "" or string.find(btxt, "use", 1, true) or string.find(btxt, string.lower(keyLetter), 1, true) then
                            pcall(firesignal, btn.Activated)
                            pcall(firesignal, btn.MouseButton1Click)
                            return
                        end
                    end
                end
            end
        end
    end
end

task.spawn(function()
    local keysOrder = {"Z", "X", "C", "V"}
    while ScreenGui.Parent do
        task.wait(0.2)
        if ((State.FarmEnabled or State.AutoFarmBoss) and (State.AutoMastery or State.AutoMaxAllMastery)) or State.AutoFarmPlayer then
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local mobRoot = State.MasteryAimPos
            if char and hrp and mobRoot and (hrp.Position - mobRoot).Magnitude <= 35 then
                local tool = char:FindFirstChildOfClass("Tool")
                local useMasteryNow = true
                if State.MasteryChipFirst and State.ActiveMobHum then
                    local pct = (State.ActiveMobHum.Health / math.max(1, State.ActiveMobHum.MaxHealth)) * 100
                    useMasteryNow = (pct <= State.MasteryKillPercent)
                end

                if useMasteryNow and tool and lp:GetAttribute("GlobalSkillBusy") ~= true then
                    for _, k in ipairs(keysOrder) do
                        if not (((State.FarmEnabled or State.AutoFarmBoss) and (State.AutoMastery or State.AutoMaxAllMastery)) or State.AutoFarmPlayer) then break end
                        if State.MasteryKeys[k] and State.MasteryAimPos then
                            local keyEnum = Enum.KeyCode[k]
                            pcall(function() VirtualInputManager:SendKeyEvent(true, keyEnum, false, game) end)
                            tryFireGuiSkillButton(k)
                            task.wait(0.15)
                            pcall(function() VirtualInputManager:SendKeyEvent(false, keyEnum, false, game) end)
                            task.wait(0.25)
                        end
                    end
                end
            end
        end
    end
end)

local CandyLogLabel = nil
local function updateCandyLog(msg)
    if CandyLogLabel then CandyLogLabel.Text = msg end
end

local function nameHasAny(str, keywords)
    local low = string.lower(tostring(str or ""))
    for _, kw in ipairs(keywords) do
        if string.find(low, kw, 1, true) then return true end
    end
    return false
end

local strictCandyKeywords = {"candy", "candies", "keo", "candycorn", "candyshop", "candyfruit", "santa", "elf", "xmas", "christmas"}
local excludedOtherEventKeywords = {"redeem", "code", "twitter", "promo", "giftcode", "bone", "bones", "halloween", "pumpkin", "easter", "egg", "summer", "valentine", "newyear", "lunar", "tet", "confetti", "trade", "quest", "combat", "attack", "damage", "hit", "skill"}

local function isStrictCandyName(name)
    local low = string.lower(tostring(name or ""))
    if nameHasAny(low, {"redeem", "code", "twitter", "promo", "giftcode"}) then return false end
    if nameHasAny(low, {"candy", "candies", "keo"}) then return true end
    if nameHasAny(low, excludedOtherEventKeywords) then return false end
    return nameHasAny(low, strictCandyKeywords)
end

local cachedCandyRemotes, lastCandyRemScan = nil, 0
local cachedCandyNpc, lastCandyNpcScan = nil, 0

local function findCandyRemotes(forceRescan)
    local now = os.clock()
    if not forceRescan and cachedCandyRemotes and (now - lastCandyRemScan < 10) then
        return cachedCandyRemotes
    end
    local found = {}
    local seen = {}
    local function scan(root)
        if not root then return end
        for _, obj in ipairs(root:GetDescendants()) do
            if (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) and not seen[obj] then
                if obj.Name == "CommF_" or isStrictCandyName(obj.Name) then
                    seen[obj] = true
                    table.insert(found, obj)
                end
            end
        end
    end
    scan(ReplicatedStorage:FindFirstChild("Remotes"))
    scan(ReplicatedStorage)
    cachedCandyRemotes = found
    lastCandyRemScan = now
    return found
end

local function isCandyNpcModel(m)
    if not m or not m:IsA("Model") or m == lp.Character or Players:GetPlayerFromCharacter(m) then return false end
    if isStrictCandyName(m.Name) then return true end
    local pr = m:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pr and (isStrictCandyName(pr.ObjectText) or isStrictCandyName(pr.ActionText)) then
        return true
    end
    return false
end

local function findCandyNpc(forceRescan)
    local now = os.clock()
    if not forceRescan and cachedCandyNpc and cachedCandyNpc.Parent and (now - lastCandyNpcScan < 6) then
        return cachedCandyNpc
    end
    local best, bestD = nil, math.huge
    local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    local containers = {Workspace:FindFirstChild("NPCs"), Workspace:FindFirstChild("Map"), Workspace}
    for idx, container in ipairs(containers) do
        if container then
            local items = (idx == 2) and container:GetDescendants() or container:GetChildren()
            for _, m in ipairs(items) do
                if isCandyNpcModel(m) then
                    local r = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head") or m.PrimaryPart
                    if r then
                        local d = hrp and (r.Position - hrp.Position).Magnitude or 0
                        if d < bestD then bestD, best = d, m end
                    end
                end
            end
            if best then break end
        end
    end
    cachedCandyNpc = best
    lastCandyNpcScan = now
    return best
end

local function tryFireCandyGui(actionKeywords)
    if typeof(firesignal) ~= "function" then return nil end
    for _, g in ipairs(pg:GetChildren()) do
        if g:IsA("ScreenGui") then
            local guiMatches = isStrictCandyName(g.Name)
            for _, btn in ipairs(g:GetDescendants()) do
                if btn:IsA("GuiButton") then
                    local parentMatches = guiMatches or (btn.Parent and isStrictCandyName(btn.Parent.Name))
                    if parentMatches and (nameHasAny(btn.Name, actionKeywords) or (btn:IsA("TextButton") and nameHasAny(btn.Text, actionKeywords))) then
                        pcall(firesignal, btn.Activated)
                        pcall(firesignal, btn.MouseButton1Click)
                        return btn.Name
                    end
                end
            end
        end
    end
    return nil
end

local function invokeRemoteSafe(rem, ...)
    local args = {...}
    task.spawn(function()
        if rem:IsA("RemoteFunction") then
            local ok, res = pcall(rem.InvokeServer, rem, table.unpack(args))
            if ok and res ~= nil then
                local text = (type(res) == "table") and (select(2, pcall(HttpService.JSONEncode, HttpService, res)) or "table") or tostring(res)
                if text ~= "" then
                    updateCandyLog("Candy [" .. rem.Name .. "]: " .. text)
                end
            end
        elseif rem:IsA("RemoteEvent") then
            pcall(rem.FireServer, rem, table.unpack(args))
        end
    end)
end

local function fireCandyAction(actionType)
    local rems = findCandyRemotes()
    local guiMatch = nil
    local firedNames = {}

    local dedicated = {}
    local commRem = nil
    for _, r in ipairs(rems) do
        if r.Name == "CommF_" then
            commRem = r
        elseif isStrictCandyName(r.Name) then
            table.insert(dedicated, r)
        end
    end
    local targetRems = (#dedicated > 0) and dedicated or (commRem and {commRem} or {})

    if actionType == "Roll" then
        guiMatch = tryFireCandyGui({"candy", "keo", "gacha", "quay"})
        if not guiMatch then
            for _, r in ipairs(targetRems) do
                table.insert(firedNames, r.Name)
                if r.Name == "CommF_" then
                    invokeRemoteSafe(r, "Candies", "Buy", 1, 3)
                else
                    invokeRemoteSafe(r, "Roll")
                end
            end
        end
    elseif actionType == "2xEXP" then
        guiMatch = tryFireCandyGui({"2x", "exp", "double"})
        if not guiMatch then
            for _, r in ipairs(targetRems) do
                table.insert(firedNames, r.Name)
                if r.Name == "CommF_" then
                    invokeRemoteSafe(r, "Candies", "Buy", 1, 1)
                else
                    invokeRemoteSafe(r, "2xEXP")
                end
            end
        end
    elseif actionType == "StatRefund" then
        guiMatch = tryFireCandyGui({"refund", "reset stat", "stat refund"})
        if not guiMatch then
            for _, r in ipairs(targetRems) do
                table.insert(firedNames, r.Name)
                if r.Name == "CommF_" then
                    invokeRemoteSafe(r, "Candies", "Buy", 1, 2)
                else
                    invokeRemoteSafe(r, "StatRefund")
                end
            end
        end
    end

    local npc = findCandyNpc()
    if npc then
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local nRoot = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head") or npc.PrimaryPart
        if hrp and nRoot and (hrp.Position - nRoot.Position).Magnitude <= 25 then
            local pr = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pr and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
            local cd = npc:FindFirstChildWhichIsA("ClickDetector", true)
            if cd and typeof(fireclickdetector) == "function" then pcall(fireclickdetector, cd) end
        end
    end

    if guiMatch then
        StatusPill.Text = "Đã bấm UI: " .. guiMatch
        updateCandyLog("Đã kích hoạt UI Kẹo: " .. guiMatch)
    elseif #firedNames > 0 then
        StatusPill.Text = "Đã gọi: " .. firedNames[1]
        updateCandyLog("Đã gọi Remote: " .. table.concat(firedNames, ", "))
    else
        StatusPill.Text = "Chưa thấy Remote Kẹo"
        updateCandyLog("Không thấy Remote Kẹo/CommF_. Hãy bấm Quét Remote & NPC Kẹo.")
    end
end

local function getChestPart(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then
        if obj.Transparency < 1 then return obj end
        return nil
    end
    if obj:IsA("Model") then
        if obj.PrimaryPart and obj.PrimaryPart.Transparency < 1 then
            return obj.PrimaryPart
        end
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") and d.Transparency < 1 then
                return d
            end
        end
    end
    return nil
end

local function isChestCandidate(obj)
    if not obj then return false end
    if Players:GetPlayerFromCharacter(obj) then return false end
    local low = string.lower(obj.Name)
    local nameHit = string.find(low, "chest", 1, true) ~= nil
        or string.find(low, "ruong", 1, true) ~= nil
        or string.find(low, "rương", 1, true) ~= nil
        or string.find(low, "treasure", 1, true) ~= nil
    if not nameHit then return false end
    if string.find(low, "opened", 1, true) or string.find(low, "empty", 1, true) then return false end
    return getChestPart(obj) ~= nil
end

local function collectAllChests()
    local chests = {}
    local seen = {}
    local containers = {
        Workspace:FindFirstChild(CHESTS_FOLDER_NAME),
        Workspace:FindFirstChild("ChestModels"),
        Workspace:FindFirstChild("WorldOrigin"),
        Workspace:FindFirstChild("Map"),
        Workspace
    }
    for idx, root in ipairs(containers) do
        if root then
            local list = (idx <= 2) and root:GetChildren() or root:GetDescendants()
            for _, obj in ipairs(list) do
                if not seen[obj] and (obj:IsA("Model") or obj:IsA("BasePart")) and isChestCandidate(obj) then
                    local part = getChestPart(obj)
                    if part then
                        seen[obj] = true
                        table.insert(chests, { obj = obj, part = part })
                    end
                end
            end
        end
    end
    return chests
end

local cachedChests, lastChestScan = {}, 0
local function touchAndOpenChest(hrp, chestObj, chestPart)
    if typeof(firetouchinterest) == "function" then
        pcall(firetouchinterest, hrp, chestPart, 0)
        pcall(firetouchinterest, hrp, chestPart, 1)
    end
    local pr = chestObj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pr and typeof(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, pr)
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        if not State.AutoChest then
            task.wait(0.25)
        else
            local dt = task.wait(0.05)
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local now = os.clock()
                if #cachedChests == 0 or (now - lastChestScan >= 0.65) then
                    cachedChests = collectAllChests()
                    lastChestScan = now
                end

                if #cachedChests > 0 then
                    if State.ChestMode == "Bay đến Chest (Fly)" then
                        local bestEntry, bestDist = nil, math.huge
                        for i = #cachedChests, 1, -1 do
                            local e = cachedChests[i]
                            if not e.obj or not e.obj.Parent or not e.part or not e.part.Parent or e.part.Transparency >= 1 then
                                table.remove(cachedChests, i)
                            else
                                local d = (e.part.Position - hrp.Position).Magnitude
                                if d < bestDist then
                                    bestDist = d
                                    bestEntry = e
                                end
                            end
                        end
                        if bestEntry then
                            local hum = char:FindFirstChildOfClass("Humanoid")
                            if hum then hum.PlatformStand = true end
                            for _, bp in ipairs(char:GetDescendants()) do
                                if bp:IsA("BasePart") then bp.CanCollide = false end
                            end
                            StatusPill.Text = "Bay Chest: " .. bestEntry.obj.Name
                            local targetPos = bestEntry.part.Position + Vector3.new(0, 1.5, 0)
                            local delta = targetPos - hrp.Position
                            if delta.Magnitude <= 6 then
                                hrp.AssemblyLinearVelocity = Vector3.zero
                                hrp.AssemblyAngularVelocity = Vector3.zero
                                hrp.CFrame = CFrame.new(targetPos)
                                touchAndOpenChest(hrp, bestEntry.obj, bestEntry.part)
                            else
                                local spd = math.clamp(State.FlySpeed, 100, 400)
                                local nextPos = hrp.Position + (delta.Unit * math.min(delta.Magnitude, spd * math.clamp(dt, 0.01, 0.1)))
                                hrp.AssemblyLinearVelocity = Vector3.zero
                                hrp.AssemblyAngularVelocity = Vector3.zero
                                hrp.CFrame = CFrame.new(nextPos)
                            end
                        end
                    else
                        StatusPill.Text = "TP Chest: " .. tostring(#cachedChests)
                        for i = #cachedChests, 1, -1 do
                            if not State.AutoChest then break end
                            local e = cachedChests[i]
                            local chestObj, chestPart = e.obj, e.part
                            if not chestObj or not chestObj.Parent or not chestPart or not chestPart.Parent or chestPart.Transparency >= 1 then
                                table.remove(cachedChests, i)
                            else
                                pcall(function()
                                    if chestObj:IsA("Model") then
                                        chestObj:PivotTo(hrp.CFrame)
                                    end
                                    chestPart.CanCollide = false
                                    chestPart.CFrame = hrp.CFrame
                                end)
                                touchAndOpenChest(hrp, chestObj, chestPart)
                            end
                        end
                    end
                else
                    StatusPill.Text = (State.Language == "EN") and "Waiting for Chest..." or "Chờ Chest..."
                end
            end
        end
    end
end)

--// Fruit Collector Helper
local function isFruitNpcOrProp(name)
    local low = string.lower(tostring(name or ""))
    for _, bad in ipairs({"dealer", "npc", "shop", "giver", "cousin", "gacha", "tree", "stand", "table", "sign", "quest"}) do
        if string.find(low, bad, 1, true) then return true end
    end
    return false
end

local function findDroppedFruit(fromPos)
    local bestObj, bestPart, bestDist = nil, nil, math.huge
    local containers = {
        Workspace:FindFirstChild("Fruits"),
        Workspace:FindFirstChild("SpawnedFruits"),
        Workspace
    }
    for _, root in ipairs(containers) do
        if root then
            for _, obj in ipairs(root:GetChildren()) do
                if (obj:IsA("Tool") or obj:IsA("Model")) and obj ~= lp.Character and not Players:GetPlayerFromCharacter(obj) then
                    local low = string.lower(obj.Name)
                    local looksLikeFruit = string.find(low, "fruit", 1, true) ~= nil
                        or (obj:IsA("Tool") and obj:FindFirstChild("Handle") ~= nil and root.Name ~= "Workspace")
                    if looksLikeFruit and not isFruitNpcOrProp(low) then
                        local part = obj:FindFirstChild("Handle")
                            or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)))
                        if part and part:IsA("BasePart") and part.Position.Y > -30 then
                            local d = (part.Position - fromPos).Magnitude
                            if d < bestDist then
                                bestDist = d
                                bestObj = obj
                                bestPart = part
                            end
                        end
                    end
                end
            end
            if bestObj then break end
        end
    end
    return bestObj, bestPart
end

--// Observation Haki (Ken) Helper
local lastKenTry = 0
local function ensureObservationHaki()
    local now = os.clock()
    if now - lastKenTry < 5 then return end
    lastKenTry = now
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local commE = remotes and remotes:FindFirstChild("CommE")
    if commE and commE:IsA("RemoteEvent") then
        pcall(commE.FireServer, commE, "Ken", true)
    end
    if not isPointerOverMenu() then
        local kenTag = pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Ken", true)
        local kenActive = (kenTag and kenTag:IsA("GuiObject") and kenTag.Visible) or (lp:GetAttribute("KenActive") == true)
        if not kenActive then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
        end
    end
end

--// Target Player Resolver
local function getTargetPlayerRoot(fromPos)
    local chosen = State.SelectedPlayer
    if chosen and chosen ~= lp and chosen.Parent and chosen.Character then
        local hum = chosen.Character:FindFirstChildOfClass("Humanoid")
        local r = chosen.Character:FindFirstChild("HumanoidRootPart")
        if hum and r and hum.Health > 0 then
            return chosen, chosen.Character, hum, r
        end
    end
    local bestP, bestC, bestH, bestR, bestD = nil, nil, nil, nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if hum and r and hum.Health > 0 then
                local d = (r.Position - fromPos).Magnitude
                if d < bestD then
                    bestD, bestP, bestC, bestH, bestR = d, p, p.Character, hum, r
                end
            end
        end
    end
    return bestP, bestC, bestH, bestR
end

--// Camera Shake Remover
local function disableCameraShakerModule()
    local candidates = {
        ReplicatedStorage:FindFirstChild("Util") and ReplicatedStorage.Util:FindFirstChild("CameraShaker"),
        ReplicatedStorage:FindFirstChild("CameraShaker")
    }
    for _, mod in ipairs(candidates) do
        if mod and mod:IsA("ModuleScript") then
            pcall(function()
                local shaker = require(mod)
                if type(shaker) == "table" then
                    if type(shaker.Stop) == "function" then shaker:Stop() end
                    if type(shaker.StopSustained) == "function" then shaker:StopSustained(0) end
                end
            end)
        end
    end
end

TrackConn(RunService.RenderStepped:Connect(function()
    if State.NoCameraShake then
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.CameraOffset ~= Vector3.zero then
            hum.CameraOffset = Vector3.zero
        end
    end
    if State.HideAttackAnim then
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                local n = string.lower(tostring(track.Name or ""))
                if n ~= "idle" and n ~= "walk" and n ~= "run" and n ~= "jump" and n ~= "fall" and n ~= "climb" and n ~= "swim" then
                    pcall(function() track:AdjustSpeed(0); track:Stop(0) end)
                end
            end
        end
    end
end))

local lastQ, lastAtk, lastCd, lastStat, lastCandyRoll = 0, 0, 0, 0, 0
local cachedMob, cachedRoot = nil, nil
local questBusy, statBusy = false, false

TrackConn(RunService.Heartbeat:Connect(function(dt)
    local now = os.clock()
    if State.NoCooldown and (now - lastCd >= 0.5) then
        lastCd = now
        task.spawn(zeroSkillCooldowns)
    end

    -- Candy Event auto roll disabled (clean Event tab)

    if State.AutoStat and not statBusy and (now - lastStat >= 2) then
        lastStat = now
        local rem = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("RequestAddStat")
        if rem then
            statBusy = true
            task.spawn(function()
                for statName, enabled in pairs(State.Stats) do
                    if enabled then
                        if rem:IsA("RemoteEvent") then pcall(rem.FireServer, rem, statName, State.StatAmount)
                        elseif rem:IsA("RemoteFunction") then pcall(rem.InvokeServer, rem, statName, State.StatAmount) end
                    end
                end
                statBusy = false
            end)
        end
    end

    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or not hrp or hum.Health <= 0 then
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
        return
    end

    local isFarming = State.FarmEnabled or State.AutoFarmBoss or State.AutoFarmPlayer
    if State.SkillAim and not isFarming then
        local aimT = getNearestAimTarget()
        if aimT then
            hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(aimT.Position.X, hrp.Position.Y, aimT.Position.Z))
        end
    end

    local active = isFarming or State.AutoFruit or State.FlyToIsland or State.FlyToPlayer or State.FlyToCandyNpc
    if active then
        hum.PlatformStand = true
        hum.AutoRotate = true
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    else
        local oldBv = hrp:FindFirstChild("FROST_FRUIT_HOVER")
        if oldBv then oldBv:Destroy() end
        hum.PlatformStand = false
        hum.AutoRotate = true
        hrp.CanCollide = true
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
        return
    end

    if State.FlyToCandyNpc and State.CandyNpcTarget then
        local r = State.CandyNpcTarget:FindFirstChild("HumanoidRootPart") or State.CandyNpcTarget:FindFirstChild("Head") or State.CandyNpcTarget.PrimaryPart
        if r then
            if tpTo(hrp, r.Position + Vector3.new(0, 3, 0), false, dt) then
                State.FlyToCandyNpc = false
                StatusPill.Text = "Đã tới NPC Kẹo!"
                local pr = State.CandyNpcTarget:FindFirstChildWhichIsA("ProximityPrompt", true)
                if pr and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
            else
                StatusPill.Text = "Đang di chuyển tới NPC Kẹo..."
            end
        else
            State.FlyToCandyNpc = false
        end
        return
    end

    if State.FlyToPlayer and State.SelectedPlayer and State.SelectedPlayer.Character then
        local pRoot = State.SelectedPlayer.Character:FindFirstChild("HumanoidRootPart")
        if pRoot then
            if tpTo(hrp, pRoot.Position + Vector3.new(0, 4, 0), false, dt) then
                State.FlyToPlayer = false
                StatusPill.Text = "Đã tới " .. State.SelectedPlayer.Name
            else
                StatusPill.Text = "Đang di chuyển tới " .. State.SelectedPlayer.Name
            end
        end
        return
    end

    if State.AutoFruit then
        local fruitObj, fruitPart = findDroppedFruit(hrp.Position)
        if fruitObj and fruitPart then
            StatusPill.Text = "Nhặt Fruit: " .. fruitObj.Name
            local safeY = math.max(fruitPart.Position.Y + 3.5, 4)
            local safePos = Vector3.new(fruitPart.Position.X, safeY, fruitPart.Position.Z)

            -- Keep anti-gravity hover so player never drops through floors/into water
            local bv = hrp:FindFirstChild("FROST_FRUIT_HOVER")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name = "FROST_FRUIT_HOVER"
                bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                bv.Velocity = Vector3.zero
                bv.Parent = hrp
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero

            local arrived = tpTo(hrp, safePos, false, dt)
            if arrived or (hrp.Position - fruitPart.Position).Magnitude <= 16 then
                pcall(function()
                    fruitPart.CanCollide = false
                    if fruitObj:IsA("Tool") and fruitObj:FindFirstChild("Handle") then
                        fruitObj.Handle.CFrame = hrp.CFrame
                    end
                end)
                if typeof(firetouchinterest) == "function" then
                    pcall(firetouchinterest, hrp, fruitPart, 0)
                    pcall(firetouchinterest, hrp, fruitPart, 1)
                end
                local pr = fruitObj:FindFirstChildWhichIsA("ProximityPrompt", true)
                if pr and typeof(fireproximityprompt) == "function" then
                    pcall(fireproximityprompt, pr)
                end
                if fruitObj:IsA("Tool") then
                    pcall(hum.EquipTool, hum, fruitObj)
                end
            end
            return
        else
            local oldBv = hrp:FindFirstChild("FROST_FRUIT_HOVER")
            if oldBv then oldBv:Destroy() end
        end
    else
        local oldBv = hrp:FindFirstChild("FROST_FRUIT_HOVER")
        if oldBv then oldBv:Destroy() end
    end

    if State.AutoFarmPlayer then
        ensureObservationHaki()
        local tPlayer, tChar, tHum, tRoot = getTargetPlayerRoot(hrp.Position)
        if tPlayer and tChar and tHum and tRoot then
            cachedMob, cachedRoot = tChar, tRoot
            State.MasteryAimPos = tRoot.Position
            State.ActiveMobHum = tHum
            local pHover = tRoot.Position + Vector3.new(0, State.FarmHeight, 0)
            if tpTo(hrp, pHover, false, dt) then
                hrp.CFrame = CFrame.lookAt(pHover, tRoot.Position)
            end
            StatusPill.Text = "Player: " .. tPlayer.Name
            local tool = equipSpecificOrCategory(char, hum, false)
            if not State.FastAttack and tool and tool.Parent == char and (now - lastAtk >= 0.14) then
                lastAtk = now
                performAttack(tool, tChar, tRoot)
            end
        else
            State.MasteryAimPos = nil
            State.ActiveMobHum = nil
            StatusPill.Text = "Chờ Player mục tiêu..."
        end
        return
    end

    if State.FlyToIsland and State.SelectedIsland then
        if tpTo(hrp, State.SelectedIsland.pos + Vector3.new(0, 6, 0), false, dt) then
            State.FlyToIsland = false
            StatusPill.Text = "Đã tới đảo!"
        else
            StatusPill.Text = "Đang tới " .. State.SelectedIsland.island
        end
        return
    end

    if not isFarming then return end

    local targetFilter, isBossMode, areaPos, candyMaxLv = nil, false, hrp.Position, nil
    if State.AutoFarmBoss then
        isBossMode = true
        if cachedMob and not isBossModel(cachedMob, State.SelectedBoss) then
            cachedMob, cachedRoot = nil, nil
        end
    elseif State.FarmMode == "Farm Candy" then
        candyMaxLv = State.CandyMaxLevel
        if cachedMob then
            local cLv = getMobLevel(cachedMob)
            if isBossModel(cachedMob, "Tất cả Boss (Auto)") or not cLv or cLv > candyMaxLv then
                cachedMob, cachedRoot = nil, nil
            end
        end
    elseif State.FarmMode == "Farm Near" then
        targetFilter = nil
        isBossMode = false
        candyMaxLv = nil
        if cachedMob and isBossModel(cachedMob, "Tất cả Boss (Auto)") then
            cachedMob, cachedRoot = nil, nil
        end
    elseif State.FarmMode == "Farm Level" then
        local stage = getStage(getLv())
        targetFilter = stage.mob
        areaPos = stage.pos
        if cachedMob and isBossModel(cachedMob, "Tất cả Boss (Auto)") then
            cachedMob, cachedRoot = nil, nil
        end
        if not hasQuest() then
            cachedMob, cachedRoot = nil, nil
            State.MasteryAimPos = nil
            State.ActiveMobHum = nil
            local npcPos = getQuestNpcPos(stage, hrp.Position)
            if not tpTo(hrp, npcPos + Vector3.new(0, 3, 0), false, dt) then StatusPill.Text = "Tới NPC " .. stage.npc; return end
            if not questBusy and (now - lastQ >= 1.2) then
                lastQ = now
                local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
                local rf = remotesFolder and remotesFolder:FindFirstChild("QuestRequest")
                local comm = remotesFolder and remotesFolder:FindFirstChild("CommF_")
                if rf or comm then
                    questBusy = true
                    task.spawn(function()
                        if rf and rf:IsA("RemoteFunction") then
                            pcall(rf.InvokeServer, rf, "StartQuest", { Number = stage.n, Table = stage.t })
                        end
                        if comm and comm:IsA("RemoteFunction") then
                            pcall(comm.InvokeServer, comm, "StartQuest", stage.t, stage.n)
                        end
                        questBusy = false
                    end)
                end
            end
            StatusPill.Text = "Nhận Quest Lv." .. getLv()
            return
        end
    end

    local curHum = cachedMob and cachedMob:FindFirstChildOfClass("Humanoid")
    if not cachedMob or not cachedRoot or not cachedMob.Parent or not curHum or curHum.Health <= 0 then
        cachedMob, cachedRoot = findMob(targetFilter, isBossMode, hrp.Position, candyMaxLv)
    end

    if not cachedMob or not cachedRoot then
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
        if isBossMode then
            local spawnPos = (State.SelectedBoss ~= "Tất cả Boss (Auto)") and bossSpawns[State.SelectedBoss]
            if spawnPos then
                tpTo(hrp, spawnPos + Vector3.new(0, 18, 0), true)
            end
            StatusPill.Text = "Chờ Boss spawn..."
        elseif State.FarmMode == "Farm Candy" then
            local candyStage = getCandyStage(hrp.Position, candyMaxLv)
            if candyStage then
                tpTo(hrp, candyStage.pos + Vector3.new(0, 8, 0), true)
                StatusPill.Text = "Tìm quái <" .. (candyMaxLv + 1) .. " (" .. candyStage.mob .. ")"
            else
                StatusPill.Text = "Chờ quái Lv <= " .. candyMaxLv
            end
        elseif State.FarmMode == "Farm Level" then
            tpTo(hrp, areaPos + Vector3.new(0, 8, 0), true)
            StatusPill.Text = "Chờ " .. (targetFilter or "quái")
        else
            StatusPill.Text = "Tìm quái gần nhất..."
        end
        return
    end

    local mobHum = cachedMob:FindFirstChildOfClass("Humanoid")
    State.MasteryAimPos = cachedRoot.Position
    State.ActiveMobHum = mobHum

    local hoverPos = cachedRoot.Position + Vector3.new(0, State.FarmHeight, 0)
    tpTo(hrp, hoverPos, true, dt)
    StatusPill.Text = (isBossMode and "Boss: " or (State.FarmMode == "Farm Candy" and "Candy: " or (State.FarmMode == "Farm Near" and "Near: " or "Farm: "))) .. cachedMob.Name

    local wantMasteryNow = false
    if State.AutoMastery then
        if State.MasteryChipFirst and mobHum then
            local pct = (mobHum.Health / math.max(1, mobHum.MaxHealth)) * 100
            wantMasteryNow = (pct <= State.MasteryKillPercent)
        else
            wantMasteryNow = true
        end
    end

    local tool = equipSpecificOrCategory(char, hum, wantMasteryNow)
    if not State.FastAttack and tool and tool.Parent == char and (now - lastAtk >= 0.14) then
        lastAtk = now
        performAttack(tool, cachedMob, cachedRoot)
    end
end))

task.spawn(function()
    while ScreenGui.Parent do
        if not (State.FastAttack and (State.FarmEnabled or State.AutoFarmBoss or State.AutoFarmPlayer)) then
            task.wait(0.15)
        else
            local delaySec = math.clamp(State.FastAttackDelay or 0.5, 0, 1.0)
            if delaySec <= 0 then
                task.wait()
            else
                task.wait(delaySec)
            end
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if char and hrp and cachedMob and cachedRoot and cachedRoot.Parent then
                local mobHum = cachedMob:FindFirstChildOfClass("Humanoid")
                if mobHum and mobHum.Health > 0 and (hrp.Position - cachedRoot.Position).Magnitude <= 55 then
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then
                        performAttack(tool, cachedMob, cachedRoot)
                    end
                end
            end
        end
    end
end)

local espFolder, espConns = nil, {}

local function AddESP(model, hr, labelText, color)
    if not model or not hr then return end
    if espFolder then
        local bb = Instance.new("BillboardGui")
        bb.Name = "FROST_ESP_TAG"
        bb.Size = UDim2.new(0, 155, 0, 30)
        bb.StudsOffset = Vector3.new(0, 3.2, 0)
        bb.AlwaysOnTop = true
        bb.MaxDistance = 10000
        bb.Adornee = hr
        bb.Parent = espFolder

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = color
        lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        lbl.TextStrokeTransparency = 0.05
        lbl.TextScaled = true
        SetFont(lbl, true)
        lbl.Parent = bb

        local hl = Instance.new("Highlight")
        hl.Name = "FROST_ESP_HL"
        hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillColor = color
        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency = 0.22
        hl.OutlineTransparency = 0
        hl.Parent = espFolder
    end
end

local function RefreshESP()
    for _, c in ipairs(espConns) do pcall(function() c:Disconnect() end) end
    espConns = {}
    if espFolder then espFolder:Destroy(); espFolder = nil end
    if not State.ESP_Player and not State.ESP_Boss then return end
    espFolder = Instance.new("Folder")
    espFolder.Name = "FROST_ESP"
    espFolder.Parent = Workspace

    if State.ESP_Player then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= lp and p.Character then
                local hr = p.Character:FindFirstChild("HumanoidRootPart") or p.Character:FindFirstChild("Head")
                if hr then
                    AddESP(p.Character, hr, p.Name, Color3.fromRGB(0, 195, 255))
                end
            end
        end
    end
    if State.ESP_Boss then
        local ef = Workspace:FindFirstChild("Enemies") or Workspace
        for _, m in ipairs(ef:GetChildren()) do
            if isBossModel(m, "Tất cả Boss (Auto)") then
                local hr = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                if hr then
                    AddESP(m, hr, "[BOSS] " .. m.Name, Color3.fromRGB(255, 35, 35))
                end
            end
        end
    end
end

task.spawn(function()
    while ScreenGui.Parent and task.wait(2.5) do
        if State.ESP_Player or State.ESP_Boss then RefreshESP() end
    end
end)

local ShopInfoLabel = nil
local function updateShopLog(msg)
    StatusPill.Text = msg
    if ShopInfoLabel then ShopInfoLabel.Text = msg end
end

local function BuyItem(itemName, ...)
    local args = { ... }
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local candidates = {}
    if remotes then
        for _, rName in ipairs({"CommF_", "ShopRemote", "BuyItem", "Purchase"}) do
            local r = remotes:FindFirstChild(rName)
            if r and (r:IsA("RemoteEvent") or r:IsA("RemoteFunction")) then
                table.insert(candidates, r)
            end
        end
    end
    if #candidates == 0 then
        updateShopLog("Shop: Không tìm thấy Remote mua hàng.")
        return
    end
    updateShopLog("Đang mua: " .. tostring(args[1] or itemName))
    task.spawn(function()
        local anyOk = false
        for _, comm in ipairs(candidates) do
            if comm:IsA("RemoteFunction") then
                local ok, res = pcall(comm.InvokeServer, comm, itemName, table.unpack(args))
                if ok then
                    anyOk = true
                    if res ~= nil then
                        local txt = (type(res) == "table") and (select(2, pcall(HttpService.JSONEncode, HttpService, res)) or "OK") or tostring(res)
                        updateShopLog("Shop [" .. comm.Name .. "]: " .. txt)
                        return
                    end
                end
            elseif comm:IsA("RemoteEvent") then
                if pcall(comm.FireServer, comm, itemName, table.unpack(args)) then
                    anyOk = true
                end
            end
        end
        if anyOk then
            updateShopLog("Shop: Đã gửi mua " .. tostring(args[1] or itemName))
        else
            updateShopLog("Shop: Mua thất bại.")
        end
    end)
end

local ConfigInfoLabel = nil
local function ApplyPlatformLayout(mode, preservePosition)
    if mode then State.PlatformMode = mode end
    local mobile, mSize, mPos, btnSz, sideW = getTargetMenuMetrics()
    if State.MenuOpen then
        MainFrame.Size = mSize
    end
    if preservePosition then
        MainFrame.Position = ClampGuiToViewport(MainFrame, MainFrame.Position)
        ToggleBtn.Position = ClampGuiToViewport(ToggleBtn, ToggleBtn.Position)
    else
        MainFrame.Position = ClampGuiToViewport(MainFrame, mPos)
        ToggleBtn.Position = mobile and UDim2.new(0.02, 0, 0.10, 0) or UDim2.new(0.03, 0, 0.22, 0)
    end
    ToggleBtn.Size = UDim2.new(0, btnSz, 0, btnSz)
    Sidebar.Size = UDim2.new(0, sideW, 1, -44)
    PageContainer.Size = UDim2.new(1, -(sideW + 16), 1, -46)
    PageContainer.Position = UDim2.new(0, sideW + 10, 0, 41)
    local pillW = mobile and 132 or 180
    StatusPill.Size = UDim2.new(0, pillW, 0, 22)
    StatusPill.Position = UDim2.new(1, -(pillW + 8), 0.5, -11)
    TopTitle.Size = UDim2.new(1, -(pillW + 26), 1, 0)
    TopTitle.Text = mobile and "FROST HUB [Mobile]" or "FROST HUB [PC • RightShift]"
end

local resizePending = false
if Workspace.CurrentCamera then
    TrackConn(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        if not resizePending and State.MenuOpen then
            resizePending = true
            task.delay(0.15, function()
                resizePending = false
                if ScreenGui.Parent and State.MenuOpen then
                    ApplyPlatformLayout(nil, true)
                end
            end)
        end
    end))
end

local function ApplyLanguage(langCode)
    State.Language = (langCode == "EN") and "EN" or "VI"
    TopTitle.Text = detectIsMobile() and "FROST HUB [Mobile]" or "FROST HUB [PC • RightShift]" 
    for _, t in ipairs(UIRegistry.Tabs) do
        t.btn.Text = "  " .. tr(t.key, t.fallback)
    end
    for _, tg in ipairs(UIRegistry.Toggles) do
        if tg.key then tg.lbl.Text = tr(tg.key, tg.fallback) end
    end
    for _, sp in ipairs(UIRegistry.Steppers) do
        if sp.key then
            local curVal = sp.getter and sp.getter() or 0
            sp.lbl.Text = tr(sp.key, sp.fallback) .. ": " .. curVal .. " " .. sp.unit
        end
    end
    for _, bt in ipairs(UIRegistry.Buttons) do
        if bt.key then bt.btn.Text = tr(bt.key, bt.fallback) end
    end
    for _, dd in ipairs(UIRegistry.Dropdowns) do
        dd.refresh()
    end
    StatusPill.Text = tr("status_ready")
end

local function RefreshAllUIState()
    for _, tg in ipairs(UIRegistry.Toggles) do
        if tg.getter then tg.setVisual(tg.getter()) end
    end
    for _, sp in ipairs(UIRegistry.Steppers) do
        if sp.getter then sp.setVisual(sp.getter()) end
    end
    for _, dd in ipairs(UIRegistry.Dropdowns) do
        dd.refresh()
    end
    ApplyPlatformLayout(State.PlatformMode)
    ApplyLanguage(State.Language)
    RefreshESP()
end

local function BuildConfigTable()
    return {
        FarmMode = State.FarmMode,
        SelectedBoss = State.SelectedBoss,
        SelectedTool = State.SelectedTool,
        FastAttack = State.FastAttack,
        FastAttackDelay = State.FastAttackDelay,
        CandyMaxLevel = State.CandyMaxLevel,
        MasteryTargetType = State.MasteryTargetType,
        MasteryChipFirst = State.MasteryChipFirst,
        MasteryKillPercent = State.MasteryKillPercent,
        MasteryKeys = State.MasteryKeys,
        StatAmount = State.StatAmount,
        Stats = State.Stats,
        NoCooldown = State.NoCooldown,
        SkillAim = State.SkillAim,
        FarmHeight = State.FarmHeight,
        FlySpeed = State.FlySpeed,
        TravelMode = State.TravelMode,
        AutoMaxAllMastery = State.AutoMaxAllMastery,
        MaxMasteryTarget = State.MaxMasteryTarget,
        ESP_Player = State.ESP_Player,
        AutoChest = State.AutoChest,
        ChestMode = State.ChestMode,
        AutoFruit = State.AutoFruit,
        NoCameraShake = State.NoCameraShake,
        AutoFarmPlayer = State.AutoFarmPlayer,
        ESP_Boss = State.ESP_Boss,
        Language = State.Language,
        PlatformMode = State.PlatformMode
    }
end

local function SaveConfig()
    local data = BuildConfigTable()
    SavedConfigMemory = data
    local okJson, jsonStr = pcall(HttpService.JSONEncode, HttpService, data)
    local savedFile = false
    if okJson and type(writefile) == "function" then
        savedFile = pcall(writefile, CONFIG_FILE, jsonStr)
    end
    local msg = savedFile and ("Config saved: " .. CONFIG_FILE) or "Config saved (memory)"
    StatusPill.Text = msg
    if ConfigInfoLabel then ConfigInfoLabel.Text = msg end
end

local function UseConfig()
    local data = nil
    if type(isfile) == "function" and type(readfile) == "function" then
        local okExists, exists = pcall(isfile, CONFIG_FILE)
        if okExists and exists then
            local okRead, raw = pcall(readfile, CONFIG_FILE)
            if okRead and raw then
                local okDec, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
                if okDec and type(decoded) == "table" then data = decoded end
            end
        end
    end
    if not data then data = SavedConfigMemory end
    if not data then
        local msg = (State.Language == "EN") and "Config: Nothing saved yet." or "Config: Chưa có cấu hình đã lưu."
        StatusPill.Text = msg
        if ConfigInfoLabel then ConfigInfoLabel.Text = msg end
        return
    end
    for k, v in pairs(data) do
        if State[k] ~= nil then
            if type(v) == "table" and type(State[k]) == "table" then
                for sk, sv in pairs(v) do State[k][sk] = sv end
            else
                State[k] = v
            end
        end
    end
    if State.FarmMode == "Farm Level (+Quest)" or State.FarmMode == "Farm Candy" then State.FarmMode = "Farm Level" end
    State.FlySpeed = math.clamp(tonumber(State.FlySpeed) or 300, 100, 400)
    cachedMob, cachedRoot = nil, nil
    RefreshAllUIState()
    local msg = (State.Language == "EN") and "Config applied!" or "Đã áp dụng Config!"
    StatusPill.Text = msg
    if ConfigInfoLabel then ConfigInfoLabel.Text = msg end
end

AddToggle(TabFarm, "Bật Auto Farm", false, function(v)
    State.FarmEnabled = v
    if not v and not State.AutoFarmBoss then
        cachedMob, cachedRoot = nil, nil
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
        StatusPill.Text = "Đã tắt"
    end
end, "lbl_auto_farm", function() return State.FarmEnabled end)

AddCollapsibleDropdown(TabFarm, "Chế Độ Farm", function()
    return {"Farm Level", "Farm Near"}
end, function(x) return x end, function(mode)
    State.FarmMode = mode
    cachedMob, cachedRoot = nil, nil
    StatusPill.Text = mode
end, "lbl_farm_mode", function() return State.FarmMode end)

AddToggle(TabFarm, "Auto Farm Boss", false, function(v)
    State.AutoFarmBoss = v
    cachedMob, cachedRoot = nil, nil
    if not v and not State.FarmEnabled then
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
        StatusPill.Text = "Đã tắt Boss"
    end
end, "lbl_auto_boss", function() return State.AutoFarmBoss end)

AddCollapsibleDropdown(TabFarm, "Chọn Boss", getBossChoices, function(x) return x end, function(bossName)
    State.SelectedBoss = bossName
    cachedMob, cachedRoot = nil, nil
end, "lbl_select_boss", function() return State.SelectedBoss end)

AddCollapsibleDropdown(TabFarm, "Chọn Vũ Khí", getInventoryTools, function(x) return x end, function(toolName)
    State.SelectedTool = toolName
end, "lbl_select_tool", function() return State.SelectedTool end)

AddToggle(TabFarm, "Fast Attack", State.FastAttack, function(v) State.FastAttack = v end, "lbl_fast_attack", function() return State.FastAttack end)
AddToggle(TabFarm, "Auto Farm Chest", false, function(v)
    State.AutoChest = v
    if not v then
        StatusPill.Text = tr("status_ready")
    end
end, "lbl_auto_chest", function() return State.AutoChest end)
AddCollapsibleDropdown(TabFarm, "Chế Độ Chest", function()
    return {"Bay đến Chest (Fly)", "TP Chest đến người"}
end, function(x) return x end, function(mode)
    State.ChestMode = mode
    StatusPill.Text = "Chest: " .. mode
end, "lbl_chest_mode", function() return State.ChestMode end)
AddToggle(TabFarm, "Tự Động Nhặt Fruit", false, function(v) State.AutoFruit = v end, "lbl_auto_fruit", function() return State.AutoFruit end)

AddToggle(TabMastery, "Bật Auto Farm Mastery (Z/X/C/V)", false, function(v)
    State.AutoMastery = v
end, "lbl_auto_mastery", function() return State.AutoMastery end)
AddToggle(TabMastery, "Cày Max Mastery Tất Cả Kiếm/Võ", false, function(v)
    State.AutoMaxAllMastery = v
end, "lbl_auto_max_all", function() return State.AutoMaxAllMastery end)
AddStepper(TabMastery, "Mục Tiêu Mastery", State.MaxMasteryTarget, 50, 100, 600, "Mas", function(v)
    State.MaxMasteryTarget = v
end, "lbl_max_mastery_target", function() return State.MaxMasteryTarget end)

AddCollapsibleDropdown(TabMastery, "Loại Vũ Khí Mastery", function()
    return {"Trái Ác Quỷ (Fruit)", "Kiếm (Sword)", "Võ (Melee)", "Súng (Gun)", "Dùng Vũ Khí Đang Chọn"}
end, function(x) return x end, function(t)
    State.MasteryTargetType = t
end, "lbl_mastery_type", function() return State.MasteryTargetType end)

AddToggle(TabMastery, "Đánh Melee trước (HP yếu mới đổi)", false, function(v)
    State.MasteryChipFirst = v
end, "lbl_mastery_chip", function() return State.MasteryChipFirst end)

AddStepper(TabMastery, "Máu Đổi Tool (%)", State.MasteryKillPercent, 5, 10, 95, "%", function(v)
    State.MasteryKillPercent = v
end, "lbl_mastery_pct", function() return State.MasteryKillPercent end)

for _, keyName in ipairs({"Z", "X", "C", "V"}) do
    AddToggle(TabMastery, "Dùng Skill [" .. keyName .. "]", State.MasteryKeys[keyName], function(v)
        State.MasteryKeys[keyName] = v
    end)
end

AddToggle(TabStats, "Auto Nâng Chỉ Số", false, function(v) State.AutoStat = v end, "lbl_auto_stat", function() return State.AutoStat end)
AddStepper(TabStats, "Số Điểm Nâng", State.StatAmount, 10, 10, 500, "pts", function(v) State.StatAmount = v end, "lbl_stat_amount", function() return State.StatAmount end)
for _, sName in ipairs({"Melee", "Defense", "Sword", "Gun", "Blox Fruit"}) do
    AddToggle(TabStats, "Cộng: " .. sName, State.Stats[sName], function(v) State.Stats[sName] = v end)
end

CandyLogLabel = AddInfoBox(TabCandy, (State.Language == "EN") and "Event tab ready." or "Tab Sự Kiện sẵn sàng.")

AddStepper(TabConfig, "Độ Cao Farm", State.FarmHeight, 1, 4, 25, "studs", function(v) State.FarmHeight = v end, "lbl_farm_height", function() return State.FarmHeight end)
AddCollapsibleDropdown(TabConfig, "Tốc Độ Di Chuyển", function()
    return {"100", "200", "300", "400"}
end, function(x) return x end, function(val)
    State.FlySpeed = math.clamp(tonumber(val) or 300, 100, 400)
    StatusPill.Text = "Fly: " .. tostring(State.FlySpeed)
end, "lbl_fly_speed", function() return tostring(math.clamp(State.FlySpeed, 100, 400)) end)
AddStepper(TabConfig, "Delay Fast Attack", math.floor(State.FastAttackDelay * 1000), 50, 0, 1000, "ms", function(v)
    State.FastAttackDelay = v / 1000
end, "lbl_fast_delay", function() return math.floor(State.FastAttackDelay * 1000) end)

AddCollapsibleDropdown(TabConfig, "Ngôn Ngữ", function()
    return {"Tiếng Việt", "English"}
end, function(x) return x end, function(sel)
    ApplyLanguage((sel == "English") and "EN" or "VI")
end, "lbl_language", function() return (State.Language == "EN") and "English" or "Tiếng Việt" end)

AddCollapsibleDropdown(TabConfig, "Giao Diện (PC/Mobile)", function()
    return {"Auto", "PC", "Mobile"}
end, function(x) return x end, function(mode)
    ApplyPlatformLayout(mode)
    StatusPill.Text = "UI: " .. mode
end, "lbl_platform_mode", function() return State.PlatformMode end)
AddButton(TabConfig, "Lưu Config (Save)", SaveConfig, "lbl_cfg_save")
AddButton(TabConfig, "Dùng Config (Use)", UseConfig, "lbl_cfg_use")
ConfigInfoLabel = AddInfoBox(TabConfig, tr("lbl_cfg_ready"))

AddCollapsibleDropdown(TabIsland, "Cách Di Chuyển", function()
    return {"Instant (TP)", "Bay (Fly)"}
end, function(x) return x end, function(mode)
    State.TravelMode = mode
    StatusPill.Text = mode
end, "lbl_travel_mode", function() return State.TravelMode end)

AddCollapsibleDropdown(TabIsland, "Chọn Đảo", function() return stages end, function(s) return s.island end, function(s)
    State.SelectedIsland = s
end, "lbl_select_island", function() return State.SelectedIsland and State.SelectedIsland.island or "" end)

AddToggle(TabIsland, "TP Đến Đảo Đã Chọn", false, function(v) State.FlyToIsland = v end, "lbl_fly_island", function() return State.FlyToIsland end)

AddCollapsibleDropdown(TabIsland, "Chọn Player", function()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= lp then table.insert(list, p) end end
    return list
end, function(p) return p.Name end, function(p)
    State.SelectedPlayer = p
end, "lbl_select_player", function() return State.SelectedPlayer and State.SelectedPlayer.Name or "" end)

AddToggle(TabIsland, "TP Đến Player Đã Chọn", false, function(v) State.FlyToPlayer = v end, "lbl_fly_player", function() return State.FlyToPlayer end)

AddToggle(TabCombat, "Aim Chiêu (Skill Aim)", false, function(v) State.SkillAim = v end, "lbl_skill_aim", function() return State.SkillAim end)
AddToggle(TabCombat, "No Cooldown Skill", false, function(v) State.NoCooldown = v end, "lbl_no_cd", function() return State.NoCooldown end)
AddToggle(TabCombat, "Auto Farm Player (All Skill + Ken)", false, function(v)
    State.AutoFarmPlayer = v
    if v then
        lastKenTry = 0
        ensureObservationHaki()
    else
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
    end
end, "lbl_auto_player", function() return State.AutoFarmPlayer end)

AddButton(TabShop, "Mua Black Leg", function() BuyItem("BuyBlackLeg") end)
AddButton(TabShop, "Mua Electro", function() BuyItem("BuyElectro") end)
AddButton(TabShop, "Mua Fishman Karate", function() BuyItem("BuyFishmanKarate") end)
AddButton(TabShop, "Mua Superhuman", function()
    BuyItem("BuySuperhuman")
    BuyItem("BuyHaki", "Geppo")
    BuyItem("BuyHaki", "Soru")
    BuyItem("BuyHaki", "Buso")
end)
AddButton(TabShop, "Mua Ken Haki (Observation)", function() BuyItem("KenTalk", "Buy") end)
local shopSwords = {"Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana", "Pipe", "Dual-Headed Blade", "Soul Cane"}
local shopGuns = {"Slingshot", "Musket", "Flintlock", "Refined Slingshot", "Refined Musket", "Refined Flintlock", "Cannon", "Kabucha"}
local selectedShopSword = shopSwords[1]
local selectedShopGun = shopGuns[1]

AddCollapsibleDropdown(TabShop, "Chọn Kiếm Mua", function() return shopSwords end, function(x) return x end, function(item) selectedShopSword = item end, "lbl_select_sword", function() return selectedShopSword end)
AddButton(TabShop, "Mua Kiếm Đã Chọn", function() BuyItem("BuyItem", selectedShopSword) end, "lbl_buy_sword")
AddCollapsibleDropdown(TabShop, "Chọn Súng Mua", function() return shopGuns end, function(x) return x end, function(item) selectedShopGun = item end, "lbl_select_gun", function() return selectedShopGun end)
AddButton(TabShop, "Mua Súng Đã Chọn", function() BuyItem("BuyItem", selectedShopGun) end, "lbl_buy_gun")
AddButton(TabShop, "Random Trái Ác Quỷ (Từ Xa)", function() BuyItem("Cousin", "Buy") end, "lbl_random_fruit")
ShopInfoLabel = AddInfoBox(TabShop, "Trạng thái Shop: Sẵn sàng.")

AddToggle(TabESP, "ESP Người Chơi", false, function(v) State.ESP_Player = v; RefreshESP() end, "lbl_esp_player", function() return State.ESP_Player end)
AddToggle(TabESP, "ESP Boss", false, function(v) State.ESP_Boss = v; RefreshESP() end, "lbl_esp_boss", function() return State.ESP_Boss end)

local BuiltInGameCodes = {
    -- Dán code Project Remastered còn hạn vào đây hoặc nhập trực tiếp vào ô bên dưới
}

local CustomCodeBox = Instance.new("TextBox")
CustomCodeBox.Size = UDim2.new(1, -6, 0, 48)
CustomCodeBox.BackgroundColor3 = Theme.GlassCard
CustomCodeBox.BackgroundTransparency = 0.45
CustomCodeBox.PlaceholderText = "Dán code Project Remastered (dấu phẩy hoặc xuống dòng)"
CustomCodeBox.Text = ""
CustomCodeBox.TextSize = 10
CustomCodeBox.TextColor3 = Theme.Text
CustomCodeBox.PlaceholderColor3 = Theme.Muted
CustomCodeBox.TextWrapped = true
CustomCodeBox.ClearTextOnFocus = false
CustomCodeBox.MultiLine = true
CustomCodeBox.Parent = TabUtils
SetFont(CustomCodeBox, false)
Instance.new("UICorner", CustomCodeBox).CornerRadius = UDim.new(0, 8)

local function getActiveCodesList()
    local list, seen = {}, {}
    local function push(raw)
        local c = string.gsub(tostring(raw or ""), "^%s*(.-)%s*$", "%1")
        if c ~= "" and not seen[c] then
            seen[c] = true
            table.insert(list, c)
        end
    end
    for _, c in ipairs(BuiltInGameCodes) do push(c) end
    for token in string.gmatch(CustomCodeBox.Text, "[^,\r\n]+") do push(token) end
    return list
end

local CodeInfoLabel = nil
local redeemingBusy = false
local function redeemAllCodes()
    if redeemingBusy then return end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local rem = remotes and (remotes:FindFirstChild("Redeem") or remotes:FindFirstChild("RedeemCode") or remotes:FindFirstChild("Codes"))
    if not rem then
        for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
            if (obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent")) and string.find(string.lower(obj.Name), "redeem", 1, true) then
                rem = obj
                break
            end
        end
    end
    if not rem then
        local msg = (State.Language == "EN") and "Codes: Redeem remote not found." or "Code: Không tìm thấy Remote Redeem."
        StatusPill.Text = msg
        if CodeInfoLabel then CodeInfoLabel.Text = msg end
        return
    end

    local uniqueCodes = getActiveCodesList()
    if #uniqueCodes == 0 then
        local emptyMsg = (State.Language == "EN") and "Codes: Paste Project Remastered codes first." or "Code: Dán code Project Remastered vào ô phía trên trước."
        StatusPill.Text = emptyMsg
        if CodeInfoLabel then CodeInfoLabel.Text = emptyMsg end
        return
    end
    redeemingBusy = true

    task.spawn(function()
        local okCount, total = 0, #uniqueCodes
        for i, code in ipairs(uniqueCodes) do
            StatusPill.Text = string.format("Code %d/%d: %s", i, total, code)
            if rem:IsA("RemoteFunction") then
                local ok, res = pcall(rem.InvokeServer, rem, code)
                if ok then
                    okCount = okCount + 1
                    if CodeInfoLabel then
                        CodeInfoLabel.Text = string.format("[%d/%d] %s -> %s", i, total, code, tostring(res or "OK"))
                    end
                end
            elseif rem:IsA("RemoteEvent") then
                if pcall(rem.FireServer, rem, code) then
                    okCount = okCount + 1
                end
            end
            task.wait(0.25)
        end
        local doneMsg = string.format("Đã thử nhập %d/%d code.", okCount, total)
        StatusPill.Text = doneMsg
        if CodeInfoLabel then CodeInfoLabel.Text = doneMsg end
        redeemingBusy = false
    end)
end

local function stopLocalAttackAnims()
    local char = lp.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        pcall(function()
            local n = string.lower(tostring(track.Name or ""))
            if n ~= "idle" and n ~= "walk" and n ~= "run" and n ~= "jump" and n ~= "fall" and n ~= "climb" and n ~= "swim" then
                track:AdjustSpeed(0)
                track:Stop(0)
            end
        end)
    end
end

AddToggle(TabUtils, "Ẩn Hiệu Ứng Hoạt Ảnh Đánh (Client)", false, function(v)
    State.HideAttackAnim = v
    if v then stopLocalAttackAnims() end
end, "lbl_hide_anim", function() return State.HideAttackAnim end)

AddToggle(TabUtils, "Loại Bỏ Camera Shake", false, function(v)
    State.NoCameraShake = v
    if v then disableCameraShakerModule() end
end, "lbl_no_shake", function() return State.NoCameraShake end)
AddButton(TabUtils, "Tự Động Nhập Tất Cả Code", redeemAllCodes, "lbl_redeem_codes")
CodeInfoLabel = AddInfoBox(TabUtils, "Code: Dán code Project Remastered rồi bấm nhập.")
AddToggle(TabUtils, "Fix Lag (FPS Boost)", false, function(v)
    if v then
        Lighting.GlobalShadows = false
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Material ~= Enum.Material.SmoothPlastic then
                pcall(function() obj.Material = Enum.Material.SmoothPlastic end)
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                pcall(function() obj.Enabled = false end)
            end
        end
    end
end, "lbl_fix_lag")

ApplyPlatformLayout(State.PlatformMode)

local InfoNameBox = AddInfoBox(TabInfo, "")
local InfoLevelBox = AddInfoBox(TabInfo, "")
local InfoStatusBox = AddInfoBox(TabInfo, "")

local function refreshPlayerInfo()
    local lv = getLv()
    local disp = lp.DisplayName or lp.Name
    if State.Language == "EN" then
        InfoNameBox.Text = string.format("Player Name: %s\nUsername: @%s", disp, lp.Name)
        InfoLevelBox.Text = string.format("Level: %d\nIsland Stage: %s", lv, getStage(lv).island)
        InfoStatusBox.Text = string.format("Mode: %s\nUI Layout: %s\nTravel: %s", State.FarmMode, State.PlatformMode, State.TravelMode)
    else
        InfoNameBox.Text = string.format("Tên người chơi: %s\nTài khoản: @%s", disp, lp.Name)
        InfoLevelBox.Text = string.format("Level hiện tại: %d\nKhu vực: %s", lv, getStage(lv).island)
        InfoStatusBox.Text = string.format("Chế độ: %s\nGiao diện: %s\nDi chuyển: %s", State.FarmMode, State.PlatformMode, State.TravelMode)
    end
end

refreshPlayerInfo()
task.spawn(function()
    while ScreenGui.Parent do
        task.wait(1.5)
        if TabInfo.Visible then
            refreshPlayerInfo()
        end
    end
end)

local function CleanupAll()
    for i = #Connections, 1, -1 do
        pcall(function() Connections[i]:Disconnect() end)
        Connections[i] = nil
    end
    for i = #espConns, 1, -1 do
        pcall(function() espConns[i]:Disconnect() end)
        espConns[i] = nil
    end
    if espFolder then
        pcall(function() espFolder:Destroy() end)
        espFolder = nil
    end
    local char = lp.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        local bv = hrp:FindFirstChild("FROST_FRUIT_HOVER")
        if bv then pcall(function() bv:Destroy() end) end
    end
end
_env.FROST_HUB_CLEANUP = CleanupAll
ScreenGui.Destroying:Connect(CleanupAll)

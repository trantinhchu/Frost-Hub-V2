local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local StarterGui = game:GetService("StarterGui")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end

local lp = Players.LocalPlayer
while not lp do
    task.wait()
    lp = Players.LocalPlayer
end
local pg = lp:WaitForChild("PlayerGui")
local GuiParent = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui") or
pg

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
local CONFIG_FILE = "FrostHub_Config.json"
local AUTO_KEN_FLAG = "FrostHub_AutoKen.flag"
local SavedConfigMemory = nil

local bossList = {
    "Gorilla King", "The Gorilla King", "Bobby", "Yeti", "Flamingo", "Diamond",
    "Fishman Lord", "Warden", "Chief Warden", "Thunder God", "MobBoss", "Mob Leader",
    "Vice Admiral", "Saber Expert", "Wysper", "Magma Admiral", "Cyborg",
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
    { minLv = 0,   maxLv = 9,   island = "Marine Starter (0+)",   mob = "Trainee",             t =
"MarineQuest",    n = 1, npc = "Marine Leader",          pos = Vector3.new(-2699.2, 20.8,
2112.8) },
    { minLv = 10,  maxLv = 14,  island = "Jungle (10+)",          mob = "Monkey",              t =
"JungleQuest",    n = 1, npc = "Bandit Quest Giver",     pos = Vector3.new(-1611.1, 16.2,
133.8) },
    { minLv = 15,  maxLv = 29,  island = "Jungle Gorilla (15+)",  mob = "Gorilla",             t =
"JungleQuest",    n = 2, npc = "Bandit Quest Giver",     pos = Vector3.new(-1611.1, 16.2,
133.8) },
    { minLv = 30,  maxLv = 39,  island = "Pirate Village (30+)",  mob = "Pirate",              t =
"BuggyQuest1",    n = 1, npc = "Pirate Adventurer",      pos = Vector3.new(-1141.1, 4.1,
3831.6) },
    { minLv = 40,  maxLv = 59,  island = "Pirate Brute (40+)",    mob = "Brute",               t =
"BuggyQuest1",    n = 2, npc = "Pirate Adventurer",      pos = Vector3.new(-1141.1, 4.1,
3831.6) },
    { minLv = 60,  maxLv = 69,  island = "Desert Bandit (60+)",   mob = "Desert Bandit",       t =
"DesertQuest",    n = 1, npc = "Desert Adventurer",      pos = Vector3.new(894.5, 5.1, 4392.4) },
    { minLv = 70,  maxLv = 89,  island = "Desert Officer (70+)",  mob = "Desert Officer",      t =
"DesertQuest",    n = 2, npc = "Desert Adventurer",      pos = Vector3.new(894.5, 5.1, 4392.4) },
    { minLv = 90,  maxLv = 99,  island = "Snow Village (90+)",    mob = "Snow Bandit",         t =
"SnowQuest",      n = 1, npc = "Villager",               pos = Vector3.new(1316.2, 88.8, -1396.5) },
    { minLv = 100, maxLv = 119, island = "Snowman (100+)",        mob = "Snowman",             t =
"SnowQuest",      n = 2, npc = "Villager",               pos = Vector3.new(1190.1, 104.5, -1626.6) },
    { minLv = 120, maxLv = 149, island = "Marine Fortress (120+)",mob = "Chief Petty Officer", t
= "MarineQuest2",   n = 1, npc = "Marine",                 pos = Vector3.new(-4989.3, 19.3,
3947.6) },
    { minLv = 150, maxLv = 174, island = "Skypiea Lower (150+)",  mob = "Sky Bandit",          t =
"SkyQuest",       n = 1, npc = "Sky Adventurer",         pos = Vector3.new(-4945.0, 276.8,
-2784.9) },
    { minLv = 175, maxLv = 249, island = "Skypiea Dark (175+)",   mob = "Dark Master",         t =
"SkyQuest",       n = 2, npc = "Sky Adventurer",         pos = Vector3.new(-4945.0, 276.8,
-2784.9) },
    { minLv = 250, maxLv = 274, island = "Colosseum (250+)",      mob = "Toga Warrior",        t =
"ColosseumQuest", n = 1, npc = "Colosseum Quest Giver",  pos = Vector3.new(-1673.0, 6.0,
-2683.6) },
    { minLv = 275, maxLv = 299, island = "Colosseum Glad (275+)", mob = "Gladiator",           t =
"ColosseumQuest", n = 2, npc = "Colosseum Quest Giver",  pos = Vector3.new(-1673.0, 6.0,
-2683.6) },
    { minLv = 300, maxLv = 324, island = "Magma Village (300+)",  mob = "Military Soldier",    t =
"MagmaQuest",     n = 1, npc = "Military Quest Giver",   pos = Vector3.new(-5316.0, 12.0,
8515.0) },
    { minLv = 325, maxLv = 374, island = "Magma Spy (325+)",      mob = "Military Spy",        t =
"MagmaQuest",     n = 2, npc = "Military Quest Giver",   pos = Vector3.new(-5316.0, 12.0,
8515.0) },
    { minLv = 375, maxLv = 399, island = "Fishman Island (375+)", mob = "Fishman Warrior",     t
= "FishmanQuest",   n = 1, npc = "King Neptune",           pos = Vector3.new(60788.9, 17.2,
1526.1) },
    { minLv = 400, maxLv = 449, island = "Fishman Cmd (400+)",    mob = "Fishman Commando",    t = "FishmanQuest",   n = 2, npc = "King Neptune",           pos =
Vector3.new(61785.9, 17.3, 1284.1) },
    { minLv = 450, maxLv = 474, island = "Upper Sky 1 (450+)",    mob = "God's Guard",         t =
"SkyExp1Quest",   n = 1, npc = "Sky Exp Quest Giver",    pos = Vector3.new(-4721.8, 846.0,
-1951.6) },
    { minLv = 475, maxLv = 524, island = "Shanda (475+)",         mob = "Shanda",              t =
"SkyExp1Quest",   n = 2, npc = "Sky Exp Quest Giver",    pos = Vector3.new(-7859.0, 5544.2,
-381.4) },
    { minLv = 525, maxLv = 549, island = "Upper Sky 2 (525+)",    mob = "Royal Squad",         t =
"SkyExp2Quest",   n = 1, npc = "Sky Exp Quest Giver 2",  pos = Vector3.new(-7906.8, 5636.0,
-1413.2) },
    { minLv = 550, maxLv = 624, island = "Royal Soldier (550+)",  mob = "Royal Soldier",       t =
"SkyExp2Quest",   n = 2, npc = "Sky Exp Quest Giver 2",  pos = Vector3.new(-7906.8, 5636.0,
-1413.2) },
    { minLv = 625, maxLv = 750, island = "Fountain City (625+)",  mob = "Galley Pirate",       t =
"FountainQuest",  n = 1, npc = "Freezeburg Quest Giver", pos = Vector3.new(5483.1, 53.2,
4059.3) },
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
    AntiDesync = true,
    AutoFarmKen = false,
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
    AttackMode = "Fast Attack",
    FastAttackDelay = 0.25,
    CandyMaxLevel = 99,
    FarmHeight = 8,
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
    FontStyle = "BuilderSans",
    MenuOpen = true,
    CustomSize = nil,
    ActiveMobHum = nil
}

local UIRegistry = {
    Tabs = {},
    Sections = {},
    Toggles = {},
    Steppers = {},
    Dropdowns = {},
    Buttons = {},
    Fonts = {}
}

local TextDict = {
    VI = {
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
        tab_info = "INFO",
        sec_farm_main = "FARM LEVEL & BOSS",
        sec_farm_atk = "CÁCH ĐÁNH & VŨ KHÍ",
        sec_farm_loot = "CHEST & FRUIT",
        sec_combat_pvp = "PVP",
        sec_combat_ken = "FARM HAKI QUAN SÁT (KEN)",
        sec_cfg_ui = "GIAO DIỆN & FONT",
        sec_cfg_save = "LƯU / TẢI CẤU HÌNH",
        sec_cfg_utils = "TIỆN ÍCH",
        sec_shop_styles = "VÕ & HAKI",
        sec_shop_weapons = "KIẾM, SÚNG & TRÁI",
        sec_shop_diag = "KIỂM TRA REMOTE SHOP",
        lbl_auto_farm = "Bật Auto Farm",
        lbl_farm_mode = "Chế Độ Farm",
        lbl_auto_boss = "Auto Farm Boss",
        lbl_select_boss = "Chọn Boss",
        lbl_select_tool = "Chọn Vũ Khí",
        lbl_fast_attack = "Bật Auto Attack",
        lbl_attack_mode = "Cách Đánh",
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
        lbl_farm_height = "Độ Cao Farm",
        lbl_fly_speed = "Tốc Độ Di Chuyển",
        lbl_font_style = "Kiểu Font Chữ",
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
        lbl_anti_desync = "Chống Desync (Giữ thăng bằng + Dự đoán)",
        lbl_anti_desync_locked = "Chống Desync (Giữ thăng bằng + Dự đoán): LUÔN BẬT (mặc định, khoá)",
        lbl_auto_ken = "Auto Farm Haki Quan Sát (Ken + Rejoin 0 Dodge)",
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
        lbl_random_fruit = "Random Trái Ác Quỷ (Từ Xa)",
        lbl_shop_scan = "Quét Toàn Bộ Remote & NPC Shop"
    },
    EN = {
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
        tab_info = "INFO",
        sec_farm_main = "LEVEL & BOSS FARMING",
        sec_farm_atk = "ATTACK MODE & WEAPON",
        sec_farm_loot = "CHEST & FRUIT",
        sec_combat_pvp = "PVP",
        sec_combat_ken = "OBSERVATION HAKI (KEN) FARM",
        sec_cfg_ui = "INTERFACE & FONT",
        sec_cfg_save = "SAVE / LOAD CONFIG",
        sec_cfg_utils = "UTILITIES",
        sec_shop_styles = "FIGHTING STYLES & HAKI",
        sec_shop_weapons = "SWORDS, GUNS & GACHA",
        sec_shop_diag = "SHOP REMOTE DIAGNOSTICS",
        lbl_auto_farm = "Enable Auto Farm",
        lbl_farm_mode = "Farm Mode",
        lbl_auto_boss = "Auto Farm Boss",
        lbl_select_boss = "Select Boss",
        lbl_select_tool = "Select Weapon",
        lbl_fast_attack = "Enable Auto Attack",
        lbl_attack_mode = "Attack Mode",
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
        lbl_farm_height = "Farm Height",
        lbl_fly_speed = "Move Speed",
        lbl_font_style = "UI Font Style",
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
        lbl_anti_desync = "Anti-Desync (Upright + Velocity Predict)",
        lbl_anti_desync_locked = "Anti-Desync (Upright + Velocity Predict): ALWAYS ON (default, locked)",
        lbl_auto_ken = "Auto Farm Observation Haki (Ken + Auto Rejoin)",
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
        lbl_random_fruit = "Random Fruit (Remote)",
        lbl_shop_scan = "Scan All Shop Remotes & NPCs"
    }
}

local function tr(key, fallback)
    local dict = TextDict[State.Language] or TextDict.VI
    return dict[key] or fallback or key
end

local Theme = {
    GlassBg = Color3.fromRGB(11, 11, 14),
    PanelBg = Color3.fromRGB(16, 16, 20),
    GlassCard = Color3.fromRGB(22, 22, 27),
    CardHover = Color3.fromRGB(32, 32, 39),
    Border = Color3.fromRGB(48, 48, 56),
    BorderStrong = Color3.fromRGB(96, 96, 108),
    Accent = Color3.fromRGB(245, 245, 250),
    Text = Color3.fromRGB(244, 244, 248),
    Muted = Color3.fromRGB(152, 152, 164)
}

local FontProfiles = {
    GothamSSm = {
        family = "rbxasset://fonts/families/GothamSSm.json",
        enumBold = Enum.Font.GothamBold,
        enumReg = Enum.Font.GothamMedium
    },
    BuilderSans = {
        family = "rbxasset://fonts/families/BuilderSans.json",
        enumBold = Enum.Font.BuilderSansBold or Enum.Font.GothamBold,
        enumReg = Enum.Font.BuilderSansMedium or Enum.Font.GothamMedium
    },
    Nunito = {
        family = "rbxasset://fonts/families/Nunito.json",
        enumBold = Enum.Font.Nunito,
        enumReg = Enum.Font.Nunito
    },
    RobotoMono = {
        family = "rbxasset://fonts/families/RobotoMono.json",
        enumBold = Enum.Font.RobotoMono,
        enumReg = Enum.Font.RobotoMono
    }
}

local function applyFontToObj(obj, isBold)
    if not obj or not obj.Parent then return end
    local prof = FontProfiles[State.FontStyle] or FontProfiles.BuilderSans
    pcall(function()
        obj.Font = isBold and prof.enumBold or prof.enumReg
    end)
    pcall(function()
        if Font and Font.new then
            obj.FontFace = Font.new(prof.family, isBold and Enum.FontWeight.SemiBold or
Enum.FontWeight.Medium, Enum.FontStyle.Normal)
        end
    end)
    obj.TextStrokeTransparency = 1
end

local function SetFont(obj, isBold)
    applyFontToObj(obj, isBold)
    table.insert(UIRegistry.Fonts, { obj = obj, bold = isBold })
end

local function ApplyFontProfile(styleName)
    if FontProfiles[styleName] then
        State.FontStyle = styleName
    end
    for i = #UIRegistry.Fonts, 1, -1 do
        local entry = UIRegistry.Fonts[i]
        if entry.obj and entry.obj.Parent then
            applyFontToObj(entry.obj, entry.bold)
        else
            table.remove(UIRegistry.Fonts, i)
        end
    end
end

local function MakeStroke(parent, color, thickness, transparency)
    local st = Instance.new("UIStroke")
    st.Color = color or Theme.Border
    st.Thickness = thickness or 1
    st.Transparency = transparency or 0
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.LineJoinMode = Enum.LineJoinMode.Round
    st.Parent = parent
    return st
end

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
        local w = math.floor(math.clamp(vp.X * 0.92, 340, 560))
        local h = math.floor(math.clamp(vp.Y * 0.76, 260, 380))
        return true, UDim2.new(0, w, 0, h), UDim2.new(0.5, -math.floor(w / 2), 0.12, 0), 42, 104
    else
        return false, UDim2.new(0, 640, 0, 410), UDim2.new(0.5, -320, 0.5, -205), 40, 152
    end
end

-- Loading Screen
do
    local LoadFrame = Instance.new("Frame")
    LoadFrame.Size = UDim2.new(0, 290, 0, 134)
    LoadFrame.Position = UDim2.new(0.5, -145, 0.5, -67)
    LoadFrame.BackgroundColor3 = Theme.PanelBg
    LoadFrame.BorderSizePixel = 0
    LoadFrame.ClipsDescendants = true
    LoadFrame.ZIndex = 30
    LoadFrame.Parent = ScreenGui
    Instance.new("UICorner", LoadFrame).CornerRadius = UDim.new(0, 14)
    MakeStroke(LoadFrame, Theme.BorderStrong, 1.2, 0.15)

    local LoadBadge = Instance.new("TextLabel", LoadFrame)
    LoadBadge.Size = UDim2.new(0, 38, 0, 38)
    LoadBadge.Position = UDim2.new(0.5, -19, 0, 18)
    LoadBadge.BackgroundColor3 = Theme.Text
    LoadBadge.Text = "F"
    LoadBadge.TextSize = 21
    LoadBadge.TextColor3 = Theme.GlassBg
    LoadBadge.ZIndex = 31
    Instance.new("UICorner", LoadBadge).CornerRadius = UDim.new(0, 10)
    SetFont(LoadBadge, true)

    local LoadTitle = Instance.new("TextLabel", LoadFrame)
    LoadTitle.Size = UDim2.new(1, 0, 0, 22)
    LoadTitle.Position = UDim2.new(0, 0, 0, 62)
    LoadTitle.BackgroundTransparency = 1
    LoadTitle.Text = "FROST UNIVERSAL"
    LoadTitle.TextSize = 14
    LoadTitle.TextColor3 = Theme.Text
    LoadTitle.ZIndex = 31
    SetFont(LoadTitle, true)

    local LoadSub = Instance.new("TextLabel", LoadFrame)
    LoadSub.Size = UDim2.new(1, 0, 0, 16)
    LoadSub.Position = UDim2.new(0, 0, 0, 84)
    LoadSub.BackgroundTransparency = 1
    LoadSub.Text = "Đang khởi tạo... 0%"
    LoadSub.TextSize = 11
    LoadSub.TextColor3 = Theme.Muted
    LoadSub.ZIndex = 31
    SetFont(LoadSub, false)

    local BarBg = Instance.new("Frame", LoadFrame)
    BarBg.Size = UDim2.new(0.76, 0, 0, 4)
    BarBg.Position = UDim2.new(0.12, 0, 0, 110)
    BarBg.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
    BarBg.BorderSizePixel = 0
    BarBg.ZIndex = 31
    Instance.new("UICorner", BarBg).CornerRadius = UDim.new(1, 0)

    local BarFill = Instance.new("Frame", BarBg)
    BarFill.Size = UDim2.new(0, 0, 1, 0)
    BarFill.BackgroundColor3 = Theme.Text
    BarFill.BorderSizePixel = 0
    BarFill.ZIndex = 32
    Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

    for i = 20, 100, 20 do
        BarFill.Size = UDim2.new(i / 100, 0, 1, 0)
        LoadSub.Text = string.format("Đang khởi tạo... %d%%", i)
        task.wait(0.015)
    end
    LoadSub.Text = "Sẵn sàng!"
    task.wait(0.08)
    local fadeOut = TweenService:Create(LoadFrame, TweenInfo.new(0.14,
Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.new(0, 0, 0, 0) })
    fadeOut:Play()
    fadeOut.Completed:Wait()
    LoadFrame:Destroy()
end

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
    return UDim2.new(0, math.floor(math.clamp(absX, pad, maxX)), 0,
math.floor(math.clamp(absY, 28, maxY)))
end

local function MakeDraggable(guiObject, dragHandle, onMovedCallback)
    dragHandle = dragHandle or guiObject
    local dragging, activeInput, dragStart, startAbs, moved, dragTween, endConn = false, nil, nil,
nil, false, nil, nil

    local function stopDrag()
        if not dragging then return end
        dragging = false
        activeInput = nil
        if endConn then endConn:Disconnect(); endConn = nil end
        if onMovedCallback then onMovedCallback(moved) end
    end

    TrackConn(dragHandle.InputBegan:Connect(function(input)
        if dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType ==
Enum.UserInputType.Touch then
            dragging = true
            activeInput = input
            moved = false
            dragStart = input.Position
            startAbs = guiObject.AbsolutePosition
            if endConn then endConn:Disconnect() end
            endConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then stopDrag() end
            end)
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if not dragging or not dragStart or not startAbs then return end
        local matches = (input == activeInput)
            or (activeInput and activeInput.UserInputType == Enum.UserInputType.MouseButton1
and input.UserInputType == Enum.UserInputType.MouseMovement)
        if not matches then return end

        local delta = input.Position - dragStart
        if delta.Magnitude > 5 then moved = true end
        local rawTarget = UDim2.new(0, startAbs.X + delta.X, 0, startAbs.Y + delta.Y)
        local clamped = ClampGuiToViewport(guiObject, rawTarget)
        if dragTween then dragTween:Cancel() end
        dragTween = TweenService:Create(guiObject, TweenInfo.new(0.05,
Enum.EasingStyle.Sine, Enum.EasingDirection.Out), { Position = clamped })
        dragTween:Play()
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and input == activeInput then stopDrag() end
    end))
end

local UIAnimFast = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local UIAnimSmooth = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local UIAnimBounce = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- Frost Gradient Glow System (lightweight single RenderStepped loop)
local GlowRegistry = {}
local GlowGradientSeq = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Theme.Border),
    ColorSequenceKeypoint.new(0.28, Theme.BorderStrong),
    ColorSequenceKeypoint.new(0.52, Theme.Accent),
    ColorSequenceKeypoint.new(0.76, Theme.BorderStrong),
    ColorSequenceKeypoint.new(1.00, Theme.Border)
})

local function AddGradientGlow(target, strokeThickness, cornerRadius, includeOuterHalo, speedMult)
    local mainStroke = target:FindFirstChildOfClass("UIStroke")
    if not mainStroke then
        mainStroke = MakeStroke(target, Color3.fromRGB(255, 255, 255), strokeThickness or 1.6, 0.08)
    else
        mainStroke.Color = Color3.fromRGB(255, 255, 255)
        mainStroke.Thickness = strokeThickness or 1.6
        mainStroke.Transparency = 0.08
    end

    local grad = Instance.new("UIGradient")
    grad.Color = GlowGradientSeq
    grad.Rotation = 0
    grad.Parent = mainStroke

    local halo = nil
    local haloGrad = nil
    local haloStroke = nil
    if includeOuterHalo then
        halo = Instance.new("Frame", target)
        halo.Name = "FrostGlowHalo"
        halo.AnchorPoint = Vector2.new(0.5, 0.5)
        halo.Position = UDim2.new(0.5, 0, 0.5, 0)
        halo.Size = UDim2.new(1, 10, 1, 10)
        halo.BackgroundColor3 = Color3.fromRGB(0, 195, 255)
        halo.BackgroundTransparency = 0.88
        halo.BorderSizePixel = 0
        halo.ZIndex = math.max(1, target.ZIndex - 1)
        Instance.new("UICorner", halo).CornerRadius = UDim.new(0, (cornerRadius or 12) + 4)

        local hBgGrad = Instance.new("UIGradient")
        hBgGrad.Color = GlowGradientSeq
        hBgGrad.Rotation = 0
        hBgGrad.Parent = halo

        haloStroke = MakeStroke(halo, Color3.fromRGB(255, 255, 255), 2.5, 0.65)
        haloGrad = Instance.new("UIGradient")
        haloGrad.Color = GlowGradientSeq
        haloGrad.Rotation = 0
        haloGrad.Parent = haloStroke

        table.insert(GlowRegistry, {
            grad = hBgGrad,
            stroke = haloStroke,
            halo = halo,
            speed = (speedMult or 1) * 0.85,
            baseTrans = 0.86,
            isHalo = true
        })
    end

    table.insert(GlowRegistry, {
        grad = grad,
        stroke = mainStroke,
        speed = speedMult or 1,
        baseTrans = 0.08,
        isHalo = false
    })
    return mainStroke, grad, halo
end

local glowAngle = 0
local glowTime = 0
TrackConn(RunService.RenderStepped:Connect(function(dt)
    if not ScreenGui.Parent then return end
    glowAngle = (glowAngle + dt * 65) % 360
    glowTime = glowTime + dt
    local pulse = 0.5 + 0.5 * math.sin(glowTime * 2.6)
    for _, item in ipairs(GlowRegistry) do
        if item.grad and item.grad.Parent then
            item.grad.Rotation = (glowAngle * item.speed) % 360
        end
        if item.isHalo then
            if item.halo and item.halo.Parent then
                item.halo.BackgroundTransparency = 0.84 + pulse * 0.09
            end
            if item.stroke and item.stroke.Parent then
                item.stroke.Transparency = 0.52 + pulse * 0.28
            end
        elseif item.stroke and item.stroke.Parent then
            item.stroke.Transparency = item.baseTrans + pulse * 0.12
        end
    end
end))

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
    btn.MouseEnter:Connect(function() TweenService:Create(sc, UIAnimFast, { Scale = 1.028 }):Play() end)
    btn.MouseLeave:Connect(function() TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play() end)
    btn.MouseButton1Down:Connect(function() TweenService:Create(sc, UIAnimFast, { Scale = 0.94 }):Play() end)
    btn.MouseButton1Up:Connect(function() TweenService:Create(sc, UIAnimBounce, { Scale = 1.02 }):Play() end)
    btn.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play()
        end
    end)
end

local function PulseCardAnim(card)
    local sc = EnsureUIScale(card)
    sc.Scale = 0.985
    TweenService:Create(sc, UIAnimFast, { Scale = 1.0 }):Play()
end

-- Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 40, 0, 40)
ToggleBtn.Position = UDim2.new(0.03, 0, 0.22, 0)
ToggleBtn.BackgroundColor3 = Theme.PanelBg
ToggleBtn.Text = "F"
ToggleBtn.TextSize = 20
ToggleBtn.TextColor3 = Theme.Text
ToggleBtn.AutoButtonColor = false
ToggleBtn.ZIndex = 20
ToggleBtn.Parent = ScreenGui
SetFont(ToggleBtn, true)
Instance.new("UIAspectRatioConstraint", ToggleBtn).AspectRatio = 1
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 12)
MakeStroke(ToggleBtn, Theme.BorderStrong, 1.8, 0)
AddGradientGlow(ToggleBtn, 2.0, 12, false, 1.25)
BindButtonAnim(ToggleBtn)

local toggleJustDragged = false
MakeDraggable(ToggleBtn, ToggleBtn, function(didMove) toggleJustDragged = didMove end)

-- Main Container
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 640, 0, 410)
MainFrame.Position = UDim2.new(0.5, -320, 0.5, -205)
MainFrame.BackgroundTransparency = 1
MainFrame.Active = true
MainFrame.ClipsDescendants = false
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui
local MainUIScale = EnsureUIScale(MainFrame)

local PanelGap = 8
local ActiveTabTitle = "CÀY"

local SidebarPanel = Instance.new("Frame")
SidebarPanel.Name = "SidebarPanel"
SidebarPanel.Size = UDim2.new(0, 152, 1, 0)
SidebarPanel.Position = UDim2.new(0, 0, 0, 0)
SidebarPanel.BackgroundColor3 = Theme.PanelBg
SidebarPanel.BorderSizePixel = 0
SidebarPanel.Active = true
SidebarPanel.ClipsDescendants = false
SidebarPanel.ZIndex = 11
SidebarPanel.Parent = MainFrame
Instance.new("UICorner", SidebarPanel).CornerRadius = UDim.new(0, 12)
MakeStroke(SidebarPanel, Theme.Border, 1.4, 0)
AddGradientGlow(SidebarPanel, 1.5, 12, false, 0.75)

do
    local LogoBadge = Instance.new("Frame", SidebarPanel)
    LogoBadge.Name = "LogoBadge"
    LogoBadge.Size = UDim2.new(0, 22, 0, 22)
    LogoBadge.Position = UDim2.new(0, 10, 0, 7)
    LogoBadge.BackgroundColor3 = Theme.Text
    LogoBadge.BorderSizePixel = 0
    LogoBadge.ZIndex = 12
    Instance.new("UICorner", LogoBadge).CornerRadius = UDim.new(0, 6)
    MakeStroke(LogoBadge, Theme.BorderStrong, 1, 0.25)

    local LogoLetter = Instance.new("TextLabel", LogoBadge)
    LogoLetter.Size = UDim2.new(1, 0, 1, 0)
    LogoLetter.BackgroundTransparency = 1
    LogoLetter.Text = "F"
    LogoLetter.TextSize = 13
    LogoLetter.TextColor3 = Theme.GlassBg
    LogoLetter.ZIndex = 13
    SetFont(LogoLetter, true)
end

local SideBrand = Instance.new("TextLabel", SidebarPanel)
SideBrand.Size = UDim2.new(1, -46, 0, 22)
SideBrand.Position = UDim2.new(0, 38, 0, 7)
SideBrand.BackgroundTransparency = 1
SideBrand.Text = "FROST HUB"
SideBrand.TextSize = 12
SideBrand.TextColor3 = Theme.Muted
SideBrand.TextXAlignment = Enum.TextXAlignment.Left
SideBrand.ZIndex = 12
SetFont(SideBrand, true)

do
    local SideDivider = Instance.new("Frame", SidebarPanel)
    SideDivider.Size = UDim2.new(1, -18, 0, 1)
    SideDivider.Position = UDim2.new(0, 9, 0, 35)
    SideDivider.BackgroundColor3 = Theme.Border
    SideDivider.BorderSizePixel = 0
    SideDivider.ZIndex = 12
end

local Sidebar = Instance.new("ScrollingFrame", SidebarPanel)
Sidebar.Size = UDim2.new(1, -10, 1, -90)
Sidebar.Position = UDim2.new(0, 5, 0, 42)
Sidebar.BackgroundTransparency = 1
Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = Theme.BorderStrong
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.Active = true
Sidebar.ZIndex = 12
do
    local sideList = Instance.new("UIListLayout", Sidebar)
    sideList.Padding = UDim.new(0, 4)
    sideList.SortOrder = Enum.SortOrder.LayoutOrder
end

do
    local ProfileCard = Instance.new("Frame", SidebarPanel)
    ProfileCard.Name = "ProfileCard"
    ProfileCard.Size = UDim2.new(1, -10, 0, 38)
    ProfileCard.Position = UDim2.new(0, 5, 1, -43)
    ProfileCard.BackgroundColor3 = Theme.GlassCard
    ProfileCard.BorderSizePixel = 0
    ProfileCard.ZIndex = 12
    Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 9)
    MakeStroke(ProfileCard, Theme.Border, 1, 0)

    local ProfileAvatar = Instance.new("TextLabel", ProfileCard)
    ProfileAvatar.Size = UDim2.new(0, 24, 0, 24)
    ProfileAvatar.Position = UDim2.new(0, 7, 0.5, -12)
    ProfileAvatar.BackgroundColor3 = Theme.Text
    ProfileAvatar.Text = "F"
    ProfileAvatar.TextSize = 13
    ProfileAvatar.TextColor3 = Theme.GlassBg
    ProfileAvatar.ZIndex = 13
    Instance.new("UICorner", ProfileAvatar).CornerRadius = UDim.new(0, 7)
    SetFont(ProfileAvatar, true)

    local ProfileName = Instance.new("TextLabel", ProfileCard)
    ProfileName.Size = UDim2.new(1, -40, 0, 15)
    ProfileName.Position = UDim2.new(0, 36, 0, 4)
    ProfileName.BackgroundTransparency = 1
    ProfileName.Text = lp.DisplayName or lp.Name
    ProfileName.TextSize = 11
    ProfileName.TextColor3 = Theme.Text
    ProfileName.TextXAlignment = Enum.TextXAlignment.Left
    ProfileName.TextTruncate = Enum.TextTruncate.AtEnd
    ProfileName.ZIndex = 13
    SetFont(ProfileName, true)

    local ProfileSub = Instance.new("TextLabel", ProfileCard)
    ProfileSub.Size = UDim2.new(1, -40, 0, 14)
    ProfileSub.Position = UDim2.new(0, 36, 0, 19)
    ProfileSub.BackgroundTransparency = 1
    ProfileSub.Text = "@" .. lp.Name
    ProfileSub.TextSize = 10
    ProfileSub.TextColor3 = Theme.Muted
    ProfileSub.TextXAlignment = Enum.TextXAlignment.Left
    ProfileSub.TextTruncate = Enum.TextTruncate.AtEnd
    ProfileSub.ZIndex = 13
    SetFont(ProfileSub, false)
end

local ContentPanel = Instance.new("Frame", MainFrame)
ContentPanel.Name = "ContentPanel"
ContentPanel.Size = UDim2.new(1, -(152 + PanelGap), 1, 0)
ContentPanel.Position = UDim2.new(0, 152 + PanelGap, 0, 0)
ContentPanel.BackgroundColor3 = Theme.PanelBg
ContentPanel.BorderSizePixel = 0
ContentPanel.Active = true
ContentPanel.ClipsDescendants = false
ContentPanel.ZIndex = 11
ContentPanel.ClipsDescendants = false
Instance.new("UICorner", ContentPanel).CornerRadius = UDim.new(0, 12)
MakeStroke(ContentPanel, Theme.Border, 1.4, 0)
AddGradientGlow(ContentPanel, 1.5, 12, false, 0.75)

local TopBar = Instance.new("Frame", ContentPanel)
TopBar.Size = UDim2.new(1, 0, 0, 44)
TopBar.BackgroundTransparency = 1
TopBar.Active = true
TopBar.ZIndex = 12
MakeDraggable(MainFrame, TopBar)
MakeDraggable(MainFrame, SideBrand)

do
    local HeaderDot = Instance.new("Frame", TopBar)
    HeaderDot.Size = UDim2.new(0, 6, 0, 6)
    HeaderDot.Position = UDim2.new(0, 12, 0.5, -3)
    HeaderDot.BackgroundColor3 = Theme.Text
    HeaderDot.BorderSizePixel = 0
    HeaderDot.ZIndex = 13
    Instance.new("UICorner", HeaderDot).CornerRadius = UDim.new(1, 0)

    local HeaderDivider = Instance.new("Frame", ContentPanel)
    HeaderDivider.Size = UDim2.new(1, -20, 0, 1)
    HeaderDivider.Position = UDim2.new(0, 10, 0, 44)
    HeaderDivider.BackgroundColor3 = Theme.Border
    HeaderDivider.BorderSizePixel = 0
    HeaderDivider.ZIndex = 12
end

local TopTitle = Instance.new("TextLabel", TopBar)
TopTitle.Size = UDim2.new(1, -210, 1, 0)
TopTitle.Position = UDim2.new(0, 24, 0, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Text = "CÀY"
TopTitle.TextSize = 15
TopTitle.TextColor3 = Theme.Text
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.TextTruncate = Enum.TextTruncate.AtEnd
TopTitle.ZIndex = 13
SetFont(TopTitle, true)

local StatusPill = Instance.new("TextLabel", TopBar)
StatusPill.Size = UDim2.new(0, 174, 0, 24)
StatusPill.Position = UDim2.new(1, -184, 0.5, -12)
StatusPill.BackgroundColor3 = Theme.GlassCard
StatusPill.Text = "Sẵn sàng"
StatusPill.TextSize = 11
StatusPill.TextColor3 = Theme.Muted
StatusPill.TextTruncate = Enum.TextTruncate.AtEnd
StatusPill.ZIndex = 13
SetFont(StatusPill, false)
Instance.new("UICorner", StatusPill).CornerRadius = UDim.new(1, 0)
MakeStroke(StatusPill, Theme.Border, 1, 0)
do
    local spPad = Instance.new("UIPadding", StatusPill)
    spPad.PaddingLeft = UDim.new(0, 8)
    spPad.PaddingRight = UDim.new(0, 8)
end

local PageContainer = Instance.new("Frame", ContentPanel)
PageContainer.Size = UDim2.new(1, -16, 1, -54)
PageContainer.Position = UDim2.new(0, 8, 0, 48)
PageContainer.BackgroundTransparency = 1
PageContainer.ZIndex = 12

-- Resize Handle (keeps State.CustomSize cleanly)
do
    local ResizeHandle = Instance.new("TextButton", ContentPanel)
    ResizeHandle.Name = "ResizeHandle"
    ResizeHandle.Size = UDim2.new(0, 18, 0, 18)
    ResizeHandle.Position = UDim2.new(1, -20, 1, -20)
    ResizeHandle.BackgroundColor3 = Theme.CardHover
    ResizeHandle.Text = "◢"
    ResizeHandle.TextSize = 10
    ResizeHandle.TextColor3 = Theme.Muted
    ResizeHandle.AutoButtonColor = false
    ResizeHandle.ZIndex = 25
    Instance.new("UICorner", ResizeHandle).CornerRadius = UDim.new(0, 5)
    MakeStroke(ResizeHandle, Theme.Border, 1, 0)
    SetFont(ResizeHandle, true)

    local resizing, resizeInput, resizeStart, startSize, resizeEndConn = false, nil, nil, nil, nil
    local function stopResize()
        resizing = false
        resizeInput = nil
        if resizeEndConn then resizeEndConn:Disconnect(); resizeEndConn = nil end
    end

    TrackConn(ResizeHandle.InputBegan:Connect(function(input)
        if resizing then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType ==
Enum.UserInputType.Touch then
            resizing = true
            resizeInput = input
            resizeStart = input.Position
            startSize = MainFrame.AbsoluteSize
            if resizeEndConn then resizeEndConn:Disconnect() end
            resizeEndConn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then stopResize() end
            end)
        end
    end))

    TrackConn(UserInputService.InputChanged:Connect(function(input)
        if not resizing or not resizeStart or not startSize then return end
        local matches = (input == resizeInput)
            or (resizeInput and resizeInput.UserInputType == Enum.UserInputType.MouseButton1
and input.UserInputType == Enum.UserInputType.MouseMovement)
        if not matches then return end

        local delta = input.Position - resizeStart
        local cam = Workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local absPos = MainFrame.AbsolutePosition
        local maxW = math.max(340, vp.X - absPos.X - 6)
        local maxH = math.max(250, vp.Y - absPos.Y - 6)
        local newW = math.floor(math.clamp(startSize.X + delta.X, 340, maxW))
        local newH = math.floor(math.clamp(startSize.Y + delta.Y, 250, maxH))
        local sz = UDim2.new(0, newW, 0, newH)
        MainFrame.Size = sz
        State.CustomSize = sz
    end))

    TrackConn(UserInputService.InputEnded:Connect(function(input)
        if resizing and input == resizeInput then stopResize() end
    end))
end

local menuAnimToken = 0
local function SetMenuOpen(openState)
    menuAnimToken = menuAnimToken + 1
    local myToken = menuAnimToken
    State.MenuOpen = openState
    local _, defaultSize = getTargetMenuMetrics()
    local targetSize = State.CustomSize or defaultSize
    if State.MenuOpen then
        MainFrame.Size = targetSize
        MainFrame.Visible = true
        MainUIScale.Scale = 0.84
        TweenService:Create(MainUIScale, UIAnimBounce, { Scale = 1.0 }):Play()
        local tSc = EnsureUIScale(ToggleBtn)
        tSc.Scale = 0.88
        TweenService:Create(tSc, UIAnimBounce, { Scale = 1.0 }):Play()
    else
        local tw = TweenService:Create(MainUIScale, UIAnimFast, { Scale = 0.84 })
        tw:Play()
        tw.Completed:Connect(function()
            if myToken == menuAnimToken and not State.MenuOpen then
                MainFrame.Visible = false
            end
        end)
        local tSc = EnsureUIScale(ToggleBtn)
        tSc.Scale = 0.90
        TweenService:Create(tSc, UIAnimBounce, { Scale = 1.0 }):Play()
    end
end

ToggleBtn.Activated:Connect(function()
    if toggleJustDragged then toggleJustDragged = false; return end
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
        return mPos.X >= p.X and mPos.X <= (p.X + s.X) and mPos.Y >= p.Y and mPos.Y <= (p.Y
+ s.Y)
    end
    return inside(MainFrame) or inside(ToggleBtn)
end

-- UI Component Builders
local function AddLeftBadge(card, glyph)
    local badge = Instance.new("Frame", card)
    badge.Size = UDim2.new(0, 24, 0, 24)
    badge.Position = UDim2.new(0, 8, 0.5, -12)
    badge.BackgroundColor3 = Color3.fromRGB(34, 34, 41)
    badge.BorderSizePixel = 0
    badge.ZIndex = card.ZIndex + 1
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 7)
    MakeStroke(badge, Theme.Border, 1, 0)

    local gLbl = Instance.new("TextLabel", badge)
    gLbl.Size = UDim2.new(1, 0, 1, 0)
    gLbl.BackgroundTransparency = 1
    gLbl.Text = glyph or "F"
    gLbl.TextSize = 11
    gLbl.TextColor3 = Theme.Text
    gLbl.ZIndex = badge.ZIndex + 1
    SetFont(gLbl, true)
    return badge
end

local Pages, TabButtons, TabDots = {}, {}, {}

local function CreateTab(name, trKey)
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, -2, 0, 30)
    btn.BackgroundColor3 = Theme.CardHover
    btn.BackgroundTransparency = 1
    btn.Text = "  " .. (trKey and tr(trKey, name) or name)
    btn.TextSize = 11.5
    btn.TextColor3 = Theme.Muted
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    btn.AutoButtonColor = false
    btn.ZIndex = 13
    SetFont(btn, true)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local bStroke = MakeStroke(btn, Theme.Border, 1, 1)

    local dot = Instance.new("Frame", btn)
    dot.Size = UDim2.new(0, 5, 0, 5)
    dot.Position = UDim2.new(1, -11, 0.5, -2)
    dot.BackgroundColor3 = Theme.Text
    dot.BackgroundTransparency = 1
    dot.BorderSizePixel = 0
    dot.ZIndex = 14
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    if trKey then table.insert(UIRegistry.Tabs, { btn = btn, key = trKey, fallback = name }) end

    local page = Instance.new("ScrollingFrame", PageContainer)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = Theme.BorderStrong
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.ZIndex = 13

    local list = Instance.new("UIListLayout", page)
    list.Padding = UDim.new(0, 6)
    list.SortOrder = Enum.SortOrder.LayoutOrder

    local pad = Instance.new("UIPadding", page)
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 26)
    pad.PaddingRight = UDim.new(0, 4)

    BindButtonAnim(btn)
    btn.Activated:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        for tabKey, b in pairs(TabButtons) do
            TweenService:Create(b, UIAnimFast, { BackgroundTransparency = 1, TextColor3 =
Theme.Muted }):Play()
            local bs = b:FindFirstChildOfClass("UIStroke")
            if bs then TweenService:Create(bs, UIAnimFast, { Transparency = 1 }):Play() end
            local dt = TabDots[tabKey]
            if dt then TweenService:Create(dt, UIAnimFast, { BackgroundTransparency = 1 }):Play()
end
        end
        page.Visible = true
        ActiveTabTitle = trKey and tr(trKey, name) or name
        TopTitle.Text = ActiveTabTitle
        local pScale = EnsureUIScale(page)
        pScale.Scale = 0.98
        TweenService:Create(pScale, UIAnimSmooth, { Scale = 1.0 }):Play()
        TweenService:Create(btn, UIAnimFast, { BackgroundTransparency = 0, TextColor3 =
Theme.Text }):Play()
        TweenService:Create(bStroke, UIAnimFast, { Transparency = 0 }):Play()
        TweenService:Create(dot, UIAnimFast, { BackgroundTransparency = 0 }):Play()
    end)

    Pages[name] = page
    TabButtons[name] = btn
    TabDots[name] = dot
    return page
end

local function AddSection(page, title, trKey)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, -2, 0, 22)
    row.BackgroundTransparency = 1
    row.ZIndex = 13

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -8, 1, 0)
    lbl.Position = UDim2.new(0, 4, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = trKey and tr(trKey, title) or title
    lbl.TextSize = 10.5
    lbl.TextColor3 = Theme.Muted
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 14
    SetFont(lbl, true)

    local line = Instance.new("Frame", row)
    line.Size = UDim2.new(1, -8, 0, 1)
    line.Position = UDim2.new(0, 4, 1, -1)
    line.BackgroundColor3 = Theme.Border
    line.BackgroundTransparency = 0.35
    line.BorderSizePixel = 0
    line.ZIndex = 13

    if trKey then
        table.insert(UIRegistry.Sections, { lbl = lbl, key = trKey, fallback = title })
    end
end

local function AddToggle(page, title, initOn, callback, trKey, stateGetter)
    local card = Instance.new("Frame", page)
    card.Size = UDim2.new(1, -2, 0, 42)
    card.BackgroundColor3 = Theme.GlassCard
    card.BorderSizePixel = 0
    card.ZIndex = 13
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    local st = MakeStroke(card, initOn and Theme.BorderStrong or Theme.Border, 1, 0)

    AddLeftBadge(card, "•")

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -88, 1, 0)
    lbl.Position = UDim2.new(0, 38, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = trKey and tr(trKey, title) or title
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 14
    SetFont(lbl, true)

    local sw = Instance.new("TextButton", card)
    sw.Size = UDim2.new(0, 38, 0, 19)
    sw.Position = UDim2.new(1, -46, 0.5, -9)
    sw.BackgroundColor3 = initOn and Theme.Text or Color3.fromRGB(36, 36, 42)
    sw.Text = ""
    sw.AutoButtonColor = false
    sw.ZIndex = 14
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)
    MakeStroke(sw, initOn and Theme.Text or Theme.BorderStrong, 1, initOn and 0 or 0.3)

    local knob = Instance.new("Frame", sw)
    knob.Size = UDim2.new(0, 13, 0, 13)
    knob.Position = initOn and UDim2.new(1, -16, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
    knob.BackgroundColor3 = initOn and Theme.GlassBg or Theme.Muted
    knob.BorderSizePixel = 0
    knob.ZIndex = 15
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local on = initOn
    local function setVisual(newState)
        on = newState
        TweenService:Create(sw, UIAnimFast, {
            BackgroundColor3 = on and Theme.Text or Color3.fromRGB(36, 36, 42)
        }):Play()
        TweenService:Create(knob, UIAnimFast, {
            Position = on and UDim2.new(1, -16, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
            BackgroundColor3 = on and Theme.GlassBg or Theme.Muted
        }):Play()
        TweenService:Create(st, UIAnimFast, {
            Color = on and Theme.BorderStrong or Theme.Border
        }):Play()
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
    local card = Instance.new("Frame", page)
    card.Size = UDim2.new(1, -2, 0, 40)
    card.BackgroundColor3 = Theme.GlassCard
    card.BorderSizePixel = 0
    card.ZIndex = 13
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    MakeStroke(card, Theme.Border, 1, 0)

    AddLeftBadge(card, "▸")

    local b = Instance.new("TextButton", card)
    b.Size = UDim2.new(1, -84, 1, 0)
    b.Position = UDim2.new(0, 38, 0, 0)
    b.BackgroundTransparency = 1
    b.Text = trKey and tr(trKey, title) or title
    b.TextSize = 12
    b.TextColor3 = Theme.Text
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.AutoButtonColor = false
    b.ZIndex = 14
    SetFont(b, true)

    local pill = Instance.new("TextLabel", card)
    pill.Size = UDim2.new(0, 36, 0, 22)
    pill.Position = UDim2.new(1, -44, 0.5, -11)
    pill.BackgroundColor3 = Theme.CardHover
    pill.Text = "RUN"
    pill.TextSize = 10
    pill.TextColor3 = Theme.Text
    pill.ZIndex = 14
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 6)
    MakeStroke(pill, Theme.Border, 1, 0)
    SetFont(pill, true)

    BindButtonAnim(b)
    b.Activated:Connect(function()
        PulseCardAnim(card)
        callback()
    end)
    if trKey then table.insert(UIRegistry.Buttons, { btn = b, key = trKey, fallback = title }) end
    return b
end

local function AddStepper(page, title, initVal, step, minV, maxV, unit, callback, trKey, stateGetter)
    local card = Instance.new("Frame", page)
    card.Size = UDim2.new(1, -2, 0, 48)
    card.BackgroundColor3 = Theme.GlassCard
    card.BorderSizePixel = 0
    card.ZIndex = 13
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    MakeStroke(card, Theme.Border, 1, 0)

    AddLeftBadge(card, "±")

    local val = math.clamp(initVal, minV, maxV)
    local function getTitle()
        return trKey and tr(trKey, title) or title
    end

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -106, 0, 18)
    lbl.Position = UDim2.new(0, 38, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = getTitle()
    lbl.TextSize = 12
    lbl.TextColor3 = Theme.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 14
    SetFont(lbl, true)

    local valLbl = Instance.new("TextLabel", card)
    valLbl.Size = UDim2.new(1, -106, 0, 16)
    valLbl.Position = UDim2.new(0, 38, 0, 25)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(val) .. (unit ~= "" and (" " .. unit) or "")
    valLbl.TextSize = 11
    valLbl.TextColor3 = Theme.Muted
    valLbl.TextXAlignment = Enum.TextXAlignment.Left
    valLbl.TextTruncate = Enum.TextTruncate.AtEnd
    valLbl.ZIndex = 14
    SetFont(valLbl, false)

    local function setVisual(newVal)
        val = math.clamp(newVal, minV, maxV)
        lbl.Text = getTitle()
        valLbl.Text = tostring(val) .. (unit ~= "" and (" " .. unit) or "")
    end

    local function mk(txt, xOff, d)
        local b = Instance.new("TextButton", card)
        b.Size = UDim2.new(0, 26, 0, 24)
        b.Position = UDim2.new(1, xOff, 0.5, -12)
        b.BackgroundColor3 = Theme.CardHover
        b.Text = txt
        b.TextSize = 14
        b.TextColor3 = Theme.Text
        b.AutoButtonColor = false
        b.ZIndex = 14
        SetFont(b, true)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        MakeStroke(b, Theme.Border, 1, 0)
        BindButtonAnim(b)
        b.Activated:Connect(function()
            setVisual(val + d)
            callback(val)
        end)
    end
    mk("-", -62, -step)
    mk("+", -32, step)

    table.insert(UIRegistry.Steppers, {
        lbl = lbl,
        valLbl = valLbl,
        key = trKey,
        fallback = title,
        unit = unit,
        setVisual = setVisual,
        getter = stateGetter
    })
end

local function AddCollapsibleDropdown(page, headerText, getItemsFunc, getLabel, onSelect,
trKey, labelGetter)
    local wrap = Instance.new("Frame", page)
    wrap.Size = UDim2.new(1, -2, 0, 42)
    wrap.BackgroundColor3 = Theme.GlassCard
    wrap.BorderSizePixel = 0
    wrap.ClipsDescendants = true
    wrap.ZIndex = 13
    Instance.new("UICorner", wrap).CornerRadius = UDim.new(0, 10)
    MakeStroke(wrap, Theme.Border, 1, 0)

    local badge = Instance.new("Frame", wrap)
    badge.Size = UDim2.new(0, 24, 0, 24)
    badge.Position = UDim2.new(0, 8, 0, 9)
    badge.BackgroundColor3 = Color3.fromRGB(34, 34, 41)
    badge.BorderSizePixel = 0
    badge.ZIndex = 14
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 7)
    MakeStroke(badge, Theme.Border, 1, 0)

    local bGlyph = Instance.new("TextLabel", badge)
    bGlyph.Size = UDim2.new(1, 0, 1, 0)
    bGlyph.BackgroundTransparency = 1
    bGlyph.Text = "≡"
    bGlyph.TextSize = 12
    bGlyph.TextColor3 = Theme.Text
    bGlyph.ZIndex = 15
    SetFont(bGlyph, true)

    local items = getItemsFunc()
    local currentLabel = (labelGetter and labelGetter()) or (items[1] and getLabel(items[1]) or
"Trống")

    local function getHdr()
        return trKey and tr(trKey, headerText) or headerText
    end

    local hdrBtn = Instance.new("TextButton", wrap)
    hdrBtn.Size = UDim2.new(1, -46, 0, 42)
    hdrBtn.Position = UDim2.new(0, 38, 0, 0)
    hdrBtn.BackgroundTransparency = 1
    hdrBtn.Text = getHdr() .. ": " .. currentLabel .. "  ▾"
    hdrBtn.TextSize = 11.5
    hdrBtn.TextColor3 = Theme.Text
    hdrBtn.TextXAlignment = Enum.TextXAlignment.Left
    hdrBtn.TextTruncate = Enum.TextTruncate.AtEnd
    hdrBtn.AutoButtonColor = false
    hdrBtn.ZIndex = 14
    SetFont(hdrBtn, true)

    local container = Instance.new("ScrollingFrame", wrap)
    container.Size = UDim2.new(1, -14, 0, 120)
    container.Position = UDim2.new(0, 7, 0, 44)
    container.BackgroundTransparency = 1
    container.BorderSizePixel = 0
    container.ScrollBarThickness = 2
    container.ScrollBarImageColor3 = Theme.BorderStrong
    container.AutomaticCanvasSize = Enum.AutomaticSize.Y
    container.CanvasSize = UDim2.new(0, 0, 0, 0)
    container.ZIndex = 14
    Instance.new("UIListLayout", container).Padding = UDim.new(0, 4)

    local open = false
    local expandedH = 160

    local function setOpen(state)
        open = state
        hdrBtn.Text = getHdr() .. ": " .. currentLabel .. (open and "  ▴" or "  ▾")
        TweenService:Create(wrap, open and UIAnimSmooth or UIAnimFast, {
            Size = UDim2.new(1, -2, 0, open and expandedH or 42)
        }):Play()
    end

    table.insert(UIRegistry.Dropdowns, {
        refresh = function()
            if labelGetter then
                local v = labelGetter()
                if v and v ~= "" then currentLabel = v end
            end
            hdrBtn.Text = getHdr() .. ": " .. currentLabel .. (open and "  ▴" or "  ▾")
        end
    })

    local function rebuildList()
        for _, ch in ipairs(container:GetChildren()) do
            if ch:IsA("TextButton") then ch:Destroy() end
        end
        local list = getItemsFunc()
        local listH = math.min(math.max(30, #list * 32), 140)
        container.ScrollingEnabled = (#list > 4)
        expandedH = 50 + listH
        container.Size = UDim2.new(1, -14, 0, listH)
        for _, item in ipairs(list) do
            local lblText = getLabel(item)
            local isSel = (lblText == currentLabel)
            local b = Instance.new("TextButton", container)
            b.Size = UDim2.new(1, -4, 0, 28)
            b.BackgroundColor3 = isSel and Theme.Text or Theme.CardHover
            b.Text = "  " .. lblText
            b.TextSize = 11.5
            b.TextColor3 = isSel and Theme.GlassBg or Theme.Text
            b.TextXAlignment = Enum.TextXAlignment.Left
            b.TextTruncate = Enum.TextTruncate.AtEnd
            b.AutoButtonColor = false
            b.Active = true
            b.ZIndex = 15
            SetFont(b, isSel)
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
            MakeStroke(b, isSel and Theme.Text or Theme.Border, 1, 0)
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
    local lbl = Instance.new("TextLabel", page)
    lbl.Size = UDim2.new(1, -2, 0, 36)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundColor3 = Theme.GlassCard
    lbl.Text = initialText
    lbl.TextSize = 11.5
    lbl.TextColor3 = Theme.Muted
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.ZIndex = 13
    SetFont(lbl, false)
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 10)
    MakeStroke(lbl, Theme.Border, 1, 0)
    local pad = Instance.new("UIPadding", lbl)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    return lbl
end


local function ApplyTabLockOverlay(page, titleText, subText)
    -- Disable scrolling & hide underlying controls behind a clean frosted lock screen
    page.ScrollingEnabled = false
    for _, ch in ipairs(page:GetChildren()) do
        if ch:IsA("GuiObject") then
            ch.Visible = false
        end
    end
    local lockFrame = Instance.new("Frame", page)
    lockFrame.Name = "FrostTabLock"
    lockFrame.Size = UDim2.new(1, -2, 0, 220)
    lockFrame.BackgroundColor3 = Theme.GlassCard
    lockFrame.BackgroundTransparency = 0.06
    lockFrame.BorderSizePixel = 0
    lockFrame.ZIndex = 20
    Instance.new("UICorner", lockFrame).CornerRadius = UDim.new(0, 12)
    MakeStroke(lockFrame, Theme.BorderStrong, 1.2, 0.25)

    local iconBg = Instance.new("Frame", lockFrame)
    iconBg.AnchorPoint = Vector2.new(0.5, 0.5)
    iconBg.Position = UDim2.new(0.5, 0, 0, 74)
    iconBg.Size = UDim2.new(0, 48, 0, 48)
    iconBg.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
    iconBg.BorderSizePixel = 0
    iconBg.ZIndex = 21
    Instance.new("UICorner", iconBg).CornerRadius = UDim.new(1, 0)
    MakeStroke(iconBg, Color3.fromRGB(90, 175, 255), 1.4, 0.25)

    local iconLbl = Instance.new("TextLabel", iconBg)
    iconLbl.Size = UDim2.new(1, 0, 1, 0)
    iconLbl.BackgroundTransparency = 1
    iconLbl.Text = "🔒"
    iconLbl.TextSize = 22
    iconLbl.TextColor3 = Theme.Text
    iconLbl.ZIndex = 22
    SetFont(iconLbl, true)

    local tLbl = Instance.new("TextLabel", lockFrame)
    tLbl.Size = UDim2.new(1, -24, 0, 24)
    tLbl.Position = UDim2.new(0, 12, 0, 114)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = titleText or "ĐANG KHOÁ / CHƯA MỞ"
    tLbl.TextSize = 14
    tLbl.TextColor3 = Theme.Text
    tLbl.TextXAlignment = Enum.TextXAlignment.Center
    tLbl.ZIndex = 21
    SetFont(tLbl, true)

    local sLbl = Instance.new("TextLabel", lockFrame)
    sLbl.Size = UDim2.new(1, -36, 0, 42)
    sLbl.Position = UDim2.new(0, 18, 0, 142)
    sLbl.BackgroundTransparency = 1
    sLbl.Text = subText or "Tính năng này hiện chưa mở khoá. Vui lòng quay lại ở bản cập nhật sau."
    sLbl.TextSize = 11.5
    sLbl.TextColor3 = Theme.Muted
    sLbl.TextWrapped = true
    sLbl.TextXAlignment = Enum.TextXAlignment.Center
    sLbl.TextYAlignment = Enum.TextYAlignment.Top
    sLbl.ZIndex = 21
    SetFont(sLbl, false)
    return lockFrame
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
local TabInfo    = CreateTab("INFO", "tab_info")

Pages["CÀY"].Visible = true
TabButtons["CÀY"].BackgroundTransparency = 0
TabButtons["CÀY"].TextColor3 = Theme.Text
if TabButtons["CÀY"]:FindFirstChildOfClass("UIStroke") then
    TabButtons["CÀY"]:FindFirstChildOfClass("UIStroke").Transparency = 0
end
if TabDots["CÀY"] then TabDots["CÀY"].BackgroundTransparency = 0 end

-- Skill Cooldown Bypass
local zeroSkillCooldowns
do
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
                if low == "getcooldown" or low == "geteffectivecooldown" or low == "setcooldown" or
low == "startcooldownafteraction" or low == "getpcd" then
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

    zeroSkillCooldowns = function()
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
        if not ok then StatusPill.Text = "NoCD bỏ qua lỗi tạm" end
    end
end

-- Level / Stage / Quest / Travel Helpers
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

local QuestHelper = {}
do
    local questCatalog = nil
    local questCatalogScanned = false

    local function stringifyValue(val, depth)
        depth = depth or 0
        if val == nil then return "nil" end
        local t = type(val)
        if t ~= "table" then return tostring(val) end
        if depth >= 2 then return "{...}" end
        local okJ, js = pcall(HttpService.JSONEncode, HttpService, val)
        if okJ and type(js) == "string" and js ~= "" then return js end
        local parts = {}
        for k, v in pairs(val) do
            table.insert(parts, tostring(k) .. "=" .. stringifyValue(v, depth + 1))
            if #parts >= 6 then break end
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end

    function QuestHelper.PackToString(resPack)
        local parts = {}
        for i = 2, (resPack.n or #resPack) do
            table.insert(parts, stringifyValue(resPack[i], 0))
        end
        return (#parts > 0) and table.concat(parts, " | ") or "nil"
    end

    function QuestHelper.IsLevelTooLowText(txt)
        local low = string.lower(tostring(txt or ""))
        if string.find(low, "leveltoolow", 1, true)
            or string.find(low, "level too low", 1, true)
            or string.find(low, "too low", 1, true)
            or string.find(low, "need level", 1, true)
            or string.find(low, "required level", 1, true)
            or string.find(low, "min level", 1, true)
            or string.find(low, "không đủ cấp", 1, true)
            or string.find(low, "chưa đủ cấp", 1, true)
            or string.find(low, "chưa đủ level", 1, true) then
            return true
        end
        return false
    end

    function QuestHelper.IsSuccessText(txt)
        local low = string.lower(tostring(txt or ""))
        return low == "true"
            or string.find(low, "success", 1, true) ~= nil
            or string.find(low, "started", 1, true) ~= nil
            or string.find(low, "accepted", 1, true) ~= nil
    end

    local function extractQuestEntryInfo(entry, idx)
        if type(entry) ~= "table" then return nil end
        local lvReq = tonumber(entry.LevelReq or entry.Level or entry.MinLevel or entry.MinLv or entry.RequiredLevel or entry.ReqLevel)
        local targetName = entry.Name or entry.Target or entry.Mob or entry.Enemy or entry.QuestName
        if type(targetName) == "table" then
            for k, _ in pairs(targetName) do
                targetName = tostring(k)
                break
            end
        end
        if not targetName and not lvReq then return nil end
        return {
            n = tonumber(entry.Number or entry.Index or idx) or idx,
            mob = tostring(targetName or ""),
            minLv = lvReq or 0
        }
    end

    function QuestHelper.GetCatalog(force)
        if questCatalogScanned and not force then return questCatalog end
        questCatalogScanned = true
        local catalog = {}
        local roots = {
            ReplicatedStorage:FindFirstChild("Modules"),
            ReplicatedStorage:FindFirstChild("Quests"),
            ReplicatedStorage:FindFirstChild("Data"),
            ReplicatedStorage
        }
        local seenMod = {}
        for _, root in ipairs(roots) do
            if root then
                local objs = (root == ReplicatedStorage) and root:GetChildren() or root:GetDescendants()
                for _, obj in ipairs(objs) do
                    if obj:IsA("ModuleScript") and not seenMod[obj] and string.find(string.lower(obj.Name), "quest", 1, true) then
                        seenMod[obj] = true
                        local ok, mod = pcall(require, obj)
                        if ok and type(mod) == "table" then
                            local src = (type(mod.Quests) == "table" and mod.Quests) or mod
                            for tblName, tblVal in pairs(src) do
                                if type(tblName) == "string" and type(tblVal) == "table" then
                                    local entries = {}
                                    for k, v in pairs(tblVal) do
                                        local info = extractQuestEntryInfo(v, tonumber(k) or 1)
                                        if info then
                                            info.t = tblName
                                            table.insert(entries, info)
                                        end
                                    end
                                    if #entries > 0 then
                                        table.sort(entries, function(a, b) return (a.n or 0) < (b.n or 0) end)
                                        catalog[tblName] = entries
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        questCatalog = catalog
        return catalog
    end

    function QuestHelper.GetNpcQuestHint(npcModel)
        if not npcModel then return nil end
        for _, attrName in ipairs({ "Table", "QuestTable", "Quest", "QuestName" }) do
            local v = npcModel:GetAttribute(attrName)
            if type(v) == "string" and v ~= "" then return v end
        end
        for _, ch in ipairs(npcModel:GetDescendants()) do
            if ch:IsA("StringValue") and ch.Value ~= "" then
                local ln = string.lower(ch.Name)
                if string.find(ln, "quest", 1, true) or ln == "table" then
                    return ch.Value
                end
            end
        end
        return nil
    end

    function QuestHelper.ResolveStageForLevel(baseStage, curLv, npcModel, blockedMap)
        local catalog = QuestHelper.GetCatalog(false)
        local hintTbl = QuestHelper.GetNpcQuestHint(npcModel)
        local matchedTableName = nil

        if hintTbl and catalog[hintTbl] then
            matchedTableName = hintTbl
        elseif catalog[baseStage.t] then
            matchedTableName = baseStage.t
        else
            local mobLow = string.lower(tostring(baseStage.mob or ""))
            local tLow = string.lower(tostring(baseStage.t or ""))
            for tblName, entries in pairs(catalog) do
                local tl = string.lower(tblName)
                if string.find(tl, tLow, 1, true) or (string.find(mobLow, "desert", 1, true) and (string.find(tl, "desert", 1, true) or string.find(tl, "sand", 1, true))) then
                    matchedTableName = tblName
                    break
                end
                for _, e in ipairs(entries) do
                    if mobLow ~= "" and string.find(string.lower(e.mob), mobLow, 1, true) then
                        matchedTableName = tblName
                        break
                    end
                end
                if matchedTableName then break end
            end
        end

        if matchedTableName and catalog[matchedTableName] then
            local best = nil
            for _, e in ipairs(catalog[matchedTableName]) do
                local qKey = matchedTableName .. "_" .. tostring(e.n)
                local blockedLv = blockedMap and blockedMap[qKey]
                if e.minLv <= curLv and (not blockedLv or curLv > blockedLv) then
                    if not best or e.minLv >= best.minLv then
                        best = {
                            minLv = e.minLv,
                            maxLv = baseStage.maxLv,
                            island = baseStage.island,
                            mob = (e.mob ~= "" and e.mob) or baseStage.mob,
                            t = matchedTableName,
                            n = e.n,
                            npc = baseStage.npc,
                            pos = baseStage.pos
                        }
                    end
                end
            end
            if best then return best end
        end

        return baseStage
    end

    function QuestHelper.BuildCandidates(stage, npcModel)
        local list, seen = {}, {}
        local function add(tName, nVal, mobName)
            if not tName or tName == "" then return end
            local key = tostring(tName) .. "#" .. tostring(nVal)
            if not seen[key] then
                seen[key] = true
                table.insert(list, { t = tName, n = nVal, mob = mobName or stage.mob })
            end
        end

        local hint = QuestHelper.GetNpcQuestHint(npcModel)
        if hint then add(hint, stage.n, stage.mob) end
        add(stage.t, stage.n, stage.mob)

        -- Desert fallback table aliases if server uses a non-default table name
        local mobLow = string.lower(tostring(stage.mob or ""))
        local tLow = string.lower(tostring(stage.t or ""))
        if string.find(tLow, "desert", 1, true) or string.find(mobLow, "desert", 1, true) then
            for _, alt in ipairs({ "DesertQuest", "DesertQuest1", "DesertQuest2", "Desert", "SandQuest" }) do
                add(alt, stage.n, stage.mob)
            end
        end

        -- Silent-false fallback: if higher quest (n > 1) fails without a LevelTooLow string, try n = 1 on same island
        if (tonumber(stage.n) or 1) > 1 then
            local lowerMob = stage.mob
            for _, s in ipairs(stages) do
                if s.t == stage.t and s.n == 1 then
                    lowerMob = s.mob
                    break
                end
            end
            if hint then add(hint, 1, lowerMob) end
            add(stage.t, 1, lowerMob)
            if string.find(tLow, "desert", 1, true) or string.find(mobLow, "desert", 1, true) then
                for _, alt in ipairs({ "DesertQuest", "DesertQuest1", "DesertQuest2", "Desert", "SandQuest" }) do
                    add(alt, 1, lowerMob)
                end
            end
        end
        return list
    end
end

local function hasQuest()
    local main = pg and pg:FindFirstChild("Main")
    local q = main and main:FindFirstChild("Quest")
    if q and q.Visible then
        local lbl = q:FindFirstChild("Container") and q.Container:FindFirstChild("QuestTitle") and
q.Container.QuestTitle:FindFirstChild("Title")
        if  lbl and lbl:IsA("TextLabel") and string.gsub(lbl.Text, "^%s*(.-)%s*$", "%1") ~= "" then
            return true
        end
        for _, d in ipairs(q:GetDescendants()) do
            if d:IsA("TextLabel") and d.Visible then
                local txt = string.gsub(d.Text or "", "^%s*(.-)%s*$", "%1")
                if txt ~= "" and string.find(txt, "%d+%s*/%s*%d+") then
                    return true
                end
            end
        end
    end
    for _, g in ipairs(pg:GetChildren()) do
        if g:IsA("ScreenGui") and g ~= ScreenGui and g.Enabled then
            local gl = string.lower(g.Name)
            if string.find(gl, "quest", 1, true) then
                for _, d in ipairs(g:GetDescendants()) do
                    if d:IsA("TextLabel") and d.Visible and string.find(d.Text or "", "%d+%s*/%s*%d+") then
                        return true
                    end
                end
            end
        end
    end
    local qVal = lp:FindFirstChild("Quest") or (lp:FindFirstChild("Data") and lp.Data:FindFirstChild("Quest"))
    if qVal and qVal:IsA("StringValue") and string.gsub(qVal.Value, "^%s*(.-)%s*$", "%1") ~= "" then
        return true
    end
    return false
end

local function getQuestNpcModel(stage, fromPos)
    local refPos = fromPos or stage.pos
    local low = stage.npc and string.lower(stage.npc) or ""
    local containers = {
        Workspace:FindFirstChild("NPCs"),
        Workspace:FindFirstChild("QuestNPCs"),
        Workspace:FindFirstChild("Map"),
        Workspace
    }
    for idx, root in ipairs(containers) do
        if root then
            local items = (idx <= 2) and root:GetChildren() or root:GetDescendants()
            local bestM, bestR, bestDist = nil, nil, math.huge
            for _, m in ipairs(items) do
                if m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m) then
                    local ml = string.lower(m.Name)
                    local nameMatch = (low ~= "" and string.find(ml, low, 1, true) ~= nil)
                    if nameMatch then
                        local r = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head") or m.PrimaryPart
                        if r then
                            local d = (r.Position - refPos).Magnitude
                            if d < bestDist then bestDist, bestM, bestR = d, m, r end
                        end
                    end
                end
            end
            if bestM and bestR then
                return bestM, bestR.Position, bestR
            end
        end
    end
    return nil, stage.pos, nil
end

local function getQuestNpcPos(stage, fromPos)
    local _, pos = getQuestNpcModel(stage, fromPos)
    return pos
end

local function tryAcceptQuestFromGui(stage)
    if typeof(firesignal) ~= "function" then return false end
    local targetMobLow = string.lower(tostring(stage.mob or ""))
    local npcLow = string.lower(tostring(stage.npc or ""))
    local clickedAny = false

    local function collectLabelText(inst, includeSiblings)
        local buf = {}
        if inst:IsA("TextButton") and inst.Text and inst.Text ~= "" then
            table.insert(buf, inst.Text)
        end
        for _, ch in ipairs(inst:GetDescendants()) do
            if ch:IsA("TextLabel") and ch.Text and ch.Text ~= "" then
                table.insert(buf, ch.Text)
            end
        end
        if includeSiblings and inst.Parent then
            for _, sib in ipairs(inst.Parent:GetChildren()) do
                if sib ~= inst and sib:IsA("TextLabel") and sib.Text and sib.Text ~= "" then
                    table.insert(buf, sib.Text)
                end
            end
        end
        return string.lower(table.concat(buf, " "))
    end

    local function isQuestDialogScope(guiObj)
        local cur = guiObj
        while cur and cur ~= pg do
            local n = string.lower(cur.Name)
            if string.find(n, "quest", 1, true) or string.find(n, "dialog", 1, true)
                or string.find(n, "npc", 1, true) or string.find(n, "story", 1, true) then
                return true
            end
            cur = cur.Parent
        end
        return false
    end

    local function clickBtn(btn)
        pcall(firesignal, btn.Activated)
        pcall(firesignal, btn.MouseButton1Click)
        clickedAny = true
    end

    for _step = 1, 2 do
        local candidates = {}
        for _, g in ipairs(pg:GetChildren()) do
            if g:IsA("ScreenGui") and g ~= ScreenGui and g.Enabled then
                for _, d in ipairs(g:GetDescendants()) do
                    if d:IsA("GuiButton") and d.Visible then
                        local ownLow = collectLabelText(d, false)
                        local ctxLow = collectLabelText(d, true)
                        local inQuestScope = isQuestDialogScope(d)
                            or (targetMobLow ~= "" and string.find(ctxLow, targetMobLow, 1, true) ~= nil)
                            or (npcLow ~= "" and string.find(ctxLow, npcLow, 1, true) ~= nil)
                        if inQuestScope then
                            if targetMobLow ~= "" and string.find(ctxLow, targetMobLow, 1, true) then
                                table.insert(candidates, { btn = d, prio = (_step == 1) and 1 or 3 })
                            elseif string.find(ownLow, "accept", 1, true) or string.find(ownLow, "chấp nhận", 1, true)
                                or string.find(ownLow, "đồng ý", 1, true) or string.find(ownLow, "xác nhận", 1, true)
                                or string.find(ownLow, "confirm", 1, true) or string.find(ownLow, "nhận", 1, true)
                                or string.find(ownLow, "start", 1, true) then
                                table.insert(candidates, { btn = d, prio = (_step == 2) and 1 or 2 })
                            elseif stage.n == 2 and (ownLow == ">" or string.find(ownLow, "next", 1, true) or string.find(ownLow, "tiếp", 1, true)) then
                                table.insert(candidates, { btn = d, prio = 2 })
                            end
                        end
                    end
                end
            end
        end
        if #candidates == 0 then break end
        table.sort(candidates, function(a, b) return a.prio < b.prio end)
        clickBtn(candidates[1].btn)
        task.wait(0.18)
        if hasQuest() then break end
    end

    return clickedAny
end

local function getHighestQuestStageForIsland(lv)
    local stage = getStage(lv)
    if not stage then return stages[1] end
    local best = stage
    for _, s in ipairs(stages) do
        if s.t == stage.t and s.minLv <= lv and s.n >= best.n then
            best = s
        end
    end
    return best
end


-- Ship Fly Engine (integrated from fly.lua.txt + Auto Buy Boat helper)
local ShipFly = {
    enabled = false,
    active = nil,
    controls = nil,
    lastBuyTry = 0
}
do
    pcall(function()
        local pm = lp:WaitForChild("PlayerScripts", 2)
        if pm then
            pm = pm:WaitForChild("PlayerModule", 2)
            if pm then
                ShipFly.controls = require(pm):GetControls()
            end
        end
    end)

    local function restoreBoatCollide(s)
        for p, q in pairs(s.origCollide) do
            if p and p.Parent then pcall(function() p.CanCollide = q end) end
        end
        s.origCollide = {}
    end

    function ShipFly.Stop()
        local s = ShipFly.active
        if not s then return end
        ShipFly.active = nil
        restoreBoatCollide(s)
        if s.lv and s.lv.Parent then pcall(function() s.lv:Destroy() end) end
        if s.ao and s.ao.Parent then pcall(function() s.ao:Destroy() end) end
        if s.att and s.att.Parent then pcall(function() s.att:Destroy() end) end
        for p, q in pairs(s.origForces) do
            if p and p.Parent then pcall(function() p[q[1]] = q[2] end) end
        end
    end

    local function collectBoatForces(model)
        local t = {}
        for _, v in ipairs(model:GetDescendants()) do
            local p, q
            if v:IsA("BodyPosition") or v:IsA("BodyVelocity") then
                p, q = "MaxForce", Vector3.zero
            elseif v:IsA("BodyGyro") or v:IsA("BodyAngularVelocity") then
                p, q = "MaxTorque", Vector3.zero
            elseif v:IsA("BodyForce") or v:IsA("BodyThrust") then
                p, q = "Force", Vector3.zero
            elseif v:IsA("AlignPosition") or v:IsA("AlignOrientation") or v:IsA("LinearVelocity")
                or v:IsA("AngularVelocity") or v:IsA("VectorForce") then
                p, q = "Enabled", false
            end
            if p then t[v] = { p, v[p], q } end
        end
        return t
    end

    local function attachCurrentBoat()
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        local boats = Workspace:FindFirstChild("Boats")
        if not (seat and seat:IsA("VehicleSeat") and boats and seat:IsDescendantOf(boats)) then return nil end
        local model = seat
        while model.Parent ~= boats do model = model.Parent end
        local root = seat.AssemblyRootPart
        if not root or root.Anchored then return nil end
        if isnetworkowner and not isnetworkowner(root) then return nil end

        local origForces = collectBoatForces(model)
        local att = Instance.new("Attachment")
        att.Parent = root
        local lv = Instance.new("LinearVelocity")
        lv.Attachment0 = att
        lv.RelativeTo = Enum.ActuatorRelativeTo.World
        lv.MaxForce = math.huge
        lv.VectorVelocity = Vector3.zero
        lv.Parent = root
        local ao = Instance.new("AlignOrientation")
        ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
        ao.Attachment0 = att
        ao.MaxTorque = math.huge
        ao.Responsiveness = 15
        ao.CFrame = root.CFrame.Rotation
        ao.Parent = root

        ShipFly.active = {
            seat = seat,
            root = root,
            origForces = origForces,
            att = att,
            lv = lv,
            ao = ao,
            rotOffset = seat.CFrame:ToObjectSpace(root.CFrame).Rotation,
            origCollide = {},
            parts = {},
            lastPartScan = 0
        }
        return ShipFly.active
    end

    local function findNearestBoatSeat(fromPos)
        local boats = Workspace:FindFirstChild("Boats")
        if not boats then return nil end
        local bestSeat, bestDist = nil, math.huge
        for _, obj in ipairs(boats:GetDescendants()) do
            if obj:IsA("VehicleSeat") and not obj.Occupant then
                local d = (obj.Position - fromPos).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestSeat = obj
                end
            end
        end
        return bestSeat
    end

    function ShipFly.TryAutoBuyAndSit(hrp, hum)
        local now = os.clock()
        if hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
            return true
        end
        local existingSeat = findNearestBoatSeat(hrp.Position)
        if not existingSeat and (now - ShipFly.lastBuyTry >= 4.0) then
            ShipFly.lastBuyTry = now
            local remFolder = ReplicatedStorage:FindFirstChild("Remotes")
            local commF = remFolder and remFolder:FindFirstChild("CommF_")
            if commF and commF:IsA("RemoteFunction") then
                task.spawn(function()
                    for _, boatName in ipairs({ "Dinghy", "Sloop", "Sailboat", "Brigade" }) do
                        local ok = pcall(commF.InvokeServer, commF, "BuyBoat", boatName)
                        if ok then break end
                    end
                end)
            else
                -- Fallback scan for dedicated boat purchase remote
                for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
                    if (obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent"))
                        and string.find(string.lower(obj.Name), "boat", 1, true) then
                        task.spawn(function()
                            if obj:IsA("RemoteFunction") then
                                pcall(obj.InvokeServer, obj, "Dinghy")
                            else
                                pcall(obj.FireServer, obj, "Dinghy")
                            end
                        end)
                        break
                    end
                end
            end
            existingSeat = findNearestBoatSeat(hrp.Position)
        end
        if existingSeat and existingSeat.Parent then
            pcall(function()
                hrp.CFrame = existingSeat.CFrame + Vector3.new(0, 2, 0)
                existingSeat:Sit(hum)
            end)
            return hum.SeatPart == existingSeat
        end
        return false
    end

    TrackConn(RunService.Stepped:Connect(function()
        local wantsShipFly = (State.TravelMode == "Bay Thuyền (Ship Fly)")
            and (State.FarmEnabled or State.AutoFarmBoss
                or State.AutoFruit or State.FlyToIsland or State.FlyToPlayer
                or State.AutoChest or State.FlyToCandyNpc)
        ShipFly.enabled = wantsShipFly

        local s = ShipFly.active
        if not s then
            if ShipFly.enabled then attachCurrentBoat() end
            return
        end
        if not ShipFly.enabled then
            ShipFly.Stop()
            return
        end
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.SeatPart ~= s.seat or not s.root.Parent then
            ShipFly.Stop()
            return
        end
        for obj, info in pairs(s.origForces) do
            if obj and obj.Parent then obj[info[1]] = info[3] end
        end
        if os.clock() - s.lastPartScan > 0.5 then
            s.lastPartScan = os.clock()
            s.parts = s.root:GetConnectedParts(true)
            s.parts[#s.parts + 1] = s.root
        end
        for _, p in ipairs(s.parts) do
            if p and p.CanCollide then
                s.origCollide[p] = true
                p.CanCollide = false
            end
        end
        local steer, throttle = 0, 0
        if ShipFly.controls then
            local mv = ShipFly.controls:GetMoveVector()
            steer, throttle = mv.X, mv.Z
        else
            steer, throttle = s.seat.SteerFloat, -s.seat.ThrottleFloat
        end
        local camCF = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame or s.root.CFrame
        local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
        if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(camCF.UpVector.X, 0, camCF.UpVector.Z) end
        flatLook = flatLook.Unit
        local upDown = (UserInputService:IsKeyDown(Enum.KeyCode.E) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.Q) and 1 or 0)
        local moveDir = camCF.LookVector * -throttle + camCF.RightVector * steer + Vector3.yAxis * upDown
        if moveDir.Magnitude > 1 then moveDir = moveDir.Unit end
        local spd = math.clamp(tonumber(State.FlySpeed) or 150, 80, 400)
        s.lv.VectorVelocity = moveDir * spd
        s.ao.CFrame = CFrame.lookAt(Vector3.zero, flatLook) * s.rotOffset
    end))
end

local function tpTo(hrp, goalPos, _lookDown, dt)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero

    local curInFish, goalInFish = hrp.Position.X > 50000, goalPos.X > 50000
    if goalInFish and not curInFish then
        hrp.CFrame = FISHMAN_ENTRY
        return false
    end

    if State.TravelMode == "Bay Thuyền (Ship Fly)" then
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and not hum.SeatPart then
            ShipFly.TryAutoBuyAndSit(hrp, hum)
        end
        local delta = goalPos - hrp.Position
        if delta.Magnitude > 8 then
            local spd = math.clamp(State.FlySpeed, 100, 400)
            local stepDt = math.clamp(dt or 0.03, 0.005, 0.05)
            if ShipFly.active and ShipFly.active.root and ShipFly.active.root.Parent then
                local nextPos = ShipFly.active.root.Position + (delta.Unit * math.min(delta.Magnitude, spd * stepDt))
                ShipFly.active.root.CFrame = CFrame.new(nextPos) * ShipFly.active.root.CFrame.Rotation
                ShipFly.active.lv.VectorVelocity = delta.Unit * spd
            else
                local nextPos = hrp.Position + (delta.Unit * math.min(delta.Magnitude, spd * stepDt))
                hrp.CFrame = CFrame.new(nextPos)
            end
            return false
        end
    elseif State.TravelMode ~= "Instant (TP)" then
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

-- Mob & Boss Classifier
local bossNameLookup, regularStageMobLookup = {}, {}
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
    if regularStageMobLookup[cleanName] and not bossNameLookup[cleanName] then return
false end
    if specificBoss and specificBoss ~= "Tất cả Boss (Auto)" then
        return cleanName == normalizeMobName(specificBoss)
    end
    if bossNameLookup[cleanName] then return true end
    if string.find(string.lower(model.Name), "[boss]", 1, true) then return true end
    if model:GetAttribute("IsBoss") == true then return true end
    local bossTag = model:FindFirstChild("Boss")
    if bossTag and bossTag:IsA("BoolValue") and bossTag.Value == true then return true end
    return false
end

local mobLevelCache = setmetatable({}, { __mode = "k" })
local function getMobLevel(model)
    if not model or not model:IsA("Model") then return nil end
    local cachedLv = mobLevelCache[model]
    if cachedLv ~= nil then return (cachedLv == -1) and nil or cachedLv end
    local attrLv = tonumber(model:GetAttribute("Level"))
    if attrLv then return attrLv end
    local lvObj = model:FindFirstChild("Level")
    if lvObj and lvObj:IsA("ValueBase") and tonumber(lvObj.Value) then return
tonumber(lvObj.Value) end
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
        local ef = Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("Mobs") or
Workspace
        table.insert(containers, ef)
    end

    local bestM, bestR, bestD = nil, nil, math.huge
    for _, container in ipairs(containers) do
        for _, m in ipairs(container:GetChildren()) do
            if m:IsA("Model") and m ~= lp.Character and not Players:GetPlayerFromCharacter(m)
then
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
    local list, seen = { "Tất cả Boss (Auto)" }, {}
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
    if State.MasteryAimPos then
        return { CFrame = CFrame.new(State.MasteryAimPos), Position = State.MasteryAimPos }
    end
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
            if (State.SkillAim or (State.AutoMastery and State.MasteryAimPos))
                and self == mouse and (key == "Hit" or key == "Target") then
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

-- Load Game Weapon Data (from fast.lua.txt)
local SwordDataTable, GunsDataTable = nil, nil
do
    local mods = ReplicatedStorage:FindFirstChild("Modules")
    local function loadMod(modName, field)
        local ok, res = pcall(function()
            local m = mods and mods:FindFirstChild(modName)
            local req = m and require(m)
            return req and req[field] or nil
        end)
        return (ok and type(res) == "table") and res or nil
    end
    SwordDataTable = loadMod("SwordData", "Swords")
    GunsDataTable = loadMod("GunsData", "Guns")
end

-- Weapon Selection & Mastery Helpers
local TOOL_CATEGORIES = {
    ["Võ (Melee)"] = true,
    ["Kiếm (Sword)"] = true,
    ["Trái Ác Quỷ (Fruit)"] = true,
    ["Súng (Gun)"] = true
}

local function isPhysicalWorldFruit(tool)
    return tool and (tool:GetAttribute("PhysicalFruit") == true or tool:GetAttribute("WorldFruit") ==
true)
end

local function matchToolCategory(tool, category)
    if not tool or not tool:IsA("Tool") or isPhysicalWorldFruit(tool) then return false end
    local tip = string.lower(tostring(tool.ToolTip or ""))
    local tAttr = string.lower(tostring(tool:GetAttribute("Type") or tool:GetAttribute("Category") or
""))
    local name = string.lower(tool.Name)
    if category == "Trái Ác Quỷ (Fruit)" then
        return string.find(tip, "fruit", 1, true) ~= nil or string.find(tAttr, "fruit", 1, true) ~= nil
            or string.find(name, "fruit", 1, true) ~= nil
            or ((tool:FindFirstChild("SkillSetup") ~= nil or name:find("-", 1, true) ~= nil)
                and (tool:FindFirstChild("M1Remote") ~= nil or tool:FindFirstChild("LocalM1") ~= nil or
tool:FindFirstChild("M1") ~= nil))
    elseif category == "Kiếm (Sword)" then
        return (SwordDataTable and SwordDataTable[tool.Name] ~= nil)
            or string.find(tip, "sword", 1, true) ~= nil or string.find(tAttr, "sword", 1, true) ~= nil
            or string.find(name, "blade", 1, true) ~= nil or string.find(name, "katana", 1, true) ~= nil
            or string.find(name, "cutlass", 1, true) ~= nil or string.find(name, "sword", 1, true) ~= nil
            or string.find(name, "saber", 1, true) ~= nil or string.find(name, "bisento", 1, true) ~= nil
            or string.find(name, "pole", 1, true) ~= nil or string.find(name, "trident", 1, true) ~= nil
            or string.find(name, "jitte", 1, true) ~= nil or string.find(name, "pipe", 1, true) ~= nil
            or string.find(name, "warden", 1, true) ~= nil or string.find(name, "cane", 1, true) ~= nil
            or string.find(name, "mace", 1, true) ~= nil or string.find(name, "shisui", 1, true) ~= nil
            or string.find(name, "yoru", 1, true) ~= nil or string.find(name, "rengoku", 1, true) ~= nil
    elseif category == "Võ (Melee)" then
        return tip == "melee" or tip == "fighting style" or string.find(tAttr, "melee", 1, true) ~= nil
            or name == "combat" or name:find("black leg", 1, true) ~= nil or name:find("electr", 1,
true) ~= nil
            or name:find("water kung", 1, true) ~= nil or name:find("dark step", 1, true) ~= nil
            or name:find("dragon", 1, true) ~= nil or name:find("superhuman", 1, true) ~= nil
            or name:find("death step", 1, true) ~= nil or name:find("sharkman", 1, true) ~= nil
            or name:find("godhuman", 1, true) ~= nil or name:find("fishman", 1, true) ~= nil
            or name:find("sanguine", 1, true) ~= nil or name:find("karate", 1, true) ~= nil
    elseif category == "Súng (Gun)" then
        return (GunsDataTable and GunsDataTable[tool.Name] ~= nil)
            or tip == "gun" or string.find(tAttr, "gun", 1, true) ~= nil
            or name:find("slingshot", 1, true) ~= nil or name:find("musket", 1, true) ~= nil
            or name:find("flintlock", 1, true) ~= nil or name:find("cannon", 1, true) ~= nil
            or name:find("rifle", 1, true) ~= nil or name:find("kabucha", 1, true) ~= nil
            or name:find("bazooka", 1, true) ~= nil or name:find("gun", 1, true) ~= nil
    end
    return false
end

local function getInventoryTools()
    local list = { "Auto", "Kiếm (Sword)", "Trái Ác Quỷ (Fruit)", "Võ (Melee)", "Súng (Gun)" }
    local seen = {}
    for _, v in ipairs(list) do seen[v] = true end
    local function scan(container)
        if not container then return end
        for _, t in ipairs(container:GetChildren()) do
            if t:IsA("Tool") and not isPhysicalWorldFruit(t) and not seen[t.Name] then
                seen[t.Name] = true
                table.insert(list, t.Name)
            end
        end
    end
    scan(lp.Character)
    scan(lp:FindFirstChildOfClass("Backpack"))
    return list
end

local function collectAllTools()
    local tools = {}
    local char = lp.Character
    local bp = lp:FindFirstChildOfClass("Backpack")
    if char then
        for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") and not isPhysicalWorldFruit(t) then
table.insert(tools, t) end end
    end
    if bp then
        for _, t in ipairs(bp:GetChildren()) do if t:IsA("Tool") and not isPhysicalWorldFruit(t) then
table.insert(tools, t) end end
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
    for _, t in ipairs(all) do if t.Name == selection then return t end end
    for _, t in ipairs(all) do if string.lower(t.Name) == lowSel then return t end end
    return nil
end

local function getToolMastery(tool)
    if not tool or not tool:IsA("Tool") then return 0 end
    local attrM = tonumber(tool:GetAttribute("Mastery") or tool:GetAttribute("Level"))
    if attrM then return attrM end
    local lvVal = tool:FindFirstChild("Mastery") or tool:FindFirstChild("Level")
    if lvVal and lvVal:IsA("ValueBase") and tonumber(lvVal.Value) then return
tonumber(lvVal.Value) end
    local tipNum = string.match(tostring(tool.ToolTip or ""), "(%d+)")
    if tipNum and string.find(string.lower(tostring(tool.ToolTip or "")), "mastery", 1, true) then
        return tonumber(tipNum) or 0
    end
    if lp.Character and tool.Parent == lp.Character then
        local mainGui = pg:FindFirstChild("Main")
        local skills = mainGui and mainGui:FindFirstChild("Skills")
        if skills then
            local titleLbl = skills:FindFirstChild("Title")
            local mLbl = skills:FindFirstChild("Mastery", true) or (titleLbl and titleLbl.Parent and
titleLbl.Parent:FindFirstChild("Level", true))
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
        if getToolMastery(t) < State.MaxMasteryTarget then return t, false end
    end
    return candidates[1], true
end

local function equipSpecificOrCategory(char, hum, wantMasteryTool)
    local all = collectAllTools()
    if State.AutoMaxAllMastery then
        local nextTool, allMaxed = pickNextMaxMasteryTool(all)
        if nextTool then
            if nextTool.Parent ~= char then pcall(hum.EquipTool, hum, nextTool) end
            if allMaxed then StatusPill.Text = "Kiếm/Võ đã Max " ..
tostring(State.MaxMasteryTarget) .. "!" end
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
    if anyHeld and not isPhysicalWorldFruit(anyHeld) then return anyHeld end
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

-- Fast Attack Engine (integrated from fast.lua.txt + Net RE/RegisterAttack & RE/RegisterHit)
local FastAttackEngine = {}
do
    local lastToolFireClock = setmetatable({}, { __mode = "k" })
    local lastRefreshClock = setmetatable({}, { __mode = "k" })
    local remoteEventM1NameCache = setmetatable({}, { __mode = "k" })
    local lastConfigReqClock = setmetatable({}, { __mode = "k" })

    local function isGunTool(tool)
        if not tool then return false end
        if string.lower(tool.ToolTip or "") == "gun" then return true end
        if GunsDataTable and GunsDataTable[tool.Name] then return true end
        if tool:FindFirstChild("M1Local") ~= nil or tool:FindFirstChild("ReloadIcon") ~= nil or
tool:FindFirstChild("Idleanim") ~= nil then
            return true
        end
        return matchToolCategory(tool, "Súng (Gun)")
    end

    local function getRemoteEventM1(tool)
        if not tool then return nil, nil end
        local ev = tool:FindFirstChild("RemoteEvent")
        if not (ev and ev:IsA("RemoteEvent")) then return nil, nil end
        local cachedName = remoteEventM1NameCache[tool]
        if type(cachedName) == "string" and cachedName ~= "" then
            return ev, cachedName
        end
        local tip = string.lower(tool.ToolTip or "")
        local name = string.lower(tool.Name)
        local hasCombatClient = (tool:FindFirstChild("CombatClient") ~= nil)
        local hasClientWeapon = (tool:FindFirstChild("ClientWeapon") ~= nil)
        local hasBlackLeg = (tool:FindFirstChild("BlackLegClient") ~= nil)
        local isMelee = hasCombatClient or matchToolCategory(tool, "Võ (Melee)")
        local isSword = hasClientWeapon or (tool:FindFirstChild("M1") ~= nil) or
matchToolCategory(tool, "Kiếm (Sword)")
        local isFruit = (tip == "blox fruit") and (tool:FindFirstChild("LocalM1") ~= nil or
tool:FindFirstChild("M1") ~= nil or hasCombatClient or hasClientWeapon)

        if not (isMelee or isSword or hasBlackLeg or isFruit) then
            return nil, nil
        end

        local now = os.clock()
        if (now - (lastConfigReqClock[tool] or 0)) >= 3.0 then
            lastConfigReqClock[tool] = now
            local conn
            conn = ev.OnClientEvent:Connect(function(tag, cfg)
                if tag == "Config" and type(cfg) == "table" and type(cfg.M1Name) == "string" and
cfg.M1Name ~= "" then
                    remoteEventM1NameCache[tool] = cfg.M1Name
                    if conn then pcall(function() conn:Disconnect() end); conn = nil end
                end
            end)
            task.delay(3.0, function()
                if conn then pcall(function() conn:Disconnect() end); conn = nil end
            end)
            pcall(function() ev:FireServer("RequestConfig") end)
        end

        if hasCombatClient or (isMelee and not hasClientWeapon and not hasBlackLeg) then
            return ev, "CM1"
        elseif hasClientWeapon or isSword then
            return ev, "SM1"
        else
            return ev, "M1"
        end
    end

    local function cleanDuplicateWelds(char, targetTool)
        if not char then return end
        for _, limbName in ipairs({ "RightHand", "LeftHand", "Right Arm", "Left Arm" }) do
            local limb = char:FindFirstChild(limbName)
            if limb then
                local welds = {}
                for _, ch in ipairs(limb:GetChildren()) do
                    if (ch.ClassName == "Weld" or ch.ClassName == "WeldConstraint") and (ch.Name
== "Weld" or ch.Name == "WeldConstraint") then
                        table.insert(welds, ch)
                    end
                end
                if #welds > 1 then
                    for i = 1, #welds - 1 do pcall(function() welds[i]:Destroy() end) end
                end
            end
        end
        local function cleanToolParts(t)
            if not t or not t:IsA("Tool") then return end
            for _, d in ipairs(t:GetDescendants()) do
                if d:IsA("BasePart") then
                    local wList = {}
                    for _, ch in ipairs(d:GetChildren()) do
                        if ch.ClassName == "WeldConstraint" or ch.ClassName == "Weld" then
                            table.insert(wList, ch)
                        end
                    end
                    if #wList > 1 then
                        for i = 1, #wList - 1 do pcall(function() wList[i]:Destroy() end) end
                    end
                end
            end
        end
        if targetTool then
            cleanToolParts(targetTool)
        else
            local backSeen = {}
            for _, ch in ipairs(char:GetChildren()) do
                if ch:IsA("Tool") then
                    cleanToolParts(ch)
                elseif ch:IsA("Model") and ch.Name:sub(1, 10) == "BackSword_" then
                    if backSeen[ch.Name] then pcall(function() ch:Destroy() end)
                    else backSeen[ch.Name] = true end
                end
            end
        end
    end

    local function isDualWeldWeapon(tool)
        if not tool then return false end
        local low = string.lower(tool.Name)
        return (low:find("electr", 1, true) ~= nil)
            or (low:find("dark blade", 1, true) ~= nil)
            or (low:find("yoru", 1, true) ~= nil)
            or (tool:FindFirstChild("weld") ~= nil)
            or (tool:FindFirstChild("Handle2") ~= nil)
    end

    local function getToolRefreshDelay(tool)
        if not tool then return 0.40 end
        if matchToolCategory(tool, "Kiếm (Sword)") or matchToolCategory(tool, "Trái Ác Quỷ (Fruit)") then
            return 0.35
        end
        return 0.40
    end

    local function refreshToolIfReady(char, tool)
        local bp = lp:FindFirstChildOfClass("Backpack")
        if not (bp and tool and tool.Parent == char) then return false end
        local now = os.clock()
        local lastR = lastRefreshClock[tool] or 0
        if (now - lastR) >= getToolRefreshDelay(tool) then
            lastRefreshClock[tool] = now
            pcall(function()
                tool.Parent = bp
                tool.Parent = char
              end)
            if isDualWeldWeapon(tool) then
                cleanDuplicateWelds(char, tool)
            end
            return true
        end
        return false
    end

    local function collectMultiTools(char)
        if not char then return {} end
        local bp = lp:FindFirstChildOfClass("Backpack")
        local melee, sword, fruit, gun = nil, nil, nil, nil
        local function scan(container)
            if not container then return end
            for _, t in ipairs(container:GetChildren()) do
                if t:IsA("Tool") and not isPhysicalWorldFruit(t) then
                    local tip = string.lower(t.ToolTip or "")
                    if tip ~= "devil fruit" and tip ~= "wear" then
                        if not melee and matchToolCategory(t, "Võ (Melee)") then
                            melee = t
                        elseif not sword and matchToolCategory(t, "Kiếm (Sword)") then
                            sword = t
                        elseif not fruit and matchToolCategory(t, "Trái Ác Quỷ (Fruit)") then
                            fruit = t
                        elseif not gun and matchToolCategory(t, "Súng (Gun)") then
                            gun = t
                        end
                    end
                end
            end
        end
        scan(char)
        scan(bp)
        local out = {}
        if melee then table.insert(out, melee) end
        if sword then table.insert(out, sword) end
        if fruit then table.insert(out, fruit) end
        if gun then table.insert(out, gun) end
        return out
    end

    local function fireFallbackWeapon(tool, aimPos)
        local m1Rem = tool:FindFirstChild("M1Remote")
        local remEv = tool:FindFirstChild("RemoteEvent")
        local rem = tool:FindFirstChild("Remote")
        local leftClick = tool:FindFirstChild("LeftClickRemote")

        if isGunTool(tool) then
            if m1Rem and m1Rem:IsA("RemoteEvent") then
                if aimPos then pcall(m1Rem.FireServer, m1Rem, 1, aimPos)
                else pcall(m1Rem.FireServer, m1Rem, 1) end
            elseif rem and rem:IsA("RemoteEvent") and aimPos then
                pcall(rem.FireServer, rem, "Z", false, aimPos)
                if tool:FindFirstChild("M1Local") ~= nil then
                    pcall(rem.FireServer, rem, aimPos)
                    pcall(rem.FireServer, rem, "M1", aimPos)
                end
            elseif remEv and remEv:IsA("RemoteEvent") and aimPos then
                pcall(remEv.FireServer, remEv, "Z", false, aimPos)
                pcall(remEv.FireServer, remEv, aimPos)
            else
                pcall(function() tool:Activate() end)
            end
            return
        end

        local ev, m1Name = getRemoteEventM1(tool)
        if ev and m1Name then
            pcall(ev.FireServer, ev, m1Name, 1)
            return
        end
        if leftClick and leftClick:IsA("RemoteEvent") and aimPos then
            local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local aimDir = (hrp and (aimPos - hrp.Position).Magnitude > 0.1) and (aimPos -
hrp.Position).Unit or Vector3.new(0, -1, 0)
            pcall(leftClick.FireServer, leftClick, aimDir, 1)
        end
        if m1Rem and m1Rem:IsA("RemoteEvent") then
            pcall(m1Rem.FireServer, m1Rem, 1)
        elseif rem and rem:IsA("RemoteEvent") then
            pcall(rem.FireServer, rem, 1)
        else
            pcall(function() tool:Activate() end)
        end
    end

    local function fireNetHitPacket(char, targetMob, targetRoot)
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local mods = ReplicatedStorage:FindFirstChild("Modules")
        local net = mods and mods:FindFirstChild("Net")
        if not net then return end
        local regAtk = net:FindFirstChild("RE/RegisterAttack")
        local regHit = net:FindFirstChild("RE/RegisterHit")
        if regAtk and regAtk:IsA("RemoteEvent") then
            pcall(regAtk.FireServer, regAtk, 0)
        end
        if regHit and regHit:IsA("RemoteEvent") then
            local hitList, mainHead, seen = {}, nil, {}
            local containers = { Workspace:FindFirstChild("Enemies"),
Workspace:FindFirstChild("Mobs"), Workspace:FindFirstChild("Bosses") }
            for _, cf in ipairs(containers) do
                if cf then
                    for _, m in ipairs(cf:GetChildren()) do
                        if not seen[m] and m:IsA("Model") and m ~= char and not
Players:GetPlayerFromCharacter(m) then
                            local hum = m:FindFirstChildOfClass("Humanoid")
                            local r = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                            local h = m:FindFirstChild("Head") or r
                            if hum and r and h and hum.Health > 0 and (r.Position -
hrp.Position).Magnitude <= 65 then
                                seen[m] = true
                                if not mainHead then mainHead = h end
                                table.insert(hitList, { m, h })
                            end
                        end
                    end
                end
            end
            if targetMob and targetRoot and not seen[targetMob] then
                local th = targetMob:FindFirstChild("Head") or targetRoot
                if not mainHead then mainHead = th end
                table.insert(hitList, { targetMob, th })
            end
            if mainHead and #hitList > 0 then
                pcall(regHit.FireServer, regHit, mainHead, hitList)
            end
        end
    end

    local function attackOneTool(char, tool, aimPos, minInterval)
        if not tool or tool.Parent ~= char then return false end
        local now = os.clock()
        if isGunTool(tool) then
            local m1Rem = tool:FindFirstChild("M1Remote")
            lastToolFireClock[tool] = now
            if m1Rem and m1Rem:IsA("RemoteEvent") then
                if aimPos then pcall(m1Rem.FireServer, m1Rem, 1, aimPos) else
pcall(m1Rem.FireServer, m1Rem, 1) end
            else
                fireFallbackWeapon(tool, aimPos)
            end
            return true
        end

        local ev, m1Name = getRemoteEventM1(tool)
        if ev and m1Name then
            if (now - (lastToolFireClock[tool] or 0)) < minInterval then
                return false
            end
            lastToolFireClock[tool] = now
            pcall(ev.FireServer, ev, m1Name, 1)
            return true
        end

        local m1Rem = tool:FindFirstChild("M1Remote")
        if m1Rem and m1Rem:IsA("RemoteEvent") then
            local refreshed = refreshToolIfReady(char, tool)
            lastToolFireClock[tool] = now
            if refreshed and getToolRefreshDelay(tool) >= 0.40 then
                pcall(function()
                    m1Rem:FireServer(1)
                    m1Rem:FireServer(2)
                    m1Rem:FireServer(3)
                end)
            else
                pcall(m1Rem.FireServer, m1Rem, 1)
            end
            return true
        end

        lastToolFireClock[tool] = now
        fireFallbackWeapon(tool, aimPos)
        return true
    end

    function FastAttackEngine.Execute(char, activeTool, targetMob, targetRoot, allowMulti,
delaySec, isLegit)
        if not char or not targetRoot then return end
        local aimPos = targetRoot.Position
        local minInt = isLegit and math.max(0.55, delaySec or 0.75) or math.max(0.02, (delaySec or 0.25) * 0.85)

        if activeTool and activeTool.Parent == char then
            attackOneTool(char, activeTool, aimPos, minInt)
            if not isLegit then
                fireNetHitPacket(char, targetMob, targetRoot)
            end
            if not detectIsMobile() and not isPointerOverMenu() then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton1(Vector2.new(0, 0))
                end)
            end
        end
    end
end

-- Mastery & AutoPlayer Skill Runner
local function tryFireGuiSkillButton(keyLetter)
    if typeof(firesignal) ~= "function" then return end
    local tag = "[" .. string.upper(keyLetter) .. "]"
    for _, lbl in ipairs(pg:GetDescendants()) do
        if lbl:IsA("TextLabel") and string.find(lbl.Text, tag, 1, true) then
            local scope = lbl.Parent
            if scope and scope.Parent and not scope.Parent:IsA("ScreenGui") then scope =
scope.Parent end
            if scope then
                if scope:IsA("GuiButton") and scope.Visible then
                    pcall(firesignal, scope.Activated)
                    pcall(firesignal, scope.MouseButton1Click)
                    return
                end
                for _, btn in ipairs(scope:GetDescendants()) do
                    if btn:IsA("GuiButton") and btn.Visible then
                        local btxt = btn:IsA("TextButton") and string.lower(btn.Text) or ""
                        if btxt == "" or string.find(btxt, "use", 1, true) or string.find(btxt,
string.lower(keyLetter), 1, true) then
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
    local keysOrder = { "Z", "X", "C", "V" }
    while ScreenGui.Parent do
        task.wait(0.2)
        if not State.AutoFarmKen and ((State.FarmEnabled or State.AutoFarmBoss) and
(State.AutoMastery or State.AutoMaxAllMastery)) then
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local mobRoot = State.MasteryAimPos
            if char and hrp and mobRoot and (hrp.Position - mobRoot).Magnitude <= 35 then
                local tool = char:FindFirstChildOfClass("Tool")
                local useMasteryNow = true
                if State.MasteryChipFirst and State.ActiveMobHum then
                    local pct = (State.ActiveMobHum.Health / math.max(1,
State.ActiveMobHum.MaxHealth)) * 100
                    useMasteryNow = (pct <= State.MasteryKillPercent)
                end
                if useMasteryNow and tool and lp:GetAttribute("GlobalSkillBusy") ~= true then
                    for _, k in ipairs(keysOrder) do
                        if not ((State.FarmEnabled or State.AutoFarmBoss) and (State.AutoMastery or
State.AutoMaxAllMastery)) then break end
                        if State.MasteryKeys[k] and State.MasteryAimPos then
                            local keyEnum = Enum.KeyCode[k]
                            pcall(function() VirtualInputManager:SendKeyEvent(true, keyEnum, false,
game) end)
                            tryFireGuiSkillButton(k)
                            task.wait(0.14)
                            pcall(function() VirtualInputManager:SendKeyEvent(false, keyEnum, false,
game) end)
                            task.wait(0.22)
                       end
                    end
                end
            end
        end
    end
end)

-- Chest Farm Loop
local RestoreAllChests = function() end
do
    local cachedChests, lastChestScan = {}, 0
    local savedChestState = {}

    local function saveChestOriginal(obj, part)
        if not obj or not part or savedChestState[obj] then return end
        local origPivot = nil
        if obj:IsA("Model") then
            local ok, pv = pcall(function() return obj:GetPivot() end)
            if ok and pv then origPivot = pv end
        end
        savedChestState[obj] = {
            part = part,
            origPivot = origPivot,
            origCFrame = part.CFrame,
            origCanCollide = part.CanCollide
        }
    end

    local function restoreOneChest(obj)
        local st = savedChestState[obj]
        if not st then return end
        savedChestState[obj] = nil
        if obj and obj.Parent then
            pcall(function()
                if obj:IsA("Model") and st.origPivot then
                    obj:PivotTo(st.origPivot)
                end
                if st.part and st.part.Parent then
                    if st.origCFrame then st.part.CFrame = st.origCFrame end
                    if st.origCanCollide ~= nil then st.part.CanCollide = st.origCanCollide end
                end
            end)
        end
    end

    RestoreAllChests = function()
        local keys = {}
        for obj in pairs(savedChestState) do
            table.insert(keys, obj)
        end
        for _, obj in ipairs(keys) do
            restoreOneChest(obj)
        end
        table.clear(savedChestState)
    end
    local function getChestPart(obj)
        if not obj then return nil end
        if obj:IsA("BasePart") then return (obj.Transparency < 1) and obj or nil end
        if obj:IsA("Model") then
            if obj.PrimaryPart and obj.PrimaryPart.Transparency < 1 then return obj.PrimaryPart end
            for _, d in ipairs(obj:GetDescendants()) do
                if d:IsA("BasePart") and d.Transparency < 1 then return d end
            end
        end
        return nil
    end

    local function isChestCandidate(obj)
        if not obj or Players:GetPlayerFromCharacter(obj) then return false end
        local low = string.lower(obj.Name)
        local hit = string.find(low, "chest", 1, true) ~= nil or string.find(low, "ruong", 1, true) ~= nil
            or string.find(low, "rương", 1, true) ~= nil or string.find(low, "treasure", 1, true) ~= nil
        if not hit or string.find(low, "opened", 1, true) or string.find(low, "empty", 1, true) then return
false end
        return getChestPart(obj) ~= nil
    end

    local function collectAllChests()
        local chests, seen = {}, {}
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
                    if not seen[obj] and (obj:IsA("Model") or obj:IsA("BasePart")) and
isChestCandidate(obj) then
                        local part = getChestPart(obj)
                        if part then seen[obj] = true; table.insert(chests, { obj = obj, part = part }) end
                    end
                end
            end
        end
        return chests
    end

    local function touchAndOpenChest(hrp, chestObj, chestPart)
        if typeof(firetouchinterest) == "function" then
            pcall(firetouchinterest, hrp, chestPart, 0)
            pcall(firetouchinterest, hrp, chestPart, 1)
        end
        local pr = chestObj:FindFirstChildWhichIsA("ProximityPrompt", true)
        if pr and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
    end

    task.spawn(function()
        while ScreenGui.Parent do
            if not State.AutoChest or State.AutoFarmKen then
                if next(savedChestState) ~= nil then
                    RestoreAllChests()
                end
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
                            if next(savedChestState) ~= nil then
                                RestoreAllChests()
                            end
                            local bestEntry, bestDist = nil, math.huge
                            for i = #cachedChests, 1, -1 do
                                local e = cachedChests[i]
                                if not e.obj or not e.obj.Parent or not e.part or not e.part.Parent or
e.part.Transparency >= 1 then
                                    table.remove(cachedChests, i)
                                else
                                    local d = (e.part.Position - hrp.Position).Magnitude
                                    if d < bestDist then bestDist = d; bestEntry = e end
                                end
                            end
                            if bestEntry then
                                local hum = char:FindFirstChildOfClass("Humanoid")
                                if hum then hum.PlatformStand = true end
                                for _, bp in ipairs(char:GetDescendants()) do if bp:IsA("BasePart") then
bp.CanCollide = false end end
                                StatusPill.Text = "Bay Chest: " .. bestEntry.obj.Name
                                local targetPos = bestEntry.part.Position + Vector3.new(0, 1.5, 0)
                                local delta = targetPos - hrp.Position
                                hrp.AssemblyLinearVelocity = Vector3.zero
                                hrp.AssemblyAngularVelocity = Vector3.zero
                                if delta.Magnitude <= 6 then
                                    hrp.CFrame = CFrame.new(targetPos)
                                    touchAndOpenChest(hrp, bestEntry.obj, bestEntry.part)
                                else
                                    if State.TravelMode == "Bay Thuyền (Ship Fly)" then
                                        tpTo(hrp, targetPos, false, dt)
                                    else
                                        local spd = math.clamp(State.FlySpeed, 100, 400)
                                        hrp.CFrame = CFrame.new(hrp.Position + (delta.Unit * math.min(delta.Magnitude, spd * math.clamp(dt, 0.01, 0.1))))
                                    end
                                end
                            end
                        else
                            StatusPill.Text = "TP Chest: " .. tostring(#cachedChests)
                            for i = #cachedChests, 1, -1 do
                                if not State.AutoChest then break end
                                local e = cachedChests[i]
                                if not e.obj or not e.obj.Parent or not e.part or not e.part.Parent or
e.part.Transparency >= 1 then
                                    restoreOneChest(e.obj)
                                    table.remove(cachedChests, i)
                                else
                                    saveChestOriginal(e.obj, e.part)
                                    pcall(function()
                                        if e.obj:IsA("Model") then e.obj:PivotTo(hrp.CFrame) end
                                        e.part.CanCollide = false
                                        e.part.CFrame = hrp.CFrame
                                    end)
                                    touchAndOpenChest(hrp, e.obj, e.part)
                                    task.defer(function()
                                        if not State.AutoChest and savedChestState[e.obj] then
                                            restoreOneChest(e.obj)
                                        end
                                    end)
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
end

-- Fruit Collector Helper
local function findDroppedFruit(fromPos)
    local bestObj, bestPart, bestDist = nil, nil, math.huge
    local function isProp(name)
        local low = string.lower(tostring(name or ""))
        for _, bad in ipairs({ "dealer", "npc", "shop", "giver", "cousin", "gacha", "tree", "stand",
"table", "sign", "quest" }) do
            if string.find(low, bad, 1, true) then return true end
        end
        return false
    end
    for _, root in ipairs({ Workspace:FindFirstChild("Fruits"),
Workspace:FindFirstChild("SpawnedFruits"), Workspace }) do
        if root then
            for _, obj in ipairs(root:GetChildren()) do
                if (obj:IsA("Tool") or obj:IsA("Model")) and obj ~= lp.Character and not
Players:GetPlayerFromCharacter(obj) then
                    local low = string.lower(obj.Name)
                    local looksLikeFruit = string.find(low, "fruit", 1, true) ~= nil
                        or (obj:IsA("Tool") and obj:FindFirstChild("Handle") ~= nil and root.Name ~=
"Workspace")
                    if looksLikeFruit and not isProp(low) then
                        local part = obj:FindFirstChild("Handle")
                            or (obj:IsA("Model") and (obj.PrimaryPart or
obj:FindFirstChildWhichIsA("BasePart", true)))
                        if part and part:IsA("BasePart") and part.Position.Y > -30 then
                            local d = (part.Position - fromPos).Magnitude
                            if d < bestDist then bestDist = d; bestObj = obj; bestPart = part end
                        end
                    end
                end
            end
            if bestObj then break end
        end
    end
    return bestObj, bestPart
end

-- Observation Haki (Ken) Helper + Full Ken Farm Engine (from ken.lua.txt)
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
        local kenActive = (kenTag and kenTag:IsA("GuiObject") and kenTag.Visible) or
(lp:GetAttribute("KenActive") == true)
        if not kenActive then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                task.wait(0.05)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            end)
        end
    end
end

local KenInfoLabel = nil
local QuestDiagLabel = nil
local KenFarm = { stop = function() end, start = function() end }
do
    local KEN_STANDALONE_PAYLOAD = [======[
local a = ...
if not game:IsLoaded() then game.Loaded:Wait() end
local b = game:GetService("Players")
local c = game:GetService("ReplicatedStorage")
local d = game:GetService("CollectionService")
local e = game:GetService("TeleportService")
local f = game:GetService("StarterGui")
local g = game:GetService("VirtualUser")
local h = b.LocalPlayer
local i = getgenv()
i.__a = (i.__a or 0) + 1
local j = i.__a
local function k() return i.__a == j end
local l = {}
local function m()
    for _, aa in ipairs(l) do pcall(function() aa:Disconnect() end) end
    table.clear(l)
end
local n = h:WaitForChild("InstinctExp", 60)
local o = h:WaitForChild("InstinctDodges", 60)
local p = c:WaitForChild("Remotes", 30)
local q = p and p:WaitForChild("CommE", 30)
local r = p and p:FindFirstChild("DisableKen")
if not (n and o and q) then return end
local s, t, u = false, 0, nil
local function v(w)
    pcall(function()
        f:SetCore("SendNotification", {
            Title = "Ken Farm",
            Text = (w or "") .. "Exp " .. tostring(n.Value) .. "/5000 | Dodges " .. tostring(o.Value) .. " | Ken " .. (s and "ON" or "OFF"),
            Duration = 5,
        })
    end)
end
local function x(y)
    v(y)
    i.__a = (i.__a or 0) + 1
    m()
    if type(delfile) == "function" then pcall(delfile, "FrostHub_AutoKen.flag") end
end
local function z(A)
    local B = 0
    while A:find("]" .. ("="):rep(B) .. "]", 1, true) do B = B + 1 end
    local C = ("="):rep(B)
    return "[" .. C .. "[\n" .. A .. "]" .. C .. "]"
end
local function D()
    local E = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or
(fluxus and fluxus.queue_on_teleport)
    if not E or type(a) ~= "string" then return end
    pcall(E, "local a = " .. z(a) .. "\nloadstring(a)(a)")
end
local F = false
local function G()
    if F then return end
    F = true
    D()
    v("Rejoining... | ")
    task.spawn(function()
        local attempt = 0
        while k() do
            attempt = attempt + 1
            pcall(function()
                if attempt == 1 and #b:GetPlayers() > 1 then
                    e:TeleportToPlaceInstance(game.PlaceId, game.JobId, h)
                else
                    e:Teleport(game.PlaceId, h)
                end
            end)
            task.wait(5)
        end
    end)
end
local function I(J)
    if s or tick() < t then return end
    if not d:HasTag(J, "Ken") then return end
    if J:FindFirstChild("KenDisabled") then return end
    local K = J:FindFirstChild("InRaid")
    if K and K:IsA("BoolValue") and K.Value then return end
    if pcall(function() q:FireServer("Ken", true) end) then s = true end
end
if r then
    table.insert(l, r.OnClientEvent:Connect(function() s = false; t = tick() + 5.5 end))
end
table.insert(l, h.CharacterAdded:Connect(function() s = false; t = 0; u = nil end))
table.insert(l, h.Idled:Connect(function()
    if not k() then return end
    pcall(function() g:CaptureController(); g:ClickButton2(Vector2.new()) end)
end))
local function L()
    local M = h.Character
    if not (M and M.Parent) then return end
    local N = M:FindFirstChildOfClass("Humanoid")
    local O = M:FindFirstChild("HumanoidRootPart")
    if N and O and N.Health > 0 then return M, O end
end
local function P(Q)
    if not (Q and Q.Parent) then return false end
    local R = Q:FindFirstChildOfClass("Humanoid")
    return R ~= nil and R.Health > 0
end
local function S()
    local T, U = {}, workspace:FindFirstChild("Enemies")
    if not U then return T end
    for _, V in ipairs(U:GetChildren()) do
        if V:IsA("Model") and V.Name == "Galley Captain" and P(V) then T[#T + 1] = V end
    end
    return T
end
local function W(X, Y)
    pcall(function()
        X:PivotTo(Y:GetPivot() * CFrame.new(0, 0, 4))
        local Z = X:FindFirstChild("HumanoidRootPart")
        if Z then Z.AssemblyLinearVelocity = Vector3.zero; Z.AssemblyAngularVelocity =
Vector3.zero end
    end)
end
local function ba(bb, bc)
    local bd, be = pcall(function() return (bb.Position - bc:GetPivot().Position).Magnitude > 5 end)
    return bd and be
end
if not h.Character then h.CharacterAdded:Wait() end
local bf = tick()
while k() and tick() - bf < 8 and o.Value <= 0 do task.wait(0.25) end
task.wait(1)
if not k() then return end
if n.Value >= 5000 then x("DONE | "); return end
if o.Value <= 0 then G(); return end
table.insert(l, o:GetPropertyChangedSignal("Value"):Connect(function()
    if k() and o.Value <= 0 and n.Value < 5000 then G() end
end))
local bg = 0
while k() do
    task.wait(0.25)
    if not k() then return end
    if n.Value >= 5000 then x("DONE | "); return end
    if o.Value <= 0 then G(); return end
    local bi, bj = L()
    if bi then
        I(bi)
        if P(u) then
            if ba(bj, u) then W(bi, u) end
        else
            local bk = S()
            if #bk > 0 then u = bk[math.random(#bk)]; W(bi, u) end
        end
    else
        s = false; u = nil
    end
    if tick() - bg >= 20 then bg = tick(); v() end
end
]======]

    local kenRunId = 0
    local kenConns = {}
    local kenOn, kenCooldownUntil, kenTarget, rejoining = false, 0, nil, false

    local function clearKenConns()
        for i = #kenConns, 1, -1 do
            pcall(function() kenConns[i]:Disconnect() end)
            kenConns[i] = nil
        end
    end

    local function quoteLongString(str)
        local eq = 0
        while str:find("]" .. string.rep("=", eq) .. "]", 1, true) do eq = eq + 1 end
        local br = string.rep("=", eq)
        return "[" .. br .. "[\n" .. str .. "]" .. br .. "]"
    end

    local function setKenFlag(enable)
        if enable then
            if type(writefile) == "function" then pcall(writefile, AUTO_KEN_FLAG, "1") end
        else
            if type(delfile) == "function" then pcall(delfile, AUTO_KEN_FLAG) end
        end
    end

    local function updateKenStatus(expVal, dodgesVal, prefix)
        local txt = string.format("%sExp: %s/5000 | Dodges: %s | Ken: %s | Galley Captain",
            prefix or "", tostring(expVal or "?"), tostring(dodgesVal or "?"), kenOn and "ON" or "OFF")
        if KenInfoLabel then KenInfoLabel.Text = txt end
        StatusPill.Text = "Ken: " .. tostring(expVal or 0) .. "/5000 (" .. tostring(dodgesVal or 0) .. ")"
    end

    local function notifyKen(prefix, expVal, dodgesVal)
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = "Ken Farm",
                Text = (prefix or "") .. "Exp " .. tostring(expVal) .. "/5000 | Dodges " ..
tostring(dodgesVal) .. " | Ken " .. (kenOn and "ON" or "OFF"),
                Duration = 5
            })
        end)
    end

    local function queueKenTeleport()
        local qFn = queue_on_teleport or queueonteleport
            or (syn and syn.queue_on_teleport)
            or (fluxus and fluxus.queue_on_teleport)
        if not qFn then return end
        pcall(qFn, "local a = " .. quoteLongString(KEN_STANDALONE_PAYLOAD) ..
"\nloadstring(a)(a)")
    end

    local function triggerKenRejoin(myId, expVal, dodgesVal)
        if rejoining or kenRunId ~= myId or not State.AutoFarmKen then return end
        rejoining = true
        setKenFlag(true)
        queueKenTeleport()
        updateKenStatus(expVal, dodgesVal, "Rejoining... | ")
        notifyKen("Rejoining... | ", expVal, dodgesVal)
        task.spawn(function()
            local attempt = 0
            while kenRunId == myId and State.AutoFarmKen do
                attempt = attempt + 1
                pcall(function()
                    if attempt == 1 and #Players:GetPlayers() > 1 then
                        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, lp)
                    else
                        TeleportService:Teleport(game.PlaceId, lp)
                    end
                end)
                task.wait(5)
            end
        end)
    end

    local function tryActivateKen(char, commE)
        if kenOn or tick() < kenCooldownUntil then return end
        if not CollectionService:HasTag(char, "Ken") then return end
        if char:FindFirstChild("KenDisabled") then return end
        local inRaid = char:FindFirstChild("InRaid")
        if inRaid and inRaid:IsA("BoolValue") and inRaid.Value then return end
        if pcall(function() commE:FireServer("Ken", true) end) then
            kenOn = true
        end
    end

    local function isMobAlive(m)
        if not (m and m.Parent) then return false end
        local h = m:FindFirstChildOfClass("Humanoid")
        return h ~= nil and h.Health > 0
    end

    local function findGalleyCaptains()
        local out, ef = {}, Workspace:FindFirstChild("Enemies")
        if not ef then return out end
        for _, m in ipairs(ef:GetChildren()) do
            if m:IsA("Model") and m.Name == "Galley Captain" and isMobAlive(m) then
                table.insert(out, m)
            end
        end
        return out
    end

    local function pivotBehindCaptain(char, target)
        pcall(function()
            char:PivotTo(target:GetPivot() * CFrame.new(0, 0, 4))
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
        end)
    end

    function KenFarm.stop()
        kenRunId = kenRunId + 1
        rejoining = false
        kenOn = false
        kenTarget = nil
        clearKenConns()
        setKenFlag(false)
    end

    function KenFarm.start()
        kenRunId = kenRunId + 1
        local myId = kenRunId
        rejoining = false
        kenOn = false
        kenCooldownUntil = 0
        kenTarget = nil
        clearKenConns()
        setKenFlag(true)

        task.spawn(function()
            if KenInfoLabel then KenInfoLabel.Text = "Ken Farm: Đang kiểm tra InstinctExp & InstinctDodges..." end
            local instExp = lp:WaitForChild("InstinctExp", 30)
            local instDodges = lp:WaitForChild("InstinctDodges", 30)
            local remotes = ReplicatedStorage:WaitForChild("Remotes", 20)
            local commE = remotes and remotes:WaitForChild("CommE", 20)
            local disableKen = remotes and remotes:FindFirstChild("DisableKen")

            if kenRunId ~= myId or not State.AutoFarmKen then return end
            if not (instExp and instDodges and commE) then
                if KenInfoLabel then KenInfoLabel.Text = "Ken Farm: Không tìm thấy InstinctExp / InstinctDodges / CommE." end
                State.AutoFarmKen = false
                for _, tg in ipairs(UIRegistry.Toggles) do
                    if tg.key == "lbl_auto_ken" then tg.setVisual(false) end
                end
                return
            end

            if disableKen and disableKen:IsA("RemoteEvent") then
                table.insert(kenConns, disableKen.OnClientEvent:Connect(function()
                    kenOn = false
                    kenCooldownUntil = tick() + 5.5
                end))
            end

            table.insert(kenConns, lp.CharacterAdded:Connect(function()
                kenOn = false
                kenCooldownUntil = 0
                kenTarget = nil
            end))

            table.insert(kenConns, lp.Idled:Connect(function()
                if kenRunId == myId and State.AutoFarmKen then
                    pcall(function() VirtualUser:CaptureController();
VirtualUser:ClickButton2(Vector2.new()) end)
                end
            end))

            if not lp.Character then lp.CharacterAdded:Wait() end
            local waitStart = tick()
            while kenRunId == myId and State.AutoFarmKen and tick() - waitStart < 8 and
instDodges.Value <= 0 do
                task.wait(0.25)
            end
            task.wait(0.5)
            if kenRunId ~= myId or not State.AutoFarmKen then return end

            if instExp.Value >= 5000 then
                updateKenStatus(instExp.Value, instDodges.Value, "DONE | ")
                notifyKen("DONE | ", instExp.Value, instDodges.Value)
                setKenFlag(false)
                State.AutoFarmKen = false
                for _, tg in ipairs(UIRegistry.Toggles) do
                    if tg.key == "lbl_auto_ken" then tg.setVisual(false) end
                end
                clearKenConns()
                return
            end

            if instDodges.Value <= 0 then
                triggerKenRejoin(myId, instExp.Value, instDodges.Value)
                return
            end

            table.insert(kenConns,
instDodges:GetPropertyChangedSignal("Value"):Connect(function()
                if kenRunId == myId and State.AutoFarmKen and instDodges.Value <= 0 and
instExp.Value < 5000 then
                    triggerKenRejoin(myId, instExp.Value, instDodges.Value)
                end
            end))
            local lastNotify = 0
            while kenRunId == myId and State.AutoFarmKen and ScreenGui.Parent do
                task.wait(0.25)
                if kenRunId ~= myId or not State.AutoFarmKen then return end

                if instExp.Value >= 5000 then
                    updateKenStatus(instExp.Value, instDodges.Value, "DONE | ")
                    notifyKen("DONE | ", instExp.Value, instDodges.Value)
                    setKenFlag(false)
                    State.AutoFarmKen = false
                    for _, tg in ipairs(UIRegistry.Toggles) do
                        if tg.key == "lbl_auto_ken" then tg.setVisual(false) end
                    end
                    clearKenConns()
                    return
                end

                if instDodges.Value <= 0 then
                    triggerKenRejoin(myId, instExp.Value, instDodges.Value)
                    return
                end

                local char = lp.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if char and hum and hrp and hum.Health > 0 then
                    hum.PlatformStand = false
                    tryActivateKen(char, commE)
                    if isMobAlive(kenTarget) then
                        local okD, tooFar = pcall(function()
                            return (hrp.Position - kenTarget:GetPivot().Position).Magnitude > 5
                        end)
                        if okD and tooFar then pivotBehindCaptain(char, kenTarget) end
                    else
                        local list = findGalleyCaptains()
                        if #list > 0 then
                            kenTarget = list[math.random(#list)]
                            pivotBehindCaptain(char, kenTarget)
                        else
                            -- Move near Fountain City so Galley Captains stream in if far away
                            local fountainPos = Vector3.new(5483.1, 53.2, 4059.3)
                            if (hrp.Position - fountainPos).Magnitude > 250 then
                                pcall(function() char:PivotTo(CFrame.new(fountainPos + Vector3.new(0, 6,
0))) end)
                            end
                        end
                    end
                else
                    kenOn = false
                    kenTarget = nil
                end

                updateKenStatus(instExp.Value, instDodges.Value)
                if tick() - lastNotify >= 20 then
                    lastNotify = tick()
                    notifyKen("", instExp.Value, instDodges.Value)
                end
            end
        end)
    end
end

-- Target Player Resolver + Anti-Desync Helper
local function getTargetPlayerRoot(fromPos)
    local chosen = State.SelectedPlayer
    if chosen and chosen ~= lp and chosen.Parent and chosen.Character then
        local hum = chosen.Character:FindFirstChildOfClass("Humanoid")
        local r = chosen.Character:FindFirstChild("HumanoidRootPart")
        if hum and r and hum.Health > 0 then return chosen, chosen.Character, hum, r end
    end
    local bestP, bestC, bestH, bestR, bestD = nil, nil, nil, nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if hum and r and hum.Health > 0 then
                local d = (r.Position - fromPos).Magnitude
                if d < bestD then bestD, bestP, bestC, bestH, bestR = d, p, p.Character, hum, r end
            end
        end
    end
    return bestP, bestC, bestH, bestR
end

-- Camera Shake & Anim Hiding
local savedShakeFns = {}
local function disableCameraShakerModule()
    local function patchShakerTable(tbl)
        if type(tbl) ~= "table" then return end
        pcall(function()
            if type(tbl.Stop) == "function" then tbl:Stop() end
            if type(tbl.StopSustained) == "function" then tbl:StopSustained(0) end
        end)
        for _, fnName in ipairs({ "Shake", "ShakeOnce", "ShakeSustain", "StartShake", "Bump", "CameraShake" }) do
            if type(tbl[fnName]) == "function" then
                if not savedShakeFns[tbl] then savedShakeFns[tbl] = {} end
                if not savedShakeFns[tbl][fnName] then
                    savedShakeFns[tbl][fnName] = tbl[fnName]
                end
                pcall(function() tbl[fnName] = function() end end)
            end
        end
    end

    local roots = { ReplicatedStorage, lp:FindFirstChild("PlayerScripts") }
    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("ModuleScript") then
                    local low = string.lower(obj.Name)
                    if string.find(low, "shake", 1, true) then
                        local ok, mod = pcall(require, obj)
                        if ok and type(mod) == "table" then
                            patchShakerTable(mod)
                        end
                    end
                end
            end
        end
    end
    if type(getgc) == "function" then
        pcall(function()
            for _, obj in ipairs(getgc(true)) do
                if type(obj) == "table" and not (table.isfrozen and table.isfrozen(obj)) then
                    if rawget(obj, "ShakeOnce") or rawget(obj, "ShakeSustain") or rawget(obj, "StartShake") then
                        patchShakerTable(obj)
                    end
                end
            end
        end)
    end
end

local function restoreCameraShakerModule()
    for tbl, fns in pairs(savedShakeFns) do
        for fnName, origFn in pairs(fns) do
            pcall(function() tbl[fnName] = origFn end)
        end
    end
    table.clear(savedShakeFns)
end

local shakeStepName = "FROST_NO_CAM_SHAKE"
pcall(function() RunService:UnbindFromRenderStep(shakeStepName) end)
pcall(function()
    RunService:BindToRenderStep(shakeStepName, Enum.RenderPriority.Camera.Value + 5, function()
        if not State.NoCameraShake then return end
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.CameraOffset ~= Vector3.zero then
            hum.CameraOffset = Vector3.zero
        end
    end)
end)

TrackConn(RunService.RenderStepped:Connect(function()
    if State.NoCameraShake then
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.CameraOffset ~= Vector3.zero then hum.CameraOffset = Vector3.zero end
    end
    if State.HideAttackAnim then
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if animator then
            for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                local n = string.lower(tostring(track.Name or ""))
                if n ~= "idle" and n ~= "walk" and n ~= "run" and n ~= "jump" and n ~= "fall" and n ~=
"climb" and n ~= "swim" then
                    pcall(function() track:AdjustSpeed(0); track:Stop(0) end)
                end
            end
        end
    end
end))

-- Main Farm + Anti-Desync AutoPlayer Loop
local cachedMob, cachedRoot = nil, nil
do
    local lastQ, lastAtk, lastCd, lastStat, lastSimTick = 0, 0, 0, 0, 0
    local questBusy, statBusy = false, false
    local lastDesyncSafePos = nil
    local questTryCount = 0
    local questTooLowMaxLv = {}
    local activeFarmStage = nil

    local function cleanupHoldForce(hrp)
        if not hrp then return end
        local bv1 = hrp:FindFirstChild("FROST_FRUIT_HOVER")
        if bv1 then bv1:Destroy() end
        local bv2 = hrp:FindFirstChild("FROST_ANTIDESYNC_HOLD")
        if bv2 then bv2:Destroy() end
    end

    local function ensureAntiDesyncHold(hrp, hum)
        if hum then
            if hum.Sit then
                hum.Sit = false
                pcall(hum.ChangeState, hum, Enum.HumanoidStateType.Running)
            end
            pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.FallingDown, false)
            pcall(hum.SetStateEnabled, hum, Enum.HumanoidStateType.Ragdoll, false)
        end
        local hold = hrp:FindFirstChild("FROST_ANTIDESYNC_HOLD")
        if not hold then
            hold = Instance.new("BodyVelocity")
            hold.Name = "FROST_ANTIDESYNC_HOLD"
            hold.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            hold.Velocity = Vector3.zero
            hold.Parent = hrp
        end
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end

    TrackConn(RunService.Heartbeat:Connect(function(dt)
        local now = os.clock()
        if State.NoCooldown and (now - lastCd >= 0.5) then
            lastCd = now
            task.spawn(zeroSkillCooldowns)
        end

        if State.AutoStat and not statBusy and (now - lastStat >= 2) then
            lastStat = now
            local rem = ReplicatedStorage:FindFirstChild("Remotes") and
ReplicatedStorage.Remotes:FindFirstChild("RequestAddStat")
            if rem then
                statBusy = true
                task.spawn(function()
                    for statName, enabled in pairs(State.Stats) do
                        if enabled then
                            if rem:IsA("RemoteEvent") then pcall(rem.FireServer, rem, statName,
State.StatAmount)
                            elseif rem:IsA("RemoteFunction") then pcall(rem.InvokeServer, rem,
statName, State.StatAmount) end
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
            lastDesyncSafePos = nil
            return
        end

        -- Ken Farm handles its own upright standing pivot; pause regular farm movement when Ken Farm is active
        if State.AutoFarmKen then
            cleanupHoldForce(hrp)
            hum.PlatformStand = false
            lastDesyncSafePos = nil
            return
        end

        local isFarming = State.FarmEnabled or State.AutoFarmBoss
        if State.SkillAim and not isFarming then
            local aimT = getNearestAimTarget()
            if aimT then
                hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(aimT.Position.X,
hrp.Position.Y, aimT.Position.Z))
            end
        end

        local active = isFarming or State.AutoFruit or State.FlyToIsland or State.FlyToPlayer or
State.FlyToCandyNpc
        if active then
            hum.PlatformStand = true
            hum.AutoRotate = true
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
        else
            cleanupHoldForce(hrp)
            hum.PlatformStand = false
            hum.AutoRotate = true
            hrp.CanCollide = true
            State.MasteryAimPos = nil
            State.ActiveMobHum = nil
            lastDesyncSafePos = nil
            return
        end

        if State.FlyToPlayer and State.SelectedPlayer and State.SelectedPlayer.Character then
            local pRoot = State.SelectedPlayer.Character:FindFirstChild("HumanoidRootPart")
            if pRoot then
                if tpTo(hrp, pRoot.Position + Vector3.new(0, 4, 0), false, dt) then
                    State.FlyToPlayer = false
                    StatusPill.Text = "Đã tới " .. State.SelectedPlayer.Name
                else
                    StatusPill.Text = "Đang tới " .. State.SelectedPlayer.Name
                end
            end
            return
        end

        if State.AutoFruit then
            local fruitObj, fruitPart = findDroppedFruit(hrp.Position)
            if fruitObj and fruitPart then
                StatusPill.Text = "Nhặt Fruit: " .. fruitObj.Name
                local safePos = Vector3.new(fruitPart.Position.X, math.max(fruitPart.Position.Y + 3.5,
4), fruitPart.Position.Z)
                local bv = hrp:FindFirstChild("FROST_FRUIT_HOVER")
                if not bv then
                    bv = Instance.new("BodyVelocity", hrp)
                    bv.Name = "FROST_FRUIT_HOVER"
                    bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                    bv.Velocity = Vector3.zero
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
                    if pr and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr)
end
                    if fruitObj:IsA("Tool") then pcall(hum.EquipTool, hum, fruitObj) end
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

        -- Anti-Desync always enabled (locked)
        State.AntiDesync = true
        ensureAntiDesyncHold(hrp, hum)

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

        local targetFilter, isBossMode, areaPos = nil, false, hrp.Position
        if State.AutoFarmBoss then
            isBossMode = true
            if cachedMob and not isBossModel(cachedMob, State.SelectedBoss) then cachedMob,
cachedRoot = nil, nil end
        elseif State.FarmMode == "Farm Near" then
            targetFilter = nil
            if cachedMob and isBossModel(cachedMob, "Tất cả Boss (Auto)") then cachedMob,
cachedRoot = nil, nil end
        elseif State.FarmMode == "Farm Level" then
            local curLv = getLv()
            local stage = getHighestQuestStageForIsland(curLv)
            local stageIdx = 1
            for i, s in ipairs(stages) do
                if s == stage then stageIdx = i; break end
            end
            for i = stageIdx, 1, -1 do
                local cand = stages[i]
                local qKey = cand.t .. "_" .. tostring(cand.n)
                local blockedLv = questTooLowMaxLv[qKey]
                if not blockedLv or curLv > blockedLv then
                    stage = cand
                    break
                end
            end
            if hasQuest() then
                questTryCount = 0
                local useStage = activeFarmStage or stage
                targetFilter = useStage.mob
                areaPos = useStage.pos
                if cachedMob and isBossModel(cachedMob, "Tất cả Boss (Auto)") then cachedMob, cachedRoot = nil, nil end
            else
                activeFarmStage = nil
                local npcModel, npcPos, npcRoot = getQuestNpcModel(stage, hrp.Position)
                stage = QuestHelper.ResolveStageForLevel(stage, curLv, npcModel, questTooLowMaxLv)
                targetFilter = stage.mob
                areaPos = stage.pos
                cachedMob, cachedRoot = nil, nil
                State.MasteryAimPos = nil
                State.ActiveMobHum = nil

                local standPos = npcRoot and (npcRoot.CFrame * CFrame.new(0, 0, -3.5)).Position or (npcPos + Vector3.new(0, 0, 3.5))
                hum.PlatformStand = false
                if not tpTo(hrp, standPos, false, dt) then
                    StatusPill.Text = "Tới NPC " .. stage.npc
                    return
                end
                if npcRoot then
                    pcall(function()
                        hrp.CFrame = CFrame.lookAt(standPos, Vector3.new(npcRoot.Position.X, standPos.Y, npcRoot.Position.Z))
                    end)
                end
                if not questBusy and (now - lastQ >= 0.85) then
                    lastQ = now
                    questTryCount = questTryCount + 1
                    questBusy = true
                    task.spawn(function()
                        local diagParts = {}
                        local isLevelLow = false
                        local okAll, errAll = pcall(function()
                            local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
                            local rf = remotesFolder and remotesFolder:FindFirstChild("QuestRequest")
                            local candidates = QuestHelper.BuildCandidates(stage, npcModel)
                            local acceptedStage = nil

                            for _, cand in ipairs(candidates) do
                                local qKey = cand.t .. "_" .. tostring(cand.n)
                                if rf and rf:IsA("RemoteFunction") then
                                    local resPack = table.pack(pcall(rf.InvokeServer, rf, "StartQuest", { Number = cand.n, Table = cand.t }))
                                    local ok1 = resPack[1]
                                    local rStr = ok1 and QuestHelper.PackToString(resPack) or ("ERR:" .. tostring(resPack[2]))
                                    table.insert(diagParts, cand.t .. "(" .. tostring(cand.n) .. ")=" .. rStr)

                                    if QuestHelper.IsLevelTooLowText(rStr) then
                                        isLevelLow = true
                                        questTooLowMaxLv[qKey] = curLv
                                        table.insert(diagParts, "Hạ bậc quest!")
                                        break
                                    elseif ok1 and QuestHelper.IsSuccessText(rStr) then
                                        acceptedStage = cand
                                        break
                                    end

                                    -- Retry alternate QuestRequest arg formats if server rejected first format
                                    if not hasQuest() then
                                        local res2 = table.pack(pcall(rf.InvokeServer, rf, "StartQuest", cand.t, cand.n))
                                        if res2[1] then
                                            local s2 = QuestHelper.PackToString(res2)
                                            if QuestHelper.IsLevelToLowText(s2) then
                                                isLevelLow = true
                                                questTooLowMaxLv[qKey] = curLv
                                                table.insert(diagParts, "Hạ bậc quest!")
                                                break
                                            elseif QuestHelper.IsSuccessText(s2) then
                                                acceptedStage = cand
                                                break
                                            end
                                        end
                                    end
                                elseif rf and rf:IsA("RemoteEvent") then
                                    pcall(rf.FireServer, rf, "StartQuest", { Number = cand.n, Table = cand.t })
                                    table.insert(diagParts, "QuestRequest: Fired")
                                end

                                task.wait(0.1)
                                if hasQuest() then
                                    acceptedStage = cand
                                    break
                                end
                            end

                            -- Fallback: try CommF_ / other Quest remotes even if QuestRequest exists
                            if not isLevelLow and not hasQuest() and remotesFolder then
                                local comm = remotesFolder:FindFirstChild("CommF_")
                                if comm and comm:IsA("RemoteFunction") then
                                    local okc, rc = pcall(comm.InvokeServer, comm, "StartQuest", stage.t, stage.n)
                                    table.insert(diagParts, "CommF_=" .. tostring(okc and rc or "ERR"))
                                end
                                for _, rObj in ipairs(remotesFolder:GetChildren()) do
                                    if rObj ~= rf and rObj ~= comm and string.find(string.lower(rObj.Name), "quest", 1, true) then
                                        if rObj:IsA("RemoteFunction") then
                                            local okr, rr = pcall(rObj.InvokeServer, rObj, "StartQuest", { Number = stage.n, Table = stage.t })
                                            if okr and rr ~= nil then table.insert(diagParts, rObj.Name .. "=" .. tostring(rr)) end
                                        elseif rObj:IsA("RemoteEvent") then
                                            pcall(rObj.FireServer, rObj, "StartQuest", { Number = stage.n, Table = stage.t })
                                        end
                                    end
                                end
                            end

                            -- Fallback: always trigger NPC ProximityPrompt / ClickDetector + Quest GUI when not yet active
                            if not isLevelLow and not hasQuest() and npcModel then
                                local pr = npcModel:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if pr then
                                    pcall(function()
                                        pr.HoldDuration = 0
                                        if pr.MaxActivationDistance < 25 then pr.MaxActivationDistance = 25 end
                                    end)
                                    if typeof(fireproximityprompt) == "function" then
                                        pcall(fireproximityprompt, pr)
                                        table.insert(diagParts, "Prompt: OK")
                                    else
                                        pcall(function()
                                            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                                            task.wait(0.08)
                                            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                                        end)
                                        table.insert(diagParts, "PromptKey(E)")
                                    end
                                end
                                local cd = npcModel:FindFirstChildWhichIsA("ClickDetector", true)
                                if cd and typeof(fireclickdetector) == "function" then
                                    pcall(fireclickdetector, cd, 0)
                                    table.insert(diagParts, "Click: OK")
                                end
                            end

                            if not isLevelLow then
                                task.wait(0.22)
                                if hasQuest() then
                                    activeFarmStage = acceptedStage and { mob = acceptedStage.mob, pos = stage.pos, npc = stage.npc, t = acceptedStage.t, n = acceptedStage.n } or stage
                                else
                                    if tryAcceptQuestFromGui(stage) then
                                        table.insert(diagParts, "GUI: Clicked")
                                    end
                                    if hasQuest() then
                                        activeFarmStage = stage
                                    end
                                end
                            end
                        end)
                        if not okAll then
                            table.insert(diagParts, "LuaErr: " .. tostring(errAll))
                        end
                        local diagText = string.format("Quest #%d | %s (%s n=%d)\n%s", questTryCount, stage.mob, stage.t, stage.n, table.concat(diagParts, " | "))
                        if QuestDiagLabel then QuestDiagLabel.Text = diagText end
                        if hasQuest() then
                            activeFarmStage = activeFarmStage or stage
                            StatusPill.Text = "Nhận OK: " .. stage.mob
                        elseif isLevelLow then
                            StatusPill.Text = "Level chưa đủ " .. stage.mob .. ", đổi quest..."
                        else
                            StatusPill.Text = string.format("Quest #%d: %s", questTryCount, stage.mob)
                        end
                        questBusy = false
                    end)
                end
                return
            end
        end

        local curHum = cachedMob and cachedMob:FindFirstChildOfClass("Humanoid")
        if not cachedMob or not cachedRoot or not cachedMob.Parent or not curHum or
curHum.Health <= 0 then
            cachedMob, cachedRoot = findMob(targetFilter, isBossMode, hrp.Position, nil)
        end

        if not cachedMob or not cachedRoot then
            State.MasteryAimPos = nil
            State.ActiveMobHum = nil
            if isBossMode then
                local spawnPos = (State.SelectedBoss ~= "Tất cả Boss (Auto)") and
bossSpawns[State.SelectedBoss]
                if spawnPos then tpTo(hrp, spawnPos + Vector3.new(0, 18, 0), true, dt) end
                StatusPill.Text = "Chờ Boss spawn..."
            elseif State.FarmMode == "Farm Level" then
                tpTo(hrp, areaPos + Vector3.new(0, 8, 0), true, dt)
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
        StatusPill.Text = (isBossMode and "Boss: " or (State.FarmMode == "Farm Near" and
"Near: " or "Farm: ")) .. cachedMob.Name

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
        if not State.FastAttack and tool and tool.Parent == char and (now - lastAtk >= 0.25) then
            lastAtk = now
            FastAttackEngine.Execute(char, tool, cachedMob, cachedRoot, false, 0.25)
        end
    end))
end

-- Attack Loop (Fast Attack / Legit Attack, active when Auto Farm or Boss is enabled)
task.spawn(function()
    while ScreenGui.Parent do
        if State.AutoFarmKen or not (State.FastAttack and (State.FarmEnabled or State.AutoFarmBoss)) then
            task.wait(0.12)
        else
            local isLegit = (State.AttackMode == "Legit Attack")
            local delaySec = isLegit and (0.70 + math.random() * 0.25) or 0.25
            State.FastAttackDelay = delaySec
            task.wait(delaySec)
            if not State.AutoFarmKen and State.FastAttack and (State.FarmEnabled or State.AutoFarmBoss) then
                local char = lp.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if char and hrp and cachedMob and cachedRoot and cachedRoot.Parent then
                    local mobHum = cachedMob:FindFirstChildOfClass("Humanoid")
                    if mobHum and mobHum.Health > 0 and (hrp.Position -
cachedRoot.Position).Magnitude <= 65 then
                        local tool = char:FindFirstChildOfClass("Tool")
                        FastAttackEngine.Execute(char, tool, cachedMob, cachedRoot, false, delaySec, isLegit)
                    end
                end
            end
        end
    end
end)

-- ESP System
local RefreshESP
local espFolder, espConns = nil, {}
do
    local function AddESP(model, hr, labelText, isBoss)
        if not model or not hr or not espFolder then return end
        local myChar = lp.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local distTxt = ""
        if myRoot then
            local d = math.floor((hr.Position - myRoot.Position).Magnitude + 0.5)
            distTxt = string.format("  •  %dm", d)
        end
        local display = tostring(labelText) .. distTxt

        local strokeColor = isBoss and Theme.Text or Theme.BorderStrong
        local fillColor = isBoss and Theme.BorderStrong or Theme.GlassCard
        local textColor = Theme.Text

        local bb = Instance.new("BillboardGui", espFolder)
        bb.Name = "FROST_ESP_TAG"
        bb.Size = UDim2.new(0, 188, 0, 22)
        bb.StudsOffset = Vector3.new(0, 3.0, 0)
        bb.AlwaysOnTop = true
        bb.LightInfluence = 0
        bb.MaxDistance = 10000
        bb.Adornee = hr

        local pill = Instance.new("Frame", bb)
        pill.AnchorPoint = Vector2.new(0.5, 0.5)
        pill.Position = UDim2.new(0.5, 0, 0.5, 0)
        pill.Size = UDim2.new(0, math.clamp(#display * 6 + 24, 72, 184), 0, 20)
        pill.BackgroundColor3 = Theme.PanelBg
        pill.BackgroundTransparency = 0.12
        pill.BorderSizePixel = 0
        Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
        MakeStroke(pill, strokeColor, 1.1, isBoss and 0.05 or 0.18)

        local dot = Instance.new("Frame", pill)
        dot.Size = UDim2.new(0, 4, 0, 4)
        dot.Position = UDim2.new(0, 7, 0.5, -2)
        dot.BackgroundColor3 = isBoss and Theme.Accent or Theme.Muted
        dot.BorderSizePixel = 0
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

        local lbl = Instance.new("TextLabel", pill)
        lbl.Size = UDim2.new(1, -20, 1, 0)
        lbl.Position = UDim2.new(0, 15, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = display
        lbl.TextColor3 = textColor
        lbl.TextScaled = false
        lbl.TextSize = 10.5
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        lbl.TextXAlignment = Enum.TextXAlignment.Center
        lbl.TextYAlignment = Enum.TextYAlignment.Center
        SetFont(lbl, true)
        lbl.TextStrokeTransparency = 1

        local hl = Instance.new("Highlight", espFolder)
        hl.Name = "FROST_ESP_HL"
        hl.Adornee = model
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.FillColor = fillColor
        hl.OutlineColor = Theme.Text
        hl.FillTransparency = isBoss and 0.72 or 0.80
        hl.OutlineTransparency = isBoss and 0.12 or 0.25
    end

    RefreshESP = function()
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
                    if hr then AddESP(p.Character, hr, p.Name, false) end
                end
            end
        end
        if State.ESP_Boss then
            local ef = Workspace:FindFirstChild("Enemies") or Workspace
            for _, m in ipairs(ef:GetChildren()) do
                if isBossModel(m, "Tất cả Boss (Auto)") then
                    local hr = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
                    if hr then AddESP(m, hr, "BOSS " .. m.Name, true) end
                end
            end
        end
    end

    task.spawn(function()
        while ScreenGui.Parent and task.wait(1.2) do
            if State.ESP_Player or State.ESP_Boss then RefreshESP() end
        end
    end)
end

-- Upgraded Shop Engine (Deep Remote Scan + Multi-Signature Dispatch + NPC/GUI Fallback)
local ShopInfoLabel = nil
local ShopSystem = {}
do
    local cachedShopRemotes, lastShopScan = nil, 0
    local shopKeywords = { "commf", "comme", "shop", "buy", "purchase", "merchant", "dealer",
"weapon", "sword", "gun", "style", "haki", "cousin", "gacha", "fruit", "stock", "vendor", "trainer" }
    local ignoreKeywords = { "attack", "hit", "damage", "combat", "quest", "redeem", "code", "stat",
"disable", "register", "m1", "skill" }

    local function updateShopLog(msg)
        StatusPill.Text = msg
        if ShopInfoLabel then ShopInfoLabel.Text = msg end
    end

    local function hasWord(str, words)
        local low = string.lower(tostring(str or ""))
        for _, w in ipairs(words) do
            if string.find(low, w, 1, true) then return true end
        end
        return false
    end

    local function isShopRemoteCandidate(obj)
        if not (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction")) then return false end
        local low = string.lower(obj.Name)
        if low == "commf_" or low == "comme" then return true end
        if hasWord(low, ignoreKeywords) then return false end
        return hasWord(low, shopKeywords)
    end

    function ShopSystem.ScanRemotes(force)
        local now = os.clock()
        if not force and cachedShopRemotes and (now - lastShopScan < 10) then
            return cachedShopRemotes
        end
        local list, seen = {}, {}
        local function addObj(obj)
            if not seen[obj] and isShopRemoteCandidate(obj) then
                seen[obj] = true
                table.insert(list, obj)
            end
        end
        local remFolder = ReplicatedStorage:FindFirstChild("Remotes")
        if remFolder then
            for _, rName in ipairs({ "CommF_", "CommE", "ShopRemote", "BuyItem", "Purchase",
"Shop", "BuyWeapon", "BuyStyle" }) do
                local found = remFolder:FindFirstChild(rName)
                if found then addObj(found) end
            end
            for _, obj in ipairs(remFolder:GetDescendants()) do addObj(obj) end
        end
        for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do addObj(obj) end
        table.sort(list, function(a, b)
            local function prio(obj)
                local ln = string.lower(obj.Name)
                if ln == "commf_" then return 1 end
                if ln == "comme" then return 3 end
                return 2
            end
            local aPrio, bPrio = prio(a), prio(b)
            if aPrio ~= bPrio then return aPrio < bPrio end
            return a.Name < b.Name
        end)
        cachedShopRemotes = list
        lastShopScan = now
        return list
    end

    local function findMatchingShopNpcs(keyword)
        local out = {}
        local npcs = Workspace:FindFirstChild("NPCs")
        local containers = { npcs, Workspace:FindFirstChild("Map"), Workspace }
        local seen = {}
        for idx, c in ipairs(containers) do
            if c then
                local items = (idx == 1) and c:GetChildren() or c:GetDescendants()
                for _, m in ipairs(items) do
                    if m:IsA("Model") and not seen[m] and m ~= lp.Character and not
Players:GetPlayerFromCharacter(m) then
                        local low = string.lower(m.Name)
                        local isMatch = keyword and string.find(low, string.lower(keyword), 1, true)
                            or hasWord(low, { "dealer", "shop", "teacher", "master", "cousin", "gacha",
"sanji", "mad scientist", "fishman", "karate", "sword", "gun", "ability", "instinct", "rayleigh" })
                        if isMatch then
                            local r = m:FindFirstChild("HumanoidRootPart") or m:FindFirstChild("Head") or
m.PrimaryPart
                            if r then
                                seen[m] = true
                                table.insert(out, { model = m, root = r })
                            end
                        end
                    end
                end
                if #out > 0 and idx == 1 then break end
            end
        end
        return out
    end

    local function tryClickShopGui(itemLabel)
        if typeof(firesignal) ~= "function" or not itemLabel then return nil end
        local targetLow = string.lower(tostring(itemLabel))
        for _, g in ipairs(pg:GetChildren()) do
            if g:IsA("ScreenGui") and not g:IsDescendantOf(ScreenGui) then
                local gLow = string.lower(g.Name)
                if hasWord(gLow, { "shop", "store", "dealer", "buy", "gacha", "weapon" }) then
                    for _, b in ipairs(g:GetDescendants()) do
                        if b:IsA("GuiButton") then
                            local bText = b:IsA("TextButton") and string.lower(b.Text) or ""
                            if string.find(string.lower(b.Name), targetLow, 1, true) or string.find(bText,
targetLow, 1, true) then
                                pcall(firesignal, b.Activated)
                                pcall(firesignal, b.MouseButton1Click)
                                return g.Name .. "/" .. b.Name
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function invokeCandidate(rem, argPacks)
        for _, pack in ipairs(argPacks) do
            if rem:IsA("RemoteFunction") then
                local ok, res = pcall(rem.InvokeServer, rem, table.unpack(pack))
                if ok and res ~= nil and res ~= false then
                    local txt = (type(res) == "table") and (select(2, pcall(HttpService.JSONEncode,
HttpService, res)) or "OK") or tostring(res)
                    return true, txt
                end
            elseif rem:IsA("RemoteEvent") then
                if pcall(rem.FireServer, rem, table.unpack(pack)) then
                    return true, "Fired"
                end
            end
        end
        return false, nil
    end

    local function getNpcKeywordsForSpec(spec)
        local labelLow = string.lower(tostring(spec.label or spec.item or spec.cmd or ""))
        if string.find(labelLow, "black leg", 1, true) then return { "dark step", "sanji", "black leg" } end
        if string.find(labelLow, "electro", 1, true) then return { "mad scientist", "electro" } end
        if string.find(labelLow, "fishman", 1, true) or string.find(labelLow, "karate", 1, true) then return { "water kung", "karate", "fishman" } end
        if string.find(labelLow, "superhuman", 1, true) then return { "martial arts", "superhuman" } end
        if string.find(labelLow, "geppo", 1, true) or string.find(labelLow, "soru", 1, true) or string.find(labelLow, "buso", 1, true) or spec.kind == "haki" then
            return { "ability teacher", "rayleigh", "ability" }
        end
        if string.find(labelLow, "ken", 1, true) or spec.kind == "ken" then
            return { "instinct", "observation", "ken" }
        end
        if spec.kind == "gacha" then
            return { "cousin", "gacha", "blox fruit gacha", "fruit" }
        end
        if spec.kind == "item" then
            local isGun = GunsDataTable and spec.item and GunsDataTable[spec.item] ~= nil
            if isGun then return { "weapon dealer", "gun dealer", "gun", "dealer" } end
            return { "sword dealer", "sword", "dealer", "shop" }
        end
        return { "dealer", "teacher", "master", "shop" }
    end

    local function findSpecificShopNpc(spec)
        local kwList = getNpcKeywordsForSpec(spec)
        local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
        local fromPos = hrp and hrp.Position or Vector3.zero
        for _, kw in ipairs(kwList) do
            local hits = findMatchingShopNpcs(kw)
            if #hits > 0 then
                table.sort(hits, function(a, b)
                    return (a.root.Position - fromPos).Magnitude < (b.root.Position - fromPos).Magnitude
                end)
                return hits[1]
            end
        end
        return nil
    end

    function ShopSystem.Buy(spec)
        local cmd = spec.cmd
        local item = spec.item
        local display = spec.label or item or cmd

        updateShopLog("Shop: Đang tới NPC của " .. tostring(display) .. "...")
        task.spawn(function()
            local char = lp.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local targetNpc = findSpecificShopNpc(spec)
            if hrp and targetNpc and targetNpc.root then
                local npcGoal = (targetNpc.root.CFrame * CFrame.new(0, 0, 4)).Position
                local t0 = os.clock()
                while hrp.Parent and (hrp.Position - npcGoal).Magnitude > 8 and (os.clock() - t0) < 8 do
                    local arrived = tpTo(hrp, npcGoal, false, 0.04)
                    if arrived then break end
                    task.wait(0.03)
                end
                pcall(function() hrp.CFrame = CFrame.new(npcGoal, targetNpc.root.Position) end)
                local pr = targetNpc.model:FindFirstChildWhichIsA("ProximityPrompt", true)
                if pr and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
                local cd = targetNpc.model:FindFirstChildWhichIsA("ClickDetector", true)
                if cd and typeof(fireclickdetector) == "function" then pcall(fireclickdetector, cd) end
                task.wait(0.35)
                updateShopLog("Shop: Đã tới " .. targetNpc.model.Name .. ", đang tự động mua " .. tostring(display) .. "...")
            else
                updateShopLog("Shop: Không thấy NPC '" .. tostring(display) .. "' đang load, thử mua từ xa...")
            end

            local guiHit = tryClickShopGui(item or display)
            if guiHit then
                updateShopLog("Shop [UI]: Đã mua qua " .. guiHit)
                return
            end

            local rems = ShopSystem.ScanRemotes(false)
            if #rems == 0 then
                rems = ShopSystem.ScanRemotes(true)
            end
            if #rems == 0 then
                updateShopLog("Shop: Không tìm thấy Remote mua hàng. Hãy bấm 'Quét Remote & NPC Shop'.")
                return
            end

            local responses = {}
            local successHit = false

            for _, rem in ipairs(rems) do
                local lowName = string.lower(rem.Name)
                local packs = {}
                if lowName == "commf_" or lowName == "comme" then
                    if item then
                        table.insert(packs, { cmd, item })
                        table.insert(packs, { cmd, item, true })
                        table.insert(packs, { "BuyItem", item })
                        table.insert(packs, { "Purchase", item })
                    else
                        table.insert(packs, { cmd })
                        table.insert(packs, { cmd, true })
                        if display then table.insert(packs, { "BuyFightingStyle", display }) end
                    end
                elseif spec.kind == "item" and item then
                    -- Dedicated Buy/Shop remote: never double-pass "BuyItem" as item name
                    table.insert(packs, { item })
                    table.insert(packs, { "Buy", item })
                    table.insert(packs, { cmd, item })
                    table.insert(packs, { { Item = item, Name = item } })
                elseif spec.kind == "gacha" then
                    table.insert(packs, { "Cousin", "Buy" })
                    table.insert(packs, { "Buy" })
                    table.insert(packs, { "Roll" })
                elseif item then
                    table.insert(packs, { cmd, item })
                    table.insert(packs, { item })
                else
                    table.insert(packs, { cmd })
                    if display then table.insert(packs, { display }) end
                    table.insert(packs, { true })
                end

                local okRes, txt = invokeCandidate(rem, packs)
                if okRes and txt then
                    table.insert(responses, rem.Name .. " -> " .. txt)
                    if txt ~= "Fired" then
                        successHit = true
                        break
                    end
                end
            end

            if successHit or #responses > 0 then
                updateShopLog("Shop (" .. tostring(display) .. "):\n" .. table.concat(responses, "\n"))
            else
                updateShopLog("Shop (" .. tostring(display) .. "): Đã thử tại NPC nhưng server trả nil/từ chối.\nKiểm tra tiền/điều kiện hoặc bấm 'Quét Remote & NPC Shop'.")
            end
        end)
    end

    function ShopSystem.BuildSwordList()
        local base = { "Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana", "Pipe",
"Dual-Headed Blade", "Soul Cane", "Bisento", "Pole (1st Form)" }
        local seen, out = {}, {}
        for _, n in ipairs(base) do seen[n] = true; table.insert(out, n) end
        if type(SwordDataTable) == "table" then
            local extra = {}
            for k, _ in pairs(SwordDataTable) do
                if type(k) == "string" and not seen[k] then seen[k] = true; table.insert(extra, k) end
            end
            table.sort(extra)
            for _, k in ipairs(extra) do table.insert(out, k) end
        end
        return out
    end

    function ShopSystem.BuildGunList()
        local base = { "Slingshot", "Musket", "Flintlock", "Refined Slingshot", "Refined Musket",
"Refined Flintlock", "Cannon", "Kabucha" }
        local seen, out = {}, {}
        for _, n in ipairs(base) do seen[n] = true; table.insert(out, n) end
        if type(GunsDataTable) == "table" then
            local extra = {}
            for k, _ in pairs(GunsDataTable) do
                if type(k) == "string" and not seen[k] then seen[k] = true; table.insert(extra, k) end
            end
            table.sort(extra)
            for _, k in ipairs(extra) do table.insert(out, k) end
        end
        return out
    end

    function ShopSystem.RunDiagnostic()
        local rems = ShopSystem.ScanRemotes(true)
        local remNames = {}
        for i = 1, math.min(#rems, 10) do
            table.insert(remNames, rems[i].Name .. " (" .. rems[i].ClassName .. ")")
        end
        local npcs = findMatchingShopNpcs(nil)
        local npcNames = {}
        for i = 1, math.min(#npcs, 8) do
            table.insert(npcNames, npcs[i].model.Name)
        end
        local msg = "Remotes (" .. #rems .. "): " .. (#remNames > 0 and table.concat(remNames, ", ") or "Không có")
            .. "\nShop NPCs (" .. #npcs .. "): " .. (#npcNames > 0 and table.concat(npcNames, ", ") or
"Không có")
        updateShopLog(msg)
    end

    function ShopSystem.TeleportNearestShopNpc()
        local char = lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then updateShopLog("Chưa có nhân vật."); return end
        local npcs = findMatchingShopNpcs(nil)
        if #npcs == 0 then
            updateShopLog("Không tìm thấy NPC Shop/Dealer nào đang load.")
            return
        end
        local best, bestD = nil, math.huge
        for _, entry in ipairs(npcs) do
            local d = (entry.root.Position - hrp.Position).Magnitude
            if d < bestD then bestD = d; best = entry end
        end
        if best then
            pcall(function() hrp.CFrame = best.root.CFrame * CFrame.new(0, 0, 4) end)
            local pr = best.model:FindFirstChildWhichIsA("ProximityPrompt", true)
            if pr and typeof(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
            local cd = best.model:FindFirstChildWhichIsA("ClickDetector", true)
            if cd and typeof(fireclickdetector) == "function" then pcall(fireclickdetector, cd) end
            updateShopLog("Đã TP & mở NPC: " .. best.model.Name)
        end
    end
end

-- Platform Layout, Language & Config Persistence
local ConfigInfoLabel = nil
local function ApplyPlatformLayout(mode, preservePosition)
    if mode then State.PlatformMode = mode end
    local mobile, mSize, mPos, btnSz, sideW = getTargetMenuMetrics()
    local targetSize = (preservePosition and State.CustomSize) or mSize
    if State.MenuOpen then
        MainFrame.Size = targetSize
    end
    if preservePosition then
        MainFrame.Position = ClampGuiToViewport(MainFrame, MainFrame.Position)
        ToggleBtn.Position = ClampGuiToViewport(ToggleBtn, ToggleBtn.Position)
    else
        State.CustomSize = nil
        MainFrame.Position = ClampGuiToViewport(MainFrame, mPos)
        ToggleBtn.Position = mobile and UDim2.new(0.02, 0, 0.14, 0) or UDim2.new(0.03, 0, 0.22,
0)
    end
    ToggleBtn.Size = UDim2.new(0, btnSz, 0, btnSz)
    SidebarPanel.Size = UDim2.new(0, sideW, 1, 0)
    ContentPanel.Size = UDim2.new(1, -(sideW + PanelGap), 1, 0)
    ContentPanel.Position = UDim2.new(0, sideW + PanelGap, 0, 0)
    local pillW = mobile and 112 or 174
    StatusPill.Size = UDim2.new(0, pillW, 0, 24)
    StatusPill.Position = UDim2.new(1, -(pillW + 10), 0.5, -12)
    TopTitle.Size = UDim2.new(1, -(pillW + 40), 1, 0)
    TopTitle.Text = ActiveTabTitle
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
    for _, t in ipairs(UIRegistry.Tabs) do
        if Pages[t.fallback] and Pages[t.fallback].Visible then
            ActiveTabTitle = tr(t.key, t.fallback)
        end
        t.btn.Text = "  " .. tr(t.key, t.fallback)
    end
    TopTitle.Text = ActiveTabTitle
    for _, sec in ipairs(UIRegistry.Sections) do
        if sec.key then sec.lbl.Text = tr(sec.key, sec.fallback) end
    end
    for _, tg in ipairs(UIRegistry.Toggles) do
        if tg.key then tg.lbl.Text = tr(tg.key, tg.fallback) end
    end
    for _, sp in ipairs(UIRegistry.Steppers) do
        if sp.key then
            local curVal = sp.getter and sp.getter() or 0
            sp.setVisual(curVal)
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
    ApplyFontProfile(State.FontStyle)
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
        AttackMode = State.AttackMode,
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
        ESP_Boss = State.ESP_Boss,
        Language = State.Language,
        PlatformMode = State.PlatformMode,
        FontStyle = State.FontStyle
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
    if State.FarmMode == "Farm Level (+Quest)" or State.FarmMode == "Farm Candy" then
State.FarmMode = "Farm Level" end
    State.FlySpeed = math.clamp(tonumber(State.FlySpeed) or 300, 100, 400)
    State.AntiDesync = true
    State.FastAttack = true
    if State.AttackMode ~= "Fast Attack" and State.AttackMode ~= "Legit Attack" then
        State.AttackMode = "Fast Attack"
    end
    State.FastAttackDelay = (State.AttackMode == "Legit Attack") and 0.75 or 0.25
    cachedMob, cachedRoot = nil, nil
    RefreshAllUIState()
    local msg = (State.Language == "EN") and "Config applied!" or "Đã áp dụng Config!"
    StatusPill.Text = msg
    if ConfigInfoLabel then ConfigInfoLabel.Text = msg end
end

-- Populate Tabs
-- 1. TabFarm
AddSection(TabFarm, "FARM LEVEL & BOSS", "sec_farm_main")
AddToggle(TabFarm, "Bật Auto Farm", false, function(v)
    State.FarmEnabled = v
    if not v and not State.AutoFarmBoss then
        cachedMob, cachedRoot = nil, nil
        State.MasteryAimPos = nil
        State.ActiveMobHum = nil
        StatusPill.Text = "Đã tắt"
    end
end, "lbl_auto_farm", function() return State.FarmEnabled end)
QuestDiagLabel = AddInfoBox(TabFarm, "Quest: Sẵn sàng.")

AddCollapsibleDropdown(TabFarm, "Chế Độ Farm", function()
    return { "Farm Level", "Farm Near" }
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

AddCollapsibleDropdown(TabFarm, "Chọn Boss", getBossChoices, function(x) return x end,
function(bossName)
    State.SelectedBoss = bossName
    cachedMob, cachedRoot = nil, nil
end, "lbl_select_boss", function() return State.SelectedBoss end)

AddSection(TabFarm, "CÁCH ĐÁNH & VŨ KHÍ", "sec_farm_atk")
AddCollapsibleDropdown(TabFarm, "Chọn Vũ Khí", getInventoryTools, function(x) return x end,
function(toolName)
    State.SelectedTool = toolName
end, "lbl_select_tool", function() return State.SelectedTool end)

AddCollapsibleDropdown(TabFarm, "Cách Đánh", function()
    return { "Fast Attack", "Legit Attack" }
end, function(x) return x end, function(mode)
    State.AttackMode = mode
    State.FastAttackDelay = (mode == "Legit Attack") and 0.75 or 0.25
    StatusPill.Text = (mode == "Legit Attack") and "Legit Attack (chậm, an toàn)" or "Fast Attack"
end, "lbl_attack_mode", function() return State.AttackMode end)


AddSection(TabFarm, "CHEST & FRUIT", "sec_farm_loot")
AddToggle(TabFarm, "Auto Farm Chest", false, function(v)
    State.AutoChest = v
    if not v then
        RestoreAllChests()
        StatusPill.Text = tr("status_ready")
    end
end, "lbl_auto_chest", function() return State.AutoChest end)

AddCollapsibleDropdown(TabFarm, "Chế Độ Chest", function()
    return { "Bay đến Chest (Fly)", "TP Chest đến người" }
end, function(x) return x end, function(mode)
    State.ChestMode = mode
    if mode ~= "TP Chest đến người" then
        RestoreAllChests()
    end
    StatusPill.Text = "Chest: " .. mode
end, "lbl_chest_mode", function() return State.ChestMode end)

AddToggle(TabFarm, "Tự Động Nhặt Fruit", false, function(v) State.AutoFruit = v end,
"lbl_auto_fruit", function() return State.AutoFruit end)

AddSection(TabFarm, "FARM HAKI QUAN SÁT (KEN)", "sec_combat_ken")
AddToggle(TabFarm, "Auto Farm Haki Quan Sát (Ken + Rejoin 0 Dodge)", false, function(v)
    State.AutoFarmKen = v
    if v then
        KenFarm.start()
    else
        KenFarm.stop()
    if ShipFly and ShipFly.Stop then ShipFly.Stop() end
        StatusPill.Text = "Đã tắt Ken Farm"
        if KenInfoLabel then KenInfoLabel.Text = "Ken Farm: Đã tắt." end
    end
end, "lbl_auto_ken", function() return State.AutoFarmKen end)
KenInfoLabel = AddInfoBox(TabFarm, "Ken Farm: Sẵn sàng (Mục tiêu: Galley Captain | Tự Rejoin khi 0 Dodge).")

-- 2. TabMastery
AddToggle(TabMastery, "Bật Auto Farm Mastery (Z/X/C/V)", false, function(v) State.AutoMastery
= v end, "lbl_auto_mastery", function() return State.AutoMastery end)
AddToggle(TabMastery, "Cày Max Mastery Tất Cả Kiếm/Võ", false, function(v)
State.AutoMaxAllMastery = v end, "lbl_auto_max_all", function() return
State.AutoMaxAllMastery end)
AddStepper(TabMastery, "Mục Tiêu Mastery", State.MaxMasteryTarget, 50, 100, 600, "Mas",
function(v) State.MaxMasteryTarget = v end, "lbl_max_mastery_target", function() return
State.MaxMasteryTarget end)
AddCollapsibleDropdown(TabMastery, "Loại Vũ Khí Mastery", function()
    return { "Trái Ác Quỷ (Fruit)", "Kiếm (Sword)", "Võ (Melee)", "Súng (Gun)", "Dùng Vũ Khí Đang Chọn" }
end, function(x) return x end, function(t) State.MasteryTargetType = t end, "lbl_mastery_type",
function() return State.MasteryTargetType end)
AddToggle(TabMastery, "Đánh Melee trước (HP yếu mới đổi)", false, function(v)
State.MasteryChipFirst = v end, "lbl_mastery_chip", function() return State.MasteryChipFirst
end)
AddStepper(TabMastery, "Máu Đổi Tool (%)", State.MasteryKillPercent, 5, 10, 95, "%",
function(v) State.MasteryKillPercent = v end, "lbl_mastery_pct", function() return
State.MasteryKillPercent end)
for _, keyName in ipairs({ "Z", "X", "C", "V" }) do
    AddToggle(TabMastery, "Dùng Skill [" .. keyName .. "]", State.MasteryKeys[keyName],
function(v) State.MasteryKeys[keyName] = v end)
end
ApplyTabLockOverlay(TabMastery, "MASTERY • CHƯA MỞ", "Khu vực Farm Mastery đang bị khoá tạm thời.\nSẽ được mở lại trong bản cập nhật sau.")

-- 3. TabStats
AddToggle(TabStats, "Auto Nâng Chỉ Số", false, function(v) State.AutoStat = v end,
"lbl_auto_stat", function() return State.AutoStat end)
AddStepper(TabStats, "Số Điểm Nâng", State.StatAmount, 10, 10, 500, "pts", function(v)
State.StatAmount = v end, "lbl_stat_amount", function() return State.StatAmount end)
for _, sName in ipairs({ "Melee", "Defense", "Sword", "Gun", "Blox Fruit" }) do
    AddToggle(TabStats, "Cộng: " .. sName, State.Stats[sName], function(v) State.Stats[sName]
= v end)
end

-- 4. TabCandy
AddInfoBox(TabCandy, (State.Language == "EN") and "Event tab ready." or "Tab Sự Kiện sẵn sàng.")
ApplyTabLockOverlay(TabCandy, "SỰ KIỆN • CHƯA MỞ", "Khu vực Sự Kiện hiện đang bị khoá.\nVui lòng quay lại khi sự kiện mở.")

-- 5. TabConfig
AddStepper(TabConfig, "Độ Cao Farm", State.FarmHeight, 1, 4, 25, "studs", function(v)
State.FarmHeight = v end, "lbl_farm_height", function() return State.FarmHeight end)
AddCollapsibleDropdown(TabConfig, "Tốc Độ Di Chuyển", function()
    return { "100", "200", "300", "400" }
end, function(x) return x end, function(val)
    State.FlySpeed = math.clamp(tonumber(val) or 300, 100, 400)
    StatusPill.Text = "Fly: " .. tostring(State.FlySpeed)
end, "lbl_fly_speed", function() return tostring(math.clamp(State.FlySpeed, 100, 400)) end)

AddSection(TabConfig, "GIAO DIỆN & FONT", "sec_cfg_ui")
AddCollapsibleDropdown(TabConfig, "Kiểu Font Chữ", function()
    return { "BuilderSans", "GothamSSm", "Nunito", "RobotoMono" }
end, function(x) return x end, function(fontName)
    ApplyFontProfile(fontName)
    StatusPill.Text = "Font: " .. fontName
end, "lbl_font_style", function() return State.FontStyle end)

AddCollapsibleDropdown(TabConfig, "Ngôn Ngữ", function()
    return { "Tiếng Việt", "English" }
end, function(x) return x end, function(sel)
    ApplyLanguage((sel == "English") and "EN" or "VI")
end, "lbl_language", function() return (State.Language == "EN") and "English" or "Tiếng Việt"
end)

AddCollapsibleDropdown(TabConfig, "Giao Diện (PC/Mobile)", function()
    return { "Auto", "PC", "Mobile" }
end, function(x) return x end, function(mode)
    ApplyPlatformLayout(mode)
    StatusPill.Text = "UI: " .. mode
end, "lbl_platform_mode", function() return State.PlatformMode end)

AddSection(TabConfig, "LƯU / TẢI CẤU HÌNH", "sec_cfg_save")
AddButton(TabConfig, "Lưu Config (Save)", SaveConfig, "lbl_cfg_save")
AddButton(TabConfig, "Dùng Config (Use)", UseConfig, "lbl_cfg_use")
ConfigInfoLabel = AddInfoBox(TabConfig, tr("lbl_cfg_ready"))

AddSection(TabConfig, "TIỆN ÍCH", "sec_cfg_utils")
do
    local BuiltInGameCodes = {
        "EASTEREXP",
        "SUB2GAMERROBOT_EXP1",
        "Sub2Fer999",
        "Enyu_is_Pro",
        "JCWK",
        "StarcodeHEO",
        "MagicBUS",
        "KittGaming",
        "Sub2CaptainMaui",
        "Sub2OfficialNoobie",
        "TheGreatAce",
        "Sub2NoobMaster123",
        "Sub2Daigrock",
        "Axiore",
        "StrawHatMaine",
        "TantaiGaming",
        "Bluxxy",
        "KITT_RESET",
        "Sub2UncleKizaru",
        "SUB2GAMERROBOT_RESET1",
        "BIGNEWS",
        "fudd10",
        "fudd10_V2",
        "Chandler"
    }
    local CustomCodeBox = Instance.new("TextBox", TabConfig)
    CustomCodeBox.Size = UDim2.new(1, -2, 0, 54)
    CustomCodeBox.BackgroundColor3 = Theme.GlassCard
    CustomCodeBox.BackgroundTransparency = 0
    CustomCodeBox.PlaceholderText = "Dán code Project Remastered (dấu phẩy hoặc xuống dòng)"
    CustomCodeBox.Text = ""
    CustomCodeBox.TextSize = 11.5
    CustomCodeBox.TextColor3 = Theme.Text
    CustomCodeBox.PlaceholderColor3 = Theme.Muted
    CustomCodeBox.TextWrapped = true
    CustomCodeBox.ClearTextOnFocus = false
    CustomCodeBox.MultiLine = true
    CustomCodeBox.ZIndex = 13
    SetFont(CustomCodeBox, false)
    Instance.new("UICorner", CustomCodeBox).CornerRadius = UDim.new(0, 10)
    MakeStroke(CustomCodeBox, Theme.Border, 1, 0)
    do
        local cbPad = Instance.new("UIPadding", CustomCodeBox)
        cbPad.PaddingLeft = UDim.new(0, 10)
        cbPad.PaddingRight = UDim.new(0, 10)
        cbPad.PaddingTop = UDim.new(0, 6)
        cbPad.PaddingBottom = UDim.new(0, 6)
    end

    local CodeInfoLabel = nil
    local redeemingBusy = false

    local function getActiveCodesList()
        local list, seen = {}, {}
        local function push(raw)
            local c = string.gsub(tostring(raw or ""), "^%s*(.-)%s*$", "%1")
            if c ~= "" and not seen[c] then seen[c] = true; table.insert(list, c) end
        end
        for _, c in ipairs(BuiltInGameCodes) do push(c) end
        for token in string.gmatch(CustomCodeBox.Text, "[^,\r\n]+") do push(token) end
        return list
    end

    local function redeemAllCodes()
        if redeemingBusy then return end
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local rem = remotes and (remotes:FindFirstChild("Redeem") or
remotes:FindFirstChild("RedeemCode") or remotes:FindFirstChild("Codes"))
        if not rem then
            for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
                if obj:IsA("RemoteFunction") or obj:IsA("RemoteEvent") then
                    local low = string.lower(obj.Name)
                    if string.find(low, "redeem", 1, true) or string.find(low, "promo", 1, true)
                        or (string.find(low, "code", 1, true) and not string.find(low, "decode", 1, true) and not string.find(low, "encode", 1, true)) then
                        rem = obj; break
                    end
                end
            end
        end
        if not rem then
            local msg = (State.Language == "EN") and "Codes: Redeem remote not found." or
"Code: Không tìm thấy Remote Redeem."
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
                        if CodeInfoLabel then CodeInfoLabel.Text = string.format("[%d/%d] %s -> %s", i,
total, code, tostring(res or "OK")) end
                    end
                elseif rem:IsA("RemoteEvent") then
                    if pcall(rem.FireServer, rem, code) then okCount = okCount + 1 end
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
                if n ~= "idle" and n ~= "walk" and n ~= "run" and n ~= "jump" and n ~= "fall" and n ~=
"climb" and n ~= "swim" then
                    track:AdjustSpeed(0); track:Stop(0)
                end
            end)
        end
    end

    AddToggle(TabConfig, "Ẩn Hiệu Ứng Hoạt Ảnh Đánh (Client)", false, function(v)
        State.HideAttackAnim = v
        if v then stopLocalAttackAnims() end
    end, "lbl_hide_anim", function() return State.HideAttackAnim end)

    AddToggle(TabConfig, "Loại Bỏ Camera Shake", false, function(v)
        State.NoCameraShake = v
        if v then
            disableCameraShakerModule()
        else
            restoreCameraShakerModule()
        end
    end, "lbl_no_shake", function() return State.NoCameraShake end)

    AddButton(TabConfig, "Tự Động Nhập Tất Cả Code", redeemAllCodes, "lbl_redeem_codes")
    CodeInfoLabel = AddInfoBox(TabConfig, "Code: Đã tích hợp sẵn bộ code x2 EXP / Reset. Có thể dán thêm code riêng ở ô trên rồi bấm nhập.")
    AddToggle(TabConfig, "Fix Lag (FPS Boost)", false, function(v)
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
end

-- 6. TabIsland
AddCollapsibleDropdown(TabIsland, "Cách Di Chuyển", function()
    return { "Instant (TP)", "Bay (Fly)", "Bay Thuyền (Ship Fly)" }
end, function(x) return x end, function(mode)
    State.TravelMode = mode
    StatusPill.Text = mode
end, "lbl_travel_mode", function() return State.TravelMode end)

local function getAllMapIslands()
    local list, seen = {}, {}
    local function addIsland(name, pos)
        if not name or not pos then return end
        local key = string.lower(tostring(name))
        key = string.gsub(key, "%b()", "")
        key = string.gsub(key, "^%s+", "")
        key = string.gsub(key, "%s+$", "")
        if key == "" or seen[key] then return end
        seen[key] = true
        table.insert(list, { island = tostring(name), pos = pos })
    end

    for _, s in ipairs(stages) do
        addIsland(s.island, s.pos)
    end

    local function getObjPos(obj)
        if obj:IsA("BasePart") then return obj.Position end
        if obj:IsA("Model") then
            local ok, cf = pcall(function() return obj:GetPivot() end)
            if ok and cf then return cf.Position end
        end
        if obj:IsA("Folder") then
            local bp = obj:FindFirstChildWhichIsA("BasePart", true)
            if bp then return bp.Position end
        end
        return nil
    end

    local wo = Workspace:FindFirstChild("_WorldOrigin")
    local scanFolders = {
        wo and wo:FindFirstChild("Locations"),
        Workspace:FindFirstChild("Locations"),
        Workspace:FindFirstChild("Islands"),
        Workspace:FindFirstChild("Map")
    }
    for _, folder in ipairs(scanFolders) do
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                local low = string.lower(child.Name)
                if not string.find(low, "water", 1, true)
                    and not string.find(low, "sea", 1, true)
                    and not string.find(low, "spawn", 1, true)
                    and not string.find(low, "border", 1, true)
                    and not string.find(low, "ocean", 1, true) then
                    local p = getObjPos(child)
                    if p then addIsland(child.Name, p) then addIsland(child.Name, p) end
                end
            end
        end
    end

    local extraIslands = {
        { "Middle Town", Vector3.new(-655.0, 8.0, 1437.0) },
        { "Pirate Starter Island", Vector3.new(1041.0, 16.0, 1425.0) },
        { "Prison", Vector3.new(4854.0, 6.0, 740.0) },
        { "Underwater City (Fishman Portal)", FISHMAN_ENTRY.Position },
        { "Skylands (Main)", Vector3.new(-4945.0, 277.0, -2785.0) },
        { "Upper Skylands", Vector3.new(-7859.0, 5545.0, -381.0) },
        { "Frozen Village", Vector3.new(1316.0, 89.0, -1396.0) },
        { "Fountain City", Vector3.new(5483.0, 54.0, 4059.0) }
    }
    for _, ex in ipairs(extraIslands) do
        addIsland(ex[1], ex[2])
    end

    return list
end

AddCollapsibleDropdown(TabIsland, "Chọn Đảo", getAllMapIslands, function(s) return
s.island end, function(s)
    State.SelectedIsland = s
end, "lbl_select_island", function() return State.SelectedIsland and State.SelectedIsland.island
or "" end)

AddToggle(TabIsland, "TP Đến Đảo Đã Chọn", false, function(v) State.FlyToIsland = v end,
"lbl_fly_island", function() return State.FlyToIsland end)

AddCollapsibleDropdown(TabIsland, "Chọn Player", function()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do if p ~= lp then table.insert(list, p) end end
    return list
end, function(p) return p.Name end, function(p) State.SelectedPlayer = p end,
"lbl_select_player", function() return State.SelectedPlayer and State.SelectedPlayer.Name or ""
end)

AddToggle(TabIsland, "TP Đến Player Đã Chọn", false, function(v) State.FlyToPlayer = v end,
"lbl_fly_player", function() return State.FlyToPlayer end)

-- 7. TabCombat
AddSection(TabCombat, "PVP", "sec_combat_pvp")
AddToggle(TabCombat, "Aim Chiêu (Skill Aim)", false, function(v) State.SkillAim = v end,
"lbl_skill_aim", function() return State.SkillAim end)
AddToggle(TabCombat, "No Cooldown Skill", false, function(v) State.NoCooldown = v end,
"lbl_no_cd", function() return State.NoCooldown end)

-- 8. TabShop
AddSection(TabShop, "VÕ & HAKI", "sec_shop_styles")
AddButton(TabShop, "Mua Black Leg", function() ShopSystem.Buy({ kind = "style", cmd =
"BuyBlackLeg", label = "Black Leg" }) end)
AddButton(TabShop, "Mua Electro", function() ShopSystem.Buy({ kind = "style", cmd =
"BuyElectro", label = "Electro" }) end)
AddButton(TabShop, "Mua Fishman Karate", function() ShopSystem.Buy({ kind = "style", cmd =
"BuyFishmanKarate", label = "Fishman Karate" }) end)
AddButton(TabShop, "Mua Superhuman", function() ShopSystem.Buy({ kind = "style", cmd =
"BuySuperhuman", label = "Superhuman" }) end)
AddButton(TabShop, "Mua Haki Nhảy (Geppo)", function() ShopSystem.Buy({ kind = "haki",
cmd = "BuyHaki", item = "Geppo", label = "Geppo" }) end)
AddButton(TabShop, "Mua Haki Tốc Biến (Soru)", function() ShopSystem.Buy({ kind = "haki",
cmd = "BuyHaki", item = "Soru", label = "Soru" }) end)
AddButton(TabShop, "Mua Haki Vũ Trang (Buso)", function() ShopSystem.Buy({ kind = "haki",
cmd = "BuyHaki", item = "Buso", label = "Buso Haki" }) end)
AddButton(TabShop, "Mua Ken Haki (Observation)", function() ShopSystem.Buy({ kind = "ken",
cmd = "KenTalk", item = "Buy", label = "Ken Haki" }) end)

AddSection(TabShop, "KIẾM, SÚNG & TRÁI", "sec_shop_weapons")
do
    local shopSwords = ShopSystem.BuildSwordList()
    local shopGuns = ShopSystem.BuildGunList()
    local selectedShopSword = shopSwords[1]
    local selectedShopGun = shopGuns[1]

    AddCollapsibleDropdown(TabShop, "Chọn Kiếm Mua", function() return shopSwords end,
function(x) return x end, function(item)
        selectedShopSword = item
    end, "lbl_select_sword", function() return selectedShopSword end)
    AddButton(TabShop, "Mua Kiếm Đã Chọn", function()
        ShopSystem.Buy({ kind = "item", cmd = "BuyItem", item = selectedShopSword, label =
selectedShopSword })
    end, "lbl_buy_sword")

    AddCollapsibleDropdown(TabShop, "Chọn Súng Mua", function() return shopGuns end,
function(x) return x end, function(item)
        selectedShopGun = item
    end, "lbl_select_gun", function() return selectedShopGun end)
    AddButton(TabShop, "Mua Súng Đã Chọn", function()
        ShopSystem.Buy({ kind = "item", cmd = "BuyItem", item = selectedShopGun, label =
selectedShopGun })
    end, "lbl_buy_gun")

    AddButton(TabShop, "Random Trái Ác Quỷ (Từ Xa)", function()
        ShopSystem.Buy({ kind = "gacha", cmd = "Cousin", item = "Buy", label = "Random Fruit" })
    end, "lbl_random_fruit")
end

AddSection(TabShop, "KIỂM TRA REMOTE SHOP", "sec_shop_diag")
AddButton(TabShop, "Quét Toàn Bộ Remote & NPC Shop", ShopSystem.RunDiagnostic,
"lbl_shop_scan")
AddButton(TabShop, "TP Đến NPC Shop / Dealer Gần Nhất",
ShopSystem.TeleportNearestShopNpc)
ShopInfoLabel = AddInfoBox(TabShop, "Trạng thái Shop: Sẵn sàng.")

-- 9. TabESP
AddToggle(TabESP, "ESP Người Chơi", false, function(v) State.ESP_Player = v; RefreshESP()
end, "lbl_esp_player", function() return State.ESP_Player end)
AddToggle(TabESP, "ESP Boss", false, function(v) State.ESP_Boss = v; RefreshESP() end,
"lbl_esp_boss", function() return State.ESP_Boss end)

-- 11. TabInfo
do
    local InfoNameBox = AddInfoBox(TabInfo, "")
    local InfoLevelBox = AddInfoBox(TabInfo, "")
    local InfoStatusBox = AddInfoBox(TabInfo, "")

    local function refreshPlayerInfo()
        local lv = getLv()
        local disp = lp.DisplayName or lp.Name
        if State.Language == "EN" then
            InfoNameBox.Text = string.format("Player Name: %s\nUsername: @%s", disp, lp.Name)
            InfoLevelBox.Text = string.format("Level: %d\nIsland Stage: %s", lv, getStage(lv).island)
            InfoStatusBox.Text = string.format("Mode: %s | Attack: %s (%.2fs)\nUI Layout: %s | Font: %s", State.FarmMode, State.AttackMode, State.FastAttackDelay, State.PlatformMode, State.FontStyle)
        else
            InfoNameBox.Text = string.format("Tên người chơi: %s\nTài khoản: @%s", disp,
lp.Name)
            InfoLevelBox.Text = string.format("Level hiện tại: %d\nKhu vực: %s", lv,
getStage(lv).island)
            InfoStatusBox.Text = string.format("Chế độ: %s | Đánh: %s (%.2fs)\nGiao diện: %s | Font: %s",
State.FarmMode, State.AttackMode, State.FastAttackDelay, State.PlatformMode, State.FontStyle)
        end
    end

    refreshPlayerInfo()
    task.spawn(function()
        while ScreenGui.Parent do
            task.wait(1.5)
            if TabInfo.Visible then refreshPlayerInfo() end
        end
    end)
end

ApplyPlatformLayout(State.PlatformMode)
ApplyFontProfile(State.FontStyle)

-- Auto-resume Ken Farm if flag exists from previous rejoin
if type(isfile) == "function" then
    local okFlag, hasFlag = pcall(isfile, AUTO_KEN_FLAG)
    if okFlag and hasFlag then
        State.AutoFarmKen = true
        RefreshAllUIState()
        KenFarm.start()
    end
end

local function CleanupAll()
    State.FarmEnabled = false
    State.AutoFarmBoss = false
    State.AutoChest = false
    RestoreAllChests()
    State.AutoFarmKen = false
    KenFarm.stop()
    pcall(function() RunService:UnbindFromRenderStep(shakeStepName) end)
    restoreCameraShakerModule()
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
        for _, name in ipairs({ "FROST_FRUIT_HOVER", "FROST_ANTIDESYNC_HOLD" }) do
            local bv = hrp:FindFirstChild(name)
            if bv then pcall(function() bv:Destroy() end) end
        end
    end
end
_env.FROST_HUB_CLEANUP = CleanupAll
ScreenGui.Destroying:Connect(CleanupAll)


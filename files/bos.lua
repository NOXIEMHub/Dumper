--[[
    ██╗   ██╗███████╗██╗  ██╗ ██████╗ ██████╗  █████╗
    ██║   ██║██╔════╝╚██╗██╔╝██╔═══██╗██╔══██╗██╔══██╗
    ██║   ██║█████╗   ╚███╔╝ ██║   ██║██████╔╝███████║
    ╚██╗ ██╔╝██╔══╝   ██╔██╗ ██║   ██║██╔══██╗██╔══██║
     ╚████╔╝ ███████╗██╔╝ ██╗╚██████╔╝██║  ██║██║  ██║
      ╚═══╝  ╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝
    NOXIUM HUB  -  UI v4.0  "Red & White" edition (เดิมชื่อ VEXORA)
    - ดีไซน์โทนแดง-ขาว สะอาดตา เท่ ๆ พร้อมโลโก้ N (ฝังในสคริปต์ ไม่ต้องอัปโหลดเอง)
    - เปลี่ยนภาษาได้ทันที (ไทย / English) แบบเรียลไทม์
    - ปรับขนาด UI อัตโนมัติตามหน้าจอ / DPI ของอุปกรณ์
    กด RightShift เพื่อเปิด / ปิดหน้าต่าง

    วิธีเพิ่มฟังก์ชันของคุณ (ดูท้ายหมวด FUNCTIONS):
        Toggle(Functions, { key="MyKey", title={th="ชื่อ", en="Name"}, desc={th="..", en=".."}, callback=function(v) end })
        * title / desc ใส่เป็น string ธรรมดา หรือเป็นตาราง {th=..., en=...} เพื่อให้เปลี่ยนภาษาตามได้
        * อย่าลืมเพิ่ม key ใหม่ในตาราง Defaults ด้วย
    วิธีเพิ่มภาษา: เพิ่มตารางใน I18N (เช่น I18N.ja = {...}) และเพิ่มใน Languages
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local StatsService = game:GetService("Stats")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local LocalizationService = game:GetService("LocalizationService")

local VERSION = "v4.0"

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--==================================================
-- FONT  (Gotham Black = ตัวหนา คม เท่)
--==================================================
local function FontOf(name, fallback)
    local ok, v = pcall(function()
        return Enum.Font[name]
    end)
    return (ok and v) or fallback
end
local FNT = {
    Title = FontOf("GothamBlack", Enum.Font.GothamBold),
    B = FontOf("GothamBold", Enum.Font.SourceSansBold),
    M = FontOf("GothamMedium", Enum.Font.SourceSans),
    R = FontOf("Gotham", Enum.Font.SourceSans),
}

--==================================================
-- THEME  (แดง - ขาว  + ดำ/เทาเงินเป็นตัวช่วย ให้เข้ากับโลโก้)
--==================================================
local function RGB(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local C = {
    Ink = RGB(36, 30, 40), -- เส้นขอบเข้ม (ใช้บางๆ)
    SkyTop = RGB(255, 240, 241), -- พื้นหลังหน้าต่าง: ชมพูจางมาก -> ขาว -> เทาอ่อน
    SkyMid = RGB(252, 252, 254),
    SkyBot = RGB(238, 239, 245),
    Card = RGB(255, 255, 255),
    CardShade = RGB(220, 221, 231),
    Card2 = RGB(244, 245, 249),
    Line = RGB(226, 227, 236),
    Accent = RGB(230, 36, 52), -- แดงหลัก
    AccentDark = RGB(162, 18, 36),
    AccentLight = RGB(255, 100, 108),
    RedSoft = RGB(255, 236, 238),
    Red = RGB(230, 36, 52),
    RedDark = RGB(162, 18, 36),
    RedLight = RGB(255, 100, 108),
    Dark = RGB(26, 26, 32),
    Dark2 = RGB(10, 10, 14),
    Yellow = RGB(247, 248, 252), -- (ชื่อเดิม) ตอนนี้เป็นสีขาวเงิน
    YellowDark = RGB(192, 195, 210),
    Green = RGB(52, 190, 110), -- ใช้เฉพาะสถานะ "ดี"
    GreenDark = RGB(26, 140, 78),
    Text = RGB(26, 26, 34),
    Sub = RGB(92, 94, 110),
    Muted = RGB(150, 152, 168),
    White = Color3.new(1, 1, 1),
    Off = RGB(208, 210, 222),
    Good = RGB(40, 180, 96),
    Warn = RGB(236, 160, 16),
    Bad = RGB(232, 62, 74),
}

--==================================================
-- LANGUAGES  (เปลี่ยนภาษาเรียลไทม์)
--==================================================
local Languages = {
    { id = "th", name = "ไทย", short = "TH", color = C.Red },
    { id = "en", name = "English", short = "EN", color = C.Accent },
}
local LangIds = {}
for i, l in ipairs(Languages) do
    LangIds[i] = l.id
end

local I18N = {}

I18N.th = {
    nav_home = "หน้าหลัก",
    nav_functions = "ฟังก์ชัน",
    nav_settings = "ตั้งค่า",
    nav_about = "เกี่ยวกับ",
    sub_home = "ภาพรวมและข้อมูลเซิร์ฟเวอร์",
    sub_functions = "เปิด / ปิดได้ทันที  •  เซฟอัตโนมัติ  •  ค้นหาจากแถบด้านบน",
    sub_settings = "ปรับแต่ง NOXIUM Hub  •  เปลี่ยนแล้วเซฟทันที",
    sub_about = "NOXIUM Hub  " .. VERSION,
    search_ph = "ค้นหาฟังก์ชัน...",
    greet_morning = "อรุณสวัสดิ์",
    greet_afternoon = "สวัสดีตอนบ่าย",
    greet_evening = "สวัสดีตอนเย็น",
    greet_night = "ราตรีสวัสดิ์",
    hud_players = "ผู้เล่น",
    hud_time = "เวลาในเซิร์ฟ",
    hud_fps = "FPS",
    hud_ping = "PING",
    hud_active = "เปิดอยู่",
    q_rejoin = "Rejoin คนน้อย",
    q_place = "คัดลอก Place ID",
    q_job = "คัดลอก Job ID",
    toast_place = "คัดลอก Place ID แล้ว",
    toast_job = "คัดลอก Job ID แล้ว",
    toast_noclip = "executor ไม่รองรับคลิปบอร์ด",
    toast_rejoining = "กำลังเข้าเซิร์ฟเวอร์ใหม่...",
    toast_rejoin_fail = "Rejoin ไม่สำเร็จ",
    toast_lang = "เปลี่ยนภาษาเป็น %s",
    toast_ready = "NOXIUM Hub %s พร้อมใช้งาน  •  กด RightShift เพื่อเปิด/ปิด",
    toast_reset = "รีเซ็ตการตั้งค่าแล้ว",
    map_loading = "กำลังโหลดข้อมูลแมพ...",
    map_by = "โดย %s",
    chip_players = "ผู้เล่น %d/%d",
    perf_title = "ประสิทธิภาพ (FPS)",
    perf_avg = "เฉลี่ย %d FPS",
    sec_main = "ฟังก์ชันหลัก",
    sec_extra = "ฟังก์ชันเสริม",
    sec_util = "ยูทิลิตี้",
    sec_system = "ระบบ",
    sec_language = "ภาษา",
    sec_display = "การแสดงผล",
    sec_config = "Config",
    sec_shortcuts = "ทางลัด",
    sec_info = "ข้อมูล",
    ex1_title = "ฟังก์ชันตัวอย่าง",
    ex1_desc = "เปิด / ปิดใช้งาน",
    exs_title = "ค่าตัวอย่าง",
    exs_desc = "ลากเพื่อปรับค่า",
    ex2_title = "ฟังก์ชันตัวอย่าง 2",
    ex2_desc = "ตัวอย่างการจัดกลุ่มแบบพับได้",
    afk_title = "Anti AFK",
    afk_desc = "กันโดนเตะเมื่อไม่ได้ขยับนาน",
    fb_title = "Full Bright",
    fb_desc = "ปรับแสงสว่างทั้งแมพ มองเห็นชัดตอนมืด",
    rj_title = "Rejoin เซิร์ฟเวอร์",
    rj_desc = "ย้ายไปเซิร์ฟคนน้อยสุด (ถ้าปิดโหมดนี้จะเข้าเซิร์ฟเดิม)",
    rj_btn = "REJOIN",
    sec_rejoin = "เซิร์ฟเวอร์",
    rjl_title = "Rejoin เซิร์ฟคนน้อยสุด",
    rjl_desc = "หาเซิร์ฟในแมพนี้ที่มีผู้เล่นน้อยที่สุด แล้วย้ายไปให้เอง",
    ar_title = "Auto Rejoin",
    ar_desc = "ถ้าหลุดหรือโดนเตะ จะเข้าเซิร์ฟคนน้อยให้อัตโนมัติ",
    toast_finding = "กำลังหาเซิร์ฟคนน้อยที่สุด...",
    toast_found = "พบเซิร์ฟ %d/%d คน กำลังย้าย...",
    toast_lowfail = "หาเซิร์ฟคนน้อยไม่ได้ ใช้ Rejoin ธรรมดาแทน",
    toast_dc_open = "คัดลอกลิงก์แล้ว และกำลังเปิดแอป Discord...",
    toast_dc_copy = "คัดลอกลิงก์ Discord แล้ว นำไปวางในแอป/เบราว์เซอร์ได้เลย",
    sec_community = "ชุมชน",
    dc_title = "ชุมชน Discord",
    dc_desc = "เข้าร่วมเพื่อรับอัปเดตและพูดคุยกับเพื่อนๆ",
    dc_btn = "JOIN",
    toast_auto = "หลุดจากเซิร์ฟ กำลัง Auto Rejoin...",
    lang_title = "ภาษา / Language",
    lang_desc = "สลับภาษาได้ทันที ไม่ต้องรีโหลด",
    sound_title = "เสียงเอฟเฟกต์",
    sound_desc = "เสียงตอนเปิด/ปิดเมนู กดสวิตช์ และเปลี่ยนแท็บ",
    fx_title = "เอฟเฟกต์ตกแต่ง",
    fx_desc = "เมฆ เหรียญ ประกายดาว (ปิดเพื่อเพิ่ม FPS)",
    stats_title = "แสดง FPS / MS",
    stats_desc = "กล่องเล็กลากย้ายตำแหน่งได้",
    scale_title = "ขนาดหน้าต่าง",
    scale_desc = "ปรับเพิ่ม/ลดจากขนาดอัตโนมัติที่พอดีกับหน้าจอ",
    dpi_title = "ขนาดอัตโนมัติ (DPI)",
    dpi_desc = "หน้าจอ %d×%d  •  สเกลรวม ×%.2f  •  %s",
    dev_touch = "สัมผัส",
    dev_pc = "คอมพิวเตอร์",
    autosave_title = "บันทึกอัตโนมัติ",
    nofile = "executor นี้ไม่รองรับการเขียนไฟล์",
    reset_label = "รีเซ็ตการตั้งค่าทั้งหมด",
    reset_confirm = "กดอีกครั้งเพื่อยืนยันการรีเซ็ต",
    save_idle = "Auto Save",
    save_saving = "กำลังบันทึก...",
    save_saved = "บันทึกแล้ว",
    save_failed = "บันทึกไม่ได้",
    save_unsupported = "ไม่รองรับไฟล์",
    on = "เปิด",
    off = "ปิด",
    done = "เสร็จ!",
    sc_key_title = "RightShift",
    sc_key_desc = "กดเพื่อ เปิด / ปิด หน้าต่าง NOXIUM Hub",
    sc_float_title = "ปุ่มลอย N",
    sc_float_desc = "แตะเพื่อเปิด/ปิด  •  กดค้างแล้วลากเพื่อย้ายตำแหน่ง",
    sc_top_title = "ลากแถบด้านบน",
    sc_top_desc = "ย้ายหน้าต่างได้  •  ปุ่มสี่เหลี่ยมเพื่อขยาย/ย่อ",
    sc_lang_title = "ปุ่มโลก",
    sc_lang_desc = "กดไอคอนโลกด้านบนเพื่อสลับภาษาทันที",
    info_dpi_title = "ปรับขนาดอัตโนมัติ",
    info_dpi_desc = "ขนาด UI ปรับตามความละเอียดและอุปกรณ์ของคุณ",
    info_save_title = "Auto Save",
    info_save_desc = "บันทึกที่ %s",
    about_line = "Premium Script Hub  •  %s",
    footer_hint = "RightShift = เปิด/ปิด",
    player_tag = "ผู้เล่น 1",
}

I18N.en = {
    nav_home = "Home",
    nav_functions = "Functions",
    nav_settings = "Settings",
    nav_about = "About",
    sub_home = "Overview & server info",
    sub_functions = "Toggle instantly  •  Auto-saved  •  Search from the top bar",
    sub_settings = "Customize NOXIUM Hub  •  Saved instantly",
    sub_about = "NOXIUM Hub  " .. VERSION,
    search_ph = "Search functions...",
    greet_morning = "Good morning",
    greet_afternoon = "Good afternoon",
    greet_evening = "Good evening",
    greet_night = "Good night",
    hud_players = "PLAYERS",
    hud_time = "SESSION",
    hud_fps = "FPS",
    hud_ping = "PING",
    hud_active = "ACTIVE",
    q_rejoin = "Low Server",
    q_place = "Copy Place ID",
    q_job = "Copy Job ID",
    toast_place = "Place ID copied",
    toast_job = "Job ID copied",
    toast_noclip = "Executor has no clipboard support",
    toast_rejoining = "Rejoining server...",
    toast_rejoin_fail = "Rejoin failed",
    toast_lang = "Language set to %s",
    toast_ready = "NOXIUM Hub %s ready  •  Press RightShift to toggle",
    toast_reset = "Settings reset",
    map_loading = "Loading map info...",
    map_by = "By %s",
    chip_players = "Players %d/%d",
    perf_title = "Performance (FPS)",
    perf_avg = "Avg %d FPS",
    sec_main = "Main",
    sec_extra = "Extras",
    sec_util = "Utilities",
    sec_system = "System",
    sec_language = "Language",
    sec_display = "Display",
    sec_config = "Config",
    sec_shortcuts = "Shortcuts",
    sec_info = "Info",
    ex1_title = "Example Function",
    ex1_desc = "Turn on / off",
    exs_title = "Example Value",
    exs_desc = "Drag to adjust",
    ex2_title = "Example Function 2",
    ex2_desc = "Example of a collapsible group",
    afk_title = "Anti AFK",
    afk_desc = "Prevents being kicked while idle",
    fb_title = "Full Bright",
    fb_desc = "Light up the whole map, see clearly in the dark",
    rj_title = "Rejoin Server",
    rj_desc = "Hop to the emptiest server (or rejoin this one if that mode is off)",
    rj_btn = "REJOIN",
    sec_rejoin = "Server",
    rjl_title = "Rejoin Emptiest Server",
    rjl_desc = "Finds the server with the fewest players in this map and hops to it",
    ar_title = "Auto Rejoin",
    ar_desc = "If you get disconnected or kicked, rejoin a low-pop server automatically",
    toast_finding = "Finding the emptiest server...",
    toast_found = "Found server %d/%d players, hopping...",
    toast_lowfail = "No low server found, using normal rejoin",
    toast_dc_open = "Link copied, opening the Discord app...",
    toast_dc_copy = "Discord link copied, paste it in the app or browser",
    sec_community = "Community",
    dc_title = "Discord Community",
    dc_desc = "Join for updates and chat with everyone",
    dc_btn = "JOIN",
    toast_auto = "Disconnected, auto rejoining...",
    lang_title = "Language / ภาษา",
    lang_desc = "Switch instantly, no reload needed",
    sound_title = "Sound Effects",
    sound_desc = "Sounds for opening, switches and tab changes",
    fx_title = "Visual Effects",
    fx_desc = "Clouds, coins, sparkles (turn off for more FPS)",
    stats_title = "Show FPS / MS",
    stats_desc = "Small draggable box",
    scale_title = "Window Size",
    scale_desc = "Fine-tune on top of the automatic screen fit",
    dpi_title = "Auto Scale (DPI)",
    dpi_desc = "Screen %d×%d  •  total scale ×%.2f  •  %s",
    dev_touch = "Touch",
    dev_pc = "Desktop",
    autosave_title = "Auto Save",
    nofile = "This executor can't write files",
    reset_label = "Reset all settings",
    reset_confirm = "Tap again to confirm reset",
    save_idle = "Auto Save",
    save_saving = "Saving...",
    save_saved = "Saved",
    save_failed = "Save failed",
    save_unsupported = "No file support",
    on = "ON",
    off = "OFF",
    done = "DONE!",
    sc_key_title = "RightShift",
    sc_key_desc = "Press to show / hide NOXIUM Hub",
    sc_float_title = "Floating N button",
    sc_float_desc = "Tap to toggle  •  Hold and drag to move",
    sc_top_title = "Drag the top bar",
    sc_top_desc = "Move the window  •  Square button to maximize / restore",
    sc_lang_title = "Globe button",
    sc_lang_desc = "Tap the globe at the top to switch language instantly",
    info_dpi_title = "Auto DPI scaling",
    info_dpi_desc = "UI size adapts to your screen and device",
    info_save_title = "Auto Save",
    info_save_desc = "Saved to %s",
    about_line = "Premium Script Hub  •  %s",
    footer_hint = "RightShift = toggle",
    player_tag = "PLAYER 1",
}

--==================================================
-- SOUND
--==================================================
local SND = {
    SWITCH = "rbxasset://sounds/switch.wav",
    BUTTON = "rbxasset://sounds/button.wav",
    PING = "rbxasset://sounds/electronicpingshort.wav",
    SNAP = "rbxasset://sounds/snap.wav",
    CLICK = "rbxasset://sounds/clickfast.wav",
    BASS = "rbxasset://sounds/bass.wav",
}

--==================================================
-- CONFIG  (Auto Save / Auto Load)
--==================================================
local CONFIG_FILE = "NOXIUM_HUB_Config.json"
local LEGACY_CONFIG_FILE = "VEXORA_HUB_Config.json" -- ไฟล์ตั้งค่าเดิม (ย้ายมาให้อัตโนมัติ)

local function DetectLang()
    local ok, id = pcall(function()
        return LocalizationService.RobloxLocaleId
    end)
    id = ok and string.lower(tostring(id)) or ""
    if string.sub(id, 1, 2) == "th" then
        return "th"
    end
    return "en"
end

local Defaults = {
    Language = DetectLang(),
    AntiAFK = false,
    AutoRejoin = false,
    RejoinLowest = true,
    FullBright = false,
    ExampleFunctionEnabled = false,
    ExampleFunction2Enabled = false,
    ExampleSlider = 50,
    SoundEnabled = true,
    StatsVisible = true,
    EffectsEnabled = true,
    UIScalePercent = 100,
    LastTab = "Home",
    WindowVisible = true,
    Maximized = false,
    CollapsedSections = "",
    WindowX = 0.5,
    WindowY = 0.5,
    FloatX = -1, -- -1 = ตำแหน่งเริ่มต้น (ซ้ายบน ใต้ปุ่ม Roblox)
    FloatY = -1,
    LayoutVersion = 2,
    StatsX = 0.5,
    StatsY = 0.045,
}

local Config = {}
for k, v in pairs(Defaults) do
    Config[k] = v
end

local LoadedFromFile = false

do
local function LoadConfig()
    if not (isfile and readfile) then
        return
    end
    local file = CONFIG_FILE
    local ok, exists = pcall(isfile, file)
    if not (ok and exists) then
        file = LEGACY_CONFIG_FILE
        ok, exists = pcall(isfile, file)
        if not (ok and exists) then
            return
        end
    end
    pcall(function()
        local data = HttpService:JSONDecode(readfile(file))
        if type(data) == "table" then
            for k, v in pairs(Defaults) do
                if type(data[k]) == type(v) then
                    Config[k] = data[k]
                end
            end
            LoadedFromFile = (file == CONFIG_FILE)
        end
    end)
end

LoadConfig()
end
for _, k in ipairs({ "WindowX", "WindowY" }) do
    Config[k] = math.clamp(Config[k], 0.05, 0.95)
end
if Config.LayoutVersion ~= Defaults.LayoutVersion then
    -- เลย์เอาต์ใหม่: รีเซ็ตตำแหน่งปุ่มลอยให้อยู่ซ้ายบน
    Config.FloatX, Config.FloatY = -1, -1
    Config.LayoutVersion = Defaults.LayoutVersion
end
for _, k in ipairs({ "FloatX", "FloatY" }) do
    if Config[k] >= 0 then
        Config[k] = math.clamp(Config[k], 0.02, 0.98)
    end
end
for _, k in ipairs({ "StatsX", "StatsY" }) do
    Config[k] = math.clamp(Config[k], 0.02, 0.98)
end
Config.UIScalePercent = math.clamp(Config.UIScalePercent, 60, 130)
if not I18N[Config.Language] then
    Config.Language = "en"
end

local SaveHooks = {}
local SaveConfig
do
local SaveToken = 0

local function Fire(state)
    for _, h in ipairs(SaveHooks) do
        pcall(h, state)
    end
end

local function WriteNow()
    if not writefile then
        return "unsupported"
    end
    local ok = pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
    end)
    return ok and "saved" or "failed"
end

SaveConfig = function(instant)
    SaveToken = SaveToken + 1
    local token = SaveToken
    Fire("saving")
    local function commit()
        if token ~= SaveToken then
            return
        end
        local result = WriteNow()
        Fire(result)
        if result == "saved" then
            task.delay(1.8, function()
                if token == SaveToken then
                    Fire("idle")
                end
            end)
        end
    end
    if instant then
        commit()
    else
        task.delay(0.3, commit)
    end
end

end

local function SetConfig(key, value)
    if Config[key] == value then
        return
    end
    Config[key] = value
    SaveConfig()
end

--==================================================
-- I18N ENGINE  (Res / Fmt / Bind / SetLanguage)
--==================================================
local Lang = Config.Language

-- แปลงข้อความตามภาษา: string = key ใน I18N (ถ้าไม่เจอใช้ข้อความนั้นเลย) | table {th=,en=} | function(lang)
local function Res(spec, lang)
    lang = lang or Lang
    local t = type(spec)
    if t == "function" then
        local ok, v = pcall(spec, lang)
        return ok and tostring(v) or ""
    elseif t == "table" then
        return tostring(spec[lang] or spec.en or spec.th or "")
    elseif t == "string" then
        local d = I18N[lang]
        return (d and d[spec]) or I18N.en[spec] or spec
    end
    return ""
end

-- ข้อความที่มีตัวแปร เช่น Fmt("map_by", name)
local function Fmt(key, ...)
    local args = table.pack(...)
    return function(lang)
        local base = Res(key, lang)
        local ok, s = pcall(string.format, base, table.unpack(args, 1, args.n))
        return ok and s or base
    end
end

local Binds = {}
local LangHooks = {}

local function Bind(obj, spec, prop)
    prop = prop or "Text"
    local function apply()
        obj[prop] = Res(spec)
    end
    apply()
    Binds[#Binds + 1] = { obj = obj, apply = apply }
    return apply
end

local function LangInfo(id)
    for _, l in ipairs(Languages) do
        if l.id == id then
            return l
        end
    end
    return Languages[1]
end

--==================================================
-- LOGO  (โลโก้ N ฝังในสคริปต์)
--   ลำดับการใช้งาน: LOGO_ASSET_ID (ถ้าใส่) -> ไฟล์ที่ฝังไว้ (ต้องมี writefile + getcustomasset) -> โลโก้วาดเองสำรอง
--==================================================
local LogoImage = nil
do
local LOGO_ASSET_ID = "" -- ถ้าอัปโหลดโลโก้ขึ้น Roblox แล้ว ใส่เช่น "rbxassetid://123456789"

local LOGO_B64 = [==[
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
]==]

local function B64Decode(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lut = {}
    for i = 1, 64 do
        lut[string.byte(chars, i)] = i - 1
    end
    data = string.gsub(data, "[^%w%+/=]", "")
    local out = {}
    for i = 1, #data, 4 do
        local a, b, c, d = string.byte(data, i, i + 3)
        local va, vb = lut[a], lut[b]
        local vc, vd = c and lut[c], d and lut[d]
        if not (va and vb) then
            break
        end
        local n = bit32.lshift(va, 18) + bit32.lshift(vb, 12) + bit32.lshift(vc or 0, 6) + (vd or 0)
        out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 16), 255))
        if vc then
            out[#out + 1] = string.char(bit32.band(bit32.rshift(n, 8), 255))
        end
        if vd then
            out[#out + 1] = string.char(bit32.band(n, 255))
        end
    end
    return table.concat(out)
end

    if LOGO_ASSET_ID ~= "" then
        LogoImage = LOGO_ASSET_ID
    elseif writefile and getcustomasset and isfile then
        pcall(function()
            local path = "NOXIUM_Logo_" .. tostring(#LOGO_B64) .. ".png"
            if not isfile(path) then
                writefile(path, B64Decode(LOGO_B64))
            end
            local id = getcustomasset(path)
            if id and id ~= "" then
                LogoImage = id
            end
        end)
    end
end

--==================================================
-- HELPERS
--==================================================
local Orders = setmetatable({}, { __mode = "k" })
local function Next(parent)
    Orders[parent] = (Orders[parent] or 0) + 1
    return Orders[parent]
end

local function New(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(parent, radius)
    return New("UICorner", { CornerRadius = UDim.new(0, radius) }, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return New("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function Pad(parent, l, r, t, b)
    return New("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingTop = UDim.new(0, t or 0),
        PaddingBottom = UDim.new(0, b or 0),
    }, parent)
end

local function Tween(obj, t, props, style, dir)
    local tw = TweenService:Create(
        obj,
        TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    tw:Play()
    return tw
end

local function Apply(obj, animate, props)
    if animate then
        Tween(obj, 0.16, props)
    else
        for k, v in pairs(props) do
            obj[k] = v
        end
    end
end

local function Gradient(parent, rotation, c0, c1)
    return New("UIGradient", {
        Rotation = rotation or 90,
        Color = ColorSequence.new(c0, c1 or c0),
    }, parent)
end

local function IsPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
end

-- Label: ข้อความที่ผูกกับระบบภาษา (เปลี่ยนภาษาแล้วอัปเดตเอง)
local function Label(parent, spec, size, font, color, align)
    local l = New("TextLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        TextSize = size or 13,
        Font = font or FNT.R,
        TextColor3 = color or C.Text,
        TextXAlignment = align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
    if spec ~= nil then
        Bind(l, spec)
    end
    return l
end

local function Outline(label, strength, color)
    label.TextStrokeColor3 = color or C.Ink
    label.TextStrokeTransparency = strength or 0.35
    return label
end

local Conns = {}
local function Track(c)
    Conns[#Conns + 1] = c
    return c
end

--==================================================
-- SOUND ENGINE
--==================================================
local Sfx
do
local function RawSound(id, vol, speed)
    local ok, s = pcall(function()
        local snd = Instance.new("Sound")
        snd.SoundId = id
        snd.Volume = vol or 0.5
        snd.PlaybackSpeed = speed or 1
        snd.Parent = SoundService
        snd:Play()
        Debris:AddItem(snd, 3)
        return snd
    end)
    return ok and s or nil
end

local function Play(id, vol, speed, delay)
    local function go()
        local s = RawSound(id, vol, speed)
        task.delay(0.35, function()
            if s and s.Parent and s.TimeLength == 0 then
                RawSound(SND.PING, (vol or 0.5) * 0.9, (speed or 1) * 1.2)
            end
        end)
    end
    if delay and delay > 0 then
        task.delay(delay, go)
    else
        go()
    end
end

local SfxLib = {
    on = function()
        Play(SND.SWITCH, 0.35, 1.3)
        Play(SND.PING, 0.18, 1.8, 0.06)
    end,
    off = function()
        Play(SND.BUTTON, 0.28, 1.0)
    end,
    click = function()
        Play(SND.CLICK, 0.45, 1.15)
    end,
    tab = function()
        Play(SND.SWITCH, 0.35, 1.55)
    end,
    hover = function()
        Play(SND.CLICK, 0.08, 1.7)
    end,
    slide = function()
        Play(SND.CLICK, 0.16, 1.4)
    end,
    coin = function()
        Play(SND.PING, 0.35, 1.7)
        Play(SND.PING, 0.35, 2.2, 0.07)
    end,
    open = function()
        Play(SND.CLICK, 0.2, 1.3)
        Play(SND.PING, 0.12, 1.7, 0.05)
        Play(SND.PING, 0.1, 2.1, 0.12)
    end,
    close = function()
        -- เบาและสั้น: ป๊อบเล็กๆ ตัวเดียว
        Play(SND.CLICK, 0.14, 1.6)
    end,
    toast = function()
        Play(SND.PING, 0.25, 1.5)
    end,
    lang = function()
        Play(SND.SWITCH, 0.4, 1.4)
        Play(SND.PING, 0.3, 1.9, 0.06)
    end,
}

Sfx = function(kind)
    if not Config.SoundEnabled then
        return
    end
    local f = SfxLib[kind]
    if f then
        pcall(f)
    end
end
end

--==================================================
-- ICONS (วาดด้วย Frame ล้วน ไม่ต้องใช้รูป)
--==================================================
local function Icon(parent, kind, x, y)
    local box = New("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromOffset(x, y),
        BackgroundTransparency = 1,
    }, parent)
    local parts = {}
    local function rect(px, py, w, h, r, rot)
        local f = New("Frame", {
            Size = UDim2.fromOffset(w, h),
            Position = UDim2.fromOffset(px, py),
            BorderSizePixel = 0,
            Rotation = rot or 0,
        }, box)
        Corner(f, r or 1)
        parts[#parts + 1] = { f = f }
        return f
    end
    local function ring(px, py, w, h, th)
        local r = New("Frame", {
            Size = UDim2.fromOffset(w, h or w),
            Position = UDim2.fromOffset(px, py),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, box)
        Corner(r, math.max(w, h or w))
        parts[#parts + 1] = { stroke = Stroke(r, C.White, th or 2, 0) }
        return r
    end
    if kind == "grid" then
        rect(1, 1, 7, 7, 2)
        rect(10, 1, 7, 7, 2)
        rect(1, 10, 7, 7, 2)
        rect(10, 10, 7, 7, 2)
    elseif kind == "sliders" then
        rect(1, 2, 16, 3, 1)
        rect(1, 8, 11, 3, 1)
        rect(1, 14, 14, 3, 1)
    elseif kind == "close" then
        rect(1, 8, 16, 3, 1, 45)
        rect(1, 8, 16, 3, 1, -45)
    elseif kind == "max" then
        ring(3, 3, 12, 12, 2.5)
    elseif kind == "info" then
        ring(1, 1, 16, 16, 2)
        rect(8, 4, 2, 2, 1)
        rect(8, 8, 2, 6, 1)
    elseif kind == "search" then
        ring(1, 1, 11, 11, 2)
        rect(10, 12, 8, 2, 1, 45)
    elseif kind == "bolt" then
        rect(8, 1, 3, 9, 1, 20)
        rect(7, 8, 3, 9, 1, 20)
        rect(5, 7, 8, 3, 1, 0)
    elseif kind == "globe" then
        ring(1, 1, 16, 16, 2)
        ring(5, 1, 8, 16, 1.5)
        rect(2, 8, 14, 2, 1)
    elseif kind == "coin" then
        ring(1, 1, 16, 16, 2)
        rect(8, 5, 2, 8, 1)
    elseif kind == "chev" then
        rect(2, 8, 9, 3, 1, 45)
        rect(7, 8, 9, 3, 1, -45)
    elseif kind == "discord" then
        rect(1, 4, 16, 12, 6)
        rect(3, 1, 4, 5, 2)
        rect(11, 1, 4, 5, 2)
        for _, ex in ipairs({ 5, 10 }) do
            local eye = New("Frame", {
                Size = UDim2.fromOffset(3, 5),
                Position = UDim2.fromOffset(ex, 8),
                BackgroundColor3 = C.Dark,
                BorderSizePixel = 0,
            }, box)
            Corner(eye, 2)
        end
    else -- ring (settings)
        ring(1, 1, 16, 16, 2)
        rect(7, 7, 4, 4, 2)
    end
    return function(c)
        for _, p in ipairs(parts) do
            if p.stroke then
                p.stroke.Color = c
            else
                p.f.BackgroundColor3 = c
            end
        end
    end,
        box
end

--==================================================
-- CHUNKY COMPONENT BASE  (ปุ่ม/การ์ดแบบบล็อกหนา มีเงาด้านล่าง)
--==================================================
-- ปุ่มบล็อก: คืน face(TextButton), holder, shadow, stroke
local function Chunk(parent, size, pos, color, dark, radius, depth, edge)
    depth = depth or 3
    radius = radius or 10
    local holder = New("Frame", {
        Size = size,
        Position = pos or UDim2.new(),
        BackgroundTransparency = 1,
    }, parent)
    local sh = New("Frame", {
        Size = UDim2.new(1, 0, 1, -depth),
        Position = UDim2.fromOffset(0, depth),
        BackgroundColor3 = dark,
        BorderSizePixel = 0,
    }, holder)
    Corner(sh, radius)
    Stroke(sh, edge or C.Ink, 2, 0)
    local face = New("TextButton", {
        Size = UDim2.new(1, 0, 1, -depth),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, holder)
    Corner(face, radius)
    local st = Stroke(face, edge or C.Ink, 2, 0)

    face.MouseEnter:Connect(function()
        Tween(face, 0.1, { Position = UDim2.fromOffset(0, -1) })
        Sfx("hover")
    end)
    face.MouseLeave:Connect(function()
        Tween(face, 0.1, { Position = UDim2.fromOffset(0, 0) })
    end)
    face.MouseButton1Down:Connect(function()
        Tween(face, 0.05, { Position = UDim2.fromOffset(0, depth) })
    end)
    face.MouseButton1Up:Connect(function()
        Tween(face, 0.14, { Position = UDim2.fromOffset(0, -1) }, Enum.EasingStyle.Back)
    end)
    return face, holder, sh, st
end

-- การ์ด: คืน face (ใส่เนื้อหา), holder (ตัวที่อยู่ใน layout)
local function Card(parent, height, clickable, color)
    local holder = New("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundTransparency = 1,
        LayoutOrder = Next(parent),
    }, parent)
    local sh = New("Frame", {
        Size = UDim2.new(1, 0, 1, -3),
        Position = UDim2.fromOffset(0, 3),
        BackgroundColor3 = C.CardShade,
        BorderSizePixel = 0,
    }, holder)
    Corner(sh, 14)
    Stroke(sh, C.Line, 1.5, 0)
    local face = New(clickable and "TextButton" or "Frame", {
        Size = UDim2.new(1, 0, 1, -3),
        BackgroundColor3 = color or C.Card,
        BorderSizePixel = 0,
    }, holder)
    if clickable then
        face.AutoButtonColor = false
        face.Text = ""
        face.MouseEnter:Connect(function()
            Tween(face, 0.1, { Position = UDim2.fromOffset(0, -1) })
            Sfx("hover")
        end)
        face.MouseLeave:Connect(function()
            Tween(face, 0.1, { Position = UDim2.fromOffset(0, 0) })
        end)
        face.MouseButton1Down:Connect(function()
            Tween(face, 0.05, { Position = UDim2.fromOffset(0, 2) })
        end)
        face.MouseButton1Up:Connect(function()
            Tween(face, 0.14, { Position = UDim2.fromOffset(0, -1) }, Enum.EasingStyle.Back)
        end)
    end
    Corner(face, 14)
    Stroke(face, C.Line, 1.5, 0)
    return face, holder
end

--==================================================
-- ROOT GUI
--==================================================
pcall(function()
    for _, v in ipairs(PlayerGui:GetChildren()) do
        local n = v.Name
        if n == "NOXIUM_UI" or n == "NOXIUM_Floating" or n == "NOXIUM_Stats" or n == "NOXIUM_Boot"
            or n == "VEXORA_UI" or n == "VEXORA_Floating" or n == "VEXORA_Stats" or n == "VEXORA_Boot"
            or n == "RELWX_UI" or n == "RELWX_Floating" or n == "RELWX_Stats" then
            v:Destroy()
        end
    end
end)

local Screen = New("ScreenGui", {
    Name = "NOXIUM_UI",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999998,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PlayerGui)

Screen.Destroying:Connect(function()
    for _, c in ipairs(Conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
end)

--==================================================
-- DPI / SCALE  (ปรับขนาดตามหน้าจอ + อุปกรณ์ ให้พอดี ไม่ใหญ่/เล็กเกินไป)
--==================================================
local BW, BH = 740, 480
local SIDE_W = 164
local TOP_H = 58
local FOOT_H = 32

local IsTouch = UIS.TouchEnabled and not UIS.KeyboardEnabled

local function Viewport()
    local s = Screen.AbsoluteSize
    if s.X > 0 and s.Y > 0 then
        return s
    end
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

-- สเกลสำหรับองค์ประกอบเล็ก (ปุ่มลอย / กล่อง FPS / toast)
local function ElementScale()
    local v = Viewport()
    if IsTouch then
        return math.clamp(v.Y / 620, 0.8, 1.15)
    end
    return math.clamp(v.Y / 1000, 0.8, 1.35)
end

-- สเกลหน้าต่างหลัก: ไม่เกินพื้นที่หน้าจอเสมอ
local function WindowScaleAuto()
    local v = Viewport()
    local fit = math.min(v.X * 0.94 / BW, v.Y * 0.92 / BH)
    local base
    if Config.Maximized then
        base = math.min(fit, 1.7)
    elseif IsTouch then
        base = fit * 0.9
    else
        base = math.clamp(v.Y / 950, 0.65, 1.5)
    end
    return math.max(0.3, base), math.max(0.3, fit)
end

local function WindowScale()
    local base, fit = WindowScaleAuto()
    local s = base * (Config.UIScalePercent / 100)
    return math.min(math.max(0.3, s), fit)
end

local Scalers = {}
local function Scaled(obj)
    local sc = New("UIScale", { Scale = ElementScale() }, obj)
    Scalers[#Scalers + 1] = sc
    return sc
end

local OnScaleChanged = function() end

--==================================================
-- MAIN WINDOW
--==================================================
local Main = New("CanvasGroup", {
    Name = "Main",
    Size = UDim2.fromOffset(BW, BH),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(Config.WindowX, Config.WindowY),
    BorderSizePixel = 0,
    BackgroundColor3 = C.White,
    GroupTransparency = 1,
    Active = true,
    Visible = false,
}, Screen)
Corner(Main, 22)
Stroke(Main, C.Accent, 2.5, 0)

-- พื้นหลังหน้าต่าง (ไล่สีชมพูจาง -> ขาว -> เทาอ่อน): ต้องแยกเป็น Frame ต่างหาก
-- (ถ้าใส่ UIGradient ไว้ที่ CanvasGroup ตรงๆ มันจะทาสีทับทุกอย่างในหน้าต่างจนสีหม่น/เข้ม)
do
local Sky = New("Frame", {
    Name = "Sky",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0,
}, Main)
New("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.SkyTop),
        ColorSequenceKeypoint.new(0.45, C.SkyMid),
        ColorSequenceKeypoint.new(1, C.SkyBot),
    }),
}, Sky)
end

local MainScale = New("UIScale", { Scale = WindowScale() }, Main)

--==================================================
-- BACKGROUND FX  (สายแสงเฉียง • เกล็ดแดงลอย)
--==================================================
local Fx = New("Frame", {
    Name = "Fx",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 1,
}, Main)

local function FxOn()
    return Config.EffectsEnabled == true
end

do
    local rng = Random.new()

    -- สายแสงเฉียงสีแดงจางๆ เลื่อนผ่านพื้นหลังช้าๆ
    local function Streak(w, total, startX, alpha)
        local s = New("Frame", {
            Size = UDim2.fromOffset(w, 780),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(startX, 0, 0.5, 0),
            Rotation = 20,
            BackgroundColor3 = C.Accent,
            BackgroundTransparency = alpha,
            BorderSizePixel = 0,
        }, Fx)
        New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, s)
        task.spawn(function()
            local x = startX
            while Screen.Parent do
                local dur = math.max(1, (1.3 - x) / 1.6 * total)
                local tw = TweenService:Create(
                    s,
                    TweenInfo.new(dur, Enum.EasingStyle.Linear),
                    { Position = UDim2.new(1.3, 0, 0.5, 0) }
                )
                tw:Play()
                tw.Completed:Wait()
                x = -0.3
                s.Position = UDim2.new(x, 0, 0.5, 0)
            end
        end)
    end
    Streak(60, 70, 0.1, 0.9)
    Streak(14, 52, 0.45, 0.86)
    Streak(110, 100, 0.8, 0.94)
    Streak(26, 88, 0.3, 0.88)

    -- เกล็ดสี่เหลี่ยมข้าวหลามตัดสีแดงลอยขึ้นช้าๆ แล้วจางหาย
    task.spawn(function()
        while Screen.Parent do
            task.wait(0.7)
            if Main.Visible and FxOn() then
                pcall(function()
                    local fx = rng:NextNumber(0.03, 0.97)
                    local d = rng:NextInteger(5, 10)
                    local e = New("Frame", {
                        Size = UDim2.fromOffset(d, d),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(fx, 1.04),
                        BackgroundColor3 = (rng:NextInteger(1, 3) == 1) and C.AccentLight or C.Accent,
                        BackgroundTransparency = 0.35,
                        BorderSizePixel = 0,
                        Rotation = 45,
                        ZIndex = 3,
                    }, Fx)
                    Corner(e, 2)
                    local dur = rng:NextNumber(4, 6.5)
                    Tween(e, dur, {
                        Position = UDim2.fromScale(fx + rng:NextNumber(-0.06, 0.06), rng:NextNumber(0.12, 0.55)),
                        Rotation = 225,
                        BackgroundTransparency = 1,
                    }, Enum.EasingStyle.Sine)
                    Debris:AddItem(e, dur + 0.2)
                end)
            end
        end
    end)
end

-- เลเยอร์สำหรับเอฟเฟกต์ที่ลอยเหนือทุกอย่าง
local Overlay = New("Frame", {
    Name = "Overlay",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ZIndex = 400,
}, Screen)

-- เกล็ดแหลมพุ่งกระจาย (ใช้ตอนเปิดสวิตช์ / เปิดหน้าต่าง / กดปุ่มลอย)
local function Shards(cx, cy, n, d0, d1, len, thick, dur, cols)
    local sc = ElementScale()
    for i = 1, n do
        local a = (i / n) * math.pi * 2 + math.random() * 0.35
        local dist = (d0 + math.random() * (d1 - d0)) * sc
        local p = New("Frame", {
            Size = UDim2.fromOffset(len * sc, thick * sc),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(cx + math.cos(a) * dist * 0.2, cy + math.sin(a) * dist * 0.2),
            Rotation = math.deg(a),
            BackgroundColor3 = cols[(i - 1) % #cols + 1],
            BorderSizePixel = 0,
            ZIndex = 402,
        }, Overlay)
        Corner(p, 2)
        Tween(p, dur, {
            Position = UDim2.fromOffset(cx + math.cos(a) * dist, cy + math.sin(a) * dist),
            Size = UDim2.fromOffset(len * sc * 0.3, thick * sc),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        Debris:AddItem(p, dur + 0.1)
    end
end

local function SparkBurst(cx, cy, n)
    if not FxOn() then
        return
    end
    Shards(cx, cy, n or 7, 24, 46, 11, 3, 0.45, { C.Accent, C.Dark, C.AccentLight })
end

local function CenterOf(obj)
    local p = obj.AbsolutePosition + obj.AbsoluteSize / 2
    return p.X, p.Y
end

-- เกล็ดแหลมกระจายเป็นวงกว้าง (ใช้ตอนเปิดหน้าต่าง)
local function StarBurst(cx, cy, n)
    if not FxOn() then
        return
    end
    Shards(cx, cy, n or 14, 90, 170, 24, 4, 0.7, { C.Accent, C.Dark, C.AccentLight, C.Accent })
end

-- ตัวอักษรเด้งลอยขึ้น เช่น "+1"
local function Popup(cx, cy, text, color)
    if not FxOn() then
        return
    end
    local sc = ElementScale()
    local t = New("TextLabel", {
        Size = UDim2.fromOffset(60, 24),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(cx, cy),
        BackgroundTransparency = 1,
        Text = text,
        Font = FNT.Title,
        TextSize = math.floor(20 * sc),
        TextColor3 = color or C.Accent,
        TextStrokeColor3 = C.Ink,
        TextStrokeTransparency = 0.1,
        ZIndex = 403,
    }, Overlay)
    Tween(t, 0.7, { Position = UDim2.fromOffset(cx, cy - 40 * sc) }, Enum.EasingStyle.Quint)
    task.delay(0.35, function()
        if t.Parent then
            Tween(t, 0.35, { TextTransparency = 1, TextStrokeTransparency = 1 })
        end
    end)
    Debris:AddItem(t, 0.8)
end

--==================================================
-- WINDOW ANIMATION (เปิด / ปิด)
--==================================================
local Opening = false
local WinToken = 0

local function ApplyScale(animate)
    if Opening then
        return
    end
    if animate and Main.Visible then
        Tween(MainScale, 0.25, { Scale = WindowScale() }, Enum.EasingStyle.Quint)
    else
        MainScale.Scale = WindowScale()
    end
    local es = ElementScale()
    for i = #Scalers, 1, -1 do
        local sc = Scalers[i]
        if not sc.Parent then
            table.remove(Scalers, i)
        elseif animate then
            Tween(sc, 0.2, { Scale = es })
        else
            sc.Scale = es
        end
    end
    OnScaleChanged()
end

Track(Screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    ApplyScale(false)
end))

local function PlayOpen()
    WinToken = WinToken + 1
    local token = WinToken
    Opening = true
    Main.Visible = true
    local s = WindowScale()
    MainScale.Scale = s * 0.8
    Main.GroupTransparency = 1
    Main.Rotation = -2
    Tween(Main, 0.2, { GroupTransparency = 0 })
    Tween(Main, 0.45, { Rotation = 0 }, Enum.EasingStyle.Back)
    Tween(MainScale, 0.45, { Scale = s }, Enum.EasingStyle.Back)
    Sfx("open")
    task.delay(0.14, function()
        if Main.Visible then
            local cx, cy = CenterOf(Main)
            StarBurst(cx, cy, 12)
        end
    end)
    task.delay(0.5, function()
        if token == WinToken then
            Opening = false
            MainScale.Scale = WindowScale()
        end
    end)
end

local function PlayClose()
    WinToken = WinToken + 1
    local token = WinToken
    Opening = true
    Tween(Main, 0.18, { GroupTransparency = 1 })
    Tween(Main, 0.22, { Rotation = 2 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    Tween(MainScale, 0.22, { Scale = WindowScale() * 0.82 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
    Sfx("close")
    task.delay(0.24, function()
        if token == WinToken then
            Main.Visible = false
            Main.Rotation = 0
            Opening = false
        end
    end)
end

local function SetWindow(visible)
    SetConfig("WindowVisible", visible)
    if visible then
        PlayOpen()
    else
        PlayClose()
    end
end

--==================================================
-- DRAG
--==================================================
local function SavePosition(target, kx, ky)
    local s = Screen.AbsoluteSize
    if s.X <= 0 or s.Y <= 0 then
        return
    end
    local c = target.AbsolutePosition + target.AbsoluteSize / 2
    local fx = math.clamp(c.X / s.X, 0.02, 0.98)
    local fy = math.clamp(c.Y / s.Y, 0.02, 0.98)
    target.Position = UDim2.fromScale(fx, fy)
    SetConfig(kx, math.floor(fx * 10000) / 10000)
    SetConfig(ky, math.floor(fy * 10000) / 10000)
end

local function MakeDraggable(handle, target, kx, ky, onClick)
    local dragging, dragInput, startPos, startCenter, moved = false, nil, nil, nil, false

    handle.InputBegan:Connect(function(input)
        if IsPointer(input) then
            dragging = true
            moved = false
            dragInput = input
            startPos = input.Position
            startCenter = target.AbsolutePosition + target.AbsoluteSize / 2
        end
    end)

    Track(UIS.InputChanged:Connect(function(input)
        if not dragging or not IsMove(input) then
            return
        end
        if input.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
            return
        end
        local d = input.Position - startPos
        if d.Magnitude > 8 then
            moved = true
        end
        if moved then
            local s = Screen.AbsoluteSize
            target.Position = UDim2.fromOffset(
                math.clamp(startCenter.X + d.X, 0, s.X),
                math.clamp(startCenter.Y + d.Y, 0, s.Y)
            )
        end
    end))

    Track(UIS.InputEnded:Connect(function(input)
        if dragging and IsPointer(input) then
            if input.UserInputType == Enum.UserInputType.Touch and input ~= dragInput then
                return
            end
            dragging = false
            if moved then
                SavePosition(target, kx, ky)
            elseif onClick then
                onClick()
            end
        end
    end))
end

--==================================================
-- TOAST
--==================================================
local ActiveToast
local function Toast(spec, on)
    local text = Res(spec)
    if ActiveToast then
        ActiveToast:Destroy()
        ActiveToast = nil
    end
    Sfx("toast")
    local t = New("TextLabel", {
        Size = UDim2.fromOffset(0, 40),
        AutomaticSize = Enum.AutomaticSize.X,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, -70),
        BorderSizePixel = 0,
        Text = text,
        TextSize = 13,
        Font = FNT.B,
        BackgroundColor3 = C.Dark,
        TextColor3 = C.White,
        ZIndex = 300,
    }, Screen)
    Corner(t, 20)
    Stroke(t, C.Accent, 1.5, 0)
    Pad(t, 46, 20, 0, 0)
    Scaled(t)
    local coinColor = (on == false) and C.Muted or C.Accent
    local coin = New("Frame", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(0, -34, 0.5, -10),
        BorderSizePixel = 0,
        BackgroundColor3 = coinColor,
        ZIndex = 301,
    }, t)
    Corner(coin, 10)
    Stroke(coin, C.White, 1.5, 0.3)
    local shine = New("Frame", {
        Size = UDim2.fromOffset(4, 8),
        Position = UDim2.fromOffset(6, 4),
        BorderSizePixel = 0,
        BackgroundColor3 = C.White,
        BackgroundTransparency = 0.3,
        ZIndex = 302,
    }, coin)
    Corner(shine, 2)
    ActiveToast = t
    local bar = New("Frame", {
        Size = UDim2.new(1, 36, 0, 3),
        Position = UDim2.new(0, -31, 1, -5),
        BorderSizePixel = 0,
        BackgroundColor3 = coinColor,
        ZIndex = 302,
    }, t)
    Corner(bar, 2)
    Tween(bar, 2.2, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear)
    Tween(t, 0.45, { Position = UDim2.new(0.5, 0, 0, 16) }, Enum.EasingStyle.Back)
    task.delay(2.2, function()
        if ActiveToast == t then
            Tween(t, 0.25, { Position = UDim2.new(0.5, 0, 0, -70) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.3, function()
                t:Destroy()
                if ActiveToast == t then
                    ActiveToast = nil
                end
            end)
        end
    end)
end

--==================================================
-- METRICS (FPS / PING)
--==================================================
local Metrics = { fps = 60, ping = 0 }

do
    local frames, acc = 0, 0
    Track(RunService.RenderStepped:Connect(function(dt)
        frames = frames + 1
        acc = acc + dt
        if acc >= 0.5 then
            Metrics.fps = math.floor(frames / acc + 0.5)
            frames, acc = 0, 0
        end
    end))
end

local function GetPing()
    local ok, v = pcall(function()
        return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    return (ok and type(v) == "number") and math.floor(v + 0.5) or 0
end

local function Level(value, good, mid, higherIsBetter)
    if higherIsBetter then
        return value >= good and C.Good or (value >= mid and C.Warn or C.Bad)
    end
    return value <= good and C.Good or (value <= mid and C.Warn or C.Bad)
end

--==================================================
-- STATS BOX (FPS / MS ลอย)
--==================================================
local StatsGui = New("ScreenGui", {
    Name = "NOXIUM_Stats",
    ResetOnSpawn = false,
    DisplayOrder = 999999,
    IgnoreGuiInset = true,
    Enabled = Config.StatsVisible,
}, PlayerGui)

local StatsBox = New("Frame", {
    Size = UDim2.fromOffset(158, 32),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(Config.StatsX, Config.StatsY),
    BorderSizePixel = 0,
    BackgroundColor3 = C.Card,
    Active = true,
}, StatsGui)
Corner(StatsBox, 16)
Stroke(StatsBox, C.Accent, 1.5, 0)
Scaled(StatsBox)

local RefreshStats
do
local FpsLabel = New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "",
    TextSize = 12,
    Font = FNT.B,
    RichText = true,
    TextColor3 = C.Sub,
    Size = UDim2.new(0.5, -1, 1, 0),
}, StatsBox)
local MsLabel = New("TextLabel", {
    BackgroundTransparency = 1,
    Text = "",
    TextSize = 12,
    Font = FNT.B,
    RichText = true,
    TextColor3 = C.Sub,
    Position = UDim2.new(0.5, 1, 0, 0),
    Size = UDim2.new(0.5, -1, 1, 0),
}, StatsBox)
New("Frame", {
    Size = UDim2.fromOffset(2, 14),
    Position = UDim2.new(0.5, -1, 0.5, -7),
    BorderSizePixel = 0,
    BackgroundColor3 = C.Line,
}, StatsBox)

MakeDraggable(StatsBox, StatsBox, "StatsX", "StatsY")

RefreshStats = function()
    Metrics.ping = GetPing()
    local fc = Level(Metrics.fps, 50, 30, true)
    local mc = Level(Metrics.ping, 80, 160, false)
    local muted = "#" .. C.Muted:ToHex()
    FpsLabel.Text = string.format(
        '<font color="#%s">%d</font> <font color="%s">FPS</font>',
        fc:ToHex(), Metrics.fps, muted
    )
    MsLabel.Text = string.format(
        '<font color="#%s">%d</font> <font color="%s">MS</font>',
        mc:ToHex(), Metrics.ping, muted
    )
end

end

--==================================================
-- STATUS PILL (Auto Save)
--==================================================
local SaveStates = {
    idle = { "save_idle", nil },
    saving = { "save_saving", C.Warn },
    saved = { "save_saved", C.Good },
    failed = { "save_failed", C.Bad },
    unsupported = { "save_unsupported", C.Bad },
}

local function StatusPill(parent, width)
    local pill = New("Frame", {
        Size = UDim2.fromOffset(width or 112, 24),
        BorderSizePixel = 0,
        BackgroundColor3 = C.Card,
    }, parent)
    Corner(pill, 12)
    Stroke(pill, C.Line, 1.5, 0)
    local dot = New("Frame", {
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.new(0, 10, 0.5, -4),
        BorderSizePixel = 0,
    }, pill)
    Corner(dot, 4)
    local label = Label(pill, nil, 10, FNT.B, C.Sub)
    label.Position = UDim2.fromOffset(25, 0)
    label.Size = UDim2.new(1, -29, 1, 0)
    local current = "idle"
    local function render(state)
        current = state or current
        local s = SaveStates[current] or SaveStates.idle
        label.Text = Res(s[1])
        dot.BackgroundColor3 = s[2] or C.AccentLight
    end
    render("idle")
    SaveHooks[#SaveHooks + 1] = render
    LangHooks[#LangHooks + 1] = function()
        render()
    end
    return pill
end

--==================================================
-- LOGO  (รูปโลโก้ N ที่ฝังไว้ / ถ้าใช้รูปไม่ได้จะวาด N สำรองให้)
--==================================================
local OpenDiscord -- (กำหนดค่าไว้ท้ายไฟล์ส่วนนี้)

local function LogoMark(parent, px, pos, anchor)
    local holder = New("Frame", {
        Size = UDim2.fromOffset(px, px),
        Position = pos,
        AnchorPoint = anchor or Vector2.new(0, 0),
        BackgroundTransparency = 1,
    }, parent)
    if LogoImage then
        New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = LogoImage,
            ScaleType = Enum.ScaleType.Fit,
        }, holder)
    else
        local face = New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = C.Dark,
            BorderSizePixel = 0,
        }, holder)
        Corner(face, math.floor(px * 0.24))
        Stroke(face, C.Accent, 2, 0)
        New("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "N",
            Font = FNT.Title,
            TextSize = math.floor(px * 0.62),
            TextColor3 = C.White,
        }, face)
    end
    return holder
end

--==================================================
-- TOP BAR  (ขาวสะอาด + เส้นแดง โลโก้อยู่ซ้ายบน)
--==================================================
local Top = New("Frame", {
    Name = "Top",
    Size = UDim2.new(1, 0, 0, TOP_H),
    BorderSizePixel = 0,
    BackgroundColor3 = C.White,
}, Main)
New("UIGradient", {
    Rotation = 90,
    Color = ColorSequence.new(RGB(255, 255, 255), RGB(246, 247, 251)),
}, Top)
Top.ClipsDescendants = true
New("Frame", {
    Size = UDim2.new(1, 0, 0, 3),
    Position = UDim2.new(0, 0, 1, -3),
    BorderSizePixel = 0,
    BackgroundColor3 = C.Accent,
}, Top)
do
    -- ประกายแสงวิ่งผ่านเส้นแดงเป็นระยะ
    local glint = New("Frame", {
        Size = UDim2.fromOffset(110, 3),
        Position = UDim2.new(0, -120, 1, -3),
        BorderSizePixel = 0,
        BackgroundColor3 = C.White,
    }, Top)
    New("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.05),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, glint)
    task.spawn(function()
        while Screen.Parent do
            task.wait(3.5)
            if Main.Visible and FxOn() then
                glint.Position = UDim2.new(0, -120, 1, -3)
                Tween(glint, 1.3, { Position = UDim2.new(1, 10, 1, -3) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
            end
        end
    end)
end

-- โลโก้ซ้ายบน + วงแหวนแดงเรืองแสงเป็นจังหวะ
do
local LogoRing = New("Frame", {
    Size = UDim2.fromOffset(44, 44),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(34, 29),
    BackgroundTransparency = 1,
}, Top)
Corner(LogoRing, 30)
local LogoRingStroke = Stroke(LogoRing, C.Accent, 2, 1)
LogoMark(Top, 46, UDim2.fromOffset(34, 29), Vector2.new(0.5, 0.5))
task.spawn(function()
    while Screen.Parent do
        task.wait(3)
        if Main.Visible and FxOn() then
            LogoRing.Size = UDim2.fromOffset(44, 44)
            LogoRingStroke.Transparency = 0.2
            Tween(LogoRing, 1.1, { Size = UDim2.fromOffset(60, 60) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            Tween(LogoRingStroke, 1.1, { Transparency = 1 })
        end
    end
end)
end

local BrandName = Label(Top, nil, 19, FNT.Title, C.Text)
BrandName.RichText = true
BrandName.Position = UDim2.fromOffset(66, 7)
BrandName.Size = UDim2.fromOffset(150, 24)
Bind(BrandName, function()
    return string.format('NOXIUM <font color="#%s">HUB</font>', C.Accent:ToHex())
end)

local GameName = tostring(game.Name or "Unknown")
local BrandSub = Label(Top, nil, 10, FNT.B, C.Sub)
BrandSub.Position = UDim2.fromOffset(66, 32)
BrandSub.Size = UDim2.fromOffset(150, 14)
local BrandSubApply = Bind(BrandSub, function()
    return VERSION .. "  •  " .. GameName
end)

-- ช่องค้นหา
local SearchBox
do
local SearchHolder = New("Frame", {
    Position = UDim2.fromOffset(224, 10),
    Size = UDim2.fromOffset(306, 34),
    BackgroundColor3 = C.Card2,
    BorderSizePixel = 0,
}, Top)
Corner(SearchHolder, 12)
local SearchStroke = Stroke(SearchHolder, C.Line, 1.5, 0)
do
    local paint = Icon(SearchHolder, "search", 10, 8)
    paint(C.Accent)
end
SearchBox = New("TextBox", {
    Position = UDim2.fromOffset(34, 0),
    Size = UDim2.new(1, -44, 1, 0),
    BackgroundTransparency = 1,
    Text = "",
    PlaceholderText = "",
    PlaceholderColor3 = C.Muted,
    TextColor3 = C.Text,
    Font = FNT.M,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ClearTextOnFocus = false,
}, SearchHolder)
Bind(SearchBox, "search_ph", "PlaceholderText")
SearchBox.Focused:Connect(function()
    Tween(SearchStroke, 0.12, { Color = C.Accent, Thickness = 2 })
end)
SearchBox.FocusLost:Connect(function()
    Tween(SearchStroke, 0.12, { Color = C.Line, Thickness = 1.5 })
end)
end

-- ปุ่มภาษา (ไอคอนโลก) / ขยาย / ปิด
local LangFace = Chunk(Top, UDim2.fromOffset(66, 36), UDim2.fromOffset(582, 10), C.Dark, C.Dark2, 11, 3)
local LangCode = Label(LangFace, nil, 13, FNT.Title, C.White, Enum.TextXAlignment.Center)
LangCode.Position = UDim2.fromOffset(28, 0)
LangCode.Size = UDim2.new(1, -32, 1, 0)
do
    local paint = Icon(LangFace, "globe", 8, 7)
    paint(C.White)
end

do
    local dFace = Chunk(Top, UDim2.fromOffset(36, 36), UDim2.fromOffset(538, 10), C.Dark, C.Dark2, 11, 3)
    local paint = Icon(dFace, "discord", 9, 8)
    paint(RGB(110, 124, 255))
    dFace.MouseButton1Click:Connect(function()
        Sfx("click")
        task.spawn(function()
            OpenDiscord()
        end)
    end)
end

do
local MaxFace = Chunk(Top, UDim2.fromOffset(34, 36), UDim2.fromOffset(654, 10), C.Yellow, C.YellowDark, 11, 3)
do
    local paint = Icon(MaxFace, "max", 8, 7)
    paint(C.Ink)
end

local CloseFace = Chunk(Top, UDim2.fromOffset(34, 36), UDim2.fromOffset(694, 10), C.Accent, C.AccentDark, 11, 3)
do
    local paint = Icon(CloseFace, "close", 8, 7)
    paint(C.White)
end

CloseFace.MouseButton1Click:Connect(function()
    Sfx("click")
    SetWindow(false)
end)
MaxFace.MouseButton1Click:Connect(function()
    Sfx("click")
    SetConfig("Maximized", not Config.Maximized)
    ApplyScale(true)
end)
end

MakeDraggable(Top, Main, "WindowX", "WindowY")

--==================================================
-- LANGUAGE SWITCH (เรียลไทม์)
--==================================================
local HeaderTitle, HeaderSub -- ประกาศไว้ก่อน (สร้างด้านล่าง)

local function SetLanguage(id, silent)
    if not I18N[id] then
        return
    end
    Lang = id
    SetConfig("Language", id)

    local alive = {}
    for _, b in ipairs(Binds) do
        if b.obj.Parent then
            pcall(b.apply)
            alive[#alive + 1] = b
        end
    end
    Binds = alive
    for _, h in ipairs(LangHooks) do
        pcall(h, id)
    end

    if not silent then
        Sfx("lang")
        -- เด้งเล็กน้อยให้รู้ว่าเปลี่ยนภาษาแล้ว
        if HeaderTitle then
            HeaderTitle.Position = UDim2.fromOffset(18, 0)
            Tween(HeaderTitle, 0.35, { Position = UDim2.fromOffset(18, 6) }, Enum.EasingStyle.Back)
        end
        LangFace.Rotation = -6
        Tween(LangFace, 0.35, { Rotation = 0 }, Enum.EasingStyle.Back)
        Toast(Fmt("toast_lang", LangInfo(id).name), true)
    end
end

local function NextLanguage()
    local idx = 1
    for i, l in ipairs(Languages) do
        if l.id == Lang then
            idx = i
        end
    end
    SetLanguage(Languages[(idx % #Languages) + 1].id)
end

LangFace.MouseButton1Click:Connect(NextLanguage)

LangHooks[#LangHooks + 1] = function()
    LangCode.Text = LangInfo(Lang).short
end
LangCode.Text = LangInfo(Lang).short

--==================================================
-- FOOTER
--==================================================
do
local Footer = New("Frame", {
    Name = "Footer",
    Position = UDim2.fromOffset(0, BH - FOOT_H),
    Size = UDim2.fromOffset(BW, FOOT_H),
    BorderSizePixel = 0,
    BackgroundColor3 = C.Card2,
    ClipsDescendants = true,
}, Main)
New("Frame", {
    Size = UDim2.new(1, 0, 0, 3),
    BorderSizePixel = 0,
    BackgroundColor3 = C.Accent,
}, Footer)
local FootPill = StatusPill(Footer, 118)
FootPill.Position = UDim2.fromOffset(10, 6)
local FootHint = Label(Footer, "footer_hint", 10, FNT.B, C.Muted, Enum.TextXAlignment.Right)
FootHint.Position = UDim2.new(0, 140, 0, 4)
FootHint.Size = UDim2.new(1, -156, 1, -4)
end

--==================================================
-- SIDEBAR
--==================================================
local Side = New("Frame", {
    Name = "Side",
    Position = UDim2.fromOffset(0, TOP_H),
    Size = UDim2.fromOffset(SIDE_W, BH - TOP_H - FOOT_H),
    BackgroundColor3 = C.White,
    BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
}, Main)
New("Frame", {
    Size = UDim2.new(0, 2, 1, 0),
    Position = UDim2.new(1, -2, 0, 0),
    BorderSizePixel = 0,
    BackgroundColor3 = C.Line,
}, Side)

local TabList = New("Frame", {
    Position = UDim2.fromOffset(10, 12),
    Size = UDim2.new(1, -22, 1, -90),
    BackgroundTransparency = 1,
}, Side)
New("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, TabList)

-- โลโก้ N ตรงกลางแถบข้าง ลอยขึ้นลงเบาๆ มีวงแหวนแดงเต้นเป็นจังหวะ
do
    local scene = New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -72),
        Size = UDim2.new(1, -22, 0, 92),
        BackgroundTransparency = 1,
    }, Side)
    local ring = New("Frame", {
        Size = UDim2.fromOffset(70, 70),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundTransparency = 1,
    }, scene)
    Corner(ring, 50)
    local rs = Stroke(ring, C.Accent, 2, 1)
    local bob = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
    }, scene)
    LogoMark(bob, 78, UDim2.new(0.5, 0, 0.5, 0), Vector2.new(0.5, 0.5))
    TweenService:Create(
        bob,
        TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Position = UDim2.fromOffset(0, -4) }
    ):Play()
    task.spawn(function()
        while Screen.Parent do
            task.wait(2.6)
            if Main.Visible and FxOn() then
                ring.Size = UDim2.fromOffset(70, 70)
                rs.Transparency = 0.3
                Tween(ring, 1.2, { Size = UDim2.fromOffset(104, 104) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                Tween(rs, 1.2, { Transparency = 1 })
            end
        end
    end)
end

-- การ์ดผู้เล่น ("PLAYER 1")
do
    local pc = New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 10, 1, -10),
        Size = UDim2.new(1, -22, 0, 52),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
    }, Side)
    Corner(pc, 14)
    Stroke(pc, C.Line, 1.5, 0)
    local av = New("ImageLabel", {
        Size = UDim2.fromOffset(36, 36),
        Position = UDim2.fromOffset(8, 8),
        BorderSizePixel = 0,
        BackgroundColor3 = C.Card2,
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
    }, pc)
    Corner(av, 18)
    Stroke(av, C.Accent, 2, 0)
    local nm = Label(pc, nil, 12, FNT.Title, C.Text)
    nm.Text = LocalPlayer.DisplayName
    nm.Position = UDim2.fromOffset(52, 8)
    nm.Size = UDim2.new(1, -58, 0, 18)
    local tg = Label(pc, "player_tag", 9, FNT.B, C.Muted)
    tg.Position = UDim2.fromOffset(52, 26)
    tg.Size = UDim2.new(1, -58, 0, 14)
end

--==================================================
-- BODY / PAGES
--==================================================
local Body = New("Frame", {
    Name = "Body",
    Position = UDim2.fromOffset(SIDE_W, TOP_H),
    Size = UDim2.fromOffset(BW - SIDE_W, BH - TOP_H - FOOT_H),
    BackgroundTransparency = 1,
}, Main)

HeaderTitle = Label(Body, nil, 22, FNT.Title, C.Text)
HeaderTitle.Position = UDim2.fromOffset(18, 6)
HeaderTitle.Size = UDim2.new(1, -170, 0, 30)
HeaderSub = Label(Body, nil, 11, FNT.M, C.Sub)
HeaderSub.Position = UDim2.fromOffset(18, 36)
HeaderSub.Size = UDim2.new(1, -170, 0, 16)

-- ตัวนับเหรียญแบบ HUD เกม = จำนวนฟังก์ชันที่เปิดอยู่
local ToggleKeys = {}
local UpdateCoins
do
local CoinHud = New("Frame", {
    Size = UDim2.fromOffset(122, 32),
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -16, 0, 12),
    BackgroundColor3 = C.Card,
    BorderSizePixel = 0,
}, Body)
Corner(CoinHud, 16)
Stroke(CoinHud, C.Line, 1.5, 0)
local HudCoin = New("Frame", {
    Size = UDim2.fromOffset(16, 20),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromOffset(21, 16),
    BackgroundColor3 = C.Accent,
    BorderSizePixel = 0,
}, CoinHud)
Corner(HudCoin, 8)
Stroke(HudCoin, C.AccentDark, 1.5, 0)
do
    local mk = New("Frame", {
        Size = UDim2.fromScale(0.2, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0,
    }, HudCoin)
    Corner(mk, 2)
end
local CoinCount = Label(CoinHud, nil, 12, FNT.B, C.Text)
CoinCount.RichText = true
CoinCount.Position = UDim2.fromOffset(38, 0)
CoinCount.Size = UDim2.new(1, -42, 1, 0)

local function CountActive()
    local n = 0
    for _, k in ipairs(ToggleKeys) do
        if Config[k] == true then
            n = n + 1
        end
    end
    return n
end
local CoinApply = Bind(CoinCount, function(lang)
    return string.format(
        '<font size="17" color="#%s">×%d</font>  <font size="10" color="#%s">%s</font>',
        C.Text:ToHex(), CountActive(), C.Muted:ToHex(), Res("hud_active", lang)
    )
end)
UpdateCoins = function(bump)
    CoinApply()
    if bump then
        HudCoin.Size = UDim2.fromOffset(4, 20)
        Tween(HudCoin, 0.4, { Size = UDim2.fromOffset(16, 20) }, Enum.EasingStyle.Back)
    end
end
end

local PageHost = New("CanvasGroup", {
    Position = UDim2.fromOffset(10, 60),
    Size = UDim2.new(1, -20, 1, -64),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
}, Body)

local Pages = {}
local CurrentTab
local TabButtons = {}
local SelectTab

local function MakePage(id, titleSpec, subSpec)
    local sf = New("ScrollingFrame", {
        Name = id,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = C.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.Never,
        Visible = false,
    }, PageHost)
    New("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, sf)
    Pad(sf, 4, 10, 4, 14)
    Pages[id] = { frame = sf, title = titleSpec, sub = subSpec }
    return sf
end

local TitleApply = Bind(HeaderTitle, function(lang)
    local p = Pages[CurrentTab]
    return p and Res(p.title, lang) or ""
end)
local SubApply = Bind(HeaderSub, function(lang)
    local p = Pages[CurrentTab]
    return p and Res(p.sub, lang) or ""
end)

local function Category(spec, id, iconKind)
    local face, holder, sh = Chunk(TabList, UDim2.new(1, 0, 0, 44), nil, C.Card, C.CardShade, 12, 3)
    holder.LayoutOrder = Next(TabList)
    local paint = Icon(face, iconKind, 11, 11)
    local lbl = Label(face, spec, 13, FNT.B, C.Text)
    lbl.Position = UDim2.fromOffset(38, 0)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    local star = New("Frame", {
        Size = UDim2.fromOffset(8, 8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0,
        Rotation = 45,
        Visible = false,
    }, face)
    Corner(star, 2)
    local spin = TweenService:Create(
        star,
        TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Size = UDim2.fromOffset(12, 12) }
    )

    local function set(active, animate)
        Apply(face, animate, { BackgroundColor3 = active and C.Accent or C.Card })
        Apply(sh, animate, { BackgroundColor3 = active and C.AccentDark or C.CardShade })
        Apply(lbl, animate, { TextColor3 = active and C.White or C.Text })
        paint(active and C.White or C.Accent)
        if active then
            star.Size = UDim2.fromOffset(8, 8)
            star.Visible = true
            spin:Play()
        else
            spin:Cancel()
            star.Visible = false
        end
    end
    set(false, false)
    TabButtons[id] = { set = set }
    face.MouseButton1Click:Connect(function()
        Sfx("tab")
        SelectTab(id)
    end)
end

function SelectTab(id)
    if not Pages[id] then
        id = "Home"
    end
    local changed = CurrentTab ~= id
    CurrentTab = id
    SetConfig("LastTab", id)
    for tid, tb in pairs(TabButtons) do
        tb.set(tid == id, changed)
    end
    TitleApply()
    SubApply()
    for pid, p in pairs(Pages) do
        if pid ~= id then
            p.frame.Visible = false
        end
    end
    local f = Pages[id].frame
    f.Visible = true
    if changed then
        f.Position = UDim2.fromOffset(0, 18)
        PageHost.GroupTransparency = 0.75
        Tween(f, 0.32, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
        Tween(PageHost, 0.25, { GroupTransparency = 0 })
        HeaderTitle.Position = UDim2.fromOffset(18, 0)
        Tween(HeaderTitle, 0.3, { Position = UDim2.fromOffset(18, 6) }, Enum.EasingStyle.Back)
    end
end

--==================================================
-- SECTIONS (พับได้) + SEARCH REGISTRY
--==================================================
local Collapsed = {}
for k in string.gmatch(Config.CollapsedSections, "[^|]+") do
    Collapsed[k] = true
end

local function SaveCollapsed()
    local t = {}
    for k, v in pairs(Collapsed) do
        if v then
            t[#t + 1] = k
        end
    end
    table.sort(t)
    SetConfig("CollapsedSections", table.concat(t, "|"))
end

local Sections = {}
local Loose = {}
local CurSec = {}
local Query = ""
local Refreshers = {}

local function ItemShow(it)
    return it.matched and (Query ~= "" or not (it.sec and it.sec.collapsed))
end

local function Register(holder, ...)
    local parts = {}
    for _, spec in ipairs({ ... }) do
        for _, l in ipairs(LangIds) do
            parts[#parts + 1] = Res(spec, l)
        end
    end
    local it = {
        holder = holder,
        search = string.lower(table.concat(parts, " ")),
        matched = true,
        sec = CurSec[holder.Parent],
    }
    if it.sec then
        table.insert(it.sec.items, it)
    else
        table.insert(Loose, it)
    end
    holder.Visible = ItemShow(it)
    return it
end

local function Section(page, spec)
    local key = page.Name .. ":" .. (type(spec) == "table" and tostring(spec.en or spec.th) or tostring(spec))
    local holder = New("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        LayoutOrder = Next(page),
    }, page)
    local btn = New("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, holder)
    local mk = New("Frame", {
        Size = UDim2.fromOffset(5, 18),
        Position = UDim2.new(0, 4, 0.5, -9),
        BackgroundColor3 = C.Accent,
        BorderSizePixel = 0,
    }, btn)
    Corner(mk, 3)
    local lbl = Label(btn, spec, 14, FNT.Title, C.Text)
    lbl.Position = UDim2.fromOffset(18, 0)
    lbl.Size = UDim2.new(1, -60, 1, 0)
    local rule = New("Frame", {
        Size = UDim2.new(0, 0, 0, 2),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 1),
        BackgroundColor3 = C.Ink,
        BackgroundTransparency = 0.8,
        BorderSizePixel = 0,
    }, btn)
    Corner(rule, 1)
    local function fitRule()
        local x = 18 + lbl.TextBounds.X + 10
        rule.Position = UDim2.new(0, x, 0.5, 1)
        rule.Size = UDim2.new(1, -(x + 34), 0, 2)
    end
    lbl:GetPropertyChangedSignal("TextBounds"):Connect(fitRule)
    fitRule()
    local cw = New("Frame", {
        Size = UDim2.fromOffset(18, 18),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -6, 0.5, 0),
        BackgroundTransparency = 1,
    }, btn)
    local paint, chev = Icon(cw, "chev", 0, 0)
    paint(C.Ink)

    local sec = { key = key, header = holder, items = {}, collapsed = Collapsed[key] == true }
    function sec.refresh(animate)
        local any = false
        for _, it in ipairs(sec.items) do
            it.holder.Visible = ItemShow(it)
            if it.matched then
                any = true
            end
        end
        holder.Visible = any or Query == ""
        local open = Query ~= "" or not sec.collapsed
        local rot = open and 0 or -90
        if animate then
            Tween(chev, 0.18, { Rotation = rot }, Enum.EasingStyle.Back)
        else
            chev.Rotation = rot
        end
    end
    btn.MouseButton1Click:Connect(function()
        sec.collapsed = not sec.collapsed
        Collapsed[key] = sec.collapsed or nil
        SaveCollapsed()
        sec.refresh(true)
        Sfx("tab")
    end)
    Sections[#Sections + 1] = sec
    CurSec[page] = sec
    sec.refresh(false)
    return sec
end

--==================================================
-- COMPONENTS
--==================================================
local function ColorPair(name)
    if name == "red" or name == "blue" then
        return C.Accent, C.AccentDark, C.White
    elseif name == "dark" or name == "green" then
        return C.Dark, C.Dark2, C.White
    end
    return C.Yellow, C.YellowDark, C.Text -- ขาวเงิน
end

local function Toggle(page, o)
    local state = Config[o.key] == true
    table.insert(ToggleKeys, o.key)
    local face, holder = Card(page, 64, true)
    Register(holder, o.title, o.desc or "")
    local faceStroke = face:FindFirstChildOfClass("UIStroke")

    local tint = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.Accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, face)
    Corner(tint, 14)
    New("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, tint)

    local title = Label(face, o.title, 14, FNT.B, C.Text)
    title.Position = UDim2.fromOffset(16, 10)
    title.Size = UDim2.new(1, -150, 0, 20)
    local desc = Label(face, o.desc or "", 11, FNT.R, C.Sub)
    desc.Position = UDim2.fromOffset(16, 32)
    desc.Size = UDim2.new(1, -150, 0, 18)

    local tag = Label(face, nil, 11, FNT.Title, C.Muted, Enum.TextXAlignment.Right)
    tag.Position = UDim2.new(1, -134, 0, 0)
    tag.Size = UDim2.new(0, 56, 1, 0)
    local tagApply = Bind(tag, function(lang)
        return Res(state and "on" or "off", lang)
    end)

    local track = New("Frame", {
        Size = UDim2.fromOffset(52, 28),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = C.Off,
    }, face)
    Corner(track, 14)
    Stroke(track, C.Ink, 1.5, 0.45)
    local knob = New("Frame", {
        Size = UDim2.fromOffset(20, 20),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 4, 0.5, 0),
        BorderSizePixel = 0,
        BackgroundColor3 = C.White,
    }, track)
    Corner(knob, 10)
    Stroke(knob, C.Ink, 1.5, 0.45)

    local function render(animate)
        Apply(track, animate, { BackgroundColor3 = state and C.Accent or C.Off })
        if animate then
            Tween(knob, 0.28, { Position = state and UDim2.new(0, 28, 0.5, 0) or UDim2.new(0, 4, 0.5, 0) }, Enum.EasingStyle.Back)
        else
            knob.Position = state and UDim2.new(0, 28, 0.5, 0) or UDim2.new(0, 4, 0.5, 0)
        end
        Apply(tint, animate, { BackgroundTransparency = state and 0.78 or 1 })
        Apply(tag, animate, { TextColor3 = state and C.AccentDark or C.Muted })
        tagApply()
        if faceStroke then
            Apply(faceStroke, animate, { Color = state and C.Accent or C.Line, Transparency = 0 })
        end
    end
    render(false)

    local function set(v, fire)
        state = v
        SetConfig(o.key, v)
        render(true)
        UpdateCoins(true)
        if fire then
            -- บีบตัวลูกบิดเล็กน้อย
            knob.Size = UDim2.fromOffset(26, 16)
            Tween(knob, 0.25, { Size = UDim2.fromOffset(20, 20) }, Enum.EasingStyle.Back)
            if v then
                local cx, cy = CenterOf(knob)
                SparkBurst(cx, cy, 5)
                Popup(cx, cy - 16, Res("on"), C.Accent)
            end
            Sfx(v and "on" or "off")
            if o.callback then
                task.spawn(o.callback, v)
            end
        end
    end

    face.MouseButton1Click:Connect(function()
        set(not state, true)
    end)

    Refreshers[#Refreshers + 1] = function()
        state = Config[o.key] == true
        render(false)
        UpdateCoins(false)
        if o.callback then
            task.spawn(o.callback, state)
        end
    end

    if o.callback then
        task.defer(o.callback, state)
    end
    UpdateCoins(false)

    return {
        Get = function()
            return state
        end,
        Set = function(v)
            set(v, true)
        end,
    }
end

local function Slider(page, o)
    local min, max, step = o.min, o.max, o.step or 1
    local face, holder = Card(page, 82)
    Register(holder, o.title, o.desc or "")

    local title = Label(face, o.title, 14, FNT.B, C.Text)
    title.Position = UDim2.fromOffset(16, 9)
    title.Size = UDim2.new(1, -120, 0, 20)
    local desc = Label(face, o.desc or "", 11, FNT.R, C.Sub)
    desc.Position = UDim2.fromOffset(16, 30)
    desc.Size = UDim2.new(1, -120, 0, 18)

    local badge = New("Frame", {
        Size = UDim2.fromOffset(76, 26),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 10),
        BorderSizePixel = 0,
        BackgroundColor3 = C.RedSoft,
    }, face)
    Corner(badge, 13)
    Stroke(badge, C.Accent, 1.5, 0.5)
    local val = Label(badge, nil, 13, FNT.Title, C.AccentDark, Enum.TextXAlignment.Center)
    val.Size = UDim2.fromScale(1, 1)

    local bar = New("Frame", {
        Size = UDim2.new(1, -44, 0, 12),
        Position = UDim2.fromOffset(22, 58),
        BorderSizePixel = 0,
        BackgroundColor3 = C.Card2,
    }, face)
    Corner(bar, 6)
    Stroke(bar, C.Line, 1.5, 0)
    local fill = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        BorderSizePixel = 0,
        BackgroundColor3 = C.Accent,
    }, bar)
    Corner(fill, 6)
    Gradient(fill, 90, C.AccentLight, C.Accent)

    local knob = New("Frame", {
        Size = UDim2.fromOffset(22, 22),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        BorderSizePixel = 0,
        BackgroundColor3 = C.White,
    }, bar)
    Corner(knob, 11)
    Stroke(knob, C.Accent, 2, 0)
    for _, rot in ipairs({ 0, 45 }) do
        local gem = New("Frame", {
            Size = UDim2.fromOffset(9, 9),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BorderSizePixel = 0,
            BackgroundColor3 = C.Accent,
            Rotation = rot,
        }, knob)
        Corner(gem, 1)
    end

    local hit = New("TextButton", {
        Size = UDim2.new(1, -32, 0, 32),
        Position = UDim2.fromOffset(16, 48),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, face)

    local value = Config[o.key]

    local function show()
        local a = (value - min) / (max - min)
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.fromScale(a, 0.5)
        val.Text = string.format("%g", value) .. (o.suffix or "")
    end

    local lastTick = 0
    local function setValue(v, fire)
        v = math.clamp(math.floor((v - min) / step + 0.5) * step + min, min, max)
        if v == value and fire then
            return
        end
        value = v
        show()
        if fire then
            SetConfig(o.key, v)
            if os.clock() - lastTick > 0.06 then
                lastTick = os.clock()
                Sfx("slide")
            end
            if o.callback and not o.releaseOnly then
                task.spawn(o.callback, v)
            end
        end
    end

    local dragging = false
    local function fromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        setValue(min + (max - min) * a, true)
    end

    hit.InputBegan:Connect(function(input)
        if IsPointer(input) then
            dragging = true
            page.ScrollingEnabled = false
            Tween(knob, 0.12, { Size = UDim2.fromOffset(28, 28) }, Enum.EasingStyle.Back)
            fromX(input.Position.X)
        end
    end)
    Track(UIS.InputChanged:Connect(function(input)
        if dragging and IsMove(input) then
            fromX(input.Position.X)
        end
    end))
    Track(UIS.InputEnded:Connect(function(input)
        if dragging and IsPointer(input) then
            dragging = false
            page.ScrollingEnabled = true
            Tween(knob, 0.15, { Size = UDim2.fromOffset(22, 22) }, Enum.EasingStyle.Back)
            if o.callback and o.releaseOnly then
                task.spawn(o.callback, value)
            end
        end
    end))

    value = math.clamp(value, min, max)
    show()

    Refreshers[#Refreshers + 1] = function()
        value = math.clamp(Config[o.key], min, max)
        show()
        if o.callback then
            task.spawn(o.callback, value)
        end
    end

    if o.callback and not o.releaseOnly then
        task.defer(o.callback, value)
    end
end

-- ปุ่มกดทำงานครั้งเดียว
local function Button(page, o)
    local face, holder = Card(page, 62)
    Register(holder, o.title, o.desc or "")

    local title = Label(face, o.title, 14, FNT.B, C.Text)
    title.Position = UDim2.fromOffset(16, 10)
    title.Size = UDim2.new(1, -150, 0, 20)
    local desc = Label(face, o.desc or "", 11, FNT.R, C.Sub)
    desc.Position = UDim2.fromOffset(16, 32)
    desc.Size = UDim2.new(1, -150, 0, 18)

    local fc, dc, tc = ColorPair(o.color)
    local bFace = Chunk(face, UDim2.fromOffset(104, 38), UDim2.new(1, -118, 0.5, -19), fc, dc, 11, 4)
    local showDone = false
    local bt = Label(bFace, nil, 12, FNT.Title, tc, Enum.TextXAlignment.Center)
    bt.Size = UDim2.fromScale(1, 1)
    if tc == C.White then
        Outline(bt, 0.25, dc)
    end
    local btApply = Bind(bt, function(lang)
        if showDone then
            return Res("done", lang)
        end
        return Res(o.text or "RUN", lang)
    end)

    bFace.MouseButton1Click:Connect(function()
        Sfx("click")
        showDone = true
        btApply()
        task.delay(0.9, function()
            showDone = false
            btApply()
        end)
        if o.callback then
            task.spawn(o.callback)
        end
    end)
end

local function InfoRow(page, title, desc, iconKind)
    local face, holder = Card(page, 62)
    Register(holder, title, desc or "")
    local chip = New("Frame", {
        Size = UDim2.fromOffset(38, 38),
        Position = UDim2.fromOffset(12, 11),
        BorderSizePixel = 0,
        BackgroundColor3 = C.RedSoft,
    }, face)
    Corner(chip, 11)
    Stroke(chip, C.Accent, 1.5, 0.55)
    local paint = Icon(chip, iconKind or "info", 10, 10)
    paint(C.Accent)
    local t = Label(face, title, 13, FNT.B, C.Text)
    t.Position = UDim2.fromOffset(60, 10)
    t.Size = UDim2.new(1, -72, 0, 20)
    local d = Label(face, desc or "", 11, FNT.R, C.Sub)
    d.Position = UDim2.fromOffset(60, 32)
    d.Size = UDim2.new(1, -72, 0, 18)
    return face
end

--==================================================
-- UTILS
--==================================================
local function CopyText(s)
    local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
    if fn then
        local ok = pcall(fn, s)
        return ok
    end
    return false
end

--==================================================
-- REJOIN (เลือกเซิร์ฟคนน้อยที่สุดในแมพนี้) + AUTO REJOIN
--==================================================
local GuiService = game:GetService("GuiService")
local HttpRequest = (syn and syn.request) or http_request or request or (http and http.request)
    or (fluxus and fluxus.request)

local Rejoining = false

-- คืน server ที่มีคนน้อยที่สุด (ไม่นับเซิร์ฟนี้ / เซิร์ฟเต็ม) หรือ nil
local function FindLowServer()
    if not HttpRequest then
        return nil
    end
    local best, cursor = nil, nil
    for page = 1, 5 do
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId)
            .. "/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"
        if cursor then
            url = url .. "&cursor=" .. cursor
        end
        local ok, res = pcall(HttpRequest, { Url = url, Method = "GET" })
        if not ok or type(res) ~= "table" or not (res.StatusCode == 200 or res.Success) then
            break
        end
        local ok2, data = pcall(function()
            return HttpService:JSONDecode(res.Body)
        end)
        if not ok2 or type(data) ~= "table" or type(data.data) ~= "table" then
            break
        end
        for _, sv in ipairs(data.data) do
            if sv.id ~= game.JobId and type(sv.playing) == "number" and type(sv.maxPlayers) == "number"
                and sv.playing < sv.maxPlayers then
                if not best or sv.playing < best.playing then
                    best = sv
                end
            end
        end
        if best and best.playing <= 1 then
            break
        end
        cursor = data.nextPageCursor
        if type(cursor) ~= "string" then
            break
        end
        task.wait(0.35)
    end
    return best
end

local function Rejoin()
    if Rejoining then
        return
    end
    Rejoining = true
    task.spawn(function()
        local sv
        if Config.RejoinLowest then
            Toast("toast_finding")
            sv = FindLowServer()
        else
            Toast("toast_rejoining")
        end
        task.wait(0.5)
        local ok = pcall(function()
            if sv then
                Toast(Fmt("toast_found", sv.playing, sv.maxPlayers), true)
                task.wait(0.9)
                TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, LocalPlayer)
            else
                if Config.RejoinLowest then
                    Toast("toast_lowfail", false)
                    task.wait(1)
                end
                if #Players:GetPlayers() <= 1 then
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                else
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
                end
            end
        end)
        if not ok then
            Toast("toast_rejoin_fail", false)
            Rejoining = false
        else
            task.delay(8, function()
                Rejoining = false
            end)
        end
    end)
end

pcall(function()
    Track(TeleportService.TeleportInitFailed:Connect(function()
        Rejoining = false
        Toast("toast_rejoin_fail", false)
    end))
end)

-- Auto Rejoin: ถ้าหลุด/โดนเตะ ให้เข้าเซิร์ฟคนน้อยเอง
local AutoConns = {}
local AutoFired = false
local function AutoTrigger()
    if AutoFired then
        return
    end
    AutoFired = true
    Toast("toast_auto", false)
    task.wait(1.5)
    Rejoin()
    task.delay(15, function()
        AutoFired = false
    end)
end

local function ArmAutoRejoin(on)
    for _, c in ipairs(AutoConns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    AutoConns = {}
    if not on then
        return
    end
    pcall(function()
        AutoConns[#AutoConns + 1] = GuiService.ErrorMessageChanged:Connect(function(msg)
            if msg and msg ~= "" then
                task.spawn(AutoTrigger)
            end
        end)
    end)
    task.spawn(function()
        pcall(function()
            local overlay = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui", 5):WaitForChild("promptOverlay", 5)
            if overlay and Config.AutoRejoin then
                AutoConns[#AutoConns + 1] = overlay.ChildAdded:Connect(function(child)
                    if child.Name == "ErrorPrompt" then
                        task.spawn(AutoTrigger)
                    end
                end)
            end
        end)
    end)
end

-- ปุ่ม Discord: คัดลอกลิงก์เชิญ และพยายามสั่งเปิดแอป Discord บนเครื่อง (ต้องเป็นคอมที่เปิด Discord อยู่ + executor ที่มี request)
local DISCORD_CODE = "k9b2gqvWr4"
local DISCORD_URL = "https://discord.gg/" .. DISCORD_CODE

OpenDiscord = function()
    local copied = CopyText(DISCORD_URL)
    local opened = false
    if HttpRequest then
        pcall(function()
            local res = HttpRequest({
                Url = "http://127.0.0.1:6463/rpc?v=1",
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json",
                    ["Origin"] = "https://discord.com",
                },
                Body = HttpService:JSONEncode({
                    cmd = "INVITE_BROWSER",
                    args = { code = DISCORD_CODE },
                    nonce = HttpService:GenerateGUID(false),
                }),
            })
            if type(res) == "table" and (res.StatusCode == 200 or res.Success) then
                opened = true
            end
        end)
    end
    if opened then
        Toast("toast_dc_open", true)
    elseif copied then
        Toast("toast_dc_copy", true)
    else
        Toast("toast_noclip", false)
    end
end
--==================================================
-- HOME
--==================================================
local RefreshHome = function() end
local FloatApplyPosition

do
    local Home = MakePage("Home", "nav_home", "sub_home")

    -- Hero
    local hero = Card(Home, 96)
    hero.ClipsDescendants = true
    do
        local band = New("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = C.AccentLight,
            BorderSizePixel = 0,
        }, hero)
        Corner(band, 14)
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.8),
                NumberSequenceKeypoint.new(0.65, 0.94),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, band)
        local sheen = New("Frame", {
            Size = UDim2.new(0, 36, 1.7, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(-0.2, 0, 0.5, 0),
            Rotation = 18,
            BackgroundColor3 = C.White,
            BackgroundTransparency = 0.78,
            BorderSizePixel = 0,
        }, hero)
        task.spawn(function()
            while Screen.Parent do
                task.wait(4.5)
                if Main.Visible and FxOn() and CurrentTab == "Home" then
                    sheen.Position = UDim2.new(-0.2, 0, 0.5, 0)
                    Tween(sheen, 1.2, { Position = UDim2.new(1.2, 0, 0.5, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
                end
            end
        end)
    end
    do
        local av = New("ImageLabel", {
            Size = UDim2.fromOffset(64, 64),
            Position = UDim2.fromOffset(14, 14),
            BorderSizePixel = 0,
            BackgroundColor3 = C.Card2,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
        }, hero)
        Corner(av, 32)
        Stroke(av, C.Accent, 3, 0)
        local badge = New("TextLabel", {
            Size = UDim2.fromOffset(26, 16),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(60, 72),
            BackgroundColor3 = C.Red,
            BorderSizePixel = 0,
            Text = "P1",
            Font = FNT.Title,
            TextSize = 10,
            TextColor3 = C.White,
            ZIndex = 3,
        }, hero)
        Corner(badge, 8)
        Stroke(badge, C.White, 1.5, 0)
    end

    local function Greeting(lang)
        local hr = tonumber(os.date("%H")) or 12
        local key = (hr >= 5 and hr < 12 and "greet_morning")
            or (hr >= 12 and hr < 17 and "greet_afternoon")
            or (hr >= 17 and hr < 21 and "greet_evening")
            or "greet_night"
        return Res(key, lang)
    end
    local HeroSub = Label(hero, nil, 11, FNT.B, C.Muted)
    HeroSub.Position = UDim2.fromOffset(92, 14)
    HeroSub.Size = UDim2.new(0.5, -92, 0, 16)
    local HeroSubApply = Bind(HeroSub, Greeting)

    local HeroName = Label(hero, nil, 22, FNT.Title, C.Accent)
    HeroName.Text = LocalPlayer.DisplayName
    HeroName.Position = UDim2.fromOffset(92, 30)
    HeroName.Size = UDim2.new(0.5, -92, 0, 32)

    local HeroTag = Label(hero, nil, 10, FNT.M, C.Sub)
    HeroTag.Text = "@" .. LocalPlayer.Name
    HeroTag.Position = UDim2.fromOffset(92, 64)
    HeroTag.Size = UDim2.new(0.5, -92, 0, 14)

    local HeroClock = Label(hero, nil, 30, FNT.Title, C.Text, Enum.TextXAlignment.Right)
    HeroClock.Position = UDim2.new(0.5, 0, 0, 14)
    HeroClock.Size = UDim2.new(0.5, -18, 0, 40)
    local HeroDate = Label(hero, nil, 11, FNT.B, C.Muted, Enum.TextXAlignment.Right)
    HeroDate.Position = UDim2.new(0.5, 0, 0, 56)
    HeroDate.Size = UDim2.new(0.5, -18, 0, 16)

    -- HUD (แบบหน้าจอเกม)
    local HudHolder = New("Frame", {
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundTransparency = 1,
        LayoutOrder = Next(Home),
    }, Home)
    New("UIGridLayout", {
        CellSize = UDim2.new(0.25, -8, 1, 0),
        CellPadding = UDim2.fromOffset(10, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, HudHolder)

    local function Tile(spec, color)
        local face = Card(HudHolder, 68)
        local chip = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 17),
            Position = UDim2.fromOffset(10, 8),
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            TextColor3 = C.White,
            Font = FNT.B,
            TextSize = 9,
            Text = "",
        }, face)
        Corner(chip, 8)
        Pad(chip, 8, 8, 0, 0)
        Bind(chip, function(lang)
            return string.upper(Res(spec, lang))
        end)
        local v = Label(face, nil, 17, FNT.Title, C.Text)
        v.Position = UDim2.fromOffset(10, 30)
        v.Size = UDim2.new(1, -16, 0, 28)
        return v
    end
    local StatPlayers = Tile("hud_players", C.Accent)
    local StatTime = Tile("hud_time", C.Dark)
    local StatFps = Tile("hud_fps", C.Sub)
    local StatPing = Tile("hud_ping", C.AccentDark)

    -- ปุ่มลัด
    local Quick = New("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundTransparency = 1,
        LayoutOrder = Next(Home),
    }, Home)
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -7, 1, 0),
        CellPadding = UDim2.fromOffset(10, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Quick)

    local function QuickBtn(spec, colorName, cb)
        local fc, dc, tc = ColorPair(colorName)
        local f, h = Chunk(Quick, UDim2.new(1, 0, 1, 0), nil, fc, dc, 12, 4)
        h.LayoutOrder = Next(Quick)
        local t = Label(f, spec, 12, FNT.Title, tc, Enum.TextXAlignment.Center)
        t.Size = UDim2.fromScale(1, 1)
        if tc == C.White then
            Outline(t, 0.25, dc)
        end
        f.MouseButton1Click:Connect(function()
            Sfx("click")
            cb()
        end)
    end
    QuickBtn("q_rejoin", "red", Rejoin)
    QuickBtn("q_place", "dark", function()
        local ok = CopyText(tostring(game.PlaceId))
        Toast(ok and "toast_place" or "toast_noclip", ok)
    end)
    QuickBtn("q_job", "white", function()
        local ok = CopyText(tostring(game.JobId))
        Toast(ok and "toast_job" or "toast_noclip", ok)
    end)

    -- การ์ดแมพ
    local MapImage = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150"
    local map = Card(Home, 116)
    map.ClipsDescendants = true

    local MapBG = New("ImageLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = MapImage,
        ScaleType = Enum.ScaleType.Crop,
        ImageTransparency = 0.86,
    }, map)
    Corner(MapBG, 14)

    local MapIcon = New("ImageLabel", {
        Size = UDim2.fromOffset(86, 86),
        Position = UDim2.fromOffset(14, 14),
        BorderSizePixel = 0,
        Image = MapImage,
        ScaleType = Enum.ScaleType.Crop,
        BackgroundColor3 = C.Card2,
    }, map)
    Corner(MapIcon, 18)
    Stroke(MapIcon, C.Accent, 2, 0)

    local MapName = Label(map, nil, 17, FNT.Title, C.Text)
    MapName.Text = GameName
    MapName.Position = UDim2.fromOffset(114, 14)
    MapName.Size = UDim2.new(1, -128, 0, 26)

    local MapOwner, MapLoaded = nil, false
    local MapBy = Label(map, nil, 11, FNT.M, C.Sub)
    MapBy.Position = UDim2.fromOffset(114, 42)
    MapBy.Size = UDim2.new(1, -128, 0, 16)
    local MapByApply = Bind(MapBy, function(lang)
        if MapOwner then
            return Res(Fmt("map_by", MapOwner), lang)
        elseif MapLoaded then
            return ""
        end
        return Res("map_loading", lang)
    end)

    local Chips = New("Frame", {
        Size = UDim2.new(1, -128, 0, 26),
        Position = UDim2.fromOffset(114, 72),
        BackgroundTransparency = 1,
    }, map)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Chips)

    local function Chip(text, color)
        local c = New("TextLabel", {
            Size = UDim2.fromOffset(0, 24),
            AutomaticSize = Enum.AutomaticSize.X,
            BorderSizePixel = 0,
            Text = text,
            TextSize = 10,
            Font = FNT.B,
            LayoutOrder = Next(Chips),
            BackgroundColor3 = color or C.Card2,
            TextColor3 = C.Text,
        }, Chips)
        Corner(c, 12)
        Stroke(c, C.Line, 1.5, 0)
        Pad(c, 11, 11, 0, 0)
        return c
    end
    Chip("ID " .. tostring(game.PlaceId), C.RedSoft)
    local jid = tostring(game.JobId or "")
    Chip(jid ~= "" and ("JOB " .. string.sub(jid, 1, 6)) or "STUDIO", C.Card2)

    task.spawn(function()
        pcall(function()
            local info = MarketplaceService:GetProductInfo(game.PlaceId)
            if info then
                if info.Name and info.Name ~= "" then
                    GameName = tostring(info.Name)
                    MapName.Text = GameName
                    BrandSubApply()
                end
                if info.Creator and info.Creator.Name then
                    MapOwner = tostring(info.Creator.Name)
                end
            end
        end)
        MapLoaded = true
        MapByApply()
    end)

    -- กราฟ FPS
    local perf = Card(Home, 128)
    local PerfTitle = Label(perf, "perf_title", 13, FNT.Title, C.Text)
    PerfTitle.Position = UDim2.fromOffset(16, 10)
    PerfTitle.Size = UDim2.new(0.5, 0, 0, 20)
    local PerfAvg = Label(perf, nil, 11, FNT.B, C.AccentDark, Enum.TextXAlignment.Right)
    PerfAvg.Position = UDim2.new(0.5, 0, 0, 10)
    PerfAvg.Size = UDim2.new(0.5, -16, 0, 20)
    local PerfBars = New("Frame", {
        Size = UDim2.new(1, -32, 0, 76),
        Position = UDim2.fromOffset(16, 38),
        BackgroundTransparency = 1,
    }, perf)

    local PERF_N = 36
    local PerfBar, PerfHist = {}, {}
    for i = 1, PERF_N do
        local b = New("Frame", {
            Size = UDim2.new(1 / PERF_N, -3, 0, 3),
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new((i - 1) / PERF_N, 1, 1, 0),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
        }, PerfBars)
        Corner(b, 3)
        PerfBar[i] = b
        PerfHist[i] = 0
    end

    local function PerfUpdate()
        table.remove(PerfHist, 1)
        PerfHist[#PerfHist + 1] = Metrics.fps
        local peak, sum, cnt = 60, 0, 0
        for _, v in ipairs(PerfHist) do
            if v > peak then
                peak = v
            end
            if v > 0 then
                sum = sum + v
                cnt = cnt + 1
            end
        end
        for i, v in ipairs(PerfHist) do
            local b = PerfBar[i]
            b.Size = UDim2.new(1 / PERF_N, -3, math.clamp(v / peak, 0.05, 1), 0)
            b.BackgroundColor3 = Level(v, 50, 30, true)
            b.BackgroundTransparency = v == 0 and 1 or 0
        end
        PerfAvg.Text = Res(Fmt("perf_avg", cnt > 0 and math.floor(sum / cnt + 0.5) or 0))
    end

    local sessionStart = os.time()

    function RefreshHome()
        HeroSubApply()
        HeroClock.Text = os.date("%H:%M")
        HeroDate.Text = os.date("%d / %m / %Y")
        local sec = math.max(0, os.time() - sessionStart)
        StatPlayers.Text = string.format("%d/%d", #Players:GetPlayers(), Players.MaxPlayers)
        StatTime.Text = string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
        StatFps.Text = tostring(Metrics.fps)
        StatFps.TextColor3 = Level(Metrics.fps, 50, 30, true)
        StatPing.Text = tostring(Metrics.ping) .. " ms"
        StatPing.TextColor3 = Level(Metrics.ping, 80, 160, false)
        PerfUpdate()
    end

    LangHooks[#LangHooks + 1] = function()
        RefreshHome()
    end

    task.spawn(function()
        while Screen.Parent do
            RefreshStats()
            if Main.Visible then
                RefreshHome()
            end
            task.wait(0.5)
        end
    end)
end

--==================================================
-- FUNCTIONS
--==================================================
local Functions = MakePage("Functions", "nav_functions", "sub_functions")

--==================================================
-- >>> ADD YOUR FUNCTIONS <<<
--   title / desc ใส่เป็น string ธรรมดา หรือ {th="..", en=".."} ก็ได้ (เปลี่ยนภาษาตามอัตโนมัติ)
--   Toggle(Functions, { key="AutoFarm", title={th="..", en=".."}, desc={th="..", en=".."}, callback=function(v) ... end })
--   Slider(Functions, { key="Speed", title="..", desc="..", min=0, max=100, step=1, suffix="%", callback=function(v) end })
--   Button(Functions, { title="..", desc="..", text="RUN", color="yellow", callback=function() end })   -- color: yellow/red/green/blue
--   * อย่าลืมเพิ่ม key ใหม่ในตาราง Defaults ด้านบนด้วย (เพื่อให้เซฟ/โหลดได้)
--==================================================

Section(Functions, "sec_main")

Toggle(Functions, {
    key = "ExampleFunctionEnabled",
    title = "ex1_title",
    desc = "ex1_desc",
    callback = function(v)
        print("[NOXIUM] ExampleFunction:", v and "ON" or "OFF")
    end,
})

Slider(Functions, {
    key = "ExampleSlider",
    title = "exs_title",
    desc = "exs_desc",
    min = 0,
    max = 100,
    step = 1,
    suffix = "%",
    callback = function(v) end,
})

Section(Functions, "sec_extra")

Toggle(Functions, {
    key = "ExampleFunction2Enabled",
    title = "ex2_title",
    desc = "ex2_desc",
    callback = function(v)
        print("[NOXIUM] ExampleFunction2:", v and "ON" or "OFF")
    end,
})

Section(Functions, "sec_util")

do
    local afkConn
    Toggle(Functions, {
        key = "AntiAFK",
        title = "afk_title",
        desc = "afk_desc",
        callback = function(v)
            if afkConn then
                afkConn:Disconnect()
                afkConn = nil
            end
            if v then
                afkConn = LocalPlayer.Idled:Connect(function()
                    pcall(function()
                        local vu = game:GetService("VirtualUser")
                        vu:CaptureController()
                        vu:ClickButton2(Vector2.new())
                    end)
                end)
            end
        end,
    })

    local saved
    Toggle(Functions, {
        key = "FullBright",
        title = "fb_title",
        desc = "fb_desc",
        callback = function(v)
            pcall(function()
                if v then
                    if not saved then
                        saved = {
                            Brightness = Lighting.Brightness,
                            ClockTime = Lighting.ClockTime,
                            FogEnd = Lighting.FogEnd,
                            GlobalShadows = Lighting.GlobalShadows,
                            Ambient = Lighting.Ambient,
                            OutdoorAmbient = Lighting.OutdoorAmbient,
                        }
                    end
                    Lighting.Brightness = 2
                    Lighting.ClockTime = 14
                    Lighting.FogEnd = 100000
                    Lighting.GlobalShadows = false
                    Lighting.Ambient = Color3.new(1, 1, 1)
                    Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
                elseif saved then
                    for k, val in pairs(saved) do
                        Lighting[k] = val
                    end
                    saved = nil
                end
            end)
        end,
    })
end

Section(Functions, "sec_rejoin")

Toggle(Functions, {
    key = "RejoinLowest",
    title = "rjl_title",
    desc = "rjl_desc",
})

Toggle(Functions, {
    key = "AutoRejoin",
    title = "ar_title",
    desc = "ar_desc",
    callback = ArmAutoRejoin,
})

Button(Functions, {
    title = "rj_title",
    desc = "rj_desc",
    text = "rj_btn",
    color = "red",
    callback = Rejoin,
})

--==================================================
-- SETTINGS
--==================================================
local Settings = MakePage("Settings", "nav_settings", "sub_settings")

-- การ์ดเลือกภาษา (เปลี่ยนแล้วทั้ง UI เปลี่ยนทันที)
Section(Settings, "sec_language")
do
    local face, holder = Card(Settings, 80)
    Register(holder, "lang_title", "lang_desc", "language ภาษา english ไทย thai")
    local t = Label(face, "lang_title", 14, FNT.B, C.Text)
    t.Position = UDim2.fromOffset(16, 14)
    t.Size = UDim2.new(1, -270, 0, 20)
    local d = Label(face, "lang_desc", 11, FNT.R, C.Sub)
    d.Position = UDim2.fromOffset(16, 38)
    d.Size = UDim2.new(1, -270, 0, 18)

    local n = #Languages
    local cont = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(n * 112 + (n - 1) * 8, 42),
        BackgroundTransparency = 1,
    }, face)

    local btns = {}
    for i, l in ipairs(Languages) do
        local f, _, sh = Chunk(cont, UDim2.fromOffset(112, 42), UDim2.fromOffset((i - 1) * 120, 0), C.Card, C.CardShade, 12, 3)
        local dot = New("TextLabel", {
            Size = UDim2.fromOffset(24, 24),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            BackgroundColor3 = l.color,
            BorderSizePixel = 0,
            Text = l.short,
            Font = FNT.Title,
            TextSize = 10,
            TextColor3 = C.White,
        }, f)
        Corner(dot, 12)
        Stroke(dot, C.White, 1.5, 0)
        local nm = Label(f, nil, 13, FNT.Title, C.Text)
        nm.Text = l.name
        nm.Position = UDim2.fromOffset(38, 0)
        nm.Size = UDim2.new(1, -42, 1, 0)
        f.MouseButton1Click:Connect(function()
            if Lang ~= l.id then
                SetLanguage(l.id)
            else
                Sfx("click")
            end
        end)
        btns[l.id] = { f = f, sh = sh, nm = nm }
    end
    local function refreshLang()
        for id, b in pairs(btns) do
            local a = id == Lang
            Tween(b.f, 0.15, { BackgroundColor3 = a and C.Accent or C.Card })
            Tween(b.sh, 0.15, { BackgroundColor3 = a and C.AccentDark or C.CardShade })
            b.nm.TextColor3 = a and C.White or C.Text
        end
    end
    LangHooks[#LangHooks + 1] = refreshLang
    refreshLang()
end

Section(Settings, "sec_system")

Toggle(Settings, {
    key = "SoundEnabled",
    title = "sound_title",
    desc = "sound_desc",
})

Toggle(Settings, {
    key = "EffectsEnabled",
    title = "fx_title",
    desc = "fx_desc",
})

Toggle(Settings, {
    key = "StatsVisible",
    title = "stats_title",
    desc = "stats_desc",
    callback = function(v)
        StatsGui.Enabled = v
    end,
})

Section(Settings, "sec_display")

Slider(Settings, {
    key = "UIScalePercent",
    title = "scale_title",
    desc = "scale_desc",
    min = 60,
    max = 130,
    step = 5,
    suffix = "%",
    releaseOnly = true,
    callback = function()
        ApplyScale(true)
    end,
})

local DpiApply
do
    local face, holder = Card(Settings, 62)
    Register(holder, "dpi_title", "dpi dpi scale ขนาด สเกล")
    local chip = New("Frame", {
        Size = UDim2.fromOffset(38, 38),
        Position = UDim2.fromOffset(12, 11),
        BorderSizePixel = 0,
        BackgroundColor3 = C.RedSoft,
    }, face)
    Corner(chip, 11)
    Stroke(chip, C.Accent, 1.5, 0.55)
    local paint = Icon(chip, "grid", 10, 10)
    paint(C.Accent)
    local t = Label(face, "dpi_title", 13, FNT.B, C.Text)
    t.Position = UDim2.fromOffset(60, 10)
    t.Size = UDim2.new(1, -72, 0, 20)
    local d = Label(face, nil, 11, FNT.R, C.Sub)
    d.Position = UDim2.fromOffset(60, 32)
    d.Size = UDim2.new(1, -72, 0, 18)
    DpiApply = Bind(d, function(lang)
        local v = Viewport()
        return string.format(
            Res("dpi_desc", lang),
            math.floor(v.X + 0.5),
            math.floor(v.Y + 0.5),
            WindowScale(),
            Res(IsTouch and "dev_touch" or "dev_pc", lang)
        )
    end)
end
OnScaleChanged = function()
    if DpiApply then
        DpiApply()
    end
end

Section(Settings, "sec_config")

do
    local face, holder = Card(Settings, 66)
    Register(holder, "autosave_title", "config save บันทึก")
    local t = Label(face, "autosave_title", 14, FNT.B, C.Text)
    t.Position = UDim2.fromOffset(16, 10)
    t.Size = UDim2.new(1, -150, 0, 20)
    local d = Label(face, writefile and CONFIG_FILE or "nofile", 10, FNT.R, C.Muted)
    d.Position = UDim2.fromOffset(16, 34)
    d.Size = UDim2.new(1, -150, 0, 18)
    local pill = StatusPill(face, 118)
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -14, 0.5, 0)
end

do
local ResetFace, ResetHolder = Card(Settings, 54, true)
Register(ResetHolder, "reset_label", "reset รีเซ็ต")
local resetArmed = false
local ResetLabel = Label(ResetFace, nil, 13, FNT.Title, C.Red, Enum.TextXAlignment.Center)
ResetLabel.Size = UDim2.fromScale(1, 1)
local ResetApply = Bind(ResetLabel, function(lang)
    return Res(resetArmed and "reset_confirm" or "reset_label", lang)
end)

ResetFace.MouseButton1Click:Connect(function()
    if not resetArmed then
        resetArmed = true
        ResetApply()
        Sfx("click")
        task.delay(3, function()
            resetArmed = false
            ResetApply()
        end)
        return
    end
    resetArmed = false
    ResetApply()

    for k, v in pairs(Defaults) do
        Config[k] = v
    end
    Collapsed = {}
    for _, sec in ipairs(Sections) do
        sec.collapsed = false
        sec.refresh(true)
    end
    for _, fn in ipairs(Refreshers) do
        pcall(fn)
    end
    Tween(Main, 0.3, { Position = UDim2.fromScale(Config.WindowX, Config.WindowY) }, Enum.EasingStyle.Quint)
    ApplyScale(true)
    if FloatApplyPosition then
        FloatApplyPosition()
    end
    StatsBox.Position = UDim2.fromScale(Config.StatsX, Config.StatsY)
    StatsGui.Enabled = Config.StatsVisible
    SetLanguage(Config.Language, true)
    SelectTab(Config.LastTab)
    SaveConfig(true)
    Toast("toast_reset")
end)
end

--==================================================
-- ABOUT
--==================================================
local About = MakePage("About", "nav_about", "sub_about")

do
    local face = Card(About, 124)
    LogoMark(face, 88, UDim2.fromOffset(16, 16))
    local t = Label(face, nil, 26, FNT.Title, C.Text)
    t.RichText = true
    Bind(t, function()
        return string.format('NOXIUM <font color="#%s">HUB</font>', C.Accent:ToHex())
    end)
    t.Position = UDim2.fromOffset(116, 18)
    t.Size = UDim2.new(1, -132, 0, 38)
    local s = Label(face, Fmt("about_line", VERSION), 12, FNT.B, C.Sub)
    s.Position = UDim2.fromOffset(116, 58)
    s.Size = UDim2.new(1, -132, 0, 18)
    local row = New("Frame", {
        Position = UDim2.fromOffset(116, 84),
        Size = UDim2.new(1, -132, 0, 22),
        BackgroundTransparency = 1,
    }, face)
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)
    for i, col in ipairs({ C.Accent, C.White, C.Dark, C.Accent }) do
        local dot = New("Frame", {
            Size = UDim2.fromOffset(18, 18),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
            Rotation = 45,
            LayoutOrder = i,
        }, row)
        Corner(dot, 3)
        Stroke(dot, C.Line, 1.5, 0)
    end
end

Section(About, "sec_community")
Button(About, {
    title = "dc_title",
    desc = "dc_desc",
    text = "dc_btn",
    color = "dark",
    callback = function()
        OpenDiscord()
    end,
})

Section(About, "sec_shortcuts")
InfoRow(About, "sc_key_title", "sc_key_desc", "bolt")
InfoRow(About, "sc_float_title", "sc_float_desc", "grid")
InfoRow(About, "sc_top_title", "sc_top_desc", "sliders")
InfoRow(About, "sc_lang_title", "sc_lang_desc", "globe")

Section(About, "sec_info")
InfoRow(About, "info_dpi_title", "info_dpi_desc", "max")
InfoRow(About, "info_save_title", writefile and Fmt("info_save_desc", CONFIG_FILE) or "nofile", "info")

--==================================================
-- SEARCH
--==================================================
do
    local function runSearch()
        local q = string.lower(SearchBox.Text or "")
        q = string.gsub(q, "^%s+", "")
        q = string.gsub(q, "%s+$", "")
        Query = q
        for _, sec in ipairs(Sections) do
            for _, it in ipairs(sec.items) do
                it.matched = (q == "") or (string.find(it.search, q, 1, true) ~= nil)
            end
        end
        for _, it in ipairs(Loose) do
            it.matched = (q == "") or (string.find(it.search, q, 1, true) ~= nil)
            it.holder.Visible = it.matched
        end
        for _, sec in ipairs(Sections) do
            sec.refresh(false)
        end
        if q ~= "" and CurrentTab ~= "Functions" and CurrentTab ~= "Settings" and CurrentTab ~= "About" then
            SelectTab("Functions")
        end
    end
    SearchBox:GetPropertyChangedSignal("Text"):Connect(runSearch)
end

--==================================================
-- SIDEBAR CATEGORIES
--==================================================
Category("nav_home", "Home", "grid")
Category("nav_functions", "Functions", "sliders")
Category("nav_settings", "Settings", "ring")
Category("nav_about", "About", "info")

--==================================================
-- FLOATING BUTTON  (ปุ่มกลมสีดำ มีโลโก้ N แบบในภาพตัวอย่าง วางซ้ายบนใต้ปุ่ม Roblox)
--==================================================
local ToggleGui = New("ScreenGui", {
    Name = "NOXIUM_Floating",
    ResetOnSpawn = false,
    DisplayOrder = 999999,
    IgnoreGuiInset = true,
    Enabled = false,
}, PlayerGui)

local Float, FloatScale
do
local function FloatStartPos()
    if Config.FloatX < 0 or Config.FloatY < 0 then
        return UDim2.fromOffset(36, 96) -- ซ้ายบน ใต้ปุ่มเมนู Roblox
    end
    return UDim2.fromScale(Config.FloatX, Config.FloatY)
end

Float = New("Frame", {
    Size = UDim2.fromOffset(54, 54),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = FloatStartPos(),
    BackgroundTransparency = 1,
    Active = true,
}, ToggleGui)
FloatScale = Scaled(Float)

-- วงแหวนแดงเรืองแสง (กระเพื่อมออกจากปุ่มเป็นระยะ)
local FloatRing = New("Frame", {
    Size = UDim2.fromScale(1, 1),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundTransparency = 1,
}, Float)
Corner(FloatRing, 40)
local FloatRingStroke = Stroke(FloatRing, C.Accent, 2, 1)

local FFace = New("TextButton", {
    Size = UDim2.fromScale(1, 1),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = RGB(14, 14, 18),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    AutoButtonColor = false,
    Text = "",
}, Float)
Corner(FFace, 40)
local FStroke = Stroke(FFace, RGB(70, 70, 82), 1.5, 0)
LogoMark(FFace, 40, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))

local function FloatState(open)
    Tween(FStroke, 0.2, { Color = open and C.Accent or RGB(70, 70, 82), Thickness = open and 2 or 1.5 })
end

FFace.MouseEnter:Connect(function()
    Tween(FFace, 0.12, { Size = UDim2.fromScale(1.08, 1.08) })
    Sfx("hover")
end)
FFace.MouseLeave:Connect(function()
    Tween(FFace, 0.12, { Size = UDim2.fromScale(1, 1) })
end)
FFace.MouseButton1Down:Connect(function()
    Tween(FFace, 0.06, { Size = UDim2.fromScale(0.9, 0.9) })
end)
FFace.MouseButton1Up:Connect(function()
    Tween(FFace, 0.16, { Size = UDim2.fromScale(1.08, 1.08) }, Enum.EasingStyle.Back)
end)

task.spawn(function()
    while Screen.Parent do
        task.wait(3.2)
        if ToggleGui.Enabled and FxOn() then
            FloatRing.Size = UDim2.fromScale(1, 1)
            FloatRingStroke.Transparency = 0.25
            Tween(FloatRing, 1.2, { Size = UDim2.fromScale(1.7, 1.7) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            Tween(FloatRingStroke, 1.2, { Transparency = 1 })
        end
    end
end)

-- ให้สีขอบปุ่มตรงกับสถานะหน้าต่างเสมอ (เปิด = ขอบแดง) ไม่ว่าจะเปิด/ปิดจากทางไหน
task.spawn(function()
    local last
    while Screen.Parent do
        local v = Config.WindowVisible
        if v ~= last then
            last = v
            FloatState(v)
        end
        task.wait(0.25)
    end
end)

FloatApplyPosition = function()
    Float.Position = FloatStartPos()
end

MakeDraggable(FFace, Float, "FloatX", "FloatY", function()
    local nowOpen = not Config.WindowVisible
    local cx, cy = CenterOf(Float)
    SparkBurst(cx, cy, 6)
    FloatState(nowOpen)
    SetWindow(nowOpen)
end)
end

-- กดปุ่มลัด RightShift
Track(UIS.InputBegan:Connect(function(input, processed)
    if processed then
        return
    end
    if input.KeyCode == Enum.KeyCode.RightShift then
        SetWindow(not Config.WindowVisible)
    end
end))

--==================================================
-- START
--==================================================
-- ขอบสว่างด้านในหน้าต่าง ให้ดูเนี๊ยบและมีมิติ
do
    local rim = New("Frame", {
        Name = "InnerRim",
        Size = UDim2.new(1, -8, 1, -8),
        Position = UDim2.fromOffset(4, 4),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, Main)
    Corner(rim, 19)
    Stroke(rim, C.White, 1.5, 0.6)
end

ApplyScale(false)
SelectTab(Config.LastTab)
RefreshStats()
RefreshHome()
for _, h in ipairs(LangHooks) do
    pcall(h, Lang)
end

-- หน้าโหลดตอนเริ่ม (โลโก้ + แถบโหลด)
local function Splash(done)
    local card = New("CanvasGroup", {
        Size = UDim2.fromOffset(290, 134),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0,
        GroupTransparency = 1,
        ZIndex = 500,
    }, Screen)
    Corner(card, 22)
    Stroke(card, C.Accent, 2.5, 0)
    local cs = Scaled(card)
    LogoMark(card, 64, UDim2.fromOffset(18, 14))
    local t = Label(card, nil, 22, FNT.Title, C.Text)
    t.RichText = true
    t.Text = string.format('NOXIUM <font color="#%s">HUB</font>', C.Accent:ToHex())
    t.Position = UDim2.fromOffset(92, 22)
    t.Size = UDim2.new(1, -102, 0, 30)
    local sub = Label(card, nil, 11, FNT.B, C.Sub)
    sub.Text = "Premium Script Hub"
    sub.Position = UDim2.fromOffset(92, 54)
    sub.Size = UDim2.new(1, -100, 0, 16)
    local track = New("Frame", {
        Size = UDim2.new(1, -40, 0, 12),
        Position = UDim2.fromOffset(20, 96),
        BackgroundColor3 = C.Card2,
        BorderSizePixel = 0,
    }, card)
    Corner(track, 6)
    Stroke(track, C.Line, 1.5, 0)
    local fill = New("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.Accent,
        BorderSizePixel = 0,
    }, track)
    Corner(fill, 6)

    local base = cs.Scale
    cs.Scale = base * 0.8
    Tween(card, 0.25, { GroupTransparency = 0 })
    Tween(cs, 0.35, { Scale = base }, Enum.EasingStyle.Back)
    Tween(fill, 1.1, { Size = UDim2.new(1, 0, 1, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
    task.delay(1.3, function()
        Tween(card, 0.2, { GroupTransparency = 1 })
        Tween(cs, 0.22, { Scale = base * 1.08 })
        task.delay(0.24, function()
            card:Destroy()
            done()
        end)
    end)
end

local function Launch()
    ToggleGui.Enabled = true
    pcall(function()
        local target = FloatScale.Scale
        FloatScale.Scale = 0
        Tween(FloatScale, 0.6, { Scale = target }, Enum.EasingStyle.Back)
        task.delay(0.35, function()
            local cx, cy = CenterOf(Float)
            SparkBurst(cx, cy, 5)
        end)
    end)
    if Config.WindowVisible then
        Splash(function()
            if Config.WindowVisible then
                PlayOpen()
            end
        end)
    end
    task.delay(2.8, function()
        Toast(Fmt("toast_ready", VERSION), true)
    end)
end

Launch()

if not LoadedFromFile then
    SaveConfig(true)
end

print("[NOXIUM] UI Loaded " .. VERSION .. (LoadedFromFile and " (Config loaded)" or " (new Config)"))

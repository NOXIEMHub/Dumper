
getgenv().NOXIUM_KEY = "NOXIUM-XXXX-XXXX-XXXX-XXXX"

getgenv().Config = {
    Enabled = true,
    Debug = false,
    AutoRejoin = true,
    AntiAFK = true,
    Discord = {
        Invite = "https://discord.gg/YnzSW4z5NF",
        AutoCopyInvite = false,
        AutoJoinPrompt = false
    }
}

-- ฟังก์ชันช่วยคัดลอกลิงก์ Discord (ถ้าเปิด AutoCopyInvite = true)
if getgenv().Config.Discord.AutoCopyInvite and setclipboard then
    setclipboard(getgenv().Config.Discord.Invite)
end

-- ดึงโค้ดจากลิงก์และสั่งรัน
local req = (syn and syn.request) or (http and http.request) or http_request or request
local scriptUrl = "https://6qotbotkey3000.43.255.241.169.sslip.io/raw/d5b209c062dcd375"

local response = req({
    Url = scriptUrl,
    Method = "GET"
})

if response and response.Body then
    local executable = loadstring(response.Body)
    if executable then
        executable()
    end
end

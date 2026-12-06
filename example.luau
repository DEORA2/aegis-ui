--[[
    Starter for a new Potassium script on the Aegis UI.
    Loads the Aegis UI library from GitHub (DEORA2/aegis-ui). Run with:
        loadstring(readfile("MyScript.luau"))()
    Rename GAME, the flags ("Main/...") and the global key to suit the script.
    GAME also names the script's folder (Aegis/<GAME>), which holds its
    configs and autoload.txt.
]]

local GAME = "mygame"
local AegisEnv = getgenv()

-- Reloading: take the previous copy down first (its UI, connections, loops)
if AegisEnv.MyScriptLibrary then
    pcall(function() AegisEnv.MyScriptLibrary:Unload() end)
    AegisEnv.MyScriptLibrary = nil
end

local Library
do
    -- Aegis UI always comes from GitHub (DEORA2/aegis-ui). The last good
    -- download is kept in Aegis/AegisUI.cache.lua and used only when GitHub
    -- can't be reached. getgenv().AegisUIFile = "<workspace file>" loads that
    -- file instead, for testing a library change before it's pushed.
    local Url = "https://raw.githubusercontent.com/DEORA2/aegis-ui/main/AegisUI.lua"
    local Cache = "Aegis/AegisUI.cache.lua"
    local Env = (getgenv and getgenv()) or _G
    local Chunk, Problem
    if type(Env.AegisUIFile) == "string" and isfile(Env.AegisUIFile) then
        warn("[Aegis] loading the UI from " .. Env.AegisUIFile .. " (AegisUIFile is set)")
        Chunk, Problem = loadstring(readfile(Env.AegisUIFile), "=AegisUI")
    else
        local Ok, Source = pcall(game.HttpGet, game, Url)
        if Ok and type(Source) == "string" and #Source > 0 then
            Chunk, Problem = loadstring(Source, "=AegisUI")
            if Chunk then
                pcall(function()
                    if not isfolder("Aegis") then makefolder("Aegis") end
                    writefile(Cache, Source)
                end)
            end
        else
            Problem = Ok and "empty download" or Source
        end
        if not Chunk and isfile(Cache) then
            warn("[Aegis] couldn't load the UI from GitHub (" .. tostring(Problem) .. "), using the cached copy")
            Chunk, Problem = loadstring(readfile(Cache), "=AegisUI")
        end
    end
    assert(Chunk, "[Aegis] couldn't load the UI library: " .. tostring(Problem))
    Library = Chunk()
end
local Flags = Library.Flags
AegisEnv.MyScriptLibrary = Library

-- Aegis Midnight: near-black navy, layered surfaces, flat blue accent
-- ("Accent 2" only shows with Library.AccentGradient = true).
-- Applied before the window is built so every element is created in it.
local Theme = {
    ["Window Background"]  = Color3.fromRGB(10, 11, 15),
    ["Inline"]             = Color3.fromRGB(13, 15, 20),
    ["Text"]               = Color3.fromRGB(190, 196, 212),
    ["Text Bright"]        = Color3.fromRGB(241, 244, 251),
    ["Text Muted"]         = Color3.fromRGB(112, 119, 138),
    ["Section Background"] = Color3.fromRGB(18, 20, 27),
    ["Element"]            = Color3.fromRGB(28, 31, 41),
    ["Border"]             = Color3.fromRGB(36, 40, 53),
    ["Outline"]            = Color3.fromRGB(6, 7, 10),
    ["Dark Liner"]         = Color3.fromRGB(30, 34, 45),
    ["Risky"]              = Color3.fromRGB(242, 98, 110),
    ["Accent"]             = Color3.fromRGB(88, 164, 255),
    ["Accent 2"]           = Color3.fromRGB(150, 112, 255),
}
for Key, Value in Theme do Library.Theme[Key] = Value end
Library.Themes["Aegis Midnight"] = table.clone(Theme)

-- Configs and the autoload file go in this script's own folder inside the
-- library's Aegis folder (Aegis/<GAME>). Always build paths from
-- Library.Folders, never a fixed name. Lists of config names: *.json only.
local CONFIG_DIR = Library.Folders.Directory .. "/" .. GAME
local AUTOLOAD_FILE = CONFIG_DIR .. "/autoload.txt"
if not isfolder(Library.Folders.Directory) then makefolder(Library.Folders.Directory) end
if not isfolder(CONFIG_DIR) then makefolder(CONFIG_DIR) end
Library.Folders.Configs = CONFIG_DIR

-- Sidebar icons by page name (shapes: crosshair target eye sparkle sliders
-- layers user gear search dot shield globe camera monitor bolt)
Library.Skin.PageIcons.Main = "crosshair"
Library.Skin.PageIcons.Visuals = "eye"

-- The window frees the mouse while it's open (Library.FreeMouse = false if
-- the script handles the cursor itself) and is dragged by its sidebar/header
local Window = Library:Window({
    Name = "AEGIS  //  " .. GAME,
    Subtitle = GAME .. "  ·  premium",
    Size = UDim2.new(0, 900, 0, 640),
})

local MainTab = Window:Page({Name = "Main", Columns = 2})
local VisualsTab = Window:Page({Name = "Visuals", Columns = 2})
local SettingsTab = Window:Page({Name = "Settings", Columns = 2})

-- Side = column (1 left, 2 right); Order = position inside the column
local Combat = MainTab:Section({Name = "Combat", Side = 1, Order = 10})
local Enabled = Combat:Toggle({Name = "Enabled", Flag = "Main/Combat", Default = false,
    Tooltip = "What it does, in a line or two"})
Enabled:Keybind({Name = "Combat", Flag = "Main/Combat/Bind", Mode = "Toggle"})
Combat:Slider({Name = "Range", Flag = "Main/Combat/Range", Min = 0, Max = 200, Default = 50, Suffix = " studs", Decimals = 1})
Combat:Dropdown({Name = "Target", Flag = "Main/Combat/Target", Items = {"Closest", "Lowest Health"}, Multi = false, Default = "Closest"})
Combat:Toggle({Name = "Risky Thing", Flag = "Main/Combat/Risky", Default = false, Risky = true,
    Tooltip = "Risky toggles are tinted red"})

local Esp = VisualsTab:Section({Name = "ESP", Side = 1, Order = 10})
local Boxes = Esp:Toggle({Name = "Boxes", Flag = "Visuals/Boxes", Default = false})
Boxes:Colorpicker({Name = "Box Color", Flag = "Visuals/Boxes/Color", Default = Theme.Accent})

local Menu = SettingsTab:Section({Name = "Menu", Side = 1, Order = 10})
-- RightShift opens/closes the menu by default (Library.MenuKeybind)
Menu:Label({Text = "Menu Keybind", Alignment = "Left"}):Keybind({Name = "Menu", Flag = "menu_keybind",
    Default = Enum.KeyCode.RightShift, Mode = "Toggle", Callback = function()
        Library.MenuKeybind = Flags["menu_keybind"].Key
    end})
Menu:Button({Name = "Unload", Callback = function() Library:Unload() end})

-- Overlays
Library:KeybindList()
local Status = Library:InfoPanel({
    Name = "Status", Icon = "eye", Width = 220,
    Position = UDim2.new(1, -240, 0.5, -120),
    Empty = "Nothing to show",
})
Status:SetVisibility(true)
Status:SetRows({
    { Left = "Combat", Right = "off", RightColor = Theme["Text Muted"] },
    { Left = "Hit rate", Right = "62%", Bar = 0.62 },
})
Status:SetCount("2 rows")

-- Use Library:Connect (not :Connect) so Unload/reload disconnects it
Library:Connect(game:GetService("RunService").Heartbeat, function()
    -- per-frame work, gated on Flags["Main/Combat"]
end)

-- Unload switches every toggle off (so their callbacks undo the feature),
-- then cleans up everything below. Track anything else the script makes.
--   Library:Track(Drawing.new("Line"))                 removed on unload
--   Library:Track(workspace.ChildAdded:Connect(fn))    disconnected on unload
Library:OnUnload(function()
    -- put back anything the script changed in the game
end)

Library:Notification("Loaded " .. GAME, 4)

# Aegis UI

A dark, layered Roblox UI library for executor scripts, styled in the **Aegis Midnight** look: a near-black navy window, a sidebar with icon tabs, section cards, pill toggles and a blue-to-violet accent. It also has a watermark, a keybind list, info panels, notifications, search, and themes and configs saved to files.

It's a redesign of [samet.exe](https://github.com/sametexe001)'s UI library.

## Load it

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/DEORA2/aegis-ui/main/AegisUI.lua"), "=AegisUI")()
```

To use a local copy while editing the library, and the GitHub copy everywhere else:

```lua
local function LoadAegis()
    if isfile and isfile("AegisUI.lua") then
        local Chunk = loadstring(readfile("AegisUI.lua"), "=AegisUI")
        if Chunk then return Chunk() end
    end
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/DEORA2/aegis-ui/main/AegisUI.lua"), "=AegisUI")()
end
local Library = LoadAegis()
```

GitHub caches raw files for a few minutes, so a new push can take up to about 5 minutes to show up.

## Example

[`example.luau`](example.luau) builds a full window: the theme, pages, sections, every control type, the keybind list and an info panel. It also sets up a config folder for the script.

```lua
local Window = Library:Window({ Name = "AEGIS  //  game", Subtitle = "game  ·  premium", Size = UDim2.new(0, 900, 0, 640) })
local Tab = Window:Page({ Name = "Main", Columns = 2 })
local Section = Tab:Section({ Name = "Combat", Side = 1, Order = 10 })
Section:Toggle({ Name = "Enabled", Flag = "Main/Combat", Default = false, Tooltip = "What it does" })
Section:Slider({ Name = "Range", Flag = "Main/Range", Min = 0, Max = 200, Default = 50, Decimals = 1, Suffix = " studs" })
-- Decimals is the step size (1, 0.5, 0.1, 0.01), not a count of decimal places
```

Apply the theme **before** `Library:Window(...)`. Elements take their colours when they're created.

## Files it writes

Everything goes in an `Aegis` folder in the executor workspace:

| Path | Holds |
|---|---|
| `Aegis/Assets` | images and fonts the library downloads |
| `Aegis/Themes` | saved themes |
| `Aegis/<Script>/*.json` | each script's configs (point `Library.Folders.Configs` at it) |
| `Aegis/<Script>/autoload.txt` | the config that script loads on start |

## Credits

The original library is by samet.exe. The colour-picker images come from [sametexe001/images](https://github.com/sametexe001/images).

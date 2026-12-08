# Aegis UI

A dark, layered Roblox UI library for executor scripts, styled in the **Aegis Midnight** look: a near-black navy window with tight corners, a sidebar with icon tabs, flat section cards, slim switches and a single flat accent colour. It also has a watermark, a keybind list, info panels, notifications, search, and themes and configs saved to files.

It's a redesign of [samet.exe](https://github.com/sametexe001)'s UI library.

## Load it

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/DEORA2/aegis-ui/main/AegisUI.lua"), "=AegisUI")()
```

The loader in [`example.luau`](example.luau) does the same with two extras:

- **A fallback copy.** It saves each good download to `Aegis/AegisUI.cache.lua` and loads that only when GitHub can't be reached.
- **Testing a change before you push it.** Set `getgenv().AegisUIFile = "MyTest.lua"` (a file in the executor workspace) and run your script; the library loads from that file instead of GitHub. Set it back to `nil` afterwards.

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

## How it behaves

- **Moving the window:** drag it by the sidebar or the header. Sliders, buttons and the rest of the pages never move it.
- **Dropdowns and the keybind mode menu** open on the top layer next to their control. They flip upwards when there's no room below, stay inside the window and scroll if they're long, so no option is ever out of reach.
- **The mouse:** while the menu is open the cursor is free, even in first-person games, and clicks on the menu don't reach the game. When it closes, the game's mouse settings come back. Set `Library.FreeMouse = false` if your script handles the cursor itself.
- **Overlay positions:** the watermark, the keybind list and every info panel can be dragged, and where they sit is saved in configs as `Overlay/Watermark`, `Overlay/Keybinds` and `Overlay/Panel/<Name>`. A config without them (older configs) puts them back at their default spots. Pass `SavePosition = false` to `Library:InfoPanel` to opt a panel out, and call `Library:SavePosition(frame, "Name")` for your own draggable overlays.
- **Menu key:** RightShift opens and closes the menu (`Library.MenuKeybind`).
- **Accent:** flat by default. Set `Library.AccentGradient = true` before building the window to blend `Accent` into `Accent 2`.

## Unloading

`Library:Unload()` takes down everything the library loaded and is safe to call twice. In order:

1. Runs your `Library:OnUnload(function() ... end)` callbacks.
2. Switches off every toggle that's on and releases every keybind, so their callbacks undo what they turned on.
3. Disconnects every `Library:Connect` connection and cancels every `Library:Thread` loop.
4. Cleans up everything passed to `Library:Track(thing)`. That can be an Instance, a connection, a Drawing, a thread, a function, or anything with `Destroy`, `Remove` or `Disconnect`.
5. Destroys the window, popups, overlays and toasts, clears the library's state and removes every global that points at it.

```lua
Library:Track(workspace.ChildAdded:Connect(OnChild))   -- disconnected on unload
local Box = Library:Track(Drawing.new("Square"))         -- removed on unload
Library:OnUnload(function() Camera.FieldOfView = 70 end) -- your own cleanup
```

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

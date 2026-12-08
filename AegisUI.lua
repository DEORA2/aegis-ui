--[[
    Made by samet.exe

    Assign different flags to each element to prevent from configs overriding eachother
    Example script is at the bottom

    Documentation:
        function Library:Window(Data: table
        Name/name: string,
        Size/size: UDim2,
        GradientTitle/gradienttitle: table
    )

    function Window:Page(Data: table
        Name/name: string,
        Columns/columns: number
    )

    function Page:Section(Data: table
        Name/name: string,
        Side/side: number,
    )

    function Page:Playerlist()

    function Section:Label(Data: table
        Name/name: string,
        Alignment/alignment: string
    )

    function Section:Toggle(Data: table
        Name/name: string,
        Default/default: boolean,
        Flag/flag: string,
        Risky/risky: boolean,
        Callback/callback: function
    )

    function Section:Button(Data: table
        Name/name: string,
        Risky/risky: boolean,
        Callback/callback: function
    )

    function Section:Slider(Data: table
        Name/name: string,
        Min/min: number,
        Max/max: number,
        Decimals/decimals: number,
        Default/default: number,
        Suffix/suffix: string,
        Flag/flag: string,
        Callback/callback: function
    )

    function Section:Textbox(Data: table
        Name/name: string,
        Default/default: string,
        Placeholder/placeholder: string,
        Flag/flag: string,
        Callback/callback: function
    )

    function Section:Dropdown(Data: table
        Name/name: string,
        Items/items: table,
        Default/default: string,
        MaxSize/maxsize: number,
        Flag/flag: string,
        Multi/multi: boolean,
        Callback/callback: function
    )

    function Section:Listbox(Data: table
        Size/size: number,
        Items/items: table,
        Default/default: string,
        Multi/multi: boolean,
        Flag/flag: string,
        Callback/callback: function
    )

    function Label:Keybind(Data: table
        Name/name: string,
        Mode/mode: string,
        Default/default: EnumItem,
        Flag/flag: string,
        Callback/callback: function
    )

    function Label:Colorpicker(Data: table
        Name/name: string,
        Default/default: Color3,
        Alpha/alpha: number,
        Flag/flag: string,
        Callback/callback: function
    )

    function Toggle:Colorpicker(Data: table
        Name/name: string,
        Default/default: Color3,
        Alpha/alpha: number,
        Flag/flag: string,
        Callback/callback: function
    )

    function Toggle:Keybind(Data: table
        Name/name: string,
        Mode/mode: string,
        Default/default: EnumItem,
        Flag/flag: string,
        Callback/callback: function
    )

    function Sections:Textbox(Data: table
        Name/name: string,
        Default/default: string,
        Placeholder/placeholder: string,
        Flag/flag: string,
        Callback/callback: function
    )

    function Library:Watermark(Text: string)
    function Library:Notification(Text: string, Duration: number, Color: Color3, Icon: table)
    function Library:KeybindList()
]]

local LoadingTick = os.clock()


local Library do
    local UserInputService = game:GetService("UserInputService")
    local Players = game:GetService("Players")
    local Workspace = game:GetService("Workspace")
    local HttpService = game:GetService("HttpService")
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local CoreGui = cloneref and cloneref(game:GetService("CoreGui")) or game:GetService("CoreGui")

    gethui = gethui or function()
        return CoreGui
    end

    local LocalPlayer = Players.LocalPlayer
    local Camera = Workspace.CurrentCamera

    local Mouse = LocalPlayer:GetMouse()

    local FromRGB = Color3.fromRGB
    local FromHSV = Color3.fromHSV
    local FromHex = Color3.fromHex

    local RGBSequence = ColorSequence.new
    local RGBSequenceKeypoint = ColorSequenceKeypoint.new

    local NumSequence = NumberSequence.new
    local NumSequenceKeypoint = NumberSequenceKeypoint.new

    local UDim2New = UDim2.new
    local UDimNew = UDim.new
    local Vector2New = Vector2.new

    local InstanceNew = Instance.new

    local MathClamp = math.clamp
    local MathFloor = math.floor
    local MathAbs = math.abs
    local MathSin = math.sin

    local TableInsert = table.insert
    local TableFind = table.find
    local TableRemove = table.remove
    local TableConcat = table.concat
    local TableClone = table.clone
    local TableUnpack = table.unpack

    local StringFormat = string.format
    local StringFind = string.find
    local StringGSub = string.gsub

    Library = {
        Flags = { },

        -- Aegis fork of samet's library: same API, redesigned look
        AegisUI = true,

        MenuKeybind = tostring(Enum.KeyCode.RightShift),

        Tween = {
            Time = 0.18,
            Style = Enum.EasingStyle.Quart,
            Direction = Enum.EasingDirection.Out
        },

        -- Aegis keeps everything in its own folder in the executor workspace.
        -- Scripts point Configs at their own subfolder: Directory .. "/<Script>"
        Folders = {
            Directory = "Aegis",
            Configs = "Aegis/Configs",
            Assets = "Aegis/Assets",
            Themes = "Aegis/Themes"
        },

        Images = {
            ["Saturation"] = {"Saturation.png", "https://github.com/sametexe001/images/blob/main/saturation.png?raw=true" },
            ["Value"] = { "Value.png", "https://github.com/sametexe001/images/blob/main/value.png?raw=true" },
            ["Hue"] = { "Hue.png", "https://github.com/sametexe001/images/blob/main/horizontalhue.png?raw=true" },
            ["Checkers"] = { "Checkers.png", "https://github.com/sametexe001/images/blob/main/checkers.png?raw=true" },
        },

        Lists = {
            ["Neutral"] = {},
            ["Friendly"] = {},
            ["Priority"] = {},
        },

        -- Ignore below
        Pages = { },
        Sections = { },

        Connections = { },
        Threads = { },

        ThemeMap = { },
        ThemeItems = { },

        Themes = { },

        CurrentFrames = { },

        ThemeColorpickers = { },

        SetFlags = { },

        CopiedColor = nil,

        UnnamedConnections = 0,
        UnnamedFlags = 0,

        Holder = nil,
        NotifHolder = nil,
        Font = nil,
        KeyList = nil,
    }

    -- Every flag's value when its element is created (its default), in the
    -- form configs store it. LoadConfig puts settings a config doesn't
    -- mention back to these, so loading a config always gives the same
    -- result whatever was loaded before it.
    Library.FlagDefaults = { }
    local function ConfigValue(Value)
        if type(Value) == "table" and Value.Key then
            return { Key = tostring(Value.Key), Mode = Value.Mode }
        elseif type(Value) == "table" and Value.Color then
            return { Color = Value.HexValue, Alpha = Value.Alpha }
        end
        return Value
    end
    Library.ConfigValue = ConfigValue
    setmetatable(Library.SetFlags, {
        __newindex = function(Self, Flag, Setter)
            rawset(Self, Flag, Setter)
            if Library.FlagDefaults[Flag] ~= nil then return end
            local Value = ConfigValue(Library.Flags[Flag])
            if type(Value) == "table" then
                -- An empty table is a colour picker that isn't set up yet
                if next(Value) == nil then return end
                Value = table.clone(Value)
            end
            Library.FlagDefaults[Flag] = Value
        end,
    })

    local Keys = {
        ["Unknown"]           = "Unknown",
        ["Backspace"]         = "Back",
        ["Tab"]               = "Tab",
        ["Clear"]             = "Clear",
        ["Return"]            = "Return",
        ["Pause"]             = "Pause",
        ["Escape"]            = "Escape",
        ["Space"]             = "Space",
        ["QuotedDouble"]      = '"',
        ["Hash"]              = "#",
        ["Dollar"]            = "$",
        ["Percent"]           = "%",
        ["Ampersand"]         = "&",
        ["Quote"]             = "'",
        ["LeftParenthesis"]   = "(",
        ["RightParenthesis"]  = " )",
        ["Asterisk"]          = "*",
        ["Plus"]              = "+",
        ["Comma"]             = ",",
        ["Minus"]             = "-",
        ["Period"]            = ".",
        ["Slash"]             = "`",
        ["Three"]             = "3",
        ["Seven"]             = "7",
        ["Eight"]             = "8",
        ["Colon"]             = ":",
        ["Semicolon"]         = ";",
        ["LessThan"]          = "<",
        ["GreaterThan"]       = ">",
        ["Question"]          = "?",
        ["Equals"]            = "=",
        ["At"]                = "@",
        ["LeftBracket"]       = "LeftBracket",
        ["RightBracket"]      = "RightBracked",
        ["BackSlash"]         = "BackSlash",
        ["Caret"]             = "^",
        ["Underscore"]        = "_",
        ["Backquote"]         = "`",
        ["LeftCurly"]         = "{",
        ["Pipe"]              = "|",
        ["RightCurly"]        = "}",
        ["Tilde"]             = "~",
        ["Delete"]            = "Delete",
        ["End"]               = "End",
        ["KeypadZero"]        = "Keypad0",
        ["KeypadOne"]         = "Keypad1",
        ["KeypadTwo"]         = "Keypad2",
        ["KeypadThree"]       = "Keypad3",
        ["KeypadFour"]        = "Keypad4",
        ["KeypadFive"]        = "Keypad5",
        ["KeypadSix"]         = "Keypad6",
        ["KeypadSeven"]       = "Keypad7",
        ["KeypadEight"]       = "Keypad8",
        ["KeypadNine"]        = "Keypad9",
        ["KeypadPeriod"]      = "KeypadP",
        ["KeypadDivide"]      = "KeypadD",
        ["KeypadMultiply"]    = "KeypadM",
        ["KeypadMinus"]       = "KeypadM",
        ["KeypadPlus"]        = "KeypadP",
        ["KeypadEnter"]       = "KeypadE",
        ["KeypadEquals"]      = "KeypadE",
        ["Insert"]            = "Insert",
        ["Home"]              = "Home",
        ["PageUp"]            = "PageUp",
        ["PageDown"]          = "PageDown",
        ["RightShift"]        = "RightShift",
        ["LeftShift"]         = "LeftShift",
        ["RightControl"]      = "RightControl",
        ["LeftControl"]       = "LeftControl",
        ["LeftAlt"]           = "LeftAlt",
        ["RightAlt"]          = "RightAlt"
    }

    Library.__index = Library

    Library.Pages.__index = Library.Pages
    Library.Sections.__index = Library.Sections

    for _, FileName in Library.Folders do
        if not isfolder(FileName) then
            makefolder(FileName)
        end
    end

    -- Download each image once. An empty file is a failed download from
    -- before, so fetch it again instead of keeping it forever.
    for _, Image in Library.Images do
        local Path = Library.Folders.Assets .. "/" .. Image[1]
        if not isfile(Path) or #readfile(Path) == 0 then
            local Ok, Data = pcall(game.HttpGet, game, Image[2])
            if Ok and type(Data) == "string" and #Data > 0 then
                writefile(Path, Data)
            end
        end
    end

    local Themes = {
        ["Default"] = {
            ["Window Background"] = FromRGB(10, 11, 15),
            ["Inline"] = FromRGB(13, 15, 20),
            ["Text"] = FromRGB(190, 196, 212),
            ["Text Bright"] = FromRGB(241, 244, 251),
            ["Text Muted"] = FromRGB(112, 119, 138),
            ["Section Background"] = FromRGB(18, 20, 27),
            ["Element"] = FromRGB(28, 31, 41),
            ["Border"] = FromRGB(36, 40, 53),
            ["Outline"] = FromRGB(6, 7, 10),
            ["Dark Liner"] = FromRGB(30, 34, 45),
            ["Risky"] = FromRGB(242, 98, 110),
            ["Accent"] = FromRGB(88, 164, 255),
            ["Accent 2"] = FromRGB(150, 112, 255)
        },

        ["Bitchbot"] = {
            ["Window Background"] = FromRGB(33, 33, 33),
            ["Inline"] = FromRGB(14, 14, 14),
            ["Text"] = FromRGB(255, 255, 255),
            ["Section Background"] = FromRGB(18, 18, 18),
            ["Element"] = FromRGB(14, 14, 14),
            ["Border"] = FromRGB(0, 0, 0),
            ["Outline"] = FromRGB(19, 19, 19),
            ["Dark Liner"] = FromRGB(21, 21, 21),
            ["Risky"] = FromRGB(255, 50, 50),
            ["Accent"] = FromRGB(158, 79, 249)
        },

        ["Onetap"] = {
            ["Window Background"] = FromRGB(71, 71, 71),
            ["Inline"] = FromRGB(30, 30, 30),
            ["Text"] = FromRGB(244, 239, 232),
            ["Section Background"] = FromRGB(20, 20, 20),
            ["Element"] = FromRGB(33, 33, 33),
            ["Border"] = FromRGB(0, 0, 0),
            ["Outline"] = FromRGB(51, 51, 51),
            ["Dark Liner"] = FromRGB(22, 22, 20),
            ["Risky"] = FromRGB(255, 50, 50),
            ["Accent"] = FromRGB(237, 170, 0)
        },

        ["Aqua"] = {
            ["Window Background"] = FromRGB(71, 84, 99),
            ["Inline"] = FromRGB(31, 35, 39),
            ["Text"] = FromRGB(255, 255, 255),
            ["Section Background"] = FromRGB(22, 25, 28),
            ["Element"] = FromRGB(58, 66, 77),
            ["Border"] = FromRGB(48, 56, 63),
            ["Outline"] = FromRGB(20, 25, 30),
            ["Dark Liner"] = FromRGB(38, 45, 53),
            ["Risky"] = FromRGB(255, 50, 50),
            ["Accent"] = FromRGB(104, 214, 255)
        }
    }

    function remove_player_from_lists(player)
        for i, v in Library.Lists.Neutral do
            if v == player then
                table.remove(Library.Lists.Neutral, i)
                break
            end
        end
        for i, v in Library.Lists.Friendly do
            if v == player then
                table.remove(Library.Lists.Friendly, i)
                break
            end
        end
        for i, v in Library.Lists.Priority do
            if v == player then
                table.remove(Library.Lists.Priority, i)
                break
            end
        end
    end

    -- Older presets lack the Aegis keys: derive them so theme switching
    -- never hands nil to an element.
    for _, Preset in Themes do
        local Text = Preset["Text"] or FromRGB(200, 200, 200)
        local Back = Preset["Window Background"] or FromRGB(10, 10, 10)
        local Accent = Preset["Accent"] or FromRGB(88, 164, 255)
        Preset["Text Bright"] = Preset["Text Bright"] or Text:Lerp(FromRGB(255, 255, 255), 0.6)
        Preset["Text Muted"] = Preset["Text Muted"] or Text:Lerp(Back, 0.45)
        if not Preset["Accent 2"] then
            local H, S, V = Accent:ToHSV()
            Preset["Accent 2"] = FromHSV((H + 0.09) % 1, S, V)
        end
    end

    Library.Theme = TableClone(Themes["Default"])
    Library.Themes = Themes


    local Tween = { } do
        Tween.__index = Tween

        Tween.Create = function(self, Item, Info, Goal, IsRawItem)
            Item = IsRawItem and Item or Item.Instance
            Info = Info or TweenInfo.new(Library.Tween.Time, Library.Tween.Style, Library.Tween.Direction)

            local NewTween = {
                Tween = TweenService:Create(Item, Info, Goal),
                Info = Info,
                Goal = Goal,
                Item = Item
            }

            NewTween.Tween:Play()

            setmetatable(NewTween, Tween)

            return NewTween
        end

        Tween.Get = function(self)
            if not self.Tween then
                return
            end

            return self.Tween, self.Info, self.Goal
        end

        Tween.Pause = function(self)
            if not self.Tween then
                return
            end

            self.Tween:Pause()
        end

        Tween.Play = function(self)
            if not self.Tween then
                return
            end

            self.Tween:Play()
        end

        Tween.Clean = function(self)
            if not self.Tween then
                return
            end

            Tween:Pause()
            self = nil
        end
    end

    local Instances = { } do
        Instances.__index = Instances

        Instances.Create = function(self, Class, Properties)
            local NewItem = {
                Instance = InstanceNew(Class),
                Properties = Properties,
                Class = Class
            }

            setmetatable(NewItem, Instances)

            for Property, Value in NewItem.Properties do
                NewItem.Instance[Property] = Value
            end

            return NewItem
        end

        Instances.AddToTheme = function(self, Properties)
            if not self.Instance then
                return
            end

            Library:AddToTheme(self, Properties)
        end

        Instances.ChangeItemTheme = function(self, Properties)
            if not self.Instance then
                return
            end

            Library:ChangeItemTheme(self, Properties)
        end

        Instances.Connect = function(self, Event, Callback, Name)
            if not self.Instance then
                return
            end

            if not self.Instance[Event] then
                return
            end

            return Library:Connect(self.Instance[Event], Callback, Name)
        end

        Instances.Tween = function(self, Info, Goal)
            if not self.Instance then
                return
            end

            return Tween:Create(self, Info, Goal)
        end

        Instances.Disconnect = function(self, Name)
            if not self.Instance then
                return
            end

            return Library:Disconnect(Name)
        end

        Instances.Clean = function(self)
            if not self.Instance then
                return
            end

            self.Instance:Destroy()
            self = nil
        end

        -- Drag the frame by its handles (the whole frame by default).
        --   * A press on a button, text box or slider inside a handle never
        --     starts a drag, so controls can't move the window.
        --   * The drag ends on any mouse release, even off the frame, so it
        --     can't get stuck to the cursor.
        --   * The frame follows the cursor directly (no lagging tween) and
        --     always keeps a grabbable strip on screen.
        Instances.MakeDraggable = function(self, Handles)
            if not self.Instance then
                return
            end

            local Gui = self.Instance
            Handles = Handles or { Gui }
            -- Presses on it are the UI's, not the game's
            pcall(function() Gui.Active = true end)

            local Dragging = false
            local DragStart
            local StartPosition

            local function Set(Input)
                local DragDelta = Input.Position - DragStart
                local Screen = Library.Holder.Instance.AbsoluteSize
                local Size = Gui.AbsoluteSize
                local Anchor = Gui.AnchorPoint
                -- Where the frame's top-left corner would land on screen
                local Left = StartPosition.X.Scale * Screen.X + StartPosition.X.Offset + DragDelta.X - Anchor.X * Size.X
                local Top = StartPosition.Y.Scale * Screen.Y + StartPosition.Y.Offset + DragDelta.Y - Anchor.Y * Size.Y
                local ClampedLeft = MathClamp(Left, 40 - Size.X, Screen.X - 40)
                local ClampedTop = MathClamp(Top, 0, Screen.Y - 30)
                Gui.Position = UDim2New(
                    StartPosition.X.Scale, StartPosition.X.Offset + DragDelta.X + (ClampedLeft - Left),
                    StartPosition.Y.Scale, StartPosition.Y.Offset + DragDelta.Y + (ClampedTop - Top)
                )
            end

            for _, Handle in Handles do
                local HandleGui = typeof(Handle) == "Instance" and Handle or Handle.Instance
                Library:Connect(HandleGui.InputBegan, function(Input)
                    if Library.Unloaded then return end
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end
                    if Library.ActiveDrag or Library:IsOverControl(HandleGui) then
                        return
                    end
                    Dragging = true
                    Library.ActiveDrag = Gui
                    DragStart = Input.Position
                    StartPosition = Gui.Position
                end)
            end

            Library:Connect(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Dragging and Library.ActiveDrag == Gui then
                        Library.ActiveDrag = nil
                    end
                    Dragging = false
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                    -- The release was missed (alt-tab): drop the frame
                    if Input.UserInputType == Enum.UserInputType.MouseMovement and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                        Dragging = false
                        if Library.ActiveDrag == Gui then Library.ActiveDrag = nil end
                        return
                    end
                    Set(Input)
                end
            end)

            return Dragging
        end

        Instances.MakeResizeable = function(self, Minimum, Maximum)
            if not self.Instance then
                return
            end

            local Gui = self.Instance

            local Resizing = false
            local Start = UDim2New()
            local Delta = UDim2New()
            local ResizeMax = Gui.Parent.AbsoluteSize - Gui.AbsoluteSize

            local ResizeButton = Instances:Create("TextButton", {
				Parent = Gui,
				AnchorPoint = Vector2New(1, 1),
				BorderColor3 = FromRGB(0, 0, 0),
				Size = UDim2New(0, 8, 0, 8),
				Position = UDim2New(1, 0, 1, 0),
                Name = "\0",
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
                Visible = true,
                Text = ""
			})

            ResizeButton.Instance.Size = UDim2New(0, 14, 0, 14)
            ResizeButton.Instance.ZIndex = 50

            ResizeButton:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Library.ActiveDrag then return end
                    Resizing = true
                    Library.ActiveDrag = ResizeButton.Instance

                    Start = Gui.Size - UDim2New(0, Input.Position.X, 0, Input.Position.Y)
                end
            end)

            -- Released anywhere, not just over the grip, so resizing can't stick
            Library:Connect(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Resizing and Library.ActiveDrag == ResizeButton.Instance then
                        Library.ActiveDrag = nil
                    end
                    Resizing = false
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement and Resizing then
					ResizeMax = Maximum or Gui.Parent.AbsoluteSize - Gui.AbsoluteSize

					Delta = Start + UDim2New(0, Input.Position.X, 0, Input.Position.Y)
					Delta = UDim2New(0, math.clamp(Delta.X.Offset, Minimum.X, ResizeMax.X), 0, math.clamp(Delta.Y.Offset, Minimum.Y, ResizeMax.Y))

					Tween:Create(Gui, TweenInfo.new(0.17, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = Delta}, true)
                end
            end)

            return Resizing
        end

        Instances.OnHover = function(self, Function)
            if not self.Instance then
                return
            end

            return Library:Connect(self.Instance.MouseEnter, Function)
        end

        Instances.OnHoverLeave = function(self, Function)
            if not self.Instance then
                return
            end

            return Library:Connect(self.Instance.MouseLeave, Function)
        end

        Instances.Tooltip = function(self, Text)
            if not self.Instance then
                return
            end

            if Text == nil then
                return
            end

            local Gui = self.Instance

            local MouseLocation = UserInputService:GetMouseLocation()
            local RenderStepped
            local HoverId = 0

            -- Rounded card that wraps long text, shows after a short delay and
            -- tracks the cursor directly (no laggy position tween)
            local Tooltip = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "AegisTooltip",
                BackgroundColor3 = FromRGB(16, 18, 25),
                BorderSizePixel = 0,
                Size = UDim2New(0, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                Position = UDim2New(0, MouseLocation.X + 14, 0, MouseLocation.Y + 18),
                Visible = false,
                ZIndex = 2000,
            })
            Tooltip.Instance:SetAttribute("AegisTooltip", true)
            local Corner = InstanceNew("UICorner")
            Corner.CornerRadius = UDimNew(0, 5)
            Corner.Parent = Tooltip.Instance
            local TooltipStroke = Instances:Create("UIStroke", {
                Parent = Tooltip.Instance,
                Transparency = 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Round
            })  TooltipStroke:AddToTheme({Color = "Border"})

            local TooltipText = Instances:Create("TextLabel", {
                Parent = Tooltip.Instance,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2New(0, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                FontFace = Library.Font,
                Text = Text,
                RichText = true,
                TextTransparency = 1,
                TextColor3 = FromRGB(255, 255, 255),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 13,
                LineHeight = 1.15,
                ZIndex = 2001,
            })  TooltipText:AddToTheme({TextColor3 = "Text"})

            Instances:Create("UIPadding", {
                Parent = Tooltip.Instance,
                PaddingLeft = UDimNew(0, 10),
                PaddingRight = UDimNew(0, 10),
                PaddingTop = UDimNew(0, 7),
                PaddingBottom = UDimNew(0, 7)
            })

            local function Place()
                MouseLocation = UserInputService:GetMouseLocation()
                local Size = Tooltip.Instance.AbsoluteSize
                local Screen = Library.Holder.Instance.AbsoluteSize
                local X = MathClamp(MouseLocation.X + 14, 4, math.max(4, Screen.X - Size.X - 4))
                local Y = MouseLocation.Y + 18
                if Y + Size.Y > Screen.Y - 4 then Y = MouseLocation.Y - Size.Y - 10 end
                Tooltip.Instance.Position = UDim2New(0, X, 0, Y)
            end

            local function StopFollowing()
                if RenderStepped then
                    Library:Untrack(RenderStepped)
                    RenderStepped:Disconnect()
                    RenderStepped = nil
                end
            end

            Library:Connect(Gui.MouseEnter, function()
                HoverId += 1
                local Id = HoverId
                task.delay(0.3, function()
                    if Id ~= HoverId or Library.Unloaded then return end
                    Tooltip.Instance.Visible = true
                    Place()
                    Tooltip:Tween(TweenInfo.new(0.15), {BackgroundTransparency = 0.02})
                    TooltipText:Tween(TweenInfo.new(0.15), {TextTransparency = 0})
                    TooltipStroke:Tween(TweenInfo.new(0.15), {Transparency = 0})
                    StopFollowing()
                    RenderStepped = Library:Track(RunService.RenderStepped:Connect(Place))
                end)
            end)

            Library:Connect(Gui.MouseLeave, function()
                HoverId += 1
                Tooltip:Tween(TweenInfo.new(0.1), {BackgroundTransparency = 1})
                TooltipText:Tween(TweenInfo.new(0.1), {TextTransparency = 1})
                TooltipStroke:Tween(TweenInfo.new(0.1), {Transparency = 1})

                StopFollowing()
                task.delay(0.12, function()
                    if not RenderStepped then Tooltip.Instance.Visible = false end
                end)
            end)

            return Tooltip
        end
    end

    -- -----------------------------------------------------------------
    -- Skin: small helpers the redesigned components share
    -- -----------------------------------------------------------------
    local Skin = { AccentGradients = { }, Icons = { } }
    Library.Skin = Skin

    function Skin.Corner(Parent, Radius)
        local Corner = InstanceNew("UICorner")
        Corner.CornerRadius = typeof(Radius) == "UDim" and Radius or UDimNew(0, Radius or 6)
        Corner.Parent = Parent
        return Corner
    end

    function Skin.Stroke(Parent, ThemeKey, Thickness, Transparency)
        local Stroke = Instances:Create("UIStroke", {
            Parent = Parent,
            Thickness = Thickness or 1,
            Transparency = Transparency or 0,
            LineJoinMode = Enum.LineJoinMode.Round,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        })
        Stroke:AddToTheme({Color = ThemeKey or "Border"})
        return Stroke
    end

    function Skin.Padding(Parent, Top, Right, Bottom, Left)
        local Padding = InstanceNew("UIPadding")
        Padding.PaddingTop = UDimNew(0, Top or 0)
        Padding.PaddingRight = UDimNew(0, Right or Top or 0)
        Padding.PaddingBottom = UDimNew(0, Bottom or Top or 0)
        Padding.PaddingLeft = UDimNew(0, Left or Right or Top or 0)
        Padding.Parent = Parent
        return Padding
    end

    -- Accent fill on a white surface; recoloured on theme change. Flat
    -- (Accent only) by default for a clean look; set
    -- Library.AccentGradient = true before building the window to blend
    -- Accent -> Accent 2 instead.
    local function AccentSequence()
        local Accent = Library.Theme["Accent"]
        local Second = Library.AccentGradient and (Library.Theme["Accent 2"] or Accent) or Accent
        return RGBSequence(Accent, Second)
    end

    function Skin.AccentGradient(Parent, Rotation)
        local Gradient = InstanceNew("UIGradient")
        Gradient.Name = "AegisAccent"
        Gradient.Rotation = Rotation or 0
        Gradient.Color = AccentSequence()
        Gradient.Parent = Parent
        TableInsert(Skin.AccentGradients, Gradient)
        return Gradient
    end

    function Skin.RefreshGradients()
        local Sequence = AccentSequence()
        for Index = #Skin.AccentGradients, 1, -1 do
            local Gradient = Skin.AccentGradients[Index]
            if Gradient.Parent then
                Gradient.Color = Sequence
            else
                TableRemove(Skin.AccentGradients, Index)
            end
        end
    end

    -- Soft drop shadow: stacked rounded frames fading out behind a panel
    function Skin.Shadow(Parent, Radius, Spread, Strength)
        local Holder = InstanceNew("Frame")
        Holder.Name = "AegisShadow"
        Holder.BackgroundTransparency = 1
        Holder.Size = UDim2New(1, 0, 1, 0)
        Holder.ZIndex = 0
        Holder.Parent = Parent
        local Layers = Spread or 6
        for Index = 1, Layers do
            local Layer = InstanceNew("Frame")
            Layer.Name = "AegisShadowLayer"
            Layer.BackgroundColor3 = FromRGB(0, 0, 0)
            Layer.BorderSizePixel = 0
            Layer.BackgroundTransparency = 1 - (Strength or 0.22) * (1 - (Index - 1) / Layers) / Layers * 2.2
            Layer.AnchorPoint = Vector2New(0.5, 0.5)
            Layer.Position = UDim2New(0.5, 0, 0.5, 3)
            Layer.Size = UDim2New(1, Index * 4, 1, Index * 4)
            Layer.ZIndex = 0
            Skin.Corner(Layer, (Radius or 10) + Index * 2)
            Layer.Parent = Holder
        end
        return Holder
    end

    -- Vector icons drawn from rings, dots and bars (no image assets needed).
    -- Every piece is recoloured through Skin.TintIcon.
    local function IconPart(Parent, Props)
        local Part = InstanceNew("Frame")
        Part.BorderSizePixel = 0
        Part.BackgroundTransparency = 1
        Part.AnchorPoint = Vector2New(0.5, 0.5)
        for Key, Value in Props do
            if Key ~= "Ring" and Key ~= "Round" and Key ~= "Fill" then Part[Key] = Value end
        end
        if Props.Fill then Part.BackgroundTransparency = 0 end
        if Props.Round then Skin.Corner(Part, Props.Round == true and UDimNew(1, 0) or Props.Round) end
        if Props.Ring then
            local Stroke = InstanceNew("UIStroke")
            Stroke.Thickness = Props.Ring
            Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            Stroke.Parent = Part
        end
        Part.Parent = Parent
        return Part
    end

    local function At(X, Y) return UDim2New(0, X, 0, Y) end
    local function Box(W, H) return UDim2New(0, W, 0, H) end

    Skin.IconShapes = {
        crosshair = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(10, 10), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(8, 1.5), Size = Box(1.6, 4), Fill = true })
            IconPart(P, { Position = At(8, 14.5), Size = Box(1.6, 4), Fill = true })
            IconPart(P, { Position = At(1.5, 8), Size = Box(4, 1.6), Fill = true })
            IconPart(P, { Position = At(14.5, 8), Size = Box(4, 1.6), Fill = true })
        end,
        target = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(14, 14), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(7, 7), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(2.5, 2.5), Fill = true, Round = true })
        end,
        eye = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(15, 9), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(5, 5), Fill = true, Round = true })
        end,
        sparkle = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(1.8, 15), Fill = true, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(15, 1.8), Fill = true, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(1.6, 9), Fill = true, Round = true, Rotation = 45 })
            IconPart(P, { Position = At(8, 8), Size = Box(1.6, 9), Fill = true, Round = true, Rotation = -45 })
        end,
        sliders = function(P)
            for Index, Knob in { 5, 11, 7 } do
                local Y = 2.5 + (Index - 1) * 5.5
                IconPart(P, { Position = At(8, Y), Size = Box(15, 1.6), Fill = true, Round = true })
                IconPart(P, { Position = At(Knob, Y), Size = Box(4.5, 4.5), Fill = true, Round = true })
            end
        end,
        layers = function(P)
            IconPart(P, { Position = At(8, 6), Size = Box(9, 9), Ring = 1.6, Round = 2, Rotation = 45 })
            IconPart(P, { Position = At(8, 12.5), Size = Box(12, 1.6), Fill = true, Round = true })
        end,
        user = function(P)
            IconPart(P, { Position = At(8, 4.5), Size = Box(7, 7), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(8, 13.5), Size = Box(13, 6), Ring = 1.6, Round = UDimNew(0.5, 0) })
        end,
        gear = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(9, 9), Ring = 1.8, Round = true })
            for Step = 0, 7 do
                local Angle = Step * math.pi / 4
                IconPart(P, {
                    Position = At(8 + math.cos(Angle) * 6.2, 8 + math.sin(Angle) * 6.2),
                    Size = Box(3, 3), Fill = true, Round = 1, Rotation = Step * 45
                })
            end
        end,
        search = function(P)
            IconPart(P, { Position = At(7, 7), Size = Box(9, 9), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(12.2, 12.2), Size = Box(1.8, 5), Fill = true, Round = true, Rotation = -45 })
        end,
        dot = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(6, 6), Fill = true, Round = true })
        end,
        shield = function(P)
            IconPart(P, { Position = At(8, 5.5), Size = Box(12, 9), Ring = 1.6, Round = 2.5 })
            IconPart(P, { Position = At(8, 9.6), Size = Box(8.4, 8.4), Ring = 1.6, Round = 2, Rotation = 45 })
        end,
        globe = function(P)
            IconPart(P, { Position = At(8, 8), Size = Box(14, 14), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(6, 14), Ring = 1.4, Round = true })
            IconPart(P, { Position = At(8, 8), Size = Box(14, 1.4), Fill = true })
        end,
        camera = function(P)
            IconPart(P, { Position = At(8, 9), Size = Box(15, 10), Ring = 1.6, Round = 3 })
            IconPart(P, { Position = At(8, 9), Size = Box(5.5, 5.5), Ring = 1.6, Round = true })
            IconPart(P, { Position = At(5.5, 3.2), Size = Box(4.5, 2), Fill = true, Round = 1 })
        end,
        monitor = function(P)
            IconPart(P, { Position = At(8, 6.5), Size = Box(15, 10.5), Ring = 1.6, Round = 2 })
            IconPart(P, { Position = At(8, 13), Size = Box(1.6, 3), Fill = true })
            IconPart(P, { Position = At(8, 14.8), Size = Box(7, 1.6), Fill = true, Round = true })
        end,
        bolt = function(P)
            -- Z-shaped lightning: upper stroke ends left, lower stroke starts right
            IconPart(P, { Position = At(8.6, 4.7), Size = Box(2, 8), Fill = true, Round = true, Rotation = 35 })
            IconPart(P, { Position = At(8, 8), Size = Box(6, 2), Fill = true, Round = true })
            IconPart(P, { Position = At(7.4, 11.3), Size = Box(2, 8), Fill = true, Round = true, Rotation = 35 })
        end,
    }

    Skin.PageIcons = {
        Legit = "crosshair", Rage = "target", Visuals = "eye", ESP = "eye", Effects = "sparkle",
        Misc = "sliders", Skins = "layers", Players = "user", Settings = "gear",
        ["Anti Aim"] = "shield", World = "globe", Local = "camera", HUD = "monitor", Exploits = "bolt",
    }

    function Skin.Icon(Name, Parent, Color, Size)
        local Holder = InstanceNew("Frame")
        Holder.Name = "AegisIcon"
        Holder.BackgroundTransparency = 1
        Holder.Size = UDim2New(0, 16, 0, 16)
        Holder.Parent = Parent
        local Shape = Skin.IconShapes[Name] or Skin.IconShapes.dot
        Shape(Holder)
        if Size and Size ~= 16 then
            local Scale = InstanceNew("UIScale")
            Scale.Scale = Size / 16
            Scale.Parent = Holder
        end
        Skin.TintIcon(Holder, Color or FromRGB(255, 255, 255))
        return Holder
    end

    function Skin.TintIcon(Holder, Color, Animate)
        for _, Piece in Holder:GetDescendants() do
            if Piece:IsA("UIStroke") then
                if Animate then TweenService:Create(Piece, TweenInfo.new(0.18), {Color = Color}):Play() else Piece.Color = Color end
            elseif Piece:IsA("Frame") and Piece.BackgroundTransparency < 1 then
                if Animate then TweenService:Create(Piece, TweenInfo.new(0.18), {BackgroundColor3 = Color}):Play() else Piece.BackgroundColor3 = Color end
            end
        end
    end

    -- Old samet look used a white->grey "gloss" gradient on everything
    function Skin.IsGloss(Gradient)
        local Keys = Gradient.Color.Keypoints
        if #Keys ~= 2 or Gradient.Name == "AegisAccent" then return false end
        local A, B = Keys[1].Value, Keys[2].Value
        local Grey = math.abs(B.R - B.G) < 0.02 and math.abs(B.G - B.B) < 0.02 and B.R > 0.3 and B.R < 0.9
        return A.R > 0.85 and A.G > 0.85 and A.B > 0.85 and Grey
    end

    local CustomFont = { } do
        function CustomFont:New(Name, Weight, Style, Data)
            -- if isfile(Library.Folders.Assets .. "/" .. Name .. ".json") then
            --     return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
            -- end

            if not isfile(Library.Folders.Assets .. "/" .. Name .. ".ttf") then
                writefile(Library.Folders.Assets .. "/" .. Name .. ".ttf", game:HttpGet(Data.Url))
            end

            local FontData = {
                name = Name,
                faces = { {
                    name = "Regular",
                    weight = Weight,
                    style = Style,
                    assetId = getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".ttf")
                } }
            }

            writefile(Library.Folders.Assets .. "/" .. Name .. ".json", HttpService:JSONEncode(FontData))
            return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
        end

        function CustomFont:Get(Name)
            if isfile(Library.Folders.Assets .. "/" .. Name .. ".json") then
                return Font.new(getcustomasset(Library.Folders.Assets .. "/" .. Name .. ".json"))
            end
        end

        -- Builder Sans ships with the Roblox client: crisp at any size, no download
        local Family = "rbxasset://fonts/families/BuilderSans.json"
        Library.Font = Font.new(Family, Enum.FontWeight.Medium)
        Library.FontSemi = Font.new(Family, Enum.FontWeight.SemiBold)
        Library.FontBold = Font.new(Family, Enum.FontWeight.Bold)
        Library.FontMono = Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Medium)
    end

    Library.Holder = Instances:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        IgnoreGuiInset = true
    })

    -- Polish anything built the old way (popups, player list, ...): no
    -- gloss gradients, no hard pixel borders, rounded stroke joins.
    function Skin.Polish(Object)
        if Object:IsA("UIGradient") then
            if Skin.IsGloss(Object) then
                Object.Enabled = false
            end
        elseif Object:IsA("UIStroke") then
            Object.LineJoinMode = Enum.LineJoinMode.Round
        elseif Object:IsA("GuiObject") then
            Object.BorderSizePixel = 0
        end
    end
    Library.Holder.Instance.DescendantAdded:Connect(function(Object)
        task.defer(Skin.Polish, Object)
    end)

    -- Toasts stack bottom-right
    Library.NotifHolder = Instances:Create("Frame", {
        Parent = Library.Holder.Instance,
        BorderColor3 = FromRGB(0, 0, 0),
        AnchorPoint = Vector2New(1, 1),
        BackgroundTransparency = 1,
        Position = UDim2New(1, -18, 1, -18),
        Name = "\0",
        Size = UDim2New(0, 340, 1, -36),
        BorderSizePixel = 0,
        BackgroundColor3 = FromRGB(255, 255, 255)
    })

    Instances:Create("UIListLayout", {
        Parent = Library.NotifHolder.Instance,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDimNew(0, 8)
    })

    Library.GetImage = function(self, Image)
        local ImageData = self.Images[Image]

        if not ImageData then
            return
        end

        return getcustomasset(self.Folders.Assets .. "/" .. ImageData[1])
    end

    Library.Round = function(self, Number, Float)
        local Multiplier = 1 / (Float or 1)
        return MathFloor(Number * Multiplier) / Multiplier
    end

    -- Two coordinate spaces (the top bar is the difference, 58 px today):
    --   * AbsolutePosition / AbsoluteSize are measured from BELOW the top
    --     bar, even in this holder (which ignores the inset): its own
    --     AbsolutePosition is (0, -inset).
    --   * UDim2 offsets inside the holder and GetMouseLocation() are
    --     measured from the top of the screen.
    -- Gui -> holder offset: subtract Library:GuiOrigin(); mouse -> Gui
    -- space: Library:MouseInGui(). Mixing them put popups 58 px too high
    -- and made clicks miss.
    Library.GuiOrigin = function(self)
        return Library.Holder.Instance.AbsolutePosition
    end

    Library.MouseInGui = function(self)
        return UserInputService:GetMouseLocation() + Library.Holder.Instance.AbsolutePosition
    end

    Library.IsMouseOverFrame = function(self, Frame)
        if typeof(Frame) ~= "Instance" then
            Frame = Frame and Frame.Instance
        end
        if not Frame then return false end

        local Point = Library:MouseInGui()
        local AbsolutePosition = Frame.AbsolutePosition
        local AbsoluteSize = Frame.AbsoluteSize

        return Point.X >= AbsolutePosition.X and Point.X <= AbsolutePosition.X + AbsoluteSize.X
            and Point.Y >= AbsolutePosition.Y and Point.Y <= AbsolutePosition.Y + AbsoluteSize.Y
    end

    -- True when Object and every ancestor up to Root (or the holder) is visible
    Library.IsShown = function(self, Object, Root)
        Root = Root or (Library.Holder and Library.Holder.Instance)
        while Object and Object ~= Root do
            if Object:IsA("GuiObject") and not Object.Visible then return false end
            if Object:IsA("LayerCollector") and not Object.Enabled then return false end
            Object = Object.Parent
        end
        return Object ~= nil
    end

    -- True when the cursor is over a button, text box or other control inside
    -- Root. Frames use this so a press on a control never starts a drag.
    Library.IsOverControl = function(self, Root)
        for _, Object in Root:GetDescendants() do
            if (Object:IsA("GuiButton") or Object:IsA("TextBox")) and Object ~= Root
                and Library:IsMouseOverFrame(Object) and Library:IsShown(Object, Root) then
                return true
            end
        end
        return false
    end

    -- Where a popup (dropdown list, key menu, colour picker) goes next to
    -- the control that opened it: below when it fits, otherwise on the side
    -- with more room, kept inside the menu window (or the screen when the
    -- window is too small). Height shrinks to the room left; the list
    -- scrolls inside itself.  Returns X, Y, Height in holder pixels.
    Library.PlacePopup = function(self, Anchor, Width, Wanted, Gap, AlignRight)
        Gap = Gap or 6
        -- Worked out in Gui space (AbsolutePosition), returned as holder offsets
        local Origin = Library:GuiOrigin()
        local Screen = Library.Holder.Instance.AbsoluteSize
        local ScreenLow, ScreenHigh = Origin.Y + 8, Origin.Y + Screen.Y - 8
        local Low, High = ScreenLow, ScreenHigh
        local Ancestor = Anchor.Parent
        while Ancestor and Ancestor ~= Library.Holder.Instance do
            if Ancestor:GetAttribute("AegisWindow") then
                local WindowPosition, WindowSize = Ancestor.AbsolutePosition, Ancestor.AbsoluteSize
                Low = math.max(Low, WindowPosition.Y + 8)
                High = math.min(High, WindowPosition.Y + WindowSize.Y - 8)
                break
            end
            Ancestor = Ancestor.Parent
        end

        local Position, Size = Anchor.AbsolutePosition, Anchor.AbsoluteSize
        local Below = High - (Position.Y + Size.Y + Gap)
        local Above = (Position.Y - Gap) - Low
        local Need = math.min(Wanted, 96)
        if Below < Need and Above < Need then
            -- No room inside the window: use the whole screen
            Low, High = ScreenLow, ScreenHigh
            Below = High - (Position.Y + Size.Y + Gap)
            Above = (Position.Y - Gap) - Low
        end

        local Height, Y
        if Wanted <= Below or Below >= Above then
            Height = math.max(math.min(Wanted, Below), 0)
            Y = Position.Y + Size.Y + Gap
        else
            Height = math.min(Wanted, Above)
            Y = Position.Y - Gap - Height
        end

        local X = AlignRight and (Position.X + Size.X - Width) or Position.X
        X = MathClamp(X, Origin.X + 8, math.max(Origin.X + 8, Origin.X + Screen.X - Width - 8))
        return X - Origin.X, Y - Origin.Y, Height
    end

    -- The nearest ancestor that clips its children (a page column)
    Library.ClipParent = function(self, Object)
        local Parent = Object.Parent
        while Parent and Parent ~= Library.Holder.Instance do
            if Parent:IsA("GuiObject") and Parent.ClipsDescendants then return Parent end
            Parent = Parent.Parent
        end
    end

    -- True while Object is on screen and not scrolled out of its column
    Library.IsOnScreen = function(self, Object)
        if not Library:IsShown(Object) then return false end
        local Clip = Library:ClipParent(Object)
        if not Clip then return true end
        local Y = Object.AbsolutePosition.Y + Object.AbsoluteSize.Y / 2
        return Y >= Clip.AbsolutePosition.Y and Y <= Clip.AbsolutePosition.Y + Clip.AbsoluteSize.Y
    end

    -- Only one popup is open at a time; opening one closes the last
    Library.SetOpenPopup = function(self, Close)
        if Library.OpenPopup and Library.OpenPopup ~= Close then
            local Previous = Library.OpenPopup
            Library.OpenPopup = nil
            pcall(Previous)
        end
        Library.OpenPopup = Close
    end

    Library.ClosePopup = function(self, Close)
        if Close == nil or Library.OpenPopup == Close then
            Library.OpenPopup = nil
        end
    end

    -- True when the cursor is over an open dropdown list or key menu
    Library.IsOverPopup = function(self)
        for _, Child in Library.Holder.Instance:GetChildren() do
            if (Child.Name == "AegisDropdownList" or Child.Name == "AegisKeyMenu")
                and Child.Visible and Library:IsMouseOverFrame(Child) then
                return true
            end
        end
        return false
    end

    -- ---------------------------------------------------------------
    -- Cleanup. Everything the library makes is torn down by Unload:
    --   Library:Connect(Signal, Fn)  connections (disconnected)
    --   Library:Thread(Fn)           loops (cancelled)
    --   Library:Track(Thing)         any Instance, connection, Drawing,
    --                                thread, function or object with
    --                                Destroy / Remove / Disconnect
    --   Library:OnUnload(Fn)         your own cleanup, run first
    -- ---------------------------------------------------------------
    Library.Unloaded = false
    Library.Tracked = { }
    Library.UnloadCallbacks = { }
    Library.Toggles = { }
    Library.Keybinds = { }

    Library.Track = function(self, Thing)
        if Thing ~= nil then
            if Library.Unloaded then
                task.defer(Library.CleanThing, Library, Thing)
            else
                Library.Tracked[Thing] = true
            end
        end
        return Thing
    end

    Library.Untrack = function(self, Thing)
        if Thing ~= nil then Library.Tracked[Thing] = nil end
        return Thing
    end

    Library.OnUnload = function(self, Callback)
        TableInsert(Library.UnloadCallbacks, Callback)
        return Callback
    end

    Library.CleanThing = function(self, Thing)
        pcall(function()
            local Kind = typeof(Thing)
            if Kind == "RBXScriptConnection" then
                Thing:Disconnect()
            elseif Kind == "Instance" then
                Thing:Destroy()
            elseif Kind == "thread" then
                if coroutine.status(Thing) ~= "dead" then
                    local Ok = pcall(task.cancel, Thing)
                    if not Ok then pcall(coroutine.close, Thing) end
                end
            elseif Kind == "function" then
                Thing()
            else
                -- Tables, userdata and executor objects. Potassium's Drawing
                -- objects are typeof "DrawingObject" and throw on a missing
                -- field, so every field is read on its own.
                local function Field(Name)
                    local Ok, Value = pcall(function() return Thing[Name] end)
                    if Ok then return Value end
                    return nil
                end
                local Connection = Field("Connection")
                local Owned = Field("Instance")
                if Kind ~= "table" then
                    -- Drawings: hide first, removal alone isn't reflected
                    -- in their properties and isn't guaranteed to repaint
                    pcall(function() Thing.Visible = false end)
                end
                if typeof(Connection) == "RBXScriptConnection" then
                    Connection:Disconnect()
                elseif type(Field("Destroy")) == "function" then
                    Thing:Destroy()
                elseif type(Field("Remove")) == "function" then
                    Thing:Remove()
                elseif type(Field("Disconnect")) == "function" then
                    Thing:Disconnect()
                elseif typeof(Owned) == "Instance" then
                    Owned:Destroy()
                end
            end
        end)
    end

    -- Takes down everything this library loaded:
    --   1. your OnUnload callbacks
    --   2. every toggle that is on is switched off and every keybind is
    --      released, so their callbacks undo what they turned on
    --   3. every connection, loop and tracked object is cleaned up
    --   4. every window, popup, overlay and toast is destroyed
    --   5. the library's state is cleared and global references removed
    -- Safe to call more than once.
    Library.Unload = function(self)
        if Library.Unloaded then return end
        Library.Unloading = true

        local function Quiet(Function, ...)
            local Ok, Problem = pcall(Function, ...)
            if not Ok then warn("[Aegis] unload: " .. tostring(Problem)) end
        end

        -- 1. The script's own cleanup
        for Index = #Library.UnloadCallbacks, 1, -1 do
            Quiet(Library.UnloadCallbacks[Index])
        end

        -- 2. Switch features off so their callbacks restore the game
        for _, Keybind in Library.Keybinds do
            Quiet(Keybind.Release)
        end
        for _, Toggle in Library.Toggles do
            if Toggle.Value then
                Quiet(Toggle.Set, Toggle, false)
            end
        end

        Library.Unloaded = true

        -- 3. Connections, loops and tracked objects
        for _, Value in Library.Connections do
            pcall(function()
                if Value.Connection then Value.Connection:Disconnect() end
            end)
        end
        for _, Value in Library.Threads do
            Library:CleanThing(Value)
        end
        for Thing in Library.Tracked do
            Library:CleanThing(Thing)
        end

        -- 4. Everything on screen
        if Library.OpenPopup then
            pcall(Library.OpenPopup)
            Library.OpenPopup = nil
        end
        if Library.Holder then
            pcall(function() Library.Holder.Instance:Destroy() end)
        end

        -- 5. State and globals
        table.clear(Library.Connections)
        table.clear(Library.Threads)
        table.clear(Library.Tracked)
        table.clear(Library.UnloadCallbacks)
        table.clear(Library.Toggles)
        table.clear(Library.Keybinds)
        table.clear(Library.ThemeItems)
        table.clear(Library.ThemeMap)
        table.clear(Skin.AccentGradients)
        Library.ActiveDrag = nil
        Library.KeyList = nil

        local Env = (getgenv and getgenv()) or _G
        for Key, Value in Env do
            if Value == Library or Value == self then
                Env[Key] = nil
            end
        end
        Library.Unloading = false
    end

    Library.Thread = function(self, Function)
        local NewThread = coroutine.create(Function)

        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        -- Only threads still running (loops) need cancelling on unload
        if coroutine.status(NewThread) ~= "dead" then
            TableInsert(self.Threads, NewThread)
        end

        return NewThread
    end

    Library.SafeCall = function(self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, TableUnpack(Arguements))

        if not Success then
            if not Library.Unloading and not Library.Unloaded then
                Library:Notification("Error caught in function, report this to the devs:\n"..Result, 5, FromRGB(255, 0, 0))
            end
            warn(Result)
            return false
        end

        return Success
    end

    Library.Connect = function(self, Event, Callback, Name)
        Name = Name or StringFormat("Connection_%s_%s", self.UnnamedConnections + 1, HttpService:GenerateGUID(false))

        local NewConnection = {
            Event = Event,
            Callback = Callback,
            Name = Name,
            Connection = nil
        }

        -- After Unload nothing new gets connected
        if Library.Unloaded then
            return NewConnection
        end

        Library:Thread(function()
            NewConnection.Connection = Event:Connect(Callback)
        end)

        TableInsert(self.Connections, NewConnection)
        return NewConnection
    end

    Library.Disconnect = function(self, Name)
        for _, Connection in self.Connections do
            if Connection.Name == Name then
                Connection.Connection:Disconnect()
                break
            end
        end
    end

    -- Whatever was being dragged (window, slider, picker) is let go on every
    -- mouse release; deferred so each control's own handler runs first.
    Library:Connect(UserInputService.InputEnded, function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            task.defer(function() Library.ActiveDrag = nil end)
        end
    end)
    Library:Connect(UserInputService.WindowFocusReleased, function()
        Library.ActiveDrag = nil
    end)

    Library.NextFlag = function(self)
        local FlagNumber = self.UnnamedFlags + 1
        return StringFormat("Flag Number %s %s", FlagNumber, HttpService:GenerateGUID(false))
    end

    Library.AddToTheme = function(self, Item, Properties)
        Item = Item.Instance or Item

        local ThemeData = {
            Item = Item,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                Item[Property] = self.Theme[Value]
            else
                Item[Property] = Value
            end
        end

        TableInsert(self.ThemeItems, ThemeData)
        self.ThemeMap[Item] = ThemeData
    end

    local STIXZZ_CFG_OBF, STIXZZ_CFG_DEOBF do
        local _SHIFT, _REFT, _PTF, _OLM = 523, 112, 32, 775
        local dec_key = tostring(_SHIFT+_REFT/2/_PTF/_OLM):sub(0, 5)

        local hexencode = function(str)
            return (

                    str:gsub(".", function(char)
                        return string.format("%02x", char:byte())
                    end)
                )
        end

        local hexdecode = function(hex)
            return (
                hex:gsub("%x%x", function(digits)
                    return string.char(tonumber(digits, 16))
                end)
            )
        end

        local repeat_key = function(key, length)
            if #key >= length then return key:sub(1, length) end
            local result = ''
            for i = 1, math.floor(length / #key) do
                result = result .. key
            end
            if length % #key > 0 then
                result = result .. key:sub(1, length % #key)
            end
            return result
        end
        local xor = function(message, key)
            local rkey = repeat_key(key, #message)
            local result = ''
            for i = 1, #message do result = result .. string.char(bit32.bxor(message:sub(i, i):byte(), rkey:sub(i, i):byte())) end
            return result
        end

        STIXZZ_CFG_OBF = function(file)
            return hexencode(xor(file, dec_key))
        end;

        STIXZZ_CFG_DEOBF = function(content)
            local message = hexdecode(content)
            return xor(message, dec_key)
        end;


    end

    Library.GetConfig = function(self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = Value.HexValue, Alpha = Value.Alpha}
                else
                    Config[Index] = Value
                end
            end
        end)

        return STIXZZ_CFG_OBF(HttpService:JSONEncode(Config))
    end

    Library.LoadConfig = function(self, Config)
        local Decoded = HttpService:JSONDecode(STIXZZ_CFG_DEOBF(Config))

        -- Feature settings ("Tab/Name" flags) the config doesn't mention go
        -- back to their defaults first. Configs saved before off toggles were
        -- stored left those out, so loading one after another config kept
        -- that config's rage bot, fake lag, speed hack... switched on.
        local function Same(A, B)
            if A == nil and B == false then return true end
            if type(A) == "table" and type(B) == "table" then
                local OkA, JsonA = pcall(HttpService.JSONEncode, HttpService, A)
                local OkB, JsonB = pcall(HttpService.JSONEncode, HttpService, B)
                return OkA and OkB and JsonA == JsonB
            end
            return A == B
        end
        for Index, Default in Library.FlagDefaults do
            if Decoded[Index] ~= nil or not string.find(Index, "/", 1, true) then continue end
            local SetFunction = Library.SetFlags[Index]
            if not SetFunction or Same(ConfigValue(Library.Flags[Index]), Default) then continue end
            pcall(function()
                if type(Default) == "table" and Default.Key then
                    SetFunction(table.clone(Default))
                elseif type(Default) == "table" and Default.Color then
                    SetFunction(Default.Color, Default.Alpha)
                else
                    SetFunction(type(Default) == "table" and table.clone(Default) or Default)
                end
            end)
        end

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Key then
                    SetFunction(Value)
                elseif type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                else
                    SetFunction(Value)
                end
            end
        end)

        if Success then
            Library:Notification("Successfully loaded config", 5, FromRGB(0, 255, 0))
        end
    end

    Library.DeleteConfig = function(self, Config)
        if isfile(Library.Folders.Configs .. "/" .. Config) then
            delfile(Library.Folders.Configs .. "/" .. Config)
            Library:Notification("Deleted config " .. Config, 5, FromRGB(0, 255, 0))
        end
    end

    Library.SaveConfig = function(self, Config)
        if isfile(Library.Folders.Configs .. "/" .. Config) then
            writefile(Library.Folders.Configs .. "/" .. Config, Library:GetConfig())
            Library:Notification("Saved config " .. Config, 5, FromRGB(0, 255, 0))
        end
    end

    Library.RefreshConfigsList = function(self, Element)
        local CurrentList = { }
        local List = { }

        local files = listfiles(Library.Folders.Configs)

        for _, fullPath in next, files do
            local fileName = string.match(fullPath, "[^\\/]+$")
            -- configs only: a script's autoload.txt shares its config folder
            if fileName and string.match(fileName, ".%.json$") then
                table.insert(List, fileName)
            end
        end

        local IsNew = #List ~= #CurrentList

        if not IsNew then
            for i = 1, #List do
                if List[i] ~= CurrentList[i] then
                    IsNew = true
                    break
                end
            end
        end

        if IsNew then
            CurrentList = List
            Element:Refresh(CurrentList)
        end
    end

    Library.GetTheme = function(self)
        local Theme = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do
                if type(Value) == "table" and Value.Color and StringFind(Value.Flag, "Theme") then
                    Theme[Index] = {Color = Value.HexValue, Alpha = Value.Alpha}
                else
                end
            end
        end)

        return HttpService:JSONEncode(Theme)
    end

    Library.LoadTheme = function(self, Theme)
        local Decoded = HttpService:JSONDecode(Theme)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                end
            end
        end)

        if Success then
            Library:Notification("Successfully loaded theme", 5, FromRGB(0, 255, 0))
        end
    end

    Library.DeleteTheme = function(self, Theme)
        if isfile(Library.Folders.Themes .. "/" .. Theme) then
            delfile(Library.Folders.Themes .. "/" .. Theme)
            Library:Notification("Deleted theme " .. Theme .. ".json", 5, FromRGB(0, 255, 0))
        end
    end

    Library.SaveTheme = function(self, Theme)
        if isfile(Library.Folders.Themes .. "/" .. Theme) then
            writefile(Library.Folders.Themes .. "/" .. Theme, Library:GetTheme())
            Library:Notification("Saved theme " .. Theme .. ".json", 5, FromRGB(0, 255, 0))
        end
    end

    Library.RefreshThemeList = function(self, Element)
        local CurrentList = { }
        local List = { }

        local ThemeFolderName = StringGSub(Library.Folders.Themes, Library.Folders.Directory .. "/", "")

        for Index, Value in listfiles(Library.Folders.Themes) do
            local FileName = StringGSub(Value, Library.Folders.Directory .. "\\" .. ThemeFolderName .. "\\", "")
            List[Index] = FileName
        end

        local IsNew = #List ~= CurrentList

        if not IsNew then
            for Index = 1, #List do
                if List[Index] ~= CurrentList[Index] then
                    IsNew = true
                    break
                end
            end
        else
            CurrentList = List
            Element:Refresh(CurrentList)
        end
    end

    Library.ToRich = function(self, Text, Color)
        return `<font color="rgb({MathFloor(Color.R * 255)}, {MathFloor(Color.G * 255)}, {MathFloor(Color.B * 255)})">{Text}</font>`
    end

    Library.ChangeItemTheme = function(self, Item, Properties)
        Item = Item.Instance or Item

        if not self.ThemeMap[Item] then
            return
        end

        self.ThemeMap[Item].Properties = Properties
        self.ThemeMap[Item] = self.ThemeMap[Item]
    end

    Library.ChangeTheme = function(self, Theme, Color)
        if Color == nil then return end
        self.Theme[Theme] = Color

        for _, Item in self.ThemeItems do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                end
            end
        end

        if Theme == "Accent" or Theme == "Accent 2" then
            Skin.RefreshGradients()
        end
    end

    -- Overlays (watermark, keybind list, info panels) remember where they
    -- were dragged: each one's position is a setting, "Overlay/<Name>",
    -- saved in configs. Being a "Tab/Name" setting, a config that doesn't
    -- mention it (older configs) puts the overlay back at its default spot.
    -- Stored as { XScale, XOffset, YScale, YOffset }.
    Library.PositionNames = { }
    Library.SavePosition = function(self, Gui, Name)
        local Instance = typeof(Gui) == "Instance" and Gui or (Gui and Gui.Instance)
        if not Instance then return nil end
        local Base = "Overlay/" .. tostring(Name or "Panel")
        local Count = (Library.PositionNames[Base] or 0) + 1
        Library.PositionNames[Base] = Count
        local Flag = Count == 1 and Base or (Base .. " " .. Count)

        local function Pack(Position)
            return { Position.X.Scale, Position.X.Offset, Position.Y.Scale, Position.Y.Offset }
        end
        local function Valid(Value)
            if type(Value) ~= "table" then return false end
            for Index = 1, 4 do
                local Number = Value[Index]
                if type(Number) ~= "number" or Number ~= Number or math.abs(Number) > 1e5 then return false end
            end
            return true
        end
        -- A position saved on a bigger screen could land off this one
        local function KeepOnScreen()
            local Screen = Library.Holder.Instance.AbsoluteSize
            local Size, Anchor, Position = Instance.AbsoluteSize, Instance.AnchorPoint, Instance.Position
            if Screen.X <= 0 or Screen.Y <= 0 then return end
            local Left = Position.X.Scale * Screen.X + Position.X.Offset - Anchor.X * Size.X
            local Top = Position.Y.Scale * Screen.Y + Position.Y.Offset - Anchor.Y * Size.Y
            local ClampedLeft = MathClamp(Left, 40 - Size.X, Screen.X - 40)
            local ClampedTop = MathClamp(Top, 0, Screen.Y - 30)
            if ClampedLeft ~= Left or ClampedTop ~= Top then
                Instance.Position = UDim2New(Position.X.Scale, Position.X.Offset + (ClampedLeft - Left),
                    Position.Y.Scale, Position.Y.Offset + (ClampedTop - Top))
            end
        end

        -- The flag holds the default before the setter is registered, so
        -- the default recorded for config loads is where it starts
        Library.Flags[Flag] = Pack(Instance.Position)
        Library.SetFlags[Flag] = function(Value)
            if not Valid(Value) then return end
            Instance.Position = UDim2New(Value[1], Value[2], Value[3], Value[4])
            task.defer(function()
                pcall(KeepOnScreen)
                Library.Flags[Flag] = Pack(Instance.Position)
            end)
            Library.Flags[Flag] = Pack(Instance.Position)
        end
        Library:Connect(Instance:GetPropertyChangedSignal("Position"), function()
            Library.Flags[Flag] = Pack(Instance.Position)
        end)
        return Flag
    end

    Library.Watermark = function(self, Text, Icon)
        local Watermark = { }

        local Items = { } do
            Items["Watermark"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                AnchorPoint = Vector2New(1, 0),
                Name = "\0",
                Position = UDim2New(1, -18, 0, 16),
                Size = UDim2New(0, 0, 0, 32),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 0.04,
                BackgroundColor3 = FromRGB(12, 12, 12)
            })  Items["Watermark"]:AddToTheme({BackgroundColor3 = "Window Background"})
            Skin.Corner(Items["Watermark"].Instance, 6)
            Skin.Stroke(Items["Watermark"].Instance, "Border")

            Items["Watermark"]:MakeDraggable()
            Library:SavePosition(Items["Watermark"], "Watermark")

            -- First TextLabel child on purpose: scripts look it up to update it
            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Watermark"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                Text = Text,
                RichText = true,
                Name = "\0",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 36, 0, 0),
                Size = UDim2New(0, 0, 1, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 13,
            })  Items["Text"]:AddToTheme({TextColor3 = "Text Bright"})
            Skin.Padding(Items["Watermark"].Instance, 0, 14, 0, 0)

            -- Logo mark: accent gradient tile with the A
            local Mark = InstanceNew("Frame")
            Mark.AnchorPoint = Vector2New(0, 0.5)
            Mark.Position = UDim2New(0, 7, 0.5, 0)
            Mark.Size = UDim2New(0, 18, 0, 18)
            Mark.BackgroundColor3 = FromRGB(255, 255, 255)
            Mark.Parent = Items["Watermark"].Instance
            Skin.Corner(Mark, 4)
            Skin.AccentGradient(Mark, 45)
            local Letter = InstanceNew("TextLabel")
            Letter.BackgroundTransparency = 1
            Letter.Size = UDim2New(1, 0, 1, 0)
            Letter.FontFace = Library.FontBold
            Letter.Text = "A"
            Letter.TextSize = 12
            Letter.TextColor3 = FromRGB(255, 255, 255)
            Letter.Parent = Mark

            -- Hairline accent glow along the top edge (inset past the corners)
            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["Watermark"].Instance,
                Name = "\0",
                Position = UDim2New(0, 12, 0, 0),
                Size = UDim2New(1, -10, 0, 1),
                BorderSizePixel = 0,
                BackgroundTransparency = 0.15,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })
            Skin.AccentGradient(Items["Liner"].Instance, 0)
        end

        function Watermark:SetVisibility(Bool)
            Items["Watermark"].Instance.Visible = Bool
        end

        return Watermark
    end

    Library.KeybindList = function(self)
        local KeybindList = { }
        Library.KeyList = KeybindList

        local Items = { } do
            Items["KeybindListOutline"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                AnchorPoint = Vector2New(0, 0.5),
                Name = "\0",
                Position = UDim2New(0, 18, 0.5, 60),
                Size = UDim2New(0, 214, 0, 0),
                BorderSizePixel = 0,
                BackgroundTransparency = 0.04,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = FromRGB(43, 43, 43)
            })  Items["KeybindListOutline"]:AddToTheme({BackgroundColor3 = "Window Background"})
            Skin.Corner(Items["KeybindListOutline"].Instance, 6)
            Skin.Stroke(Items["KeybindListOutline"].Instance, "Border")

            Items["KeybindListOutline"]:MakeDraggable()
            Library:SavePosition(Items["KeybindListOutline"], "Keybinds")

            -- Kept for compatibility with code that pokes at Inline
            Items["Inline"] = Instances:Create("Frame", {
                Parent = Items["KeybindListOutline"].Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BorderSizePixel = 0,
            })
            Skin.Padding(Items["Inline"].Instance, 10, 12, 10, 12)

            Items["Title"] = Instances:Create("TextLabel", {
                Parent = Items["Inline"].Instance,
                FontFace = Library.FontSemi,
                Text = "Keybinds",
                Name = "\0",
                Size = UDim2New(1, -24, 0, 18),
                Position = UDim2New(0, 24, 0, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextSize = 14,
            })  Items["Title"]:AddToTheme({TextColor3 = "Text Bright"})

            local Glyph = Skin.Icon("sliders", Items["Inline"].Instance, Library.Theme["Accent"], 15)
            Glyph.Position = UDim2New(0, 0, 0, 1)

            Items["Count"] = Instances:Create("TextLabel", {
                Parent = Items["Inline"].Instance,
                FontFace = Library.Font,
                Text = "",
                Name = "\0",
                AnchorPoint = Vector2New(1, 0),
                Size = UDim2New(0, 60, 0, 18),
                Position = UDim2New(1, 0, 0, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextSize = 12,
            })  Items["Count"]:AddToTheme({TextColor3 = "Text Muted"})

            Items["Divider"] = Instances:Create("Frame", {
                Parent = Items["Inline"].Instance,
                Name = "\0",
                Position = UDim2New(0, 0, 0, 27),
                Size = UDim2New(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundTransparency = 0.3,
            })  Items["Divider"]:AddToTheme({BackgroundColor3 = "Border"})

            Items["Content"] = Instances:Create("Frame", {
                Parent = Items["Inline"].Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 36),
                Size = UDim2New(1, 0, 0, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.Y,
            })

            Instances:Create("UIListLayout", {
                Parent = Items["Content"].Instance,
                Padding = UDimNew(0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Items["Empty"] = Instances:Create("TextLabel", {
                Parent = Items["Content"].Instance,
                FontFace = Library.Font,
                Text = "No keys bound",
                Name = "\0",
                LayoutOrder = 999,
                Size = UDim2New(1, 0, 0, 18),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 13,
            })  Items["Empty"]:AddToTheme({TextColor3 = "Text Muted"})

            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["KeybindListOutline"].Instance,
                Name = "\0",
                Position = UDim2New(0, 14, 0, 0),
                Size = UDim2New(1, -28, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })
            Skin.AccentGradient(Items["Liner"].Instance, 0)
        end

        -- Every keybind is listed; bound ones sort first, unbound ones are
        -- dimmed (KeybindList:SetShowUnbound(false) hides them instead)
        KeybindList.ShowUnbound = true
        local Entries = { }
        local function Recount()
            local Bound, Active, Shown = 0, 0, 0
            for _, Entry in Entries do
                if Entry.Bound then
                    Bound += 1
                    if Entry.Active then Active += 1 end
                end
                if Entry.Bound or KeybindList.ShowUnbound then Shown += 1 end
            end
            Items["Empty"].Instance.Visible = Shown == 0
            Items["Count"].Instance.Text = Bound > 0 and (Active .. " / " .. Bound .. " on") or "none bound"
        end

        function KeybindList:SetShowUnbound(Bool)
            KeybindList.ShowUnbound = Bool and true or false
            for _, Entry in Entries do
                if Entry.Paint then Entry.Paint() end
            end
            Recount()
        end

        function KeybindList:Add(Mode, Name, Key)
            local Row = Instances:Create("Frame", {
                Parent = Items["Content"].Instance,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 20),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })
            local Dot = InstanceNew("Frame")
            Dot.AnchorPoint = Vector2New(0, 0.5)
            Dot.Position = UDim2New(0, 0, 0.5, 0)
            Dot.Size = UDim2New(0, 6, 0, 6)
            Dot.BackgroundColor3 = FromRGB(255, 255, 255)
            Dot.BackgroundTransparency = 1
            Dot.Parent = Row.Instance
            Skin.Corner(Dot, UDimNew(1, 0))
            Skin.AccentGradient(Dot, 45)

            local Label = Instances:Create("TextLabel", {
                Parent = Row.Instance,
                FontFace = Library.Font,
                Text = Name,
                Name = "\0",
                Position = UDim2New(0, 12, 0, 0),
                Size = UDim2New(1, -100, 1, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 13,
            })  Label:AddToTheme({TextColor3 = "Text Muted"})

            local Chip = Instances:Create("TextLabel", {
                Parent = Row.Instance,
                FontFace = Library.FontSemi,
                Text = Key,
                Name = "\0",
                AnchorPoint = Vector2New(1, 0.5),
                Position = UDim2New(1, 0, 0.5, 0),
                Size = UDim2New(0, 0, 0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 0,
                TextSize = 11,
            })  Chip:AddToTheme({TextColor3 = "Text", BackgroundColor3 = "Element"})
            Skin.Corner(Chip.Instance, 5)
            Skin.Padding(Chip.Instance, 0, 7, 0, 7)

            local ModeLabel = Instances:Create("TextLabel", {
                Parent = Row.Instance,
                FontFace = Library.Font,
                Text = string.lower(Mode),
                Name = "\0",
                AnchorPoint = Vector2New(1, 0.5),
                Position = UDim2New(1, -48, 0.5, 0),
                Size = UDim2New(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                TextSize = 11,
            })  ModeLabel:AddToTheme({TextColor3 = "Text Muted"})

            local Entry = { Bound = false, Active = false }
            Entries[#Entries + 1] = Entry
            local Order = #Entries

            local NewKey = setmetatable({ Instance = Row.Instance }, Instances)

            function Entry.Paint()
                local Bound, Active = Entry.Bound, Entry.Active and Entry.Bound
                Row.Instance.Visible = Bound or KeybindList.ShowUnbound
                Row.Instance.LayoutOrder = Bound and Order or (100 + Order)
                local LabelKey = Active and "Text Bright" or (Bound and "Text" or "Text Muted")
                Label:ChangeItemTheme({TextColor3 = LabelKey})
                Label:Tween(nil, {TextColor3 = Library.Theme[LabelKey]})
                local ChipKey = Bound and "Text" or "Text Muted"
                Chip:ChangeItemTheme({TextColor3 = ChipKey, BackgroundColor3 = "Element"})
                Chip.Instance.TextColor3 = Library.Theme[ChipKey]
                Chip.Instance.BackgroundTransparency = Bound and 0 or 0.65
                ModeLabel.Instance.TextTransparency = Bound and 0 or 0.5
                TweenService:Create(Dot, TweenInfo.new(0.18), {BackgroundTransparency = Active and 0 or 1}):Play()
            end

            function NewKey:Set(Mode, Name, Key)
                Entry.Bound = Key ~= "None" and Key ~= "" and Key ~= nil
                Label.Instance.Text = Name
                Chip.Instance.Text = Entry.Bound and Key or "none"
                ModeLabel.Instance.Text = string.lower(Mode)
                -- Keep the mode label clear of the key chip
                task.defer(function()
                    ModeLabel.Instance.Position = UDim2New(1, -(Chip.Instance.AbsoluteSize.X + 8), 0.5, 0)
                end)
                Entry.Paint()
                Recount()
            end

            function NewKey:SetStatus(Bool)
                Entry.Active = Bool and true or false
                Entry.Paint()
                Recount()
            end

            NewKey:Set(Mode, Name, Key)
            return NewKey
        end

        function KeybindList:SetVisibility(Bool)
            Items["KeybindListOutline"].Instance.Visible = Bool
        end

        return KeybindList
    end

    -- Small draggable info panel in the keybind list's style: a title row
    -- (icon, name, right-hand summary) over label / value rows.
    --   local Panel = Library:InfoPanel({ Name = "Spectators", Icon = "eye", Position = UDim2, Width = 214, Empty = "Nobody" })
    --   Panel:SetRows({ { Left = "name", Right = "watching", LeftColor = Color3?, RightColor = Color3?, Bar = 0..1? }, ... })
    --   Panel:SetCount(Text)  Panel:SetVisibility(Bool)
    Library.InfoPanel = function(self, Data)
        Data = Data or { }
        local Panel = { Visible = false }
        local Items = { }

        Items.Outline = Instances:Create("Frame", {
            Parent = Library.Holder.Instance,
            Name = "\0",
            Position = Data.Position or UDim2New(0, 18, 0.5, 200),
            Size = UDim2New(0, Data.Width or 214, 0, 0),
            BorderSizePixel = 0,
            BackgroundTransparency = 0.04,
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = FromRGB(43, 43, 43),
            Visible = false,
        })  Items.Outline:AddToTheme({BackgroundColor3 = "Window Background"})
        Skin.Corner(Items.Outline.Instance, 6)
        Skin.Stroke(Items.Outline.Instance, "Border")
        Items.Outline:MakeDraggable()
        if Data.SavePosition ~= false then
            Library:SavePosition(Items.Outline, "Panel/" .. tostring(Data.Name or "Panel"))
        end

        Items.Inline = Instances:Create("Frame", {
            Parent = Items.Outline.Instance,
            Name = "\0",
            BackgroundTransparency = 1,
            Size = UDim2New(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0,
        })
        Skin.Padding(Items.Inline.Instance, 10, 12, 10, 12)

        Items.Title = Instances:Create("TextLabel", {
            Parent = Items.Inline.Instance,
            FontFace = Library.FontSemi,
            Text = Data.Name or "Panel",
            Name = "\0",
            Size = UDim2New(1, -24, 0, 18),
            Position = UDim2New(0, 24, 0, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            TextSize = 14,
        })  Items.Title:AddToTheme({TextColor3 = "Text Bright"})

        local Glyph = Skin.Icon(Data.Icon or "dot", Items.Inline.Instance, Library.Theme["Accent"], 15)
        Glyph.Position = UDim2New(0, 0, 0, 1)

        Items.Count = Instances:Create("TextLabel", {
            Parent = Items.Inline.Instance,
            FontFace = Library.Font,
            Text = "",
            Name = "\0",
            AnchorPoint = Vector2New(1, 0),
            Size = UDim2New(0, 110, 0, 18),
            Position = UDim2New(1, 0, 0, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextSize = 12,
        })  Items.Count:AddToTheme({TextColor3 = "Text Muted"})

        Items.Divider = Instances:Create("Frame", {
            Parent = Items.Inline.Instance,
            Name = "\0",
            Position = UDim2New(0, 0, 0, 27),
            Size = UDim2New(1, 0, 0, 1),
            BorderSizePixel = 0,
            BackgroundTransparency = 0.3,
        })  Items.Divider:AddToTheme({BackgroundColor3 = "Border"})

        Items.Content = Instances:Create("Frame", {
            Parent = Items.Inline.Instance,
            Name = "\0",
            BackgroundTransparency = 1,
            Position = UDim2New(0, 0, 0, 36),
            Size = UDim2New(1, 0, 0, 0),
            BorderSizePixel = 0,
            AutomaticSize = Enum.AutomaticSize.Y,
        })

        Instances:Create("UIListLayout", {
            Parent = Items.Content.Instance,
            Padding = UDimNew(0, 4),
            SortOrder = Enum.SortOrder.LayoutOrder
        })

        Items.Empty = Instances:Create("TextLabel", {
            Parent = Items.Content.Instance,
            FontFace = Library.Font,
            Text = Data.Empty or "Nothing to show",
            Name = "\0",
            LayoutOrder = 9999,
            Size = UDim2New(1, 0, 0, 18),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextSize = 13,
        })  Items.Empty:AddToTheme({TextColor3 = "Text Muted"})

        Items.Liner = Instances:Create("Frame", {
            Parent = Items.Outline.Instance,
            Name = "\0",
            Position = UDim2New(0, 14, 0, 0),
            Size = UDim2New(1, -28, 0, 1),
            BorderSizePixel = 0,
            BackgroundColor3 = FromRGB(255, 255, 255)
        })
        Skin.AccentGradient(Items.Liner.Instance, 0)

        local Rows = { }
        local function GetRow(Index)
            if Rows[Index] then return Rows[Index] end
            local Frame = InstanceNew("Frame")
            Frame.Name = "\0"
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            Frame.Size = UDim2New(1, 0, 0, 18)
            Frame.LayoutOrder = Index
            Frame.Parent = Items.Content.Instance

            local Left = InstanceNew("TextLabel")
            Left.Name = "\0"
            Left.BackgroundTransparency = 1
            Left.FontFace = Library.Font
            Left.TextSize = 13
            Left.TextXAlignment = Enum.TextXAlignment.Left
            Left.TextTruncate = Enum.TextTruncate.AtEnd
            Left.Size = UDim2New(1, -80, 0, 18)
            Left.Parent = Frame

            local Right = InstanceNew("TextLabel")
            Right.Name = "\0"
            Right.BackgroundTransparency = 1
            Right.FontFace = Library.FontSemi
            Right.TextSize = 12
            Right.TextXAlignment = Enum.TextXAlignment.Right
            Right.AnchorPoint = Vector2New(1, 0)
            Right.Position = UDim2New(1, 0, 0, 0)
            Right.Size = UDim2New(0, 0, 0, 18)
            Right.AutomaticSize = Enum.AutomaticSize.X
            Right.Parent = Frame

            local Track = InstanceNew("Frame")
            Track.Name = "\0"
            Track.BorderSizePixel = 0
            Track.Position = UDim2New(0, 0, 0, 21)
            Track.Size = UDim2New(1, 0, 0, 3)
            Track.Visible = false
            Track.Parent = Frame
            Skin.Corner(Track, UDimNew(1, 0))

            local Fill = InstanceNew("Frame")
            Fill.Name = "\0"
            Fill.BorderSizePixel = 0
            Fill.BackgroundColor3 = FromRGB(255, 255, 255)
            Fill.Size = UDim2New(0, 0, 1, 0)
            Fill.Parent = Track
            Skin.Corner(Fill, UDimNew(1, 0))
            Skin.AccentGradient(Fill, 0)

            Rows[Index] = { Frame = Frame, Left = Left, Right = Right, Track = Track, Fill = Fill }
            return Rows[Index]
        end

        function Panel:SetRows(List)
            List = List or { }
            local Theme = Library.Theme
            for Index, Entry in List do
                local Row = GetRow(Index)
                Row.Frame.Visible = true
                Row.Left.Text = tostring(Entry.Left or "")
                Row.Right.Text = tostring(Entry.Right or "")
                Row.Left.TextColor3 = Entry.LeftColor or Theme["Text"]
                Row.Right.TextColor3 = Entry.RightColor or Theme["Text Bright"]
                Row.Left.Size = UDim2New(1, -(Row.Right.TextBounds.X + 10), 0, 18)
                if Entry.Bar then
                    Row.Track.Visible = true
                    Row.Track.BackgroundColor3 = Theme["Element"]
                    Row.Fill.Size = UDim2New(math.clamp(Entry.Bar, 0, 1), 0, 1, 0)
                    Row.Frame.Size = UDim2New(1, 0, 0, 25)
                else
                    Row.Track.Visible = false
                    Row.Frame.Size = UDim2New(1, 0, 0, 18)
                end
            end
            for Index = #List + 1, #Rows do
                Rows[Index].Frame.Visible = false
            end
            Items.Empty.Instance.Visible = #List == 0
        end

        function Panel:SetCount(Text)
            Items.Count.Instance.Text = Text or ""
        end

        function Panel:SetVisibility(Bool)
            Panel.Visible = Bool and true or false
            Items.Outline.Instance.Visible = Panel.Visible
        end

        return Panel
    end

    Library.Notification = function(self, Text, Duration, Color, Icon)
        if Library.Unloaded or Library.Unloading then return end
        Duration = tonumber(Duration) or 4
        Color = typeof(Color) == "Color3" and Color or Library.Theme["Accent"]

        -- Toast: slides in from the right, colour bar + countdown line
        local Slot = InstanceNew("Frame")
        Slot.Name = "\0"
        Slot.BackgroundTransparency = 1
        Slot.Size = UDim2New(0, 320, 0, 0)
        Slot.AutomaticSize = Enum.AutomaticSize.Y
        Slot.Parent = Library.NotifHolder.Instance

        local Card = InstanceNew("CanvasGroup")
        Card.Name = "\0"
        Card.GroupTransparency = 1
        Card.Position = UDim2New(0, 60, 0, 0)
        Card.Size = UDim2New(1, 0, 0, 0)
        Card.AutomaticSize = Enum.AutomaticSize.Y
        Card.BackgroundColor3 = Library.Theme["Window Background"]
        Card.Parent = Slot
        Skin.Corner(Card, 6)
        local CardStroke = InstanceNew("UIStroke")
        CardStroke.Color = Library.Theme["Border"]
        CardStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        CardStroke.Parent = Card
        Skin.Padding(Card, 11, 14, 13, 18)

        local Bar = InstanceNew("Frame")
        Bar.BorderSizePixel = 0
        Bar.BackgroundColor3 = Color
        Bar.Position = UDim2New(0, -11, 0, 0)
        Bar.Size = UDim2New(0, 3, 1, 0)
        Bar.Parent = Card
        Skin.Corner(Bar, UDimNew(1, 0))

        local Head = InstanceNew("TextLabel")
        Head.BackgroundTransparency = 1
        Head.FontFace = Library.FontSemi
        Head.Text = "AEGIS"
        Head.TextSize = 11
        Head.TextColor3 = Color
        Head.TextXAlignment = Enum.TextXAlignment.Left
        Head.Size = UDim2New(1, 0, 0, 14)
        Head.Parent = Card

        local Body = InstanceNew("TextLabel")
        Body.BackgroundTransparency = 1
        Body.FontFace = Library.Font
        Body.Text = tostring(Text)
        Body.RichText = true
        Body.TextWrapped = true
        Body.TextSize = 14
        Body.TextColor3 = Library.Theme["Text Bright"]
        Body.TextXAlignment = Enum.TextXAlignment.Left
        Body.TextYAlignment = Enum.TextYAlignment.Top
        Body.Position = UDim2New(0, 0, 0, 17)
        Body.Size = UDim2New(1, 0, 0, 0)
        Body.AutomaticSize = Enum.AutomaticSize.Y
        Body.Parent = Card

        if type(Icon) == "table" and Icon[1] then
            local Image = InstanceNew("ImageLabel")
            Image.BackgroundTransparency = 1
            Image.Image = "rbxassetid://" .. tostring(Icon[1])
            Image.ImageColor3 = Icon[2] or Color
            Image.AnchorPoint = Vector2New(1, 0)
            Image.Position = UDim2New(1, 0, 0, -1)
            Image.Size = UDim2New(0, 14, 0, 14)
            Image.Parent = Card
        end

        -- Countdown line along the bottom edge
        local Track = InstanceNew("Frame")
        Track.BorderSizePixel = 0
        Track.BackgroundTransparency = 1
        Track.AnchorPoint = Vector2New(0, 1)
        Track.Position = UDim2New(0, -18, 1, 13)
        Track.Size = UDim2New(1, 32, 0, 2)
        Track.Parent = Card
        local Progress = InstanceNew("Frame")
        Progress.BorderSizePixel = 0
        Progress.BackgroundColor3 = Color
        Progress.BackgroundTransparency = 0.35
        Progress.Size = UDim2New(1, 0, 1, 0)
        Progress.Parent = Track

        Library:Thread(function()
            TweenService:Create(Card, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {GroupTransparency = 0, Position = UDim2New(0, 0, 0, 0)}):Play()
            TweenService:Create(Progress, TweenInfo.new(Duration, Enum.EasingStyle.Linear), {Size = UDim2New(0, 0, 1, 0)}):Play()
            task.wait(Duration + 0.1)
            TweenService:Create(Card, TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {GroupTransparency = 1, Position = UDim2New(0, 60, 0, 0)}):Play()
            task.wait(0.22)
            -- Collapse the slot so the stack glides down
            local Height = Slot.AbsoluteSize.Y
            Slot.AutomaticSize = Enum.AutomaticSize.None
            Slot.Size = UDim2New(0, 320, 0, Height)
            Slot.ClipsDescendants = true
            TweenService:Create(Slot, TweenInfo.new(0.2, Enum.EasingStyle.Quart), {Size = UDim2New(0, 320, 0, 0)}):Play()
            task.wait(0.22)
            Slot:Destroy()
        end)
    end

    Library.LegacyNotification = function(self, Text, Duration, Color, Icon)
        if Library.Unloaded or Library.Unloading then return end
        local Items = { } do
            Items["Notification"] = Instances:Create("Frame", {
                Parent = Library.NotifHolder.Instance,
                Name = "\0",
                Size = UDim2New(0, 0, 0, 24),
                BorderColor3 = FromRGB(10, 10, 10),
                BorderSizePixel = 2,
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundColor3 = FromRGB(13, 13, 13)
            })  Items["Notification"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Notification"].Instance,
                Color = FromRGB(68, 68, 68),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Instances:Create("UIPadding", {
                Parent = Items["Notification"].Instance,
                PaddingTop = UDimNew(0, 1),
                PaddingRight = UDimNew(0, 6),
                PaddingLeft = UDimNew(0, 5)
            })

            Items["Title"] = Instances:Create("TextLabel", {
                Parent = Items["Notification"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(215, 215, 215),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Text,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 15),
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 4),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Liner"] = Instances:Create("Frame", {
                Parent = Items["Notification"].Instance,
                Name = "\0",
                Position = UDim2New(0, -5, 0, -1),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 11, 0, 2),
                BorderSizePixel = 0,
                BackgroundColor3 = Color
            })

            Instances:Create("UIGradient", {
                Parent = Items["Liner"].Instance,
                Rotation = 90,
                Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(255, 255, 255)), RGBSequenceKeypoint(1, FromRGB(94, 94, 94))}
            })
        end

        if Icon then
            if type(Icon) == "table" then
                Items["Icon"] = Instances:Create("ImageLabel", {
                    Parent = Items["Notification"].Instance,
                    ImageColor3 = Icon[2],
                    ScaleType = Enum.ScaleType.Fit,
                    BorderColor3 = FromRGB(0, 0, 0),
                    Name = "\0",
                    Image = "rbxassetid://"..Icon[1],
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 2, 0, 5),
                    Size = UDim2New(0, 13, 0, 13),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })

                Items["Title"].Instance.Position = UDim2New(0, 13, 0, 4)
                Items["Liner"].Instance.Size = UDim2New(1, 13, 0, 2)
            else

            end
        end

        Items["Notification"].Instance.BackgroundTransparency = 1
        Items["Notification"].Instance.Size = UDim2New(0, 0, 0, 0)
        for Index, Value in Items["Notification"].Instance:GetDescendants() do
            if Value:IsA("UIStroke") then
                Value.Transparency = 1
            elseif Value:IsA("TextLabel") then
                Value.TextTransparency = 1
            elseif Value:IsA("ImageLabel") then
                Value.ImageTransparency = 1
            elseif Value:IsA("Frame") then
                Value.BackgroundTransparency = 1
            end
        end

        Library:Thread(function()
            Items["Notification"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0, Size = UDim2New(0, 0, 0, 24)})

            task.wait(0.06)

            for Index, Value in Items["Notification"].Instance:GetDescendants() do
                if Value:IsA("UIStroke") then
                    Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Transparency = 0}, true)
                elseif Value:IsA("TextLabel") then
                    Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextTransparency = 0}, true)
                elseif Value:IsA("ImageLabel") then
                    Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {ImageTransparency = 0}, true)
                elseif Value:IsA("Frame") then
                    Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 0}, true)
                end
            end

            task.delay(Duration + 0.1, function()
                for Index, Value in Items["Notification"].Instance:GetDescendants() do
                    if Value:IsA("UIStroke") then
                        Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Transparency = 1}, true)
                    elseif Value:IsA("TextLabel") then
                        Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {TextTransparency = 1}, true)
                    elseif Value:IsA("ImageLabel") then
                        Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {ImageTransparency = 1}, true)
                    elseif Value:IsA("Frame") then
                        Tween:Create(Value, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 1}, true)
                    end
                end

                task.wait(0.06)

                Items["Notification"]:Tween(TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {BackgroundTransparency = 1, Size = UDim2New(0, 0, 0, 0)})

                task.wait(0.5)
                Items["Notification"]:Clean()
            end)
        end)
    end

    local Components = { } do
        Components.Window = function(Data)
            local Items = { } do
                if not Data.IsTextButton then
                    Items["Outline"] = Instances:Create("Frame", {
                        Parent = Data.Parent.Instance,
                        AnchorPoint = Vector2New(0.5, 0.5),
                        Name = "\0",
                        Position = Data.Position,
                        BorderColor3 = FromRGB(0, 0, 0),
                        Size = Data.Size,
                        Visible = Data.Visible or true,
                        BorderSizePixel = 2,
                        BackgroundColor3 = FromRGB(43, 43, 43)
                    })  Items["Outline"]:AddToTheme({BackgroundColor3 = "Window Background", BorderColor3 = "Outline"})
                else
                    Items["Outline"] = Instances:Create("TextButton", {
                        Parent = Data.Parent.Instance,
                        Text = "",
                        AutoButtonColor = false,
                        AnchorPoint = Vector2New(0.5, 0.5),
                        Name = "\0",
                        Position = Data.Position,
                        BorderColor3 = FromRGB(0, 0, 0),
                        Size = Data.Size,
                        Visible = Data.Visible or true,
                        BorderSizePixel = 2,
                        BackgroundColor3 = FromRGB(43, 43, 43)
                    })  Items["Outline"]:AddToTheme({BackgroundColor3 = "Window Background", BorderColor3 = "Outline"})
                end

                if Data.Draggable then
                    Items["Outline"]:MakeDraggable()
                end

                if Data.Resizable then
                    Items["Outline"]:MakeResizeable(Vector2New(Data.ResizableX, Data.ResizableY), Vector2New(9999, 9999))
                end

                -- One rounded card: no double frame, soft shadow
                Items["Outline"].Instance.BorderSizePixel = 0
                Skin.Corner(Items["Outline"].Instance, 6)
                Skin.Stroke(Items["Outline"].Instance, "Border")
                if not Data.IsMain then
                    Skin.Shadow(Items["Outline"].Instance, 6, 5, 0.2)
                end

                Items["Inline"] = Instances:Create("Frame", {
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 5, 0, 5),
                    Size = UDim2New(1, -10, 1, -10),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(12, 12, 12)
                })  Items["Inline"]:AddToTheme({BackgroundColor3 = "Inline"})

                Items["Liner"] = Instances:Create("Frame", {
                    Parent = Items["Outline"].Instance,
                    Name = "\0",
                    Position = UDim2New(0, 14, 0, 0),
                    Size = UDim2New(1, -28, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Skin.AccentGradient(Items["Liner"].Instance, 0)
                if Data.IsMain then Items["Liner"].Instance.Visible = false end
            end

            return Items
        end

        local SidebarFit = setmetatable({ }, { __mode = "k" })
        Components.Page = function(Data)
            local Page = {
                Active = false,
                Name = Data.Name
            }

            local Items = { } do
                -- Sidebar tab: icon + label, accent bar and wash when active
                Items["Inactive"] = Instances:Create("TextButton", {
                    Parent = Data.PageHolder.Instance,
                    FontFace = Library.Font,
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Name = "\0",
                    LayoutOrder = #Data.PagesTable + 1,
                    Size = UDim2New(1, 0, 0, 34),
                    BorderSizePixel = 0,
                    TextSize = 14,
                })  Items["Inactive"]:AddToTheme({BackgroundColor3 = "Element"})
                Skin.Corner(Items["Inactive"].Instance, 5)

                do
                    local Holder = Data.PageHolder.Instance
                    local Fit = SidebarFit[Holder]
                    if not Fit then
                        Fit = { Buttons = { } }
                        SidebarFit[Holder] = Fit
                        function Fit.Run()
                            local Space, Count = Holder.AbsoluteSize.Y, #Fit.Buttons
                            if Space <= 0 or Count == 0 then return end
                            local Height = math.clamp(math.floor((Space + 2) / Count) - 2, 28, 34)
                            for _, Button in Fit.Buttons do
                                Button.Size = UDim2New(1, 0, 0, Height)
                            end
                        end
                        Holder:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit.Run)
                    end
                    TableInsert(Fit.Buttons, Items["Inactive"].Instance)
                    Fit.Run()
                end

                -- Active tab: flat raised surface (no accent wash)
                Items["Glow"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0),
                    BorderSizePixel = 0,
                })  Items["Glow"]:AddToTheme({BackgroundColor3 = "Element"})
                Skin.Corner(Items["Glow"].Instance, 5)

                Items["Liner"] = Instances:Create("Frame", {
                    Parent = Items["Inactive"].Instance,
                    AnchorPoint = Vector2New(0, 0.5),
                    Name = "\0",
                    Position = UDim2New(0, 0, 0.5, 0),
                    Size = UDim2New(0, 2, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Skin.Corner(Items["Liner"].Instance, UDimNew(1, 0))
                Skin.AccentGradient(Items["Liner"].Instance, 90)

                Items["Icon"] = Skin.Icon(Skin.PageIcons[Data.Name] or "dot", Items["Inactive"].Instance, Library.Theme["Text Muted"], 15)
                Items["Icon"].AnchorPoint = Vector2New(0, 0.5)
                Items["Icon"].Position = UDim2New(0, 12, 0.5, 0)

                Items["Label"] = Instances:Create("TextLabel", {
                    Parent = Items["Inactive"].Instance,
                    FontFace = Library.Font,
                    Text = Data.Name,
                    Name = "\0",
                    Position = UDim2New(0, 36, 0, 0),
                    Size = UDim2New(1, -54, 1, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 13,
                })  Items["Label"]:AddToTheme({TextColor3 = "Text"})

                Items["Badge"] = InstanceNew("Frame")
                Items["Badge"].AnchorPoint = Vector2New(1, 0.5)
                Items["Badge"].Position = UDim2New(1, -12, 0.5, 0)
                Items["Badge"].Size = UDim2New(0, 6, 0, 6)
                Items["Badge"].BackgroundColor3 = FromRGB(255, 255, 255)
                Items["Badge"].Visible = false
                Items["Badge"].Parent = Items["Inactive"].Instance
                Skin.Corner(Items["Badge"], UDimNew(1, 0))
                Skin.AccentGradient(Items["Badge"], 45)

                Items["Page"] = Instances:Create("Frame", {
                    Parent = Data.ContentHolder.Instance,
                    BackgroundTransparency = 1,
                    Name = "\0",
                    Size = UDim2New(1, 0, 1, 0),
                    Visible = false,
                    BorderSizePixel = 0,
                })
                Page.Frame = Items["Page"].Instance

                if Data.HasColumns then
                    Instances:Create("UIListLayout", {
                        Parent = Items["Page"].Instance,
                        FillDirection = Enum.FillDirection.Horizontal,
                        HorizontalFlex = Enum.UIFlexAlignment.Fill,
                        Padding = UDimNew(0, 2),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        VerticalFlex = Enum.UIFlexAlignment.Fill
                    })
                end
            end

            function Page:SetBadge(Bool)
                Items["Badge"].Visible = Bool
            end

            function Page:Column(ColumnIndex)
                if not Data.HasColumns then
                    return
                end

                local NewColumn = Instances:Create("ScrollingFrame", {
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = FromRGB(0, 0, 0),
                    ScrollBarImageTransparency = 0.7,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 2,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    Name = "\0",
                    MidImage = "rbxassetid://85239668542938",
                    TopImage = "rbxassetid://85239668542938",
                    BottomImage = "rbxassetid://85239668542938",
                    BackgroundTransparency = 1,
                    Size = UDim2New(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2New(0, 0, 0, 0)
                })  NewColumn:AddToTheme({ScrollBarImageColor3 = "Text Muted"})

                Instances:Create("UIPadding", {
                    Parent = NewColumn.Instance,
                    PaddingTop = UDimNew(0, 10),
                    PaddingBottom = UDimNew(0, 14),
                    PaddingRight = UDimNew(0, 10),
                    PaddingLeft = UDimNew(0, 10)
                })

                Instances:Create("UIListLayout", {
                    Parent = NewColumn.Instance,
                    Padding = UDimNew(0, 12),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                return NewColumn
            end

            local function Paint(Active, Hover)
                local LabelKey = Active and "Text Bright" or (Hover and "Text" or "Text Muted")
                Items["Label"]:ChangeItemTheme({TextColor3 = LabelKey})
                Items["Label"]:Tween(nil, {TextColor3 = Library.Theme[LabelKey]})
                Items["Label"].Instance.FontFace = Active and Library.FontSemi or Library.Font
                Skin.TintIcon(Items["Icon"], Active and Library.Theme["Accent"] or Library.Theme[LabelKey], true)
                Items["Glow"]:Tween(nil, {BackgroundTransparency = Active and 0.15 or 1})
                Items["Liner"]:Tween(TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2New(0, 2, 0, Active and 16 or 0), BackgroundTransparency = Active and 0 or 1})
                Items["Inactive"]:Tween(nil, {BackgroundTransparency = (Hover and not Active) and 0.6 or 1})
            end

            function Page:Turn(Bool)
                local Was = Page.Active
                Page.Active = Bool
                Items["Page"].Instance.Visible = Bool
                Paint(Bool, false)

                if Bool then
                    if Data.OnTurn then Data.OnTurn(Page) end
                    if not Was then
                        -- Ease the columns into place
                        Items["Page"].Instance.Position = UDim2New(0, 0, 0, 6)
                        Items["Page"]:Tween(TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2New(0, 0, 0, 0)})
                    end
                end
            end

            Items["Inactive"]:Connect("MouseEnter", function()
                if not Page.Active then Paint(false, true) end
            end)
            Items["Inactive"]:Connect("MouseLeave", function()
                if not Page.Active then Paint(false, false) end
            end)

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Data.PagesTable do
                    Value:Turn(Value == Page)
                end
            end)

            TableInsert(Data.PagesTable, Page)
            if #Data.PagesTable == 1 then
                Page:Turn(true)
            else
                Paint(false, false)
            end

            return Page, Items
        end

        Components.Section = function(Data)
            local Items = { } do
                -- Card: rounded panel, title row with accent tick and divider
                Items["Section"] = Instances:Create("Frame", {
                    Parent = Data.Parent.Instance,
                    Name = "\0",
                    Size = UDim2New(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                })  Items["Section"]:AddToTheme({BackgroundColor3 = "Section Background"})
                Items["Section"].Instance:SetAttribute("AegisSection", true)
                Items["Section"].Instance:SetAttribute("AegisTitle", Data.Name)
                Skin.Corner(Items["Section"].Instance, 6)
                Skin.Stroke(Items["Section"].Instance, "Border", 1, 0.1)

                Instances:Create("UIPadding", {
                    Parent = Items["Section"].Instance,
                    PaddingBottom = UDimNew(0, 12)
                })

                -- Title row: small caps heading over a hairline
                Items["Title"] = Instances:Create("Frame", {
                    Parent = Items["Section"].Instance,
                    Size = UDim2New(1, 0, 0, 34),
                    Name = "\0",
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                })

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Title"].Instance,
                    FontFace = Library.FontSemi,
                    Text = string.upper(Data.Name),
                    Size = UDim2New(1, -28, 1, 0),
                    Name = "\0",
                    Position = UDim2New(0, 14, 0, 0),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextSize = 12,
                })  Items["Text"]:AddToTheme({TextColor3 = "Text Muted"})

                Instances:Create("Frame", {
                    Parent = Items["Title"].Instance,
                    Name = "\0",
                    AnchorPoint = Vector2New(0, 1),
                    Position = UDim2New(0, 0, 1, 0),
                    Size = UDim2New(1, 0, 0, 1),
                    BackgroundTransparency = 0.2,
                    BorderSizePixel = 0,
                }):AddToTheme({BackgroundColor3 = "Border"})

                Items["Content"] = Instances:Create("Frame", {
                    Parent = Items["Section"].Instance,
                    Name = "AegisContent",
                    BackgroundTransparency = 1,
                    Position = UDim2New(0, 14, 0, 46),
                    Size = UDim2New(1, -28, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                })

                Instances:Create("UIListLayout", {
                    Parent = Items["Content"].Instance,
                    Padding = UDimNew(0, 9),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            return Items
        end

        Components.Toggle = function(Data)
            local Toggle = {
                Value = false,

                Flag = Data.Flag
            }

            local Items = { } do
                Items["Toggle"] = Instances:Create("TextButton", {
                    Parent = Data.Parent.Instance,
                    FontFace = Library.Font,
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Name = "\0",
                    Size = UDim2New(1, 0, 0, 22),
                    BorderSizePixel = 0,
                    TextSize = 14,
                })

                if Data.Tooltip then
                    Items["Toggle"]:Tooltip(Data.Tooltip)
                end

                -- Switch: track, accent fill and a sliding knob
                Items["Indicator"] = Instances:Create("Frame", {
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2New(0, 0.5),
                    Name = "\0",
                    Position = UDim2New(0, 0, 0.5, 0),
                    Size = UDim2New(0, 28, 0, 16),
                    BorderSizePixel = 0,
                })  Items["Indicator"]:AddToTheme({BackgroundColor3 = "Element"})
                Skin.Corner(Items["Indicator"].Instance, UDimNew(1, 0))
                Items["TrackStroke"] = Skin.Stroke(Items["Indicator"].Instance, "Border", 1, 0.1)

                Items["Fill"] = Instances:Create("Frame", {
                    Parent = Items["Indicator"].Instance,
                    Name = "\0",
                    Size = UDim2New(1, 0, 1, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })
                Skin.Corner(Items["Fill"].Instance, UDimNew(1, 0))
                Skin.AccentGradient(Items["Fill"].Instance, 0)

                Items["Knob"] = Instances:Create("Frame", {
                    Parent = Items["Indicator"].Instance,
                    AnchorPoint = Vector2New(0, 0.5),
                    Name = "\0",
                    Position = UDim2New(0, 3, 0.5, 0),
                    Size = UDim2New(0, 10, 0, 10),
                    BorderSizePixel = 0,
                })  Items["Knob"]:AddToTheme({BackgroundColor3 = "Text Muted"})
                Skin.Corner(Items["Knob"].Instance, UDimNew(1, 0))

                Items["Text"] = Instances:Create("TextLabel", {
                    Parent = Items["Toggle"].Instance,
                    FontFace = Library.Font,
                    Text = Data.Name,
                    Name = "\0",
                    Size = UDim2New(1, -40, 1, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2New(0, 40, 0, 0),
                    BorderSizePixel = 0,
                    TextSize = 13,
                })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

                if Data.Risky then
                    Items["Text"]:ChangeItemTheme({TextColor3 = "Risky"})
                    Items["Text"].Instance.TextColor3 = Library.Theme["Risky"]
                end
            end

            local Hovering = false
            local function Paint()
                local On = Toggle.Value
                Items["Fill"]:Tween(nil, {BackgroundTransparency = On and 0 or 1})
                Items["Knob"]:ChangeItemTheme({BackgroundColor3 = On and "Text Bright" or "Text Muted"})
                Items["Knob"]:Tween(TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2New(0, On and 15 or 3, 0.5, 0),
                    BackgroundColor3 = On and FromRGB(255, 255, 255) or Library.Theme["Text Muted"]
                })
                Items["TrackStroke"]:Tween(nil, {Transparency = On and 1 or (Hovering and 0 or 0.1)})
                Items["TrackStroke"]:ChangeItemTheme({Color = Hovering and "Accent" or "Border"})
                Items["TrackStroke"]:Tween(nil, {Color = Hovering and Library.Theme["Accent"] or Library.Theme["Border"]})
                if not Data.Risky then
                    local Key = (On or Hovering) and "Text Bright" or "Text"
                    Items["Text"]:ChangeItemTheme({TextColor3 = Key})
                    Items["Text"]:Tween(nil, {TextColor3 = Library.Theme[Key]})
                end
            end

            function Toggle:Set(Bool)
                Toggle.Value = Bool

                Library.Flags[Toggle.Flag] = Toggle.Value
                Paint()

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Toggle.Value)
                end
            end

            function Toggle:Get()
                return Toggle.Value
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool
            end

            if Data.Default then
                Toggle:Set(Data.Default)
            end

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Toggle:Set(not Toggle.Value)
            end)
            Items["Toggle"]:Connect("MouseEnter", function()
                Hovering = true
                Paint()
            end)
            Items["Toggle"]:Connect("MouseLeave", function()
                Hovering = false
                Paint()
            end)

            -- Off toggles hold a real false (not nil) so configs save them and
            -- loading a config can switch them off again
            if Library.Flags[Toggle.Flag] == nil then
                Library.Flags[Toggle.Flag] = Toggle.Value == true
            end

            Library.SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            -- Unload switches it off so its callback undoes the feature
            TableInsert(Library.Toggles, Toggle)

            return Toggle, Items
        end
    end

    Components.Button = function(Data)
        local Button = { }

        local Items = { } do
            Items["Button"] = Instances:Create("TextButton", {
                Parent = Data.Parent.Instance,
                FontFace = Library.Font,
                Text = "",
                AutoButtonColor = false,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 30),
                BorderSizePixel = 0,
                TextSize = 14,
            })  Items["Button"]:AddToTheme({BackgroundColor3 = "Element"})
            Skin.Corner(Items["Button"].Instance, 5)
            local ButtonStroke = Skin.Stroke(Items["Button"].Instance, "Border")
            Items["Button"]:Connect("MouseEnter", function()
                ButtonStroke:ChangeItemTheme({Color = "Accent"})
                ButtonStroke:Tween(nil, {Color = Library.Theme["Accent"]})
            end)
            Items["Button"]:Connect("MouseLeave", function()
                ButtonStroke:ChangeItemTheme({Color = "Border"})
                ButtonStroke:Tween(nil, {Color = Library.Theme["Border"]})
            end)

            if Data.Tooltip then
                Items["Button"]:Tooltip(Data.Tooltip)
            end

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Button"].Instance,
                FontFace = Library.FontSemi,
                Text = Data.Name,
                Name = "\0",
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                TextWrapped = true,
                TextSize = 13,
            })  Items["Text"]:AddToTheme({TextColor3 = "Text Bright"})

            if Data.Risky then
                Items["Text"]:ChangeItemTheme({TextColor3 = "Risky"})
            else
                Items["Text"]:ChangeItemTheme({TextColor3 = "Text"})
            end
        end

        function Button:Press()
            Library:SafeCall(Data.Callback)
            if Library.Unloaded then return end

            -- Pressed: a brief lift to the border shade (no full accent flash)
            Items["Text"]:ChangeItemTheme({TextColor3 = "Text Bright"})
            Items["Button"]:ChangeItemTheme({BackgroundColor3 = "Border"})

            Items["Text"]:Tween(TweenInfo.new(0.08), {TextColor3 = Library.Theme["Text Bright"]})
            Items["Button"]:Tween(TweenInfo.new(0.08), {BackgroundColor3 = Library.Theme["Border"]})

            task.wait(0.12)

            if not Data.Risky then
                Items["Text"]:ChangeItemTheme({TextColor3 = "Text Bright"})
                Items["Button"]:ChangeItemTheme({BackgroundColor3 = "Element"})

                Items["Text"]:Tween(nil, {TextColor3 = Library.Theme["Text Bright"]})
                Items["Button"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
            else
                Items["Text"]:ChangeItemTheme({TextColor3 = "Risky"})
                Items["Button"]:ChangeItemTheme({BackgroundColor3 = "Element"})

                Items["Text"]:Tween(nil, {TextColor3 = Library.Theme.Risky})
                Items["Button"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
            end
        end

        function Button:SetVisibility(Bool)
            Items["Button"].Instance.Visible = Bool
        end

        function Button:SubButton(Data)
            local SubButton = { }

            Items["ButtonHolder"] = Instances:Create("Frame", {
                Parent = Data.Parent.Instance,
                BackgroundTransparency = 1,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 32),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Button"].Instance.Parent = Items["ButtonHolder"].Instance
            Items["Button"].Instance.Size =  UDim2New(0.5, -4, 0, 30)
            Items["ButtonHolder"].Instance.Size = UDim2New(1, 0, 0, 30)

            local SubItems = { } do
                SubItems["Button"] = Instances:Create("TextButton", {
                    Parent = Items["ButtonHolder"].Instance,
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(0, 0, 0),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2New(1, 0),
                    Name = "\0",
                    Position = UDim2New(1, 0, 0, 0),
                    Size = UDim2New(0.5, -4, 0, 30),
                    BorderSizePixel = 0,
                    TextSize = 14,
                    BackgroundColor3 = FromRGB(63, 63, 63)
                })  SubItems["Button"]:AddToTheme({BackgroundColor3 = "Element"})

                if Data.Tooltip then
                    SubItems["Button"]:Tooltip(Data.Tooltip)
                end
                Skin.Corner(SubItems["Button"].Instance, 5)
                local SubStroke = Skin.Stroke(SubItems["Button"].Instance, "Border")
                SubItems["Button"]:Connect("MouseEnter", function()
                    SubStroke:ChangeItemTheme({Color = "Accent"})
                    SubStroke:Tween(nil, {Color = Library.Theme["Accent"]})
                end)
                SubItems["Button"]:Connect("MouseLeave", function()
                    SubStroke:ChangeItemTheme({Color = "Border"})
                    SubStroke:Tween(nil, {Color = Library.Theme["Border"]})
                end)

                SubItems["Text"] = Instances:Create("TextLabel", {
                    Parent = SubItems["Button"].Instance,
                    FontFace = Library.Font,
                    TextColor3 = FromRGB(180, 180, 180),
                    BorderColor3 = FromRGB(0, 0, 0),
                    Text = Data.Name,
                    Name = "\0",
                    BackgroundTransparency = 1,
                    Size = UDim2New(1, 0, 1, 0),
                    Position = UDim2New(0, 0, 0, -1),
                    BorderSizePixel = 0,
                    TextWrapped = true,
                    TextSize = 13,
                    BackgroundColor3 = FromRGB(255, 255, 255)
                })  SubItems["Text"]:AddToTheme({TextColor3 = "Text Bright"})
                SubItems["Text"].Instance.FontFace = Library.FontSemi
                SubItems["Text"].Instance.Position = UDim2New(0, 0, 0, 0)

                if Data.Risky then
                    SubItems["Text"]:ChangeItemTheme({TextColor3 = "Risky"})
                else
                    SubItems["Text"]:ChangeItemTheme({TextColor3 = "Text"})
                end
            end

            function SubButton:Press()
                Library:SafeCall(Data.Callback)
                if Library.Unloaded then return end

                SubItems["Text"]:ChangeItemTheme({TextColor3 = "Text Bright"})
                SubItems["Button"]:ChangeItemTheme({BackgroundColor3 = "Border"})

                SubItems["Text"]:Tween(TweenInfo.new(0.08), {TextColor3 = Library.Theme["Text Bright"]})
                SubItems["Button"]:Tween(TweenInfo.new(0.08), {BackgroundColor3 = Library.Theme["Border"]})

                task.wait(0.12)

                if not Data.Risky then
                    SubItems["Text"]:ChangeItemTheme({TextColor3 = "Text"})
                    SubItems["Button"]:ChangeItemTheme({BackgroundColor3 = "Element"})

                    SubItems["Text"]:Tween(nil, {TextColor3 = Library.Theme.Text})
                    SubItems["Button"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
                else
                    SubItems["Text"]:ChangeItemTheme({TextColor3 = "Risky"})
                    SubItems["Button"]:ChangeItemTheme({BackgroundColor3 = "Element"})

                    SubItems["Text"]:Tween(nil, {TextColor3 = Library.Theme.Risky})
                    SubItems["Button"]:Tween(nil, {BackgroundColor3 = Library.Theme.Element})
                end
            end

            function SubButton:SetVisibility(Bool)
                SubItems["Button"].Instance.Visible = Bool
            end

            SubItems["Button"]:Connect("MouseButton1Down", function()
                SubButton:Press()
            end)

            return SubButton, SubItems
        end

        Items["Button"]:Connect("MouseButton1Down", function()
            Button:Press()
        end)

        return Button, Items
    end

    Components.Slider = function(Data)
        local Slider = {
            Sliding = false,
            Value = 0,

            Flag = Data.Flag
        }

        local Items = { } do
            Items["Slider"] = Instances:Create("Frame", {
                Parent = Data.Parent.Instance,
                BackgroundTransparency = 1,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 40),
                BorderSizePixel = 0,
            })

            if Data.Tooltip then
                Items["Slider"]:Tooltip(Data.Tooltip)
            end

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Slider"].Instance,
                FontFace = Library.Font,
                Text = Data.Name,
                Name = "\0",
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Size = UDim2New(1, -90, 0, 17),
                BorderSizePixel = 0,
                TextSize = 13,
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

            -- Hit area: a tall strip around the thin track, so the slider is
            -- easy to grab without pixel-hunting for the line
            Items["RealSlider"] = Instances:Create("TextButton", {
                Parent = Items["Slider"].Instance,
                AutoButtonColor = false,
                Text = "",
                AnchorPoint = Vector2New(0, 1),
                Name = "\0",
                Position = UDim2New(0, 0, 1, 0),
                Size = UDim2New(1, 0, 0, 22),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })

            Items["Track"] = Instances:Create("Frame", {
                Parent = Items["RealSlider"].Instance,
                AnchorPoint = Vector2New(0, 0.5),
                Position = UDim2New(0, 0, 0.5, 0),
                Size = UDim2New(1, 0, 0, 4),
                Name = "\0",
                BorderSizePixel = 0,
            })  Items["Track"]:AddToTheme({BackgroundColor3 = "Element"})
            Skin.Corner(Items["Track"].Instance, UDimNew(1, 0))

            Items["Indicator"] = Instances:Create("Frame", {
                Parent = Items["Track"].Instance,
                Name = "\0",
                Size = UDim2New(0, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })
            Skin.Corner(Items["Indicator"].Instance, UDimNew(1, 0))
            Skin.AccentGradient(Items["Indicator"].Instance, 0)

            Items["Knob"] = Instances:Create("Frame", {
                Parent = Items["Indicator"].Instance,
                AnchorPoint = Vector2New(0.5, 0.5),
                Position = UDim2New(1, 0, 0.5, 0),
                Size = UDim2New(0, 12, 0, 12),
                Name = "\0",
                BorderSizePixel = 0,
            })  Items["Knob"]:AddToTheme({BackgroundColor3 = "Text Bright"})
            Skin.Corner(Items["Knob"].Instance, UDimNew(1, 0))
            local KnobRing = Skin.Stroke(Items["Knob"].Instance, "Section Background", 2)
            Items["KnobRing"] = KnobRing

            Items["Value"] = Instances:Create("TextLabel", {
                Parent = Items["Slider"].Instance,
                FontFace = Library.FontMono,
                Text = "",
                Name = "\0",
                AnchorPoint = Vector2New(1, 0),
                Position = UDim2New(1, 0, 0, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Right,
                Size = UDim2New(0, 90, 0, 17),
                BorderSizePixel = 0,
                TextSize = 12,
            })  Items["Value"]:AddToTheme({TextColor3 = "Text"})

            -- Hover / drag feedback: the knob gets an accent ring
            local function Highlight(On)
                KnobRing:ChangeItemTheme({Color = On and "Accent" or "Section Background"})
                KnobRing:Tween(TweenInfo.new(0.12), {Color = On and Library.Theme["Accent"] or Library.Theme["Section Background"]})
                Items["Value"]:ChangeItemTheme({TextColor3 = On and "Text Bright" or "Text"})
                Items["Value"]:Tween(TweenInfo.new(0.12), {TextColor3 = On and Library.Theme["Text Bright"] or Library.Theme["Text"]})
            end
            Slider.Highlight = Highlight
            Items["RealSlider"]:Connect("MouseEnter", function() Highlight(true) end)
            Items["RealSlider"]:Connect("MouseLeave", function() if not Slider.Sliding then Highlight(false) end end)
        end

        local function Fraction(Value)
            if Data.Max == Data.Min then return 0 end
            return MathClamp((Value - Data.Min) / (Data.Max - Data.Min), 0, 1)
        end

        -- Instant: drawn straight away (while dragging) instead of tweened
        function Slider:Set(Value, Instant)
            Value = tonumber(Value) or Data.Min
            Slider.Value = MathClamp(Library:Round(Value, Data.Decimals), Data.Min, Data.Max)

            Library.Flags[Slider.Flag] = Slider.Value

            local Size = UDim2New(Fraction(Slider.Value), 0, 1, 0)
            if Instant then
                Items["Indicator"].Instance.Size = Size
            else
                Items["Indicator"]:Tween(TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = Size})
            end
            Items["Value"].Instance.Text = StringFormat("%s%s", tostring(Slider.Value), Data.Suffix)

            if Data.Callback then
                Library:SafeCall(Data.Callback, Slider.Value)
            end
        end

        function Slider:SetVisibility(Bool)
            Items["Slider"].Instance.Visible = Bool
        end

        function Slider:Get()
            return Slider.Value
        end

        local function ValueAt(X)
            local Bar = Items["RealSlider"].Instance
            local Fraction = MathClamp((X - Bar.AbsolutePosition.X) / math.max(Bar.AbsoluteSize.X, 1), 0, 1)
            return ((Data.Max - Data.Min) * Fraction) + Data.Min
        end

        local function SlideTo(X)
            local Value = MathClamp(Library:Round(ValueAt(X), Data.Decimals), Data.Min, Data.Max)
            -- Skip repeats so callbacks only run when the value really changes
            if Value ~= Slider.Value then
                Slider:Set(Value, true)
            end
        end

        Items["RealSlider"]:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Library.ActiveDrag then return end
                Slider.Sliding = true
                Library.ActiveDrag = Items["RealSlider"].Instance
                Slider.Highlight(true)
                SlideTo(Input.Position.X)
            end
        end)

        -- Released anywhere (even off the slider) ends the drag
        Library:Connect(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Slider.Sliding then
                    Slider.Sliding = false
                    if Library.ActiveDrag == Items["RealSlider"].Instance then
                        Library.ActiveDrag = nil
                    end
                    if not Library:IsMouseOverFrame(Items["RealSlider"].Instance) then
                        Slider.Highlight(false)
                    end
                end
            end
        end)

        Library:Connect(UserInputService.InputChanged, function(Input)
            if Slider.Sliding and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                -- The release was missed (alt-tab): stop instead of following the cursor
                if Input.UserInputType == Enum.UserInputType.MouseMovement and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    Slider.Sliding = false
                    if Library.ActiveDrag == Items["RealSlider"].Instance then Library.ActiveDrag = nil end
                    Slider.Highlight(false)
                    return
                end
                SlideTo(Input.Position.X)
            end
        end)

        if Data.Default then
            Slider:Set(Data.Default)
        end

        Library.SetFlags[Slider.Flag] = function(Value)
            Slider:Set(Value)
        end

        return Slider, Items
    end

    Components.Dropdown = function(Data)
        local Dropdown = {
            Value = { },
            IsOpen = false,
            Options = { },

            Flag = Data.Flag,

            Name = "Dropdown"
        }

        local Items = { } do
            Items["Dropdown"] = Instances:Create("Frame", {
                Parent = Data.Parent.Instance,
                BackgroundTransparency = 1,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 50),
                BorderSizePixel = 0,
            })

            if Data.Tooltip then
                Items["Dropdown"]:Tooltip(Data.Tooltip)
            end

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Dropdown"].Instance,
                FontFace = Library.Font,
                Text = Data.Name,
                Name = "\0",
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2New(1, 0, 0, 17),
                BorderSizePixel = 0,
                TextSize = 13,
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

            Items["RealDropdown"] = Instances:Create("TextButton", {
                Parent = Items["Dropdown"].Instance,
                AutoButtonColor = false,
                Text = "",
                AnchorPoint = Vector2New(0, 1),
                Name = "\0",
                Position = UDim2New(0, 0, 1, 0),
                Size = UDim2New(1, 0, 0, 29),
                BorderSizePixel = 0,
            })  Items["RealDropdown"]:AddToTheme({BackgroundColor3 = "Element"})
            Skin.Corner(Items["RealDropdown"].Instance, 5)
            Items["FieldStroke"] = Skin.Stroke(Items["RealDropdown"].Instance, "Border")

            Items["Value"] = Instances:Create("TextLabel", {
                Parent = Items["RealDropdown"].Instance,
                FontFace = Library.Font,
                Text = "--",
                Name = "\0",
                Size = UDim2New(1, -40, 1, 0),
                Position = UDim2New(0, 11, 0, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 13,
            })  Items["Value"]:AddToTheme({TextColor3 = "Text Bright"})

            Items["OpenIcon"] = Instances:Create("ImageLabel", {
                Parent = Items["RealDropdown"].Instance,
                Name = "\0",
                AnchorPoint = Vector2New(1, 0.5),
                Image = "rbxassetid://97269400371594",
                BackgroundTransparency = 1,
                Position = UDim2New(1, -9, 0.5, 0),
                Size = UDim2New(0, 14, 0, 14),
                BorderSizePixel = 0,
            })  Items["OpenIcon"]:AddToTheme({ImageColor3 = "Text Muted"})

            -- The option list is a popup on the top layer (not inside the
            -- page), so the window edge can never cut it off. It is placed
            -- next to the field each frame while open: see Dropdown:SetOpen.
            Items["OptionHolder"] = Instances:Create("ScrollingFrame", {
                Parent = Library.Holder.Instance,
                Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 3,
                ScrollBarImageTransparency = 0.3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                Size = UDim2New(0, 200, 0, Data.MaxSize or 190),
                MidImage = "rbxassetid://85239668542938",
                TopImage = "rbxassetid://85239668542938",
                BottomImage = "rbxassetid://85239668542938",
                Visible = false,
                Name = "AegisDropdownList",
                BorderSizePixel = 0,
                ZIndex = 1500,
                CanvasSize = UDim2New(0, 0, 0, 0)
            })  Items["OptionHolder"]:AddToTheme({BackgroundColor3 = "Section Background", ScrollBarImageColor3 = "Text Muted"})
            Skin.Corner(Items["OptionHolder"].Instance, 6)
            Skin.Stroke(Items["OptionHolder"].Instance, "Border")

            Items["Holder"] = Instances:Create("Frame", {
                Parent = Items["OptionHolder"].Instance,
                Name = "\0",
                Position = UDim2New(0, 0, 0, 0),
                Size = UDim2New(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 1500,
            })

            Instances:Create("UIListLayout", {
                Parent = Items["Holder"].Instance,
                Padding = UDimNew(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Instances:Create("UIPadding", {
                Parent = Items["Holder"].Instance,
                PaddingTop = UDimNew(0, 4),
                PaddingBottom = UDimNew(0, 4),
                PaddingLeft = UDimNew(0, 4),
                PaddingRight = UDimNew(0, 4)
            })
        end

        local ROW, GAP, PAD = 26, 2, 4
        local Follow
        local Close

        -- Search finds a dropdown by its options too
        local function UpdateSearchText()
            local Names = { }
            for Name in Dropdown.Options do Names[#Names + 1] = tostring(Name) end
            Items["Dropdown"].Instance:SetAttribute("AegisSearch", TableConcat(Names, " "))
        end

        local function Place()
            local Field = Items["RealDropdown"].Instance
            local Rows = 0
            for _, Child in Items["Holder"].Instance:GetChildren() do
                if Child:IsA("GuiButton") and Child.Visible then Rows += 1 end
            end
            local Wanted = math.min(Data.MaxSize or 190, math.max(Rows, 1) * (ROW + GAP) - GAP + PAD * 2)
            local Width = Field.AbsoluteSize.X
            local X, Y, Height = Library:PlacePopup(Field, Width, Wanted, 5)
            local List = Items["OptionHolder"].Instance
            List.AnchorPoint = Vector2New(0, 0)
            List.Position = UDim2New(0, X, 0, Y)
            List.Size = UDim2New(0, Width, 0, Height)
        end

        function Dropdown:Set(Option)
            if Data.Multi then
                if type(Option) ~= "table" then
                    return
                end

                Dropdown.Value = Option
                Library.Flags[Dropdown.Flag] = Dropdown.Value

                for Index, Value in Option do
                    local OptionData = Dropdown.Options[Value]

                    if not OptionData then
                        return
                    end

                    OptionData.Selected = true
                    OptionData:Toggle("Active")
                end

                Items["Value"].Instance.Text = TableConcat(Option, ", ")
            else
                local OptionData = Dropdown.Options[Option]

                if not OptionData then
                    return
                end

                OptionData.Selected = true
                OptionData:Toggle("Active")

                Dropdown.Value = OptionData.Name
                Library.Flags[Dropdown.Flag] = Dropdown.Value

                for Index, Value in Dropdown.Options do
                    if Value ~= OptionData then
                        Value.Selected = false
                        Value:Toggle("Inactive")
                    end
                end

                Items["Value"].Instance.Text = Dropdown.Value
            end

            if Data.Callback then
                Library:SafeCall(Data.Callback, Dropdown.Value)
            end
        end

        function Dropdown:SetVisibility(Bool)
            Items["Dropdown"].Instance.Visible = Bool
        end

        function Dropdown:SetOpen(Bool)
            Bool = Bool and not Library.Unloaded
            if Bool == Dropdown.IsOpen then return end
            Dropdown.IsOpen = Bool

            if Follow then
                Library:Untrack(Follow)
                Follow:Disconnect()
                Follow = nil
            end

            if Bool then
                Library:SetOpenPopup(Close)
                Place()
                -- Show the chosen option without scrolling
                Items["OptionHolder"].Instance.CanvasPosition = Vector2New(0, 0)
                Items["OptionHolder"].Instance.Visible = true
                Items["OpenIcon"]:Tween(nil, {Rotation = 180})
                Items["FieldStroke"]:ChangeItemTheme({Color = "Accent"})
                Items["FieldStroke"]:Tween(nil, {Color = Library.Theme["Accent"]})

                -- Stay next to the field while the window moves or scrolls;
                -- close if the field goes away (page change, scrolled out)
                Follow = Library:Track(RunService.RenderStepped:Connect(function()
                    if not Library:IsOnScreen(Items["RealDropdown"].Instance) then
                        Dropdown:SetOpen(false)
                        return
                    end
                    Place()
                end))
            else
                Library:ClosePopup(Close)
                Items["OptionHolder"].Instance.Visible = false
                Items["OpenIcon"]:Tween(nil, {Rotation = 0})
                Items["FieldStroke"]:ChangeItemTheme({Color = "Border"})
                Items["FieldStroke"]:Tween(nil, {Color = Library.Theme["Border"]})
            end
        end

        Close = function()
            Dropdown:SetOpen(false)
        end

        function Dropdown:Remove(Option)
            local OptionData = Dropdown.Options[Option]
            if OptionData then
                OptionData.OptionButton:Clean()
                Dropdown.Options[Option] = nil
                UpdateSearchText()
            end
        end

        function Dropdown:Refresh(List)
            for Name in table.clone(Dropdown.Options) do
                Dropdown:Remove(Name)
            end

            for Index, Value in List do
                Dropdown:Add(Value)
            end
        end

        function Dropdown:Add(Option)
            local OptionButton = Instances:Create("TextButton", {
                Parent = Items["Holder"].Instance,
                FontFace = Library.Font,
                Text = Option,
                AutoButtonColor = false,
                Name = "\0",
                Size = UDim2New(1, 0, 0, ROW),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 13,
                ZIndex = 1501,
            })  OptionButton:AddToTheme({TextColor3 = "Text", BackgroundColor3 = "Element"})
            Skin.Corner(OptionButton.Instance, 4)
            OptionButton:Connect("MouseEnter", function() OptionButton:Tween(TweenInfo.new(0.1), {BackgroundTransparency = 0.2}) end)
            OptionButton:Connect("MouseLeave", function() OptionButton:Tween(TweenInfo.new(0.1), {BackgroundTransparency = 1}) end)

            local UIPadding = Instances:Create("UIPadding", {
                Parent = OptionButton.Instance,
                PaddingLeft = UDimNew(0, 9),
                PaddingRight = UDimNew(0, 22)
            })

            -- Selected mark: a short accent bar on the right
            local Check = InstanceNew("Frame")
            Check.AnchorPoint = Vector2New(1, 0.5)
            Check.Position = UDim2New(1, 14, 0.5, 0)
            Check.Size = UDim2New(0, 6, 0, 6)
            Check.BackgroundColor3 = FromRGB(255, 255, 255)
            Check.Visible = false
            Check.ZIndex = 1502
            Check.Parent = OptionButton.Instance
            Skin.Corner(Check, UDimNew(1, 0))
            Skin.AccentGradient(Check, 45)

            local OptionData = {
                Name = Option,
                OptionButton = OptionButton,
                Padding = UIPadding,
                Selected = false
            }

            function OptionData:Toggle(Status)
                Check.Visible = Status == "Active"
                if Status == "Active" then
                    OptionData.OptionButton:ChangeItemTheme({TextColor3 = "Accent", BackgroundColor3 = "Element"})
                    OptionData.OptionButton:Tween(nil, {TextColor3 = Library.Theme.Accent})
                    OptionData.OptionButton.Instance.FontFace = Library.FontSemi
                else
                    OptionData.OptionButton:ChangeItemTheme({TextColor3 = "Text", BackgroundColor3 = "Element"})
                    OptionData.OptionButton:Tween(nil, {TextColor3 = Library.Theme.Text})
                    OptionData.OptionButton.Instance.FontFace = Library.Font
                end
            end

            function OptionData:Set()
                OptionData.Selected = not OptionData.Selected

                if Data.Multi then
                    local Index = TableFind(Dropdown.Value, OptionData.Name)

                    if Index then
                        TableRemove(Dropdown.Value, Index)
                    else
                        TableInsert(Dropdown.Value, OptionData.Name)
                    end

                    Library.Flags[Dropdown.Flag] = Dropdown.Value

                    OptionData:Toggle(Index and "Inactive" or "Active")

                    local TextFormat = #Dropdown.Value > 0 and TableConcat(Dropdown.Value, ", ") or "--"

                    Items["Value"].Instance.Text = TextFormat
                else
                    if OptionData.Selected then
                        Dropdown.Value = OptionData.Name

                        OptionData:Toggle("Active")
                        Items["Value"].Instance.Text = OptionData.Name

                        Library.Flags[Dropdown.Flag] = Dropdown.Value

                        for Index, Value in Dropdown.Options do
                            if Value ~= OptionData then
                                Value.Selected = false
                                Value:Toggle("Inactive")
                            end
                        end
                    else
                        Dropdown.Value = nil

                        OptionData:Toggle("Inactive")
                        Items["Value"].Instance.Text = "--"

                        Library.Flags[Dropdown.Flag] = Dropdown.Value
                    end
                end

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Dropdown.Value)
                end
            end

            OptionData.OptionButton:Connect("MouseButton1Down", function()
                OptionData:Set()
                -- A single choice closes the list; multi stays open
                if not Data.Multi and Dropdown.IsOpen then
                    Dropdown:SetOpen(false)
                end
            end)

            Dropdown.Options[Option] = OptionData
            UpdateSearchText()
            return OptionData
        end

        function Dropdown:Get()
            return Dropdown.Value
        end

        -- A click anywhere but the list or the field closes it (the field
        -- toggles it itself)
        Library:Connect(UserInputService.InputBegan, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if not Dropdown.IsOpen then
                    return
                end

                if Library:IsMouseOverFrame(Items["OptionHolder"].Instance)
                    or Library:IsMouseOverFrame(Items["RealDropdown"].Instance) then
                    return
                end

                Dropdown:SetOpen(false)
            end
        end)

        Items["RealDropdown"]:Connect("MouseButton1Down", function()
            Dropdown:SetOpen(not Dropdown.IsOpen)
        end)

        -- The list lives on the top layer, so it goes when the dropdown does
        Items["Dropdown"]:Connect("Destroying", function()
            if Dropdown.IsOpen then Dropdown:SetOpen(false) end
            Items["OptionHolder"].Instance:Destroy()
        end)

        for Index, Value in Data.Items do
            Dropdown:Add(Value)
        end

        if Data.Default then
            Dropdown:Set(Data.Default)
        end

        Library.SetFlags[Dropdown.Flag] = function(Value)
            Dropdown:Set(Value)
        end

        return Dropdown, Items
    end

    Components.Colorpicker = function(Data)
        local Colorpicker = {
            Hue = 0,
            Saturation = 0,
            Value = 0,

            Alpha = 0,

            Color = nil,
            HexValue = "",

            IsOpen = false,

            Pages = { },

            Flag = Data.Flag,

            OnAnimationChanged = nil,

            CurrentAnimation = "",
            AnimationIntensity = 0,
            AnimationSpeed = 0
        }

        Library.Flags[Colorpicker.Flag] = { }

        local Items = { } do
            Items["ColorpickerButton"] = Instances:Create("TextButton", {
                Parent = Data.Parent.Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(0, 0, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2New(1, 0.5),
                Name = "\0",
                Position = UDim2New(1, 0, 0.5, 0),
                Size = UDim2New(0, 25, 0, 15),
                BorderSizePixel = 0,
                TextSize = 14,
                BackgroundColor3 = FromRGB(31, 226, 130)
            })

            if Data.Tooltip then
                Items["ColorpickerButton"]:Tooltip(Data.Tooltip)
            end

            -- Rounded swatch with a hairline ring
            Skin.Corner(Items["ColorpickerButton"].Instance, 3)
            Instances:Create("UIStroke", {
                Parent = Items["ColorpickerButton"].Instance,
                Transparency = 0.2,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Round
            }):AddToTheme({Color = "Border"})

            local CalculateCount = function(Index)
                local MaxButtonsAdded = 5

                local Column = Index % MaxButtonsAdded

                local ButtonSize = Items["ColorpickerButton"].Instance.AbsoluteSize
                local Spacing = 4

                local XPosition = (ButtonSize.X + Spacing) * Column - Spacing - 25

                Items["ColorpickerButton"].Instance.Position = UDim2New(1, -XPosition, 0.5, 0)
            end

            CalculateCount(Data.Count)

            Items["ColorpickerWindow"] = Components.Window({
                Position = UDim2New(0, Camera.ViewportSize.X / 3, 0, Camera.ViewportSize.Y / 3),
                Size = UDim2New(0, 263, 0, 243),
                Parent = Library.Holder,
                Visible = false,
                IsTextButton = true,
                Draggable = true
            })

            Items["ColorpickerWindow"]["Outline"].Instance.Visible = false

            Items["Pages"] = Instances:Create("Frame", {
                Parent = Items["ColorpickerWindow"]["Inline"].Instance,
                Name = "\0",
                Position = UDim2New(0.12, -12, 0, 12),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0.875, -2, 0, 37),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(13, 13, 13)
            })  Items["Pages"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Pages"].Instance,
                Color = FromRGB(68, 68, 68),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["RealHolder"] = Instances:Create("Frame", {
                Parent = Items["Pages"].Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 7, 0, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, -14, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIListLayout", {
                Parent = Items["RealHolder"].Instance,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = UDimNew(0, 15),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Items["Content"] = Instances:Create("Frame", {
                Parent = Items["ColorpickerWindow"]["Inline"].Instance,
                Name = "\0",
                Position = UDim2New(0.12, -12, 0, 60),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0.875, -2, 1, -69),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(13, 13, 13)
            })  Items["Content"]:AddToTheme({BackgroundColor3 = "Inline", BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Content"].Instance,
                Color = FromRGB(68, 68, 68),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            local PickingPage, PickingPageItems = Components.Page({
                HasColumns = false,
                PageHolder = Items["RealHolder"],
                Name = "Picking",
                PagesTable = Colorpicker.Pages,
                ContentHolder =  Items["Content"],
            })

            local LerpingPage, LerpingPageItems = Components.Page({
                HasColumns = false,
                PageHolder = Items["RealHolder"],
                Name = "Lerping",
                PagesTable = Colorpicker.Pages,
                ContentHolder =  Items["Content"],
            })

            LerpingPageItems["Page"].Instance.Visible = false

            local ColorsPage, ColorsPageItems = Components.Page({
                HasColumns = false,
                PageHolder = Items["RealHolder"],
                Name = "Colors",
                PagesTable = Colorpicker.Pages,
                ContentHolder =  Items["Content"],
            })

            ColorsPageItems["Page"].Instance.Visible = false

            Items["Palette"] = Instances:Create("TextButton", {
                Parent = PickingPageItems["Page"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(0, 0, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                AutoButtonColor = false,
                Name = "\0",
                Position = UDim2New(0.05, 2, 0.07, -2),
                Size = UDim2New(0.9, -4, 0.67, 0),
                BorderSizePixel = 0,
                TextSize = 14,
                BackgroundColor3 = FromRGB(31, 226, 130)
            })

            Instances:Create("UIStroke", {
                Parent = Items["Palette"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Items["PaletteDragger"] = Instances:Create("Frame", {
                Parent = Items["Palette"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 2, 0, 2),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["PaletteDragger"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Items["Saturation"] = Instances:Create("ImageLabel", {
                Parent = Items["Palette"].Instance,
                BorderColor3 = FromRGB(0, 0, 0),
                Image = Library:GetImage("Saturation"),
                BackgroundTransparency = 1,
                Name = "\0",
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Value"] = Instances:Create("ImageLabel", {
                Parent = Items["Palette"].Instance,
                BorderColor3 = FromRGB(0, 0, 0),
                Image = Library:GetImage("Value"),
                BackgroundTransparency = 1,
                Name = "\0",
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Items["Alpha"] = Instances:Create("TextButton", {
                Parent = PickingPageItems["Page"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(0, 0, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                AutoButtonColor = false,
                Name = "\0",
                Position = UDim2New(0.05, 2, 1, -22),
                Size = UDim2New(0.9, -4, 0.1, -3),
                BorderSizePixel = 0,
                TextSize = 14,
                BackgroundColor3 = FromRGB(31, 226, 130)
            })

            Items["Checkers"] = Instances:Create("ImageLabel", {
                Parent = Items["Alpha"].Instance,
                ScaleType = Enum.ScaleType.Tile,
                BorderColor3 = FromRGB(0, 0, 0),
                Name = "\0",
                Image = Library:GetImage("Checkers"),
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                TileSize = UDim2New(0, 6, 0, 6),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIGradient", {
                Parent = Items["Checkers"].Instance,
                Transparency = NumSequence{NumSequenceKeypoint(0, 1), NumSequenceKeypoint(1, 0)}
            })

            Instances:Create("UIStroke", {
                Parent = Items["Alpha"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Items["AlphaDragger"] = Instances:Create("Frame", {
                Parent = Items["Alpha"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 1, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["AlphaDragger"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Items["Hue"] = Instances:Create("ImageButton", {
                Parent = PickingPageItems["Page"].Instance,
                BorderColor3 = FromRGB(0, 0, 0),
                AutoButtonColor = false,
                Image = Library:GetImage("Hue"),
                Name = "\0",
                Position = UDim2New(0.05, 2, 1, -40),
                Size = UDim2New(0.9, -4, 0.1, -3),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["Hue"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Items["HueDragger"] = Instances:Create("Frame", {
                Parent = Items["Hue"].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 1, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["HueDragger"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            local AnimationIntensitySlider
            local AnimationIntensitySliderItems

            local AnimationSpeedSlider
            local AnimationSpeedSliderItems

            local AnimationModeDropdown, AnimationModeDropdownItems = Components.Dropdown({
                Parent = LerpingPageItems["Page"],
                Name = "Animation",
                Flag = Colorpicker.Flag .. "AnimationModeDropdown",
                Items = { "Rainbow", "Fade Alpha" },
                MaxSize = 50,
                Default = nil,
                Callback = function(Value)
                    Colorpicker.CurrentAnimation = Value

                    if Colorpicker.OnAnimationChanged then
                        Colorpicker.OnAnimationChanged(Value)
                    end

                    if Value == "Fade Alpha" and AnimationIntensitySlider and AnimationSpeedSlider then
                        AnimationIntensitySlider:SetVisibility(true)
                        AnimationSpeedSlider:SetVisibility(true)
                        AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 55)
                    elseif Value == "Rainbow" and AnimationIntensitySlider and  AnimationSpeedSlider then
                        AnimationIntensitySlider:SetVisibility(false)
                        AnimationSpeedSlider:SetVisibility(true)
                        AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 25)
                    else
                        AnimationIntensitySlider:SetVisibility(false)
                        AnimationSpeedSlider:SetVisibility(false)
                        AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 55)
                    end
                end,
                Multi = false
            })

            AnimationModeDropdownItems["Dropdown"].Instance.Size = UDim2New(1, -16, 0, 17)
            AnimationModeDropdownItems["Dropdown"].Instance.Position = UDim2New(0, 8, 0, 8)

            AnimationIntensitySlider, AnimationIntensitySliderItems = Components.Slider({
                Parent = LerpingPageItems["Page"],
                Name = "Intensity",
                Flag = Colorpicker.Flag .. "AnimationIntensitySlider",
                Min = 0,
                Max = 100,
                Default = 50,
                Suffix = "%",
                Callback = function(Value)
                    Colorpicker.CurrentAnimationIntensity = Value
                end
            })

            AnimationIntensitySlider:SetVisibility(false)
            AnimationIntensitySliderItems["Slider"].Instance.Size = UDim2New(1, -16, 0, 26)
            AnimationIntensitySliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 25)

            AnimationSpeedSlider, AnimationSpeedSliderItems = Components.Slider({
                Parent = LerpingPageItems["Page"],
                Name = "Speed",
                Flag = Colorpicker.Flag .. "AnimationSpeedSlider",
                Min = 0,
                Max = 5,
                Decimals = 0.01,
                Default = 0.2,
                Suffix = "s",
                Callback = function(Value)
                    Colorpicker.CurrentAnimationSpeed = Value
                end
            })

            AnimationSpeedSlider:SetVisibility(false)
            AnimationSpeedSliderItems["Slider"].Instance.Position = UDim2New(0, 8, 0, 55)
            AnimationSpeedSliderItems["Slider"].Instance.Size = UDim2New(1, -16, 0, 26)

            Items["CurrentColor"] = Instances:Create("Frame", {
                Parent = ColorsPageItems["Page"].Instance,
                Name = "\0",
                Position = UDim2New(0, 8, 0, 8),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 55, 1, -16),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(31, 226, 130)
            })

            Instances:Create("UIStroke", {
                Parent = Items["CurrentColor"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Instances:Create("UIGradient", {
                Parent = Items["CurrentColor"].Instance,
                Rotation = 123,
                Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(125, 125, 125)), RGBSequenceKeypoint(1, FromRGB(255, 255, 255))}
            })

            Items["RGB"] = Instances:Create("TextLabel", {
                Parent = ColorsPageItems["Page"].Instance,
                TextWrapped = true,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "R,G,B:",
                Name = "\0",
                Size = UDim2New(1, -75, 0, 15),
                Position = UDim2New(0, 70, 0, 4),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                RichText = true,
                FontFace = Library.Font,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["RGB"]:AddToTheme({TextColor3 = "Text"})

            Items["HSV"] = Instances:Create("TextLabel", {
                Parent = ColorsPageItems["Page"].Instance,
                TextWrapped = true,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "H,S,V: ",
                Name = "\0",
                Size = UDim2New(1, -75, 0, 15),
                Position = UDim2New(0, 70, 0, 21),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                RichText = true,
                FontFace = Library.Font,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["HSV"]:AddToTheme({TextColor3 = "Text"})

            Items["Hex"] = Instances:Create("TextLabel", {
                Parent = ColorsPageItems["Page"].Instance,
                TextWrapped = true,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "HEX:",
                Name = "\0",
                Size = UDim2New(1, -75, 0, 15),
                Position = UDim2New(0, 70, 0, 38),
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                RichText = true,
                FontFace = Library.Font,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Hex"]:AddToTheme({TextColor3 = "Text"})

            local CopyButton, CopyButtonItems = Components.Button({
                Name = "Copy",
                Parent = ColorsPageItems["Page"],
                Callback = function()
                    Library.CopiedColor = Colorpicker.Color
                    setclipboard(tostring(Colorpicker.Color))
                end
            })

            CopyButtonItems["Button"].Instance.Position = UDim2New(0, 70, 0, 57)
            CopyButtonItems["Button"].Instance.Size = UDim2New(1, -75, 0, 17)

            local PasteButton, PasteButtonItems = Components.Button({
                Name = "Paste",
                Parent = ColorsPageItems["Page"],
                Callback = function()
                    if Library.CopiedColor then
                        Colorpicker:Set(Library.CopiedColor, Colorpicker.Alpha)
                    end
                end
            })

            PasteButtonItems["Button"].Instance.Position = UDim2New(0, 70, 0, 77)
            PasteButtonItems["Button"].Instance.Size = UDim2New(1, -75, 0, 17)
        end

        local SlidingPalette = false
        local SlidingHue = false
        local SlidingAlpha = false

        local Debounce = false

        function Colorpicker:Set(Color, Alpha)
            if type(Color) == "table" then
                Color = FromRGB(Color[1], Color[2], Color[3])
                Alpha = Color[4]
            elseif type(Color) == "string" then
                Color = FromHex(Color)
            end

            Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
            Colorpicker.Alpha = Alpha or 0

            Colorpicker.Color = Color
            Colorpicker.HexValue = "#" .. Color:ToHex()

            local ColorPositionX = MathClamp(1 - Colorpicker.Saturation, 0, 0.989)
            local ColorPositionY = MathClamp(1 - Colorpicker.Value, 0, 0.989)

            Items["PaletteDragger"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(ColorPositionX, 0, ColorPositionY, 0)})

            local HuePositionX = MathClamp(Colorpicker.Hue, 0, 0.994)

            Items["HueDragger"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(HuePositionX, 0, 0, 0)})

            local AlphaPositionX = MathClamp(Colorpicker.Alpha, 0, 0.994)

            Items["AlphaDragger"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(AlphaPositionX, 0, 0, 0)})

            Colorpicker:Update(true)
        end

        function Colorpicker:Update(IsFromAlpha)
            Colorpicker.Color = FromHSV(Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value)
            Colorpicker.HexValue = Colorpicker.Color:ToHex()

            Items["Palette"]:Tween(nil, {BackgroundColor3 = FromHSV(Colorpicker.Hue, 1, 1)})
            Items["ColorpickerButton"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})

            Items["CurrentColor"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})

            local Red = MathFloor(Library:Round(Colorpicker.Color.R, 0.01) * 255)
            local Green = MathFloor(Library:Round(Colorpicker.Color.G, 0.01) * 255)
            local Blue = MathFloor(Library:Round(Colorpicker.Color.B, 0.01) * 255)

            local Hue = Library:Round(Colorpicker.Hue, 0.01)
            local Saturation = Library:Round(Colorpicker.Saturation, 0.01)
            local Value = Library:Round(Colorpicker.Value, 0.01)

            Items["RGB"].Instance.Text = "RGB: ".. Library:ToRich("".. Red .. ", ".. Green .. ", ".. Blue, Colorpicker.Color)
            Items["Hex"].Instance.Text = "HEX: ".. Library:ToRich(Colorpicker.HexValue, Colorpicker.Color)
            Items["HSV"].Instance.Text = "HSV: ".. Library:ToRich("" .. Hue .. ", ".. Saturation .. ", ".. Value, Colorpicker.Color)

            Library.Flags[Colorpicker.Flag] = {
                HexValue = Colorpicker.HexValue,
                Color = Colorpicker.Color,
                Alpha = Colorpicker.Alpha,
                Flag = Colorpicker.Flag
            }

            if not IsFromAlpha then
                Items["Alpha"]:Tween(nil, {BackgroundColor3 = Colorpicker.Color})
            end

            if Data.Callback then
                Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
            end
        end

        function Colorpicker:SetOpen(Bool)
            Colorpicker.IsOpen = Bool

            if Colorpicker.IsOpen then
                Debounce = true
                -- Next to the swatch, flipped / clamped so it stays on screen
                local Picker = Items["ColorpickerWindow"]["Outline"].Instance
                Picker.AnchorPoint = Vector2New(0, 0)
                local X, Y = Library:PlacePopup(Items["ColorpickerButton"].Instance, Picker.AbsoluteSize.X, Picker.AbsoluteSize.Y, 6, true)
                local Screen = Library.Holder.Instance.AbsoluteSize
                Y = MathClamp(Y, 8, math.max(8, Screen.Y - Picker.AbsoluteSize.Y - 8))
                Picker.Position = UDim2New(0, X, 0, Y)

                Items["ColorpickerWindow"]["Outline"].Instance.Visible = true
                Items["ColorpickerWindow"]["Outline"].Instance.ZIndex = 25

                for Index, Value in Items["ColorpickerWindow"]["Outline"].Instance:GetDescendants() do
                    if StringFind(Value.ClassName, "UI") or StringFind(Value.Name, "AegisShadow") then
                        continue
                    end

                    Value.ZIndex = 25
                end

                Items["PaletteDragger"].Instance.ZIndex = 26

                task.wait(0.1)
                Debounce = false
            else
                Items["ColorpickerWindow"]["Outline"].Instance.Visible = false
                Items["ColorpickerWindow"]["Outline"].Instance.ZIndex = 1

                for Index, Value in Items["ColorpickerWindow"]["Outline"].Instance:GetDescendants() do
                    if StringFind(Value.ClassName, "UI") or StringFind(Value.Name, "AegisShadow") then
                        continue
                    end

                    Value.ZIndex = 1000
                end

                Debounce = false
            end
        end

        function Colorpicker:Get()
            return Colorpicker.Color, Colorpicker.Alpha
        end

        function Colorpicker:SetVisibility(Bool)
            Items["ColorpickerButton"].Instance.Visible = Bool
        end

        local OldColor = Colorpicker.Color

        function Colorpicker:SlidePalette(Input)
            if not SlidingPalette or not Input then
                return
            end

            local ValueX = MathClamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
            local ValueY = MathClamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)

            Colorpicker.Saturation = ValueX
            Colorpicker.Value = ValueY

            local SlideX = MathClamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 0.989)
            local SlideY = MathClamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 0.989)

            Items["PaletteDragger"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(SlideX, 0, SlideY, 0)})
            Colorpicker:Update()

            OldColor = Colorpicker.Color
        end

        function Colorpicker:SlideHue(Input)
            if not Input or not SlidingHue then
                return
            end

            local ValueX = MathClamp((Input.Position.X - Items["Hue"].Instance.AbsolutePosition.X) / Items["Hue"].Instance.AbsoluteSize.X, 0, 1)

            Colorpicker.Hue = ValueX

            local PositionX = MathClamp((Input.Position.X - Items["Hue"].Instance.AbsolutePosition.X) / Items["Hue"].Instance.AbsoluteSize.X, 0, 0.994)

            Items["HueDragger"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(PositionX, 0, 0, 0)})
            Colorpicker:Update()
        end

        local OldAlpha = Colorpicker.Alpha

        function Colorpicker:SlideAlpha(Input)
            if not Input or not SlidingAlpha then
                return
            end

            local ValueX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 1)

            Colorpicker.Alpha = ValueX

            OldAlpha = Colorpicker.Alpha

            local PositionX = MathClamp((Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) / Items["Alpha"].Instance.AbsoluteSize.X, 0, 0.994)

            Items["AlphaDragger"]:Tween(TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2New(PositionX, 0, 0, 0)})
            Colorpicker:Update(true)
        end

        Colorpicker.OnAnimationChanged = function(Value)
            if Value == "Rainbow" then
                OldColor = Colorpicker.Color
                Library:Thread(function()
                    while task.wait() do
                        local RainbowHue = MathAbs(MathSin(tick() * Colorpicker.CurrentAnimationSpeed))
                        local Color = FromHSV(RainbowHue, 1, 1)

                        Colorpicker:Set(Color, Colorpicker.Alpha)

                        if Colorpicker.CurrentAnimation ~= "Rainbow" then
                            Colorpicker:Set(OldColor, Colorpicker.Alpha)
                            break
                        end
                    end
                end)
            end

            if Value == "Fade Alpha" then
                Library:Thread(function()
                    while task.wait() do
                        local AlphaIntensity = Colorpicker.CurrentAnimationIntensity
                        local Alpha = MathAbs(MathSin(tick() % AlphaIntensity) * Colorpicker.CurrentAnimationSpeed)

                        Colorpicker:Set(Colorpicker.Color, Alpha)

                        if Colorpicker.CurrentAnimation ~= "Fade Alpha" then
                            Colorpicker:Set(Colorpicker.Color, OldAlpha)
                            break
                        end
                    end
                end)
            end
        end

        Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
            Colorpicker:SetOpen(not Colorpicker.IsOpen)
        end)

        Library:Connect(UserInputService.InputBegan, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                if Debounce then
                    return
                end

                if not Colorpicker.IsOpen then
                    return
                end

                if Library:IsMouseOverFrame(Items["ColorpickerWindow"]["Outline"].Instance)
                    or Library:IsMouseOverFrame(Items["ColorpickerButton"].Instance)
                    or Library:IsOverPopup() then
                    return
                end

                Colorpicker:SetOpen(false)
            end
        end)

        Items["Palette"]:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingPalette = true
                Colorpicker:SlidePalette(Input)
            end
        end)

        Items["Palette"]:Connect("InputEnded", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingPalette = false
            end
        end)

        Items["Hue"]:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingHue = true
                Colorpicker:SlideHue(Input)
            end
        end)

        Items["Hue"]:Connect("InputEnded", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingHue = false
            end
        end)

        Items["Alpha"]:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingAlpha = true
                Colorpicker:SlideAlpha(Input)
            end
        end)

        Items["Alpha"]:Connect("InputEnded", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingAlpha = false
            end
        end)

        -- Let go anywhere (not just over the bar) to stop picking
        Library:Connect(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                SlidingPalette, SlidingHue, SlidingAlpha = false, false, false
            end
        end)

        Library:Connect(UserInputService.InputChanged, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseMovement then
                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    SlidingPalette, SlidingHue, SlidingAlpha = false, false, false
                    return
                end

                if SlidingPalette then
                    Colorpicker:SlidePalette(Input)
                end

                if SlidingHue then
                    Colorpicker:SlideHue(Input)
                end

                if SlidingAlpha then
                    Colorpicker:SlideAlpha(Input)
                end
            end
        end)

        if Data.Default then
            Colorpicker:Set(Data.Default, Data.Alpha)
        end

        Library.SetFlags[Colorpicker.Flag] = function(Value)
            Colorpicker:Set(Value, Colorpicker.Alpha)
        end

        return Colorpicker, Items
    end

    Components.Label = function(Data)
        local Items = { } do
            Items["Label"] = Instances:Create("Frame", {
                Parent = Data.Parent.Instance,
                BackgroundTransparency = 1,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 22),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            if Data.Tooltip then
                Items["Label"]:Tooltip(Data.Tooltip)
            end

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Label"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Data.Text,
                Name = "\0",
                Size = UDim2New(1, 0, 1, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment[Data.Alignment],
                TextTruncate = Enum.TextTruncate.AtEnd,
                BorderSizePixel = 0,
                RichText = true,
                TextSize = 13,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})
        end

        return Items
    end

    Components.Keybind = function(Data)
        local Keybind = {
            Toggled = false,
            Key = nil,
            Value = "",
            Mode = "",

            Flag = Data.Flag,

            IsOpen = false,
        }

        local KeybindListItem

        if Library.KeyList then
            KeybindListItem = Library.KeyList:Add("None", "None", "None")
        end

        local Items = { } do
            -- Key chip
            Items["KeyButton"] = Instances:Create("TextButton", {
                Parent = Data.Parent.Instance,
                FontFace = Library.FontSemi,
                TextColor3 = FromRGB(180, 180, 180),
                Text = "None",
                AutomaticSize = Enum.AutomaticSize.X,
                Name = "\0",
                AutoButtonColor = false,
                AnchorPoint = Vector2New(1, 0.5),
                Size = UDim2New(0, 0, 0, 18),
                BackgroundTransparency = 0,
                Position = UDim2New(1, 0, 0.5, 0),
                BorderSizePixel = 0,
                TextSize = 11,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["KeyButton"]:AddToTheme({TextColor3 = "Text Muted", BackgroundColor3 = "Element"})
            Skin.Corner(Items["KeyButton"].Instance, 4)
            Skin.Padding(Items["KeyButton"].Instance, 0, 8, 0, 8)
            local KeyStroke = Skin.Stroke(Items["KeyButton"].Instance, "Border", 1, 0.2)
            Items["KeyButton"]:Connect("MouseEnter", function()
                KeyStroke:ChangeItemTheme({Color = "Accent"})
                KeyStroke:Tween(nil, {Color = Library.Theme["Accent"]})
            end)
            Items["KeyButton"]:Connect("MouseLeave", function()
                KeyStroke:ChangeItemTheme({Color = "Border"})
                KeyStroke:Tween(nil, {Color = Library.Theme["Border"]})
            end)

            if Data.Tooltip then
                Items["KeyButton"]:Tooltip(Data.Tooltip)
            end

            -- Right-click menu for the mode. A popup on the top layer, placed
            -- next to the key chip when opened (never cut off by the window).
            Items["KeybindWindow"] = { }
            Items["KeybindWindow"]["Outline"] = Instances:Create("Frame", {
                Parent = Library.Holder.Instance,
                Name = "AegisKeyMenu",
                Size = UDim2New(0, 96, 0, 3 * 24 + 8),
                BorderSizePixel = 0,
                Active = true,
                Visible = false,
                ZIndex = 1500,
            })  Items["KeybindWindow"]["Outline"]:AddToTheme({BackgroundColor3 = "Section Background"})
            Skin.Corner(Items["KeybindWindow"]["Outline"].Instance, 6)
            Skin.Stroke(Items["KeybindWindow"]["Outline"].Instance, "Border")
            Skin.Padding(Items["KeybindWindow"]["Outline"].Instance, 4, 4, 4, 4)
            Instances:Create("UIListLayout", {
                Parent = Items["KeybindWindow"]["Outline"].Instance,
                Padding = UDimNew(0, 0),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            local function ModeRow(Text, Order)
                local Row = Instances:Create("TextButton", {
                    Parent = Items["KeybindWindow"]["Outline"].Instance,
                    Text = Text,
                    AutoButtonColor = false,
                    Name = "\0",
                    LayoutOrder = Order,
                    Size = UDim2New(1, 0, 0, 24),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    FontFace = Library.Font,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextSize = 13,
                    ZIndex = 1501,
                })  Row:AddToTheme({TextColor3 = "Text", BackgroundColor3 = "Element"})
                Skin.Corner(Row.Instance, 4)
                Skin.Padding(Row.Instance, 0, 8, 0, 8)
                Row:Connect("MouseEnter", function() Row:Tween(TweenInfo.new(0.1), {BackgroundTransparency = 0.2}) end)
                Row:Connect("MouseLeave", function() Row:Tween(TweenInfo.new(0.1), {BackgroundTransparency = 1}) end)
                return Row
            end

            Items["Toggle"] = ModeRow("Toggle", 1)
            Items["Hold"] = ModeRow("Hold", 2)
            Items["Always"] = ModeRow("Always", 3)
        end

        local Modes = {
            ["Toggle"] = Items["Toggle"],
            ["Hold"] = Items["Hold"],
            ["Always"] = Items["Always"]
        }

        local Debounce = false

        local Update = function()
            if KeybindListItem then
                KeybindListItem:Set(Keybind.Mode, Data.Name, Keybind.Value)
                KeybindListItem:SetStatus(Keybind.Toggled)
            end
        end

        function Keybind:Get()
           return Keybind.Toggled, Keybind.Key, Keybind.Mode
        end

        function Keybind:SetVisibility(Bool)
            Items["KeyButton"].Instance.Visible = Bool
        end

        local Follow
        local CloseMenu = function() Keybind:SetOpen(false) end

        local function PlaceMenu()
            local Menu = Items["KeybindWindow"]["Outline"].Instance
            local X, Y, Height = Library:PlacePopup(Items["KeyButton"].Instance, Menu.AbsoluteSize.X, 3 * 24 + 8, 5, true)
            Menu.AnchorPoint = Vector2New(0, 0)
            Menu.Position = UDim2New(0, X, 0, Y)
        end

        function Keybind:SetOpen(Bool)
            Bool = Bool and not Library.Unloaded
            if Bool == Keybind.IsOpen then return end
            Keybind.IsOpen = Bool

            if Follow then
                Library:Untrack(Follow)
                Follow:Disconnect()
                Follow = nil
            end

            local Menu = Items["KeybindWindow"]["Outline"].Instance
            if Bool then
                Library:SetOpenPopup(CloseMenu)
                PlaceMenu()
                Menu.Visible = true
                Follow = Library:Track(RunService.RenderStepped:Connect(function()
                    if not Library:IsOnScreen(Items["KeyButton"].Instance) then
                        Keybind:SetOpen(false)
                        return
                    end
                    PlaceMenu()
                end))
            else
                Library:ClosePopup(CloseMenu)
                Menu.Visible = false
            end
        end

        Items["KeyButton"]:Connect("Destroying", function()
            if Keybind.IsOpen then Keybind:SetOpen(false) end
            Items["KeybindWindow"]["Outline"].Instance:Destroy()
        end)

        function Keybind:Set(Key)
            if StringFind(tostring(Key), "Enum") then
                Keybind.Key = tostring(Key)

                Key = Key.Name == "Backspace" and "None" or Key.Name

                local KeyString = Keys[Keybind.Key] or StringGSub(Key, "Enum.", "") or "None"
                local TextToDisplay = StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"

                Keybind.Value = TextToDisplay
                Items["KeyButton"].Instance.Text = TextToDisplay

                Library.Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
           elseif TableFind({"Toggle", "Hold", "Always"}, Key) then
                Keybind.Mode = Key

                Keybind:SetMode(Key)

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end
            elseif type(Key) == "table" then
                local RealKey = Key.Key == "Backspace" and "None" or Key.Key
                Keybind.Key = tostring(Key.Key)

                if Key.Mode then
                    Keybind.Mode = Key.Mode
                    Keybind:SetMode(Key.Mode)
                else
                    Keybind.Mode = "Toggle"
                    Keybind:SetMode("Toggle")
                end

                local KeyString = Keys[Keybind.Key] or StringGSub(tostring(RealKey), "Enum.", "") or RealKey
                local TextToDisplay = KeyString and StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "None"

                TextToDisplay = StringGSub(StringGSub(KeyString, "KeyCode.", ""), "UserInputType.", "")

                Keybind.Value = TextToDisplay
                Items["KeyButton"].Instance.Text = TextToDisplay

                if Keybind.Callback then
                    Library:SafeCall(Keybind.Callback, Keybind.Toggled)
                end

                Update()
            end

            Keybind.Picking = false
            Items["KeyButton"]:ChangeItemTheme({TextColor3 = "Text Muted", BackgroundColor3 = "Element"})
            Items["KeyButton"]:Tween(nil, {TextColor3 = Library.Theme["Text Muted"]})
        end

        function Keybind:SetMode(Mode)
            for Index, Value in Modes do
                if Index == Mode then
                    Value:ChangeItemTheme({TextColor3 = "Accent"})
                    Value:Tween(nil, {TextColor3 = Library.Theme.Accent})
                else
                    Value:ChangeItemTheme({TextColor3 = "Text"})
                    Value:Tween(nil, {TextColor3 = Library.Theme.Text})
                end
            end

            if Keybind.Mode == "Always" then
                Keybind.Toggled = true
            else
                Keybind.Toggled = false
            end

            Library.Flags[Keybind.Flag] = {
                Mode = Keybind.Mode,
                Key = Keybind.Key,
                Toggled = Keybind.Toggled
            }

            if Data.Callback then
                Library:SafeCall(Data.Callback, Keybind.Toggled)
            end

            Update()
        end

        function Keybind:Press(Bool)
            if Keybind.Mode == "Toggle" then
                Keybind.Toggled = not Keybind.Toggled
            elseif Keybind.Mode == "Hold" then
                Keybind.Toggled = Bool
            elseif Keybind.Mode == "Always" then
                Keybind.Toggled = true
            end

            Library.Flags[Keybind.Flag] = {
                Mode = Keybind.Mode,
                Key = Keybind.Key,
                Toggled = Keybind.Toggled
            }

            if Data.Callback then
                Library:SafeCall(Data.Callback, Keybind.Toggled)
            end

            Update()
        end

        Items["KeyButton"]:Connect("MouseButton1Click", function()
            if Keybind.Picking then
                return
            end

            Keybind.Picking = true

            Items["KeyButton"]:ChangeItemTheme({TextColor3 = "Accent", BackgroundColor3 = "Element"})
            Items["KeyButton"]:Tween(nil, {TextColor3 = Library.Theme.Accent})

            local InputBegan
            InputBegan = Library:Track(UserInputService.InputBegan:Connect(function(Input)
                if Input.UserInputType == Enum.UserInputType.Keyboard then
                    Keybind:Set(Input.KeyCode)
                else
                    Keybind:Set(Input.UserInputType)
                end

                Library:Untrack(InputBegan)
                InputBegan:Disconnect()
                InputBegan = nil
            end))
        end)

        -- Unload lets go of the key so its callback sees it switch off
        TableInsert(Library.Keybinds, {
            Release = function()
                Keybind.Picking = false
                if Keybind.Toggled then
                    Keybind.Toggled = false
                    if type(Library.Flags[Keybind.Flag]) == "table" then
                        Library.Flags[Keybind.Flag].Toggled = false
                    end
                    if Data.Callback then
                        pcall(Data.Callback, false)
                    end
                end
            end
        })

        Items["KeyButton"]:Connect("MouseButton2Down", function()
            Keybind:SetOpen(not Keybind.IsOpen)
        end)

        Library:Connect(UserInputService.InputBegan, function(Input)
            if tostring(Input.KeyCode) == Keybind.Key or tostring(Input.UserInputType) == Keybind.Key then
                if Keybind.Mode == "Toggle" then
                    Keybind:Press()
                elseif Keybind.Mode == "Hold" then
                    Keybind:Press(true)
                end
            end

            if not Keybind.IsOpen then
                return
            end

            if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.MouseButton2 then
                return
            end

            if Library:IsMouseOverFrame(Items["KeybindWindow"]["Outline"].Instance)
                or Library:IsMouseOverFrame(Items["KeyButton"].Instance) then
                return
            end

            Keybind:SetOpen(false)
        end)

        Library:Connect(UserInputService.InputEnded, function(Input)
            if tostring(Input.KeyCode) == Keybind.Key or tostring(Input.UserInputType) == Keybind.Key then
                if Keybind.Mode == "Hold" then
                    Keybind:Press(false)
                end
            end
        end)

        Items["Toggle"]:Connect("MouseButton1Down", function()
            Keybind.Mode = "Toggle"
            Keybind:SetMode("Toggle")
            Keybind:SetOpen(false)
        end)

        Items["Always"]:Connect("MouseButton1Down", function()
            Keybind.Mode = "Always"
            Keybind:SetMode("Always")
            Keybind:SetOpen(false)
        end)

        Items["Hold"]:Connect("MouseButton1Down", function()
            Keybind.Mode = "Hold"
            Keybind:SetMode("Hold")
            Keybind:SetOpen(false)
        end)

        if Data.Default then
            Keybind:Set({Key = Data.Default, Mode = Data.Mode})
        end

        Library.SetFlags[Keybind.Flag] = function(Value)
            Keybind:Set(Value)
        end

        return Keybind, Items
    end

    Components.Textbox = function(Data)
        local Textbox = {
            Value = "",

            Flag = Data.Flag
        }

        local Items = { } do
            Items["Textbox"] = Instances:Create("Frame", {
                Parent = Data.Parent.Instance,
                BackgroundTransparency = 1,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 50),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            if Data.Tooltip then
                Items["Textbox"]:Tooltip(Data.Tooltip)
            end

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Textbox"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                Text = Data.Name,
                Name = "\0",
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size = UDim2New(1, 0, 0, 17),
                BorderSizePixel = 0,
                TextSize = 13,
            })  Items["Text"]:AddToTheme({TextColor3 = "Text"})

            Items["Background"] = Instances:Create("Frame", {
                Parent = Items["Textbox"].Instance,
                AnchorPoint = Vector2New(0, 1),
                Name = "\0",
                Position = UDim2New(0, 0, 1, 0),
                Size = UDim2New(1, 0, 0, 29),
                BorderSizePixel = 0,
            })  Items["Background"]:AddToTheme({BackgroundColor3 = "Element"})
            Skin.Corner(Items["Background"].Instance, 5)
            local FieldStroke = Skin.Stroke(Items["Background"].Instance, "Border")

            Items["Inline"] = Instances:Create("TextBox", {
                Parent = Items["Background"].Instance,
                CursorPosition = -1,
                Name = "\0",
                Text = "",
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
                TextXAlignment = Enum.TextXAlignment.Left,
                FontFace = Library.Font,
                BackgroundTransparency = 1,
                PlaceholderText = Data.Placeholder,
                ClearTextOnFocus = false,
                TextSize = 13,
            })  Items["Inline"]:AddToTheme({TextColor3 = "Text Bright", PlaceholderColor3 = "Text Muted"})
            Items["Inline"]:Connect("Focused", function()
                FieldStroke:ChangeItemTheme({Color = "Accent"})
                FieldStroke:Tween(nil, {Color = Library.Theme["Accent"]})
            end)
            Items["Inline"]:Connect("FocusLost", function()
                FieldStroke:ChangeItemTheme({Color = "Border"})
                FieldStroke:Tween(nil, {Color = Library.Theme["Border"]})
            end)

            Instances:Create("UIPadding", {
                Parent = Items["Inline"].Instance,
                PaddingLeft = UDimNew(0, 11),
                PaddingRight = UDimNew(0, 11)
            })
        end

        function Textbox:Get()
            return Textbox.Value
        end

        function Textbox:SetVisibility(Bool)
            Items["Textbox"].Instance.Visible = Bool
        end

        function Textbox:Set(Value)
            Textbox.Value = tostring(Value)

            Library.Flags[Textbox.Flag] = Textbox.Value

            Items["Inline"].Instance.Text = Textbox.Value

            if Data.Callback then
                Library:SafeCall(Data.Callback, Textbox.Value)
            end

            Items["Inline"]:ChangeItemTheme({TextColor3 = "Text"})
            Items["Inline"]:Tween(nil, {TextColor3 = Library.Theme.Text})
        end

        Items["Inline"]:Connect("Focused", function()
            Items["Inline"]:ChangeItemTheme({TextColor3 = "Accent"})
            Items["Inline"]:Tween(nil, {TextColor3 = Library.Theme.Accent})
        end)

        Items["Inline"]:Connect("FocusLost", function()
            Textbox:Set(Items["Inline"].Instance.Text)
        end)

        if Data.Default then
            Textbox:Set(Data.Default)
        end

        Library.SetFlags[Textbox.Flag] = function(Value)
            Textbox:Set(Value)
        end

        return Textbox, Items
    end

    Components.Listbox = function(Data)
        local Listbox = {
            Value = { },
            Flag = Data.Flag,
            Options = { }
        }

        local Items = { } do
            Items["Listbox"] = Instances:Create("Frame", {
                Parent = Data.Parent.Instance,
                Name = "\0",
                BorderColor3 = FromRGB(68, 68, 68),
                Size = UDim2New(1, 0, 0, Data.Size),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(13, 13, 13)
            })  Items["Listbox"]:AddToTheme({BackgroundColor3 = "Inline"})
            Skin.Corner(Items["Listbox"].Instance, 5)
            Skin.Stroke(Items["Listbox"].Instance, "Border")
            Skin.Padding(Items["Listbox"].Instance, 5, 5, 5, 5)

            Items["Holder"] = Instances:Create("ScrollingFrame", {
                Parent = Items["Listbox"].Instance,
                ScrollBarImageColor3 = FromRGB(0, 0, 0),
                MidImage = "rbxassetid://7783554086",
                Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 2,
                Name = "\0",
                Size = UDim2New(1, 0, 1, 0),
                BackgroundColor3 = FromRGB(255, 255, 255),
                TopImage = "rbxassetid://7783554086",
                BorderColor3 = FromRGB(0, 0, 0),
                BackgroundTransparency = 1,
                BottomImage = "rbxassetid://7783554086",
                BorderSizePixel = 0,
                CanvasSize = UDim2New(0, 0, 0, 0)
            })  Items["Holder"]:AddToTheme({ScrollBarImageColor3 = "Accent"})

            Instances:Create("UIListLayout", {
                Parent = Items["Holder"].Instance,
                Padding = UDimNew(0, 1),
                SortOrder = Enum.SortOrder.LayoutOrder
            })
        end

        function Listbox:Set(Option)
            if Data.Multi then
                if type(Option) ~= "table" then
                    return
                end

                Listbox.Value = Option
                Library.Flags[Listbox.Flag] = Listbox.Value

                for Index, Value in Option do
                    local OptionData = Listbox.Options[Value]

                    if not OptionData then
                        return
                    end

                    OptionData.Selected = true
                    OptionData:Toggle("Active")
                end
            else
                local OptionData = Listbox.Options[Option]

                if not OptionData then
                    return
                end

                OptionData.Selected = true
                OptionData:Toggle("Active")

                Listbox.Value = OptionData.Name
                Library.Flags[Listbox.Flag] = Listbox.Value

                for Index, Value in Listbox.Options do
                    if Value ~= OptionData then
                        Value.Selected = false
                        Value:Toggle("Inactive")
                    end
                end
            end

            if Data.Callback then
                Library:SafeCall(Data.Callback, Listbox.Value)
            end
        end

        function Listbox:SetVisibility(Bool)
            Items["Listbox"].Instance.Visible = Bool
        end

        function Listbox:Remove(Option)
            if Listbox.Options[Option] then
                Listbox.Options[Option].OptionButton:Clean()
            end
        end

        function Listbox:Refresh(List)
            for Index, Value in Listbox.Options do
                Listbox:Remove(Value.Name)
            end

            for Index, Value in List do
                Listbox:Add(Value)
            end
        end

        function Listbox:Add(Option)
            local OptionButton = Instances:Create("TextButton", {
                Parent = Items["Holder"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Option,
                AutoButtonColor = false,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 28),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 13,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  OptionButton:AddToTheme({TextColor3 = "Text", BackgroundColor3 = "Element"})
            Skin.Corner(OptionButton.Instance, 6)

            Instances:Create("UIPadding", {
                Parent = OptionButton.Instance,
                PaddingLeft = UDimNew(0, 10)
            })

            local OptionData = {
                Name = Option,
                OptionButton = OptionButton,
                Selected = false
            }

            OptionButton:Connect("MouseEnter", function()
                if not OptionData.Selected then OptionButton:Tween(nil, {BackgroundTransparency = 0.5}) end
            end)
            OptionButton:Connect("MouseLeave", function()
                if not OptionData.Selected then OptionButton:Tween(nil, {BackgroundTransparency = 1}) end
            end)

            function OptionData:Toggle(Status)
                if Status == "Active" then
                    OptionData.OptionButton:ChangeItemTheme({TextColor3 = "Text Bright", BackgroundColor3 = "Element"})
                    OptionData.OptionButton:Tween(nil, {TextColor3 = Library.Theme["Text Bright"], BackgroundTransparency = 0})
                    OptionData.OptionButton.Instance.FontFace = Library.FontSemi
                else
                    OptionData.OptionButton:ChangeItemTheme({TextColor3 = "Text", BackgroundColor3 = "Element"})
                    OptionData.OptionButton:Tween(nil, {TextColor3 = Library.Theme.Text, BackgroundTransparency = 1})
                    OptionData.OptionButton.Instance.FontFace = Library.Font
                end
            end

            function OptionData:Set()
                OptionData.Selected = not OptionData.Selected

                if Data.Multi then
                    local Index = TableFind(Listbox.Value, OptionData.Name)

                    if Index then
                        TableRemove(Listbox.Value, Index)
                    else
                        TableInsert(Listbox.Value, OptionData.Name)
                    end

                    Library.Flags[Listbox.Flag] = Listbox.Value

                    OptionData:Toggle(Index and "Inactive" or "Active")
                else
                    if OptionData.Selected then
                        Listbox.Value = OptionData.Name

                        OptionData:Toggle("Active")

                        Library.Flags[Listbox.Flag] = Listbox.Value

                        for Index, Value in Listbox.Options do
                            if Value ~= OptionData then
                                Value.Selected = false
                                Value:Toggle("Inactive")
                            end
                        end
                    else
                        Listbox.Value = nil

                        OptionData:Toggle("Inactive")

                        Library.Flags[Listbox.Flag] = Listbox.Value
                    end
                end

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Listbox.Value)
                end
            end

            OptionData.OptionButton:Connect("MouseButton1Down", function()
                OptionData:Set()
            end)

            Listbox.Options[Option] = OptionData
            return OptionData
        end

        function Listbox:Get()
            return Listbox.Value
        end

        for Index, Value in Data.Items do
            Listbox:Add(Value)
        end

        if Data.Default then
            Listbox:Set(Listbox.Default)
        end

        Library.SetFlags[Listbox.Flag] = function(Value)
            Listbox:Set(Value)
        end

        return Listbox, Items
    end

    Library.Window = function(self, Data)
        Data = Data or { }

        local Window = {
            Name = Data.Name or Data.name or "Window",
            Size = Data.Size or Data.size or UDim2New(0, 860, 0, 600),

            GradientTitle = Data.GradientTitle or Data.gradienttitle or false,

            Pages = { },
            Sections = { },

            IsOpen = true,

            Items = { }
        }

        local SIDEBAR, HEADER = 204, 60
        local Descriptions = {
            Legit = "Aim assist, silent aim and trigger bot",
            Rage = "Rage bot, resolver, weapon profiles and knife bot",
            ["Anti Aim"] = "Anti-aim, fake lag and peeking",
            Visuals = "ESP, world, viewmodel and HUD",
            ESP = "Enemy, throwable and bomb ESP",
            World = "Sky, lighting and removals",
            Local = "Camera, viewmodel and your character",
            Effects = "Kill, hit and shot effects",
            HUD = "Overlays, indicators, crosshair and radar",
            Misc = "Movement, auto buy, gun mods and utilities",
            Exploits = "Server exploits and C4 tools",
            Skins = "Weapon, knife and glove skins",
            Players = "Player list and priorities",
            Settings = "Configs, themes and menu",
        }
        -- Per-script page subtitles: Library:Window({ Descriptions = { Tab = "..." } })
        if type(Data.Descriptions) == "table" then
            for Key, Text in Data.Descriptions do
                Descriptions[Key] = Text
            end
        end

        local Items = Components.Window({
            Position = UDim2New(0, Camera.ViewportSize.X / 2, 0, Camera.ViewportSize.Y / 2),
            Size = Window.Size,
            Parent = self.Holder,
            -- Dragged by the sidebar and header only (set up below), so a
            -- press on a slider or anywhere in the pages never moves it
            Draggable = false,
            Resizable = false,
            IsMain = true,
            ResizableX = 780,
            ResizableY = 540
        }) do
            local Outline = Items["Outline"].Instance
            Outline:ClearAllChildren()
            Outline:SetAttribute("AegisWindow", true)
            Skin.Corner(Outline, 8)
            Skin.Stroke(Outline, "Border")
            Skin.Shadow(Outline, 8, 8, 0.3)
            Items["Outline"]:ChangeItemTheme({BackgroundColor3 = "Inline"})
            Outline.BackgroundColor3 = Library.Theme["Inline"]
            Items["Outline"]:MakeResizeable(Vector2New(780, 540), Vector2New(9999, 9999))

            Items["UIScale"] = InstanceNew("UIScale")
            Items["UIScale"].Parent = Outline

            Items["Inline"] = Instances:Create("Frame", {
                Parent = Outline,
                Name = "\0",
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
            })

            -- Sidebar (rounded left, squared where it meets the content)
            Items["Sidebar"] = Instances:Create("Frame", {
                Parent = Items["Inline"].Instance,
                Name = "\0",
                Size = UDim2New(0, SIDEBAR, 1, 0),
                BorderSizePixel = 0,
                ClipsDescendants = false,
            })  Items["Sidebar"]:AddToTheme({BackgroundColor3 = "Window Background"})
            Skin.Corner(Items["Sidebar"].Instance, 8)
            local Patch = Instances:Create("Frame", {
                Parent = Items["Sidebar"].Instance,
                Name = "\0",
                AnchorPoint = Vector2New(1, 0),
                Position = UDim2New(1, 0, 0, 0),
                Size = UDim2New(0, 10, 1, 0),
                BorderSizePixel = 0,
            })  Patch:AddToTheme({BackgroundColor3 = "Window Background"})

            Instances:Create("Frame", {
                Parent = Items["Inline"].Instance,
                Name = "\0",
                Position = UDim2New(0, SIDEBAR, 0, 0),
                Size = UDim2New(0, 1, 1, 0),
                BorderSizePixel = 0,
            }):AddToTheme({BackgroundColor3 = "Border"})

            -- Brand block
            Items["Title"] = Instances:Create("Frame", {
                Parent = Items["Sidebar"].Instance,
                Name = "\0",
                Position = UDim2New(0, 16, 0, 18),
                Size = UDim2New(1, -32, 0, 30),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })

            -- Brand mark: a plain accent tile with the initial
            local Mark = InstanceNew("Frame")
            Mark.AnchorPoint = Vector2New(0, 0.5)
            Mark.Position = UDim2New(0, 0, 0.5, 0)
            Mark.Size = UDim2New(0, 28, 0, 28)
            Mark.BackgroundColor3 = FromRGB(255, 255, 255)
            Mark.Parent = Items["Title"].Instance
            Skin.Corner(Mark, 6)
            Skin.AccentGradient(Mark, 45)
            local MarkLetter = InstanceNew("TextLabel")
            MarkLetter.BackgroundTransparency = 1
            MarkLetter.Size = UDim2New(1, 0, 1, 0)
            MarkLetter.FontFace = Library.FontBold
            MarkLetter.Text = "A"
            MarkLetter.TextSize = 15
            MarkLetter.TextColor3 = FromRGB(255, 255, 255)
            MarkLetter.Parent = Mark

            local Wordmark = StringGSub(Window.Name, "%s*//.*$", "")
            Wordmark = StringGSub(Wordmark, "^%s+", "")
            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Title"].Instance,
                FontFace = Library.FontBold,
                Text = string.upper(Wordmark),
                Name = "\0",
                Position = UDim2New(0, 38, 0, 0),
                Size = UDim2New(1, -38, 0, 16),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                RichText = true,
                TextSize = 15,
            })

            local Tagline = Instances:Create("TextLabel", {
                Parent = Items["Title"].Instance,
                FontFace = Library.Font,
                Text = Data.Subtitle or (StringFind(Window.Name, "//") and string.lower(StringGSub(Window.Name, "^.-//%s*", "")) .. "  ·  premium" or "premium"),
                Name = "\0",
                Position = UDim2New(0, 38, 0, 16),
                Size = UDim2New(1, -38, 0, 14),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
            })  Tagline:AddToTheme({TextColor3 = "Text Muted"})

            -- The wordmark is plain text. GradientTitle is still accepted for
            -- old scripts but no longer paints a moving gradient.
            Items["Text"]:AddToTheme({TextColor3 = "Text Bright"})

            local NavLabel = Instances:Create("TextLabel", {
                Parent = Items["Sidebar"].Instance,
                FontFace = Library.FontSemi,
                Text = "MENU",
                Name = "\0",
                Position = UDim2New(0, 20, 0, 66),
                Size = UDim2New(1, -40, 0, 14),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 11,
            })  NavLabel:AddToTheme({TextColor3 = "Text Muted"})

            -- Tab list
            Items["Pages"] = Instances:Create("Frame", {
                Parent = Items["Sidebar"].Instance,
                Name = "\0",
                Position = UDim2New(0, 10, 0, 86),
                Size = UDim2New(1, -20, 1, -86 - 76),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })

            Items["RealHolder"] = Instances:Create("Frame", {
                Parent = Items["Pages"].Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
            })

            Instances:Create("UIListLayout", {
                Parent = Items["RealHolder"].Instance,
                FillDirection = Enum.FillDirection.Vertical,
                Padding = UDimNew(0, 2),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            -- Profile card
            local Profile = Instances:Create("Frame", {
                Parent = Items["Sidebar"].Instance,
                Name = "\0",
                AnchorPoint = Vector2New(0, 1),
                Position = UDim2New(0, 10, 1, -10),
                Size = UDim2New(1, -20, 0, 54),
                BorderSizePixel = 0,
            })  Profile:AddToTheme({BackgroundColor3 = "Section Background"})
            Skin.Corner(Profile.Instance, 6)
            Skin.Stroke(Profile.Instance, "Border")

            local Avatar = InstanceNew("ImageLabel")
            Avatar.AnchorPoint = Vector2New(0, 0.5)
            Avatar.Position = UDim2New(0, 11, 0.5, 0)
            Avatar.Size = UDim2New(0, 32, 0, 32)
            Avatar.BackgroundColor3 = Library.Theme["Element"]
            Avatar.Image = StringFormat("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
            Avatar.Parent = Profile.Instance
            Skin.Corner(Avatar, UDimNew(1, 0))
            Skin.Stroke(Avatar, "Border")
            local Online = InstanceNew("Frame")
            Online.AnchorPoint = Vector2New(1, 1)
            Online.Position = UDim2New(1, 1, 1, 1)
            Online.Size = UDim2New(0, 8, 0, 8)
            Online.BackgroundColor3 = FromRGB(70, 200, 130)
            Online.Parent = Avatar
            Skin.Corner(Online, UDimNew(1, 0))
            Skin.Stroke(Online, "Section Background", 2)

            local Display = Instances:Create("TextLabel", {
                Parent = Profile.Instance,
                FontFace = Library.FontSemi,
                Text = LocalPlayer.DisplayName,
                Name = "\0",
                Position = UDim2New(0, 52, 0, 9),
                Size = UDim2New(1, -60, 0, 17),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 13,
            })  Display:AddToTheme({TextColor3 = "Text Bright"})

            -- Plan badge: outlined chip, accent text (no gradient fill)
            local Badge = Instances:Create("Frame", {
                Parent = Profile.Instance,
                Name = "\0",
                Position = UDim2New(0, 52, 0, 29),
                Size = UDim2New(0, 0, 0, 15),
                AutomaticSize = Enum.AutomaticSize.X,
                BorderSizePixel = 0,
            })  Badge:AddToTheme({BackgroundColor3 = "Element"})
            Skin.Corner(Badge.Instance, 3)
            Skin.Stroke(Badge.Instance, "Border")
            local BadgeText = Instances:Create("TextLabel", {
                Parent = Badge.Instance,
                BackgroundTransparency = 1,
                Size = UDim2New(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                FontFace = Library.FontSemi,
                Text = "PREMIUM",
                TextSize = 10,
            })  BadgeText:AddToTheme({TextColor3 = "Accent"})
            Skin.Padding(BadgeText.Instance, 0, 5, 0, 5)
            Badge = Badge.Instance

            local Plan = Instances:Create("TextLabel", {
                Parent = Profile.Instance,
                FontFace = Library.Font,
                Text = "lifetime",
                Name = "\0",
                Position = UDim2New(0, 116, 0, 29),
                Size = UDim2New(1, -122, 0, 15),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 12,
            })  Plan:AddToTheme({TextColor3 = "Text Muted"})
            task.defer(function()
                Plan.Instance.Position = UDim2New(0, 58 + Badge.AbsoluteSize.X, 0, 29)
            end)

            -- Header
            Items["Main"] = Instances:Create("Frame", {
                Parent = Items["Inline"].Instance,
                Name = "\0",
                Position = UDim2New(0, SIDEBAR + 1, 0, 0),
                Size = UDim2New(1, -(SIDEBAR + 1), 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })

            -- Header strip: page title, description and search. It is also
            -- the window's drag handle (with the sidebar).
            Items["Header"] = Instances:Create("Frame", {
                Parent = Items["Main"].Instance,
                Name = "AegisHeader",
                Size = UDim2New(1, 0, 0, HEADER),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })

            Items["PageTitle"] = Instances:Create("TextLabel", {
                Parent = Items["Header"].Instance,
                FontFace = Library.FontSemi,
                Text = "",
                Name = "\0",
                Position = UDim2New(0, 24, 0, 13),
                Size = UDim2New(1, -290, 0, 20),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 17,
            })  Items["PageTitle"]:AddToTheme({TextColor3 = "Text Bright"})

            Items["PageSub"] = Instances:Create("TextLabel", {
                Parent = Items["Header"].Instance,
                FontFace = Library.Font,
                Text = "",
                Name = "\0",
                Position = UDim2New(0, 24, 0, 34),
                Size = UDim2New(1, -290, 0, 14),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
            })  Items["PageSub"]:AddToTheme({TextColor3 = "Text Muted"})

            -- Search
            Items["Search"] = Instances:Create("Frame", {
                Parent = Items["Header"].Instance,
                Name = "\0",
                AnchorPoint = Vector2New(1, 0.5),
                Position = UDim2New(1, -20, 0.5, 0),
                Size = UDim2New(0, 224, 0, 30),
                BorderSizePixel = 0,
            })  Items["Search"]:AddToTheme({BackgroundColor3 = "Section Background"})
            Skin.Corner(Items["Search"].Instance, 5)
            local SearchStroke = Skin.Stroke(Items["Search"].Instance, "Border")
            local SearchIcon = Skin.Icon("search", Items["Search"].Instance, Library.Theme["Text Muted"], 14)
            SearchIcon.AnchorPoint = Vector2New(0, 0.5)
            SearchIcon.Position = UDim2New(0, 11, 0.5, 0)

            Items["SearchBox"] = Instances:Create("TextBox", {
                Parent = Items["Search"].Instance,
                FontFace = Library.Font,
                Text = "",
                PlaceholderText = "Search settings...",
                ClearTextOnFocus = false,
                Name = "\0",
                Position = UDim2New(0, 34, 0, 0),
                Size = UDim2New(1, -64, 1, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 13,
            })  Items["SearchBox"]:AddToTheme({TextColor3 = "Text Bright", PlaceholderColor3 = "Text Muted"})

            local Shortcut = Instances:Create("TextLabel", {
                Parent = Items["Search"].Instance,
                FontFace = Library.FontSemi,
                Text = "Ctrl F",
                Name = "\0",
                AnchorPoint = Vector2New(1, 0.5),
                Position = UDim2New(1, -8, 0.5, 0),
                Size = UDim2New(0, 0, 0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 10,
            })  Shortcut:AddToTheme({TextColor3 = "Text Muted", BackgroundColor3 = "Element"})
            Skin.Corner(Shortcut.Instance, 5)
            Skin.Padding(Shortcut.Instance, 0, 5, 0, 5)
            Items["Shortcut"] = Shortcut

            Items["SearchBox"]:Connect("Focused", function()
                SearchStroke:ChangeItemTheme({Color = "Accent"})
                SearchStroke:Tween(nil, {Color = Library.Theme["Accent"]})
            end)
            Items["SearchBox"]:Connect("FocusLost", function()
                SearchStroke:ChangeItemTheme({Color = "Border"})
                SearchStroke:Tween(nil, {Color = Library.Theme["Border"]})
            end)

            Instances:Create("Frame", {
                Parent = Items["Main"].Instance,
                Name = "\0",
                Position = UDim2New(0, 0, 0, HEADER),
                Size = UDim2New(1, 0, 0, 1),
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
            }):AddToTheme({BackgroundColor3 = "Border"})

            Items["Content"] = Instances:Create("Frame", {
                Parent = Items["Main"].Instance,
                Name = "\0",
                Position = UDim2New(0, 12, 0, HEADER + 6),
                Size = UDim2New(1, -24, 1, -(HEADER + 12)),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                BorderSizePixel = 0,
            })

            Items["Pages"].Instance:SetAttribute("AegisNav", true)

            -- Empty state shown when the search finds nothing on this page
            Items["Empty"] = Instances:Create("Frame", {
                Parent = Items["Main"].Instance,
                Name = "\0",
                AnchorPoint = Vector2New(0.5, 0.5),
                Position = UDim2New(0.5, 0, 0.5, 30),
                Size = UDim2New(0, 320, 0, 110),
                BackgroundTransparency = 1,
                Visible = false,
                BorderSizePixel = 0,
            })
            local EmptyIcon = InstanceNew("Frame")
            EmptyIcon.AnchorPoint = Vector2New(0.5, 0)
            EmptyIcon.Position = UDim2New(0.5, 0, 0, 0)
            EmptyIcon.Size = UDim2New(0, 44, 0, 44)
            EmptyIcon.Parent = Items["Empty"].Instance
            EmptyIcon.BackgroundColor3 = Library.Theme["Section Background"]
            Skin.Corner(EmptyIcon, 8)
            Skin.Stroke(EmptyIcon, "Border")
            local EmptyGlyph = Skin.Icon("search", EmptyIcon, Library.Theme["Text Muted"], 20)
            EmptyGlyph.AnchorPoint = Vector2New(0.5, 0.5)
            EmptyGlyph.Position = UDim2New(0.5, 2, 0.5, 2)
            Items["EmptyTitle"] = Instances:Create("TextLabel", {
                Parent = Items["Empty"].Instance,
                FontFace = Library.FontSemi,
                Text = "",
                Name = "\0",
                Position = UDim2New(0, 0, 0, 56),
                Size = UDim2New(1, 0, 0, 18),
                BackgroundTransparency = 1,
                TextSize = 15,
            })  Items["EmptyTitle"]:AddToTheme({TextColor3 = "Text Bright"})
            Items["EmptyHint"] = Instances:Create("TextLabel", {
                Parent = Items["Empty"].Instance,
                FontFace = Library.Font,
                Text = "",
                Name = "\0",
                Position = UDim2New(0, 0, 0, 78),
                Size = UDim2New(1, 0, 0, 16),
                BackgroundTransparency = 1,
                TextSize = 13,
            })  Items["EmptyHint"]:AddToTheme({TextColor3 = "Text Muted"})

            -- Fade veil for the open / close animation
            Items["Veil"] = Instances:Create("Frame", {
                Parent = Outline,
                Name = "\0",
                Size = UDim2New(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 60,
                BorderSizePixel = 0,
            })  Items["Veil"]:AddToTheme({BackgroundColor3 = "Inline"})
            Skin.Corner(Items["Veil"].Instance, 8)

            -- Drag by the sidebar or the header; presses on tabs, search
            -- and anything in the pages never move the window
            Items["Outline"]:MakeDraggable({ Items["Sidebar"], Items["Header"] })

            -- Clicks on the menu are the menu's: the game sees them as
            -- already handled (gameProcessed), so it doesn't shoot / swing
            Outline.Active = true

            -- A visible Modal button makes Roblox release a first-person
            -- mouse lock while the menu is open (hidden with the window)
            Items["Modal"] = Instances:Create("TextButton", {
                Parent = Outline,
                Name = "AegisModal",
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2New(0, 1, 0, 1),
                Modal = Library.FreeMouse ~= false,
                ZIndex = 0,
            })
        end

        -- Free the cursor while the menu is open, then hand the game back the
        -- cursor it wants when the menu closes or unloads.
        -- Library.FreeMouse = false leaves the cursor to the script.
        --
        -- Many first-person games re-lock the cursor every frame from their
        -- own RenderStepped connections, and those run after any
        -- BindToRenderStep step. (Counter Blox sets LockCenter and hides the
        -- icon each frame, so the menu got an invisible cursor and a turning
        -- camera.) So while the menu is open, writes from game scripts to
        -- MouseBehavior / MouseIconEnabled are held back, and the last one
        -- is replayed when the menu closes. The render step still frees the
        -- cursor every frame for anything the hook doesn't see.
        do
            local Saved
            local Holding = false      -- game writes are held back
            local Held = { }           -- last value the game asked for, per property
            local MouseKeys = { MouseBehavior = true, MouseIconEnabled = true }
            local StepName = "AegisUIMouse_" .. HttpService:GenerateGUID(false)

            -- Left in place on unload (Holding = false makes it a pass-through):
            -- putting __newindex back would also remove hooks installed after it
            if hookmetamethod and checkcaller and newcclosure then
                pcall(function()
                    local OldNewIndex
                    OldNewIndex = hookmetamethod(game, "__newindex", newcclosure(function(Self, Key, Value)
                        if Holding and MouseKeys[Key] and Self == UserInputService and not checkcaller() then
                            Held[Key] = Value
                            return
                        end
                        return OldNewIndex(Self, Key, Value)
                    end))
                end)
            end

            local function Restore()
                Holding = false
                if not Saved then return end
                local Behavior, Icon = Held.MouseBehavior, Held.MouseIconEnabled
                if Behavior == nil then Behavior = Saved.Behavior end
                if Icon == nil then Icon = Saved.Icon end
                Saved = nil
                table.clear(Held)
                pcall(function()
                    if UserInputService.MouseBehavior == Enum.MouseBehavior.Default then
                        UserInputService.MouseBehavior = Behavior
                    end
                    UserInputService.MouseIconEnabled = Icon
                end)
            end

            RunService:BindToRenderStep(StepName, Enum.RenderPriority.Last.Value + 1, function()
                if Library.Unloaded then return end
                Items["Modal"].Instance.Modal = Library.FreeMouse ~= false
                if Library.FreeMouse == false then
                    Restore()
                    return
                end
                if Window.IsOpen then
                    if not Saved then
                        Saved = { Behavior = UserInputService.MouseBehavior, Icon = UserInputService.MouseIconEnabled }
                    end
                    Holding = true
                    if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
                        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                    end
                    if not UserInputService.MouseIconEnabled then
                        UserInputService.MouseIconEnabled = true
                    end
                else
                    Restore()
                end
            end)

            Library:Track(function()
                pcall(RunService.UnbindFromRenderStep, RunService, StepName)
                Restore()
            end)
        end

        function Window:SetHeader(Name)
            Items["PageTitle"].Instance.Text = Name
            Window.ActiveName = Name
            Window.HeaderSub = Descriptions[Name] or ""
            if Window.SearchQuery and Window.SearchQuery ~= "" then
                task.defer(Window.Search, Window, Window.SearchQuery)
            else
                Items["PageSub"].Instance.Text = Window.HeaderSub
            end
        end

        -- Search: hide rows that don't match on every page, badge the tabs
        -- that have matches, and say where else to look.
        local Hidden = { }
        local function RowText(Row)
            local Parts = { }
            for _, Object in Row:GetDescendants() do
                if (Object:IsA("TextLabel") or Object:IsA("TextButton")) and Object.Text ~= "" then
                    Parts[#Parts + 1] = Object.Text
                end
            end
            if (Row:IsA("TextLabel") or Row:IsA("TextButton")) then Parts[#Parts + 1] = Row.Text end
            -- Dropdown options live in a popup, so they're named here
            local Extra = Row:GetAttribute("AegisSearch")
            if type(Extra) == "string" then Parts[#Parts + 1] = Extra end
            return string.lower(TableConcat(Parts, " "))
        end

        function Window:Search(Query)
            Query = string.lower(Query or "")
            Window.SearchQuery = Query
            for Object in Hidden do
                if Object.Parent then Object.Visible = true end
            end
            table.clear(Hidden)
            local Found = { }
            for _, Page in Window.Pages do
                local Count = 0
                if Query ~= "" and Page.Frame then
                    for _, Section in Page.Frame:GetDescendants() do
                        if Section:GetAttribute("AegisSection") then
                            local Content = Section:FindFirstChild("AegisContent")
                            local Title = Section:GetAttribute("AegisTitle") or ""
                            local TitleHit = StringFind(string.lower(Title), Query, 1, true) ~= nil
                            local Any = false
                            if Content then
                                for _, Row in Content:GetChildren() do
                                    if Row:IsA("GuiObject") and Row.Visible then
                                        if TitleHit or StringFind(RowText(Row), Query, 1, true) then
                                            Any = true
                                            Count += 1
                                        else
                                            Row.Visible = false
                                            Hidden[Row] = true
                                        end
                                    end
                                end
                            end
                            if not Any and Section.Visible then
                                Section.Visible = false
                                Hidden[Section] = true
                            end
                        end
                    end
                end
                if Page.SetBadge then Page:SetBadge(Query ~= "" and Count > 0) end
                if Count > 0 then Found[#Found + 1] = { Page = Page, Count = Count } end
            end

            local Sub = Items["PageSub"].Instance
            Window.SearchFound = Found
            if Query == "" then
                Sub.Text = Window.HeaderSub or ""
                Items["Empty"].Instance.Visible = false
                return
            end
            local Here, Elsewhere = 0, { }
            for _, Entry in Found do
                if Entry.Page.Active then Here = Entry.Count else Elsewhere[#Elsewhere + 1] = Entry.Page.Name end
            end
            Items["Empty"].Instance.Visible = Here == 0
            if Here == 0 then
                Items["EmptyTitle"].Instance.Text = "Nothing here matches \"" .. Query .. "\""
                Items["EmptyHint"].Instance.Text = #Elsewhere > 0
                    and ("Press Enter to jump to " .. Elsewhere[1])
                    or "Try a shorter or different word"
            end
            if Here > 0 then
                Sub.Text = StringFormat("%d match%s here%s", Here, Here == 1 and "" or "es",
                    #Elsewhere > 0 and ("  ·  also in " .. TableConcat(Elsewhere, ", ")) or "")
            elseif #Elsewhere > 0 then
                Sub.Text = "No matches here  ·  try " .. TableConcat(Elsewhere, ", ")
            else
                Sub.Text = "No settings match \"" .. Query .. "\""
            end
        end

        Items["SearchBox"]:Connect("FocusLost", function(EnterPressed)
            if not EnterPressed then return end
            for _, Entry in Window.SearchFound or { } do
                if Entry.Page.Active then return end
            end
            local First = Window.SearchFound and Window.SearchFound[1]
            if First then
                for _, Page in Window.Pages do
                    Page:Turn(Page == First.Page)
                end
            end
        end)

        Items["SearchBox"]:Connect("Changed", function(Property)
            if Property == "Text" then
                Window:Search(Items["SearchBox"].Instance.Text)
                Items["Shortcut"].Instance.Visible = Items["SearchBox"].Instance.Text == ""
            end
        end)

        function Window:SetOpen(Bool)
            Window.IsOpen = Bool
            Window.AnimId = (Window.AnimId or 0) + 1
            local Id = Window.AnimId
            local Outline = Items["Outline"].Instance
            local Veil = Items["Veil"].Instance
            local Scale = Items["UIScale"]
            if Bool then
                Outline.Visible = true
                Veil.Visible = true
                Veil.BackgroundTransparency = 0
                Scale.Scale = 0.965
                TweenService:Create(Scale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Scale = 1}):Play()
                local Fade = TweenService:Create(Veil, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
                Fade:Play()
                Fade.Completed:Connect(function()
                    if Window.AnimId == Id then Veil.Visible = false end
                end)
            else
                -- An open dropdown list / key menu goes with the window
                if Library.OpenPopup then
                    local Close = Library.OpenPopup
                    Library.OpenPopup = nil
                    pcall(Close)
                end
                Veil.Visible = true
                TweenService:Create(Scale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.975}):Play()
                local Fade = TweenService:Create(Veil, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 0})
                Fade:Play()
                Fade.Completed:Connect(function()
                    if Window.AnimId == Id then
                        Outline.Visible = false
                        Veil.Visible = false
                    end
                end)
            end
        end

        Library:Connect(UserInputService.InputBegan, function(Input, GameProcessed)
            if Input.KeyCode == Enum.KeyCode.F and Window.IsOpen
                and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
                Items["SearchBox"].Instance:CaptureFocus()
                return
            end

            if GameProcessed then
                return
            end

            if tostring(Input.KeyCode) == Library.MenuKeybind or tostring(Input.UserInputType) == Library.MenuKeybind then
                Window:SetOpen(not Window.IsOpen)
            end
        end)

        Window.Items = Items
        return setmetatable(Window, self)
    end

    Library.Page = function(self, Data)
        Data = Data or { }

        local Page = {
            Window = self,

            Name = Data.Name or Data.name or "Page",
            Columns = Data.Columns or Data.columns or 2,

            ColumnsData = { },

            Active = false,

            Items = { }
        }

        local NewPage, Items = Components.Page({
            HasColumns = true,
            PageHolder = Page.Window.Items["RealHolder"],
            Name = Page.Name,
            PagesTable = Page.Window.Pages,
            ContentHolder =  Page.Window.Items["Content"],
            OnTurn = function(TurnedPage)
                if Page.Window.SetHeader then Page.Window:SetHeader(TurnedPage.Name) end
            end,
        }) do
            for Index = 1, Page.Columns do
                local NewColumn = NewPage:Column(Index)
                Page.ColumnsData[Index] = NewColumn
            end
        end

        function Page:Turn(Bool)
            NewPage:Turn(Bool)
        end

        function Page:Column(ColumnIndex)
            NewPage:Column(ColumnIndex)
        end

        Page.Items = Items
        return setmetatable(Page, Library.Pages)
    end

    Library.Pages.Section = function(self, Data)
        Data = Data or { }

        local Section = {
            Window = self.Window,
            Page = self,

            Name = Data.Name or Data.name or "Section",
            Side = Data.Side or Data.side or 1,

            Items = { }
        }

        local Items = Components.Section({
            Name = Section.Name,
            Parent = Section.Page.ColumnsData[Section.Side],
        })
        local Order = Data.Order or Data.order
        if Order then
            Items["Section"].Instance.LayoutOrder = Order
        end

        Section.Items = Items
        return setmetatable(Section, Library.Sections)
    end

    Library.Pages.PlayerList = function(self, Data)
        local Playerlist = {
            Window = self.Window,
            Page = self,

            CurrentPlayer = nil,

            Players = { }
        }

        if Playerlist.Page.Columns ~= 1 then
            Library:Notification("Playerlist can only be added to a page with 1 column.", 5, FromRGB(255, 0, 0))
            return
        end

        local Items = { } do
            Items["Playerlist"] = Instances:Create("Frame", {
                Parent = Playerlist.Page.ColumnsData[1].Instance,
                Name = "\0",
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, -13, 0, 419),
                BorderSizePixel = 2,
                BackgroundColor3 = FromRGB(19, 19, 19)
            })  Items["Playerlist"]:AddToTheme({BackgroundColor3 = "Section Background", BorderColor3 = "Outline"})

            Instances:Create("UIStroke", {
                Parent = Items["Playerlist"].Instance,
                Color = FromRGB(68, 68, 68),
                LineJoinMode = Enum.LineJoinMode.Miter,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            }):AddToTheme({Color = "Border"})

            Items["Title"] = Instances:Create("Frame", {
                Parent = Items["Playerlist"].Instance,
                Size = UDim2New(1, -4, 0, 2),
                Name = "\0",
                Position = UDim2New(0, 2, 0, -2),
                BorderColor3 = FromRGB(0, 0, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = FromRGB(31, 226, 130)
            })  Items["Title"]:AddToTheme({BackgroundColor3 = "Accent"})

            Instances:Create("UIGradient", {
                Parent = Items["Title"].Instance,
                Color = RGBSequence{RGBSequenceKeypoint(0, FromRGB(226, 226, 226)), RGBSequenceKeypoint(1, FromRGB(255, 255, 255))},
                Transparency = NumSequence{NumSequenceKeypoint(0, 0.512499988079071), NumSequenceKeypoint(0.42, 0.768750011920929), NumSequenceKeypoint(1, 1)}
            })

            Items["Text"] = Instances:Create("TextLabel", {
                Parent = Items["Title"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Players",
                Size = UDim2New(0, 40, 0, 13),
                Name = "\0",
                Position = UDim2New(0, 9, 0, 0),
                BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 12,
                BackgroundColor3 = FromRGB(19, 19, 19)
            })  Items["Text"]:AddToTheme({TextColor3 = "Text", BackgroundColor3 = "Section Background"})

            Instances:Create("UIPadding", {
                Parent = Items["Text"].Instance,
                PaddingLeft = UDimNew(0, 3),
                PaddingRight = UDimNew(0, 4),
                PaddingBottom = UDimNew(0, 2)
            })

            Items["Avatar"] = Instances:Create("ImageLabel", {
                Parent = Items["Playerlist"].Instance,
                ScaleType = Enum.ScaleType.Fit,
                BorderColor3 = FromRGB(0, 0, 0),
                Name = "\0",
                AnchorPoint = Vector2New(0, 1),
                Image = "rbxassetid://98200387761744",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 8, 1, -8),
                Size = UDim2New(0, 70, 0, 70),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            Instances:Create("UIStroke", {
                Parent = Items["Avatar"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Items["Holder"] = Instances:Create("ScrollingFrame", {
                Parent = Items["Playerlist"].Instance,
                ScrollBarImageColor3 = FromRGB(31, 226, 130),
                MidImage = "rbxassetid://7783554086",
                Active = true,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 1,
                Name = "\0",
                Size = UDim2New(1, -16, 0, 315),
                BackgroundColor3 = FromRGB(13, 13, 13),
                TopImage = "rbxassetid://7783554086",
                Position = UDim2New(0, 8, 0, 17),
                BorderColor3 = FromRGB(0, 0, 0),
                BottomImage = "rbxassetid://7783554086",
                BorderSizePixel = 0,
                CanvasSize = UDim2New(0, 0, 0, 0)
            })  Items["Holder"]:AddToTheme({BackgroundColor3 = "Inline", ScrollBarImageColor3 = "Accent"})

            Instances:Create("UIStroke", {
                Parent = Items["Holder"].Instance,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                LineJoinMode = Enum.LineJoinMode.Miter
            }):AddToTheme({Color = "Outline"})

            Instances:Create("UIListLayout", {
                Parent = Items["Holder"].Instance,
                Padding = UDimNew(0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder
            })

            Items["Username"] = Instances:Create("TextLabel", {
                Parent = Items["Playerlist"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Username: sametexe009",
                Name = "\0",
                AnchorPoint = Vector2New(0, 1),
                Size = UDim2New(0, 185, 0, 15),
                BackgroundTransparency = 1,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Position = UDim2New(0, 88, 1, -68),
                BorderSizePixel = 0,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["Username"]:AddToTheme({TextColor3 = "Text"})

            Items["UserID"] = Instances:Create("TextLabel", {
                Parent = Items["Playerlist"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Userid: 7596677757",
                Name = "\0",
                AnchorPoint = Vector2New(0, 1),
                Size = UDim2New(0, 200, 0, 15),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                Position = UDim2New(0, 88, 1, -53),
                BorderSizePixel = 0,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  Items["UserID"]:AddToTheme({TextColor3 = "Text"})

            Items["UserID"].Instance.Text = ""
            Items["Username"].Instance.Text = ""

            local PlayerStatusModeDropdown, PlayerStatusModeDropdownItems = Components.Dropdown({
                Name = "Status",
                Flag = "PlayerListPlayerStatus",
                Parent = Items["Playerlist"],
                Items = { "Neutral", "Priority", "Friendly" },
                Default = "All",
                MaxSize = 75,
                Callback = function(Value)
                    if Playerlist.Player then
                        if Playerlist.Player == LocalPlayer then
                            return
                        end

                        if Value == "Neutral" then
                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus:Tween(nil, {
                                TextColor3 = FromRGB(180, 180, 180)
                            })

                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus.Instance.Text = "Neutral"
                            remove_player_from_lists(Playerlist.Player)
                            table.insert(Library.Lists.Neutral, Playerlist.Player)
                        elseif Value == "Priority" then
                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus:Tween(nil, {
                                TextColor3 = FromRGB(255, 50, 50)
                            })

                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus.Instance.Text = "Priority"
                            remove_player_from_lists(Playerlist.Player)
                            table.insert(Library.Lists.Priority, Playerlist.Player)
                        elseif Value == "Friendly" then
                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus:Tween(nil, {
                                TextColor3 = FromRGB(83, 255, 83)
                            })

                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus.Instance.Text = "Friendly"
                            remove_player_from_lists(Playerlist.Player)
                            table.insert(Library.Lists.Friendly, Playerlist.Player)
                        else
                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus:Tween(nil, {
                                TextColor3 = FromRGB(180, 180, 180)
                            })

                            Playerlist.Players[Playerlist.Player.Name].PlayerStatus.Instance.Text = "Neutral"
                            remove_player_from_lists(Playerlist.Player)
                            table.insert(Library.Lists.Neutral, Playerlist.Player)
                        end
                    end
                end
            })

            PlayerStatusModeDropdownItems["Dropdown"].Instance.Position = UDim2New(1, -15, 1, -16)
            PlayerStatusModeDropdownItems["Dropdown"].Instance.Size = UDim2New(0, 230, 0, 54)
            PlayerStatusModeDropdownItems["Dropdown"].Instance.AnchorPoint = Vector2New(1, 1)
            -- The list opens upward by itself here (no room below the card)

            -- Aegis card look
            local Card = Items["Playerlist"].Instance
            Card.Size = UDim2New(1, 0, 0, 452)
            Card.BorderSizePixel = 0
            Skin.Corner(Card, 12)
            Card:SetAttribute("AegisSection", true)
            Card:SetAttribute("AegisTitle", "Players")

            local Header = Items["Title"].Instance
            Header.AutomaticSize = Enum.AutomaticSize.None
            Header.BackgroundTransparency = 1
            Header.Position = UDim2New(0, 0, 0, 0)
            Header.Size = UDim2New(1, 0, 0, 42)
            for _, Child in Header:GetChildren() do
                if Child:IsA("UIGradient") then Child:Destroy() end
            end
            local Tick = InstanceNew("Frame")
            Tick.AnchorPoint = Vector2New(0, 0.5)
            Tick.Position = UDim2New(0, 15, 0.5, 0)
            Tick.Size = UDim2New(0, 3, 0, 14)
            Tick.BackgroundColor3 = FromRGB(255, 255, 255)
            Tick.Parent = Header
            Skin.Corner(Tick, UDimNew(1, 0))
            Skin.AccentGradient(Tick, 90)
            local Rule = Instances:Create("Frame", {
                Parent = Header,
                AnchorPoint = Vector2New(0, 1),
                Position = UDim2New(0, 15, 1, 0),
                Size = UDim2New(1, -30, 0, 1),
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
            })  Rule:AddToTheme({BackgroundColor3 = "Border"})

            local Title = Items["Text"].Instance
            Items["Text"]:ChangeItemTheme({TextColor3 = "Text Bright"})
            Title.TextColor3 = Library.Theme["Text Bright"]
            Title.FontFace = Library.FontSemi
            Title.TextSize = 14
            Title.AutomaticSize = Enum.AutomaticSize.None
            Title.BackgroundTransparency = 1
            Title.Position = UDim2New(0, 26, 0, 0)
            Title.Size = UDim2New(1, -40, 1, 0)
            Title.TextXAlignment = Enum.TextXAlignment.Left
            for _, Child in Title:GetChildren() do
                if Child:IsA("UIPadding") then Child:Destroy() end
            end

            local List = Items["Holder"].Instance
            List.Position = UDim2New(0, 15, 0, 54)
            List.Size = UDim2New(1, -30, 0, 290)
            List.ScrollBarThickness = 2
            Skin.Corner(List, 9)
            for _, Child in List:GetChildren() do
                if Child:IsA("UIStroke") then Child:Destroy() end
            end
            Skin.Stroke(List, "Border")
            Skin.Padding(List, 5, 5, 5, 5)

            local Avatar = Items["Avatar"].Instance
            Avatar.Position = UDim2New(0, 15, 1, -16)
            Avatar.Size = UDim2New(0, 64, 0, 64)
            Avatar.BackgroundTransparency = 0
            Avatar.BackgroundColor3 = Library.Theme["Element"]
            Skin.Corner(Avatar, 12)
            for _, Child in Avatar:GetChildren() do
                if Child:IsA("UIStroke") then Child:Destroy() end
            end
            Skin.Stroke(Avatar, "Border")

            for Key, Y in { Username = -50, UserID = -30 } do
                local Label = Items[Key].Instance
                Label.Position = UDim2New(0, 92, 1, Y)
                Label.Size = UDim2New(0, 260, 0, 18)
                Label.TextSize = Key == "Username" and 15 or 12
                Label.FontFace = Key == "Username" and Library.FontSemi or Library.Font
                Items[Key]:ChangeItemTheme({TextColor3 = Key == "Username" and "Text Bright" or "Text Muted"})
                Label.TextColor3 = Library.Theme[Key == "Username" and "Text Bright" or "Text Muted"]
            end
        end

        function Playerlist:Remove(Name)
            if Playerlist.Players[Name] then
                Playerlist.Players[Name].PlayerButton:Clean()
            end

            Playerlist.Players[Name] = nil
        end

        function Playerlist:Add(Player)
            local PlayerButton = Instances:Create("TextButton", {
                Parent = Items["Holder"].Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(0, 0, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "",
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Name = "\0",
                Size = UDim2New(1, 0, 0, 30),
                BorderSizePixel = 0,
                TextSize = 14,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            local PlayerBackground = Instances:Create("Frame", {
                Parent = PlayerButton.Instance,
                Name = "\0",
                BackgroundTransparency = 1,
                Position = UDim2New(0, 0, 0, 0),
                Size = UDim2New(1, 0, 1, 0),
                BorderSizePixel = 0,
            })  PlayerBackground:AddToTheme({BackgroundColor3 = "Element"})
            Skin.Corner(PlayerBackground.Instance, 7)

            local PlayerName = Instances:Create("TextLabel", {
                Parent = PlayerButton.Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = Player.Name,
                Name = "\0",
                Size = UDim2New(0.35, 0, 1, -2),
                Position = UDim2New(0, 7, 0, 0),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })  PlayerName:AddToTheme({TextColor3 = "Text"})

            Instances:Create("Frame", {
                Parent = PlayerName.Instance,
                AnchorPoint = Vector2New(0, 0.5),
                Name = "\0",
                Position = UDim2New(1, -7, 0.5, 1),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 1, 1, -8),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(0, 0, 0)
            }):AddToTheme({BackgroundColor3 = "Outline"})

            local PlayerTeam = Instances:Create("TextLabel", {
                Parent = PlayerButton.Instance,
                FontFace = Library.Font,
                TextColor3 = BrickColor.new(tostring(Player.TeamColor)).Color,
                BorderColor3 = FromRGB(0, 0, 0),
                Text = tostring(Player:GetAttribute("Team")) or "None",
                Name = "\0",
                Size = UDim2New(0.35, 0, 1, 0),
                Position = UDim2New(0.35, 8, 0, -1),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            if PlayerTeam.Instance.Text == "None" then
                PlayerTeam.Instance.TextColor3 = FromRGB(180, 180, 180)
                PlayerTeam:AddToTheme({TextColor3 = "Text"})
            end

            Library:Connect(Player:GetAttributeChangedSignal("Team"), function()
                PlayerTeam.Instance.Text = tostring(Player:GetAttribute("Team")) or "None"
            end)

            Instances:Create("Frame", {
                Parent = PlayerTeam.Instance,
                AnchorPoint = Vector2New(0, 0.5),
                Name = "\0",
                Position = UDim2New(1, 0, 0.5, 1),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 1, 1, -10),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(0, 0, 0)
            }):AddToTheme({BackgroundColor3 = "Outline"})

            local PlayerStatus = Instances:Create("TextLabel", {
                Parent = PlayerButton.Instance,
                FontFace = Library.Font,
                TextColor3 = FromRGB(180, 180, 180),
                BorderColor3 = FromRGB(0, 0, 0),
                Text = "Neutral",
                Name = "\0",
                Size = UDim2New(0.35, 0, 1, 0),
                Position = UDim2New(0.7, 16, 0, -1),
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextSize = 12,
                BackgroundColor3 = FromRGB(255, 255, 255)
            })

            if Player == LocalPlayer then
                PlayerStatus.Instance.TextColor3 = Library.Theme.Accent
                PlayerStatus.Instance.Text = "LocalPlayer"
                PlayerStatus:AddToTheme({TextColor3 = "Accent"})
            else
                PlayerStatus.Instance.TextColor3 = FromRGB(180, 180, 180)
                PlayerStatus.Instance.Text = "Neutral"
            end

            Instances:Create("Frame", {
                Parent = PlayerStatus.Instance,
                AnchorPoint = Vector2New(0, 0.5),
                Name = "\0",
                Position = UDim2New(1, 0, 0.5, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(0, 1, 1, -10),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(0, 0, 0)
            }):AddToTheme({BackgroundColor3 = "Outline"})

            Instances:Create("Frame", {
                Parent = PlayerButton.Instance,
                AnchorPoint = Vector2New(0, 1),
                Name = "\0",
                Position = UDim2New(0, 0, 1, 0),
                BorderColor3 = FromRGB(0, 0, 0),
                Size = UDim2New(1, 0, 0, 1),
                BorderSizePixel = 0,
                BackgroundColor3 = FromRGB(0, 0, 0)
            }):AddToTheme({BackgroundColor3 = "Outline"})

            local PlayerData = {
                Name = Player.Name,
                Selected = false,
                PlayerButton = PlayerButton,
                PlayerName = PlayerName,
                PlayerTeam = PlayerTeam,
                PlayerStatus = PlayerStatus,
                PlayerBackground = PlayerBackground,
                Player = Player
            }

            function PlayerData:Toggle(Status)
                if Status == "Active" then
                    PlayerData.PlayerName:ChangeItemTheme({TextColor3 = "Accent"})
                    PlayerData.PlayerName:Tween(nil, {TextColor3 = Library.Theme.Accent})

                    PlayerData.PlayerBackground:Tween(nil, {BackgroundTransparency = 0})
                else
                    PlayerData.PlayerName:ChangeItemTheme({TextColor3 = "Text"})
                    PlayerData.PlayerName:Tween(nil, {TextColor3 = Library.Theme.Text})

                    PlayerData.PlayerBackground:Tween(nil, {BackgroundTransparency = 1})
                end
            end

            function PlayerData:Set()
                PlayerData.Selected = not PlayerData.Selected

                if PlayerData.Selected then
                    Playerlist.Player = PlayerData.Player

                    for Index, Value in Playerlist.Players do
                        Value.Selected = false
                        Value:Toggle("Inactive")
                    end

                    PlayerData:Toggle("Active")

                    local PlayerAvatar = Players:GetUserThumbnailAsync(Playerlist.Player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
                    Items["Avatar"].Instance.Image = PlayerAvatar
                    Items["Username"].Instance.Text = Playerlist.Player.DisplayName .. " (@" .. Playerlist.Player.Name .. ")"
                    Items["UserID"].Instance.Text = tostring(Playerlist.Player.UserId)
                else
                    Playerlist.Player = nil
                    PlayerData:Toggle("Inactive")
                    Items["Avatar"].Instance.Image = "rbxassetid://98200387761744"
                    Items["Username"].Instance.Text = "None"
                    Items["UserID"].Instance.Text = "None"
                end

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Playerlist.Player, PlayerData.PlayerStatus, PlayerData.PlayerTeam)
                end
            end

            PlayerData.PlayerButton:Connect("MouseButton1Down", function()
                PlayerData:Set()
            end)

            -- Aegis row look: bigger type, no black separator lines
            for _, Label in { PlayerName, PlayerTeam, PlayerStatus } do
                Label.Instance.TextSize = 13
                Label.Instance.Position = Label.Instance.Position + UDim2New(0, 6, 0, 1)
                for _, Child in Label.Instance:GetChildren() do
                    if Child:IsA("Frame") then Child.Visible = false end
                end
            end
            PlayerName.Instance.FontFace = Library.FontSemi
            for _, Child in PlayerButton.Instance:GetChildren() do
                if Child:IsA("Frame") and Child ~= PlayerBackground.Instance and Child.Size.Y.Offset == 1 then
                    Child.Visible = false
                end
            end

            Playerlist.Players[PlayerData.Name] = PlayerData
            return PlayerData
        end

        for Index, Value in Players:GetPlayers() do
            Playerlist:Add(Value)
        end

        Library:Connect(Players.PlayerRemoving, function(Player)
            if Playerlist.Players[Player.Name] then
                Playerlist:Remove(Player.Name)
            end
        end)

        Library:Connect(Players.PlayerAdded, function(Player)
            Playerlist:Add(Player)
        end)

        return Playerlist
    end

    Library.Sections.Toggle = function(self, Data)
        Data = Data or { }

        local Toggle = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Toggle",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Default = Data.Default or Data.default or false,
            Callback = Data.Callback or Data.callback or function() end,
            Risky = Data.Risky or Data.risky or false,
            Tooltip = Data.Tooltip or Data.tooltip or nil,

            Value = false,
            Count = 0
        }

        local NewToggle, Items = Components.Toggle({
            Name = Toggle.Name,
            Parent = Toggle.Section.Items["Content"],
            Risky = Toggle.Risky,
            Flag = Toggle.Flag,
            Default = Toggle.Default,
            Callback = Toggle.Callback,
            Tooltip = Toggle.Tooltip
        })

        function Toggle:Set(Value)
            NewToggle:Set(Value)
        end

        function Toggle:Get()
            return NewToggle:Get()
        end

        function Toggle:SetVisibility(Value)
            NewToggle:SetVisibility(Value)
        end

        function Toggle:Colorpicker(Data)
            Data = Data or { }

            local Colorpicker = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Colorpicker",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                Callback = Data.Callback or Data.callback or function() end,
                Alpha = Data.Alpha or Data.alpha or false,
                Count = Toggle.Count
            }

            Toggle.Count += 1
            Colorpicker.Count = Toggle.Count

            local NewColorpicker, ColorpickerItems = Components.Colorpicker({
                Name = Colorpicker.Name,
                Parent = Items["Toggle"],
                Flag = Colorpicker.Flag,
                Default = Colorpicker.Default,
                Callback = Colorpicker.Callback,
                Count = Colorpicker.Count,
                Alpha = Colorpicker.Alpha
            })

            function Colorpicker:Set(Value, Alpha)
                NewColorpicker:Set(Value, Alpha)
            end

            function Colorpicker:Get()
                return NewColorpicker:Get()
            end

            function Colorpicker:SetVisibility(Bool)
                NewColorpicker:SetVisibility(Bool)
            end

            return Colorpicker
        end

        function Toggle:Keybind(Data)
            Data = Data or { }

            local Keybind = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Keybind",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or "None",
                Mode = Data.Mode or Data.mode or "Toggle",
                Callback = Data.Callback or Data.callback or function() end,
                Tooltip = Data.Tooltip or Data.tooltip or nil,
                Count = Toggle.Count
            }

            local NewKeybind, KeybindItems = Components.Keybind({
                Name = Keybind.Name,
                Parent = Items["Toggle"],
                Flag = Keybind.Flag,
                Default = Keybind.Default,
                Tooltip = Keybind.Tooltip,
                Mode = Keybind.Mode,
                Callback = Keybind.Callback,
                Count = Keybind.Count
            })

            function Keybind:Set(Value)
                NewKeybind:Set(Value)
            end

            function Keybind:Get()
                return NewKeybind:Get()
            end

            function Keybind:SetVisibility(Bool)
                NewKeybind:SetVisibility(Bool)
            end

            return Keybind
        end

        return Toggle
    end

    Library.Sections.Button = function(self, Data)
        Data = Data or { }

        local Button = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Button",
            Callback = Data.Callback or Data.callback or function() end,
            Tooltip = Data.Tooltip or Data.tooltip or nil,
            Risky = Data.Risky or Data.risky or false
        }

        local NewButton, Items = Components.Button({
            Name = Button.Name,
            Parent = Button.Section.Items["Content"],
            Callback = Button.Callback,
            Tooltip = Button.Tooltip,
            Risky = Button.Risky
        })

        function Button:SetVisibility(Bool)
            NewButton:SetVisibility(Bool)
        end

        function Button:SubButton(Data)
            Data = Data or { }

            local SubButton = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Button",
                Callback = Data.Callback or Data.callback or function() end,
                Parent = Button.Section.Items["Content"],
                Tooltip = Data.Tooltip or Data.tooltip or nil,
                Risky = Data.Risky or Data.risky or false
            }

            local NewSubbutton, SubItems = NewButton:SubButton(SubButton)

            function SubButton:SetVisibility(Bool)
                NewSubbutton:SetVisibility(Bool)
            end

            return SubButton
        end

        return Button
    end

    Library.Sections.Slider = function(self, Data)
        Data = Data or { }

        local Slider = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Slider",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Min = Data.Min or Data.min or 0,
            Default = Data.Default or Data.default or 0,
            Max = Data.Max or Data.max or 100,
            Tooltip = Data.Tooltip or Data.tooltip or nil,
            Suffix = Data.Suffix or Data.suffix or "",
            Decimals = Data.Decimals or Data.decimals or 1,
            Callback = Data.Callback or Data.callback or function() end,
        }

        local NewSlider, Items = Components.Slider({
            Name = Slider.Name,
            Parent = Slider.Section.Items["Content"],
            Flag = Slider.Flag,
            Min = Slider.Min,
            Default = Slider.Default,
            Max = Slider.Max,
            Tooltip = Slider.Tooltip,
            Suffix = Slider.Suffix,
            Decimals = Slider.Decimals,
            Callback = Slider.Callback
        })

        function Slider:Set(Value)
            NewSlider:Set(Value)
        end

        function Slider:SetVisibility(Bool)
            NewSlider:SetVisibility(Bool)
        end

        return Slider
    end

    Library.Sections.Dropdown = function(self, Data)
        Data = Data or { }

        local Dropdown = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Dropdown",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Items = Data.Items or Data.items or { },
            Default = Data.Default or Data.default or nil,
            Callback = Data.Callback or Data.callback or function() end,
            Tooltip = Data.Tooltip or Data.tooltip or nil,
            MaxSize = Data.MaxSize or Data.maxsize or 190,
            Multi = Data.Multi or Data.PenetrationCost or false,
        }

        local NewDropdown, Items = Components.Dropdown({
            Name = Dropdown.Name,
            Parent = Dropdown.Section.Items["Content"],
            Flag = Dropdown.Flag,
            Items = Dropdown.Items,
            Tooltip = Dropdown.Tooltip,
            MaxSize = Dropdown.MaxSize,
            Default = Dropdown.Default,
            Callback = Dropdown.Callback,
            Multi = Dropdown.Multi
        })

        function Dropdown:Set(Value)
            NewDropdown:Set(Value)
        end

        function Dropdown:Get()
            return NewDropdown:Get()
        end

        function Dropdown:SetVisibility(Bool)
            NewDropdown:SetVisibility(Bool)
        end

        function Dropdown:Refresh(List)
            NewDropdown:Refresh(List)
        end

        function Dropdown:Remove(Option)
            NewDropdown:Remove(Option)
        end

        function Dropdown:Add(Option)
            NewDropdown:Add(Option)
        end

        return Dropdown
    end

    Library.Sections.Label = function(self, Data)
        Data = Data or { }

        local Label = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Text or "Label",
            Alignment = Data.Alignment or "Left",
            Tooltip = Data.Tooltip or nil,

            Count = 0
        }

        local Items = Components.Label({
            Text = Label.Name,
            Parent = Label.Section.Items["Content"],
            Alignment = Label.Alignment,
            Tooltip = Label.Tooltip
        })

        function Label:SetVisibility(Bool)
            Items["Label"].Instance.Visible = Bool
        end

        function Label:Colorpicker(Data)
            Data = Data or { }

            local Colorpicker = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Colorpicker",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                Callback = Data.Callback or Data.callback or function() end,
                Alpha = Data.Alpha or Data.alpha or false,
                Count = Label.Count
            }

            Label.Count += 1
            Colorpicker.Count = Label.Count

            local NewColorpicker, ColorpickerItems = Components.Colorpicker({
                Name = Colorpicker.Name,
                Parent = Items["Label"],
                Flag = Colorpicker.Flag,
                Default = Colorpicker.Default,
                Callback = Colorpicker.Callback,
                Count = Colorpicker.Count,
                Alpha = Colorpicker.Alpha
            })

            function Colorpicker:Set(Value, Alpha)
                NewColorpicker:Set(Value, Alpha)
            end

            function Colorpicker:Get()
                return NewColorpicker:Get()
            end

            function Colorpicker:SetVisibility(Bool)
                NewColorpicker:SetVisibility(Bool)
            end

            return Colorpicker
        end

        function Label:Keybind(Data)
            Data = Data or { }

            local Keybind = {
                Window = self.Window,
                Page = self.Page,
                Section = self,

                Name = Data.Name or Data.name or "Keybind",
                Flag = Data.Flag or Data.flag or Library:NextFlag(),
                Default = Data.Default or Data.default or "None",
                Mode = Data.Mode or Data.mode or "Toggle",
                Callback = Data.Callback or Data.callback or function() end,
                Count = Label.Count
            }

            local NewKeybind, KeybindItems = Components.Keybind({
                Name = Keybind.Name,
                Parent = Items["Label"],
                Flag = Keybind.Flag,
                Default = Keybind.Default,
                Mode = Keybind.Mode,
                Callback = Keybind.Callback,
                Count = Keybind.Count
            })

            function Keybind:Set(Value)
                NewKeybind:Set(Value)
            end

            function Keybind:Get()
                return NewKeybind:Get()
            end

            function Keybind:SetVisibility(Bool)
                NewKeybind:SetVisibility(Bool)
            end

            return Keybind
        end

        return Label
    end

    Library.Sections.Textbox = function(self, Data)
        Data = Data or { }

        local Textbox = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Textbox",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Default = Data.Default or Data.default or "",
            Tooltip = Data.Tooltip or Data.tooltip or nil,
            Placeholder = Data.Placeholder or Data.placeholder or "...",
            Callback = Data.Callback or Data.callback or function() end,
        }

        local NewTextbox, Items = Components.Textbox({
            Name = Textbox.Name,
            Parent = Textbox.Section.Items["Content"],
            Flag = Textbox.Flag,
            Tooltip = Textbox.Tooltip,
            Default = Textbox.Default,
            Placeholder = Textbox.Placeholder,
            Callback = Textbox.Callback
        })

        function Textbox:Set(Value)
            NewTextbox:Set(Value)
        end

        function Textbox:Get()
            return NewTextbox:Get()
        end

        function Textbox:SetVisibility(Bool)
            NewTextbox:SetVisibility(Bool)
        end

        return Textbox
    end

    Library.Sections.Listbox = function(self, Data)
        Data = Data or { }

        local Listbox = {
            Window = self.Window,
            Page = self.Page,
            Section = self,

            Name = Data.Name or Data.name or "Listbox",
            Flag = Data.Flag or Data.flag or Library:NextFlag(),
            Default = Data.Default or Data.default or { },
            Callback = Data.Callback or Data.callback or function() end,
            Multi = Data.Multi or Data.PenetrationCost or false,
            Items = Data.Items or Data.items or { },
            Size = Data.Size or Data.size or 175
        }

        local NewListbox, Items = Components.Listbox({
            Name = Listbox.Name,
            Parent = Listbox.Section.Items["Content"],
            Flag = Listbox.Flag,
            Default = Listbox.Default,
            Callback = Listbox.Callback,
            Multi = Listbox.Multi,
            Items = Listbox.Items,
            Size = Listbox.Size
        })

        function Listbox:Set(Option)
            NewListbox:Set(Option)
        end

        function Listbox:Get()
            return NewListbox:Get()
        end

        function Listbox:Add(Option)
            NewListbox:Add(Option)
        end

        function Listbox:Remove(Option)
            NewListbox:Remove(Option)
        end

        function Listbox:Refresh(List)
            NewListbox:Refresh(List)
        end

        function Listbox:SetVisibility(Bool)
            NewListbox:SetVisibility(Bool)
        end

        return Listbox
    end
end

getgenv().Library = Library
return Library
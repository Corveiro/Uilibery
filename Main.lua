local Players: Players = game:GetService("Players")
local TweenService: TweenService = game:GetService("TweenService")
local UserInputService: UserInputService = game:GetService("UserInputService")
local CoreGui: CoreGui = game:GetService("CoreGui")
local HttpService: HttpService = game:GetService("HttpService")

local NightZSettings = {
    -- Logo opcional (rbxassetid://...). Vazio = usa a inicial do título (preto/branco/cinza).
    Logo = "",
    Size = Vector2.new(960, 660),

    -- Tamanho da UI: Scale é o tamanho padrão (100%). O usuário muda manualmente com - / + ou arrastando o canto.
    Scale = 0.8,
    ZoomMin = 0.5,
    ZoomMax = 1.4,
    ZoomStep = 0.1,

    -- Quinas leves e consistentes (px): Window > Card > Control > Micro. Tudo 0 = totalmente quadrado.
    Radius = { Window = 8, Card = 6, Control = 4, Micro = 3 },

    -- Paleta: somente branco, preto e cinza, em cores sólidas (sem transparência).
    Accent = Color3.fromRGB(240, 240, 240),
    Black = Color3.fromRGB(12, 12, 12),
    Surface = Color3.fromRGB(20, 20, 20),
    Tint = Color3.fromRGB(26, 26, 26),
    Raised = Color3.fromRGB(32, 32, 32),
    Hover = Color3.fromRGB(40, 40, 40),
    Border = Color3.fromRGB(46, 46, 46),
    BorderStrong = Color3.fromRGB(74, 74, 74),
    Track = Color3.fromRGB(56, 56, 56),
    White = Color3.fromRGB(246, 246, 246),
    Soft = Color3.fromRGB(205, 205, 205),
    Muted = Color3.fromRGB(150, 150, 150),
    Faint = Color3.fromRGB(110, 110, 110),

    NoGethui = false,
    Folder = "NightZ",
    ToggleKey = Enum.KeyCode.RightControl,
    Icons = {
        ["swords"] = "rbxassetid://121269994906309",
        ["zap"] = "rbxassetid://92903770725027",
        ["eye"] = "rbxassetid://127610307163102",
        ["server"] = "rbxassetid://76014017390530",
        ["save"] = "rbxassetid://85647365869803",
        ["settings"] = "rbxassetid://137160583372151",
        ["message-circle"] = "rbxassetid://140396679292419",
        ["sliders-horizontal"] = "rbxassetid://106956847098135",
        ["crosshair"] = "rbxassetid://96540695322546",
        ["crown"] = "rbxassetid://115037727318634",
        ["globe"] = "rbxassetid://71756905856178",
        ["tag"] = "rbxassetid://92979743806353",
        ["arrow-left"] = "rbxassetid://107407814139868",
        ["chevron-right"] = "rbxassetid://122935920580153",
        ["user"] = "rbxassetid://111882894665866",
    },
    Fonts = {
        Heavy = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy),
        Bold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
        Medium = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
    },
    SlideTime = 1.05,
    SlideDrop = 34,
}

NightZSettings.Side = { X = 32, Y = 116, W = 212, H = 512, Gap = 16 }
NightZSettings.Side.ContentX = NightZSettings.Side.X + NightZSettings.Side.W + NightZSettings.Side.Gap
NightZSettings.Side.ContentW = NightZSettings.Size.X - NightZSettings.Side.ContentX - NightZSettings.Side.X
NightZSettings.TabDrop = 22

local NightZ = {}
local InstanceUtility = {}
local CardUtility = {}
local PageUtility = {}
local TabUtility = {}
local ControlUtility = {}
local SectionUtility = {}
local WindowUtility = {}
local SetupUtility = {}
local LanguageUtility = { Dropdowns = setmetatable({}, { __mode = "k" }) }
local ConfigUtility = {}
local SearchUtility = {}

InstanceUtility.Junk = function()
    local Chars = {}

    for index = 1, math.random(8, 14) do
        Chars[index] = string.char(if math.random() < 0.5 then math.random(65, 90) else math.random(97, 122))
    end

    return table.concat(Chars)
end

InstanceUtility.Create = function(ClassName: string, Properties: { [string]: any }, Parent: Instance?)
    local Object = Instance.new(ClassName)

    for Name, Value in pairs(Properties) do
        Object[Name] = Value
    end

    if not Properties.Name or ClassName == "ScreenGui" then
        Object.Name = InstanceUtility.Junk()
    end

    Object.Parent = Parent

    return Object
end

InstanceUtility.Tween = function(Object: Instance, Time: number, Goal: { [string]: any })
    TweenService:Create(Object, TweenInfo.new(Time, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), Goal):Play()
end

InstanceUtility.Slide = function(Object: Instance, Goal: { [string]: any })
    TweenService:Create(Object, TweenInfo.new(NightZSettings.SlideTime, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), Goal):Play()
end

InstanceUtility.Text = function(Parent: Instance, Text: string, Size: number, FontFace: Font, Color: Color3, Position: UDim2)
    return InstanceUtility.Create("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Position = Position,
        FontFace = FontFace,
        Text = Text,
        TextSize = Size,
        TextColor3 = Color,
        TextXAlignment = Enum.TextXAlignment.Left,
        RichText = true,
    }, Parent)
end

InstanceUtility.Icon = function(Parent: Instance, Name: string, Size: number, Position: UDim2, Color: Color3)
    return InstanceUtility.Create("ImageLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(Size, Size),
        Position = Position,
        Image = NightZSettings.Icons[Name] or "",
        ImageColor3 = Color,
    }, Parent)
end

-- Quinas leves e consistentes. Sem argumento usa o raio de "Card".
InstanceUtility.Corner = function(Parent: Instance, Radius: number?)
    local Value = Radius or NightZSettings.Radius.Card

    if Value <= 0 then return end

    return InstanceUtility.Create("UICorner", { CornerRadius = UDim.new(0, Value) }, Parent)
end

InstanceUtility.Border = function(Parent: Instance, Color: Color3?, Transparency: number?, Thickness: number?)
    return InstanceUtility.Create("UIStroke", {
        Color = Color or NightZSettings.Border,
        Transparency = Transparency or 0,
        Thickness = Thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, Parent)
end

InstanceUtility.Initial = function(Text: string)
    local ok, Char = pcall(function()
        return utf8.char(utf8.codepoint(Text, 1))
    end)

    return if ok then string.upper(Char) else "N"
end

InstanceUtility.Mark = function(Parent: Instance, Edge: number, Position: UDim2, Title: string)
    if NightZSettings.Logo ~= "" then
        return InstanceUtility.Create("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(Edge, Edge),
            Position = Position,
            Image = NightZSettings.Logo,
        }, Parent)
    end

    local Box = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(Edge, Edge),
        Position = Position,
        BackgroundColor3 = NightZSettings.Raised,
    }, Parent)

    InstanceUtility.Corner(Box, NightZSettings.Radius.Card)
    InstanceUtility.Border(Box, NightZSettings.Border)

    InstanceUtility.Create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        FontFace = NightZSettings.Fonts.Heavy,
        Text = InstanceUtility.Initial(Title),
        TextSize = math.floor(Edge * 0.5),
        TextColor3 = NightZSettings.White,
    }, Box)

    return Box
end

InstanceUtility.GetHost = function(NoGethui: boolean?)
    if not NoGethui and not NightZSettings.NoGethui and typeof(gethui) == "function" then
        local ok, Host = pcall(gethui)
        if ok and Host then return Host end
    end

    local ok = pcall(function()
        return CoreGui.Name
    end)
    if ok then return CoreGui end

    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

CardUtility.Create = function(Parent: Instance, Size: UDim2, Position: UDim2)
    local Card = InstanceUtility.Create("TextButton", {
        Size = Size,
        Position = Position,
        BackgroundColor3 = NightZSettings.Surface,
        AutoButtonColor = false,
        Text = "",
    }, Parent)

    InstanceUtility.Corner(Card)

    local Stroke = InstanceUtility.Border(Card, NightZSettings.Border)

    Card.MouseEnter:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.BorderStrong })
    end)

    Card.MouseLeave:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.Border })
    end)

    return Card
end

CardUtility.Tile = function(Card: Instance, Icon: string, Position: UDim2, Size: number?)
    local Edge = Size or 40
    local Glyph = math.floor(Edge * 0.5)
    local Inset = math.floor((Edge - Glyph) / 2)

    local Tile = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(Edge, Edge),
        Position = Position,
        BackgroundColor3 = NightZSettings.Raised,
    }, Card)

    InstanceUtility.Corner(Tile, NightZSettings.Radius.Control)
    InstanceUtility.Border(Tile, NightZSettings.Border)
    InstanceUtility.Icon(Tile, Icon, Glyph, UDim2.fromOffset(Inset, Inset), NightZSettings.White)

    return Tile
end

CardUtility.Panel = function(Parent: Instance, Size: UDim2, Position: UDim2)
    local Panel = InstanceUtility.Create("Frame", {
        Size = Size,
        Position = Position,
        BackgroundColor3 = NightZSettings.Surface,
    }, Parent)

    InstanceUtility.Corner(Panel)
    InstanceUtility.Border(Panel, NightZSettings.Border)

    return Panel
end

PageUtility.GetSlot = function(Name: string)
    if Name == "Home" then return 0 end
    if Name == "About" then return 2 end

    return 1
end

PageUtility.Create = function(Window: { [string]: any }, Name: string, Parent: Instance?)
    local Page = InstanceUtility.Create("Frame", {
        Name = Name,
        Size = UDim2.fromScale(1, 1),
        Position = Parent and UDim2.new() or UDim2.fromScale(PageUtility.GetSlot(Name), 0),
        BackgroundTransparency = 1,
    }, Parent or Window.Layout)

    Window.Pages[Name] = Page

    return Page
end

PageUtility.Show = function(Window: { [string]: any }, Name: string)
    if Name == "Page" then
        if Window.TabByPage[Window.Current] then return end

        local First = Window.Tabs[1]

        if First then
            Name = First.PageName
        end
    end

    if Window.Current == Name then return end

    local Tab = Window.TabByPage[Name]
    local OldTab = Window.TabByPage[Window.Current]
    local Section = Tab and "Page" or Name
    local OldSection = OldTab and "Page" or Window.Current
    local Slot = PageUtility.GetSlot(Section)

    Window.Current = Name

    if Tab then
        for _, Other in ipairs(Window.Tabs) do
            Other.Page.Visible = Other == Tab
        end

        Tab.Page.Position = UDim2.fromOffset(0, NightZSettings.TabDrop)
        InstanceUtility.Tween(Tab.Page, 0.45, { Position = UDim2.new() })
    end

    if Section ~= OldSection then
        local New = Window.Pages[Section]
        local Old = Window.Pages[OldSection]

        New.Position = UDim2.new(Slot, 0, 0, NightZSettings.SlideDrop)
        InstanceUtility.Slide(New, { Position = UDim2.fromScale(Slot, 0) })
        InstanceUtility.Slide(Old, { Position = UDim2.new(PageUtility.GetSlot(OldSection), 0, 0, NightZSettings.SlideDrop) })
        InstanceUtility.Slide(Window.Layout, { Position = UDim2.fromScale(-Slot, 0) })
    end

    for Key, Button in pairs(Window.NavButtons) do
        InstanceUtility.Tween(Button, 0.3, { TextColor3 = Key == Section and NightZSettings.Black or NightZSettings.Muted })
    end

    TabUtility.Mark(Window, Tab)
    WindowUtility.MovePill(Window, Section)
end

PageUtility.BuildHome = function(Window: { [string]: any })
    local Page = PageUtility.Create(Window, "Home")
    local Fonts = NightZSettings.Fonts

    InstanceUtility.Text(Page, "WELCOME TO", 12, Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(46, 228))

    local Row = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(40, 248),
        AutomaticSize = Enum.AutomaticSize.XY,
    }, Page)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder }, Row)
    InstanceUtility.Text(Row, "NIGHT", 64, Fonts.Heavy, NightZSettings.White, UDim2.new()).LayoutOrder = 1
    InstanceUtility.Text(Row, "Z", 64, Fonts.Heavy, NightZSettings.White, UDim2.new()).LayoutOrder = 2
    InstanceUtility.Text(Row, "SERIES", 64, Fonts.Heavy, NightZSettings.White, UDim2.new()).LayoutOrder = 3

    InstanceUtility.Text(Page, '<font color="#F6F6F6">BEST</font>  ROBLOX SCRIPT IN  <font color="#F6F6F6">2026</font>', 15, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(46, 334))
end

SearchUtility.GetPath = function(Holder: { [string]: any })
    local Path = {}
    local Node = Holder

    while Node do
        local Label = Node.Title or (Node.Pill and Node.Pill.Text) or (Node.PageName and Node.Name)

        if Label then
            table.insert(Path, 1, Label)
        end

        Node = Node.Parent
    end

    return table.concat(Path, "  >  ")
end

SearchUtility.Go = function(Window: { [string]: any }, Entry: { [string]: any })
    local Node = Entry.Holder
    local SubTab = nil

    while Node and not Node.PageName do
        if Node.Pill then
            SubTab = Node
        end

        Node = Node.Parent
    end

    if not Node then return end

    Window.SearchBox.Text = ""
    PageUtility.Show(Window, Node.PageName)

    if SubTab then
        TabUtility.Select(Node, SubTab)
    end

    task.delay(0.5, function()
        local Container = SubTab and SubTab.Container or Node.Container
        local y = (Entry.Row.AbsolutePosition.Y - Container.AbsolutePosition.Y) / Window.Scale.Scale

        Container.CanvasPosition = Vector2.new(0, math.max(0, Container.CanvasPosition.Y + y - 90))

        local Row = Entry.Row
        local Color = Row.BackgroundColor3
        local Alpha = Row.BackgroundTransparency

        Row.BackgroundColor3 = NightZSettings.Accent
        Row.BackgroundTransparency = 0.8
        InstanceUtility.Tween(Row, 1.6, { BackgroundTransparency = Alpha, BackgroundColor3 = Color })
    end)
end

SearchUtility.Match = function(Entry: { [string]: any }, Query: string)
    local Title = Entry.Row:FindFirstChild("Title")
    local Text = string.lower((Title and Title.Text or "") .. " " .. Entry.Name .. " " .. Entry.Desc .. " " .. SearchUtility.GetPath(Entry.Holder))

    return string.find(Text, Query, 1, true) ~= nil
end

SearchUtility.AddResult = function(Window: { [string]: any }, Entry: { [string]: any }, Order: number)
    local Title = Entry.Row:FindFirstChild("Title")

    local Result = InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, -8, 0, 54),
        BackgroundColor3 = NightZSettings.Raised,
        AutoButtonColor = false,
        Text = "",
        LayoutOrder = Order,
    }, Window.Results)

    InstanceUtility.Corner(Result, NightZSettings.Radius.Control)
    InstanceUtility.Border(Result, NightZSettings.Border)
    InstanceUtility.Text(Result, Title and Title.Text or "", 14, NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(16, 10))
    InstanceUtility.Text(Result, SearchUtility.GetPath(Entry.Holder), 11, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(16, 30))
    InstanceUtility.Icon(Result, "chevron-right", 16, UDim2.new(1, -32, 0.5, -8), NightZSettings.Muted)

    Result.MouseEnter:Connect(function()
        InstanceUtility.Tween(Result, 0.2, { BackgroundColor3 = NightZSettings.Hover })
    end)

    Result.MouseLeave:Connect(function()
        InstanceUtility.Tween(Result, 0.2, { BackgroundColor3 = NightZSettings.Raised })
    end)

    Result.MouseButton1Click:Connect(function()
        SearchUtility.Go(Window, Entry)
    end)
end

SearchUtility.Refresh = function(Window: { [string]: any })
    local Query = string.lower(Window.SearchBox.Text)

    for _, Child in ipairs(Window.Results:GetChildren()) do
        if Child:IsA("GuiObject") then
            Child:Destroy()
        end
    end

    Window.ResultsPanel.Visible = Query ~= ""

    if Query == "" then return end

    local found = 0

    for _, Entry in ipairs(Window.Index) do
        if found < 40 and Entry.Row.Parent and SearchUtility.Match(Entry, Query) then
            found += 1
            SearchUtility.AddResult(Window, Entry, found)
        end
    end

    if found == 0 then
        local Empty = InstanceUtility.Text(Window.Results, "No results found", 14, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.new())
        Empty.LayoutOrder = 1
    end
end

SearchUtility.Build = function(Window: { [string]: any }, Sidebar: Instance)
    Window.SearchBox = InstanceUtility.Create("TextBox", {
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.new(1, -24, 0, 36),
        BackgroundColor3 = NightZSettings.Raised,
        FontFace = NightZSettings.Fonts.Medium,
        PlaceholderText = "Search features",
        PlaceholderColor3 = NightZSettings.Faint,
        Text = "",
        TextSize = 13,
        TextColor3 = NightZSettings.White,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
    }, Sidebar)

    InstanceUtility.Corner(Window.SearchBox, NightZSettings.Radius.Control)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 36), PaddingRight = UDim.new(0, 12) }, Window.SearchBox)

    local Stroke = InstanceUtility.Border(Window.SearchBox, NightZSettings.Border)

    InstanceUtility.Icon(Window.SearchBox, "eye", 16, UDim2.new(0, -26, 0.5, -8), NightZSettings.Muted)

    Window.SearchBox.Focused:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.BorderStrong })
    end)

    Window.SearchBox.FocusLost:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.Border })
    end)

    Window.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        SearchUtility.Refresh(Window)
    end)
end

SearchUtility.BuildResults = function(Window: { [string]: any }, Page: Instance)
    local Side = NightZSettings.Side

    Window.ResultsPanel = CardUtility.Panel(Page, UDim2.fromOffset(Side.ContentW, Side.H), UDim2.fromOffset(Side.ContentX, Side.Y))
    Window.ResultsPanel.ZIndex = 3
    Window.ResultsPanel.Visible = false

    InstanceUtility.Text(Window.ResultsPanel, "RESULTS", 11, NightZSettings.Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(22, 18))

    Window.Results = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, 46),
        Size = UDim2.new(1, -24, 1, -58),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = NightZSettings.Muted,
    }, Window.ResultsPanel)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, Window.Results)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12) }, Window.Results)
end

PageUtility.BuildPage = function(Window: { [string]: any })
    local Page = PageUtility.Create(Window, "Page")
    local Side = NightZSettings.Side
    local Fonts = NightZSettings.Fonts

    Window.Sidebar = CardUtility.Panel(Page, UDim2.fromOffset(Side.W, Side.H), UDim2.fromOffset(Side.X, Side.Y))

    SearchUtility.Build(Window, Window.Sidebar)

    InstanceUtility.Text(Window.Sidebar, "TABS", 11, Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(20, 64))

    Window.TabList = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 88),
        Size = UDim2.fromOffset(Side.W - 16, Side.H - 98),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = NightZSettings.Muted,
        ScrollBarImageTransparency = 0.4,
    }, Window.Sidebar)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, Window.TabList)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 4) }, Window.TabList)

    Window.Content = InstanceUtility.Create("Frame", {
        Position = UDim2.fromOffset(Side.ContentX, Side.Y),
        Size = UDim2.fromOffset(Side.ContentW, Side.H),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, Page)

    SearchUtility.BuildResults(Window, Page)
end

PageUtility.AddInfo = function(Parent: Instance, x: number, y: number, Icon: string, Label: string, Value: string)
    local Card = CardUtility.Panel(Parent, UDim2.fromOffset(440, 88), UDim2.fromOffset(x, y))

    CardUtility.Tile(Card, Icon, UDim2.fromOffset(24, 22), 44)
    InstanceUtility.Text(Card, Label, 11, NightZSettings.Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(84, 26))

    local Text = InstanceUtility.Text(Card, Value, 16, NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(84, 44))
    Text.AutomaticSize = Enum.AutomaticSize.None
    Text.Size = UDim2.new(1, -108, 0, 20)
    Text.TextTruncate = Enum.TextTruncate.AtEnd

    return Card
end

PageUtility.BuildAbout = function(Window: { [string]: any }, Config: { [string]: any })
    local Page = PageUtility.Create(Window, "About")
    local Fonts = NightZSettings.Fonts
    local Subscription = Config.Subscription or {}
    local now = os.time()
    local started = Subscription.Started or now
    local expires = Subscription.Expires or now
    local left = math.max(0, math.ceil((expires - now) / 86400))
    local used = math.clamp((now - started) / math.max(1, expires - started), 0, 1)

    local Left = NightZSettings.Side.X
    local Right = Left + 440 + 16
    local Top = NightZSettings.Side.Y

    -- Owner
    local Owner = CardUtility.Panel(Page, UDim2.fromOffset(440, 176), UDim2.fromOffset(Left, Top))

    InstanceUtility.Text(Owner, "OWNER", 11, Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(24, 24))

    local Head = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(24, 44),
        AutomaticSize = Enum.AutomaticSize.XY,
    }, Owner)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, Head)

    local OwnerLabel = InstanceUtility.Text(Head, Config.Owner or "Night", 36, Fonts.Heavy, NightZSettings.White, UDim2.new())
    OwnerLabel.LayoutOrder = 1

    local Version = InstanceUtility.Create("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        BackgroundColor3 = NightZSettings.Raised,
        FontFace = Fonts.Bold,
        Text = Config.Version or "",
        TextSize = 12,
        TextColor3 = NightZSettings.Soft,
        LayoutOrder = 2,
    }, Head)

    InstanceUtility.Corner(Version, NightZSettings.Radius.Control)
    InstanceUtility.Border(Version, NightZSettings.Border)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Version)

    Version.Visible = Version.Text ~= ""

    local FitOwner = function()
        local Params = Instance.new("GetTextBoundsParams")
        Params.Text = OwnerLabel.Text
        Params.Font = Fonts.Heavy
        Params.Size = 36
        Params.Width = math.huge

        local ok, Bounds = pcall(game:GetService("TextService").GetTextBoundsAsync, game:GetService("TextService"), Params)
        local room = 392 - (if Version.Text ~= "" then #Version.Text * 8 + 40 else 0)
        if not ok then return end

        OwnerLabel.TextSize = if Bounds.X <= room then 36 else math.max(18, math.floor(36 * room / Bounds.X))
    end

    task.spawn(FitOwner)
    OwnerLabel:GetPropertyChangedSignal("Text"):Connect(function()
        task.spawn(FitOwner)
    end)

    local About = InstanceUtility.Text(Owner, Config.About or "", 13, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(24, 100))
    About.AutomaticSize = Enum.AutomaticSize.Y
    About.Size = UDim2.new(1, -48, 0, 0)
    About.TextWrapped = true
    About.TextYAlignment = Enum.TextYAlignment.Top

    -- Subscription
    local Card = CardUtility.Panel(Page, UDim2.fromOffset(440, 176), UDim2.fromOffset(Right, Top))

    CardUtility.Tile(Card, "crown", UDim2.fromOffset(24, 24), 44)
    InstanceUtility.Text(Card, "SUBSCRIPTION", 11, Fonts.Bold, NightZSettings.Muted, UDim2.fromOffset(84, 28))
    InstanceUtility.Text(Card, Subscription.Plan or "Free", 18, Fonts.Bold, NightZSettings.White, UDim2.fromOffset(84, 45))

    local Badge = InstanceUtility.Create("TextLabel", {
        Size = UDim2.fromOffset(76, 24),
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -24, 0, 34),
        BackgroundColor3 = NightZSettings.Accent,
        FontFace = Fonts.Bold,
        Text = Subscription.Status or "ACTIVE",
        TextSize = 11,
        TextColor3 = NightZSettings.Black,
    }, Card)

    InstanceUtility.Corner(Badge, NightZSettings.Radius.Control)

    InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -48, 0, 1),
        Position = UDim2.fromOffset(24, 88),
        BackgroundColor3 = NightZSettings.Border,
        BorderSizePixel = 0,
    }, Card)

    InstanceUtility.Text(Card, "Expires in " .. left .. " days", 13, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(24, 108))

    local Date = InstanceUtility.Text(Card, os.date("%d %b %Y", expires), 13, Fonts.Bold, NightZSettings.Soft, UDim2.new(1, -24, 0, 108))
    Date.AnchorPoint = Vector2.new(1, 0)

    local Track = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -48, 0, 4),
        Position = UDim2.fromOffset(24, 140),
        BackgroundColor3 = NightZSettings.Track,
        BorderSizePixel = 0,
    }, Card)

    InstanceUtility.Corner(Track, NightZSettings.Radius.Micro)

    local Fill = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(used, 1),
        BackgroundColor3 = NightZSettings.Accent,
        BorderSizePixel = 0,
    }, Track)

    InstanceUtility.Corner(Fill, NightZSettings.Radius.Micro)

    -- Links
    local Row = Top + 176 + 16

    PageUtility.AddInfo(Page, Left, Row, "message-circle", "DISCORD", Config.Discord or "")
    PageUtility.AddInfo(Page, Right, Row, "globe", "WEBSITE", Config.Website or "")
end

SectionUtility.GetColumns = function(Tab: { [string]: any })
    if Tab.Columns then return Tab.Columns end

    local Column = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, Tab.Container)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 14), SortOrder = Enum.SortOrder.LayoutOrder }, Column)

    Tab.Columns = { Column }

    return Tab.Columns
end

SectionUtility.AddSection = function(Tab: { [string]: any }, Config: { [string]: any })
    local Columns = SectionUtility.GetColumns(Tab)
    local Fonts = NightZSettings.Fonts

    Tab.SectionCount = (Tab.SectionCount or 0) + 1

    local Card = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = NightZSettings.Surface,
        LayoutOrder = Tab.SectionCount,
    }, Columns[1])

    InstanceUtility.Corner(Card)
    InstanceUtility.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Card)
    InstanceUtility.Create("UIPadding", { PaddingBottom = UDim.new(0, 4) }, Card)
    InstanceUtility.Border(Card, NightZSettings.Border)

    local Head = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 64),
        BackgroundTransparency = 1,
    }, Card)

    CardUtility.Tile(Head, Config.Icon or "settings", UDim2.fromOffset(20, 14), 36)

    local hasDesc = (Config.Desc or "") ~= ""

    InstanceUtility.Text(Head, Config.Name, 15, Fonts.Bold, NightZSettings.White, UDim2.fromOffset(68, hasDesc and 15 or 24))

    if hasDesc then
        local Desc = InstanceUtility.Text(Head, Config.Desc, 12, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(68, 35))
        Desc.AutomaticSize = Enum.AutomaticSize.None
        Desc.Size = UDim2.new(1, -90, 0, 14)
        Desc.TextTruncate = Enum.TextTruncate.AtEnd
    end

    InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.fromOffset(0, 63),
        BackgroundColor3 = NightZSettings.Border,
        BorderSizePixel = 0,
    }, Head)

    local Body = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
    }, Card)

    InstanceUtility.Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, Body)

    return {
        Window = Tab.Window,
        Parent = Tab,
        Title = Config.Name,
        Container = Body,
        Compact = true,
        AddToggle = ControlUtility.AddToggle,
        AddButton = ControlUtility.AddButton,
        AddSlider = ControlUtility.AddSlider,
        AddDropdown = ControlUtility.AddDropdown,
        AddInput = ControlUtility.AddInput,
        AddColor = ControlUtility.AddColor,
        AddKeybind = ControlUtility.AddKeybind,
        AddLabel = ControlUtility.AddLabel,
    }
end

ControlUtility.Row = function(Tab: { [string]: any }, Name: string, Desc: string?)
    local Compact = Tab.Compact == true
    local Size = Compact and 14 or 15
    local h = (Compact and 48 or 60) + (Desc and 16 or 0)
    local y = math.floor((h - (Desc and Size + 17 or Size)) / 2)

    local Row = InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, h),
        BackgroundColor3 = NightZSettings.Surface,
        BackgroundTransparency = Compact and 1 or 0,
        AutoButtonColor = false,
        Text = "",
    }, Tab.Container)

    if Compact then
        Tab.RowCount = (Tab.RowCount or 0) + 1

        if Tab.RowCount > 1 then
            InstanceUtility.Create("Frame", {
                Size = UDim2.new(1, -40, 0, 1),
                Position = UDim2.fromOffset(20, 0),
                BackgroundColor3 = NightZSettings.Border,
                BorderSizePixel = 0,
            }, Row)
        end
    else
        InstanceUtility.Corner(Row)
        InstanceUtility.Border(Row, NightZSettings.Border)
    end

    local Title = InstanceUtility.Text(Row, Name, Size, Compact and NightZSettings.Fonts.Medium or NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(20, y))
    Title.Name = "Title"

    if Desc then
        InstanceUtility.Text(Row, Desc, 12, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(20, y + Size + 5))
    end

    if Tab.Window then
        table.insert(Tab.Window.Index, { Row = Row, Name = Name, Desc = Desc or "", Holder = Tab })
    end

    return Row
end

ControlUtility.Register = function(Tab: { [string]: any }, Config: { [string]: any }, Control: { [string]: any })
    Control.SetName = function(Text: string)
        Control.Row.Title.Text = Text
    end

    if not Config.Flag then return end

    Control.Default = Config.Default
    Tab.Window.Flags[Config.Flag] = Control
end

-- Destaque sólido ao passar o mouse (só em linhas sem botões filhos, para não piscar).
ControlUtility.Hover = function(Row: GuiButton, Compact: boolean)
    Row.MouseEnter:Connect(function()
        InstanceUtility.Tween(Row, 0.2, { BackgroundColor3 = NightZSettings.Tint, BackgroundTransparency = 0 })
    end)

    Row.MouseLeave:Connect(function()
        InstanceUtility.Tween(Row, 0.2, { BackgroundColor3 = NightZSettings.Surface, BackgroundTransparency = Compact and 1 or 0 })
    end)
end

ControlUtility.AddToggle = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Toggle = { Value = Config.Default == true }

    ControlUtility.Hover(Row, Tab.Compact == true)

    local Track = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -62, 0.5, -11),
        BackgroundColor3 = NightZSettings.Track,
    }, Row)

    InstanceUtility.Corner(Track, NightZSettings.Radius.Control)

    local Knob = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = NightZSettings.Muted,
    }, Track)

    InstanceUtility.Corner(Knob, NightZSettings.Radius.Micro)

    Toggle.Set = function(Value: boolean)
        Toggle.Value = Value

        InstanceUtility.Tween(Track, 0.2, { BackgroundColor3 = Value and NightZSettings.Accent or NightZSettings.Track })
        InstanceUtility.Tween(Knob, 0.2, {
            Position = UDim2.fromOffset(Value and 23 or 3, 3),
            BackgroundColor3 = Value and NightZSettings.Black or NightZSettings.Muted,
        })

        if Config.Callback then
            task.spawn(Config.Callback, Value)
        end
    end

    Row.MouseButton1Click:Connect(function()
        Toggle.Set(not Toggle.Value)
    end)

    if Toggle.Value then
        Toggle.Set(true)
    end

    Toggle.Row = Row
    ControlUtility.Register(Tab, Config, Toggle)

    return Toggle
end

ControlUtility.AddButton = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)

    ControlUtility.Hover(Row, Tab.Compact == true)
    InstanceUtility.Icon(Row, "chevron-right", 16, UDim2.new(1, -36, 0.5, -8), NightZSettings.Muted)

    Row.MouseButton1Click:Connect(function()
        if not Config.Callback then return end

        task.spawn(Config.Callback)
    end)

    return Row
end

ControlUtility.GetAlpha = function(Target: GuiObject, Position: Vector3)
    local x = (Position.X - Target.AbsolutePosition.X) / Target.AbsoluteSize.X
    local y = (Position.Y - Target.AbsolutePosition.Y) / Target.AbsoluteSize.Y

    return math.clamp(x, 0, 1), math.clamp(y, 0, 1)
end

ControlUtility.IsPress = function(Input: InputObject)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 then return true end
    if Input.UserInputType == Enum.UserInputType.Touch then return true end
end

ControlUtility.IsMove = function(Input: InputObject)
    if Input.UserInputType == Enum.UserInputType.MouseMovement then return true end
    if Input.UserInputType == Enum.UserInputType.Touch then return true end
end

ControlUtility.Drag = function(Target: GuiObject, Move: (number, number) -> ())
    Target.Active = true

    Target.InputBegan:Connect(function(Input: InputObject)
        if not ControlUtility.IsPress(Input) then return end

        local Changed
        local Ended

        Move(ControlUtility.GetAlpha(Target, Input.Position))

        Changed = UserInputService.InputChanged:Connect(function(Other: InputObject)
            if not ControlUtility.IsMove(Other) then return end

            Move(ControlUtility.GetAlpha(Target, Other.Position))
        end)

        Ended = UserInputService.InputEnded:Connect(function(Other: InputObject)
            if not ControlUtility.IsPress(Other) then return end

            Changed:Disconnect()
            Ended:Disconnect()
        end)
    end)
end

ControlUtility.Head = function(Row: Instance, Height: number)
    return InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, 0, 0, Height),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
    }, Row)
end

ControlUtility.AddSlider = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Min = Config.Min or 0
    local Max = Config.Max or 100
    local Step = Config.Step or 1
    local Slider = { Value = Min }
    local top = Row.Size.Y.Offset

    Row.Size = UDim2.new(1, 0, 0, top + 14)

    local Label = InstanceUtility.Text(Row, "", 13, NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.new(1, -20, 0, top / 2 - 7))
    Label.AnchorPoint = Vector2.new(1, 0)

    local Bar = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -40, 0, 18),
        Position = UDim2.fromOffset(20, top - 6),
        BackgroundTransparency = 1,
    }, Row)

    local Track = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0.5, -2),
        BackgroundColor3 = NightZSettings.Track,
        BorderSizePixel = 0,
    }, Bar)

    InstanceUtility.Corner(Track, NightZSettings.Radius.Micro)

    local Fill = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = NightZSettings.Accent,
        BorderSizePixel = 0,
    }, Track)

    InstanceUtility.Corner(Fill, NightZSettings.Radius.Micro)

    local Knob = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(0, -7, 0.5, -7),
        BackgroundColor3 = NightZSettings.White,
    }, Track)

    InstanceUtility.Corner(Knob, NightZSettings.Radius.Micro)

    Slider.Set = function(Value: number)
        local v = math.clamp(Min + math.floor((Value - Min) / Step + 0.5) * Step, Min, Max)
        local alpha = (v - Min) / (Max - Min)

        Label.Text = string.format("%." .. (Config.Decimals or 0) .. "f", v) .. (Config.Suffix or "")
        InstanceUtility.Tween(Fill, 0.15, { Size = UDim2.fromScale(alpha, 1) })
        InstanceUtility.Tween(Knob, 0.15, { Position = UDim2.new(alpha, -7, 0.5, -7) })

        if v == Slider.Value then return end

        Slider.Value = v

        if Config.Callback then
            task.spawn(Config.Callback, v)
        end
    end

    ControlUtility.Drag(Bar, function(x: number)
        Slider.Set(Min + (Max - Min) * x)
    end)

    Slider.Set(Config.Default or Min)

    Slider.Row = Row
    ControlUtility.Register(Tab, Config, Slider)

    return Slider
end

ControlUtility.GetChoice = function(Dropdown: { [string]: any }, Values: { string })
    if not Dropdown.Multi then return Dropdown.Value or "None" end

    local out = {}

    for _, Name in ipairs(Values) do
        if Dropdown.Picked[Name] then
            table.insert(out, Name)
        end
    end

    if #out == 0 then return "None" end

    return table.concat(out, ", ")
end

ControlUtility.AddDropdown = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Values = Config.Values or {}
    local Dropdown = { Value = Config.Default, Multi = Config.Multi == true, Open = false, Options = {} }
    local top = Row.Size.Y.Offset

    if Dropdown.Multi then
        Dropdown.Value = {}
    end

    Row.ClipsDescendants = true

    local Label = InstanceUtility.Text(Row, "", 13, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.new(1, -44, 0, top / 2 - 7))
    Label.AnchorPoint = Vector2.new(1, 0)
    Label.AutomaticSize = Enum.AutomaticSize.None
    Label.Size = UDim2.fromOffset(170, 16)
    Label.TextXAlignment = Enum.TextXAlignment.Right
    Label.TextTruncate = Enum.TextTruncate.AtEnd

    local Arrow = InstanceUtility.Icon(Row, "chevron-right", 16, UDim2.new(1, -36, 0, top / 2 - 8), NightZSettings.Muted)
    Arrow.Rotation = 90

    local List = InstanceUtility.Create("ScrollingFrame", {
        Size = UDim2.new(1, -24, 0, math.min(#Values, 6) * 36),
        CanvasSize = UDim2.fromOffset(0, #Values * 36),
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = NightZSettings.Muted,
        Position = UDim2.fromOffset(12, top),
        BackgroundTransparency = 1,
    }, Row)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, List)

    Dropdown.Refresh = function()
        Label:SetAttribute("En", nil)
        Label.Text = LanguageUtility.Say(ControlUtility.GetChoice(Dropdown, Values))
        LanguageUtility.Dropdowns[Dropdown] = true

        for Name, Option in pairs(Dropdown.Options) do
            local on = Dropdown.Multi and Dropdown.Picked[Name] or Dropdown.Value == Name

            InstanceUtility.Tween(Option, 0.2, { BackgroundTransparency = on and 0 or 1, TextColor3 = on and NightZSettings.White or NightZSettings.Muted })
        end
    end

    Dropdown.Toggle = function(Open: boolean)
        Dropdown.Open = Open

        InstanceUtility.Tween(Row, 0.4, { Size = UDim2.new(1, 0, 0, Open and top + math.min(#Values, 6) * 36 + 8 or top) })
        InstanceUtility.Tween(Arrow, 0.4, { Rotation = Open and 270 or 90 })
    end

    Dropdown.Set = function(Value: any)
        if Dropdown.Multi then
            local picked, list = {}, {}

            for Key, On in pairs(type(Value) == "table" and Value or {}) do
                picked[if type(Key) == "number" then On else Key] = true
            end

            for _, Name in ipairs(Values) do
                if picked[Name] then
                    table.insert(list, Name)
                end
            end

            for Name in pairs(picked) do
                if not table.find(list, Name) then
                    table.insert(list, Name)
                end
            end

            Dropdown.Picked, Value = picked, list
        end

        Dropdown.Value = Value
        Dropdown.Refresh()

        if Config.Callback then
            task.spawn(Config.Callback, Value)
        end
    end

    Dropdown.Pick = function(Name: string)
        if not Dropdown.Multi then
            Dropdown.Toggle(false)
            Dropdown.Set(Name)

            return
        end

        Dropdown.Picked[Name] = not Dropdown.Picked[Name] or nil
        Dropdown.Set(Dropdown.Picked)
    end

    Dropdown.AddOption = function(Order: number, Name: string)
        local Option = InstanceUtility.Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = NightZSettings.Hover,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            FontFace = NightZSettings.Fonts.Medium,
            Text = Name,
            TextSize = 14,
            TextColor3 = NightZSettings.Muted,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = Order,
        }, List)

        InstanceUtility.Corner(Option, NightZSettings.Radius.Control)
        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 12) }, Option)

        Option.MouseButton1Click:Connect(function()
            Dropdown.Pick(Name)
        end)

        Dropdown.Options[Name] = Option
    end

    Dropdown.SetValues = function(New: { string })
        for _, Option in pairs(Dropdown.Options) do
            Option:Destroy()
        end

        Values = New
        Dropdown.Options = {}
        List.Size = UDim2.new(1, -24, 0, math.min(#Values, 6) * 36)
        List.CanvasSize = UDim2.fromOffset(0, #Values * 36)

        for Order, Name in ipairs(Values) do
            Dropdown.AddOption(Order, Name)
        end

        Dropdown.Toggle(Dropdown.Open)
        Dropdown.Refresh()
    end

    for Order, Name in ipairs(Values) do
        Dropdown.AddOption(Order, Name)
    end

    ControlUtility.Head(Row, top).MouseButton1Click:Connect(function()
        Dropdown.Toggle(not Dropdown.Open)
    end)

    if Dropdown.Multi then
        Dropdown.Picked = {}
        Dropdown.Value = {}

        for _, Name in ipairs(Config.Default or {}) do
            Dropdown.Picked[Name] = true
            table.insert(Dropdown.Value, Name)
        end
    end

    Dropdown.Refresh()

    Dropdown.Row = Row
    ControlUtility.Register(Tab, Config, Dropdown)

    return Dropdown
end

ControlUtility.AddInput = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Input = { Value = Config.Default or "" }

    local Box = InstanceUtility.Create("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -20, 0.5, 0),
        Size = UDim2.fromOffset(170, 30),
        BackgroundColor3 = NightZSettings.Raised,
        FontFace = NightZSettings.Fonts.Medium,
        Text = Input.Value,
        PlaceholderText = Config.Placeholder or "Type here",
        PlaceholderColor3 = NightZSettings.Faint,
        TextSize = 13,
        TextColor3 = NightZSettings.White,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
    }, Row)

    InstanceUtility.Corner(Box, NightZSettings.Radius.Control)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Box)

    local Stroke = InstanceUtility.Border(Box, NightZSettings.Border)

    Input.Set = function(Value: string)
        Input.Value = Value
        Box.Text = Value

        if Config.Callback then
            task.spawn(Config.Callback, Config.Numeric and tonumber(Value) or Value)
        end
    end

    Input.SetPlaceholder = function(Text: string)
        Box.PlaceholderText = Text
    end

    Box.Focused:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.Soft })
    end)

    Box.FocusLost:Connect(function()
        InstanceUtility.Tween(Stroke, 0.2, { Color = NightZSettings.Border })

        if Config.Numeric and not tonumber(Box.Text) then
            Box.Text = Input.Value

            return
        end

        Input.Set(Box.Text)
    end)

    Row.MouseButton1Click:Connect(function()
        Box:CaptureFocus()
    end)

    Input.Row = Row
    ControlUtility.Register(Tab, Config, Input)

    return Input
end

ControlUtility.AddColor = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Picker = { Value = Config.Default or NightZSettings.Accent, Open = false }
    local top = Row.Size.Y.Offset
    local h, s, v = Picker.Value:ToHSV()

    Row.ClipsDescendants = true

    local Swatch = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(40, 22),
        Position = UDim2.new(1, -60, 0, top / 2 - 11),
        BackgroundColor3 = Picker.Value,
    }, Row)

    InstanceUtility.Corner(Swatch, NightZSettings.Radius.Control)
    InstanceUtility.Border(Swatch, NightZSettings.BorderStrong)

    local Square = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, -76, 0, 120),
        Position = UDim2.fromOffset(20, top + 8),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
    }, Row)

    InstanceUtility.Corner(Square, NightZSettings.Radius.Control)

    local Light = InstanceUtility.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1) }, Square)

    InstanceUtility.Corner(Light, NightZSettings.Radius.Control)
    InstanceUtility.Create("UIGradient", { Transparency = NumberSequence.new(0, 1) }, Light)

    local Dark = InstanceUtility.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0) }, Square)

    InstanceUtility.Corner(Dark, NightZSettings.Radius.Control)
    InstanceUtility.Create("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90 }, Dark)

    local Dot = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, Square)

    InstanceUtility.Corner(Dot, NightZSettings.Radius.Micro)
    InstanceUtility.Border(Dot, Color3.new(1, 1, 1), 0, 2)

    local Hue = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(16, 120),
        Position = UDim2.new(1, -36, 0, top + 8),
        BackgroundColor3 = Color3.new(1, 1, 1),
    }, Row)

    InstanceUtility.Corner(Hue, NightZSettings.Radius.Control)

    local Keys = {}

    for Index = 0, 6 do
        table.insert(Keys, ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV(Index / 6, 1, 1)))
    end

    InstanceUtility.Create("UIGradient", { Color = ColorSequence.new(Keys), Rotation = 90 }, Hue)

    local Mark = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 6, 0, 4),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, Hue)

    InstanceUtility.Corner(Mark, NightZSettings.Radius.Micro)

    Picker.Refresh = function()
        Picker.Value = Color3.fromHSV(h, s, v)
        Swatch.BackgroundColor3 = Picker.Value
        Square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        Dot.Position = UDim2.fromScale(s, 1 - v)
        Mark.Position = UDim2.fromScale(0.5, h)

        if Config.Callback then
            task.spawn(Config.Callback, Picker.Value)
        end
    end

    Picker.Set = function(Value: Color3)
        h, s, v = Value:ToHSV()
        Picker.Refresh()
    end

    ControlUtility.Drag(Square, function(x: number, y: number)
        s = x
        v = 1 - y
        Picker.Refresh()
    end)

    ControlUtility.Drag(Hue, function(x: number, y: number)
        h = y
        Picker.Refresh()
    end)

    Picker.Toggle = function(Open: boolean)
        Picker.Open = Open
        InstanceUtility.Tween(Row, 0.4, { Size = UDim2.new(1, 0, 0, Open and top + 144 or top) })
    end

    ControlUtility.Head(Row, top).MouseButton1Click:Connect(function()
        Picker.Toggle(not Picker.Open)
    end)

    Dot.Position = UDim2.fromScale(s, 1 - v)
    Mark.Position = UDim2.fromScale(0.5, h)

    Picker.Row = Row
    ControlUtility.Register(Tab, Config, Picker)

    return Picker
end

ControlUtility.AddLabel = function(Tab: { [string]: any }, Text: string)
    local Label = InstanceUtility.Text(Tab.Container, Text, 13, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.new())

    Label.AutomaticSize = Enum.AutomaticSize.Y
    Label.Size = UDim2.new(1, 0, 0, 0)
    Label.TextWrapped = true

    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20), PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, Label)

    return Label
end

ControlUtility.AddKeybind = function(Tab: { [string]: any }, Config: { [string]: any })
    local Row = ControlUtility.Row(Tab, Config.Name, Config.Desc)
    local Keybind = { Value = Config.Default, Listening = false }

    ControlUtility.Hover(Row, Tab.Compact == true)

    local Pill = InstanceUtility.Create("TextLabel", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -20, 0.5, 0),
        Size = UDim2.fromOffset(0, 26),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = NightZSettings.Raised,
        FontFace = NightZSettings.Fonts.Bold,
        Text = "",
        TextSize = 12,
        TextColor3 = NightZSettings.White,
    }, Row)

    InstanceUtility.Corner(Pill, NightZSettings.Radius.Control)
    InstanceUtility.Border(Pill, NightZSettings.Border)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, Pill)

    Keybind.Set = function(Value: Enum.KeyCode?)
        Keybind.Value = Value
        Keybind.Listening = false
        Pill.Text = Value and Value.Name or "None"
    end

    Keybind.Press = function(Input: InputObject, Processed: boolean)
        if Input.UserInputType ~= Enum.UserInputType.Keyboard then return end

        if Keybind.Listening then
            Keybind.Set(Input.KeyCode ~= Enum.KeyCode.Escape and Input.KeyCode or nil)

            return
        end

        if Processed then return end
        if Input.KeyCode ~= Keybind.Value then return end
        if not Config.Callback then return end

        task.spawn(Config.Callback)
    end

    Row.MouseButton1Click:Connect(function()
        Keybind.Listening = true
        Pill.Text = "..."
    end)

    table.insert(Tab.Window.Connections, UserInputService.InputBegan:Connect(Keybind.Press))

    Keybind.Set(Config.Default)
    Keybind.Row = Row
    ControlUtility.Register(Tab, Config, Keybind)

    return Keybind
end

TabUtility.CreateContainer = function(Parent: Instance, Slot: number)
    local Container = InstanceUtility.Create("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromScale(Slot, 0),
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = NightZSettings.Track,
        ScrollBarImageTransparency = 0,
    }, Parent)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, Container)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 12) }, Container)

    return Container
end

TabUtility.Select = function(Tab: { [string]: any }, SubTab: { [string]: any })
    InstanceUtility.Slide(Tab.Slides, { Position = UDim2.fromScale(-SubTab.Slot, 0) })

    for _, Other in ipairs(Tab.SubTabs) do
        InstanceUtility.Slide(Other.Container, { Position = UDim2.new(Other.Slot, 0, 0, Other == SubTab and 0 or NightZSettings.SlideDrop) })
    end

    for _, Other in ipairs(Tab.SubTabs) do
        InstanceUtility.Tween(Other.Pill, 0.25, { BackgroundTransparency = 0, BackgroundColor3 = Other == SubTab and NightZSettings.Accent or NightZSettings.Raised })
    end
end

TabUtility.AddSubTab = function(Tab: { [string]: any }, Name: string)
    local SubTab = {
        Window = Tab.Window,
        Parent = Tab,
        Title = Name,
        Container = Tab.Container,
        AddSection = SectionUtility.AddSection,
        AddToggle = ControlUtility.AddToggle,
        AddButton = ControlUtility.AddButton,
        AddSlider = ControlUtility.AddSlider,
        AddDropdown = ControlUtility.AddDropdown,
        AddInput = ControlUtility.AddInput,
        AddColor = ControlUtility.AddColor,
        AddKeybind = ControlUtility.AddKeybind,
        AddLabel = ControlUtility.AddLabel,
    }

    table.insert(Tab.SubTabs, SubTab)

    return SubTab
end

TabUtility.Mark = function(Window: { [string]: any }, Active: { [string]: any }?)
    for _, Tab in ipairs(Window.Tabs) do
        local On = Tab == Active

        Tab.On = On

        InstanceUtility.Tween(Tab.Button, 0.25, { BackgroundColor3 = NightZSettings.Hover, BackgroundTransparency = On and 0 or 1 })
        InstanceUtility.Tween(Tab.Chevron, 0.25, { ImageTransparency = On and 0 or 1 })
        InstanceUtility.Tween(Tab.Title, 0.25, { TextColor3 = On and NightZSettings.White or NightZSettings.Soft })
    end
end

TabUtility.AddButton = function(Window: { [string]: any }, Tab: { [string]: any })
    local Fonts = NightZSettings.Fonts

    local Button = InstanceUtility.Create("TextButton", {
        Size = UDim2.new(1, -6, 0, 52),
        BackgroundColor3 = NightZSettings.Hover,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        LayoutOrder = Tab.Index,
    }, Window.TabList)

    InstanceUtility.Corner(Button, NightZSettings.Radius.Control)

    Tab.Button = Button
    Tab.On = false

    CardUtility.Tile(Button, Tab.Icon, UDim2.fromOffset(8, 8), 36)

    Tab.Title = InstanceUtility.Text(Button, Tab.Name, 13, Fonts.Bold, NightZSettings.Soft, UDim2.fromOffset(54, 10))
    Tab.Title.AutomaticSize = Enum.AutomaticSize.None
    Tab.Title.Size = UDim2.new(1, -86, 0, 14)
    Tab.Title.TextTruncate = Enum.TextTruncate.AtEnd

    if Tab.Desc ~= "" then
        local Desc = InstanceUtility.Text(Button, Tab.Desc, 11, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(54, 28))
        Desc.AutomaticSize = Enum.AutomaticSize.None
        Desc.Size = UDim2.new(1, -86, 0, 13)
        Desc.TextTruncate = Enum.TextTruncate.AtEnd
    else
        Tab.Title.Position = UDim2.fromOffset(54, 19)
    end

    Tab.Chevron = InstanceUtility.Icon(Button, "chevron-right", 12, UDim2.new(1, -24, 0.5, -6), NightZSettings.White)
    Tab.Chevron.ImageTransparency = 1

    Button.MouseEnter:Connect(function()
        if Tab.On then return end

        InstanceUtility.Tween(Button, 0.2, { BackgroundColor3 = NightZSettings.Tint, BackgroundTransparency = 0 })
    end)

    Button.MouseLeave:Connect(function()
        if Tab.On then return end

        InstanceUtility.Tween(Button, 0.2, { BackgroundTransparency = 1 })
    end)

    Button.MouseButton1Click:Connect(function()
        PageUtility.Show(Window, Tab.PageName)
    end)

    return Button
end

WindowUtility.AddTab = function(Window: { [string]: any }, Config: { [string]: any })
    local Fonts = NightZSettings.Fonts
    local Side = NightZSettings.Side
    local Index = #Window.Tabs + 1
    local PageName = "Tab" .. Index
    local Page = PageUtility.Create(Window, PageName, Window.Content)

    local Tab = {
        Window = Window,
        Name = Config.Name,
        Desc = Config.Desc or "",
        Icon = Config.Icon or "settings",
        Index = Index,
        PageName = PageName,
        Page = Page,
        SubTabs = {},
        HasSubTabs = false,
        AddSubTab = TabUtility.AddSubTab,
        AddSection = SectionUtility.AddSection,
        AddToggle = ControlUtility.AddToggle,
        AddButton = ControlUtility.AddButton,
        AddSlider = ControlUtility.AddSlider,
        AddDropdown = ControlUtility.AddDropdown,
        AddInput = ControlUtility.AddInput,
        AddColor = ControlUtility.AddColor,
        AddKeybind = ControlUtility.AddKeybind,
        AddLabel = ControlUtility.AddLabel,
    }

    InstanceUtility.Text(Page, Tab.Name, 24, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(1, 6))

    if Tab.Desc ~= "" then
        local Desc = InstanceUtility.Text(Page, Tab.Desc, 13, Fonts.Medium, NightZSettings.Muted, UDim2.new(1, -12, 0, 12))
        Desc.AnchorPoint = Vector2.new(1, 0)
    end

    Tab.Container = TabUtility.CreateContainer(Page, 0)
    Tab.Container.Position = UDim2.fromOffset(0, 56)
    Tab.Container.Size = UDim2.fromOffset(Side.ContentW, Side.H - 56)

    Page.Visible = false

    table.insert(Window.Tabs, Tab)
    Window.TabByPage[PageName] = Tab

    TabUtility.AddButton(Window, Tab)

    return Tab
end

WindowUtility.Dialog = function(Window: { [string]: any }, Config: { [string]: any })
    local Fonts = NightZSettings.Fonts
    local Dialog = {}

    local Shade = InstanceUtility.Create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 40,
    }, Window.Main)

    local Card = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 1.5),
        Size = UDim2.fromOffset(420, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = NightZSettings.Surface,
    }, Shade)

    InstanceUtility.Corner(Card, NightZSettings.Radius.Window)
    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, Card)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24), PaddingTop = UDim.new(0, 22), PaddingBottom = UDim.new(0, 20) }, Card)
    InstanceUtility.Border(Card, NightZSettings.Border)

    InstanceUtility.Text(Card, Config.Title or "NightZ", 18, Fonts.Heavy, NightZSettings.White, UDim2.new())

    local Content = InstanceUtility.Text(Card, Config.Content or "", 14, Fonts.Medium, NightZSettings.Muted, UDim2.new())
    Content.AutomaticSize = Enum.AutomaticSize.Y
    Content.Size = UDim2.new(1, 0, 0, 0)
    Content.TextWrapped = true
    Content.LayoutOrder = 1

    local Buttons = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, Card)

    InstanceUtility.Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Buttons)

    Dialog.Close = function()
        InstanceUtility.Slide(Card, { Position = UDim2.fromScale(0.5, 1.5) })
        InstanceUtility.Tween(Shade, 0.5, { BackgroundTransparency = 1 })
        task.delay(0.6, Shade.Destroy, Shade)
    end

    for Order, Info in ipairs(Config.Buttons or { { Name = "OK", Primary = true } }) do
        local Button = InstanceUtility.Create("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 38),
            BackgroundColor3 = Info.Primary and NightZSettings.Accent or NightZSettings.Raised,
            AutoButtonColor = false,
            FontFace = Fonts.Bold,
            Text = Info.Name,
            TextSize = 14,
            TextColor3 = Info.Primary and NightZSettings.Black or NightZSettings.White,
            LayoutOrder = Order,
        }, Buttons)

        InstanceUtility.Corner(Button, NightZSettings.Radius.Control)

        if not Info.Primary then
            InstanceUtility.Border(Button, NightZSettings.Border)
        end

        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20) }, Button)

        Button.MouseButton1Click:Connect(function()
            Dialog.Close()

            if Info.Callback then
                task.spawn(Info.Callback)
            end
        end)
    end

    InstanceUtility.Tween(Shade, 0.5, { BackgroundTransparency = 0.4 })
    InstanceUtility.Slide(Card, { Position = UDim2.fromScale(0.5, 0.5) })

    return Dialog
end

WindowUtility.Notify = function(Window: { [string]: any }, Config: { [string]: any })
    local Slot = InstanceUtility.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 72),
        BackgroundTransparency = 1,
    }, Window.Toasts)

    local Card = InstanceUtility.Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromScale(1.3, 0),
        BackgroundColor3 = NightZSettings.Surface,
    }, Slot)

    InstanceUtility.Corner(Card)
    InstanceUtility.Border(Card, NightZSettings.Border)

    InstanceUtility.Text(Card, Config.Title or "NightZ", 14, NightZSettings.Fonts.Bold, NightZSettings.White, UDim2.fromOffset(18, 14))

    local Content = InstanceUtility.Text(Card, Config.Content or "", 12, NightZSettings.Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(18, 36))
    Content.AutomaticSize = Enum.AutomaticSize.None
    Content.Size = UDim2.new(1, -36, 0, 28)
    Content.TextWrapped = true
    Content.TextYAlignment = Enum.TextYAlignment.Top
    Content.TextTruncate = Enum.TextTruncate.AtEnd

    InstanceUtility.Slide(Card, { Position = UDim2.new() })

    task.delay(Config.Time or 4, function()
        InstanceUtility.Slide(Card, { Position = UDim2.fromScale(1.3, 0) })
        task.delay(0.8, Slot.Destroy, Slot)
    end)
end

ConfigUtility.Pack = function(Control: { [string]: any })
    local Value = Control.Value

    if typeof(Value) == "Color3" then return { Color = Value:ToHex() } end
    if typeof(Value) == "EnumItem" then return { Key = Value.Name } end

    return Value
end

ConfigUtility.Unpack = function(Value: any)
    if type(Value) ~= "table" then return Value end
    if Value.Color then return Color3.fromHex(Value.Color) end
    if Value.Key then return Enum.KeyCode[Value.Key] end

    return Value
end

ConfigUtility.Save = function(Window: { [string]: any }, Name: string)
    if not writefile then return end

    local out = {}

    for Flag, Control in pairs(Window.Flags) do
        if not Control.NoSave then
            out[Flag] = ConfigUtility.Pack(Control)
        end
    end

    if not isfolder(NightZSettings.Folder) then
        makefolder(NightZSettings.Folder)
    end

    writefile(NightZSettings.Folder .. "/" .. Name .. ".json", HttpService:JSONEncode(out))

    return true
end

ConfigUtility.Load = function(Window: { [string]: any }, Name: string)
    if not readfile then return end
    if not isfile(NightZSettings.Folder .. "/" .. Name .. ".json") then return end

    local ok, data = pcall(HttpService.JSONDecode, HttpService, readfile(NightZSettings.Folder .. "/" .. Name .. ".json"))
    if not ok then return end

    for Flag, Value in pairs(data) do
        if Window.Flags[Flag] and not Window.Flags[Flag].NoSave then
            Window.Flags[Flag].Set(ConfigUtility.Unpack(Value))
        end
    end

    return true
end

WindowUtility.SetOpen = function(Window: { [string]: any }, Open: boolean)
    Window.Open = Open
    Window.Home = if Open then Window.Home or Window.Main.Position else Window.Main.Position
    Window.Main.Visible = true

    local Tween = TweenService:Create(Window.Main, TweenInfo.new(0.45, Enum.EasingStyle.Back, Open and Enum.EasingDirection.Out or Enum.EasingDirection.In), {
        Position = Open and Window.Home or Window.Home + UDim2.fromScale(0, 1.2),
    })

    Window.Sliding = true

    Tween.Completed:Connect(function()
        Window.Sliding = false
        if Window.Open then return end

        Window.Main.Visible = false
    end)

    Tween:Play()
    InstanceUtility.Tween(Window.ToggleStroke, 0.3, { Transparency = Open and 0.2 or 0.6 })
end

WindowUtility.BuildToggle = function(Window: { [string]: any }, Config: { [string]: any })
    local Button = InstanceUtility.Create("ImageButton", {
        Name = "Toggle",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 70, 0, 110),
        Size = UDim2.fromOffset(56, 56),
        BackgroundColor3 = NightZSettings.Surface,
        AutoButtonColor = false,
        Image = "",
        ZIndex = 10,
    }, Window.Gui)

    InstanceUtility.Corner(Button, NightZSettings.Radius.Window)

    Window.ToggleStroke = InstanceUtility.Border(Button, NightZSettings.BorderStrong, 0, 1)

    if NightZSettings.Logo ~= "" then
        InstanceUtility.Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.64, 0.64),
            BackgroundTransparency = 1,
            Image = NightZSettings.Logo,
            ZIndex = 11,
        }, Button)
    else
        InstanceUtility.Create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            FontFace = NightZSettings.Fonts.Heavy,
            Text = InstanceUtility.Initial(Config.Title or "NIGHT HUB"),
            TextSize = 24,
            TextColor3 = NightZSettings.White,
            ZIndex = 11,
        }, Button)
    end

    local Scale = InstanceUtility.Create("UIScale", { Scale = 1 }, Button)
    local origin
    local start
    local moved = false

    Button.InputBegan:Connect(function(Input: InputObject)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end

        origin = Input.Position
        start = Button.Position
        moved = false
        InstanceUtility.Tween(Scale, 0.15, { Scale = 0.9 })
    end)

    table.insert(Window.Connections, UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not origin then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then return end

        local d = Input.Position - origin

        if d.Magnitude > 6 then
            moved = true
        end

        if not moved then return end

        Button.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
    end))

    table.insert(Window.Connections, UserInputService.InputEnded:Connect(function(Input: InputObject)
        if not origin then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then return end

        origin = nil
        InstanceUtility.Tween(Scale, 0.2, { Scale = 1 })

        if moved then return end

        WindowUtility.SetOpen(Window, not Window.Open)
    end))

    Window.ToggleButton = Button
end

-- Escala final = Scale padrão * Zoom do usuário, limitada ao tamanho da tela.
WindowUtility.Fit = function(Window: { [string]: any })
    local Viewport = workspace.CurrentCamera.ViewportSize
    local Size = NightZSettings.Size
    local Limit = math.min((Viewport.X - 24) / Size.X, (Viewport.Y - 24) / Size.Y)

    Window.Scale.Scale = math.max(0.2, math.min(NightZSettings.Scale * Window.Zoom, Limit))

    if Window.ZoomLabel then
        Window.ZoomLabel.Text = math.floor(Window.Scale.Scale / NightZSettings.Scale * 100 + 0.5) .. "%"
    end
end

WindowUtility.SetZoom = function(Window: { [string]: any }, Value: number)
    Window.Zoom = math.clamp(Value, NightZSettings.ZoomMin, NightZSettings.ZoomMax)
    WindowUtility.Fit(Window)
end

WindowUtility.StepZoom = function(Window: { [string]: any }, Direction: number)
    local Unit = 1 / NightZSettings.ZoomStep
    local Current = Window.Scale.Scale / NightZSettings.Scale

    WindowUtility.SetZoom(Window, math.floor((Current + Direction * NightZSettings.ZoomStep) * Unit + 0.5) / Unit)
end

WindowUtility.BuildResize = function(Window: { [string]: any })
    local Fonts = NightZSettings.Fonts

    local Bar = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -8),
        Size = UDim2.fromOffset(0, 22),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        ZIndex = 20,
    }, Window.Main)

    InstanceUtility.Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, Bar)

    local Make = function(Text: string, Order: number, Direction: number)
        local Button = InstanceUtility.Create("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = NightZSettings.Raised,
            AutoButtonColor = false,
            FontFace = Fonts.Bold,
            Text = Text,
            TextSize = 15,
            TextColor3 = NightZSettings.White,
            LayoutOrder = Order,
        }, Bar)

        InstanceUtility.Corner(Button, NightZSettings.Radius.Control)
        InstanceUtility.Border(Button, NightZSettings.Border)

        Button.MouseEnter:Connect(function()
            InstanceUtility.Tween(Button, 0.2, { BackgroundColor3 = NightZSettings.Hover })
        end)

        Button.MouseLeave:Connect(function()
            InstanceUtility.Tween(Button, 0.2, { BackgroundColor3 = NightZSettings.Raised })
        end)

        Button.MouseButton1Click:Connect(function()
            WindowUtility.StepZoom(Window, Direction)
        end)

        return Button
    end

    Make("-", 1, -1)

    Window.ZoomLabel = InstanceUtility.Create("TextLabel", {
        Size = UDim2.fromOffset(46, 22),
        BackgroundTransparency = 1,
        FontFace = Fonts.Bold,
        Text = "100%",
        TextSize = 12,
        TextColor3 = NightZSettings.Muted,
        LayoutOrder = 2,
    }, Bar)

    Make("+", 3, 1)

    -- Canto para arrastar: puxe para fora para aumentar, para dentro para diminuir.
    local Grip = InstanceUtility.Create("TextButton", {
        Size = UDim2.fromOffset(22, 22),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ClipsDescendants = true,
        LayoutOrder = 4,
    }, Bar)

    for _, c in ipairs({ 19, 15, 11 }) do
        InstanceUtility.Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(c, c),
            Size = UDim2.fromOffset(40, 1),
            Rotation = -45,
            BackgroundColor3 = NightZSettings.Muted,
            BorderSizePixel = 0,
        }, Grip)
    end

    local origin
    local base

    Grip.InputBegan:Connect(function(Input: InputObject)
        if not ControlUtility.IsPress(Input) then return end

        origin = Input.Position
        base = Window.Scale.Scale
        Window.Zoom = base / NightZSettings.Scale
    end)

    table.insert(Window.Connections, UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not origin then return end
        if not ControlUtility.IsMove(Input) then return end

        local d = Input.Position - origin
        local W = NightZSettings.Size.X
        local H = NightZSettings.Size.Y
        local delta = 2 * (d.X * W + d.Y * H) / (W * W + H * H)

        WindowUtility.SetZoom(Window, (base + delta) / NightZSettings.Scale)
    end))

    table.insert(Window.Connections, UserInputService.InputEnded:Connect(function(Input: InputObject)
        if not origin then return end
        if not ControlUtility.IsPress(Input) then return end

        origin = nil
    end))

    WindowUtility.Fit(Window)
end

WindowUtility.MovePill = function(Window: { [string]: any }, Name: string)
    local Button = Window.NavButtons[Name]
    local s = Window.Scale.Scale

    InstanceUtility.Tween(Window.NavPill, 0.55, {
        Position = UDim2.fromOffset((Button.AbsolutePosition.X - Window.NavList.AbsolutePosition.X) / s, 0),
        Size = UDim2.fromOffset(Button.AbsoluteSize.X / s, 36),
    })
end

WindowUtility.BuildTop = function(Window: { [string]: any }, Config: { [string]: any })
    local Fonts = NightZSettings.Fonts
    local Title = Config.Title or "NIGHT HUB"

    local Top = InstanceUtility.Create("Frame", {
        Name = "Top",
        Size = UDim2.new(1, 0, 0, 104),
        BackgroundTransparency = 1,
        ZIndex = 6,
    }, Window.Main)

    InstanceUtility.Mark(Top, 52, UDim2.fromOffset(32, 26), Title)

    InstanceUtility.Text(Top, Title, 22, Fonts.Heavy, NightZSettings.White, UDim2.fromOffset(100, 30))
    InstanceUtility.Text(Top, Config.SubTitle or "Z SERIES", 12, Fonts.Medium, NightZSettings.Muted, UDim2.fromOffset(101, 58))

    local Nav = InstanceUtility.Create("Frame", {
        BackgroundColor3 = NightZSettings.Surface,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -32, 0, 52),
        Size = UDim2.fromOffset(0, 44),
        AutomaticSize = Enum.AutomaticSize.X,
    }, Top)

    InstanceUtility.Corner(Nav)
    InstanceUtility.Border(Nav, NightZSettings.Border)
    InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, Nav)

    Window.NavPill = InstanceUtility.Create("Frame", {
        Size = UDim2.fromOffset(0, 36),
        BackgroundColor3 = NightZSettings.Accent,
    }, Nav)

    InstanceUtility.Corner(Window.NavPill, NightZSettings.Radius.Control)

    Window.NavList = InstanceUtility.Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 36),
        AutomaticSize = Enum.AutomaticSize.X,
        ZIndex = 2,
    }, Nav)

    InstanceUtility.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, Window.NavList)

    for Order, Name in ipairs({ "Home", "Page", "About" }) do
        local Button = InstanceUtility.Create("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 36),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            FontFace = Fonts.Bold,
            Text = Name,
            TextSize = 14,
            TextColor3 = Name == "Home" and NightZSettings.Black or NightZSettings.Muted,
            LayoutOrder = Order,
        }, Window.NavList)

        InstanceUtility.Create("UIPadding", { PaddingLeft = UDim.new(0, 20), PaddingRight = UDim.new(0, 20) }, Button)

        Button.MouseButton1Click:Connect(function()
            PageUtility.Show(Window, Name)
        end)

        Window.NavButtons[Name] = Button
    end

    task.delay(0.2, WindowUtility.MovePill, Window, "Home")

    local origin
    local start

    Top.InputBegan:Connect(function(Input: InputObject)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        origin = Input.Position
        start = Window.Main.Position
    end)

    Window.DragEnd = UserInputService.InputEnded:Connect(function(Input: InputObject)
        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

        origin = nil
    end)

    Window.DragMove = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not origin then return end
        if Input.UserInputType ~= Enum.UserInputType.MouseMovement then return end

        local d = Input.Position - origin
        Window.Main.Position = UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y)
    end)
end

LanguageUtility.Translate = function(Window: { [string]: any }, Item: Instance)
    if not Item:IsA("TextLabel") and not Item:IsA("TextButton") then return end

    local english = Item:GetAttribute("En")
    if not english then
        english = Item.Text
        if not (Window.Dictionary or {})[english] then return end

        Item:SetAttribute("En", english)
    end

    local vietnamese = (Window.Dictionary or {})[english]
    Item.Text = if Window.Language == "Tiếng Việt" and vietnamese then vietnamese else english
end

LanguageUtility.Say = function(Text: string)
    local Window = LanguageUtility.Window
    if not Window or Window.Language ~= "Tiếng Việt" then return Text end

    local parts = {}

    for part in string.gmatch(Text, "[^,]+") do
        part = string.gsub(part, "^%s+", "")
        table.insert(parts, (Window.Dictionary or {})[part] or part)
    end

    return table.concat(parts, ", ")
end

LanguageUtility.Apply = function(Window: { [string]: any })
    for _, Item in Window.Gui:GetDescendants() do
        LanguageUtility.Translate(Window, Item)
    end

    for Dropdown in LanguageUtility.Dropdowns do
        pcall(Dropdown.Refresh)
    end
end

SetupUtility.Blur = function(Window: { [string]: any }, On: boolean)
    if On and not Window.SetupBlur then
        Window.SetupBlur = Instance.new("BlurEffect")
        Window.SetupBlur.Size = 0
        Window.SetupBlur.Parent = game:GetService("Lighting")
        TweenService:Create(Window.SetupBlur, TweenInfo.new(0.5), { Size = 14 }):Play()
    elseif not On and Window.SetupBlur then
        local Blur = Window.SetupBlur
        Window.SetupBlur = nil
        TweenService:Create(Blur, TweenInfo.new(0.6), { Size = 0 }):Play()
        task.delay(0.7, Blur.Destroy, Blur)
    end
end

-- Só pergunta o idioma (se OnLanguage existir). A escolha "Máquina forte/fraca" foi removida junto com o carro 3D.
SetupUtility.Ask = function(Window: { [string]: any }, Config: { [string]: any })
    if Config.Language or not Config.OnLanguage then
        SetupUtility.Blur(Window, false)

        return
    end

    SetupUtility.Blur(Window, true)

    WindowUtility.Dialog(Window, {
        Title = "LANGUAGE / NGÔN NGỮ",
        Content = "Pick the hub language.\nChọn ngôn ngữ cho hub.",
        Buttons = {
            { Name = "English", Callback = function()
                Config.Language = "English"
                pcall(Config.OnLanguage, "English")
                SetupUtility.Ask(Window, Config)
            end },
            { Name = "Tiếng Việt", Primary = true, Callback = function()
                Config.Language = "Tiếng Việt"
                pcall(Config.OnLanguage, "Tiếng Việt")
                SetupUtility.Ask(Window, Config)
            end },
        },
    })
end

NightZ.CreateWindow = function(Config: { [string]: any })
    local Window = {
        Pages = {},
        Tabs = {},
        TabByPage = {},
        NavButtons = {},
        Flags = {},
        Index = {},
        Connections = {},
        Current = "Home",
        Open = true,
        Zoom = 1,
        AddTab = WindowUtility.AddTab,
    }

    LanguageUtility.Window = Window

    Window.Gui = InstanceUtility.Create("ScreenGui", {
        Name = game:GetService("HttpService"):GenerateGUID(false):gsub("-", ""):sub(1, 12),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 9999,
    }, InstanceUtility.GetHost(Config.NoGethui))

    Window.Toasts = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -24, 1, -24),
        Size = UDim2.fromOffset(340, 600),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, Window.Gui)

    InstanceUtility.Create("UIListLayout", { Padding = UDim.new(0, 10), VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder }, Window.Toasts)

    Window.Main = InstanceUtility.Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(NightZSettings.Size.X, NightZSettings.Size.Y),
        BackgroundColor3 = NightZSettings.Black,
        ClipsDescendants = true,
    }, Window.Gui)

    InstanceUtility.Corner(Window.Main, NightZSettings.Radius.Window)
    InstanceUtility.Border(Window.Main, NightZSettings.Border)

    Window.Scale = InstanceUtility.Create("UIScale", { Scale = NightZSettings.Scale }, Window.Main)
    WindowUtility.Fit(Window)
    table.insert(Window.Connections, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        WindowUtility.Fit(Window)
    end))

    Window.Layout = InstanceUtility.Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, Window.Main)

    PageUtility.BuildHome(Window)
    PageUtility.BuildPage(Window)
    PageUtility.BuildAbout(Window, Config)
    WindowUtility.BuildTop(Window, Config)
    WindowUtility.BuildResize(Window)

    task.defer(SetupUtility.Ask, Window, Config)

    -- Mantido só por compatibilidade com scripts antigos (o carro 3D não existe mais).
    Window.SetDevice = function(Kind: string)
    end

    Window.Restart = function()
        Config.Language = nil
        SetupUtility.Ask(Window, Config)
    end

    Window.SetLanguage = function(Language: string)
        Window.Language = Language
        LanguageUtility.Apply(Window)
    end

    -- Tamanho manual da UI: 0.5 = 50%, 1 = 100% (padrão), 1.4 = 140%.
    Window.SetZoom = function(Value: number)
        WindowUtility.SetZoom(Window, Value)
    end

    Window.GetZoom = function()
        return Window.Scale.Scale / NightZSettings.Scale
    end

    Window.LanguageHook = Window.Gui.DescendantAdded:Connect(function(Item: Instance)
        if Window.Language ~= "Tiếng Việt" then return end

        task.defer(LanguageUtility.Translate, Window, Item)
    end)

    Window.Key = UserInputService.InputBegan:Connect(function(Input: InputObject, Processed: boolean)
        if Processed then return end
        if Input.KeyCode ~= NightZSettings.ToggleKey then return end

        WindowUtility.SetOpen(Window, not Window.Open)
    end)

    WindowUtility.BuildToggle(Window, Config)

    Window.SetOpen = function(Open: boolean)
        WindowUtility.SetOpen(Window, Open)
    end

    Window.Show = function(Name: string)
        PageUtility.Show(Window, Name)
    end

    Window.Notify = function(Info: { [string]: any })
        WindowUtility.Notify(Window, Info)
    end

    Window.Save = function(Name: string)
        return ConfigUtility.Save(Window, Name)
    end

    Window.Load = function(Name: string)
        return ConfigUtility.Load(Window, Name)
    end

    Window.Dialog = function(Info: { [string]: any })
        return WindowUtility.Dialog(Window, Info)
    end

    Window.Destroy = function()
        if Window.SetupBlur then
            Window.SetupBlur:Destroy()
        end

        Window.LanguageHook:Disconnect()
        Window.Key:Disconnect()
        Window.DragEnd:Disconnect()
        Window.DragMove:Disconnect()

        for _, Connection in ipairs(Window.Connections) do
            Connection:Disconnect()
        end

        Window.Gui:Destroy()
    end

    return Window
end

return NightZ

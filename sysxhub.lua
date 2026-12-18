--[[
    SYSX HUB - GROW A GARDEN EDITION
    Black Glass UI + Tabs + Floating Logo
    Version: 1.2.0
    Discord: https://discord.gg/4PyDa6JBa
]]

--==================================================
-- SERVICES
--==================================================
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- CONFIGURATION
--==================================================
local CONFIG = {
    Name = "SYSX HUB",
    Version = "1.2.0",
    Developer = "SYSX Hub",
    Discord = "https://discord.gg/4PyDa6JBa",
    Logo = "rbxassetid://123824937737455",
    DashboardSize = Vector2.new(470, 540),
    CurrencyNames = {"Money","Cash","Coins","Currency","Balance","Sheckles"},
    Colors = {
        Background = Color3.fromRGB(8, 8, 10),
        Surface = Color3.fromRGB(14, 14, 17),
        Card = Color3.fromRGB(19, 19, 23),
        CardHover = Color3.fromRGB(25, 25, 30),
        Border = Color3.fromRGB(48, 48, 55),
        Text = Color3.fromRGB(245, 245, 248),
        Muted = Color3.fromRGB(135, 135, 145),
        Accent = Color3.fromRGB(190, 190, 200),
        AccentOn = Color3.fromRGB(45, 125, 255),
        Green = Color3.fromRGB(125, 215, 155),
        Red = Color3.fromRGB(220, 100, 100),
    }
}
local C = CONFIG.Colors

--==================================================
-- UTILITY
--==================================================
local function Create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function Corner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function Stroke(parent, transparency, thickness)
    return Create("UIStroke", {
        Color = C.Border,
        Transparency = transparency or 0,
        Thickness = thickness or 1
    }, parent)
end

local function Tween(object, duration, properties)
    local animation = TweenService:Create(object,
        TweenInfo.new(duration, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        properties)
    animation:Play()
    return animation
end

local function FormatNumber(value)
    local number = tonumber(value)
    if not number then return tostring(value) end
    local formatted = tostring(math.floor(number))
    local result = formatted
    while true do
        local replaced, count = result:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
        result = replaced
        if count == 0 then break end
    end
    return result
end

local function MakeSeparator(parent)
    return Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.Border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0
    }, parent)
end

local function Safe(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then return nil, err end
    return err
end

--==================================================
-- GUI ROOT
--==================================================
local ScreenGui = Create("ScreenGui", {
    Name = "SYSX_HUB",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 100,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--==================================================
-- LOADING SCREEN
--==================================================
local Loader = Create("Frame", {
    Name = "Loader",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    ZIndex = 100
}, ScreenGui)

local LoaderContent = Create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(390, 270),
    BackgroundTransparency = 1,
    ZIndex = 101
}, Loader)

Create("UIListLayout", {
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
    Padding = UDim.new(0, 10)
}, LoaderContent)

local LoaderLogo = Create("ImageLabel", {
    Size = UDim2.fromOffset(64, 64),
    BackgroundColor3 = C.Card,
    Image = CONFIG.Logo,
    ScaleType = Enum.ScaleType.Fit,
    LayoutOrder = 1,
    ZIndex = 102
}, LoaderContent)
Corner(LoaderLogo, 50)
Stroke(LoaderLogo, 0.1, 1)

Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
    Text = CONFIG.Name,
    TextColor3 = C.Text,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    LayoutOrder = 2,
    ZIndex = 102
}, LoaderContent)

local LoaderSubtitle = Create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "Preparing environment...",
    TextColor3 = C.Muted,
    TextSize = 11,
    Font = Enum.Font.Code,
    LayoutOrder = 3,
    ZIndex = 102
}, LoaderContent)

local ProgressBackground = Create("Frame", {
    Size = UDim2.new(1, -20, 0, 5),
    BackgroundColor3 = C.Card,
    BorderSizePixel = 0,
    LayoutOrder = 4,
    ZIndex = 102
}, LoaderContent)
Corner(ProgressBackground, 10)

local ProgressBar = Create("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = C.Accent,
    BorderSizePixel = 0,
    ZIndex = 103
}, ProgressBackground)
Corner(ProgressBar, 10)

local ProgressText = Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 18),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = C.Muted,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Right,
    LayoutOrder = 5,
    ZIndex = 102
}, LoaderContent)

local LoaderLog = Create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 20),
    BackgroundTransparency = 1,
    Text = "[SYSX] Initializing...",
    TextColor3 = C.Muted,
    TextSize = 10,
    Font = Enum.Font.Code,
    TextXAlignment = Enum.TextXAlignment.Left,
    LayoutOrder = 6,
    ZIndex = 102
}, LoaderContent)

--==================================================
-- MAIN DASHBOARD
--==================================================
local Main = Create("Frame", {
    Name = "Dashboard",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(CONFIG.DashboardSize.X, CONFIG.DashboardSize.Y),
    BackgroundColor3 = C.Background,
    BorderSizePixel = 0,
    Visible = false
}, ScreenGui)
Corner(Main, 15)
Stroke(Main, 0.12, 1)

local MainScale = Create("UIScale", { Scale = 1 }, Main)

--==================================================
-- HEADER
--==================================================
local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundTransparency = 1
}, Main)

Create("TextLabel", {
    Position = UDim2.fromOffset(20, 0),
    Size = UDim2.new(1, -110, 1, 0),
    BackgroundTransparency = 1,
    Text = CONFIG.Name,
    TextColor3 = C.Text,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("TextLabel", {
    Position = UDim2.fromOffset(20, 31),
    Size = UDim2.new(1, -110, 0, 15),
    BackgroundTransparency = 1,
    Text = "VERSION " .. CONFIG.Version,
    TextColor3 = C.Muted,
    TextSize = 9,
    Font = Enum.Font.Gotham
}, Header)

local MinimizeButton = Create("TextButton", {
    Position = UDim2.new(1, -76, 0, 15),
    Size = UDim2.fromOffset(27, 27),
    BackgroundColor3 = C.Card,
    Text = "−",
    TextColor3 = C.Text,
    TextSize = 18,
    Font = Enum.Font.Gotham,
    AutoButtonColor = false
}, Header)
Corner(MinimizeButton, 8)

local CloseButton = Create("TextButton", {
    Position = UDim2.new(1, -40, 0, 15),
    Size = UDim2.fromOffset(27, 27),
    BackgroundColor3 = C.Card,
    Text = "×",
    TextColor3 = C.Text,
    TextSize = 17,
    Font = Enum.Font.Gotham,
    AutoButtonColor = false
}, Header)
Corner(CloseButton, 8)

MakeSeparator(Main).Position = UDim2.fromOffset(0, 56)

--==================================================
-- TAB BAR
--==================================================
local TabBar = Create("Frame", {
    Position = UDim2.fromOffset(0, 57),
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = C.Surface,
    BorderSizePixel = 0
}, Main)

local TabBarScroll = Create("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X
}, TabBar)

Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    VerticalAlignment = Enum.VerticalAlignment.Center
}, TabBarScroll)

Create("UIPadding", {
    PaddingLeft = UDim.new(0, 8),
    PaddingRight = UDim.new(0, 8),
    PaddingTop = UDim.new(0, 4),
    PaddingBottom = UDim.new(0, 4)
}, TabBarScroll)

--==================================================
-- SCROLL CONTENT
--==================================================
local Content = Create("ScrollingFrame", {
    Position = UDim2.fromOffset(0, 91),
    Size = UDim2.new(1, 0, 1, -91),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.Border,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(0, 0, 0, 0)
}, Main)

Create("UIPadding", {
    PaddingLeft = UDim.new(0, 20),
    PaddingRight = UDim.new(0, 20),
    PaddingTop = UDim.new(0, 14),
    PaddingBottom = UDim.new(0, 20)
}, Content)

local ContentLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

--==================================================
-- RUNTIME STATE
--==================================================
local State = {
    lightweight = false,
    hideOtherGardens = false,
    hideMutations = false,
    hideParticles = false,
    bossWhitelist = true,

    autoCollect = false,
    autoPlant = false,
    autoWater = false,
    autoTrowel = false,
    autoSprinkler = false,
    autoShovel = false,

    autoAscend = false,
    autoCook = false,
    autoCraft = false,
    autoOpenPack = false,
    autoCoinShop = false,

    autoPickPlace = false,
    autoCleansing = false,
    autoBoost = false,

    autoHatch = false,
    autoSellEggs = false,

    autoGrowth = false,
    autoBuyShop = false,
    autoBuyMerchant = false,
    autoBuyCosmetics = false,
}

local function SetStatus(text)
    -- handled by info page refresh
    for _, child in ipairs(Content:GetChildren()) do
        if child.Name == "StatusBar" then
            child.Text = "» " .. tostring(text)
        end
    end
end

--==================================================
-- REMOTE SCANNER
--==================================================
local RemoteCache = {}
local function ScanRemotes()
    RemoteCache = {}
    for _, r in ipairs(ReplicatedStorage:GetDescendants()) do
        if r:IsA("RemoteEvent") or r:IsA("RemoteFunction") then
            local n = r.Name:lower()
            RemoteCache[n] = RemoteCache[n] or {}
            table.insert(RemoteCache[n], r)
        end
    end
end
ScanRemotes()

local function FindRemotes(pattern)
    local list = {}
    for name, arr in pairs(RemoteCache) do
        if name:find(pattern, 1, true) then
            for _, r in ipairs(arr) do table.insert(list, r) end
        end
    end
    return list
end

local function FirePattern(pattern, ...)
    local hit = 0
    for _, r in ipairs(FindRemotes(pattern)) do
        Safe(function()
            if r:IsA("RemoteEvent") then
                r:FireServer(...)
            else
                r:InvokeServer(...)
            end
        end)
        hit = hit + 1
    end
    return hit
end

--==================================================
-- CORE FUNCTIONS
--==================================================
local Core = {}

function Core.autoCollect()
    State.autoCollect = not State.autoCollect
    SetStatus("Auto Collect: " .. tostring(State.autoCollect))
    if State.autoCollect then
        task.spawn(function()
            while State.autoCollect do
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("ProximityPrompt") then
                        Safe(function()
                            v:InputHoldBegin()
                            task.wait(0.05)
                            v:InputHoldEnd()
                        end)
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end

function Core.autoPlant()
    State.autoPlant = not State.autoPlant
    SetStatus("Auto Plants: " .. tostring(State.autoPlant))
    if State.autoPlant then
        task.spawn(function()
            while State.autoPlant do
                FirePattern("plant", "all")
                task.wait(0.8)
            end
        end)
    end
end

function Core.autoWater()
    State.autoWater = not State.autoWater
    SetStatus("Auto Water: " .. tostring(State.autoWater))
    if State.autoWater then
        task.spawn(function()
            while State.autoWater do
                FirePattern("water", "all")
                task.wait(0.7)
            end
        end)
    end
end

function Core.autoTrowel()
    State.autoTrowel = not State.autoTrowel
    SetStatus("Auto Trowel: " .. tostring(State.autoTrowel))
    if State.autoTrowel then
        task.spawn(function()
            while State.autoTrowel do
                FirePattern("trowel", "all")
                task.wait(0.7)
            end
        end)
    end
end

function Core.autoSprinkler()
    State.autoSprinkler = not State.autoSprinkler
    SetStatus("Auto Sprinkler: " .. tostring(State.autoSprinkler))
    if State.autoSprinkler then
        task.spawn(function()
            while State.autoSprinkler do
                FirePattern("sprinkler", "all")
                task.wait(0.8)
            end
        end)
    end
end

function Core.autoShovel()
    State.autoShovel = not State.autoShovel
    SetStatus("Auto Shovel: " .. tostring(State.autoShovel))
    if State.autoShovel then
        task.spawn(function()
            while State.autoShovel do
                FirePattern("shovel", "all")
                task.wait(0.8)
            end
        end)
    end
end

function Core.autoAscend()
    State.autoAscend = not State.autoAscend
    SetStatus("Auto Ascend: " .. tostring(State.autoAscend))
    if State.autoAscend then
        task.spawn(function()
            while State.autoAscend do
                FirePattern("ascend")
                task.wait(1)
            end
        end)
    end
end

function Core.autoCook()
    State.autoCook = not State.autoCook
    SetStatus("Auto Cook: " .. tostring(State.autoCook))
    if State.autoCook then
        task.spawn(function()
            while State.autoCook do
                FirePattern("cook")
                task.wait(1)
            end
        end)
    end
end

function Core.autoCraft()
    State.autoCraft = not State.autoCraft
    SetStatus("Auto Craft: " .. tostring(State.autoCraft))
    if State.autoCraft then
        task.spawn(function()
            while State.autoCraft do
                FirePattern("craft")
                task.wait(1)
            end
        end)
    end
end

function Core.autoOpenPack()
    State.autoOpenPack = not State.autoOpenPack
    SetStatus("Auto Open Pack: " .. tostring(State.autoOpenPack))
    if State.autoOpenPack then
        task.spawn(function()
            while State.autoOpenPack do
                FirePattern("openpack")
                task.wait(1)
            end
        end)
    end
end

function Core.autoCoinShop()
    State.autoCoinShop = not State.autoCoinShop
    SetStatus("Garden Coin Shop: " .. tostring(State.autoCoinShop))
    if State.autoCoinShop then
        task.spawn(function()
            while State.autoCoinShop do
                FirePattern("coinshop")
                task.wait(1.5)
            end
        end)
    end
end

function Core.autoPickPlace()
    State.autoPickPlace = not State.autoPickPlace
    SetStatus("Auto Pick & Place: " .. tostring(State.autoPickPlace))
    if State.autoPickPlace then
        task.spawn(function()
            while State.autoPickPlace do
                FirePattern("pick")
                FirePattern("place")
                task.wait(0.5)
            end
        end)
    end
end

function Core.autoCleansing()
    State.autoCleansing = not State.autoCleansing
    SetStatus("Auto Cleansing: " .. tostring(State.autoCleansing))
    if State.autoCleansing then
        task.spawn(function()
            while State.autoCleansing do
                FirePattern("clean")
                task.wait(1)
            end
        end)
    end
end

function Core.autoBoost()
    State.autoBoost = not State.autoBoost
    SetStatus("Auto Boost Pet: " .. tostring(State.autoBoost))
    if State.autoBoost then
        task.spawn(function()
            while State.autoBoost do
                FirePattern("boost")
                task.wait(1)
            end
        end)
    end
end

function Core.autoHatch()
    State.autoHatch = not State.autoHatch
    SetStatus("Auto Hatch: " .. tostring(State.autoHatch))
    if State.autoHatch then
        task.spawn(function()
            while State.autoHatch do
                FirePattern("hatch")
                FirePattern("egg")
                task.wait(1)
            end
        end)
    end
end

function Core.autoSellEggs()
    State.autoSellEggs = not State.autoSellEggs
    SetStatus("Auto Sell Eggs: " .. tostring(State.autoSellEggs))
    if State.autoSellEggs then
        task.spawn(function()
            while State.autoSellEggs do
                FirePattern("sellegg")
                FirePattern("sell")
                task.wait(1)
            end
        end)
    end
end

function Core.autoGrowth()
    State.autoGrowth = not State.autoGrowth
    SetStatus("Auto Growth: " .. tostring(State.autoGrowth))
    if State.autoGrowth then
        task.spawn(function()
            while State.autoGrowth do
                FirePattern("elephant")
                FirePattern("mutation")
                FirePattern("level")
                task.wait(1.2)
            end
        end)
    end
end

function Core.autoBuyShop()
    State.autoBuyShop = not State.autoBuyShop
    SetStatus("Auto Buy Shop: " .. tostring(State.autoBuyShop))
    if State.autoBuyShop then
        task.spawn(function()
            while State.autoBuyShop do
                FirePattern("buy", "all")
                task.wait(1.5)
            end
        end)
    end
end

function Core.autoBuyMerchant()
    State.autoBuyMerchant = not State.autoBuyMerchant
    SetStatus("Auto Buy Merchant: " .. tostring(State.autoBuyMerchant))
    if State.autoBuyMerchant then
        task.spawn(function()
            while State.autoBuyMerchant do
                FirePattern("merchant", "all")
                FirePattern("traveling")
                task.wait(2)
            end
        end)
    end
end

function Core.autoBuyCosmetics()
    State.autoBuyCosmetics = not State.autoBuyCosmetics
    SetStatus("Auto Buy Cosmetics: " .. tostring(State.autoBuyCosmetics))
    if State.autoBuyCosmetics then
        task.spawn(function()
            while State.autoBuyCosmetics do
                FirePattern("cosmetic", "all")
                FirePattern("crate")
                FirePattern("fence")
                task.wait(2)
            end
        end)
    end
end

--==================================================
-- LIGHTWEIGHT VISUALS
--==================================================
local BOSS_KEYWORDS = {
    "wasp","king","boss","anubis","chimera","cerberus",
    "behemoth","dragon","giant","titan","reaper",
}

local function IsBoss(obj)
    if not State.bossWhitelist then return false end
    local name = obj.Name:lower()
    local parentName = obj.Parent and obj.Parent.Name:lower() or ""
    for _, k in ipairs(BOSS_KEYWORDS) do
        if name:find(k, 1, true) or parentName:find(k, 1, true) then
            return true
        end
    end
    return false
end

local function GetMyPlot()
    local plots = Workspace:FindFirstChild("Plots")
    if not plots then return nil end
    for _, plot in ipairs(plots:GetChildren()) do
        local owner = plot:FindFirstChild("Owner")
        if owner and owner.Value == Player then
            return plot
        end
    end
    return nil
end

local function CleanGarden()
    if not State.hideOtherGardens then return end
    local plots = Workspace:FindFirstChild("Plots")
    if not plots then return end
    local myPlot = GetMyPlot()
    for _, plot in ipairs(plots:GetChildren()) do
        if plot ~= myPlot then
            for _, d in ipairs(plot:GetDescendants()) do
                if not IsBoss(d) then
                    Safe(function()
                        if d:IsA("BasePart") then
                            d.Transparency = 1
                            d.CanCollide = false
                            d.CanQuery = false
                            d.CanTouch = false
                            d.CastShadow = false
                        elseif d:IsA("ParticleEmitter") or d:IsA("Beam")
                            or d:IsA("Trail") or d:IsA("Smoke")
                            or d:IsA("Fire") or d:IsA("Sparkles") then
                            d.Enabled = false
                        elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
                            d.Enabled = false
                        end
                    end)
                end
            end
        end
    end
end

local function CleanMutationVisuals()
    if not State.hideMutations then return end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if not IsBoss(d) then
            Safe(function()
                if d:IsA("ParticleEmitter") or d:IsA("Beam")
                    or d:IsA("Trail") or d:IsA("Sparkles") then
                    d.Enabled = false
                elseif d:IsA("BillboardGui") then
                    local n = d.Name:lower()
                    if n:find("mut") or n:find("kg") or n:find("weight") or n:find("price") then
                        d.Enabled = false
                    end
                end
            end)
        end
    end
end

local function ApplyLighting()
    if not State.lightweight then return end
    Safe(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.Brightness = 2
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.ShadowSoftness = 0
    end)
    for _, d in ipairs(Lighting:GetChildren()) do
        Safe(function()
            if d:IsA("BloomEffect") or d:IsA("BlurEffect")
                or d:IsA("SunRaysEffect") or d:IsA("DepthOfFieldEffect")
                or d:IsA("ColorCorrectionEffect") or d:IsA("Atmosphere") then
                d.Enabled = false
            end
        end)
    end
end

local function ScanVisuals()
    if State.lightweight then ApplyLighting() end
    if State.hideOtherGardens then CleanGarden() end
    if State.hideMutations then CleanMutationVisuals() end
    if State.hideParticles then
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Beam")
                or d:IsA("Trail") or d:IsA("Smoke")
                or d:IsA("Fire") or d:IsA("Sparkles") then
                if not IsBoss(d) then
                    Safe(function() d.Enabled = false end)
                end
            end
        end
    end
end

--==================================================
-- UI BUILDER HELPERS
--==================================================
local function ClearContent()
    for _, v in ipairs(Content:GetChildren()) do
        if v:IsA("GuiObject") then v:Destroy() end
    end
end

local function AddHeader(text, order)
    local h = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = order
    }, Content)
    return h
end

local function AddCard(order, height)
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = order
    }, Content)
    Corner(card, 10)
    Stroke(card, 0.5, 1)
    return card
end

local function AddRow(parent, label, value, order)
    local row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
        LayoutOrder = order or 1
    }, parent)
    Create("TextLabel", {
        Size = UDim2.new(0.45, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = label,
        TextColor3 = C.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    local val = Create("TextLabel", {
        Position = UDim2.new(0.45, 0, 0, 0),
        Size = UDim2.new(0.55, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = C.Text,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, row)
    return val
end

local function AddActionButton(text, callback, order, height)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, height or 38),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        Text = "  " .. text,
        TextColor3 = C.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = order
    }, Content)
    Corner(btn, 9)
    Stroke(btn, 0.55, 1)

    btn.MouseEnter:Connect(function()
        Tween(btn, 0.12, { BackgroundColor3 = C.CardHover })
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, 0.12, { BackgroundColor3 = C.Card })
    end)

    btn.MouseButton1Click:Connect(function()
        Safe(callback)
    end)
    return btn
end

local function AddToggle(text, getter, setter, order)
    local card = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = order
    }, Content)
    Corner(card, 9)
    Stroke(card, 0.55, 1)

    Create("TextLabel", {
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -80, 1, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    local sw = Create("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(42, 22),
        BackgroundColor3 = C.CardHover,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false
    }, card)
    Corner(sw, 12)

    local knob = Create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.fromRGB(230, 230, 230),
        BorderSizePixel = 0
    }, sw)
    Corner(knob, 9)

    local function refresh()
        local on = getter()
        sw.BackgroundColor3 = on and C.AccentOn or C.CardHover
        Tween(knob, 0.12, {
            Position = on and UDim2.new(1, -19, 0, 3) or UDim2.fromOffset(3, 3)
        })
    end

    sw.MouseButton1Click:Connect(function()
        setter(not getter())
        refresh()
    end)
    refresh()
    return card
end

local function AddStatusBar(order)
    local bar = Create("Frame", {
        Name = "StatusBar",
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        LayoutOrder = order
    }, Content)
    local label = Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "» Ready.",
        TextColor3 = C.Muted,
        TextSize = 10,
        Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left
    }, bar)
    return bar
end

--==================================================
-- PAGES
--==================================================
local Pages = {}

Pages["Info"] = function()
    AddHeader("SYSX HUB Information", 1)
    local info = AddCard(2, 108)
    Create("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, info)
    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 14),
        PaddingRight = UDim.new(0, 14),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4)
    }, info)

    AddRow(info, "Developer", CONFIG.Developer, 1)
    AddRow(info, "Version", CONFIG.Version, 2)
    AddRow(info, "Discord", CONFIG.Discord, 3)

    AddHeader("Player Information", 3)
    local playerInfo = AddCard(4, 52)
    Create("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, playerInfo)
    Create("UIPadding", {
        PaddingLeft = UDim.new(0, 14),
        PaddingRight = UDim.new(0, 14),
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 4)
    }, playerInfo)
    AddRow(playerInfo, "Username", Player.Name, 1)
    AddRow(playerInfo, "Balance", "Detecting...", 2)

    AddActionButton("Copy Discord Link", function()
        if setclipboard then
            setclipboard(CONFIG.Discord)
            SetStatus("Discord copied.")
        end
    end, 5)

    AddActionButton("Copy Job ID", function()
        if setclipboard then
            setclipboard(game.JobId)
            SetStatus("Job ID copied.")
        end
    end, 6)

    AddStatusBar(7)
end

Pages["Farm"] = function()
    local order = 1
    AddHeader("Farm Controls", order); order = order + 1
    AddToggle("Auto Collect", function() return State.autoCollect end, Core.autoCollect, order); order = order + 1
    AddToggle("Auto Plants", function() return State.autoPlant end, Core.autoPlant, order); order = order + 1
    AddToggle("Auto Water", function() return State.autoWater end, Core.autoWater, order); order = order + 1
    AddToggle("Auto Trowel", function() return State.autoTrowel end, Core.autoTrowel, order); order = order + 1
    AddToggle("Auto Sprinkler", function() return State.autoSprinkler end, Core.autoSprinkler, order); order = order + 1
    AddToggle("Auto Shovel", function() return State.autoShovel end, Core.autoShovel, order); order = order + 1

    AddHeader("Automation", order); order = order + 1
    AddToggle("Auto Ascend", function() return State.autoAscend end, Core.autoAscend, order); order = order + 1
    AddToggle("Auto Cook", function() return State.autoCook end, Core.autoCook, order); order = order + 1
    AddToggle("Auto Craft", function() return State.autoCraft end, Core.autoCraft, order); order = order + 1
    AddToggle("Auto Open Pack", function() return State.autoOpenPack end, Core.autoOpenPack, order); order = order + 1
    AddToggle("Garden Coin Shop", function() return State.autoCoinShop end, Core.autoCoinShop, order); order = order + 1

    AddStatusBar(order)
end

Pages["Pet"] = function()
    local order = 1
    AddHeader("Pet Controls", order); order = order + 1
    AddToggle("Auto Pick & Place", function() return State.autoPickPlace end, Core.autoPickPlace, order); order = order + 1
    AddToggle("Auto Cleansing Pet", function() return State.autoCleansing end, Core.autoCleansing, order); order = order + 1
    AddToggle("Auto Boost Pet", function() return State.autoBoost end, Core.autoBoost, order); order = order + 1

    AddHeader("Hatch", order); order = order + 1
    AddToggle("Auto Hatch", function() return State.autoHatch end, Core.autoHatch, order); order = order + 1
    AddToggle("Auto Sell Eggs", function() return State.autoSellEggs end, Core.autoSellEggs, order); order = order + 1

    AddStatusBar(order)
end

Pages["Growth"] = function()
    local order = 1
    AddHeader("Auto Growth", order); order = order + 1
    AddToggle("Auto Growth", function() return State.autoGrowth end, Core.autoGrowth, order); order = order + 1

    AddActionButton("Step 1: Elephant", function()
        FirePattern("elephant")
        SetStatus("Elephant fired.")
    end, order); order = order + 1

    AddActionButton("Step 2: Mutation", function()
        FirePattern("mutation")
        SetStatus("Mutation fired.")
    end, order); order = order + 1

    AddActionButton("Step 3: Leveling", function()
        FirePattern("level")
        SetStatus("Leveling fired.")
    end, order); order = order + 1

    AddStatusBar(order)
end

Pages["Event"] = function()
    local order = 1
    AddHeader("Event Shop", order); order = order + 1
    AddToggle("Auto Buy Shop", function() return State.autoBuyShop end, Core.autoBuyShop, order); order = order + 1
    AddToggle("Auto Buy Traveling Merchant", function() return State.autoBuyMerchant end, Core.autoBuyMerchant, order); order = order + 1
    AddToggle("Auto Buy Cosmetics", function() return State.autoBuyCosmetics end, Core.autoBuyCosmetics, order); order = order + 1

    AddActionButton("Copy Discord Link", function()
        if setclipboard then
            setclipboard(CONFIG.Discord)
            SetStatus("Discord copied.")
        end
    end, order); order = order + 1

    AddStatusBar(order)
end

Pages["Inventory"] = function()
    local order = 1
    AddHeader("Inventory", order); order = order + 1
    AddActionButton("Refresh Remote Cache", function()
        ScanRemotes()
        SetStatus("Remote cache refreshed.")
    end, order); order = order + 1
    AddActionButton("Auto Sell All", function()
        FirePattern("sell", "all")
        SetStatus("Sell all fired.")
    end, order); order = order + 1
    AddStatusBar(order)
end

Pages["Misc"] = function()
    local order = 1
    AddHeader("Visual", order); order = order + 1
    AddToggle("Lightweight Mode", function() return State.lightweight end, function(v) State.lightweight = v; SetStatus("Lightweight: " .. tostring(v)) end, order); order = order + 1
    AddToggle("Hide Other Gardens", function() return State.hideOtherGardens end, function(v) State.hideOtherGardens = v; SetStatus("Hide Gardens: " .. tostring(v)) end, order); order = order + 1
    AddToggle("Hide Mutations", function() return State.hideMutations end, function(v) State.hideMutations = v; SetStatus("Hide Mutations: " .. tostring(v)) end, order); order = order + 1
    AddToggle("Hide Particles", function() return State.hideParticles end, function(v) State.hideParticles = v; SetStatus("Hide Particles: " .. tostring(v)) end, order); order = order + 1
    AddToggle("Boss Whitelist", function() return State.bossWhitelist end, function(v) State.bossWhitelist = v; SetStatus("Boss Whitelist: " .. tostring(v)) end, order); order = order + 1

    AddHeader("Server", order); order = order + 1
    AddActionButton("Rejoin", function()
        TeleportService:Teleport(game.PlaceId, Player)
    end, order); order = order + 1

    AddActionButton("Server Hop", function()
        local ok, body = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(
                "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100"
            ))
        end)
        if ok and body and body.data then
            for _, s in ipairs(body.data) do
                if s.id ~= game.JobId then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, Player)
                    return
                end
            end
            SetStatus("No other server.")
        else
            SetStatus("Server hop failed.")
        end
    end, order); order = order + 1

    AddActionButton("Copy Job ID", function()
        if setclipboard then
            setclipboard(game.JobId)
            SetStatus("Job ID copied.")
        end
    end, order); order = order + 1

    AddStatusBar(order)
end

--==================================================
-- TAB SYSTEM
--==================================================
local TabOrder = {"Info","Farm","Pet","Growth","Event","Inventory","Misc"}
local TabButtons = {}

local function RenderPage(name)
    ClearContent()
    local page = Pages[name]
    if page then Safe(page) end
    for n, b in pairs(TabButtons) do
        local active = (n == name)
        b.BackgroundColor3 = active and C.AccentOn or C.Surface
        b.TextColor3 = active and C.Text or C.Muted
    end
end

for i, name in ipairs(TabOrder) do
    local btn = Create("TextButton", {
        Size = UDim2.fromOffset(96, 26),
        BackgroundColor3 = C.Surface,
        BorderSizePixel = 0,
        Text = name,
        TextColor3 = C.Muted,
        TextSize = 11,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        LayoutOrder = i
    }, TabBarScroll)
    Corner(btn, 7)
    Stroke(btn, 0.7, 1)

    btn.MouseButton1Click:Connect(function()
        RenderPage(name)
    end)
    TabButtons[name] = btn
end

--==================================================
-- RESPONSIVE SIZE
--==================================================
local Camera = workspace.CurrentCamera
local function UpdateScale()
    Camera = workspace.CurrentCamera
    if not Camera then return end
    local viewport = Camera.ViewportSize
    local widthScale = (viewport.X - 24) / CONFIG.DashboardSize.X
    local heightScale = (viewport.Y - 32) / CONFIG.DashboardSize.Y
    MainScale.Scale = math.clamp(math.min(widthScale, heightScale, 1), 0.65, 1)
end
UpdateScale()
if Camera then
    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

--==================================================
-- DRAG SYSTEM
--==================================================
local function MakeDraggable(object, dragArea)
    local dragging = false
    local startPointer
    local startPosition

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPointer = input.Position
            startPosition = object.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - startPointer
            object.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

MakeDraggable(Main, Header)

--==================================================
-- FLOATING LOGO (draggable + click to restore)
--==================================================
local FloatingLogo = Create("ImageButton", {
    Name = "SYSX_FloatingLogo",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -20, 0, 20),
    Size = UDim2.fromOffset(52, 52),
    BackgroundColor3 = C.Card,
    Image = CONFIG.Logo,
    ScaleType = Enum.ScaleType.Fit,
    Visible = false,
    AutoButtonColor = false
}, ScreenGui)
Corner(FloatingLogo, 50)
Stroke(FloatingLogo, 0.1, 1)

local floatingDragging = false
local floatingMoved = false
local floatingStart
local floatingPosition

FloatingLogo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        floatingDragging = true
        floatingMoved = false
        floatingStart = input.Position
        floatingPosition = FloatingLogo.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                floatingDragging = false
                if not floatingMoved then
                    FloatingLogo.Visible = false
                    Main.Visible = true
                    Main.BackgroundTransparency = 1
                    Tween(Main, 0.22, { BackgroundTransparency = 0 })
                end
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not floatingDragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - floatingStart
        if delta.Magnitude > 5 then
            floatingMoved = true
        end
        FloatingLogo.Position = UDim2.new(
            floatingPosition.X.Scale,
            floatingPosition.X.Offset + delta.X,
            floatingPosition.Y.Scale,
            floatingPosition.Y.Offset + delta.Y
        )
    end
end)

--==================================================
-- MINIMIZE AND CLOSE
--==================================================
MinimizeButton.MouseButton1Click:Connect(function()
    Main.Visible = false
    FloatingLogo.Visible = true
end)

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

--==================================================
-- VISUAL LOOP
--==================================================
task.spawn(function()
    while task.wait(2) do
        if State.lightweight
            or State.hideOtherGardens
            or State.hideMutations
            or State.hideParticles then
            ScanVisuals()
        end
    end
end)

--==================================================
-- LOADING SEQUENCE
--==================================================
local LoadingSteps = {
    { Text = "Loading Lua environment...", Log = "[SYSX] Initializing Lua environment", Progress = 10 },
    { Text = "Installing visual components...", Log = "[SYSX] Preparing visual components", Progress = 22 },
    { Text = "Installing GUI...", Log = "[SYSX] Building user interface", Progress = 36 },
    { Text = "Loading configuration...", Log = "[SYSX] Reading configuration", Progress = 49 },
    { Text = "Installing data handler...", Log = "[SYSX] Preparing player data handler", Progress = 63 },
    { Text = "Getting player data...", Log = "[SYSX] Reading player information", Progress = 77 },
    { Text = "Synchronizing dashboard...", Log = "[SYSX] Synchronizing dashboard", Progress = 91 },
    { Text = "SYSX HUB successfully loaded.", Log = "[SYSX] Initialization complete", Progress = 100 }
}

local function SetLoadingStep(step)
    Tween(LoaderSubtitle, 0.12, { TextTransparency = 1 })
    Tween(LoaderLog, 0.12, { TextTransparency = 1 })
    task.wait(0.13)

    LoaderSubtitle.Text = step.Text
    LoaderLog.Text = step.Log
    ProgressText.Text = tostring(step.Progress) .. "%"

    Tween(LoaderSubtitle, 0.18, { TextTransparency = 0 })
    Tween(LoaderLog, 0.18, { TextTransparency = 0 })
    Tween(ProgressBar, 0.32, { Size = UDim2.new(step.Progress / 100, 0, 1, 0) })
end

task.spawn(function()
    for _, step in ipairs(LoadingSteps) do
        SetLoadingStep(step)
        task.wait(0.42)
    end
    task.wait(0.35)

    Main.Visible = true
    Main.BackgroundTransparency = 1
    MainScale.Scale = MainScale.Scale * 0.96

    Tween(Main, 0.35, { BackgroundTransparency = 0 })
    Tween(MainScale, 0.35, { Scale = MainScale.Scale / 0.96 })
    Tween(Loader, 0.35, { BackgroundTransparency = 1 })

    task.wait(0.4)
    if Loader then Loader:Destroy() end

    RenderPage("Info")
end)

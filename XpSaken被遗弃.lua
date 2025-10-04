local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

-- 初始化环境变量
_env = {
    SpeedBoost = false,
    SpeedBoostValue = 1,
    NoStun = false,
    Fullbright = false,
    Brightness = 0,
    GlobalShadows = false,
    NoFog = false
}

-- 体力系统设置
local StaminaSettings = {
    MaxStamina = 100,      -- 最大体力值
    StaminaGain = 25,      -- 体力恢复速度
    StaminaLoss = 10,      -- 体力消耗速度
    SprintSpeed = 28,      -- 奔跑速度
    InfiniteGain = 9999    -- 无限体力恢复速度
}

-- 体力控制开关
local SettingToggles = {
    MaxStamina = true,
    StaminaGain = true,
    StaminaLoss = true,
    SprintSpeed = true
}

WindUI:Popup({
    Title = "欢迎使用XP KFI Script",
    Icon = "sparkles",
    Content = "尊敬的XP KFI用户👑,祝你天天开心",
    Buttons = {
        {
            Title = "启动XP KFI",
            Icon = "arrow-right",
            Variant = "Primary",
            Callback = function()
                print("启动XP")
                -- 创建主窗口
                createMainWindow()
            end
        }
    }
})

local UserGui = Instance.new("ScreenGui", game.CoreGui)
local UICorner = Instance.new("UICorner")
local BackgroundRect = Instance.new("Frame", UserGui)
local RectGradient = Instance.new("UIGradient")
local UserLabel = Instance.new("TextLabel", UserGui)
local TextGradient = Instance.new("UIGradient")

UserGui.Name = "UserGui"
UserGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
UserGui.Enabled = true

BackgroundRect.Name = "BackgroundRect"
BackgroundRect.BackgroundColor3 = Color3.new(0, 0, 0)
BackgroundRect.BackgroundTransparency = 1
BackgroundRect.BorderSizePixel = 0
BackgroundRect.Position = UDim2.new(0.7, 0, 0.02, 0)
BackgroundRect.Size = UDim2.new(0, 220, 0, 70)
BackgroundRect.ZIndex = 1

UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = BackgroundRect

RectGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 127, 0)),
    ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.30, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.60, Color3.fromRGB(139, 0, 255)),
    ColorSequenceKeypoint.new(0.70, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.80, Color3.fromRGB(255, 127, 0)),
    ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 255, 0))
}
RectGradient.Rotation = 10
RectGradient.Parent = BackgroundRect

UserLabel.Name = "UserLabel"
UserLabel.BackgroundTransparency = 1 -- 背景透明度
UserLabel.Position = UDim2.new(0.7, 0, 0.02, 0)
UserLabel.Size = UDim2.new(0, 220, 0, 70)
UserLabel.Font = Enum.Font.GothamSemibold
UserLabel.Text = "XpSaken 限免版用户：" .. game.Players.LocalPlayer.Name
UserLabel.TextColor3 = Color3.new(1, 1, 1)
UserLabel.TextTransparency = 0
UserLabel.TextScaled = false
UserLabel.TextSize = 16 --字体大小
UserLabel.TextWrapped = true
UserLabel.Visible = true
UserLabel.ZIndex = 2

TextGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 127, 0)),
    ColorSequenceKeypoint.new(0.20, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(0.30, Color3.fromRGB(0, 255, 0)),
    ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 0, 255)),
    ColorSequenceKeypoint.new(0.60, Color3.fromRGB(139, 0, 255)),
    ColorSequenceKeypoint.new(0.70, Color3.fromRGB(255, 0, 0)),
    ColorSequenceKeypoint.new(0.80, Color3.fromRGB(255, 127, 0)),
    ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 255, 0)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 255, 0))
}
TextGradient.Rotation = 10
TextGradient.Parent = UserLabel

local TweenService = game:GetService("TweenService")
local tweenInfo = TweenInfo.new(7, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1)
TweenService:Create(RectGradient, tweenInfo, {Rotation = 360}):Play()
TweenService:Create(TextGradient, tweenInfo, {Rotation = 360}):Play()

-- 辅助函数：递归查找子对象
local function findFirstChildRecursive(parent, name)
    if parent.Name == name then
        return parent
    end

    for _, child in ipairs(parent:GetChildren()) do
        local result = findFirstChildRecursive(child, name)
        if result then
            return result
        end
    end

    return nil
end

-- 获取游戏体力模块
local function GetSprintingModule()
    -- 尝试多种可能的路径
    local possiblePaths = {
        ReplicatedStorage:FindFirstChild("Systems") and ReplicatedStorage.Systems:FindFirstChild("Character") and ReplicatedStorage.Systems.Character:FindFirstChild("Game") and ReplicatedStorage.Systems.Character.Game:FindFirstChild("Sprinting"),
        ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Character") and ReplicatedStorage.Modules.Character:FindFirstChild("Sprinting"),
        ReplicatedStorage:FindFirstChild("Sprinting")
    }

    for _, module in ipairs(possiblePaths) do
        if module then
            return require(module)
        end
    end

    warn("无法找到体力模块!")
    return nil
end

function createMainWindow()
    local LocalPlayer = Players.LocalPlayer
    local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = Character:WaitForChild("HumanoidRootPart")
    local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

    -- 声明所有线程控制变量
    local teleportMedkitThread, teleportColaThread, medkitThread, colaThread
    local autoTeleportMedkitEnabled, autoTeleportColaEnabled, autoMedkitEnabled, autoColaEnabled
    
    local Window = WindUI:CreateWindow({
        Title = "XpSaken / XP KFI Hub",
        Icon = "rbxassetid://4483362748",
        IconTransparency = 0.5,
        IconThemed = true,
        Author = "XP Team",
        Folder = "CloudHub",
        Size = UDim2.fromOffset(400, 300),
        Transparent = true,
        Theme = "Light",
        User = {
            Enabled = true,
            Callback = function() print("clicked") end,
            Anonymous = false
        },
        SideBarWidth = 200,
        ScrollBarEnabled = true,
        Background = "rbxassetid://73416826039813"
    })
    Window:Tag({
        Title = "XP用户",
        Color = Color3.fromHex("#30ff6a")
    })
    Window:Tag({
        Title = "限免版",
        Color = Color3.fromHex("#315dff")
    })
    local TimeTag = Window:Tag({
        Title = "持续更新",
        Color = Color3.fromHex("#000000")
    })
    Window:EditOpenButton({
        Title = "XP KFI",
        Icon = "star",
        CornerRadius = UDim.new(0,16),
        StrokeThickness = 2,
        Color = ColorSequence.new(
            Color3.fromHex("FF0F7B"),
            Color3.fromHex("F89B29")
        ),
        Draggable = true,
    })

    -- 添加彩虹边框效果
    Window:EditOpenButton({
        StrokeColor = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),     -- 红色
            ColorSequenceKeypoint.new(0.2, Color3.fromRGB(255, 165, 0)), -- 橙色
            ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 255, 0)), -- 黄色
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 255, 0)),   -- 绿色
            ColorSequenceKeypoint.new(0.8, Color3.fromRGB(0, 0, 255)),   -- 蓝色
            ColorSequenceKeypoint.new(1, Color3.fromRGB(128, 0, 128))    -- 紫色
        }),
        StrokeThickness = 3,  -- 增加边框厚度
    })

    local MainTab = Window:Tab({
        Title = "主页",
        Icon = "zap",
        Locked = false,
    })

    MainTab:Paragraph({
        Title = "欢迎使用 XPSaken",
        Desc = "加入QQ群获取最新消息 951740588",
        Image = "rbxassetid://114477834305321",
        ImageSize = 42,
        Thumbnail = "rbxassetid://96291371536118",
        ThumbnailSize = 120
    })

    MainTab:Paragraph({
        Title = "更新日志",
        Desc = "[+]将基础功能更新,修改移速的功能 修改绘制的功能[无bug]",
    })
    
    local Tab = Window:Tab({
        Title = "基础功能",
        Icon = "drama",
        Locked = false,
    })
    
    -- 防眩晕功能
    local function setupNoStun()
        LocalPlayer.Character.Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if _env.NoStun and LocalPlayer.Character.Humanoid.WalkSpeed < 16 then
                LocalPlayer.Character.Humanoid.WalkSpeed = 16
            end
        end)
        LocalPlayer.CharacterAdded:Connect(function()
            LocalPlayer.Character.Humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
                if _env.NoStun and LocalPlayer.Character.Humanoid.WalkSpeed < 16 then
                    LocalPlayer.Character.Humanoid.WalkSpeed = 16
                end
            end)
        end)
    end
    
    -- 速度提升功能
    local function setupSpeedBoost()
        if _env.SpeedBoost then
            while _env.SpeedBoost and task.wait() do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame +
                    LocalPlayer.Character.Humanoid.MoveDirection * _env.SpeedBoostValue
                    LocalPlayer.Character.HumanoidRootPart.CanCollide = true
                end
            end
        end
    end
    
    local Slider = Tab:Slider({
        Title = "移速调节",
        Value = {
            Min = 0,
            Max = 3,
            Default = 1,
        },
        Increment = 1,
        Callback = function(v)
            _env.SpeedBoostValue = v
        end
    })
    
    local Toggle = Tab:Toggle({
        Title = "启动速度",
        Desc = "喵喵喵",
        Locked = false,
        Callback = function(v)
            _env.SpeedBoost = v
            if v then
                task.spawn(setupSpeedBoost)
            end
        end
    })

    local Toggle2 = Tab:Toggle({
        Title = "去除前摇与后摇",
        Desc = "FIN",
        Locked = false,
        Callback = function(v)
            _env.NoStun = v
            if v then
                setupNoStun()
            end
        end
    })

    local Toggle3 = Tab:Toggle({
        Title = "显示局内聊天框",
        Desc = "FIN",
        Locked = false,
        Callback = function(state)
            if TextChatService:FindFirstChild("ChatWindowConfiguration") then
                TextChatService.ChatWindowConfiguration.Enabled = state
            end
        end
    })
    
    -- 高亮和光照设置
    local function setupLighting()
        if not Lighting:GetAttribute("FogStart") then
            Lighting:SetAttribute("FogStart", Lighting.FogStart)
        end
        if not Lighting:GetAttribute("FogEnd") then
            Lighting:SetAttribute("FogEnd", Lighting.FogEnd)
        end

        Lighting.FogStart = _env.NoFog and 0 or Lighting:GetAttribute("FogStart")
        Lighting.FogEnd = _env.NoFog and math.huge or Lighting:GetAttribute("FogEnd")

        local fog = Lighting:FindFirstChildOfClass("Atmosphere")
        if fog then
            if not fog:GetAttribute("Density") then
                fog:SetAttribute("Density", fog.Density)
            end
            fog.Density = _env.NoFog and 0 or fog:GetAttribute("Density")
        end

        if _env.Fullbright then
            Lighting.OutdoorAmbient = Color3.new(1,1,1)
            Lighting.Brightness = _env.Brightness or 0
            Lighting.GlobalShadows = not _env.GlobalShadows
        else
            Lighting.OutdoorAmbient = Color3.fromRGB(55,55,55)
            Lighting.Brightness = 0
            Lighting.GlobalShadows = true
        end
    end
    
    local Toggle4 = Tab:Toggle({
        Title = "启用高亮",
        Desc = "FIN",
        Locked = false,
        Callback = function(v)
            _env.Fullbright = v
            if v then
                RunService.RenderStepped:Connect(setupLighting)
            else
                setupLighting()
            end
        end
    })
    
    local Slider2 = Tab:Slider({
        Title = "亮度调节",
        Value = {
            Min = 0,
            Max = 5,
            Default = 0,
        },
        Increment = 1,
        Callback = function(v)
            _env.Brightness = v
            setupLighting()
        end
    })
    
    local Toggle5 = Tab:Toggle({
        Title = "去除阴影",
        Desc = "FIN",
        Locked = false,
        Callback = function(v)
            _env.GlobalShadows = v
            setupLighting()
        end
    })
    
    local Toggle6 = Tab:Toggle({
        Title = "去除迷雾",
        Desc = "FIN",
        Locked = false,
        Callback = function(v)
            _env.NoFog = v
            setupLighting()
        end
    })
    
    -- 体力功能标签页
    local Tab2 = Window:Tab({
        Title = "体力功能",
        Icon = "activity",
        Locked = false,
    })

    -- 实时更新体力设置
    task.spawn(function()
        while true do
            local m = GetSprintingModule()
            if m then
                for key, value in pairs(StaminaSettings) do
                    if SettingToggles[key] then
                        m[key] = value
                    end
                end
            end
            task.wait(0.5)
        end
    end)

    -- 无限体力功能
    local bai = {Spr = false}
    local connection

    local Toggle7 = Tab2:Toggle({
        Title = "无限体力",
        Desc = "开启后体力不会消耗",
        Locked = false,
        Callback = function(state)
            bai.Spr = state
            local Sprinting = GetSprintingModule()

            if not Sprinting then
                warn("无法找到体力模块!")
                return
            end

            if state then
                Sprinting.StaminaLoss = 0
                Sprinting.StaminaGain = StaminaSettings.InfiniteGain or 9999

                if connection then connection:Disconnect() end
                connection = RunService.Heartbeat:Connect(function()
                    if not bai.Spr then return end
                    Sprinting.StaminaLoss = 0
                    Sprinting.StaminaGain = StaminaSettings.InfiniteGain or 9999
                end)
            else
                Sprinting.StaminaLoss = StaminaSettings.StaminaLoss or 10
                Sprinting.StaminaGain = StaminaSettings.StaminaGain or 25

                if connection then
                    connection:Disconnect()
                    connection = nil
                end
            end
        end
    })

    -- 体力控制开关
    Tab2:Toggle({
        Title = "启用体力大小调节",
        Default = true,
        Callback = function(Value)
            SettingToggles.MaxStamina = Value
        end
    })

    Tab2:Toggle({
        Title = "启用体力恢复调节",
        Default = true,
        Callback = function(Value)
            SettingToggles.StaminaGain = Value
        end
    })

    Tab2:Toggle({
        Title = "启用体力消耗调节",
        Default = true,
        Callback = function(Value)
            SettingToggles.StaminaLoss = Value
        end
    })

    Tab2:Toggle({
        Title = "启用奔跑速度调节",
        Default = true,
        Callback = function(Value)
            SettingToggles.SprintSpeed = Value
        end
    })

    -- 体力参数调节
    Tab2:Slider({
        Title = "无限体力恢复速度",
        Value = {
            Min = 0,
            Max = 50000,
            Default = 9999,
        },
        Increment = 1,
        Callback = function(Value)
            StaminaSettings.InfiniteGain = Value
        end
    })

    Tab2:Slider({
        Title = "体力大小",
        Value = {
            Min = 0,
            Max = 99999,
            Default = 100,
        },
        Increment = 1,
        Callback = function(Value)
            StaminaSettings.MaxStamina = Value
        end
    })

    Tab2:Slider({
        Title = "体力恢复",
        Value = {
            Min = 0,
            Max = 250,
            Default = 25,
        },
        Increment = 1,
        Callback = function(Value)
            StaminaSettings.StaminaGain = Value
        end
    })

    Tab2:Slider({
        Title = "体力消耗",
        Value = {
            Min = 0,
            Max = 100,
            Default = 10,
        },
        Increment = 1,
        Callback = function(Value)
            StaminaSettings.StaminaLoss = Value
        end
    })

    Tab2:Slider({
        Title = "奔跑速度",
        Value = {
            Min = 0,
            Max = 200,
            Default = 28,
        },
        Increment = 1,
        Callback = function(Value)
            StaminaSettings.SprintSpeed = Value
        end
    })

    -- 其他标签页保持不变...
    local Tab3 = Window:Tab({
        Title = "自动收取物品",
        Icon = "package",
        Locked = false,
    })
    
    -- 医疗包传送功能
    local function teleportMedkit()
        while autoTeleportMedkitEnabled and task.wait(0.5) do
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local humanoidRootPart = character.HumanoidRootPart

                local medkit = workspace:FindFirstChild("Map", true)
                if medkit then
                    medkit = medkit:FindFirstChild("Ingame", true)
                    if medkit then
                        medkit = medkit:FindFirstChild("Medkit", true)
                        if medkit then
                            local itemRoot = medkit:FindFirstChild("ItemRoot", true)
                            if itemRoot then
                                itemRoot.CFrame = humanoidRootPart.CFrame + humanoidRootPart.CFrame.LookVector * 3

                                local prompt = itemRoot:FindFirstChild("ProximityPrompt", true)
                                if prompt then
                                    fireproximityprompt(prompt)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    local Toggle8 = Tab3:Toggle({
        Title = "医疗包传送且获取",
        Desc = "FIN",
        Locked = false,
        Callback = function(state)
            autoTeleportMedkitEnabled = state

            if autoTeleportMedkitEnabled then
                teleportMedkitThread = task.spawn(teleportMedkit)
            elseif teleportMedkitThread then
                task.cancel(teleportMedkitThread)
                teleportMedkitThread = nil
            end
        end
    })
    
    -- 可乐罐传送功能
    local function teleportCola()
        while autoTeleportColaEnabled and task.wait(0.5) do
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local humanoidRootPart = character.HumanoidRootPart

                local cola = workspace:FindFirstChild("Map", true)
                if cola then
                    cola = cola:FindFirstChild("Ingame", true)
                    if cola then
                        cola = cola:FindFirstChild("BloxyCola", true)
                        if cola then
                            local itemRoot = cola:FindFirstChild("ItemRoot", true)
                            if itemRoot then
                                itemRoot.CFrame = humanoidRootPart.CFrame + humanoidRootPart.CFrame.LookVector * 3

                                local prompt = itemRoot:FindFirstChild("ProximityPrompt", true)
                                if prompt then
                                    fireproximityprompt(prompt)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    
    local Toggle9 = Tab3:Toggle({
        Title = "可乐罐传送且获取",
        Desc = "FIN",
        Locked = false,
        Callback = function(state)
            autoTeleportColaEnabled = state

            if autoTeleportColaEnabled then
                teleportColaThread = task.spawn(teleportCola)
            elseif teleportColaThread then
                task.cancel(teleportColaThread)
                teleportColaThread = nil
            end
        end
    })
    
    -- 自动互动医疗包功能
    local function autoMedkit()
        while autoMedkitEnabled and task.wait(0.5) do
            local medkit = workspace:FindFirstChild("Map", true)
            if medkit then
                medkit = medkit:FindFirstChild("Ingame", true)
                if medkit then
                    medkit = medkit:FindFirstChild("Medkit", true)
                    if medkit then
                        local itemRoot = medkit:FindFirstChild("ItemRoot", true)
                        if itemRoot then
                            local prompt = itemRoot:FindFirstChild("ProximityPrompt", true)
                            if prompt then
                                fireproximityprompt(prompt)
                            end
                        end
                    end
                end
            end
        end
    end
    
    local Toggle10 = Tab3:Toggle({
        Title = "自动互动医疗包",
        Desc = "不关上无法丢弃💀",
        Locked = false,
        Callback = function(state)
            autoMedkitEnabled = state

            if autoMedkitEnabled then
                medkitThread = task.spawn(autoMedkit)
            elseif medkitThread then
                task.cancel(medkitThread)
                medkitThread = nil
            end
        end
    })
    
    -- 自动互动可乐罐功能
    local function autoCola()
        while autoColaEnabled and task.wait(0.5) do
            local cola = workspace:FindFirstChild("Map", true)
            if cola then
                cola = cola:FindFirstChild("Ingame", true)
                if cola then
                    cola = cola:FindFirstChild("BloxyCola", true)
                    if cola then
                        local itemRoot = cola:FindFirstChild("ItemRoot", true)
                        if itemRoot then
                            local prompt = itemRoot:FindFirstChild("ProximityPrompt", true)
                            if prompt then
                                fireproximityprompt(prompt)
                            end
                        end
                    end
                end
            end
        end
    end
    
    local Toggle11 = Tab3:Toggle({
        Title = "自动互动可乐罐",
        Desc = "不关上无法丢弃💀",
        Locked = false,
        Callback = function(state)
            autoColaEnabled = state

            if autoColaEnabled then
                colaThread = task.spawn(autoCola)
            elseif colaThread then
                task.cancel(colaThread)
                colaThread = nil
            end
        end
    })
    
    local Tab4 = Window:Tab({
        Title = "修发动机",
        Icon = "settings",
        Locked = false,
    })
    
    local Toggle12 = Tab4:Toggle({
        Title = "自动修机",
        Desc = "FIN",
        Locked = false,
        Callback = function(state)
            _G.BTE = state
            _G.REP = _G.REP or 1.80
            local function RepairGenerators()
                local map = workspace:FindFirstChild("Map")
                local ingame = map and map:FindFirstChild("Ingame")
                local currentMap = ingame and ingame:FindFirstChild("Map")
                if currentMap then
                    for _, obj in ipairs(currentMap:GetChildren()) do
                        if obj.Name == "Generator" and obj:FindFirstChild("Progress") and obj.Progress.Value < 100 then
                            local remote = obj:FindFirstChild("Remotes") and obj.Remotes:FindFirstChild("RE")
                            if remote then
                                remote:FireServer()
                            end
                        end
                    end
                end
            end
            if state then
                task.spawn(function()
                    while _G.BTE do
                        RepairGenerators()
                        task.wait(_G.REP)
                    end
                end)
            end
        end
    })
    
    local Tab5 = Window:Tab({
        Title = "绘制",
        Icon = "eye",
        Locked = false,
    })
    
    local Button = Tab5:Button({
        Title = "一键绘制",
        Desc = "绘制幸存者 杀手 发电机",
        Locked = false,
        Callback = function()
            local sur = workspace.Players.Survivors
            local kil = workspace.Players.Killers
            local spe = workspace.Players.Spectating
            local ing = workspace.Map.Ingame
            print("By Syndrome")
            local function survivoresp(char)
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(2, 0, 0.5, 0)
                billboard.StudsOffset = Vector3.new(0, 1.25, 0)
                billboard.Adornee = char.Head
                billboard.Parent = char.Head
                billboard.AlwaysOnTop = true
                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1, 0, 1, 0)
                textLabel.Position = UDim2.new(0, 1, 0, 1)
                textLabel.BackgroundTransparency = 1
                textLabel.TextScaled = true
                textLabel.Text = "血量: "..char.Humanoid.Health.."/"..char.Humanoid.MaxHealth
                textLabel.TextColor3 = Color3.fromRGB(255, 100, 28)
                textLabel.Font = Enum.Font.Arcade
                textLabel.Parent = billboard
                local charnamebill = Instance.new("BillboardGui")
                charnamebill.Size = UDim2.new(9, 0, 1, 0)
                charnamebill.StudsOffset = Vector3.new(0, 2, 0)
                charnamebill.Adornee = char.Head
                charnamebill.Parent = char.Head
                charnamebill.AlwaysOnTop = true
                local charnametext = Instance.new("TextLabel")
                charnametext.Size = UDim2.new(1, 0, 1, 0)
                charnametext.Position = UDim2.new(0, 1, 0, 1)
                charnametext.BackgroundTransparency = 1
                charnametext.TextScaled = true
                charnametext.Text = char.Name
                charnametext.TextColor3 = Color3.fromRGB(255, 100, 28)
                charnametext.Font = Enum.Font.Arcade
                charnametext.Parent = charnamebill
                local highlight = Instance.new("Highlight")
                highlight.Archivable = true
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Enabled = true
                highlight.OutlineColor = Color3.fromRGB(255, 100, 28)
                highlight.FillColor = Color3.fromRGB(255, 100, 28)
                highlight.FillTransparency = 0.9
                highlight.OutlineTransparency = 0
                highlight.Parent = char
                local temp = char:FindFirstChild("Humanoid").HealthChanged:Connect(function()
                    textLabel.Text = "血量: "..char:FindFirstChild("Humanoid").Health.."/"..char:FindFirstChild("Humanoid").MaxHealth
                end)
                char:FindFirstChild("Humanoid").Died:Connect(function()
                    temp:Disconnect()
                    textLabel.Text = ""
                    charnametext.Text = ""
                    highlight.OutlineTransparency = 1
                end)
                return textLabel
            end
            local function killeresp(char)
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(2, 0, 0.5, 0)
                billboard.StudsOffset = Vector3.new(0, 1.25, 0)
                billboard.Adornee = char.Head
                billboard.Parent = char.Head
                billboard.AlwaysOnTop = true
                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1, 0, 1, 0)
                textLabel.Position = UDim2.new(0, 1, 0, 1)
                textLabel.BackgroundTransparency = 1
                textLabel.TextScaled = true
                textLabel.Text = "血量: "..char.Humanoid.Health.."/"..char.Humanoid.MaxHealth
                textLabel.TextColor3 = Color3.fromRGB(204, 0, 0)
                textLabel.Font = Enum.Font.Arcade
                textLabel.Parent = billboard
                local charnamebill = Instance.new("BillboardGui")
                charnamebill.Size = UDim2.new(9, 0, 1, 0)
                charnamebill.StudsOffset = Vector3.new(0, 2, 0)
                charnamebill.Adornee = char.Head
                charnamebill.Parent = char.Head
                charnamebill.AlwaysOnTop = true
                local charnametext = Instance.new("TextLabel")
                charnametext.Size = UDim2.new(1, 0, 1, 0)
                charnametext.Position = UDim2.new(0, 1, 0, 1)
                charnametext.BackgroundTransparency = 1
                charnametext.TextScaled = true
                charnametext.Text = char.Name
                charnametext.TextColor3 = Color3.fromRGB(204, 0, 0)
                charnametext.Font = Enum.Font.Arcade
                charnametext.Parent = charnamebill
                local highlight = Instance.new("Highlight")
                highlight.Archivable = true
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Enabled = true
                highlight.OutlineColor = Color3.fromRGB(204, 0, 0)
                highlight.FillColor = Color3.fromRGB(204, 0, 0)
                highlight.FillTransparency = 0.9
                highlight.OutlineTransparency = 0
                highlight.Parent = char
                local temp = char:FindFirstChild("Humanoid").HealthChanged:Connect(function()
                    textLabel.Text = "血量: "..char:FindFirstChild("Humanoid").Health.."/"..char:FindFirstChild("Humanoid").MaxHealth
                end)
                char:FindFirstChild("Humanoid").Died:Connect(function()
                    temp:Disconnect()
                    textLabel.Text = ""
                    charnametext.Text = ""
                    highlight.OutlineTransparency = 1
                end)
                return textLabel
            end
            local function specesp(char)
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(2, 0, 0.5, 0)
                billboard.StudsOffset = Vector3.new(0, 1.25, 0)
                billboard.Adornee = char.Head
                billboard.Parent = char.Head
                billboard.AlwaysOnTop = true
                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1, 0, 1, 0)
                textLabel.Position = UDim2.new(0, 1, 0, 1)
                textLabel.BackgroundTransparency = 1
                textLabel.TextScaled = true
                textLabel.Text = "血量: "..char.Humanoid.Health.."/"..char.Humanoid.MaxHealth
                textLabel.TextColor3 = Color3.fromRGB(117, 117, 117)
                textLabel.Font = Enum.Font.Arcade
                textLabel.Parent = billboard
                local charnamebill = Instance.new("BillboardGui")
                charnamebill.Size = UDim2.new(9, 0, 1, 0)
                charnamebill.StudsOffset = Vector3.new(0, 2, 0)
                charnamebill.Adornee = char.Head
                charnamebill.Parent = char.Head
                charnamebill.AlwaysOnTop = true
                local charnametext = Instance.new("TextLabel")
                charnametext.Size = UDim2.new(1, 0, 1, 0)
                charnametext.Position = UDim2.new(0, 1, 0, 1)
                charnametext.BackgroundTransparency = 1
                charnametext.TextScaled = true
                charnametext.Text = char.Name
                charnametext.TextColor3 = Color3.fromRGB(117, 117, 117)
                charnametext.Font = Enum.Font.Arcade
                charnametext.Parent = charnamebill
                local highlight = Instance.new("Highlight")
                highlight.Archivable = true
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Enabled = true
                highlight.OutlineColor = Color3.fromRGB(117, 117, 117)
                highlight.FillColor = Color3.fromRGB(117, 117, 117)
                highlight.FillTransparency = 0.9
                highlight.OutlineTransparency = 0
                highlight.Parent = char
                local temp = char:FindFirstChild("Humanoid").HealthChanged:Connect(function()
                    textLabel.Text = "血量: "..char:FindFirstChild("Humanoid").Health.."/"..char:FindFirstChild("Humanoid").MaxHealth
                end)
                char:FindFirstChild("Humanoid").Died:Connect(function()
                    temp:Disconnect()
                    textLabel.Text = ""
                    charnametext.Text = ""
                    highlight.OutlineTransparency = 1
                end)
                return textLabel
            end
            local function genesp(p)
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(2, 0, 0.5, 0)
                billboard.StudsOffset = Vector3.new(0, 1.25, 0)
                billboard.Adornee = p.Main
                billboard.Parent = p.Main
                billboard.AlwaysOnTop = true
                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1, 0, 1, 0)
                textLabel.Position = UDim2.new(0, 1, 0, 1)
                textLabel.BackgroundTransparency = 1
                textLabel.TextScaled = true
                textLabel.Text = ""
                textLabel.TextColor3 = Color3.fromRGB(255, 206, 28)
                textLabel.Font = Enum.Font.Arcade
                textLabel.Parent = billboard
                local gennamebill = Instance.new("BillboardGui")
                gennamebill.Size = UDim2.new(9, 0, 1, 0)
                gennamebill.StudsOffset = Vector3.new(0, 2, 0)
                gennamebill.Adornee = p.Main
                gennamebill.Parent = p.Main
                gennamebill.AlwaysOnTop = true
                local gennametext = Instance.new("TextLabel")
                gennametext.Size = UDim2.new(1, 0, 1, 0)
                gennametext.Position = UDim2.new(0, 1, 0, 1)
                gennametext.BackgroundTransparency = 1
                gennametext.TextScaled = true
                gennametext.Text = p.Name
                gennametext.TextColor3 = Color3.fromRGB(255, 206, 28)
                gennametext.Font = Enum.Font.Arcade
                gennametext.Parent = gennamebill
                local highlight = Instance.new("Highlight")
                highlight.Archivable = true
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Enabled = true
                highlight.OutlineColor = Color3.fromRGB(255, 206, 28)
                highlight.FillColor = Color3.fromRGB(255, 206, 28)
                highlight.FillTransparency = 0.9
                highlight.OutlineTransparency = 0
                highlight.Parent = p
                local temp = RunService.Heartbeat:Connect(function()
                    if p:FindFirstChild("Progress").Value >= 99 then
                        gennametext.Text = ""
                        highlight:Destroy()
                        textLabel.Text = ""
                    else
                        gennametext.Text = "Generator"
                        textLabel.Text = "修机进度: "..p.Progress.Value.."%"
                    end
                end)
                if p:FindFirstChild("Progress").Value >= 99 then
                    temp:Disconnect()
                end
                p.Destroying:Connect(function()
                    temp:Disconnect()
                end)
                return textLabel
            end
            local function itemesp(p)
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(2, 0, 0.5, 0)
                billboard.StudsOffset = Vector3.new(0, 1.25, 0)
                billboard.Adornee = p:FindFirstChild("ItemRoot")
                billboard.Parent = p:FindFirstChild("ItemRoot")
                billboard.AlwaysOnTop = true
                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1, 0, 1, 0)
                textLabel.Position = UDim2.new(0, 1, 0, 1)
                textLabel.BackgroundTransparency = 1
                textLabel.TextScaled = true
                textLabel.Text = p.Name
                textLabel.TextColor3 = Color3.fromRGB(32, 54, 153)
                textLabel.Font = Enum.Font.Arcade
                textLabel.Parent = billboard
                local highlight = Instance.new("Highlight")
                highlight.Archivable = true
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                highlight.Enabled = true
                highlight.OutlineColor = Color3.fromRGB(32, 54, 153)
                highlight.FillColor = Color3.fromRGB(32, 54, 153)
                highlight.FillTransparency = 0.9
                highlight.OutlineTransparency = 0
                highlight.Parent = p
                return textLabel
            end
            sur.DescendantAdded:Connect(function(v)
                if v:IsA("Model") and v:FindFirstChild("Humanoid") then
                    repeat task.wait() until v:FindFirstChild("Humanoid")
                    survivoresp(v)
                end
            end)
            for _,v in pairs(sur:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") then
                    repeat task.wait() until v:FindFirstChild("Humanoid")
                    survivoresp(v)
                end
            end
            kil.DescendantAdded:Connect(function(v)
                if v:IsA("Model") and v:FindFirstChild("Humanoid")  then
                    repeat task.wait() until v:FindFirstChild("Humanoid")
                    killeresp(v)
                end
            end)
            for _,v in pairs(kil:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") then
                    repeat task.wait() until v:FindFirstChild("Humanoid")
                    killeresp(v)
                end
            end
            spe.DescendantAdded:Connect(function(v)
                if v:IsA("Model") and v:FindFirstChild("Humanoid") then
                    repeat task.wait() until v:FindFirstChild("Humanoid")
                    specesp(v)
                end
            end)
            for _,v in pairs(spe:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Humanoid") then
                    repeat task.wait() until v:FindFirstChild("Humanoid")
                    specesp(v)
                end
            end
            ing.DescendantAdded:Connect(function(v)
                if v:IsA("Model") and v:FindFirstChild("Main")  and v.Name == "Generator" then
                    repeat task.wait() until v.Name == "Generator"
                    genesp(v)
                end
            end)
            for _,v in pairs(ing:GetDescendants()) do
                if v:IsA("Model") and v:FindFirstChild("Main") and v.Name == "Generator" then
                    repeat task.wait() until v.Name == "Generator"
                    genesp(v)
                end
            end
            ing.DescendantAdded:Connect(function(v)
                if v:IsA("Tool") then
                    repeat task.wait() until v:IsA("Tool")
                    itemesp(v)
                end
            end)
            for _,v in pairs(ing:GetDescendants()) do
                if v:IsA("Tool") then
                    repeat task.wait() until v:IsA("Tool")
                    itemesp(v)
                end
            end
        end
    })
    
    -- 高亮绘制设置
    local HighlightSettings = {
        ShowSurvivorHighlights = true,
        ShowKillerHighlights = true,
        FillTransparency = 0.5,
        OutlineTransparency = 0,
        connection = nil,
        highlights = {}  -- 存储所有高亮对象
    }
    
    -- 更新颜色预设
    HighlightSettings.SurvivorColors = {
        ["绿色"] = Color3.fromRGB(0, 255, 0),
        ["白色"] = Color3.fromRGB(255, 255, 255),
        ["紫色"] = Color3.fromRGB(128, 0, 128),
        ["青色"] = Color3.fromRGB(0, 255, 255),
        ["橙色"] = Color3.fromRGB(255, 165, 0),
        ["柠檬绿"] = Color3.fromRGB(173, 255, 47)  -- 新增柠檬绿
    }
    HighlightSettings.KillerColors = {
        ["红色"] = Color3.fromRGB(255, 0, 0),
        ["粉色"] = Color3.fromRGB(255, 105, 180),
        ["黑色"] = Color3.fromRGB(0, 0, 0),
        ["蓝色"] = Color3.fromRGB(0, 0, 255),
        ["猩红色"] = Color3.fromRGB(220, 20, 60),  -- 新增猩红色
        ["杏色"] = Color3.fromRGB(251, 206, 177)   -- 新增杏色
    }
    
    -- 边缘颜色使用与填充颜色相同的选项
    HighlightSettings.SurvivorOutlineColors = table.clone(HighlightSettings.SurvivorColors)
    HighlightSettings.KillerOutlineColors = table.clone(HighlightSettings.KillerColors)
    
    -- 默认颜色
    HighlightSettings.SelectedSurvivorColor = "青色"
    HighlightSettings.SelectedKillerColor = "红色"
    HighlightSettings.SelectedSurvivorOutlineColor = "青色"
    HighlightSettings.SelectedKillerOutlineColor = "红色"
    
    -- 清理高亮对象
    local function cleanupHighlights()
        for _, highlight in pairs(HighlightSettings.highlights) do
            if highlight and highlight.Parent then
                highlight:Destroy()
            end
        end
        HighlightSettings.highlights = {}
    end
    
    -- 更新高亮显示
    local function updateHighlights()
        local players = game:GetService("Players")
        local localPlayer = players.LocalPlayer

        -- 获取幸存者和杀手文件夹
        local survivorsFolder = workspace:FindFirstChild("Players") and workspace.Players:FindFirstChild("Survivors")
        local killersFolder = workspace:FindFirstChild("Players") and workspace.Players:FindFirstChild("Killers")

        -- 只处理幸存者和杀手
        local function processFolder(folder, isKiller)
            if not folder then return end

            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") then
                    -- 确定颜色
                    local fillColor = isKiller and HighlightSettings.KillerColors[HighlightSettings.SelectedKillerColor]
                    or HighlightSettings.SurvivorColors[HighlightSettings.SelectedSurvivorColor]

                    local outlineColor = isKiller and HighlightSettings.KillerOutlineColors[HighlightSettings.SelectedKillerOutlineColor]
                    or HighlightSettings.SurvivorOutlineColors[HighlightSettings.SelectedSurvivorOutlineColor]

                    -- 根据设置决定是否显示
                    if (isKiller and HighlightSettings.ShowKillerHighlights) or
                    (not isKiller and HighlightSettings.ShowSurvivorHighlights) then

                        if not HighlightSettings.highlights[model] then
                            local highlight = Instance.new("Highlight")
                            highlight.Parent = game.CoreGui
                            HighlightSettings.highlights[model] = highlight
                        end

                        local highlight = HighlightSettings.highlights[model]
                        highlight.Adornee = model
                        highlight.FillColor = fillColor
                        highlight.OutlineColor = outlineColor
                        highlight.FillTransparency = HighlightSettings.FillTransparency
                        highlight.OutlineTransparency = HighlightSettings.OutlineTransparency
                    elseif HighlightSettings.highlights[model] then
                        HighlightSettings.highlights[model].Adornee = nil
                    end
                end
            end
        end

        -- 处理幸存者
        processFolder(survivorsFolder, false)

        -- 处理杀手
        processFolder(killersFolder, true)

        -- 清理不再存在的模型的高亮
        for model, highlight in pairs(HighlightSettings.highlights) do
            if not model or not model.Parent then
                highlight:Destroy()
                HighlightSettings.highlights[model] = nil
            end
        end
    end
    
    local Toggle13 = Tab5:Toggle({
        Title = "绘制总开关",
        Desc = "FIN",
        Locked = false,
        Callback = function(enabled)
            if enabled then
                -- 初始化连接
                if not HighlightSettings.connection then
                    HighlightSettings.connection = game:GetService("RunService").RenderStepped:Connect(updateHighlights)
                end
            else
                -- 关闭连接
                if HighlightSettings.connection then
                    HighlightSettings.connection:Disconnect()
                    HighlightSettings.connection = nil
                end
                -- 清理高亮对象
                cleanupHighlights()
            end
        end
    })
    
    local Toggle14 = Tab5:Toggle({
        Title = "绘制幸存者",
        Desc = "FIN",
        Locked = false,
        Callback = function(enabled)
            HighlightSettings.ShowKillerHighlights = enabled
        end
    })
    
    local Toggle15 = Tab5:Toggle({
        Title = "绘制杀手",
        Desc = "FIN",
        Locked = false,
        Callback = function(enabled)
            HighlightSettings.ShowKillerHighlights = enabled
        end
    })
    
    local Toggle16 = Tab5:Toggle({
        Title = "绘制发电机",
        Desc = "无法关闭(小心)",
        Locked = false,
        Callback = function(enabled)
            -- 将 generatorData 移到回调函数内部，确保每次开启都是独立的作用域
            local generatorData = {}

            if enabled then
                local scanInterval = 0.5
                local lastScanTime = 0

                local distanceSettings = {
                    MinDistance = 5,
                    MaxDistance = 100,
                    MinScale = 0.8,
                    MaxScale = 1.5,
                    MinTextSize = 8,
                    MaxTextSize = 10
                }

                local function updateGeneratorESP(gen, data)
                    if not gen or not gen:FindFirstChild("Main") then return end

                    local character = LocalPlayer.Character
                    local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

                    if gen:FindFirstChild("Progress") then
                        local progress = gen.Progress.Value
                        if progress >= 99 then
                            if data.billboard then data.billboard:Destroy() end
                            if data.distanceBillboard then data.distanceBillboard:Destroy() end
                            if data.highlight then data.highlight:Destroy() end
                            generatorData[gen] = nil
                            return
                        end

                        if data.textLabel then
                            data.textLabel.Text = string.format("电机进度: %d%%", progress)
                        end

                        if humanoidRootPart and data.distanceLabel then
                            local distance = (gen.Main.Position - humanoidRootPart.Position).Magnitude
                            data.distanceLabel.Text = string.format("距离: %d米", math.floor(distance))

                            local distanceRatio = math.clamp(
                                (distance - distanceSettings.MinDistance) /
                                (distanceSettings.MaxDistance - distanceSettings.MinDistance),
                                0, 1
                            )

                            local scale = distanceSettings.MinScale +
                            distanceRatio * (distanceSettings.MaxScale - distanceSettings.MinScale)

                            local textSize = distanceSettings.MinTextSize +
                            distanceRatio * (distanceSettings.MaxTextSize - distanceSettings.MinTextSize)

                            if data.billboard then data.billboard.Size = UDim2.new(4 * scale, 0, 1 * scale, 0) end
                            if data.distanceBillboard then data.distanceBillboard.Size = UDim2.new(4 * scale, 0, 1 * scale, 0) end
                            if data.textLabel then data.textLabel.TextSize = textSize end
                            if data.distanceLabel then data.distanceLabel.TextSize = textSize end

                            local transparency = math.clamp((distance - 50) / 100, 0, 0.4)
                            if data.textLabel then data.textLabel.TextTransparency = transparency end
                            if data.distanceLabel then data.distanceLabel.TextTransparency = transparency end
                            if data.highlight then data.highlight.FillTransparency = 0.85 + (transparency * 0.5) end
                        end
                    end
                end

                local function createGeneratorESP(gen)
                    if not gen or not gen:FindFirstChild("Main") or generatorData[gen] then return end

                    local billboard = Instance.new("BillboardGui")
                    billboard.Name = "GeneratorESP"
                    billboard.Size = UDim2.new(4, 0, 1, 0)
                    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
                    billboard.Adornee = gen.Main
                    billboard.Parent = gen.Main
                    billboard.AlwaysOnTop = true

                    local textLabel = Instance.new("TextLabel")
                    textLabel.Size = UDim2.new(1, 0, 0.5, 0)
                    textLabel.BackgroundTransparency = 1
                    textLabel.TextScaled = false
                    textLabel.Text = "电机加载中..."
                    textLabel.TextColor3 = Color3.fromRGB(0, 255, 255)
                    textLabel.Font = Enum.Font.Arcade
                    textLabel.TextStrokeTransparency = 0
                    textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    textLabel.TextSize = 8
                    textLabel.Parent = billboard

                    local distanceBillboard = Instance.new("BillboardGui")
                    distanceBillboard.Name = "GeneratorDistanceESP"
                    distanceBillboard.Size = UDim2.new(4, 0, 1, 0)
                    distanceBillboard.StudsOffset = Vector3.new(0, 3.5, 0)
                    distanceBillboard.Adornee = gen.Main
                    distanceBillboard.Parent = gen.Main
                    distanceBillboard.AlwaysOnTop = true

                    local distanceLabel = Instance.new("TextLabel")
                    distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
                    distanceLabel.BackgroundTransparency = 1
                    distanceLabel.TextScaled = false
                    distanceLabel.Text = "计算距离中..."
                    distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
                    distanceLabel.Font = Enum.Font.Arcade
                    distanceLabel.TextStrokeTransparency = 0
                    distanceLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    distanceLabel.TextSize = 8
                    distanceLabel.Parent = distanceBillboard

                    local highlight = Instance.new("Highlight")
                    highlight.Name = "GeneratorHighlight"
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Enabled = true
                    highlight.OutlineColor = Color3.fromRGB(0, 255, 255)
                    highlight.FillColor = Color3.fromRGB(0, 255, 255)
                    highlight.FillTransparency = 0.9
                    highlight.OutlineTransparency = 0
                    highlight.Parent = gen

                    generatorData[gen] = {
                        billboard = billboard,
                        distanceBillboard = distanceBillboard,
                        textLabel = textLabel,
                        distanceLabel = distanceLabel,
                        highlight = highlight
                    }

                    gen.Destroying:Connect(function()
                        if generatorData[gen] then
                            if generatorData[gen].billboard then generatorData[gen].billboard:Destroy() end
                            if generatorData[gen].distanceBillboard then generatorData[gen].distanceBillboard:Destroy() end
                            if generatorData[gen].highlight then generatorData[gen].highlight:Destroy() end
                            generatorData[gen] = nil
                        end
                    end)
                end

                local function scanGenerators()
                    for _, gen in pairs(workspace:GetDescendants()) do
                        if gen:IsA("Model") and gen:FindFirstChild("Main") and gen.Name == "Generator" then
                            createGeneratorESP(gen)
                        end
                    end
                end

                local mainConnection = workspace.DescendantAdded:Connect(function(v)
                    if v:IsA("Model") and v:FindFirstChild("Main") and v.Name == "Generator" then
                        createGeneratorESP(v)
                    end
                end)

                local heartbeatConnection = RunService.Heartbeat:Connect(function(deltaTime)
                    lastScanTime = lastScanTime + deltaTime
                    if lastScanTime >= scanInterval then
                        lastScanTime = 0
                        scanGenerators()
                    end

                    for gen, data in pairs(generatorData) do
                        if gen and gen.Parent then
                            updateGeneratorESP(gen, data)
                        else
                            if data.billboard then data.billboard:Destroy() end
                            if data.distanceBillboard then data.distanceBillboard:Destroy() end
                            if data.highlight then data.highlight:Destroy() end
                            generatorData[gen] = nil
                        end
                    end
                end)

                -- 存储连接以便之后断开
                generatorData.connections = {
                    main = mainConnection,
                    heartbeat = heartbeatConnection
                }
            else
                -- 关闭功能时的清理逻辑
                if generatorData.connections then
                    for _, connection in pairs(generatorData.connections) do
                        if connection then
                            connection:Disconnect()
                        end
                    end
                end

                for gen, data in pairs(generatorData) do
                    if type(data) == "table" then
                        if data.billboard then data.billboard:Destroy() end
                        if data.distanceBillboard then data.distanceBillboard:Destroy() end
                        if data.highlight then data.highlight:Destroy() end
                    end
                end
            end
        end
    })
    
    local Tab6 = Window:Tab({
        Title = "美化与动作",
        Icon = "sparkles",
        Locked = false,
    })
    
    -- VIP动作通用函数
    local function setupVIPAction(state, soundId)
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local humanoid = char:WaitForChild("Humanoid")
        local rootPart = char:WaitForChild("HumanoidRootPart")

        if state then
            -- 存储原始值以便恢复
            local originalJumpPower = humanoid.JumpPower
            local originalPlatformStand = humanoid.PlatformStand

            -- 激活状态
            humanoid.PlatformStand = true
            humanoid.JumpPower = 0

            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
            bodyVelocity.Parent = rootPart

            local animation = Instance.new("Animation")
            animation.AnimationId = "rbxassetid://138019937280193"
            local animationTrack = humanoid:LoadAnimation(animation)
            animationTrack:Play()

            local sound = Instance.new("Sound")
            sound.SoundId = soundId
            sound.Parent = rootPart
            sound.Volume = 0.5
            sound.Looped = true
            sound:Play()

            -- 检查特效路径是否存在
            local replicatedStorage = ReplicatedStorage
            local effect
            if replicatedStorage:FindFirstChild("Assets") then
                local assets = replicatedStorage.Assets
                if assets:FindFirstChild("Emotes") then
                    local emotes = assets.Emotes
                    if emotes:FindFirstChild("HakariDance") then
                        local hakariDance = emotes.HakariDance
                        if hakariDance:FindFirstChild("HakariBeamEffect") then
                            effect = hakariDance.HakariBeamEffect:Clone()
                            effect.Name = "PlayerEmoteVFX"
                            effect.CFrame = rootPart.CFrame * CFrame.new(0, -1, -0.3)

                            -- 确保有WeldConstraint
                            if effect:FindFirstChildOfClass("WeldConstraint") then
                                effect.WeldConstraint.Part0 = rootPart
                                effect.WeldConstraint.Part1 = effect
                            end

                            effect.Parent = char
                            effect.CanCollide = false
                        end
                    end
                end
            end

            -- 发送网络事件
            local networkModule = replicatedStorage:FindFirstChild("Modules")
            if networkModule then
                local network = networkModule:FindFirstChild("Network")
                if network then
                    local remoteEvent = network:FindFirstChild("RemoteEvent")
                    if remoteEvent then
                        remoteEvent:FireServer("PlayEmote", "Animations", "HakariDance")
                    end
                end
            end

            -- 动画停止时的处理
            animationTrack.Stopped:Connect(function()
                humanoid.PlatformStand = originalPlatformStand
                humanoid.JumpPower = originalJumpPower
                if bodyVelocity and bodyVelocity.Parent then
                    bodyVelocity:Destroy()
                end
                if sound and sound.Parent then
                    sound:Stop()
                    sound:Destroy()
                end
                if effect and effect.Parent then
                    effect:Destroy()
                end
            end)
        else
            -- 关闭状态
            humanoid.PlatformStand = false
            humanoid.JumpPower = 50  -- 恢复默认跳跃力

            local bodyVelocity = rootPart:FindFirstChildOfClass("BodyVelocity")
            if bodyVelocity then
                bodyVelocity:Destroy()
            end

            local sound = rootPart:FindFirstChildOfClass("Sound")
            if sound then
                sound:Stop()
                sound:Destroy()
            end

            local effect = char:FindFirstChild("PlayerEmoteVFX")
            if effect then
                effect:Destroy()
            end

            for _, track in ipairs(humanoid:GetPlayingAnimationTracks()) do
                if track.Animation.AnimationId == "rbxassetid://138019937280193" then
                    track:Stop()
                end
            end
        end
    end
    
    local Toggle17 = Tab6:Toggle({
        Title = "VIP动作",
        Desc = "新版",
        Locked = false,
        Callback = function(state)
            setupVIPAction(state, "rbxassetid://109474987384441")
        end
    })
    
    local Toggle18 = Tab6:Toggle({
        Title = "VIP动作",
        Desc = "旧版",
        Locked = false,
        Callback = function(state)
            setupVIPAction(state, "rbxassetid://87166578676888")
        end
    })
    
    local Button = Tab6:Button({
        Title = "谢德美化",
        Desc = "级高",
        Locked = false,
        Callback = function()
            local player = LocalPlayer
            local character = player.Character or player.CharacterAdded:Wait()
            local shirt = character:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", character)
            shirt.ShirtTemplate = "http://www.roblox.com/asset/?id=14248399102"
            local pants = character:FindFirstChildOfClass("Pants") or Instance.new("Pants", character)
            pants.PantsTemplate = "http://www.roblox.com/asset/?id=14248410313"
            local head = character:FindFirstChild("Head")
            if head then
                local face = head:FindFirstChild("face")
                if face then
                    face:Destroy()
                end
            end

            local function addAccessory(name, meshId, textureId, parentPartName, handleSize, position, rotation, customWeldC0, customWeldC1, meshScale, meshOffset)
                local accessory = Instance.new("Accessory")
                accessory.Name = name
                local handle = Instance.new("Part")
                handle.Name = "Handle"
                handle.Size = Vector3.new(unpack(handleSize))
                handle.CanCollide = false
                handle.Anchored = false
                handle.Parent = accessory
                local mesh = Instance.new("SpecialMesh", handle)
                mesh.MeshId = meshId
                if textureId ~= "" then
                    mesh.TextureId = textureId
                end
                if meshScale then
                    mesh.Scale = Vector3.new(unpack(meshScale))
                else
                    mesh.Scale = Vector3.new(0.65, 0.65, 0.65)
                end
                if meshOffset then
                    mesh.Offset = Vector3.new(unpack(meshOffset))
                else
                    mesh.Offset = Vector3.new(0, -0.55, 0)
                end
                local targetPart = character:FindFirstChild(parentPartName)
                if not targetPart then
                    warn("Target part '" .. parentPartName .. "' not found in character!")
                    return
                end
                local weld = Instance.new("Weld")
                weld.Part0 = targetPart
                weld.Part1 = handle
                if customWeldC0 and customWeldC1 then
                    weld.C0 = CFrame.new(unpack(customWeldC0))
                    weld.C1 = CFrame.new(unpack(customWeldC1))
                else
                    weld.C0 = CFrame.new(unpack(position)) * CFrame.Angles(math.rad(rotation[1]), math.rad(rotation[2]), math.rad(rotation[3]))
                end
                weld.Parent = handle
                accessory.Parent = character
            end
            addAccessory("Face", "rbxassetid://110562243236643", "rbxassetid://92220809340639", "Head", {1,1,1}, {0,0.55,0}, {0,180,0}, nil, nil, {1,1,1}, nil)
            addAccessory("Blade", "rbxassetid://18116147526", "rbxassetid://18955600612", "Right Arm", {1, 1, 1}, {-0.5, -1.1, -3.3}, {180, -100, 0}, nil, nil, {1, 1, 1}, nil)
            addAccessory("Helmet", "rbxassetid://13252936277", "rbxassetid://13252949489", "Head", {1, 1, 1}, {0, 0.8, 0}, {0, 0, 0}, nil, nil, {1.1, 1, 1}, nil)
            addAccessory("Scarf", "rbxassetid://7459110498", "rbxassetid://7543326394", "Torso", {1, 1, 1}, {0, 1.4, 0}, {0, 0, 0}, nil, nil, {1, 1, 1}, nil)
            addAccessory("LeftSleeve", "rbxassetid://14886992040", "rbxassetid://14887049482", "Left Arm", {1, 1, 1}, {0, 1.2, 0}, {0, 0, 0}, nil, nil, {0.15, 0.15, 0.15}, nil)
            addAccessory("Hair", "rbxassetid://7666931987", "rbxassetid://7066058408", "Head", {1, 1, 1}, {0, -1.3, 1.3}, {0, 0, 0}, nil, nil, {1, 1, 1}, nil)
            addAccessory("RightSleeve", "rbxassetid://7265541707", "rbxassetid://7265983163", "Right Arm", {1, 1, 1}, {0.25, 1.5, 0}, {0, 0, 0}, nil, nil, {1, 1, 1}, nil)
            local shedletsky = workspace.Players.Survivors:FindFirstChild("Shedletsky")
            if shedletsky then
                local expressionHolder = shedletsky:FindFirstChild("ExpressionHolder")
                if expressionHolder then
                    expressionHolder:Destroy()
                end
                local shedHair = shedletsky:FindFirstChild("ShedHair")
                if shedHair then
                    shedHair:Destroy()
                end
                local sword = shedletsky:FindFirstChild("Sword")
                if sword then
                    sword:Destroy()
                end
            end
        end
    })
    
    local Button2 = Tab6:Button({
        Title = "小孩美化",
        Desc = "高级",
        Locked = false,
        Callback = function()
            warn("")
        end
    })
    
    local Tab7 = Window:Tab({
        Title = "访客假防御",
        Icon = "shield",
        Locked = false,
    })
    
    local Button = Tab7:Button({
        Title = "访客假防御",
        Desc = "XP",
        Locked = false,
        Callback = function()
            -- Separate Fake Block GUI (Top Left, Draggable, Modes Restored, Independent)

            local Players = game:GetService("Players")
            local localPlayer = Players.LocalPlayer

            if game.CoreGui:FindFirstChild("FakeBlockGui") then
                game.CoreGui:FindFirstChild("FakeBlockGui"):Destroy()
            end

            local gui = Instance.new("ScreenGui")
            gui.Name = "FakeBlockGui"
            gui.ResetOnSpawn = false
            gui.Parent = game.CoreGui

            local frame = Instance.new("Frame")
            frame.Position = UDim2.new(0, 10, 0, 10)
            frame.Size = UDim2.new(0, 170, 0, 140)
            frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            frame.Active = true
            frame.Draggable = true
            frame.Parent = gui

            local showToggle = Instance.new("TextButton")
            showToggle.Position = UDim2.new(0, 5, 0, 115)
            showToggle.Size = UDim2.new(0, 160, 0, 20)
            showToggle.Text = "关闭页面"
            showToggle.Parent = frame

            local normalToggle = Instance.new("TextButton")
            normalToggle.Position = UDim2.new(0, 5, 0, 5)
            normalToggle.Size = UDim2.new(0, 160, 0, 30)
            normalToggle.Text = "访客皮肤假防"
            normalToggle.Parent = frame

            local m3toggle = Instance.new("TextButton")
            m3toggle.Position = UDim2.new(0, 5, 0, 40)
            m3toggle.Size = UDim2.new(0, 160, 0, 30)
            m3toggle.Text = "里程碑3和4假防"
            m3toggle.Parent = frame

            local fakeBlockBtn = Instance.new("TextButton")
            fakeBlockBtn.Position = UDim2.new(0, 5, 0, 75)
            fakeBlockBtn.Size = UDim2.new(0, 160, 0, 30)
            fakeBlockBtn.Text = "启动"
            fakeBlockBtn.Parent = frame


            -- Logic
            local mode = "Normal"
            normalToggle.MouseButton1Click:Connect(function()
                mode = "Normal"
                normalToggle.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                m3toggle.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            end)

            m3toggle.MouseButton1Click:Connect(function()
                mode = "M3&4"
                m3toggle.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                normalToggle.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            end)

            showToggle.MouseButton1Click:Connect(function()
                frame.Visible = not frame.Visible
            end)


            local function playFakeBlockAnimation(animId)
                local char = localPlayer.Character
                if char then
                    local humanoid = char:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        local anim = Instance.new("Animation")
                        anim.AnimationId = "rbxassetid://" .. animId
                        local track = humanoid:LoadAnimation(anim)
                        track:Play()
                    end
                end
            end


            fakeBlockBtn.MouseButton1Click:Connect(function()
                if mode == "Normal" then
                    playFakeBlockAnimation("72722244508749") -- Correct Normal Animation
                elseif mode == "M3&4" then
                    playFakeBlockAnimation("96959123077498") -- Correct M3&4 Animation
                end
            end)
        end
    })
end

-- BLACK PURPLE CONTROL HUB
-- Local player GUI

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local old = game.CoreGui:FindFirstChild("PurpleHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PurpleHub"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local purple = Color3.fromRGB(160, 70, 255)
local dark = Color3.fromRGB(17, 15, 25)
local white = Color3.fromRGB(245,245,255)

local main = Instance.new("Frame",gui)
main.Size = UDim2.fromOffset(280,390)
main.Position = UDim2.new(.5,-140,.5,-195)
main.BackgroundColor3 = dark
main.BorderSizePixel = 0
Instance.new("UICorner",main).CornerRadius = UDim.new(0,14)

local stroke = Instance.new("UIStroke",main)
stroke.Color = purple
stroke.Thickness = 2

local title = Instance.new("TextLabel",main)
title.Size = UDim2.new(1,0,0,45)
title.BackgroundTransparency = 1
title.Text = "✦ PURPLE CONTROL HUB"
title.TextColor3 = purple
title.Font = Enum.Font.GothamBold
title.TextSize = 17

local function makeButton(text,y,callback)
    local b = Instance.new("TextButton",main)
    b.Size = UDim2.new(1,-24,0,35)
    b.Position = UDim2.fromOffset(12,y)
    b.BackgroundColor3 = Color3.fromRGB(39,30,55)
    b.TextColor3 = white
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Text = text
    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",b).Color = purple
    b.MouseButton1Click:Connect(callback)
    return b
end

local function makeSlider(name,y,min,max,default,callback)
    local label = Instance.new("TextLabel",main)
    label.Size = UDim2.new(1,-24,0,25)
    label.Position = UDim2.fromOffset(12,y)
    label.BackgroundTransparency = 1
    label.TextColor3 = white
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = name..": "..default

    local bar = Instance.new("Frame",main)
    bar.Size = UDim2.new(1,-24,0,9)
    bar.Position = UDim2.fromOffset(12,y+29)
    bar.BackgroundColor3 = Color3.fromRGB(65,55,80)
    Instance.new("UICorner",bar).CornerRadius = UDim.new(1,0)

    local fill = Instance.new("Frame",bar)
    fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = purple
    Instance.new("UICorner",fill).CornerRadius = UDim.new(1,0)

    local dragging = false
    local function update(x)
        local ratio = math.clamp(
            (x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1
        )
        local value = math.floor(min+ratio*(max-min))
        fill.Size = UDim2.new(ratio,0,1,0)
        label.Text = name..": "..value
        callback(value)
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(i.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            update(i.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

local esp = false
local noclip = false
local speed = 16
local jump = 50
local highlights = {}

local function getHumanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function apply()
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = speed
        hum.UseJumpPower = true
        hum.JumpPower = jump
    end
end

local espBtn
espBtn = makeButton("ESP: OFF",52,function()
    esp = not esp
    espBtn.Text = "ESP: "..(esp and "ON" or "OFF")

    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            if esp then
                if p.Character and not highlights[p] then
                    local h = Instance.new("Highlight")
                    h.FillColor = purple
                    h.OutlineColor = Color3.new(1,1,1)
                    h.Parent = p.Character
                    highlights[p] = h
                end
            else
                if highlights[p] then
                    highlights[p]:Destroy()
                    highlights[p] = nil
                end
            end
        end
    end
end)

local noclipBtn
noclipBtn = makeButton("NOCLIP: OFF",94,function()
    noclip = not noclip
    noclipBtn.Text = "NOCLIP: "..(noclip and "ON" or "OFF")
end)

makeSlider("SPEED",145,1,200,16,function(v)
    speed = v
    apply()
end)

makeSlider("JUMP",205,1,200,50,function(v)
    jump = v
    apply()
end)

local hide = makeButton("HIDE MENU  ☻",270,function()
    main.Visible = false
    smile.Visible = true
end)

local exit = makeButton("EXIT",315,function()
    gui:Destroy()
end)
exit.BackgroundColor3 = Color3.fromRGB(100,30,70)

-- Noclip
local connection = RunService.Stepped:Connect(function()
    if noclip then
        local char = player.Character
        if char then
            for _,v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then
                    v.CanCollide = false
                end
            end
        end
    end
end)

-- ESP updates for newly spawned players
local function addESP(p)
    if p == player then return end
    p.CharacterAdded:Connect(function(char)
        if esp then
            task.wait(1)
            if esp then
                local h = Instance.new("Highlight")
                h.FillColor = purple
                h.OutlineColor = white
                h.Parent = char
                highlights[p] = h
            end
        end
    end)
end

for _,p in ipairs(Players:GetPlayers()) do addESP(p) end
Players.PlayerAdded:Connect(addESP)

player.CharacterAdded:Connect(function()
    task.wait(1)
    apply()
end)

-- Floating smile icon
local smile = Instance.new("TextButton",gui)
smile.Size = UDim2.fromOffset(48,48)
smile.Position = UDim2.new(0,20,.5,0)
smile.BackgroundColor3 = dark
smile.Text = "☻"
smile.TextSize = 30
smile.TextColor3 = purple
smile.Visible = false
Instance.new("UICorner",smile).CornerRadius = UDim.new(1,0)
Instance.new("UIStroke",smile).Color = purple

smile.MouseButton1Click:Connect(function()
    main.Visible = true
    smile.Visible = false
end)

-- Drag menu
local dragging, start, origin
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        start = i.Position
        origin = main.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position-start
        main.Position = UDim2.new(
            origin.X.Scale,origin.X.Offset+d.X,
            origin.Y.Scale,origin.Y.Offset+d.Y
        )
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

print("PURPLE CONTROL HUB LOADED!")


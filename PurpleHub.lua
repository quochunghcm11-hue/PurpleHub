
-- PURPLE CONTROL HUB V2
-- Roblox Studio - LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("PurpleHub")
if old then old:Destroy() end

local purple = Color3.fromRGB(160,70,255)
local dark = Color3.fromRGB(17,15,25)
local white = Color3.fromRGB(245,245,255)

local gui = Instance.new("ScreenGui")
gui.Name = "PurpleHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Parent = gui
main.Size = UDim2.fromOffset(280,410)
main.Position = UDim2.new(.5,-140,.5,-205)
main.BackgroundColor3 = dark
main.BorderSizePixel = 0

Instance.new("UICorner",main).CornerRadius = UDim.new(0,14)

local stroke = Instance.new("UIStroke",main)
stroke.Color = purple
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Parent = main
title.Size = UDim2.new(1,0,0,45)
title.BackgroundTransparency = 1
title.Text = "✦ PURPLE CONTROL HUB"
title.TextColor3 = purple
title.Font = Enum.Font.GothamBold
title.TextSize = 17

local function button(name,y,callback)
    local b = Instance.new("TextButton")
    b.Parent = main
    b.Size = UDim2.new(1,-24,0,34)
    b.Position = UDim2.fromOffset(12,y)
    b.BackgroundColor3 = Color3.fromRGB(39,30,55)
    b.TextColor3 = white
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14

    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)

    local s = Instance.new("UIStroke",b)
    s.Color = purple

    b.MouseButton1Click:Connect(callback)
    return b
end

local speed = 16
local jump = 50
local esp = false
local noclip = false
local flying = false

local highlights = {}
local originalCollision = {}
local flyConnection
local bodyVelocity
local bodyGyro
local keys = {}

local function humanoid()
    local char = player.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function rootPart()
    local char = player.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function applyStats()
    local hum = humanoid()
    if hum then
        hum.WalkSpeed = speed
        hum.UseJumpPower = true
        hum.JumpPower = jump
    end
end

-- SLIDER

local function slider(name,y,min,max,default,callback)
    local label = Instance.new("TextLabel")
    label.Parent = main
    label.Size = UDim2.new(1,-24,0,24)
    label.Position = UDim2.fromOffset(12,y)
    label.BackgroundTransparency = 1
    label.TextColor3 = white
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = name..": "..default

    local bar = Instance.new("TextButton")
    bar.Parent = main
    bar.Size = UDim2.new(1,-24,0,10)
    bar.Position = UDim2.fromOffset(12,y+27)
    bar.BackgroundColor3 = Color3.fromRGB(65,55,80)
    bar.Text = ""

    Instance.new("UICorner",bar).CornerRadius = UDim.new(1,0)

    local fill = Instance.new("Frame")
    fill.Parent = bar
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

    bar.MouseButton1Down:Connect(function()
        dragging = true
        update(UIS:GetMouseLocation().X)
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

-- ESP

local function removeESP()
    for p,h in pairs(highlights) do
        if h then h:Destroy() end
        highlights[p] = nil
    end
end

local function addESP(p)
    if p == player or not esp then return end

    if p.Character then
        if highlights[p] then
            highlights[p]:Destroy()
        end

        local h = Instance.new("Highlight")
        h.FillColor = purple
        h.OutlineColor = white
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = p.Character
        highlights[p] = h
    end
end

local espBtn
espBtn = button("ESP: OFF",50,function()
    esp = not esp
    espBtn.Text = "ESP: "..(esp and "ON" or "OFF")

    if esp then
        for _,p in ipairs(Players:GetPlayers()) do
            addESP(p)
        end
    else
        removeESP()
    end
end)

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(1)
        addESP(p)
    end)
end)

-- NOCLIP

local noclipBtn
noclipBtn = button("NOCLIP: OFF",90,function()
    noclip = not noclip
    noclipBtn.Text = "NOCLIP: "..(noclip and "ON" or "OFF")

    if not noclip then
        for part,value in pairs(originalCollision) do
            if part.Parent then
                part.CanCollide = value
            end
        end
        table.clear(originalCollision)
    end
end)

RunService.Stepped:Connect(function()
    if not noclip then return end

    local char = player.Character
    if not char then return end

    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            if originalCollision[part] == nil then
                originalCollision[part] = part.CanCollide
            end
            part.CanCollide = false
        end
    end
end)

-- FLY


-- PURPLE HUB CAMERA FLY (FIXED)

local flying = false
local flySpeed = 60
local flyConnection
local flyVelocity
local flyGyro

local function stopFly()
    flying = false

    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end

    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyGyro then
        flyGyro:Destroy()
        flyGyro = nil
    end
end

local function startFly()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if not root or not hum or hum.Health <= 0 then
        return
    end

    stopFly()
    flying = true

    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "PurpleFlyVelocity"
    flyVelocity.MaxForce = Vector3.new(1e6,1e6,1e6)
    flyVelocity.P = 1e4
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root

    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "PurpleFlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e6,1e6,1e6)
    flyGyro.P = 1e5
    flyGyro.CFrame = root.CFrame
    flyGyro.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent or hum.Health <= 0 then
            stopFly()
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

        local move = hum.MoveDirection
        local direction = Vector3.zero

        if move.Magnitude > 0 then
            local cameraLook = camera.CFrame.LookVector
            local cameraRight = camera.CFrame.RightVector

            local forward = Vector3.new(
                cameraLook.X, cameraLook.Y, cameraLook.Z
            )

            local right = Vector3.new(
                cameraRight.X, 0, cameraRight.Z
            )

            if right.Magnitude > 0 then
                right = right.Unit
            end

            local forwardFlat = Vector3.new(
                cameraLook.X, 0, cameraLook.Z
            )

            if forwardFlat.Magnitude > 0 then
                forwardFlat = forwardFlat.Unit
            end

            local forwardAmount = move:Dot(forwardFlat)
            local rightAmount = move:Dot(right)

            direction =
                cameraLook * forwardAmount
                + right * rightAmount
        end

        flyVelocity.Velocity = direction * flySpeed
        flyGyro.CFrame = camera.CFrame
    end)
end

local flyBtn
flyBtn = makeButton("FLY: OFF",135,function()
    if flying then
        stopFly()
    else
        startFly()
    end

    flyBtn.Text = "FLY: "..(flying and "ON" or "OFF")
end)

-- SPEED & JUMP

slider("SPEED",180,1,200,16,function(v)
    speed = v
    applyStats()
end)

slider("JUMP",245,1,200,50,function(v)
    jump = v
    applyStats()
end)

-- SMILE ICON

local smile = Instance.new("TextButton")
smile.Parent = gui
smile.Size = UDim2.fromOffset(48,48)
smile.Position = UDim2.new(0,20,.5,0)
smile.BackgroundColor3 = dark
smile.Text = "☻"
smile.TextSize = 30
smile.TextColor3 = purple
smile.Visible = false

Instance.new("UICorner",smile).CornerRadius = UDim.new(1,0)

local smileStroke = Instance.new("UIStroke",smile)
smileStroke.Color = purple

local hideBtn = button("HIDE MENU  ☻",315,function()
    main.Visible = false
    smile.Visible = true
end)

smile.MouseButton1Click:Connect(function()
    main.Visible = true
    smile.Visible = false
end)

-- EXIT

button("EXIT",355,function()
    stopFly()
    noclip = false
    esp = false

    removeESP()

    for part,value in pairs(originalCollision) do
        if part.Parent then
            part.CanCollide = value
        end
    end

    gui:Destroy()
end)

-- DRAG MENU

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position-dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(1)
    applyStats()

    if flying then
        stopFly()
        flyBtn.Text = "FLY: OFF"
    end
end)

print("PURPLE CONTROL HUB V2 LOADED!")

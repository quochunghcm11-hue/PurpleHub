
-- BLACK PURPLE CONTROL HUB
-- Updated: FLY + FIX HIDE + RESPAWN + CLEANUP

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- CLEAN OLD GUI
local old = game.CoreGui:FindFirstChild("PurpleHub")
if old then old:Destroy() end

local purple = Color3.fromRGB(160,70,255)
local dark = Color3.fromRGB(17,15,25)
local white = Color3.fromRGB(245,245,255)

local gui = Instance.new("ScreenGui")
gui.Name = "PurpleHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = game.CoreGui

-- MAIN WINDOW
local main = Instance.new("Frame",gui)
main.Size = UDim2.fromOffset(280,410)
main.Position = UDim2.new(.5,-140,.5,-205)
main.BackgroundColor3 = dark
main.BorderSizePixel = 0
main.Active = true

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

-- REOPEN ICON (created BEFORE hide callback)
local smile = Instance.new("TextButton",gui)
smile.Name = "ReopenButton"
smile.Size = UDim2.fromOffset(48,48)
smile.Position = UDim2.new(0,20,.5,-24)
smile.BackgroundColor3 = dark
smile.Text = "☻"
smile.TextSize = 30
smile.TextColor3 = purple
smile.Visible = false
smile.ZIndex = 100
smile.Active = true

Instance.new("UICorner",smile).CornerRadius = UDim.new(1,0)
Instance.new("UIStroke",smile).Color = purple

-- BUTTON CREATOR
local function makeButton(text,y,callback)
    local b = Instance.new("TextButton",main)
    b.Size = UDim2.new(1,-24,0,35)
    b.Position = UDim2.fromOffset(12,y)
    b.BackgroundColor3 = Color3.fromRGB(39,30,55)
    b.TextColor3 = white
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Text = text
    b.AutoButtonColor = true

    Instance.new("UICorner",b).CornerRadius = UDim.new(0,8)
    Instance.new("UIStroke",b).Color = purple

    b.MouseButton1Click:Connect(callback)
    return b
end

-- SLIDER CREATOR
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

    local bar = Instance.new("TextButton",main)
    bar.Size = UDim2.new(1,-24,0,9)
    bar.Position = UDim2.fromOffset(12,y+29)
    bar.BackgroundColor3 = Color3.fromRGB(65,55,80)
    bar.Text = ""
    bar.AutoButtonColor = false

    Instance.new("UICorner",bar).CornerRadius = UDim.new(1,0)

    local fill = Instance.new("Frame",bar)
    fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = purple
    fill.BorderSizePixel = 0
    Instance.new("UICorner",fill).CornerRadius = UDim.new(1,0)

    local dragging = false

    local function update(x)
        local width = math.max(bar.AbsoluteSize.X,1)
        local ratio = math.clamp(
            (x-bar.AbsolutePosition.X)/width,0,1
        )

        local value = math.floor(min+ratio*(max-min))
        fill.Size = UDim2.new(ratio,0,1,0)
        label.Text = name..": "..value
        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- SETTINGS
local esp = false
local noclip = false
local speed = 16
local jump = 50
local flySpeed = 60
local flying = false

local highlights = {}
local originalCollision = {}

local flyConnection
local flyVelocity
local flyGyro

local flyUp = false
local flyDown = false

local function getCharacter()
    return player.Character
end

local function getHumanoid()
    local char = getCharacter()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
    local char = getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function apply()
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = speed
        hum.UseJumpPower = true
        hum.JumpPower = jump
    end
end

-- ESP
local function removeESP(p)
    if highlights[p] then
        highlights[p]:Destroy()
        highlights[p] = nil
    end
end

local function addESP(p)
    if p == player then return end

    p.CharacterAdded:Connect(function(char)
        if esp then
            task.wait(.5)
            if esp and char.Parent then
                removeESP(p)

                local h = Instance.new("Highlight")
                h.FillColor = purple
                h.OutlineColor = white
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = char
                highlights[p] = h
            end
        end
    end)

    if esp and p.Character then
        local h = Instance.new("Highlight")
        h.FillColor = purple
        h.OutlineColor = white
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Parent = p.Character
        highlights[p] = h
    end
end

local espBtn
espBtn = makeButton("ESP: OFF",52,function()
    esp = not esp
    espBtn.Text = "ESP: "..(esp and "ON" or "OFF")

    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            if esp then
                if p.Character then
                    removeESP(p)
                    local h = Instance.new("Highlight")
                    h.FillColor = purple
                    h.OutlineColor = white
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.Parent = p.Character
                    highlights[p] = h
                end
            else
                removeESP(p)
            end
        end
    end
end)

-- NOCLIP
local function setNoclip(enabled)
    noclip = enabled

    if not enabled then
        for part,original in pairs(originalCollision) do
            if part and part.Parent then
                part.CanCollide = original
            end
        end
        table.clear(originalCollision)
    end
end

local noclipBtn
noclipBtn = makeButton("NOCLIP: OFF",94,function()
    setNoclip(not noclip)
    noclipBtn.Text = "NOCLIP: "..(noclip and "ON" or "OFF")
end)

-- FLY MOBILE CONTROLS
local function makeFlyControl(name,position)
    local b = Instance.new("TextButton",gui)
    b.Size = UDim2.fromOffset(58,48)
    b.Position = position
    b.BackgroundColor3 = dark
    b.TextColor3 = white
    b.Text = name
    b.Font = Enum.Font.GothamBold
    b.TextSize = 14
    b.Visible = false
    b.ZIndex = 100

    Instance.new("UICorner",b).CornerRadius = UDim.new(0,10)
    Instance.new("UIStroke",b).Color = purple

    return b
end

local upButton = makeFlyControl(
    "UP",UDim2.new(1,-145,1,-155)
)

local downButton = makeFlyControl(
    "DOWN",UDim2.new(1,-75,1,-155)
)

upButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        flyUp = true
    end
end)

upButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        flyUp = false
    end
end)

downButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        flyDown = true
    end
end)

downButton.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        flyDown = false
    end
end)

-- STOP FLY
local function stopFly()
    flying = false
    flyUp = false
    flyDown = false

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

    upButton.Visible = false
    downButton.Visible = false
end

-- START FLY
local function startFly()
    local char = getCharacter()
    local root = getRoot()
    local hum = getHumanoid()

    if not char or not root or not hum or hum.Health <= 0 then
        return
    end

    stopFly()
    flying = true

    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "PurpleFlyVelocity"
    flyVelocity.MaxForce = Vector3.new(1e6,1e6,1e6)
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root

    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "PurpleFlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e6,1e6,1e6)
    flyGyro.P = 1e5
    flyGyro.CFrame = root.CFrame
    flyGyro.Parent = root

    upButton.Visible = true
    downButton.Visible = true

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent or hum.Health <= 0 then
            stopFly()
            return
        end

        local vertical = 0

        if flyUp or UIS:IsKeyDown(Enum.KeyCode.Space) then
            vertical = flySpeed
        elseif flyDown or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            vertical = -flySpeed
        end

        flyVelocity.Velocity =
            hum.MoveDirection * flySpeed
            + Vector3.new(0,vertical,0)

        local camera = workspace.CurrentCamera
        if camera then
            flyGyro.CFrame = CFrame.lookAt(
                root.Position,
                root.Position + camera.CFrame.LookVector
            )
        end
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

-- SPEED
makeSlider("SPEED",185,1,200,16,function(v)
    speed = v
    apply()
end)

-- JUMP
makeSlider("JUMP",245,1,200,50,function(v)
    jump = v
    apply()
end)

-- HIDE / SHOW
local hide = makeButton("HIDE MENU  ☻",315,function()
    main.Visible = false
    smile.Visible = true
end)

smile.MouseButton1Click:Connect(function()
    main.Visible = true
    smile.Visible = false
end)

-- EXIT
local exit = makeButton("EXIT",360,function()
    stopFly()
    setNoclip(false)

    for p in pairs(highlights) do
        removeESP(p)
    end

    gui:Destroy()
end)

exit.BackgroundColor3 = Color3.fromRGB(100,30,70)

-- NOCLIP UPDATE
local noclipConnection = RunService.Stepped:Connect(function()
    if not noclip then return end

    local char = getCharacter()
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

-- PLAYER ESP
for _,p in ipairs(Players:GetPlayers()) do
    if p ~= player then
        addESP(p)
    end
end

local playerAddedConnection = Players.PlayerAdded:Connect(addESP)

local playerRemovingConnection = Players.PlayerRemoving:Connect(function(p)
    removeESP(p)
end)

-- RESPAWN SUPPORT
player.CharacterAdded:Connect(function()
    stopFly()
    setNoclip(false)

    task.wait(.5)
    apply()

    flyBtn.Text = "FLY: OFF"
    noclipBtn.Text = "NOCLIP: OFF"

    if esp then
        for _,p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                removeESP(p)

                local h = Instance.new("Highlight")
                h.FillColor = purple
                h.OutlineColor = white
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = p.Character
                highlights[p] = h
            end
        end
    end
end)

-- DRAG MAIN WINDOW
local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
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
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

print("PURPLE CONTROL HUB LOADED!")


-- PURPLE HUB CAMERA FLY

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
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root

    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "PurpleFlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e6,1e6,1e6)
    flyGyro.P = 1e5
    flyGyro.Parent = root

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying or not root.Parent or hum.Health <= 0 then
            stopFly()
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

        -- Camera direction controls vertical movement too
        local direction = camera.CFrame.LookVector

        local move = hum.MoveDirection

        -- Keep movement aligned with camera pitch
        local cameraRight = camera.CFrame.RightVector
        local cameraForward = camera.CFrame.LookVector

        local horizontalMove =
            cameraRight * UIS:GetGamepadState(Enum.UserInputType.Gamepad1)[1].Position.X

        flyVelocity.Velocity =
            direction * flySpeed * math.clamp(move.Magnitude,0,1)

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


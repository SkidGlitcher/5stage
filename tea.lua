local plrs = game:GetService("Players")
local run = game:GetService("RunService")
local reps = game:GetService("ReplicatedStorage")
local uis = game:GetService("UserInputService")
local ws = game.Workspace

local me = plrs.LocalPlayer
local char = me.Character or me.CharacterAdded:Wait()

if me.PlayerGui:FindFirstChild("ui") then
    return
end

local key1 = Enum.KeyCode.M
local key2 = Enum.KeyCode.K

local active = true
local dead = false
local opt = false

local conns = {}

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn = false
gui.Name = "ui"
gui.Parent = me.PlayerGui

-- Watermark on the bottom left corner
local watermark = Instance.new("TextLabel")
watermark.Name = "Watermark"
watermark.Parent = gui
watermark.Size = UDim2.new(0, 150, 0, 20)
watermark.Position = UDim2.new(0, 10, 1, -30)
watermark.BackgroundTransparency = 1
watermark.Font = Enum.Font.GothamBold
watermark.Text = "made by scythe"
watermark.TextColor3 = Color3.fromRGB(255, 50, 50)
watermark.TextSize = 14
watermark.TextXAlignment = Enum.TextXAlignment.Left
watermark.TextStrokeTransparency = 0.2

local landingMarker = Instance.new("Part")
landingMarker.Name = "landingMarker"
landingMarker.Anchored = true
landingMarker.CanCollide = false
landingMarker.Transparency = 0.3
landingMarker.Size = Vector3.new(0.4, 6, 6)
landingMarker.Material = Enum.Material.Neon
landingMarker.Color = Color3.fromRGB(255, 50, 50)
landingMarker.Shape = Enum.PartType.Cylinder
landingMarker.CFrame = CFrame.new(0, -100, 0) * CFrame.Angles(0, 0, math.rad(90))
landingMarker.Parent = ws

local targetcf = landingMarker.CFrame
local lastpos = nil

task.spawn(function()
    while not dead do
        local ball = ws.Terrain:FindFirstChild("Ball")
        if ball then
            if not ball:FindFirstChild("att") and not opt then
                local att = Instance.new("Attachment")
                att.Name = "att"
                att.Parent = ball

                local bg = Instance.new("BillboardGui")
                bg.Name = "bg"
                bg.Parent = att
                bg.Size = UDim2.new(0, 200, 0, 80)
                bg.StudsOffset = Vector3.new(0, 3, 0)
                bg.AlwaysOnTop = true

                local txt = Instance.new("TextLabel")
                txt.Name = "txt"
                txt.Parent = bg
                txt.Size = UDim2.new(1, 0, 1, 0)
                txt.BackgroundTransparency = 1
                txt.Font = Enum.Font.GothamBold
                txt.TextScaled = true
                txt.TextColor3 = Color3.fromRGB(255, 50, 50)
                txt.TextStrokeTransparency = 0.2
                txt.Text = "HGT: 0 | DIS: 0"

                local bg2 = Instance.new("BillboardGui")
                local img = Instance.new("ImageLabel")
                bg2.Parent = att
                bg2.Size = UDim2.new(0, 50, 0, 50)
                bg2.StudsOffset = Vector3.new(0, 4, 0)
                bg2.LightInfluence = 0
                img.Parent = bg2
                img.Size = UDim2.new(1, 0, 1, 0)
                img.BackgroundTransparency = 1
                img.Image = "rbxassetid://11552476728"
                img.ImageColor3 = Color3.fromRGB(255, 50, 50)

                local function makeemit(name, id, rate, spd, size)
                    local pe = Instance.new("ParticleEmitter")
                    pe.Name = name
                    pe.Parent = att
                    pe.Texture = id
                    pe.Rate = rate
                    pe.Speed = spd
                    pe.Size = size
                    pe.Color = ColorSequence.new(Color3.fromRGB(255, 50, 50))
                    pe.Transparency = NumberSequence.new(0.5, 1)
                    pe.Lifetime = NumberRange.new(1, 1.5)
                    pe.LockedToPart = true
                    return pe
                end

                makeemit("p1", "rbxassetid://14344866477", 40, NumberRange.new(1.5, 2.5), NumberSequence.new(1, 0))
                makeemit("p2", "rbxassetid://5561954395", 20, NumberRange.new(3, 3.5), NumberSequence.new(0.125, 0))
            else
                local inst = ball:FindFirstChild("att")
                if inst then
                    local g = inst:FindFirstChild("bg")
                    if g and g:FindFirstChild("txt") then
                        local hrp = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local hgt = math.floor(ball.Position.Y + 0.5)
                            local dis = math.floor((hrp.Position - ball.Position).Magnitude + 0.5)
                            
                            g.txt.Text = string.format("HGT: %d | DIS: %d studs", hgt, dis)
                            g.Enabled = active
                        end
                    end
                end
            end
        end
        task.wait(0.08)
    end
end)

task.spawn(function()
    if ws:FindFirstChild("folder") then
        ws.folder:Destroy()
    end

    local folder = Instance.new("Folder")
    folder.Name = "folder"
    folder.Parent = ws

    local grav = -196.2
    local halfGrav = 0.5 * grav

    local rayParams = RaycastParams.new()
    rayParams.IgnoreWater = true
    rayParams.FilterType = Enum.RaycastFilterType.Exclude

    while char and char.Parent and not dead and not opt do
        if active then
            local ball = ws.Terrain:FindFirstChild("Ball")
            local vf = reps:FindFirstChild("CFBall") and reps.CFBall:FindFirstChild("velocity")
            local sf = reps:FindFirstChild("CFBall") and reps.CFBall:FindFirstChild("speed")

            if ball and ball:IsA("BasePart") then
                local vel = ball.AssemblyLinearVelocity
                if vel.Magnitude < 1 and vf and sf then
                    vel = vf.Value * sf.Value
                end

                if vel.Magnitude > 140 then
                    vel = vel.Unit * 140
                end

                local speed = vel.Magnitude

                local maxtime = 3.0
                local maxDist = 180

                if speed < 15 then
                    maxtime = 0.8
                    maxDist = 35
                elseif speed < 40 then
                    maxtime = 1.8
                    maxDist = 90
                end

                local sp = ball.Position
                
                if sp.Y > 400 or sp.Y < -5 or math.abs(sp.X) > 10000 or math.abs(sp.Z) > 10000 then
                    targetcf = CFrame.new(0, -100, 0) * CFrame.Angles(0, 0, math.rad(90))
                    folder:ClearAllChildren()
                    task.wait(0.04)
                    continue
                end

                local ignoreList = {ball}
                if me.Character then table.insert(ignoreList, me.Character) end
                rayParams.FilterDescendantsInstances = ignoreList

                local pts = {sp}
                local step = 0.05

                for t = step, maxtime, step do
                    local x = sp.X + vel.X * t
                    local y = sp.Y + vel.Y * t + halfGrav * t * t
                    local z = sp.Z + vel.Z * t
                    
                    local pos = Vector3.new(x, y, z)
                    local prevPos = pts[#pts]
                    local rayResult = ws:Raycast(prevPos, pos - prevPos, rayParams)
                    
                    if rayResult then
                        local land = rayResult.Position + Vector3.new(0, 0.1, 0)
                        table.insert(pts, land)
                        break
                    else
                        table.insert(pts, pos)
                    end
                    
                    if y < -10 then
                        break
                    end
                end

                local endpoint = pts[#pts]
                if endpoint and endpoint.Y > -5 then
                    local dist = (endpoint - sp).Magnitude
                    if dist <= maxDist then
                        if lastpos and (endpoint - lastpos).Magnitude > 30 then
                            endpoint = lastpos
                        else
                            lastpos = endpoint
                        end
                        targetcf = CFrame.new(endpoint) * CFrame.Angles(0, 0, math.rad(90))
                    else
                        targetcf = CFrame.new(0, -100, 0) * CFrame.Angles(0, 0, math.rad(90))
                    end
                else
                    targetcf = CFrame.new(0, -100, 0) * CFrame.Angles(0, 0, math.rad(90))
                end

                folder:ClearAllChildren()

                for i = 1, #pts - 1 do
                    local p1 = pts[i]
                    local p2 = pts[i+1]
                    local distance = (p2 - p1).Magnitude
                    if distance > 0.01 then
                        local l = Instance.new("Part")
                        l.Anchored = true
                        l.CanCollide = false
                        l.Material = Enum.Material.Neon
                        l.Color = Color3.fromRGB(255, 50, 50)
                        l.Size = Vector3.new(0.2, 0.2, distance)
                        l.CFrame = CFrame.new(p1, p2) * CFrame.new(0, 0, -distance / 2)
                        l.Parent = folder
                    end
                end
            else
                targetcf = CFrame.new(0, -100, 0) * CFrame.Angles(0, 0, math.rad(90))
                folder:ClearAllChildren()
            end
        else
            targetcf = CFrame.new(0, -100, 0) * CFrame.Angles(0, 0, math.rad(90))
            folder:ClearAllChildren()
        end
        task.wait(0.04)
    end
    folder:Destroy()
end)

conns.rs = run.RenderStepped:Connect(function(dt)
    if active then
        landingMarker.CFrame = landingMarker.CFrame:Lerp(targetcf, math.clamp(dt * 25, 0, 1))
        landingMarker.Transparency = active and 0.3 or 1

        local ball = ws.Terrain:FindFirstChild("Ball")
        if ball and not ball:FindFirstChild("trail") then
            local a1 = Instance.new("Attachment", ball)
            a1.Position = Vector3.new(0, 0, 0.176)
            local a2 = Instance.new("Attachment", ball)
            a2.Position = Vector3.new(0, 0, -0.176)
            
            local t = Instance.new("Trail")
            t.Color = ColorSequence.new(Color3.fromRGB(255, 50, 50))
            t.WidthScale = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0)})
            t.Name = "trail"
            t.Attachment0 = a1
            t.Attachment1 = a2
            t.Lifetime = 1.2
            t.FaceCamera = true
            t.Transparency = NumberSequence.new(0.2)
            t.Parent = ball
        end
    end
end)

local chars = ws:FindFirstChild("characters")
if chars then
    for _, v in pairs(chars:GetChildren()) do
        local state = v:FindFirstChild("state")
        local team = state and state:FindFirstChild("team")
        
        if team and team.Value ~= "" and v.Name ~= me.Name then
            local h = Instance.new("Highlight")
            h.Name = "h"
            h.Adornee = v
            h.FillColor = Color3.fromRGB(255, 50, 50)
            h.OutlineTransparency = 1
            h.FillTransparency = 0.4
            h.Parent = v

            local p = plrs:FindFirstChild(v.Name)
            local head = v:FindFirstChild("Head")
            
            if head and p then
                local bg = Instance.new("BillboardGui")
                bg.Name = "bg"
                bg.Parent = head
                bg.Size = UDim2.new(6, 0, 6, 0)
                bg.StudsOffset = Vector3.new(0, 5.5, 0)
                bg.AlwaysOnTop = true

                local lbl = Instance.new("TextLabel")
                lbl.Parent = bg
                lbl.Position = UDim2.new(0, 0, 0.5, 0)
                lbl.Size = UDim2.new(1, 0, 0.3, 0)
                lbl.BackgroundTransparency = 1
                lbl.Font = Enum.Font.GothamBold
                lbl.Text = string.upper(p:GetAttribute("style") or "PLAYER")
                lbl.TextColor3 = Color3.fromRGB(255, 50, 50)
                lbl.TextScaled = true
                lbl.TextStrokeTransparency = 0.2

                local box = Instance.new("Frame", bg)
                box.Size = UDim2.new(0.8, 0, 0.1, 0)
                box.Position = UDim2.new(0.1, 0, 0.85, 0)
                box.BackgroundColor3 = Color3.fromRGB(30, 10, 10)
                box.BorderSizePixel = 0
                
                local cor = Instance.new("UICorner", box)
                cor.CornerRadius = UDim.new(1, 0)

                local bar = Instance.new("Frame", box)
                bar.Size = UDim2.new(0, 0, 1, 0)
                bar.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
                bar.BorderSizePixel = 0
                
                local cor2 = Instance.new("UICorner", bar)
                cor2.CornerRadius = UDim.new(1, 0)

                task.spawn(function()
                    local fv = state:FindFirstChild("flow")
                    while not dead and fv do
                        if active then
                            bar.Size = UDim2.new(math.clamp(fv.Value / 100, 0, 1), 0, 1, 0)
                        end
                        task.wait(0.1)
                    end
                end)
            end
        end
    end
end

local function kill()
    dead = true
    
    for _, c in pairs(conns) do
        if c then
            c:Disconnect()
        end
    end

    if landingMarker then landingMarker:Destroy() end
    if ws:FindFirstChild("folder") then ws.folder:Destroy() end
    
    local ball = ws.Terrain:FindFirstChild("Ball")
    if ball then
        if ball:FindFirstChild("att") then ball.att:Destroy() end
        if ball:FindFirstChild("trail") then ball.trail:Destroy() end
    end
    
    if chars then
        for _, v in pairs(chars:GetChildren()) do
            local h = v:FindFirstChild("h")
            if h then h:Destroy() end
            local head = v:FindFirstChild("Head")
            local m = head and head:FindFirstChild("bg")
            if m then m:Destroy() end
        end
    end
end

local function clean()
    kill()
    if gui then
        gui:Destroy()
    end
end

conns.input = uis.InputBegan:Connect(function(input, gp)
    if gp then return end
    
    if input.KeyCode == key1 then
        active = not active
        gui.Enabled = active
        landingMarker.Transparency = active and 0.3 or 1
        
        local ball = ws.Terrain:FindFirstChild("Ball")
        if ball and ball:FindFirstChild("att") and ball.att:FindFirstChild("bg") then
            ball.att.bg.Enabled = active
        end
    elseif input.KeyCode == key2 then
        clean()
    end
end)

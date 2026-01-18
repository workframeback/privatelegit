local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local config = {
    spiderMode = false,
    killAuraOn = false,
    attackValue = 10,
    isCooldown = false,
    lastPosition = nil
}

local Window = Rayfield:CreateWindow({
    Name = "Party Sevi",
    LoadingTitle = "Loading System...",
    LoadingSubtitle = "by Sevi",
    ConfigurationSaving = { Enabled = false }
})

local MainTab = Window:CreateTab("Main", 4483362458)

-- Remotes from your code
local AttackRemote = game:GetService("ReplicatedStorage"):WaitForChild("jdskhfsIIIllliiIIIdchgdIiIIIlIlIli")
local SpawnEvent = game:GetService("ReplicatedStorage"):WaitForChild("Events"):WaitForChild("SpawnEvent")
local player = game.Players.LocalPlayer

MainTab:CreateSection("Automation")

-- SPIDER TOGGLE WITH POSITION SAVE & 6S COOLDOWN
MainTab:CreateToggle({
    Name = "Auto-Respawn (Keep Position 😎)",
    CurrentValue = false,
    Callback = function(Value)
        config.spiderMode = Value
        if Value then
            Rayfield:Notify({
                Title = "System Active",
                Content = "Loop started: Respawning every 6 seconds.",
                Duration = 3
            })
        end
    end,
})

MainTab:CreateSection("Combat")

MainTab:CreateToggle({
    Name = "Kill Aura (On Touch)",
    CurrentValue = false,
    Callback = function(Value)
        config.killAuraOn = Value
    end,
})

MainTab:CreateSlider({
    Name = "Attack Damage",
    Range = {1, 100},
    Increment = 1,
    Suffix = "Dmg",
    CurrentValue = 10,
    Callback = function(Value)
        config.attackValue = Value
    end,
})

--- CORE LOGIC ---

-- Background Loop for Auto-Respawn
task.spawn(function()
    while true do
        task.wait(0.1)
        
        if config.spiderMode and not config.isCooldown then
            config.isCooldown = true
            
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                -- 1. Save current location
                config.lastPosition = player.Character.HumanoidRootPart.CFrame
                
                -- 2. Send Transformation Event
                local spiderArgs = {"spider", "spider17", "spiderAnim"}
                SpawnEvent:FireServer(unpack(spiderArgs))
                
                -- 3. Teleport back once the new character spawns
                task.spawn(function()
                    local newChar = player.CharacterAdded:Wait()
                    local hrp = newChar:WaitForChild("HumanoidRootPart", 5)
                    
                    if hrp and config.lastPosition then
                        task.wait(0.2) -- Small delay to ensure physics are ready
                        hrp.CFrame = config.lastPosition
                    end
                end)
            end
            
            -- 4. 6-Second Cooldown
            task.wait(6)
            config.isCooldown = false
        end
    end
end)

--- ATTACK LOGIC ---

local function onTouch(hit)
    if config.killAuraOn then
        local victimChar = hit.Parent
        local victimHumanoid = victimChar:FindFirstChild("Humanoid")
        local victimPlayer = game.Players:GetPlayerFromCharacter(victimChar)
        
        if victimPlayer and victimPlayer ~= player and victimHumanoid then
            -- Uses your specific remote and arguments
            AttackRemote:FireServer(victimHumanoid, config.attackValue)
        end
    end
end

-- Connect touch events
player.CharacterAdded:Connect(function(char)
    char.Touched:Connect(onTouch)
end)

if player.Character then
    player.Character.Touched:Connect(onTouch)
end

Rayfield:Notify({
    Title = "Script Loaded",
    Content = "English version is ready.",
    Duration = 5
})

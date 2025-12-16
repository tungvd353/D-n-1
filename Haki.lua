--[[
    PERSONAL GHOST MODE - Chỉ bạn thấy map trong suốt, mọi thứ khác nguyên vẹn
]]
local GhostMode = {
    Active = true,
    
    -- MAP SETTINGS (chỉ ảnh hưởng bạn)
    MapTransparency = 0.8,           -- Độ trong suốt map
    KeepGroundVisible = true,        -- Giữ mặt đất để đứng
    KeepInteractablesVisible = true, -- Giữ NPC, shops, vật tương tác
    
    -- PLAYER SETTINGS  
    MakeMeR6Grey = true,             -- Bạn thành R6 xám
    RemoveMyClothes = true,          -- Xoá áo/quần của bạn
    
    -- OTHERS (giữ nguyên)
    KeepOtherPlayers = true,         -- Vẫn thấy players khác
    KeepOtherPlayersItems = true,    -- Vẫn thấy đồ họ cầm
    KeepUI = true,                   -- UI bình thường
}

local ProcessedParts = {}
local MyCharacterParts = {}

-- Hàm làm map trong suốt CHỈ với bạn
local function makeMapTransparentForMe()
    print("👻 GHOST MODE ACTIVATED - Map transparent for you only")
    
    -- Xử lý toàn bộ map hiện có
    for _, part in pairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") and not ProcessedParts[part] then
            ProcessedParts[part] = true
            
            -- Kiểm tra có phải phần quan trọng không
            local isImportant = false
            
            -- Giữ mặt đất nếu cần
            if GhostMode.KeepGroundVisible then
                if part.Name:lower():find("ground") or 
                   part.Name:lower():find("floor") or
                   part.Name:lower():find("baseplate") then
                    isImportant = true
                end
            end
            
            -- Giữ vật tương tác
            if GhostMode.KeepInteractablesVisible then
                if part:FindFirstChildOfClass("ClickDetector") or
                   part:FindFirstChildOfClass("ProximityPrompt") then
                    isImportant = true
                end
            end
            
            -- Giữ NPC/Monster parts
            local parent = part.Parent
            if parent and parent:IsA("Model") then
                if parent:FindFirstChild("Humanoid") then
                    -- Kiểm tra không phải bạn
                    local isMe = false
                    for _, player in pairs(game.Players:GetPlayers()) do
                        if parent == player.Character then
                            if player == game.Players.LocalPlayer then
                                isMe = true
                                MyCharacterParts[part] = true
                            end
                            isImportant = true
                            break
                        end
                    end
                    
                    -- Nếu là NPC/Monster
                    if not isMe then
                        isImportant = true
                    end
                end
            end
            
            -- Giữ parts của players khác
            if GhostMode.KeepOtherPlayers then
                for _, player in pairs(game.Players:GetPlayers()) do
                    if player ~= game.Players.LocalPlayer and player.Character then
                        if part:IsDescendantOf(player.Character) then
                            isImportant = true
                            break
                        end
                    end
                end
            end
            
            -- Áp dụng trong suốt nếu không quan trọng
            if not isImportant then
                local originalProps = {
                    Transparency = part.Transparency,
                    Color = part.Color,
                    Material = part.Material
                }
                
                -- Lưu lại để restore nếu cần
                part:SetAttribute("OriginalTransparency", originalProps.Transparency)
                part:SetAttribute("OriginalColor", part.Color)
                part:SetAttribute("OriginalMaterial", part.Material)
                
                -- Làm trong suốt
                part.Transparency = GhostMode.MapTransparency
                part.CastShadow = false
            end
        end
    end
    
    -- Xử lý parts mới được thêm vào
    workspace.DescendantAdded:Connect(function(part)
        task.wait(0.1)  -- Chờ load
        
        if part:IsA("BasePart") and not ProcessedParts[part] then
            ProcessedParts[part] = true
            
            -- Kiểm tra tương tự
            local isImportant = false
            
            if GhostMode.KeepGroundVisible and 
               (part.Name:lower():find("ground") or part.Name:lower():find("floor")) then
                isImportant = true
            end
            
            if GhostMode.KeepInteractablesVisible and
               (part:FindFirstChildOfClass("ClickDetector") or 
                part:FindFirstChildOfClass("ProximityPrompt")) then
                isImportant = true
            end
            
            -- Kiểm tra players
            local parent = part.Parent
            if parent then
                for _, player in pairs(game.Players:GetPlayers()) do
                    if player.Character and part:IsDescendantOf(player.Character) then
                        isImportant = true
                        if player == game.Players.LocalPlayer then
                            MyCharacterParts[part] = true
                        end
                        break
                    end
                end
            end
            
            if not isImportant then
                part:SetAttribute("OriginalTransparency", part.Transparency)
                part:SetAttribute("OriginalColor", part.Color)
                part:SetAttribute("OriginalMaterial", part.Material)
                
                part.Transparency = GhostMode.MapTransparency
                part.CastShadow = false
            end
        end
    end)
end

-- Hàm biến bạn thành R6 xám
local function makeMeR6Grey()
    local player = game.Players.LocalPlayer
    
    local function processMyCharacter(char)
        task.wait(1)  -- Đợi character load
        
        if GhostMode.MakeMeR6Grey then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            if humanoid then
                -- Force R6
                humanoid.RigType = Enum.HumanoidRigType.R6
                
                -- Xoá clothes
                if GhostMode.RemoveMyClothes then
                    for _, child in pairs(char:GetChildren()) do
                        if child:IsA("Accessory") or child:IsA("Shirt") or 
                           child:IsA("Pants") or child:IsA("ShirtGraphic") then
                            child:Destroy()
                        end
                    end
                end
                
                -- Đặt màu xám
                local r6Parts = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
                for _, partName in pairs(r6Parts) do
                    local part = char:FindFirstChild(partName)
                    if part then
                        -- Lưu lại properties gốc
                        part:SetAttribute("OriginalColor", part.Color)
                        part:SetAttribute("OriginalMaterial", part.Material)
                        
                        -- Đặt màu xám
                        part.BrickColor = BrickColor.new("Medium stone grey")
                        part.Material = Enum.Material.SmoothPlastic
                        
                        -- Xoá face
                        if partName == "Head" then
                            local face = part:FindFirstChild("face")
                            if face then
                                face:Destroy()
                            end
                        end
                        
                        -- Đánh dấu là parts của bạn
                        MyCharacterParts[part] = true
                    end
                end
                
                -- Đánh dấu tất cả parts của bạn
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        MyCharacterParts[part] = true
                    end
                end
            end
        end
    end
    
    -- Xử lý character hiện tại
    if player.Character then
        processMyCharacter(player.Character)
    end
    
    -- Xử lý character mới
    player.CharacterAdded:Connect(processMyCharacter)
end

-- Hàm restore parts khi cần
local function restorePart(part)
    if part:GetAttribute("OriginalTransparency") then
        part.Transparency = part:GetAttribute("OriginalTransparency")
    end
    if part:GetAttribute("OriginalColor") then
        part.Color = part:GetAttribute("OriginalColor")
    end
    if part:GetAttribute("OriginalMaterial") then
        part.Material = part:GetAttribute("OriginalMaterial")
    end
end

-- Tạo UI đơn giản để bật/tắt
local function createSimpleToggle()
    local player = game.Players.LocalPlayer
    if player:FindFirstChild("PlayerGui") then
        local existing = player.PlayerGui:FindFirstChild("GhostToggle")
        if existing then existing:Destroy() end
    end
    
    local gui = Instance.new("ScreenGui")
    gui.Name = "GhostToggle"
    gui.ResetOnSpawn = false
    gui.Parent = player:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 120, 0, 40)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(100, 200, 100)
    frame.Parent = gui
    
    local button = Instance.new("TextButton")
    button.Text = "👻 GHOST: ON"
    button.Size = UDim2.new(1, 0, 1, 0)
    button.BackgroundTransparency = 1
    button.TextColor3 = Color3.fromRGB(0, 255, 0)
    button.Font = Enum.Font.GothamBold
    button.Parent = frame
    
    button.MouseButton1Click:Connect(function()
        GhostMode.Active = not GhostMode.Active
        
        if GhostMode.Active then
            button.Text = "👻 GHOST: ON"
            button.TextColor3 = Color3.fromRGB(0, 255, 0)
            
            -- Bật ghost mode
            for part, _ in pairs(ProcessedParts) do
                if part:IsA("BasePart") and part.Parent and not MyCharacterParts[part] then
                    -- Kiểm tra lại xem có phải phần quan trọng không
                    local isImportant = false
                    
                    if GhostMode.KeepGroundVisible and 
                       (part.Name:lower():find("ground") or part.Name:lower():find("floor")) then
                        isImportant = true
                    end
                    
                    if GhostMode.KeepInteractablesVisible and
                       (part:FindFirstChildOfClass("ClickDetector") or 
                        part:FindFirstChildOfClass("ProximityPrompt")) then
                        isImportant = true
                    end
                    
                    if not isImportant then
                        part.Transparency = GhostMode.MapTransparency
                    end
                end
            end
            
        else
            button.Text = "👻 GHOST: OFF"
            button.TextColor3 = Color3.fromRGB(255, 50, 50)
            
            -- Tắt ghost mode - khôi phục
            for part, _ in pairs(ProcessedParts) do
                if part:IsA("BasePart") and part.Parent then
                    restorePart(part)
                end
            end
        end
    end)
end

-- KHỞI ĐỘNG
makeMapTransparentForMe()
makeMeR6Grey()
createSimpleToggle()

-- Thông báo
game:GetService("TestService"):Message("👻 GHOST MODE ACTIVATED")
game:GetService("TestService"):Message("✓ Map: Transparent for YOU only")
game:GetService("TestService"):Message("✓ You: R6 Grey (no clothes)")
game:GetService("TestService"):Message("✓ Others: Normal (see everything)")
game:GetService("TestService"):Message("✓ UI: Toggle button top-left")

-- Auto-apply với character mới của bạn
game.Players.LocalPlayer.CharacterAdded:Connect(function()
    task.wait(2)
    makeMeR6Grey()
end)

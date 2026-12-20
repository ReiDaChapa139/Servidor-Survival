local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local CoreGui      = game:GetService("CoreGui")
local Lighting     = game:GetService("Lighting")
local Workspace    = game:GetService("Workspace")
local Camera       = Workspace.CurrentCamera

local function getParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2 = pcall(function() return CoreGui.Name end)
    if ok2 then return CoreGui end
    return LP:WaitForChild("PlayerGui")
end

local ParentGui = getParent()
local previous = ParentGui:FindFirstChild("ZentraUI")
if previous then previous:Destroy() end
local previousNotif = ParentGui:FindFirstChild("ZentraNotif")
if previousNotif then previousNotif:Destroy() end

local F = {
    Reg   = Enum.Font.Gotham,
    Med   = Enum.Font.GothamMedium,
    Bold  = Enum.Font.GothamBold,
    Black = Enum.Font.GothamBlack,
}
local SHADOW_ID = "rbxassetid://6014261993"
local SLICE = Rect.new(49, 49, 450, 450)

local Conns = {}
local function bind(sig, fn) local c = sig:Connect(fn); table.insert(Conns, c); return c end

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function tween(o, props, t, style, dir)
    local tw = TweenService:Create(o, TweenInfo.new(t or 0.15, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play(); return tw
end
local function round(o, r) return make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function pad(o, l, t, r, b)
    return make("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) }, o)
end
local function stroke(o, color, th, tr)
    return make("UIStroke", { Color = color, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o)
end
local function gradient(o, c0, c1, rot, transparency)
    local g = make("UIGradient", { Color = ColorSequence.new(c0, c1), Rotation = rot or 0 }, o)
    if transparency then g.Transparency = transparency end
    return g
end
local function text(parent, str, size, color, font, props)
    local p = { BackgroundTransparency = 1, Text = str, TextSize = size, TextColor3 = color, Font = font or F.Reg, TextXAlignment = Enum.TextXAlignment.Left }
    for k, v in pairs(props or {}) do p[k] = v end
    return make("TextLabel", p, parent)
end
local function glowImage(parent, color, transp, spread)
    return make("ImageLabel", {
        BackgroundTransparency = 1, Image = SHADOW_ID, ImageColor3 = color, ImageTransparency = transp,
        ScaleType = Enum.ScaleType.Slice, SliceCenter = SLICE,
        Size = UDim2.new(1, spread * 2, 1, spread * 2), Position = UDim2.new(0, -spread, 0, -spread),
    }, parent)
end
local function fadeLine(parent, y, yAnchor)
    return make("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, y), AnchorPoint = Vector2.new(0, yAnchor or 0), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0 }, parent)
end
local function tableToColor(t) if type(t) ~= "table" then return Color3.fromRGB(0,255,136) end return Color3.new(t.R or 0, t.G or 1, t.B or 0.5) end

----------------------------------------------------------------
-- 2. TEMA
----------------------------------------------------------------
local C = {
    Card   = Color3.fromRGB(27, 17, 49),
    Field  = Color3.fromRGB(38, 25, 68),
    Stroke = Color3.fromRGB(86, 50, 150),
    Text   = Color3.fromRGB(243, 238, 255),
    Sub    = Color3.fromRGB(184, 170, 222),
    Off    = Color3.fromRGB(63, 52, 92),
    Green  = Color3.fromRGB(52, 211, 100),
    Lilac  = Color3.fromRGB(212, 188, 255),
    Red    = Color3.fromRGB(255, 60, 90),
}
local ColorOptions = {
    Purple = Color3.fromRGB(139, 61, 255), Blue = Color3.fromRGB(60, 130, 255),
    Red = Color3.fromRGB(240, 70, 90), Green = Color3.fromRGB(46, 200, 110),
    Pink = Color3.fromRGB(255, 80, 185), White = Color3.fromRGB(225, 225, 235),
}
local ColorNames = { "Purple", "Blue", "Red", "Green", "Pink", "White" }
local Themes = {
    Dark = { Color3.fromRGB(30, 16, 58), Color3.fromRGB(11, 6, 22) },
    Midnight = { Color3.fromRGB(14, 22, 54), Color3.fromRGB(5, 8, 22) },
    Obsidian = { Color3.fromRGB(28, 28, 33), Color3.fromRGB(8, 8, 10) },
}
local Theme = { A = ColorOptions.Purple, A2 = ColorOptions.Purple:Lerp(Color3.new(0,0,0), 0.38) }
local accentFns = {}
local function onAccent(fn) fn(Theme.A, Theme.A2); table.insert(accentFns, fn) end
local function setAccent(col)
    Theme.A = col
    Theme.A2 = col:Lerp(Color3.new(0,0,0), 0.38)
    for _, fn in ipairs(accentFns) do fn(Theme.A, Theme.A2) end
end

----------------------------------------------------------------
-- 3. STATE + SAVE/LOAD
----------------------------------------------------------------
local CONFIG = { Version = "2.1.0", SaveFile = "zentra_premium_config.json" }

local State = {
    AimbotAtivo = false, AimFOV = 120, WallcheckAtivo = false,
    TravarAlvo = true, TeamcheckAtivo = true, AimDistance = 5000,
    ForcaSuavizar = 0.95, AimOffset = -0.2, AimPart = "Head",
    FOVColorName = "Purple", ShowFOV = true,
    ESPEnabled = false, ESPDistance = 5000,
    ESPColor = {R = 0.55, G = 0.24, B = 1},
    ESPTeamcheck = true, ESPBox = true, ESPOutline = true, ESPSkeleton = false,
    ESPName = true, ESPHealth = true, ESPDistanceText = true,
    ESPBoxThickness = 1.5, ESPBoxStyle = "Corner",
    FullbrightOn = false, Crosshair = false, CrosshairStyle = "Circle", CrosshairColorName = "Purple",
    Tracers = false, Snaplines = false, FOV = 70,
    SpeedEnabled = false, SpeedValue = 50,
    JumpEnabled = false, JumpValue = 100,
    FlyEnabled = false, FlySpeed = 50,
    NoclipEnabled = false, InfJumpEnabled = false,
    GodEnabled = false,
    ToggleKey = "Insert", ThemeName = "Dark", AccentName = "Purple", InterfaceScale = 100,
    EnableAnimations = true, ParticleEffects = true, HoloEffects = true,
    ReduceMotion = false, AnimatedBackground = true,
    RememberPosition = true, LockPosition = false, CompactMode = false,
    ShowTooltips = true, ShowDebug = false,
    Keybinds = {},
}

local function saveState()
    if not writefile then return end
    pcall(function() writefile(CONFIG.SaveFile, HttpService:JSONEncode(State)) end)
end
local function loadState()
    if not readfile or not isfile then return end
    if not isfile(CONFIG.SaveFile) then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG.SaveFile)) end)
    if not ok or type(data) ~= "table" then return end
    for k, v in pairs(data) do if State[k] ~= nil then State[k] = v end end
end
loadState()

----------------------------------------------------------------
-- 4. NOTIFICAÇÕES + ACTIVITY
----------------------------------------------------------------
local RecentActivity = {}
local function pushActivity(name, enabled)
    table.insert(RecentActivity, 1, { name = name, enabled = enabled, time = os.date("%H:%M:%S") })
    while #RecentActivity > 6 do table.remove(RecentActivity) end
end

local NotifGui
local function initNotifGui()
    if NotifGui and NotifGui.Parent then return NotifGui end
    NotifGui = Instance.new("ScreenGui")
    NotifGui.Name = "ZentraNotif"
    NotifGui.ResetOnSpawn = false
    NotifGui.DisplayOrder = 998
    NotifGui.IgnoreGuiInset = true
    NotifGui.Parent = ParentGui
    return NotifGui
end

local function notify(titulo, subtitulo, tipo)
    local gui = initNotifGui()
    local iconeChar = "◆"
    if tipo == "on" then iconeChar = "▲" elseif tipo == "off" then iconeChar = "▼" end
    local container = gui:FindFirstChild("NotifContainer")
    if not container then
        container = make("Frame", { Name = "NotifContainer", Size = UDim2.new(0, 340, 1, 0), Position = UDim2.new(1, -360, 0, 0), BackgroundTransparency = 1 }, gui)
        make("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8) }, container)
        make("UIPadding", { PaddingBottom = UDim.new(0, 20) }, container)
    end
    local card = make("Frame", { Size = UDim2.new(0, 340, 0, 70), BackgroundColor3 = Color3.fromRGB(10,9,18), BackgroundTransparency = 0.05, BorderSizePixel = 0, Position = UDim2.new(1, 400, 0, 0) }, container)
    round(card, 8)
    local st = stroke(card, Theme.A, 1.4, 0.15)
    gradient(card, Color3.fromRGB(23,13,44), Color3.fromRGB(5,5,9), 135)
    local barra = make("Frame", { Size = UDim2.new(0, 3, 1, -14), Position = UDim2.new(0, 8, 0, 7), BackgroundColor3 = Theme.A, BorderSizePixel = 0 }, card)
    round(barra, 2); gradient(barra, Theme.A:Lerp(Color3.new(1,1,1),0.3), Theme.A, 180)
    local icone = make("TextLabel", { Size = UDim2.fromOffset(28,28), Position = UDim2.new(0,22,0.5,-14), BackgroundTransparency = 1, Text = iconeChar, TextColor3 = Theme.A, TextSize = 18, Font = F.Bold }, card)
    local tit = make("TextLabel", { Size = UDim2.new(1,-80,0,20), Position = UDim2.new(0,56,0,14), BackgroundTransparency = 1, Text = titulo, TextColor3 = C.Text, Font = F.Bold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, card)
    local sub = make("TextLabel", { Size = UDim2.new(1,-80,0,18), Position = UDim2.new(0,56,0,34), BackgroundTransparency = 1, Text = subtitulo or "", TextColor3 = C.Sub, Font = F.Reg, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, card)
    tween(card, { Position = UDim2.new(0,0,0,0) }, 0.35, Enum.EasingStyle.Quart)
    task.delay(2.6, function()
        if not card.Parent then return end
        tween(card, { Position = UDim2.new(1,400,0,0), BackgroundTransparency = 1 }, 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        tween(st, { Transparency = 1 }, 0.35)
        for _, ch in ipairs(card:GetChildren()) do
            if ch:IsA("TextLabel") then tween(ch, { TextTransparency = 1 }, 0.35) end
            if ch:IsA("Frame") then tween(ch, { BackgroundTransparency = 1 }, 0.35) end
        end
        task.delay(0.4, function() card:Destroy() end)
    end)
end

----------------------------------------------------------------
-- 5. FUNÇÕES DE JOGO (com guarda de licença)
----------------------------------------------------------------
local flyConn, flyVel, flyGyro, noclipConn, godConn, OrigLighting

local function setFly(on)
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    if on then
        if State.FlyEnabled then return end
        State.FlyEnabled = true
        hum.PlatformStand = true
        flyVel = Instance.new("BodyVelocity", hrp)
        flyVel.MaxForce = Vector3.new(9e9,9e9,9e9); flyVel.Velocity = Vector3.zero
        flyGyro = Instance.new("BodyGyro", hrp)
        flyGyro.MaxTorque = Vector3.new(9e9,9e9,9e9); flyGyro.P = 9e4; flyGyro.CFrame = hrp.CFrame
        flyConn = RunService.Heartbeat:Connect(function()
            if not running then return end
            if not State.FlyEnabled or not hrp.Parent then return end
            local dir = Vector3.zero
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
            flyVel.Velocity = dir.Magnitude > 0 and dir.Unit * State.FlySpeed or Vector3.zero
            flyGyro.CFrame = Camera.CFrame
        end)
    else
        State.FlyEnabled = false
        if flyConn then flyConn:Disconnect() end
        if flyVel then flyVel:Destroy() end
        if flyGyro then flyGyro:Destroy() end
        hum.PlatformStand = false
    end
end
local function applySpeed()
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = State.SpeedEnabled and State.SpeedValue or 16 end
end
local function applyJump()
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.JumpPower = State.JumpEnabled and State.JumpValue or 50 end
end
local function startNoclip()
    if not noclipConn then
        noclipConn = RunService.Stepped:Connect(function()
            if not running then return end
            if State.NoclipEnabled and LP.Character then
                for _, p in ipairs(LP.Character:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
                end
            end
        end)
    end
end
local function startGod()
    if not godConn then
        godConn = RunService.Heartbeat:Connect(function()
            if not running then return end
            if State.GodEnabled and LP.Character then
                local hum = LP.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
            end
        end)
    end
end
UIS.JumpRequest:Connect(function()
    if not running then return end
    if State.InfJumpEnabled and LP.Character then
        local hum = LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
local function applyFullbright()
    if State.FullbrightOn then
        if not OrigLighting then OrigLighting = {Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, Ambient = Lighting.Ambient} end
        Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd = 3, 14, 100000
        Lighting.Ambient = Color3.fromRGB(180,180,180)
    elseif OrigLighting then
        Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.Ambient = OrigLighting.Brightness, OrigLighting.ClockTime, OrigLighting.FogEnd, OrigLighting.Ambient
        OrigLighting = nil
    end
end
local function applyFOV() if Camera then Camera.FieldOfView = State.FOV end end

----------------------------------------------------------------
-- 6. AIMBOT (com guarda de licença)
----------------------------------------------------------------
local alvoTravado, segurandoBotaoDireito = nil, false
UIS.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton2 then segurandoBotaoDireito = true end end)
UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton2 then segurandoBotaoDireito = false; alvoTravado = nil end end)

local function mesmoTime(player)
    if not State.TeamcheckAtivo then return false end
    if player.Team ~= nil and LP.Team ~= nil and player.Team == LP.Team then return true end
    if player.TeamColor ~= nil and LP.TeamColor ~= nil and player.TeamColor == LP.TeamColor then return true end
    return false
end
local function temLinhaDeVisao(char, head)
    local origem = Camera.CFrame.Position
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LP.Character, char }
    local r = Workspace:Raycast(origem, head.Position - origem, params)
    return not r or r.Instance:IsDescendantOf(char)
end
local function pegarPosicaoCara(char)
    local head = char:FindFirstChild("Head")
    if not head then return nil end
    if State.AimPart == "Torso" or State.AimPart == "HumanoidRootPart" then
        local part = char:FindFirstChild(State.AimPart) or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        if part then return part.Position end
    end
    local neck = head:FindFirstChild("Neck")
    if neck and neck:IsA("Motor6D") then return neck.Part1.Position + Vector3.new(0, 0.1, 0) end
    return head.Position + Vector3.new(0, State.AimOffset, 0)
end
local function getAlvo()
    if State.TravarAlvo and alvoTravado then
        local char = alvoTravado.Parent
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local player = Players:GetPlayerFromCharacter(char)
        if alvoTravado.Parent and hum and hum.Health > 0 then
            if not (State.TeamcheckAtivo and player and mesmoTime(player)) then
                if not State.WallcheckAtivo or temLinhaDeVisao(char, alvoTravado) then return alvoTravado end
            end
        end
        alvoTravado = nil
    end
    local melhor, melhorDist = nil, State.AimFOV
    local centro = Camera.ViewportSize / 2
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and not (State.TeamcheckAtivo and mesmoTime(player)) then
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            if head and humanoid and humanoid.Health > 0 then
                local posCara = pegarPosicaoCara(char)
                if posCara then
                    local pos, onScreen = Camera:WorldToViewportPoint(posCara)
                    if onScreen then
                        local dist = (Vector2.new(pos.X,pos.Y) - centro).Magnitude
                        if dist < melhorDist and dist < State.AimFOV then
                            if not State.WallcheckAtivo or temLinhaDeVisao(char, head) then
                                melhorDist = dist; melhor = head
                            end
                        end
                    end
                end
            end
        end
    end
    if State.TravarAlvo then alvoTravado = melhor end
    return melhor
end
RunService.RenderStepped:Connect(function()
    if not running then return end
    if not State.AimbotAtivo or not segurandoBotaoDireito then return end
    local alvo = getAlvo()
    if alvo and alvo.Parent then
        local posCara = pegarPosicaoCara(alvo.Parent)
        if posCara then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, posCara), State.ForcaSuavizar)
        end
    end
end)

----------------------------------------------------------------
-- 7. ESP (com guarda de licença)
----------------------------------------------------------------
local highlights = {}
local function getOrCreateHighlight(plr, char)
    if highlights[plr] and highlights[plr].Parent and highlights[plr].Adornee == char then return highlights[plr] end
    if highlights[plr] then highlights[plr]:Destroy() end
    local h = Instance.new("Highlight")
    h.Name = "ZentraESP_" .. plr.Name
    h.Adornee = char
    h.FillTransparency = 1
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = char
    highlights[plr] = h
    return h
end
local espDrawings = {}
local function criarDrawing(cls, props)
    local ok, d = pcall(function() return Drawing.new(cls) end)
    if not ok or not d then return nil end
    for k, v in pairs(props or {}) do pcall(function() d[k] = v end) end
    return d
end
local function garantirDrawings(plr)
    if espDrawings[plr] then return espDrawings[plr] end
    local e = {}
    e.box = {
        top = criarDrawing("Line", {Thickness = State.ESPBoxThickness, Transparency = 1}),
        bottom = criarDrawing("Line", {Thickness = State.ESPBoxThickness, Transparency = 1}),
        left = criarDrawing("Line", {Thickness = State.ESPBoxThickness, Transparency = 1}),
        right = criarDrawing("Line", {Thickness = State.ESPBoxThickness, Transparency = 1}),
    }
    e.skel = {
        cabeca = criarDrawing("Line", {Thickness = 1.5}), coluna = criarDrawing("Line", {Thickness = 1.5}),
        bracoE = criarDrawing("Line", {Thickness = 1.5}), bracoD = criarDrawing("Line", {Thickness = 1.5}),
        pernaE = criarDrawing("Line", {Thickness = 1.5}), pernaD = criarDrawing("Line", {Thickness = 1.5}),
    }
    e.name = criarDrawing("Text", {Size = 14, Center = true, Outline = true})
    e.healthText = criarDrawing("Text", {Size = 12, Center = false, Outline = true})
    e.distText = criarDrawing("Text", {Size = 12, Center = true, Outline = true})
    e.healthBarBg = criarDrawing("Square", {Filled = true, Transparency = 0.3})
    e.healthBarFill = criarDrawing("Square", {Filled = true, Transparency = 0})
    espDrawings[plr] = e
    return e
end
local function esconderESP(e)
    for _, grp in pairs({e.box, e.skel}) do
        for _, l in pairs(grp) do if l then l.Visible = false end end
    end
    for _, d in pairs({e.name, e.healthText, e.distText, e.healthBarBg, e.healthBarFill}) do
        if d then d.Visible = false end
    end
end
local function getBBox(char)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not hrp or not head then return nil end
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    local function addPart(part)
        if not part then return end
        local corners = {
            part.CFrame * Vector3.new(-part.Size.X/2,  part.Size.Y/2, 0),
            part.CFrame * Vector3.new( part.Size.X/2,  part.Size.Y/2, 0),
            part.CFrame * Vector3.new(-part.Size.X/2, -part.Size.Y/2, 0),
            part.CFrame * Vector3.new( part.Size.X/2, -part.Size.Y/2, 0),
        }
        for _, wc in ipairs(corners) do
            local p2, on2 = Camera:WorldToViewportPoint(wc)
            if on2 then
                minX = math.min(minX, p2.X); maxX = math.max(maxX, p2.X)
                minY = math.min(minY, p2.Y); maxY = math.max(maxY, p2.Y)
            end
        end
    end
    for _, part in ipairs(char:GetChildren()) do
        if part:IsA("BasePart") then addPart(part) end
    end
    if minX == math.huge then return nil end
    return Vector2.new(minX, minY), Vector2.new(maxX, maxY)
end
local function updateESP()
    if not running then return end
    for plr, h in pairs(highlights) do
        if not plr.Parent or not plr.Character or not plr.Character.Parent then h:Destroy(); highlights[plr] = nil end
    end
    if not State.ESPEnabled then
        for _, e in pairs(espDrawings) do esconderESP(e) end
        for plr, h in pairs(highlights) do h.Enabled = false end
        return
    end
    local cor = tableToColor(State.ESPColor)
    local vistos = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and not (State.ESPTeamcheck and mesmoTime(player)) then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local head = char and char:FindFirstChild("Head")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp and head and hum and hum.Health > 0 and myHRP then
                local distStuds = (myHRP.Position - hrp.Position).Magnitude
                if distStuds <= State.ESPDistance then
                    vistos[player] = true
                    local e = garantirDrawings(player)
                    local h = getOrCreateHighlight(player, char)
                    h.Enabled = State.ESPOutline
                    h.FillColor = cor; h.OutlineColor = cor
                    h.FillTransparency = 1; h.OutlineTransparency = 0
                    local tl, br = getBBox(char)
                    if tl and br then
                        local w = br.X - tl.X
                        local hh = br.Y - tl.Y
                        if State.ESPBox then
                            for _, l in pairs(e.box) do if l then l.Visible = true; l.Color = cor; l.Thickness = State.ESPBoxThickness end end
                            if e.box.top then e.box.top.From = tl; e.box.top.To = Vector2.new(br.X, tl.Y) end
                            if e.box.bottom then e.box.bottom.From = Vector2.new(tl.X, br.Y); e.box.bottom.To = br end
                            if e.box.left then e.box.left.From = tl; e.box.left.To = Vector2.new(tl.X, br.Y) end
                            if e.box.right then e.box.right.From = Vector2.new(br.X, tl.Y); e.box.right.To = br end
                        else
                            for _, l in pairs(e.box) do if l then l.Visible = false end end
                        end
                        if State.ESPSkeleton then
                            local function p(part)
                                if not part then return nil end
                                local pos, on = Camera:WorldToViewportPoint(part.Position)
                                return on and Vector2.new(pos.X, pos.Y) or nil
                            end
                            local hP = p(head)
                            local tP = p(char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
                            local cP = p(hrp)
                            local la = p(char:FindFirstChild("LeftUpperArm") or char:FindFirstChild("Left Arm"))
                            local ra = p(char:FindFirstChild("RightUpperArm") or char:FindFirstChild("Right Arm"))
                            local ll = p(char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("Left Leg"))
                            local rl = p(char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg"))
                            local vis = hP and tP and cP
                            for _, l in pairs(e.skel) do if l then l.Visible = vis and true or false; l.Color = cor end end
                            if vis then
                                if hP and tP and e.skel.cabeca then e.skel.cabeca.From = hP; e.skel.cabeca.To = tP end
                                if tP and cP and e.skel.coluna then e.skel.coluna.From = tP; e.skel.coluna.To = cP end
                                if tP and la and e.skel.bracoE then e.skel.bracoE.From = tP; e.skel.bracoE.To = la end
                                if tP and ra and e.skel.bracoD then e.skel.bracoD.From = tP; e.skel.bracoD.To = ra end
                                if cP and ll and e.skel.pernaE then e.skel.pernaE.From = cP; e.skel.pernaE.To = ll end
                                if cP and rl and e.skel.pernaD then e.skel.pernaD.From = cP; e.skel.pernaD.To = rl end
                            end
                        else
                            for _, l in pairs(e.skel) do if l then l.Visible = false end end
                        end
                        if State.ESPName and e.name then
                            e.name.Visible = true; e.name.Text = player.Name
                            e.name.Color = Color3.fromRGB(255,255,255); e.name.Size = 14
                            e.name.Position = Vector2.new(tl.X + w/2, tl.Y - 18)
                        elseif e.name then e.name.Visible = false end
                        if State.ESPHealth and e.healthBarBg then
                            local pct = hum.Health / hum.MaxHealth
                            local barW, barH, barX = 3, hh, tl.X - 6
                            e.healthBarBg.Visible = true; e.healthBarBg.Size = Vector2.new(barW, barH); e.healthBarBg.Position = Vector2.new(barX, tl.Y); e.healthBarBg.Color = Color3.fromRGB(0,0,0)
                            e.healthBarFill.Visible = true
                            local fillH = barH * pct
                            e.healthBarFill.Size = Vector2.new(barW, fillH)
                            e.healthBarFill.Position = Vector2.new(barX, tl.Y + (barH - fillH))
                            e.healthBarFill.Color = Color3.fromRGB(math.floor(255*(1-pct)), math.floor(255*pct), 0)
                            e.healthText.Visible = true
                            e.healthText.Text = math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
                            e.healthText.Color = Color3.fromRGB(255,255,255)
                            e.healthText.Position = Vector2.new(br.X + 4, tl.Y + hh/2 - 6)
                        else
                            if e.healthBarBg then e.healthBarBg.Visible = false end
                            if e.healthBarFill then e.healthBarFill.Visible = false end
                            if e.healthText then e.healthText.Visible = false end
                        end
                        if State.ESPDistanceText and e.distText then
                            e.distText.Visible = true
                            e.distText.Text = math.floor(distStuds) .. "m"
                            e.distText.Color = Color3.fromRGB(255,255,255)
                            e.distText.Position = Vector2.new(tl.X + w/2, br.Y + 2)
                        elseif e.distText then e.distText.Visible = false end
                    end
                end
            end
        end
    end
    for plr, e in pairs(espDrawings) do
        if not vistos[plr] then esconderESP(e); if highlights[plr] then highlights[plr].Enabled = false end end
    end
end
RunService.RenderStepped:Connect(updateESP)

----------------------------------------------------------------
-- 8. JANELA
----------------------------------------------------------------
local Gui = make("ScreenGui", { Name = "ZentraUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999 }, ParentGui)
Gui.Destroying:Connect(function() for _, c in ipairs(Conns) do c:Disconnect() end end)

local W, H = 920, 560
local Root = make("Frame", { Name = "Root", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, -H/2), BackgroundTransparency = 1 }, Gui)
local RootScale = make("UIScale", { Scale = 1 }, Root)

local Shadow = glowImage(Root, Color3.new(0,0,0), 0.35, 40)
local Glow = glowImage(Root, Theme.A, 0.84, 60)
onAccent(function(a) Glow.ImageColor3 = a end)

local Main = make("CanvasGroup", { Name = "Main", Size = UDim2.fromScale(1,1), BackgroundTransparency = 1 }, Root)
round(Main, 18)

local Bg = make("Frame", { Name = "Bg", Size = UDim2.fromScale(1,1), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0, ZIndex = 0 }, Main)
local bgGrad = gradient(Bg, Themes[State.ThemeName or "Dark"][1], Themes[State.ThemeName or "Dark"][2], 65)

local orb1 = make("ImageLabel", { BackgroundTransparency = 1, Image = SHADOW_ID, ScaleType = Enum.ScaleType.Slice, SliceCenter = SLICE, Size = UDim2.fromOffset(460,360), Position = UDim2.new(0,-170,0,-150), ImageTransparency = 0.82, ZIndex = 0 }, Main)
local orb2 = make("ImageLabel", { BackgroundTransparency = 1, Image = SHADOW_ID, ScaleType = Enum.ScaleType.Slice, SliceCenter = SLICE, Size = UDim2.fromOffset(520,380), AnchorPoint = Vector2.new(1,1), Position = UDim2.new(1,190,1,170), ImageTransparency = 0.86, ZIndex = 0 }, Main)
onAccent(function(a) orb1.ImageColor3 = a; orb2.ImageColor3 = a end)

local Border = make("Frame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, ZIndex = 5, Active = false }, Root)
round(Border, 18)
local bStroke = stroke(Border, Color3.new(1,1,1), 2, 0)
local bGrad = make("UIGradient", {
    Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,0), NumberSequenceKeypoint.new(0.5,0.8), NumberSequenceKeypoint.new(1,0) }),
}, bStroke)
onAccent(function(a, a2)
    bGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0,a), ColorSequenceKeypoint.new(0.5,a2), ColorSequenceKeypoint.new(1,a) })
end)

-- Header
local Header = make("Frame", { Name = "Header", Size = UDim2.new(1,0,0,72), BackgroundTransparency = 1 }, Main)
local logoZ = text(Header, "Z", 46, Color3.new(1,1,1), F.Black, { Size = UDim2.fromOffset(56,58), Position = UDim2.new(0,22,0,12), TextXAlignment = Enum.TextXAlignment.Center })
local logoGrad = gradient(logoZ, C.Lilac, Theme.A, 90)
local crown = text(Header, "♛", 17, Theme.A, F.Bold, { Size = UDim2.fromOffset(56,16), Position = UDim2.new(0,22,0,4), TextXAlignment = Enum.TextXAlignment.Center })
onAccent(function(a) logoGrad.Color = ColorSequence.new(C.Lilac, a); crown.TextColor3 = a end)

local title = text(Header, "ZENTRA", 30, Color3.new(1,1,1), F.Black, { Size = UDim2.fromOffset(220,34), Position = UDim2.new(0,88,0,11) })
gradient(title, Color3.new(1,1,1), C.Lilac, 0)

local tag = make("Frame", { Size = UDim2.fromOffset(104,18), Position = UDim2.new(0,90,0,46), BackgroundColor3 = Theme.A, BackgroundTransparency = 0.82 }, Header)
round(tag, 9)
local tagStroke = stroke(tag, Theme.A, 1, 0.5)
local tagText = text(tag, "PREMIUM v2.1", 10, Theme.A, F.Bold, { Size = UDim2.fromScale(1,1), TextXAlignment = Enum.TextXAlignment.Center })
onAccent(function(a)
    tag.BackgroundColor3 = a; tagStroke.Color = a
    tagText.TextColor3 = Color3.new(1,1,1):Lerp(a, 0.35)
end)

local Online = make("Frame", { Size = UDim2.fromOffset(108,34), AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-106,0,19), BackgroundColor3 = C.Field, BackgroundTransparency = 0.25 }, Header)
round(Online, 17); stroke(Online, C.Green, 1, 0.65)
local halo = make("Frame", { Size = UDim2.fromOffset(12,12), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0,22,0.5,0), BackgroundColor3 = C.Green, BackgroundTransparency = 0.5 }, Online)
round(halo, 12)
TweenService:Create(halo, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, -1), { Size = UDim2.fromOffset(26,26), BackgroundTransparency = 1 }):Play()
local dot = make("Frame", { Size = UDim2.fromOffset(10,10), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0,22,0.5,0), BackgroundColor3 = C.Green }, Online)
round(dot, 5)
text(Online, "Online", 14, C.Green, F.Med, { Size = UDim2.new(1,-44,1,0), Position = UDim2.new(0,40,0,0) })

local function HeaderButton(label, xOff, hoverColor)
    local b = make("TextButton", { Size = UDim2.fromOffset(38,34), AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,xOff,0,19), BackgroundColor3 = C.Field, BackgroundTransparency = 0.25, Text = label, TextColor3 = C.Text, TextSize = 15, Font = F.Bold, AutoButtonColor = false }, Header)
    round(b, 10)
    local s = stroke(b, C.Stroke, 1, 0.55)
    b.MouseEnter:Connect(function()
        tween(b, { BackgroundColor3 = hoverColor or Theme.A2, BackgroundTransparency = 0 }, 0.14)
        tween(s, { Transparency = 0.1 }, 0.14)
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundColor3 = C.Field, BackgroundTransparency = 0.25 }, 0.14)
        tween(s, { Transparency = 0.55 }, 0.14)
    end)
    return b
end
local MinBtn = HeaderButton("–", -62)
local CloseBtn = HeaderButton("✕", -16, Color3.fromRGB(220, 55, 80))

local hLine = fadeLine(Header, 71)
hLine.Position = UDim2.new(0,20,0,71)
hLine.Size = UDim2.new(1,-40,0,1)
hLine.BackgroundColor3 = Theme.A
make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.5,0.55), NumberSequenceKeypoint.new(1,1) }) }, hLine)
onAccent(function(a) hLine.BackgroundColor3 = a end)

-- Body
local Body = make("Frame", { Name = "Body", Size = UDim2.new(1,0,1,-72), Position = UDim2.new(0,0,0,72), BackgroundTransparency = 1 }, Main)

-- Sidebar
local Sidebar = make("Frame", { Size = UDim2.new(0,192,1,-62), Position = UDim2.new(0,16,0,12), BackgroundTransparency = 1 }, Body)
text(Sidebar, "NAVIGATION", 10, C.Sub, F.Bold, { Size = UDim2.new(1,0,0,14), Position = UDim2.new(0,10,0,0) })

local TabsDef = {
    { "Aimbot",   "◎", { Left = { "Aimbot", "Visuals" }, Right = { "ESP", "Settings" } } },
    { "ESP",      "◉", { Left = { "ESP" } } },
    { "Visuals",  "▣", { Left = { "Visuals" } } },
    { "Movement", "➤", { Left = { "Movement" } } },
    { "Misc",     "✦", { Left = { "Misc" } } },
    { "Settings", "⚙", { Left = { "Settings" } } },
    { "Credits",  "ⓘ", { Left = { "Credits" } } },
}

local TabHolder = make("Frame", { Size = UDim2.new(1,0,0, #TabsDef * 42), Position = UDim2.new(0,0,0,24), BackgroundTransparency = 1 }, Sidebar)
local Indicator = make("Frame", { Size = UDim2.new(1,0,0,38), BackgroundColor3 = Color3.new(1,1,1), ZIndex = 1 }, TabHolder)
round(Indicator, 11)
local indGrad = gradient(Indicator, Theme.A, Theme.A2, 0)
local indGlow = glowImage(Indicator, Theme.A, 0.7, 12); indGlow.ZIndex = 0
local indBar = make("Frame", { Size = UDim2.fromOffset(3,18), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,0,0.5,0), BackgroundColor3 = Color3.fromRGB(250,244,255), ZIndex = 2 }, Indicator)
round(indBar, 2)
onAccent(function(a, a2)
    indGrad.Color = ColorSequence.new(a, a2)
    indGlow.ImageColor3 = a
end)

-- UserCard
local UserCard = make("Frame", { Size = UDim2.new(1,0,0,60), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), BackgroundColor3 = Color3.new(1,1,1) }, Sidebar)
round(UserCard, 14)
gradient(UserCard, Color3.fromRGB(38,23,70), Color3.fromRGB(24,15,44), 90)
local ucStroke = stroke(UserCard, Theme.A, 1, 0.35)
onAccent(function(a) ucStroke.Color = a end)
local avatar = make("Frame", { Size = UDim2.fromOffset(40,40), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,10,0.5,0), BackgroundColor3 = Color3.fromRGB(12,7,24) }, UserCard)
round(avatar, 20)
local avStroke = stroke(avatar, Theme.A, 2, 0)
onAccent(function(a) avStroke.Color = a end)
local avFallback = text(avatar, "☻", 22, C.Text, F.Bold, { Size = UDim2.fromScale(1,1), TextXAlignment = Enum.TextXAlignment.Center })
local avImage = make("ImageLabel", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Image = "" }, avatar)
round(avImage, 20)
local avDot = make("Frame", { Size = UDim2.fromOffset(11,11), AnchorPoint = Vector2.new(1,1), Position = UDim2.new(1,1,1,1), BackgroundColor3 = C.Green, ZIndex = 3 }, avatar)
round(avDot, 6); stroke(avDot, Color3.fromRGB(24,15,44), 2, 0)
text(UserCard, "ZENTRA USER ♛", 12, C.Text, F.Bold, { Size = UDim2.new(1,-62,0,16), Position = UDim2.new(0,58,0,13) })
local premiumLbl = text(UserCard, "Premium Access", 11, Theme.A, F.Med, { Size = UDim2.new(1,-62,0,14), Position = UDim2.new(0,58,0,31) })
onAccent(function(a) premiumLbl.TextColor3 = Color3.new(1,1,1):Lerp(a, 0.55) end)

task.spawn(function()
    local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
    if ok and img and avImage.Parent then
        avImage.Image = img; avFallback.Visible = false
    end
end)

-- Content
local Page = make("CanvasGroup", { Size = UDim2.new(1,-240,1,-64), Position = UDim2.new(0,224,0,10), BackgroundTransparency = 1 }, Body)
local Content = make("ScrollingFrame", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y }, Page)
onAccent(function(a) Content.ScrollBarImageColor3 = a end)
pad(Content, 0, 2, 10, 12)

local Left = make("Frame", { Size = UDim2.new(0.5,-7,0,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, Content)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,14) }, Left)
local Right = make("Frame", { Size = UDim2.new(0.5,-7,0,0), Position = UDim2.new(0.5,7,0,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, Content)
make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,14) }, Right)

-- Footer
local Footer = make("Frame", { Size = UDim2.new(1,0,0,50), AnchorPoint = Vector2.new(0,1), Position = UDim2.new(0,0,1,0), BackgroundTransparency = 1 }, Body)
local fLine = fadeLine(Footer, 0)
fLine.Position = UDim2.new(0,20,0,0)
fLine.Size = UDim2.new(1,-40,0,1)
fLine.BackgroundColor3 = Theme.A
make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.5,0.7), NumberSequenceKeypoint.new(1,1) }) }, fLine)
onAccent(function(a) fLine.BackgroundColor3 = a end)
local fDot = make("Frame", { Size = UDim2.fromOffset(9,9), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,28,0.5,0), BackgroundColor3 = Theme.A }, Footer)
round(fDot, 5); onAccent(function(a) fDot.BackgroundColor3 = a end)
text(Footer, "ZENTRA Premium v2.1  •  Built with passion.", 11, C.Sub, F.Reg, { Size = UDim2.fromOffset(300,50), Position = UDim2.new(0,46,0,0) })
local statLabel = text(Footer, "", 11, C.Sub, F.Med, { Size = UDim2.fromOffset(190,50), AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-236,0,0), TextXAlignment = Enum.TextXAlignment.Right })

local ResetBtn = make("TextButton", { Size = UDim2.fromOffset(196,34), AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-18,0.5,0), BackgroundColor3 = C.Card, Text = "⟳   Reset Configuration", TextColor3 = C.Text, TextSize = 13, Font = F.Med, AutoButtonColor = false }, Footer)
round(ResetBtn, 11)
local rbStroke = stroke(ResetBtn, Theme.A, 1, 0.35)
onAccent(function(a) rbStroke.Color = a end)
ResetBtn.MouseEnter:Connect(function()
    ResetBtn.BackgroundColor3 = Theme.A2
    tween(ResetBtn, { BackgroundTransparency = 0.2 }, 0.14)
    tween(rbStroke, { Transparency = 0 }, 0.14)
end)
ResetBtn.MouseLeave:Connect(function()
    tween(ResetBtn, { BackgroundColor3 = C.Card, BackgroundTransparency = 0 }, 0.14)
    tween(rbStroke, { Transparency = 0.35 }, 0.14)
end)

----------------------------------------------------------------
-- TOAST
----------------------------------------------------------------
local function Toast(heading, message)
    local t = make("Frame", { Size = UDim2.fromOffset(290,60), AnchorPoint = Vector2.new(1,1), Position = UDim2.new(1,320,1,-26), BackgroundColor3 = Color3.fromRGB(24,15,44) }, Gui)
    round(t, 14)
    local ts = stroke(t, Theme.A, 1, 0.2)
    local tg = glowImage(t, Theme.A, 0.8, 18); tg.ZIndex = 0
    local bar = make("Frame", { Size = UDim2.fromOffset(3,30), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,12,0.5,0), BackgroundColor3 = Theme.A }, t)
    round(bar, 2)
    text(t, heading, 13, C.Text, F.Bold, { Size = UDim2.new(1,-40,0,18), Position = UDim2.new(0,26,0,11) })
    text(t, message, 12, C.Sub, F.Reg, { Size = UDim2.new(1,-40,0,16), Position = UDim2.new(0,26,0,31) })
    tween(t, { Position = UDim2.new(1,-26,1,-26) }, 0.45, Enum.EasingStyle.Back)
    task.delay(3.2, function()
        if t.Parent then
            tween(t, { Position = UDim2.new(1,320,1,-26) }, 0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            task.wait(0.4); t:Destroy()
        end
    end)
end

----------------------------------------------------------------
-- COMPONENTES
----------------------------------------------------------------
local function KeybindBox(parent, defaultKey, callback, rightOffset)
    local btn = make("TextButton", {
        Size = UDim2.fromOffset(34, 22), AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -(rightOffset or 60), 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(0,0,0), Text = defaultKey or "—",
        TextColor3 = C.Text, TextSize = 9, Font = F.Bold, AutoButtonColor = false, ZIndex = 5,
    }, parent)
    round(btn, 4)
    local s = stroke(btn, C.Stroke, 1, 0.4)
    local capturing = false
    btn.MouseButton1Click:Connect(function() capturing = true; btn.Text = "..."; s.Color = Theme.A end)
    UIS.InputBegan:Connect(function(input, gp)
        if not capturing then return end
        if gp then return end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            capturing = false
            btn.Text = input.KeyCode.Name
            s.Color = C.Stroke
            if callback then callback(input.KeyCode.Name) end
            saveState()
        end
    end)
    return { button = btn, set = function(k) btn.Text = k or "—" end }
end

local function Switch(parent, default, onChange, clickTarget, rightPad)
    local state = default
    local holder = make("Frame", { Size = UDim2.fromOffset(44,24), AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1, -(rightPad or 0), 0.5, 0), BackgroundTransparency = 1 }, parent)
    local glow = glowImage(holder, Theme.A, 1, 12)
    local track = make("Frame", { Size = UDim2.fromScale(1,1), BackgroundColor3 = C.Off }, holder)
    round(track, 12)
    local knob = make("Frame", { Size = UDim2.fromOffset(18,18), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,3,0.5,0), BackgroundColor3 = Color3.fromRGB(242,234,255) }, track)
    round(knob, 9)
    local function paint(animate)
        local t = animate and 0.2 or 0
        glow.ImageColor3 = Theme.A
        tween(track, { BackgroundColor3 = state and Theme.A or C.Off }, t)
        tween(knob, { Position = state and UDim2.new(1,-21,0.5,0) or UDim2.new(0,3,0.5,0) }, t, Enum.EasingStyle.Back)
        tween(glow, { ImageTransparency = state and 0.6 or 1 }, t)
    end
    onAccent(function() paint(false) end)
    local function set(v, silent) state = v; paint(true); if onChange and not silent then onChange(v) end end
    local target = clickTarget or make("TextButton", { Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = "" }, holder)
    target.MouseButton1Click:Connect(function() set(not state) end)
    return holder, set
end

local function Toggle(parent, key, label, default, onChange, keybindId, stateKey, onKeybind)
    State[stateKey or key] = State[stateKey or key] ~= nil and State[stateKey or key] or default
    local row = make("TextButton", { Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.Field, BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, parent)
    round(row, 8)
    text(row, label, 13, C.Text, F.Reg, { Size = UDim2.new(0.55,0,1,0), Position = UDim2.new(0,10,0,0) })
    local kb
    if keybindId then
        kb = KeybindBox(row, State.Keybinds[keybindId], function(k) State.Keybinds[keybindId] = k; if onKeybind then onKeybind(k) end end, 62)
    end
    local _, set = Switch(row, State[stateKey or key], function(v)
        State[stateKey or key] = v
        if onChange then onChange(v) end
        saveState()
        notify(v and "Ativado" or "Desativado", label, v and "on" or "off")
        pushActivity(label, v)
    end, row, 10)
    row.MouseEnter:Connect(function() tween(row, { BackgroundTransparency = 0.55 }, 0.12) end)
    row.MouseLeave:Connect(function() tween(row, { BackgroundTransparency = 1 }, 0.12) end)
    return { row = row, set = set, keybind = kb }
end

local function Slider(parent, key, label, min, max, default, dec, suffix, onChange, stateKey, onCommit)
    local row = make("Frame", { Size = UDim2.new(1,0,0,38), BackgroundTransparency = 1 }, parent)
    text(row, label, 13, C.Text, F.Reg, { Size = UDim2.new(0.38,0,1,0), Position = UDim2.new(0,10,0,0) })
    local track = make("Frame", { Size = UDim2.new(0.34,0,0,6), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0.42,0,0.5,0), BackgroundColor3 = C.Off }, row)
    round(track, 3)
    local fill = make("Frame", { Size = UDim2.fromScale(0,1), BackgroundColor3 = Color3.new(1,1,1) }, track)
    round(fill, 3)
    local fillGrad = gradient(fill, Theme.A2, Theme.A, 0)
    local knob = make("Frame", { Size = UDim2.fromOffset(14,14), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0,0.5), BackgroundColor3 = Color3.fromRGB(228,210,255), ZIndex = 2 }, track)
    round(knob, 7)
    local knobStroke = stroke(knob, Theme.A, 2, 0)
    onAccent(function(a, a2) fillGrad.Color = ColorSequence.new(a2, a); knobStroke.Color = a end)
    local pill = make("Frame", { Size = UDim2.fromOffset(52,24), AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-10,0.5,0), BackgroundColor3 = C.Field }, row)
    round(pill, 7); stroke(pill, C.Stroke, 1, 0.55)
    local val = text(pill, "", 12, C.Text, F.Med, { Size = UDim2.fromScale(1,1), TextXAlignment = Enum.TextXAlignment.Center })
    local function apply(v)
        local m = 10 ^ (dec or 0)
        v = math.clamp(math.floor(v * m + 0.5) / m, min, max)
        State[stateKey or key] = v
        local a = (v - min) / (max - min)
        fill.Size = UDim2.new(a,0,1,0)
        knob.Position = UDim2.new(a,0,0.5,0)
        val.Text = (dec and dec > 0) and string.format("%." .. dec .. "f", v) or (tostring(v) .. (suffix or ""))
        if onChange then onChange(v) end
    end
    apply(State[stateKey or key] or default)
    local hit = make("TextButton", { Size = UDim2.new(1,12,0,26), AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0.5,0,0.5,0), BackgroundTransparency = 1, Text = "" }, track)
    local dragging = false
    local function fromX(x)
        local a = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        apply(min + (max - min) * a)
    end
    hit.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            tween(knob, { Size = UDim2.fromOffset(18,18) }, 0.12, Enum.EasingStyle.Back)
            fromX(i.Position.X)
        end
    end)
    bind(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then fromX(i.Position.X) end
    end)
    bind(UIS.InputEnded, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            tween(knob, { Size = UDim2.fromOffset(14,14) }, 0.12)
            saveState()
            if onCommit then onCommit(State[stateKey or key]) end
        end
    end)
    return { row = row, set = apply }
end

local function Dropdown(parent, key, label, options, default, useColors, icon, onChange, stateKey)
    local box = make("Frame", { Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, parent)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,0) }, box)
    local row = make("Frame", { Size = UDim2.new(1,0,0,34), BackgroundTransparency = 1, LayoutOrder = 1 }, box)
    text(row, label, 13, C.Text, F.Reg, { Size = UDim2.new(0.4,0,1,0), Position = UDim2.new(0,10,0,0) })
    local btn = make("TextButton", { Size = UDim2.fromOffset(168,28), AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-10,0.5,0), BackgroundColor3 = C.Field, Text = "", AutoButtonColor = false }, row)
    round(btn, 8)
    local btnStroke = stroke(btn, C.Stroke, 1, 0.4)
    local swatch, textX = nil, 10
    if useColors then
        swatch = make("Frame", { Size = UDim2.fromOffset(14,14), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,9,0.5,0), BackgroundColor3 = Theme.A }, btn)
        round(swatch, 4); stroke(swatch, Color3.new(1,1,1), 1, 0.7)
        textX = 31
    elseif icon then
        text(btn, icon, 13, C.Text, F.Reg, { Size = UDim2.fromOffset(18,28), Position = UDim2.new(0,9,0,0) })
        textX = 30
    end
    local valLabel = text(btn, "", 13, C.Text, F.Reg, { Size = UDim2.new(1,-textX-24,1,0), Position = UDim2.new(0,textX,0,0) })
    local arrow = text(btn, "▾", 14, C.Sub, F.Bold, { Size = UDim2.fromOffset(20,28), Position = UDim2.new(1,-24,0,0), TextXAlignment = Enum.TextXAlignment.Center })
    local listH = #options * 30 + 6
    local holder = make("Frame", { Size = UDim2.new(1,0,0,0), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 2 }, box)
    local list = make("Frame", { Size = UDim2.fromOffset(168, listH), AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-10,0,2), BackgroundColor3 = C.Field }, holder)
    round(list, 8)
    local listStroke = stroke(list, Theme.A, 1, 0.55)
    pad(list, 4, 4, 4, 4)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,2) }, list)
    onAccent(function(a) listStroke.Color = a end)
    local items = {}
    local isOpen = false
    local function close()
        if not isOpen then return end
        isOpen = false
        tween(holder, { Size = UDim2.new(1,0,0,0) }, 0.2, Enum.EasingStyle.Quint)
        tween(arrow, { Rotation = 0 }, 0.2)
        tween(btnStroke, { Transparency = 0.4 }, 0.2)
    end
    local function open()
        isOpen = true
        tween(holder, { Size = UDim2.new(1,0,0, listH + 4) }, 0.24, Enum.EasingStyle.Quint)
        tween(arrow, { Rotation = 180 }, 0.2)
        tween(btnStroke, { Transparency = 0 }, 0.2)
    end
    local function set(v)
        State[stateKey or key] = v
        valLabel.Text = v
        if swatch then swatch.BackgroundColor3 = ColorOptions[v] or Theme.A end
        for _, it in ipairs(items) do
            it.label.TextColor3 = (it.name == v) and Theme.A or C.Text
            it.label.Font = (it.name == v) and F.Bold or F.Reg
        end
        if onChange then onChange(v) end
        saveState()
    end
    for _, opt in ipairs(options) do
        local item = make("TextButton", { Size = UDim2.new(1,0,0,28), BackgroundColor3 = Theme.A2, BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, list)
        round(item, 6)
        local tx = 10
        if useColors then
            local s = make("Frame", { Size = UDim2.fromOffset(12,12), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,9,0.5,0), BackgroundColor3 = ColorOptions[opt] }, item)
            round(s, 3); tx = 29
        end
        local lbl = text(item, opt, 12, C.Text, F.Reg, { Size = UDim2.new(1,-tx,1,0), Position = UDim2.new(0,tx,0,0) })
        table.insert(items, { name = opt, label = lbl })
        item.MouseEnter:Connect(function() item.BackgroundColor3 = Theme.A2; tween(item, { BackgroundTransparency = 0.35 }, 0.1) end)
        item.MouseLeave:Connect(function() tween(item, { BackgroundTransparency = 1 }, 0.1) end)
        item.MouseButton1Click:Connect(function() set(opt); close() end)
    end
    btn.MouseButton1Click:Connect(function() if isOpen then close() else open() end end)
    set(State[stateKey or key] or default)
    return box
end

local function Card(title, icon, subtitle)
    local card = make("Frame", { Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.new(1,1,1) }, nil)
    round(card, 14)
    make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(36,22,66), Color3.fromRGB(22,14,40)), Rotation = 90 }, card)
    local st = stroke(card, Color3.new(1,1,1), 1, 0)
    local stGrad = make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,0.3), NumberSequenceKeypoint.new(1,0.82) }) }, st)
    onAccent(function(a) stGrad.Color = ColorSequence.new(a, C.Stroke) end)
    pad(card, 14, 12, 14, 14)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,4) }, card)
    local head = make("Frame", { Size = UDim2.new(1,0,0,50), BackgroundTransparency = 1, LayoutOrder = 0 }, card)
    local iconBox = make("Frame", { Size = UDim2.fromOffset(40,40), AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,0,0.5,0), BackgroundColor3 = Color3.new(1,1,1) }, head)
    round(iconBox, 11)
    local ibGrad = gradient(iconBox, Theme.A, Theme.A2, 45)
    local ibGlow = glowImage(iconBox, Theme.A, 0.75, 10); ibGlow.ZIndex = 0
    onAccent(function(a, a2) ibGrad.Color = ColorSequence.new(a, a2); ibGlow.ImageColor3 = a end)
    text(iconBox, icon, 20, Color3.fromRGB(250,244,255), F.Bold, { Size = UDim2.fromScale(1,1), TextXAlignment = Enum.TextXAlignment.Center })
    text(head, title, 19, C.Text, F.Bold, { Size = UDim2.new(1,-120,0,24), Position = UDim2.new(0,52,0,5) })
    text(head, subtitle, 12, C.Sub, F.Reg, { Size = UDim2.new(1,-120,0,16), Position = UDim2.new(0,52,0,29) })
    local div = fadeLine(card, 0)
    div.LayoutOrder = 1
    div.BackgroundColor3 = Theme.A
    make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.5,0.45), NumberSequenceKeypoint.new(1,1) }) }, div)
    onAccent(function(a) div.BackgroundColor3 = a end)
    local body = make("Frame", { Size = UDim2.new(1,0,0,0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 2 }, card)
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,2) }, body)
    pad(body, 0, 4, 0, 0)
    return card, body
end

----------------------------------------------------------------
-- 9. CARDS DE CONTEÚDO
----------------------------------------------------------------
local Cards = {}

do -- AIMBOT
    local card, body = Card("Aimbot", "◎", "Configure your aim assist settings.")
    Toggle(body, "AimbotAtivo", "Enable Aimbot", false, function(v) end, "aim_toggle")
    Toggle(body, "WallcheckAtivo", "Wallcheck", false, function(v) end, "aim_wall")
    Toggle(body, "TravarAlvo", "Travar Alvo", true, function(v) end, "aim_lock")
    Toggle(body, "TeamcheckAtivo", "Teamcheck", true, function(v) end, "aim_team")
    Dropdown(body, "AimPart", "Aim Part", { "Head", "Torso", "HumanoidRootPart" }, "Head", false, "☻")
    Slider(body, "ForcaSuavizar", "Smoothness", 0.05, 1, 0.95, 2)
    Slider(body, "AimFOV", "FOV", 40, 300, 120, 0)
    Slider(body, "AimDistance", "Max Distance", 100, 15000, 5000, 0)
    Toggle(body, "ShowFOV", "Show FOV", true, function(v)
        if fovCircle then fovCircle.Visible = v end
    end, "aim_showfov")
    Dropdown(body, "FOVColorName", "FOV Color", ColorNames, "Purple", true, nil, function(v)
        if fovStroke then fovStroke.Color = ColorOptions[v] or Theme.A end
    end)
    Cards.Aimbot = card
end

do -- ESP
    local card, body = Card("ESP", "◉", "Visual enhancements.")
    Toggle(body, "ESPEnabled", "Enable ESP", false, function(v) end, "esp_toggle")
    Toggle(body, "ESPOutline", "Outline", true, function(v) end, "esp_outline")
    Toggle(body, "ESPBox", "Boxes", true, function(v) end, "esp_box")
    Toggle(body, "ESPSkeleton", "Skeleton", false, function(v) end, "esp_skel")
    Toggle(body, "ESPName", "Names", true, function(v) end, "esp_name")
    Toggle(body, "ESPHealth", "Health Bar", true, function(v) end, "esp_hp")
    Toggle(body, "ESPDistanceText", "Distance", true, function(v) end, "esp_dist")
    Toggle(body, "ESPTeamcheck", "Teamcheck", true, function(v) end, "esp_team")
    Slider(body, "ESPDistance", "Max Distance", 100, 15000, 5000, 0)
    Slider(body, "ESPBoxThickness", "Box Thickness", 1, 5, 1.5, 1)
    Dropdown(body, "ESPBoxStyle", "Box Style", { "Corner", "Full", "3D" }, "Corner")
    Dropdown(body, "ESPColorName", "Color", ColorNames, "Purple", true, nil, function(v)
        local col = ColorOptions[v] or ColorOptions.Purple
        State.ESPColor = { R = col.R, G = col.G, B = col.B }
    end)
    Cards.ESP = card
end

do -- VISUALS
    local card, body = Card("Visuals", "▣", "Customize visual features.")
    Toggle(body, "FullbrightOn", "Fullbright", false, function(v) applyFullbright() end, "vis_fb")
    Toggle(body, "Crosshair", "Crosshair", false)
    Dropdown(body, "CrosshairStyle", "Crosshair Style", { "Circle", "Cross", "Dot" }, "Circle")
    Dropdown(body, "CrosshairColorName", "Crosshair Color", ColorNames, "Purple", true)
    Toggle(body, "Tracers", "Tracers", false)
    Toggle(body, "Snaplines", "Snaplines", false)
    Slider(body, "FOV", "Camera FOV", 70, 120, 70, 0, nil, function(v) applyFOV() end)
    Cards.Visuals = card
end

do -- MOVEMENT
    local card, body = Card("Movement", "➤", "Movement options.")
    Toggle(body, "SpeedEnabled", "Speed", false, function(v) applySpeed() end, "mov_speed")
    Slider(body, "SpeedValue", "WalkSpeed", 16, 300, 50, 0, nil, function(v) applySpeed() end)
    Toggle(body, "JumpEnabled", "Jump", false, function(v) applyJump() end, "mov_jump")
    Slider(body, "JumpValue", "JumpPower", 50, 500, 100, 0, nil, function(v) applyJump() end)
    Toggle(body, "FlyEnabled", "Fly", false, function(v) setFly(v) end, "mov_fly")
    Slider(body, "FlySpeed", "Fly Speed", 10, 300, 50, 0)
    Toggle(body, "NoclipEnabled", "Noclip", false, function(v) if v then startNoclip() end end, "mov_noclip")
    Toggle(body, "InfJumpEnabled", "Inf Jump", false, nil, "mov_infjump")
    Cards.Movement = card
end

do -- MISC
    local card, body = Card("Misc", "✦", "Miscellaneous options.")
    Toggle(body, "GodEnabled", "Godmode", false, function(v) if v then startGod() end end, "misc_god")
    local b1 = make("TextButton", { Size = UDim2.new(0.5,-4,0,32), BackgroundColor3 = C.Field, Text = "Test Notification", TextColor3 = C.Text, TextSize = 12, Font = F.Med, AutoButtonColor = false }, body)
    round(b1, 8)
    b1.MouseButton1Click:Connect(function() notify("Test", "Notificação de teste", "info") end)
    local b2 = make("TextButton", { Size = UDim2.new(0.5,-4,0,32), Position = UDim2.new(0.5,4,0,0), BackgroundColor3 = C.Field, Text = "Clear Activity", TextColor3 = C.Text, TextSize = 12, Font = F.Med, AutoButtonColor = false }, body)
    round(b2, 8)
    b2.MouseButton1Click:Connect(function() RecentActivity = {}; notify("Cleared", "Activity log limpo", "info") end)
    Cards.Misc = card
end

do -- SETTINGS
    local card, body = Card("Settings", "⚙", "Adjust interface settings.")
    Dropdown(body, "ThemeName", "UI Theme", { "Dark", "Midnight", "Obsidian" }, "Dark", false, nil, function(v)
        bgGrad.Color = ColorSequence.new(Themes[v][1], Themes[v][2])
    end)
    Dropdown(body, "AccentName", "Accent Color", ColorNames, "Purple", true, nil, function(v)
        setAccent(ColorOptions[v])
    end)
    Slider(body, "InterfaceScale", "UI Scale", 60, 140, 100, 0, "%", function(v)
        RootScale.Scale = v / 100
    end)
    local kbRow = make("Frame", { Size = UDim2.new(1,0,0,34), BackgroundColor3 = C.Field, BackgroundTransparency = 1 }, body)
    round(kbRow, 8)
    text(kbRow, "Toggle Key", 13, C.Text, F.Reg, { Size = UDim2.new(0.55,0,1,0), Position = UDim2.new(0,10,0,0) })
    KeybindBox(kbRow, State.ToggleKey, function(k) State.ToggleKey = k; saveState() end, 10)
    Toggle(body, "EnableAnimations", "Animations", true)
    Toggle(body, "ParticleEffects", "Particle Effects", true)
    Toggle(body, "HoloEffects", "Holo Effects", true)
    Toggle(body, "ReduceMotion", "Reduce Motion", false)
    Toggle(body, "AnimatedBackground", "Animated Background", true)
    Toggle(body, "RememberPosition", "Remember Position", true)
    Toggle(body, "LockPosition", "Lock Position", false)
    Toggle(body, "CompactMode", "Compact Mode", false)
    Toggle(body, "ShowTooltips", "Show Tooltips", true)
    Toggle(body, "ShowDebug", "Show Debug Info", false)
    Cards.Settings = card
end

do -- CREDITS
    local card, body = Card("Credits", "ⓘ", "About this interface.")
    text(body, "ZENTRA Premium v2.1", 14, C.Text, F.Med, { Size = UDim2.new(1,-10,0,24), Position = UDim2.new(0,10,0,0) })
    text(body, "Built with passion. UI by ZENTRA, logic by Patriarca.77.", 12, C.Sub, F.Reg, { Size = UDim2.new(1,-10,0,20), Position = UDim2.new(0,10,0,26) })
    text(body, "Features: Aimbot • ESP • Visuals • Movement • Misc", 11, C.Sub, F.Reg, { Size = UDim2.new(1,-10,0,18), Position = UDim2.new(0,10,0,50) })
    Cards.Credits = card
end

----------------------------------------------------------------
-- 10. NAVEGAÇÃO
----------------------------------------------------------------
local tabButtons = {}
local current = 0

local function selectTab(index, instant)
    if index == current then return end
    current = index
    local layout = TabsDef[index][3]
    for _, c in pairs(Cards) do c.Parent = nil end
    for i, name in ipairs(layout.Left or {}) do
        if Cards[name] then Cards[name].LayoutOrder = i; Cards[name].Parent = Left end
    end
    for i, name in ipairs(layout.Right or {}) do
        if Cards[name] then Cards[name].LayoutOrder = i; Cards[name].Parent = Right end
    end
    Left.Size = layout.Right and UDim2.new(0.5,-7,0,0) or UDim2.new(1,0,0,0)
    Content.CanvasPosition = Vector2.new(0,0)
    tween(Indicator, { Position = UDim2.new(0,0,0,(index-1)*42) }, instant and 0 or 0.3, Enum.EasingStyle.Quint)
    for i, t in ipairs(tabButtons) do
        local active = i == index
        tween(t.label, { TextColor3 = active and Color3.fromRGB(255,255,255) or C.Sub }, 0.2)
        tween(t.icon, { TextColor3 = active and Color3.fromRGB(255,255,255) or Theme.A }, 0.2)
        t.label.Font = active and F.Bold or F.Med
    end
    if not instant then
        Page.GroupTransparency = 1
        Content.Position = UDim2.fromOffset(0,14)
        tween(Page, { GroupTransparency = 0 }, 0.28)
        tween(Content, { Position = UDim2.fromOffset(0,0) }, 0.36, Enum.EasingStyle.Quint)
    end
end

for i, t in ipairs(TabsDef) do
    local b = make("TextButton", { Size = UDim2.new(1,0,0,38), Position = UDim2.new(0,0,0,(i-1)*42), BackgroundColor3 = C.Field, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3 }, TabHolder)
    round(b, 11)
    local icon = text(b, t[2], 18, Theme.A, F.Bold, { Size = UDim2.fromOffset(42,38), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
    local lbl = text(b, t[1], 15, C.Sub, F.Med, { Size = UDim2.new(1,-52,1,0), Position = UDim2.new(0,50,0,0), ZIndex = 4 })
    tabButtons[i] = { btn = b, icon = icon, label = lbl }
    b.MouseEnter:Connect(function()
        if current ~= i then tween(b, { BackgroundTransparency = 0.6 }, 0.14); tween(lbl, { TextColor3 = C.Text }, 0.14) end
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundTransparency = 1 }, 0.14)
        if current ~= i then tween(lbl, { TextColor3 = C.Sub }, 0.14) end
    end)
    b.MouseButton1Click:Connect(function() selectTab(i) end)
end
onAccent(function()
    for i, t in ipairs(tabButtons) do
        if i ~= current then t.icon.TextColor3 = Theme.A end
    end
end)
selectTab(1, true)

----------------------------------------------------------------
-- 11. DRAG / FADE / MINIMIZE / CLOSE / TOGGLE
----------------------------------------------------------------
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = Root.Position
    end
end)
bind(UIS.InputChanged, function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = (i.Position - dragStart) / RootScale.Scale
        Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
bind(UIS.InputEnded, function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
        if State.RememberPosition then saveState() end
    end
end)

local visible = true
local function fade(show)
    local t = 0.26
    if show then Root.Visible = true; RootScale.Scale = (State.InterfaceScale or 100)/100 * 0.94 end
    tween(RootScale, { Scale = show and (State.InterfaceScale or 100)/100 or (State.InterfaceScale or 100)/100 * 0.94 }, t, Enum.EasingStyle.Quint)
    tween(Main, { GroupTransparency = show and 0 or 1 }, t)
    tween(bStroke, { Transparency = show and 0 or 1 }, t)
    tween(Shadow, { ImageTransparency = show and 0.35 or 1 }, t)
    tween(Glow, { ImageTransparency = show and 0.84 or 1 }, t)
    if not show then
        task.delay(t, function() if not visible then Root.Visible = false end end)
    end
end

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        tween(Root, { Size = UDim2.fromOffset(W,72) }, 0.3, Enum.EasingStyle.Quint)
        task.delay(0.2, function() if minimized then Body.Visible = false end end)
    else
        Body.Visible = true
        tween(Root, { Size = UDim2.fromOffset(W,H) }, 0.3, Enum.EasingStyle.Quint)
    end
end)
CloseBtn.MouseButton1Click:Connect(function()
    visible = false; fade(false)
    task.delay(0.3, function() Gui:Destroy() end)
end)

-- Input global (toggle + keybinds)
UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if i.KeyCode.Name == State.ToggleKey then
        visible = not visible; fade(visible); return
    end
    for id, keyName in pairs(State.Keybinds) do
        if keyName and keyName == i.KeyCode.Name then
            local map = {
                aim_toggle = function() State.AimbotAtivo = not State.AimbotAtivo; notify(State.AimbotAtivo and "Ativado" or "Desativado", "Aimbot", State.AimbotAtivo and "on" or "off"); pushActivity("Aimbot", State.AimbotAtivo); saveState() end,
                aim_wall = function() State.WallcheckAtivo = not State.WallcheckAtivo; notify(State.WallcheckAtivo and "Ativado" or "Desativado", "Wallcheck", State.WallcheckAtivo and "on" or "off"); saveState() end,
                aim_lock = function() State.TravarAlvo = not State.TravarAlvo; notify(State.TravarAlvo and "Ativado" or "Desativado", "Travar Alvo", State.TravarAlvo and "on" or "off"); saveState() end,
                aim_team = function() State.TeamcheckAtivo = not State.TeamcheckAtivo; notify(State.TeamcheckAtivo and "Ativado" or "Desativado", "Teamcheck", State.TeamcheckAtivo and "on" or "off"); saveState() end,
                aim_showfov = function() State.ShowFOV = not State.ShowFOV; if fovCircle then fovCircle.Visible = State.ShowFOV end; saveState() end,
                esp_toggle = function() State.ESPEnabled = not State.ESPEnabled; notify(State.ESPEnabled and "Ativado" or "Desativado", "ESP", State.ESPEnabled and "on" or "off"); pushActivity("ESP", State.ESPEnabled); saveState() end,
                esp_outline = function() State.ESPOutline = not State.ESPOutline; saveState() end,
                esp_box = function() State.ESPBox = not State.ESPBox; saveState() end,
                esp_skel = function() State.ESPSkeleton = not State.ESPSkeleton; saveState() end,
                esp_name = function() State.ESPName = not State.ESPName; saveState() end,
                esp_hp = function() State.ESPHealth = not State.ESPHealth; saveState() end,
                esp_dist = function() State.ESPDistanceText = not State.ESPDistanceText; saveState() end,
                esp_team = function() State.ESPTeamcheck = not State.ESPTeamcheck; saveState() end,
                vis_fb = function() State.FullbrightOn = not State.FullbrightOn; applyFullbright(); notify(State.FullbrightOn and "Ativado" or "Desativado", "Fullbright", State.FullbrightOn and "on" or "off"); saveState() end,
                mov_speed = function() State.SpeedEnabled = not State.SpeedEnabled; applySpeed(); notify(State.SpeedEnabled and "Ativado" or "Desativado", "Speed", State.SpeedEnabled and "on" or "off"); saveState() end,
                mov_jump = function() State.JumpEnabled = not State.JumpEnabled; applyJump(); notify(State.JumpEnabled and "Ativado" or "Desativado", "Jump", State.JumpEnabled and "on" or "off"); saveState() end,
                mov_fly = function() setFly(not State.FlyEnabled); notify(State.FlyEnabled and "Ativado" or "Desativado", "Fly", State.FlyEnabled and "on" or "off"); saveState() end,
                mov_noclip = function() State.NoclipEnabled = not State.NoclipEnabled; if State.NoclipEnabled then startNoclip() end; notify(State.NoclipEnabled and "Ativado" or "Desativado", "Noclip", State.NoclipEnabled and "on" or "off"); saveState() end,
                mov_infjump = function() State.InfJumpEnabled = not State.InfJumpEnabled; notify(State.InfJumpEnabled and "Ativado" or "Desativado", "Inf Jump", State.InfJumpEnabled and "on" or "off"); saveState() end,
                misc_god = function() State.GodEnabled = not State.GodEnabled; if State.GodEnabled then startGod() end; notify(State.GodEnabled and "Ativado" or "Desativado", "Godmode", State.GodEnabled and "on" or "off"); saveState() end,
            }
            local h = map[id]
            if h then h() end
            break
        end
    end
end)

----------------------------------------------------------------
-- 12. FOV CIRCLE
----------------------------------------------------------------
local fovCircle = make("Frame", {
    Size = UDim2.new(0, State.AimFOV * 2, 0, State.AimFOV * 2),
    Position = UDim2.new(0.5, -State.AimFOV, 0.5, -State.AimFOV),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    Visible = State.ShowFOV,
}, Gui)
round(fovCircle, 9999)
local fovStroke = stroke(fovCircle, ColorOptions[State.FOVColorName] or Theme.A, 2, 0)
fovStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

Slider_UpdateFOV = function(v)
    fovCircle.Size = UDim2.new(0, v * 2, 0, v * 2)
    fovCircle.Position = UDim2.new(0.5, -v, 0.5, -v)
end

ResetBtn.MouseButton1Click:Connect(function()
    if writefile and isfile and delfile then pcall(function() if isfile(CONFIG.SaveFile) then delfile(CONFIG.SaveFile) end end) end
    Toast("Configuration reset", "Restart the script to apply defaults.")
end)

-- Borda animada + FPS / ping
local acc, frames = 0, 0
bind(RunService.Heartbeat, function(dt)
    if Root.Visible then bGrad.Rotation = (bGrad.Rotation + dt * 55) % 360 end
    acc += dt; frames += 1
    if acc >= 0.5 then
        local fps = math.floor(frames / acc + 0.5)
        local ok, ping = pcall(function() return math.floor(LP:GetNetworkPing() * 1000 + 0.5) end)
        statLabel.Text = string.format("FPS %d   •   PING %s", fps, ok and (tostring(ping) .. " ms") or "--")
        acc, frames = 0, 0
    end
end)

-- Entrada
RootScale.Scale = (State.InterfaceScale or 100)/100 * 0.94
Main.GroupTransparency = 1
bStroke.Transparency = 1
Shadow.ImageTransparency = 1
Glow.ImageTransparency = 1
fade(true)
task.delay(0.5, function()
    Toast("ZENTRA loaded", "Press " .. State.ToggleKey .. " to show or hide the menu.")
end)

applySpeed(); applyJump(); applyFullbright(); applyFOV()
if State.NoclipEnabled then startNoclip() end
if State.GodEnabled then startGod() end
if State.FlyEnabled then setFly(true) end

game:BindToClose(function() saveState() end)

----------------------------------------------------------------
-- 13. SISTEMA DE LICENÇA — LOOP DE VERIFICAÇÃO (2s)
----------------------------------------------------------------
stopAll = function()
    running = false

    -- Desliga funções de jogo
    pcall(function() if State.FlyEnabled then setFly(false) end end)
    pcall(function() State.NoclipEnabled = false end)
    pcall(function() State.GodEnabled = false end)
    pcall(function() State.SpeedEnabled = false; applySpeed() end)
    pcall(function() State.JumpEnabled = false; applyJump() end)
    pcall(function() State.FullbrightOn = false; applyFullbright() end)
    pcall(function() State.AimbotAtivo = false end)
    pcall(function() State.ESPEnabled = false end)

    -- Desconecta todas as conexões registradas
    for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end

    -- Destrói highlights e drawings do ESP
    for plr, h in pairs(highlights) do pcall(function() h:Destroy() end) end
    for plr, e in pairs(espDrawings) do
        for _, grp in pairs({e.box, e.skel}) do
            for _, l in pairs(grp) do pcall(function() l:Remove() end) end
        end
        for _, d in pairs({e.name, e.healthText, e.distText, e.healthBarBg, e.healthBarFill}) do
            pcall(function() d:Remove() end)
        end
    end

    -- Destrói a UI
    pcall(function() Gui:Destroy() end)
    pcall(function() if NotifGui then NotifGui:Destroy() end end)

    -- Aviso de licença expirada
    aviso("Licença expirada", "Seu tempo de licença acabou. Renove em " .. DISCORD_LINK, 10)

    -- Destrói o script
    task.delay(0.5, function() pcall(function() script:Destroy() end) end)
end

task.spawn(function()
    while running do
        task.wait(2)
        if not running then break end
        local ok, reason = checkLicense()
        if not ok then
            stopAll()
            break
        end
    end
end)

print("[ZENTRA] v2.1 Licensed loaded | UI ZENTRA + logic ZENITH")
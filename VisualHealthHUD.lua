--// VISUAL HEALTH HUD
--// Visual only. Does not modify health, damage, weapons or remotes.

if getgenv and getgenv().VisualHealthHUD then
    return
end

if getgenv then
    getgenv().VisualHealthHUD = true
end

--------------------------------------------------
-- SERVICES
--------------------------------------------------

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--------------------------------------------------
-- SETTINGS
--------------------------------------------------

local SETTINGS = {
    -- Distance at which other players' HP/damage/regeneration disappear
    MaxDistance = 35,

    -- Regeneration of 1 HP is ignored
    MinimumRegenToShow = 2,

    -- Damage sounds
    SmallDamageSound = "rbxassetid://103880405937354",
    BigDamageSound = "rbxassetid://137842884849910",

    -- Regen sound
    RegenSound = "rbxassetid://99621039944441",

    -- Damage number lifetime
    DamageLifetime = 0.9,
    DamageRise = 2.6,
}

--------------------------------------------------
-- HEALTH COLOR
--------------------------------------------------

local function GetHealthColor(percent)

    percent = math.clamp(percent, 0, 1)

    -- 0-25% = RED
    if percent <= 0.25 then

        return Color3.fromRGB(
            255,
            55,
            55
        )

    -- 25-50% = RED -> YELLOW
    elseif percent <= 0.50 then

        local t =
            (percent - 0.25) / 0.25

        return Color3.fromRGB(
            255,
            math.floor(55 + 190 * t),
            55
        )

    -- 50-100% = YELLOW -> GREEN
    else

        local t =
            (percent - 0.50) / 0.50

        return Color3.fromRGB(
            math.floor(255 - 175 * t),
            245,
            math.floor(55 + 85 * t)
        )

    end
end

--------------------------------------------------
-- DISTANCE CHECK
--------------------------------------------------

local function IsNearPlayer(character)

    if not character then
        return false
    end

    local myCharacter =
        LocalPlayer.Character

    if not myCharacter then
        return false
    end

    local myRoot =
        myCharacter:FindFirstChild(
            "HumanoidRootPart"
        )

    local theirRoot =
        character:FindFirstChild(
            "HumanoidRootPart"
        )

    if not myRoot or not theirRoot then
        return false
    end

    return (
        (myRoot.Position - theirRoot.Position).Magnitude
        <= SETTINGS.MaxDistance
    )
end

--------------------------------------------------
-- REMOVE OLD GUI
--------------------------------------------------

local old =
    PlayerGui:FindFirstChild(
        "VisualHealthHUD"
    )

if old then
    old:Destroy()
end

--------------------------------------------------
-- ROOT GUI
--------------------------------------------------

local GUI =
    Instance.new("ScreenGui")

GUI.Name =
    "VisualHealthHUD"

GUI.IgnoreGuiInset = true
GUI.ResetOnSpawn = false
GUI.ZIndexBehavior =
    Enum.ZIndexBehavior.Sibling

GUI.Parent = PlayerGui

--------------------------------------------------
-- MAIN HEALTH HUD
-- 1.5x SIZE
--------------------------------------------------

local HUD =
    Instance.new("Frame")

HUD.Name =
    "Health"

HUD.AnchorPoint =
    Vector2.new(0, 0.5)

-- Far left, approximately 2cm from screen edge
HUD.Position =
    UDim2.new(
        0,
        25,
        0.70,
        0
    )

-- Previous 325x47 -> approximately 1.5x
HUD.Size =
    UDim2.fromOffset(
        488,
        71
    )

HUD.BackgroundTransparency = 1
HUD.Parent = GUI

--------------------------------------------------
-- HEALTH ICON
--------------------------------------------------

local Icon =
    Instance.new("Frame")

Icon.Name =
    "Icon"

Icon.Position =
    UDim2.fromOffset(
        0,
        6
    )

Icon.Size =
    UDim2.fromOffset(
        59,
        59
    )

Icon.BackgroundColor3 =
    Color3.fromRGB(
        50,
        80,
        55
    )

Icon.BorderSizePixel = 0
Icon.Parent = HUD

local IconStroke =
    Instance.new("UIStroke")

IconStroke.Color =
    Color3.fromRGB(
        100,
        255,
        120
    )

IconStroke.Thickness = 3

IconStroke.Parent =
    Icon

--------------------------------------------------
-- PLUS ICON
--------------------------------------------------

local PlusVertical =
    Instance.new("Frame")

PlusVertical.AnchorPoint =
    Vector2.new(
        0.5,
        0.5
    )

PlusVertical.Position =
    UDim2.fromScale(
        0.5,
        0.5
    )

PlusVertical.Size =
    UDim2.fromOffset(
        10,
        36
    )

PlusVertical.BackgroundColor3 =
    Color3.fromRGB(
        240,
        255,
        240
    )

PlusVertical.BorderSizePixel = 0
PlusVertical.Parent = Icon

local PlusHorizontal =
    Instance.new("Frame")

PlusHorizontal.AnchorPoint =
    Vector2.new(
        0.5,
        0.5
    )

PlusHorizontal.Position =
    UDim2.fromScale(
        0.5,
        0.5
    )

PlusHorizontal.Size =
    UDim2.fromOffset(
        36,
        10
    )

PlusHorizontal.BackgroundColor3 =
    Color3.fromRGB(
        240,
        255,
        240
    )

PlusHorizontal.BorderSizePixel = 0
PlusHorizontal.Parent = Icon

--------------------------------------------------
-- HEALTH TEXT
--------------------------------------------------

local Title =
    Instance.new("TextLabel")

Title.BackgroundTransparency = 1

Title.Position =
    UDim2.fromOffset(
        72,
        0
    )

Title.Size =
    UDim2.fromOffset(
        160,
        30
    )

Title.Font =
    Enum.Font.GothamBold

Title.Text =
    "HEALTH"

Title.TextSize = 27

Title.TextColor3 =
    Color3.fromRGB(
        220,
        220,
        220
    )

Title.TextStrokeTransparency =
    0.5

Title.TextXAlignment =
    Enum.TextXAlignment.Left

Title.Parent = HUD

--------------------------------------------------
-- PERCENT
--------------------------------------------------

local Percent =
    Instance.new("TextLabel")

Percent.BackgroundTransparency = 1

Percent.AnchorPoint =
    Vector2.new(
        1,
        0
    )

Percent.Position =
    UDim2.new(
        1,
        0,
        0,
        0
    )

Percent.Size =
    UDim2.fromOffset(
        100,
        32
    )

Percent.Font =
    Enum.Font.GothamBold

Percent.Text =
    "100%"

Percent.TextSize = 30

Percent.TextColor3 =
    Color3.fromRGB(
        230,
        230,
        230
    )

Percent.TextStrokeTransparency =
    0.35

Percent.TextXAlignment =
    Enum.TextXAlignment.Right

Percent.Parent = HUD

--------------------------------------------------
-- BAR BACK
--------------------------------------------------

local BarBack =
    Instance.new("Frame")

BarBack.Position =
    UDim2.fromOffset(
        72,
        38
    )

BarBack.Size =
    UDim2.new(
        1,
        -108,
        0,
        23
    )

BarBack.BackgroundColor3 =
    Color3.fromRGB(
        40,
        45,
        42
    )

BarBack.BorderSizePixel = 0
BarBack.Parent = HUD

--------------------------------------------------
-- DELAYED BAR
--------------------------------------------------

local Delayed =
    Instance.new("Frame")

Delayed.Name =
    "Delayed"

Delayed.Size =
    UDim2.fromScale(
        1,
        1
    )

Delayed.BackgroundColor3 =
    Color3.fromRGB(
        210,
        210,
        210
    )

Delayed.BackgroundTransparency =
    0.35

Delayed.BorderSizePixel = 0
Delayed.ZIndex = 1
Delayed.Parent = BarBack

--------------------------------------------------
-- REAL BAR
--------------------------------------------------

local Fill =
    Instance.new("Frame")

Fill.Name =
    "Fill"

Fill.Size =
    UDim2.fromScale(
        1,
        1
    )

Fill.BackgroundColor3 =
    Color3.fromRGB(
        80,
        245,
        100
    )

Fill.BorderSizePixel = 0
Fill.ZIndex = 2
Fill.Parent = BarBack

--------------------------------------------------
-- SOUND FUNCTION
--------------------------------------------------

local function PlaySound(
    soundId,
    parent
)

    if not soundId then
        return
    end

    local sound =
        Instance.new("Sound")

    sound.SoundId =
        soundId

    sound.Volume =
        1

    sound.Parent =
        parent or GUI

    sound:Play()

    sound.Ended:Connect(
        function()

            if sound then
                sound:Destroy()
            end

        end
    )

    task.delay(
        5,
        function()

            if sound then
                sound:Destroy()
            end

        end
    )
end

--------------------------------------------------
-- DAMAGE NUMBER
--------------------------------------------------

local function DamageNumber(
    character,
    amount,
    healing
)

    if not IsNearPlayer(character) then
        return
    end

    -- +1 HP is completely ignored
    if healing
        and amount < SETTINGS.MinimumRegenToShow
    then
        return
    end

    local root =
        character:FindFirstChild(
            "HumanoidRootPart"
        )
        or character:FindFirstChild(
            "UpperTorso"
        )
        or character:FindFirstChild(
            "Torso"
        )

    if not root then
        return
    end

    --------------------------------------------------
    -- SOUND
    --------------------------------------------------

    if healing then

        PlaySound(
            SETTINGS.RegenSound,
            root
        )

    else

        if amount < 10 then

            PlaySound(
                SETTINGS.SmallDamageSound,
                root
            )

        else

            PlaySound(
                SETTINGS.BigDamageSound,
                root
            )

        end
    end

    --------------------------------------------------
    -- BILLBOARD
    --------------------------------------------------

    local gui =
        Instance.new("BillboardGui")

    gui.Name =
        "DamageNumber"

    gui.Adornee =
        root

    gui.Size =
        UDim2.fromOffset(
            130,
            55
        )

    gui.StudsOffset =
        Vector3.new(
            math.random(-10,10) / 10,
            2.5,
            0
        )

    gui.AlwaysOnTop = true

    gui.MaxDistance =
        SETTINGS.MaxDistance

    gui.Parent =
        root

    --------------------------------------------------
    -- TEXT
    --------------------------------------------------

    local text =
        Instance.new("TextLabel")

    text.BackgroundTransparency = 1

    text.Size =
        UDim2.fromScale(
            1,
            1
        )

    text.Font =
        Enum.Font.GothamBlack

    text.TextScaled = true

    text.TextStrokeTransparency =
        0.1

    text.TextStrokeColor3 =
        Color3.new(
            0,
            0,
            0
        )

    if healing then

        text.Text =
            "+"
            .. math.floor(
                amount
            )

        text.TextColor3 =
            Color3.fromRGB(
                80,
                255,
                120
            )

    else

        text.Text =
            "-"
            .. math.floor(
                amount
            )

        if amount >= 50 then

            text.TextColor3 =
                Color3.fromRGB(
                    255,
                    50,
                    50
                )

        elseif amount >= 25 then

            text.TextColor3 =
                Color3.fromRGB(
                    255,
                    150,
                    60
                )

        else

            text.TextColor3 =
                Color3.fromRGB(
                    255,
                    235,
                    235
                )

        end
    end

    text.Parent =
        gui

    --------------------------------------------------
    -- POP
    --------------------------------------------------

    text.Size =
        UDim2.fromScale(
            0.5,
            0.5
        )

    text.Position =
        UDim2.fromScale(
            0.25,
            0.25
        )

    TweenService:Create(
        text,

        TweenInfo.new(
            0.12,
            Enum.EasingStyle.Back,
            Enum.EasingDirection.Out
        ),

        {
            Size =
                UDim2.fromScale(
                    1,
                    1
                ),

            Position =
                UDim2.fromScale(
                    0,
                    0
                )
        }

    ):Play()

    --------------------------------------------------
    -- FLOAT
    --------------------------------------------------

    TweenService:Create(
        gui,

        TweenInfo.new(
            SETTINGS.DamageLifetime,
            Enum.EasingStyle.Quart,
            Enum.EasingDirection.Out
        ),

        {
            StudsOffset =
                gui.StudsOffset
                + Vector3.new(
                    math.random(-15,15) / 10,
                    SETTINGS.DamageRise,
                    0
                )
        }

    ):Play()

    --------------------------------------------------
    -- FADE
    --------------------------------------------------

    task.delay(
        0.3,
        function()

            if text then

                TweenService:Create(
                    text,

                    TweenInfo.new(
                        0.55
                    ),

                    {
                        TextTransparency = 1,
                        TextStrokeTransparency = 1
                    }

                ):Play()

            end
        end
    )

    task.delay(
        SETTINGS.DamageLifetime + 0.1,
        function()

            if gui then
                gui:Destroy()
            end

        end
    )
end

--------------------------------------------------
-- OVERHEAD HP
--------------------------------------------------

local OverheadConnections = {}

local function RemoveOverhead(
    player
)

    if OverheadConnections[player] then

        for _, connection in
            ipairs(
                OverheadConnections[player]
            ) do

            pcall(function()
                connection:Disconnect()
            end)

        end

        OverheadConnections[player] =
            nil
    end

    if player.Character then

        local gui =
            player.Character:FindFirstChild(
                "VisualHealth"
            )

        if gui then
            gui:Destroy()
        end
    end
end

--------------------------------------------------
-- CREATE OVERHEAD
--------------------------------------------------

local function CreateOverhead(
    player,
    character
)

    RemoveOverhead(player)

    local humanoid =
        character:FindFirstChildOfClass(
            "Humanoid"
        )

    local head =
        character:FindFirstChild(
            "Head"
        )

    if not humanoid or not head then
        return
    end

    local gui =
        Instance.new("BillboardGui")

    gui.Name =
        "VisualHealth"

    gui.Adornee =
        head

    gui.Size =
        UDim2.fromOffset(
            180,
            52
        )

    gui.StudsOffset =
        Vector3.new(
            0,
            3.5,
            0
        )

    gui.AlwaysOnTop = true

    gui.MaxDistance =
        SETTINGS.MaxDistance

    gui.Parent =
        head

    --------------------------------------------------
    -- NAME
    --------------------------------------------------

    local name =
        Instance.new("TextLabel")

    name.BackgroundTransparency = 1

    name.Size =
        UDim2.new(
            1,
            0,
            0,
            19
        )

    name.Font =
        Enum.Font.GothamBold

    name.Text =
        player.DisplayName

    name.TextSize = 13

    name.TextColor3 =
        Color3.new(
            1,
            1,
            1
        )

    name.TextStrokeTransparency =
        0.4

    name.Parent =
        gui

    --------------------------------------------------
    -- HP TEXT
    --------------------------------------------------

    local hp =
        Instance.new("TextLabel")

    hp.BackgroundTransparency = 1

    hp.Position =
        UDim2.fromOffset(
            0,
            17
        )

    hp.Size =
        UDim2.new(
            1,
            0,
            0,
            16
        )

    hp.Font =
        Enum.Font.GothamBold

    hp.TextSize = 11

    hp.TextColor3 =
        Color3.fromRGB(
            225,
            225,
            225
        )

    hp.TextStrokeTransparency =
        0.5

    hp.Parent =
        gui

    --------------------------------------------------
    -- HP BAR
    --------------------------------------------------

    local back =
        Instance.new("Frame")

    back.Position =
        UDim2.new(
            0,
            5,
            1,
            -11
        )

    back.Size =
        UDim2.new(
            1,
            -10,
            0,
            7
        )

    back.BackgroundColor3 =
        Color3.fromRGB(
            35,
            38,
            40
        )

    back.BorderSizePixel = 0
    back.Parent = gui

    local fill =
        Instance.new("Frame")

    fill.Size =
        UDim2.fromScale(
            1,
            1
        )

    fill.BackgroundColor3 =
        Color3.fromRGB(
            80,
            245,
            100
        )

    fill.BorderSizePixel = 0
    fill.Parent = back

    --------------------------------------------------
    -- CONNECTIONS
    --------------------------------------------------

    local connections = {}

    OverheadConnections[player] =
        connections

    local lastHealth =
        humanoid.Health

    local function Update(
        health
    )

        local maxHealth =
            math.max(
                humanoid.MaxHealth,
                1
            )

        local percent =
            math.clamp(
                health / maxHealth,
                0,
                1
            )

        hp.Text =
            math.floor(
                math.max(
                    health,
                    0
                )
            )
            .. " / "
            .. math.floor(
                maxHealth
            )

        TweenService:Create(
            fill,

            TweenInfo.new(
                0.2,
                Enum.EasingStyle.Quart,
                Enum.EasingDirection.Out
            ),

            {
                Size =
                    UDim2.fromScale(
                        percent,
                        1
                    ),

                BackgroundColor3 =
                    GetHealthColor(
                        percent
                    )
            }

        ):Play()
    end

    Update(
        lastHealth
    )

    --------------------------------------------------
    -- HEARTBEAT
    --------------------------------------------------

    table.insert(
        connections,

        RunService.Heartbeat:Connect(
            function()

                if not humanoid.Parent then
                    return
                end

                local currentHealth =
                    humanoid.Health

                if math.abs(
                    currentHealth
                    - lastHealth
                ) > 0.001 then

                    local difference =
                        currentHealth
                        - lastHealth

                    -- Only show damage/recovery
                    -- while inside 35 studs

                    if IsNearPlayer(
                        character
                    ) then

                        if difference < 0 then

                            DamageNumber(
                                character,
                                math.abs(
                                    difference
                                ),
                                false
                            )

                        elseif difference > 0 then

                            -- +1 is ignored
                            if difference >=
                                SETTINGS.MinimumRegenToShow
                            then

                                DamageNumber(
                                    character,
                                    difference,
                                    true
                                )

                            end
                        end
                    end

                    Update(
                        currentHealth
                    )

                    lastHealth =
                        currentHealth
                end
            end
        )
    )

    --------------------------------------------------
    -- DISTANCE VISIBILITY
    --------------------------------------------------

    table.insert(
        connections,

        RunService.Heartbeat:Connect(
            function()

                if not gui.Parent then
                    return
                end

                gui.Enabled =
                    IsNearPlayer(
                        character
                    )
            end
        )
    )
end

--------------------------------------------------
-- PLAYERS
--------------------------------------------------

local function SetupPlayer(
    player
)

    if player.Character then

        task.spawn(
            CreateOverhead,
            player,
            player.Character
        )

    end

    player.CharacterAdded:Connect(
        function(character)

            task.wait(
                0.25
            )

            CreateOverhead(
                player,
                character
            )
        end
    )
end

for _, player in
    ipairs(
        Players:GetPlayers()
    ) do

    if player ~= LocalPlayer then
        SetupPlayer(player)
    end
end

Players.PlayerAdded:Connect(
    function(player)

        if player ~= LocalPlayer then
            SetupPlayer(player)
        end

    end
)

Players.PlayerRemoving:Connect(
    function(player)

        RemoveOverhead(
            player
        )

    end
)

--------------------------------------------------
-- OWN HEALTH
--------------------------------------------------

local OwnConnection

local function SetupOwnCharacter(
    character
)

    if OwnConnection then

        OwnConnection:Disconnect()

        OwnConnection = nil
    end

    local humanoid =
        character:WaitForChild(
            "Humanoid",
            10
        )

    if not humanoid then
        return
    end

    local lastHealth =
        humanoid.Health

    local function UpdateOwn(
        health
    )

        local maxHealth =
            math.max(
                humanoid.MaxHealth,
                1
            )

        local percent =
            math.clamp(
                health / maxHealth,
                0,
                1
            )

        local color =
            GetHealthColor(
                percent
            )

        --------------------------------------------------
        -- PERCENT
        --------------------------------------------------

        Percent.Text =
            math.floor(
                percent * 100
            )
            .. "%"

        --------------------------------------------------
        -- MAIN BAR
        --------------------------------------------------

        TweenService:Create(
            Fill,

            TweenInfo.new(
                0.22,
                Enum.EasingStyle.Quart,
                Enum.EasingDirection.Out
            ),

            {
                Size =
                    UDim2.fromScale(
                        percent,
                        1
                    ),

                BackgroundColor3 =
                    color
            }

        ):Play()

        --------------------------------------------------
        -- ICON
        --------------------------------------------------

        TweenService:Create(
            Icon,

            TweenInfo.new(
                0.25
            ),

            {
                BackgroundColor3 =
                    color:Lerp(
                        Color3.fromRGB(
                            25,
                            25,
                            25
                        ),
                        0.65
                    )
            }

        ):Play()

        TweenService:Create(
            IconStroke,

            TweenInfo.new(
                0.25
            ),

            {
                Color =
                    color
            }

        ):Play()

        --------------------------------------------------
        -- DELAYED BAR
        --------------------------------------------------

        task.delay(
            0.55,
            function()

                if
                    Fill.Parent
                    and Delayed.Parent
                then

                    TweenService:Create(
                        Delayed,

                        TweenInfo.new(
                            0.3,
                            Enum.EasingStyle.Quart,
                            Enum.EasingDirection.Out
                        ),

                        {
                            Size =
                                Fill.Size
                        }

                    ):Play()

                end
            end
        )
    end

    UpdateOwn(
        lastHealth
    )

    --------------------------------------------------
    -- HEARTBEAT
    --------------------------------------------------

    OwnConnection =
        RunService.Heartbeat:Connect(
            function()

                if not humanoid.Parent then
                    return
                end

                local currentHealth =
                    humanoid.Health

                if math.abs(
                    currentHealth
                    - lastHealth
                ) > 0.001 then

                    local difference =
                        currentHealth
                        - lastHealth

                    --------------------------------------------------
                    -- OWN DAMAGE / REGEN SOUND
                    --------------------------------------------------

                    if difference < 0 then

                        -- Below 10
                        if math.abs(
                            difference
                        ) < 10 then

                            PlaySound(
                                SETTINGS.SmallDamageSound,
                                GUI
                            )

                        -- 10 or more
                        else

                            PlaySound(
                                SETTINGS.BigDamageSound,
                                GUI
                            )

                        end

                    elseif difference >= SETTINGS.MinimumRegenToShow then

    -- Regen sound only for +2 HP or more
    PlaySound(
        SETTINGS.RegenSound,
        GUI
    )
        end

                    UpdateOwn(
                        currentHealth
                    )

                    lastHealth =
                        currentHealth
                end
            end
        )
end

--------------------------------------------------
-- INITIALIZE
--------------------------------------------------

if LocalPlayer.Character then

    task.spawn(
        SetupOwnCharacter,
        LocalPlayer.Character
    )

end

LocalPlayer.CharacterAdded:Connect(
    function(character)

        task.wait(
            0.25
        )

        SetupOwnCharacter(
            character
        )

    end
)

print(
    "[VisualHealthHUD] Loaded successfully!"
)

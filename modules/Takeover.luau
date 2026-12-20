local import = ...;

local Players = game:GetService("Players");
local TweenService = game:GetService("TweenService");

local Config = import("Config");
local Texts = import("Texts");
local Util = import("Util");

local create = Util.create;
local settings = Config.Takeover;

local COLORS = {Color3.new(1, 1, 1), Color3.fromRGB(255, 225, 40), Color3.fromRGB(255, 140, 60)};

local Takeover = {};

local rng = Random.new();

local function spam(layer)
    local label = create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5);
        Size = UDim2.fromScale(rng:NextNumber(0.25, 0.5), rng:NextNumber(0.05, 0.1));
        Position = UDim2.fromScale(rng:NextNumber(0.1, 0.9), rng:NextNumber(0.1, 0.9));
        Rotation = rng:NextNumber(-25, 25);
        BackgroundTransparency = 1;
        Font = Enum.Font.LuckiestGuy;
        Text = Texts.Claude;
        TextColor3 = COLORS[rng:NextInteger(1, #COLORS)];
        TextScaled = true;
        ZIndex = 10;
        Parent = layer;
    });
    create("UIStroke", {Thickness = 3; Parent = label});

    local scale = create("UIScale", {Scale = 0; Parent = label});
    TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), {Scale = 1}):Play();
end;

local function suspend(gui)
    local screen = create("Frame", {
        Name = "Suspended";
        Size = UDim2.new(1, 0, 1, 200);
        Position = UDim2.fromOffset(0, -100);
        BackgroundColor3 = Color3.fromRGB(20, 0, 0);
        BorderSizePixel = 0;
        ZIndex = 20;
        Parent = gui;
    });

    create("TextLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5);
        Size = UDim2.fromScale(0.7, 0.1);
        Position = UDim2.fromScale(0.5, 0.5);
        BackgroundTransparency = 1;
        Font = Enum.Font.GothamBold;
        Text = Texts.Suspended;
        TextColor3 = Color3.fromRGB(255, 60, 60);
        TextScaled = true;
        ZIndex = 21;
        Parent = screen;
    });

    return screen;
end;

function Takeover.run(gui, typeSound, alertSound)
    local layer = create("Frame", {
        Name = "Takeover";
        Size = UDim2.fromScale(1, 1);
        BackgroundTransparency = 1;
        ZIndex = 10;
        Parent = gui;
    });

    for i = 1, settings.Labels do
        if not gui.Parent then return; end;

        spam(layer);
        typeSound:Play();
        task.wait(settings.Duration * 2 * (1 - i / settings.Labels) / settings.Labels);
    end;
    layer:Destroy();

    local screen = suspend(gui);
    alertSound:Play();
    task.wait(settings.SuspendTime);

    if not gui.Parent then return; end;

    if settings.Kick then
        Players.LocalPlayer:Kick(Texts.Suspended);
    else
        screen:Destroy();
    end;
end;

return Takeover;

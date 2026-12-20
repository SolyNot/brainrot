local import = ...;

local TweenService = game:GetService("TweenService");

local Config = import("Config");
local Texts = import("Texts");
local Util = import("Util");

local create = Util.create;

local RED = Color3.fromRGB(255, 50, 50);
local YELLOW = Color3.fromRGB(255, 225, 40);

local Banner = {};

local titleLabel, lineLabel, lineScale;
local holdUntil = 0;

local function createText(props)
    props.AnchorPoint = Vector2.new(0.5, 0.5);
    props.BackgroundTransparency = 1;
    props.Font = Enum.Font.LuckiestGuy;
    props.TextColor3 = Color3.new(1, 1, 1);
    props.TextScaled = true;

    local label = create("TextLabel", props);
    create("UIStroke", {Thickness = 3; Parent = label});

    return label, create("UIScale", {Parent = label});
end;

local function loopTween(instance, duration, goal)
    local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true);
    local tween = TweenService:Create(instance, info, goal);
    tween:Play();
    return tween;
end;

local function setLine(text)
    lineLabel.Text = text;
    lineScale.Scale = 1.3;
    TweenService:Create(lineScale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = 1}):Play();
end;

function Banner.init(gui)
    local titleScale;
    titleLabel, titleScale = createText({
        Name = "BannerTitle";
        Size = UDim2.fromScale(0.5, 0.09);
        Position = UDim2.fromScale(0.5, 0.05);
        Rotation = -2;
        Text = Texts.BannerTitle;
        Parent = gui;
    });

    local gradient = create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, RED),
            ColorSequenceKeypoint.new(0.5, YELLOW),
            ColorSequenceKeypoint.new(1, RED),
        });
        Offset = Vector2.new(-0.4, 0);
        Parent = titleLabel;
    });

    lineLabel, lineScale = createText({
        Name = "BannerLine";
        Size = UDim2.fromScale(0.5, 0.045);
        Position = UDim2.fromScale(0.5, 0.125);
        Parent = gui;
    });

    local tweens = {
        loopTween(titleLabel, 0.6, {Rotation = 2}),
        loopTween(titleScale, 0.3, {Scale = 1.08}),
        loopTween(gradient, 0.8, {Offset = Vector2.new(0.4, 0)}),
    };

    gui.Destroying:Connect(function()
        for _, tween in tweens do
            tween:Cancel();
        end;
    end);

    task.spawn(function()
        local nextLine = Util.shuffled(Texts.BannerLines);
        while gui.Parent do
            if os.clock() >= holdUntil then
                setLine(nextLine());
            end;
            task.wait(Config.BannerTime);
        end;
    end);
end;

function Banner.announce(text)
    holdUntil = os.clock() + Config.BannerTime;
    setLine(text);
end;

function Banner.hijack(text, line)
    holdUntil = math.huge;

    for i = 1, 7 do
        titleLabel.Text = if i % 2 == 0 then Texts.BannerTitle else text;
        task.wait(0.08);
    end;

    setLine(line);
end;

function Banner.restore()
    titleLabel.Text = Texts.BannerTitle;
    holdUntil = 0;
end;

return Banner;

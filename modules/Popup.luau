local import = ...;

local TweenService = game:GetService("TweenService");

local Config = import("Config");
local Util = import("Util");

local create = Util.create;

local Popup = {};
Popup.__index = Popup;

function Popup.new(gui, name, height, color)
    local label = create("TextLabel", {
        Name = name;
        AnchorPoint = Vector2.new(0.5, 0.5);
        Size = UDim2.fromScale(0.36, 0.08);
        Position = UDim2.fromScale(0.5, height);
        BackgroundColor3 = color;
        BackgroundTransparency = 0.1;
        Font = Enum.Font.GothamBold;
        TextColor3 = Color3.new(1, 1, 1);
        TextScaled = true;
        Visible = false;
        Parent = gui;
    });

    create("UICorner", {CornerRadius = UDim.new(0, 8); Parent = label});
    create("UIPadding", {
        PaddingTop = UDim.new(0.2, 0);
        PaddingBottom = UDim.new(0.2, 0);
        PaddingLeft = UDim.new(0.04, 0);
        PaddingRight = UDim.new(0.04, 0);
        Parent = label;
    });

    return setmetatable({
        label = label;
        scale = create("UIScale", {Parent = label});
        showId = 0;
    }, Popup);
end;

function Popup:show(text)
    self.showId += 1;
    local id = self.showId;

    self.label.Text = text;
    self.label.Visible = true;
    self.scale.Scale = 0.5;
    TweenService:Create(self.scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Scale = 1}):Play();

    task.delay(Config.PopupTime, function()
        if id == self.showId then
            self.label.Visible = false;
        end;
    end);
end;

return Popup;

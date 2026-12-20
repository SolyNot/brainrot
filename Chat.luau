local import = ...;

local UIS = game:GetService("UserInputService");

local Config = import("Config");
local Util = import("Util");

local create = Util.create;

local NAME_COLORS = {"#ff6b6b", "#ffd166", "#06d6a0", "#4cc9f0", "#c77dff", "#ff9f1c"};
local DELETED = '<font color="#999999"><i>[message deleted]</i></font>';

-- touch layouts stay above the jump button
local LAYOUTS = {
    Desktop = {Size = Vector2.new(0.22, 0.5); Position = UDim2.fromScale(0.985, 0.45); Zoom = 1};
    Tablet = {Size = Vector2.new(0.27, 0.42); Position = UDim2.fromScale(0.985, 0.17); Zoom = 1};
    Phone = {Size = Vector2.new(0.28, 0.62); Position = UDim2.fromScale(0.99, 0.02); Zoom = 0.75};
    Portrait = {Size = Vector2.new(0.65, 0.28); Position = UDim2.fromScale(0.98, 0.37); Zoom = 0.8};
};

local Chat = {};

local list;
local shown = {};
local messageCount = 0;

-- same name always gets the same color
local function getColor(name)
    local sum = 0;
    for _, byte in {name:byte(1, -1)} do
        sum += byte;
    end;
    return NAME_COLORS[sum % #NAME_COLORS + 1];
end;

local function escape(text)
    return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"));
end;

local function createMessage(text)
    messageCount += 1;

    local message = create("TextLabel", {
        Name = "Message";
        AutomaticSize = Enum.AutomaticSize.Y;
        Size = UDim2.fromScale(1, 0);
        BackgroundTransparency = 1;
        Font = Enum.Font.Gotham;
        LayoutOrder = messageCount;
        RichText = true;
        Text = text;
        TextColor3 = Color3.new(1, 1, 1);
        TextSize = 14;
        TextWrapped = true;
        TextXAlignment = Enum.TextXAlignment.Left;
        Parent = list;
    });

    table.insert(shown, message);
    if #shown > Config.MaxMessages then
        table.remove(shown, 1):Destroy();
    end;

    return message;
end;

local function getLayout(screen)
    if math.min(screen.X, screen.Y) < 500 then
        return if screen.X > screen.Y then LAYOUTS.Phone else LAYOUTS.Portrait;
    end;
    return if UIS.TouchEnabled then LAYOUTS.Tablet else LAYOUTS.Desktop;
end;

function Chat.init(gui)
    local frame = create("Frame", {
        Name = "LiveChat";
        AnchorPoint = Vector2.new(1, 0);
        BackgroundColor3 = Color3.fromRGB(15, 15, 15);
        BackgroundTransparency = 0.3;
        Parent = gui;
    });
    create("UICorner", {CornerRadius = UDim.new(0, 8); Parent = frame});
    local scale = create("UIScale", {Parent = frame});

    local function updateLayout()
        local layout = getLayout(gui.AbsoluteSize);
        local size = layout.Size / layout.Zoom;

        frame.Size = UDim2.fromScale(size.X, size.Y);
        frame.Position = layout.Position;
        scale.Scale = layout.Zoom;
    end;

    updateLayout();
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateLayout);

    create("TextLabel", {
        Name = "Title";
        Size = UDim2.new(1, -20, 0, 30);
        Position = UDim2.fromOffset(10, 0);
        BackgroundTransparency = 1;
        Font = Enum.Font.GothamBold;
        Text = "Live chat";
        TextColor3 = Color3.new(1, 1, 1);
        TextSize = 16;
        TextXAlignment = Enum.TextXAlignment.Left;
        Parent = frame;
    });

    list = create("Frame", {
        Name = "Messages";
        Size = UDim2.new(1, -20, 1, -40);
        Position = UDim2.fromOffset(10, 32);
        BackgroundTransparency = 1;
        ClipsDescendants = true;
        Parent = frame;
    });

    create("UIListLayout", {
        Padding = UDim.new(0, 5);
        SortOrder = Enum.SortOrder.LayoutOrder;
        VerticalAlignment = Enum.VerticalAlignment.Bottom;
        Parent = list;
    });
end;

-- returns a function that deletes the message
function Chat.send(name, text)
    local prefix = ('<font color="%s"><b>%s</b></font>  '):format(getColor(name), name);
    local message = createMessage(prefix .. escape(text));

    return function()
        message.Text = prefix .. DELETED;
    end;
end;

function Chat.superchat(name, amount, text)
    local message = createMessage(("<b>%s  %s</b>\n%s"):format(name, escape(amount), escape(text)));
    message.BackgroundColor3 = Color3.fromRGB(255, 190, 30);
    message.BackgroundTransparency = 0;
    message.TextColor3 = Color3.new(0, 0, 0);

    create("UICorner", {CornerRadius = UDim.new(0, 6); Parent = message});
    create("UIPadding", {
        PaddingTop = UDim.new(0, 6);
        PaddingBottom = UDim.new(0, 6);
        PaddingLeft = UDim.new(0, 8);
        PaddingRight = UDim.new(0, 8);
        Parent = message;
    });
end;

return Chat;

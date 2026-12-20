--// YouTube Short Content Farm Livestream Simulator
local UIS = game:GetService("UserInputService");
local SoundService = game:GetService("SoundService");

--// executor validation
local function checkEnv()
    return typeof(getcustomasset) == "function"
        and typeof(loadstring) == "function"
        and typeof(writefile) == "function"
        and typeof(readfile) == "function"
        and typeof(isfile) == "function"
        and typeof(gethui) == "function";
end;

if not checkEnv() then
    warn("Unsupported executor");
    return;
end;

--// modules
local MODULE_URL = "https://raw.githubusercontent.com/SolyNot/brainrot/main/modules/%s.luau";
local modules = {};

local function import(name)
    if modules[name] ~= nil then
        return modules[name];
    end;

    local ok, source = pcall(function()
        return game:HttpGet(MODULE_URL:format(name), true);
    end);
    if not ok then
        error(("[brainrot] could not download module %s: %s"):format(name, tostring(source)), 0);
    end;
    if type(source) ~= "string" or source:sub(1, 4) == "404:" then
        error(("[brainrot] module %s was not found at %s"):format(name, MODULE_URL:format(name)), 0);
    end;

    local module, compileError = loadstring(source, "@" .. name);
    if not module then
        error(("[brainrot] could not compile module %s: %s"):format(name, tostring(compileError)), 0);
    end;

    local ran, result = pcall(module, import);
    if not ran then
        error(("[brainrot] module %s failed to load: %s"):format(name, tostring(result)), 0);
    end;

    modules[name] = result;
    return result;
end;

local Config = import("Config");
local Texts = import("Texts");
local Util = import("Util");
local Banner = import("Banner");
local Popup = import("Popup");
local Chat = import("Chat");
local Music = import("Music");
local Takeover = import("Takeover");

local rng = Random.new();

--// gui
local oldGui = gethui():FindFirstChild("BrainrotGui");
if oldGui then
    oldGui:Destroy();
end;

local gui = Util.create("ScreenGui", {
    Name = "BrainrotGui";
    ResetOnSpawn = false;
    Parent = gethui();
});

--// music
local status = Util.create("TextLabel", {
    Name = "Status";
    Size = UDim2.fromScale(0.4, 0.08);
    Position = UDim2.fromScale(0.3, 0.45);
    BackgroundTransparency = 0.3;
    TextScaled = true;
    Text = "Downloading...";
    Parent = gui;
});

local music, musicError = Music.load();

if not gui.Parent then
    if music then
        music:Destroy();
    end;
    return;
end;

if not music then
    status.Text = tostring(musicError);
    task.wait(2);
    gui:Destroy();
    return;
end;

status:Destroy();
music:Play();

Banner.init(gui);
Chat.init(gui);

local banPopup = Popup.new(gui, "BanPopup", 0.22, Color3.fromRGB(200, 30, 30));
local superchatPopup = Popup.new(gui, "SuperchatPopup", 0.32, Color3.fromRGB(230, 150, 0));

--// audio
local function createSound(name)
    local sound = Config.Sounds[name];
    return Util.create("Sound", {
        Name = name .. "Sound";
        SoundId = sound.Id;
        Volume = sound.Volume;
        Parent = SoundService;
    });
end;

local keySound = createSound("Key");
local superchatSound = createSound("Superchat");
local banSound = createSound("Ban");
local alertSound = createSound("Alert");

--// text
local nextMessage = Util.shuffled(Texts.Messages);
local nextConversation = Util.shuffled(Texts.Conversations);
local nextNoob = Util.shuffled(Texts.NoobMessages);
local nextBanReaction = Util.shuffled(Texts.BanReactions);
local nextAmount = Util.shuffled(Texts.SuperchatAmounts);
local nextSuperchat = Util.shuffled(Texts.SuperchatMessages);
local nextSuperchatReaction = Util.shuffled(Texts.SuperchatReactions);
local nextPanic = Util.shuffled(Texts.ClaudePanic);

--// viewers
local banned = {};
local banOrder = {};

local function ban(name)
    banned[name] = true;
    table.insert(banOrder, name);

    if #banOrder > Config.MaxMessages then
        banned[table.remove(banOrder, 1)] = nil;
    end;
end;

local function getViewer()
    local name;
    repeat
        local first = Texts.NameStart[math.random(#Texts.NameStart)];
        local last = Texts.NameEnd[math.random(#Texts.NameEnd)];
        name = first .. last .. math.random(1, 999);
    until not banned[name];
    return name;
end;

--// events
local queue = {};
local takingOver = false;

local function queueLine(text, name)
    table.insert(queue, {Name = name or getViewer(); Text = text});
end;

local function sayNoob()
    local name = getViewer();
    local deleteMessage = Chat.send(name, nextNoob());
    ban(name);

    task.delay(Config.BanDelay, function()
        deleteMessage();
        banSound:Play();
        banPopup:show(Texts.Ban:format(name));
        queueLine(nextBanReaction());
        queueLine(nextBanReaction());
    end);
end;

local function sendSuperchat()
    local name = getViewer();
    Chat.superchat(name, nextAmount(), nextSuperchat());

    superchatSound:Play();
    superchatPopup:show(Texts.Superchat:format(name));
    Banner.announce(Texts.BannerSuperchat);

    queueLine(nextSuperchatReaction());
    queueLine(nextSuperchatReaction());
end;

local function startConversation()
    local speakers = {};

    for _, line in nextConversation() do
        local speaker, text = line[1], line[2];
        speakers[speaker] = speakers[speaker] or getViewer();
        queueLine(text, speakers[speaker]);
    end;
end;

local function startTakeover()
    takingOver = true;

    task.spawn(function()
        Banner.hijack(Texts.Claude, Texts.ClaudeBannerLine);
        for _ = 1, 3 do
            queueLine(nextPanic());
        end;

        Takeover.run(gui, keySound, alertSound);
        Banner.restore();
        takingOver = false;
    end);
end;

local function runEvent()
    local roll = math.random();

    if roll < Config.NoobChance then
        return sayNoob();
    end;
    roll -= Config.NoobChance;

    if roll < Config.SuperchatChance then
        return sendSuperchat();
    end;
    roll -= Config.SuperchatChance;

    if roll < Config.ClaudeChance then
        return startTakeover();
    end;
    roll -= Config.ClaudeChance;

    if roll < Config.ConversationChance then
        startConversation();
    else
        queueLine(nextMessage());
    end;
end;

task.spawn(function()
    while gui.Parent do
        if #queue == 0 and not takingOver then
            runEvent();
        end;

        local line = table.remove(queue, 1);
        if line then
            Chat.send(line.Name, line.Text);
        end;

        task.wait(rng:NextNumber(Config.MessageDelay.Min, Config.MessageDelay.Max));
    end;
end);

--// input handling (filtered)
local inputConnection = UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return; end;

    if input.UserInputType == Enum.UserInputType.Keyboard then
        keySound:Play();
    end;
end);

--// cleanup
gui.Destroying:Connect(function()
    inputConnection:Disconnect();
    music:Destroy();
    keySound:Destroy();
    superchatSound:Destroy();
    banSound:Destroy();
    alertSound:Destroy();
end);

local Players = game:GetService("Players");
local SoundService = game:GetService("SoundService");
local UIS = game:GetService("UserInputService");
local CoreGui = game:GetService("CoreGui");

local lp = Players.LocalPlayer;

--// executor validation
local function checkEnv()
    if typeof(getcustomasset) ~= "function"
    or typeof(writefile) ~= "function"
    or typeof(isfile) ~= "function" then
        return false;
    end;
    return true;
end;

if not checkEnv() then
    warn("Unsupported executor");
    return;
end;

--// gui
local function createGui()
    local gui = Instance.new("ScreenGui");
    gui.Name = "BrainrotGui";
    gui.ResetOnSpawn = false;
    gui.Parent = CoreGui;

    local txt = Instance.new("TextLabel");
    txt.Size = UDim2.fromScale(0.4, 0.08);
    txt.Position = UDim2.fromScale(0.3, 0.45);
    txt.TextScaled = true;
    txt.BackgroundTransparency = 0.3;
    txt.Text = "Initializing...";
    txt.Parent = gui;

    return gui, txt;
end;

--// download with timeout + validation
local function downloadFile(url, path, timeout)
    if isfile(path) then
        return true, readfile(path);
    end;

    local data;
    local success = false;
    local start = os.clock();

    local thread = task.spawn(function()
        local ok, res = pcall(function()
            return game:HttpGet(url, true);
        end);

        if ok and res and #res > 0 then
            data = res;
            success = true;
        end;
    end);

    while task.wait(0.1) do
        if success then
            writefile(path, data);
            return true, data;
        end;

        if os.clock() - start > timeout then
            return false, "timeout";
        end;
    end;
end;

--// sound setup
local function createSound(id, volume, looped)
    local s = Instance.new("Sound");
    s.SoundId = id;
    s.Volume = volume or 1;
    s.Looped = looped or false;
    s.Parent = SoundService;
    return s;
end;

--// main
local gui, txt = createGui();

local url = "https://github.com/SolyNot/brainrot/raw/refs/heads/main/brainrot.mp3";
local path = "brainrot.mp3";

txt.Text = "Downloading...";

local ok, result = downloadFile(url, path, 15);

if not ok then
    txt.Text = "Download failed: " .. tostring(result);
    task.wait(2);
    gui:Destroy();
    return;
end;

local sizeKB = math.floor(#result / 1024);
txt.Text = ("Downloaded (%d KB)"):format(sizeKB);
task.wait(1);
txt:Destroy();

--// banner
local banner = Instance.new("TextLabel");
banner.Size = UDim2.fromScale(0.4, 0.08);
banner.Position = UDim2.fromScale(0.3, 0);
banner.BackgroundTransparency = 1;
banner.TextScaled = true;
banner.RichText = true;
banner.Text = "Say NOOB = BAN\nNO ONE IS GOOD ENOUGH TO SUPERCHAT";
banner.Parent = gui;

--// audio
local music = createSound(getcustomasset(path), 1, true);
music:Play();

local key = createSound("rbxassetid://9116156872", 1.5, false);

--// input handling (filtered)
UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return; end;

    if input.UserInputType == Enum.UserInputType.Keyboard then
        key:Play();
    end;
end);

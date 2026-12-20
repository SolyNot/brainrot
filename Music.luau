local import = ...;

local SoundService = game:GetService("SoundService");

local Config = import("Config").Music;
local Util = import("Util");

local Music = {};

-- ID3 tag, or an mp3 frame sync (0xFF then 0xE0+)
local function isMp3(data)
    if type(data) ~= "string" or #data < 3 then
        return false;
    end;
    if data:sub(1, 3) == "ID3" then
        return true;
    end;

    local first, second = data:byte(1, 2);
    return first == 0xFF and second >= 0xE0;
end;

local function readSaved(path)
    if not isfile(path) then
        return nil;
    end;

    local ok, data = pcall(readfile, path);
    if ok and isMp3(data) then
        return data;
    end;
    return nil;
end;

local function download(url, timeout)
    local done, ok, result = false, false, nil;

    task.spawn(function()
        ok, result = pcall(function()
            return game:HttpGet(url, true);
        end);
        done = true;
    end);

    local start = os.clock();
    while not done do
        if os.clock() - start > timeout then
            return false, ("download timed out after %d seconds"):format(timeout);
        end;
        task.wait(0.1);
    end;

    if not ok then
        return false, "download failed: " .. tostring(result);
    end;
    if not isMp3(result) then
        return false, "download is not mp3 data";
    end;
    return true, result;
end;

-- returns a looped Sound, or nil and the error
function Music.load()
    if not readSaved(Config.Path) then
        local ok, result = download(Config.Url, Config.Timeout);
        if not ok then
            return nil, result;
        end;

        local saved, err = pcall(writefile, Config.Path, result);
        if not saved then
            return nil, "could not save " .. Config.Path .. ": " .. tostring(err);
        end;
    end;

    local ok, asset = pcall(getcustomasset, Config.Path);
    if not ok then
        return nil, "getcustomasset failed: " .. tostring(asset);
    end;

    return Util.create("Sound", {
        Name = "MusicSound";
        SoundId = asset;
        Volume = Config.Volume;
        Looped = true;
        Parent = SoundService;
    });
end;

return Music;

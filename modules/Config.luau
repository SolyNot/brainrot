return {
    MaxMessages = 25;
    MessageDelay = NumberRange.new(0.3, 1.4);

    NoobChance = 0.04;
    SuperchatChance = 0.015;
    ConversationChance = 0.12;
    ClaudeChance = 0.005;

    BanDelay = 0.8;
    PopupTime = 2.5;
    BannerTime = 3;

    Sounds = {
        Key = {Id = "rbxassetid://102855535543930"; Volume = 1.5};
        Superchat = {Id = "rbxassetid://131321163838570"; Volume = 1};
        Ban = {Id = "rbxassetid://147722910"; Volume = 1};
        Alert = {Id = "rbxassetid://5603534974"; Volume = 1};
    };

    Takeover = {
        Labels = 50;
        Duration = 6;
        SuspendTime = 2;
        Kick = true;
    };

    Music = {
        Url = "https://github.com/SolyNot/brainrot/raw/refs/heads/main/brainrot.mp3";
        Path = "brainrot.mp3";
        Volume = 1;
        Timeout = 15;
    };
};

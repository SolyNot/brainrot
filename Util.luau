local Util = {};

local rng = Random.new();

function Util.create(className, props)
    local instance = Instance.new(className);

    for name, value in props do
        if name ~= "Parent" then
            instance[name] = value;
        end;
    end;

    instance.Parent = props.Parent;
    return instance;
end;

-- goes through the whole list before anything repeats
function Util.shuffled(list)
    local bag = {};

    return function()
        if #bag == 0 then
            bag = table.clone(list);
            rng:Shuffle(bag);
        end;
        return table.remove(bag);
    end;
end;

return Util;

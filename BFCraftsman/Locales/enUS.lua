select(2, ...).L = setmetatable({
    ["WHISPER_TEMPLATE"] = "Hi! Can you craft [r] with your [p] skills? Will tip [f] for your service. Thanks!"
}, {
    __index = function(self, key)

        if (key ~= nil) then
           rawset(self, key, key)

           return key
        end
    end
})
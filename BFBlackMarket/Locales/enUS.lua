select(2, ...).L = setmetatable({
    ["CURRENT"] = "Current",
    ["HISTORY"] = "History",
}, {
    __index = function(self, key)

        if (key ~= nil) then
           rawset(self, key, key)

           return key
        end
    end
})
local AF = _G.AbstractFramework

local insert = table.insert
local CreateObjectPool = CreateObjectPool

local AF_ObjectPoolMixin = {}
function AF_ObjectPoolMixin:GetAllActives()
    local actives = {}
    for obj in self:EnumerateActive() do
        insert(actives, obj)
    end
    return actives
end

function AF.CreateObjectPool(creationFunc, resetterFunc)
    local pool = CreateObjectPool(creationFunc, resetterFunc)
    Mixin(pool, AF_ObjectPoolMixin)
    return pool
end
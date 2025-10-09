local CallbackHandler = LibStub("CallbackHandler-1.0")

local MAJOR, MINOR = "AceEvent-3.0", 99994
local AceEvent = LibStub:NewLibrary(MAJOR, MINOR)

if not AceEvent then return end

local pairs = pairs

AceEvent.frame = AceEvent.frame or CreateFrame("Frame", "AceEvent30Frame")
AceEvent.embeds = AceEvent.embeds or {}

if not AceEvent.events then
	AceEvent.events = CallbackHandler:New(AceEvent,
		"RegisterEvent", "UnregisterEvent", "UnregisterAllEvents")
end

function AceEvent.events:OnUsed(target, eventname)
	AceEvent.frame:RegisterEvent(eventname)
end

function AceEvent.events:OnUnused(target, eventname)
	AceEvent.frame:UnregisterEvent(eventname)
end

if not AceEvent.messages then
	AceEvent.messages = CallbackHandler:New(AceEvent,
		"RegisterMessage", "UnregisterMessage", "UnregisterAllMessages"
	)
	AceEvent.SendMessage = AceEvent.messages.Fire
end

--- embedding and embed handling
local mixins = {
	"RegisterEvent", "UnregisterEvent",
	"RegisterMessage", "UnregisterMessage",
	"SendMessage",
	"UnregisterAllEvents", "UnregisterAllMessages",
}


local sp_events = {
    COMBAT_LOG_EVENT_UNFILTERED = true,
    UNIT_AURA = true,
    UNIT_POWER_UPDATE = true,
    UNIT_HEAL_PREDICTION = true,
    UNIT_POWER_FREQUENT = true,
}

function AceEvent:Embed(target)
	for k, v in pairs(mixins) do
		target[v] = self[v]
	end
	self.embeds[target] = true

    hooksecurefunc(target, "RegisterEvent", function(self, event, method, ...)
        if sp_events[event] then
            self:UnregisterEvent(event, 163)
            local eventframe = "_ef_".. event
            self[eventframe] = self[eventframe] or CreateFrame("Frame")
            self[eventframe]:RegisterEvent(event)
            method = method or event
            local regfunc
            if type(method) == "string" then
                if select("#",...)>=1 then
                    local arg=select(1,...)
                    regfunc = function(...) return self[method](self,arg,...) end
                else
                    regfunc = function(...) return self[method](self,...) end
                end
            else
                if select("#",...)>=1 then
                    local arg=select(1,...)
                    regfunc = function(...) return method(arg,...) end
                else
                    regfunc = method
                end
            end
            if regfunc then
                self[eventframe]:SetScript("OnEvent", function(_, ...) return regfunc(...) end)
            end
        end
    end)
    hooksecurefunc(target, "UnregisterEvent", function(self, event, flag)
        if flag==163 then return end
        if sp_events[event] then
            local eventframe = self["_ef_".. event]
            if eventframe then eventframe:UnregisterEvent(event) end
        end
    end)
    hooksecurefunc(target, "UnregisterAllEvents", function(self)
        for sp_event,_ in pairs(sp_events) do
            local eventframe = self["_ef_"..sp_event]
            if eventframe then eventframe:UnregisterEvent(sp_event) end
        end
    end)
    
	return target
end

function AceEvent:OnEmbedDisable(target)
	target:UnregisterAllEvents()
	target:UnregisterAllMessages()
end

local events = AceEvent.events
AceEvent.frame:SetScript("OnEvent", function(this, event, ...)

	events:Fire(event, ...)
end)

for target, v in pairs(AceEvent.embeds) do
	AceEvent:Embed(target)
end

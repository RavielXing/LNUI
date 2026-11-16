local _, Addon = ...

local TEXT_FORMATS = { 'value', 'valueMax', 'valueMaxPercent', 'valueMaxRemaining', 'percent', 'remaining' }

local DataProvider = {}
local inheritDataProvider = { __index = DataProvider }

function DataProvider:IsRecolored()
	for _, key in ipairs(self.colorKeys or {}) do
		if Addon.Config:HasCustomColor(key) then
			return true
		end
	end
	return false
end

function DataProvider:IsAvailable()
	return true
end

local TextTemplates = {
	label = '%s: %s',
	progress = '%s / %s',
	detail = '%s (%s)',
	remaining = '-%s',
	bonus = '(+%s)',
	suffix = '(%s)'
}

local function join(text, part)
	if not part then
		return text
	end
	return text and (text .. ' ' .. part) or part
end

function DataProvider:GetText(textFormat, options, value, max, bonus)
	local formatNumber = options.formatNumber
	local text = self:FormatProgress(textFormat, value, max, formatNumber)

	if options.showBonus and self:HasBonus(bonus) then
		text = join(text, self:FormatBonus(bonus, formatNumber))
	end

	local label = options.showLabel and self.GetLabel and self:GetLabel()
	if label and text then
		return TextTemplates.label:format(label, text)
	end
	return text
end

function DataProvider:FormatProgress(textFormat, value, max, formatNumber)
	if textFormat == 'percent' then
		return self:FormatPercent(value, max)
	elseif textFormat == 'remaining' then
		return self:FormatRemaining(max - value, formatNumber)
	end

	local text = self:FormatValue(value, formatNumber)
	if textFormat == 'value' or max <= 0 then
		return text
	end

	text = TextTemplates.progress:format(text, self:FormatValue(max, formatNumber))
	if textFormat == 'valueMaxPercent' then
		return TextTemplates.detail:format(text, self:FormatPercent(value, max))
	elseif textFormat == 'valueMaxRemaining' and value < max then
		return join(text, self:FormatRemaining(max - value, formatNumber))
	end
	return text
end

function DataProvider:FormatValue(value, formatNumber)
	return formatNumber(value)
end

function DataProvider:FormatRemaining(remaining, formatNumber)
	return TextTemplates.remaining:format(self:FormatValue(math.max(remaining, 0), formatNumber))
end

function DataProvider:FormatPercent(value, max)
	if max > 0 then
		return ('%.1f%%'):format(math.floor(value / max * 1000) / 10)
	end
end

function DataProvider:HasBonus(bonus)
	return bonus > 0
end

function DataProvider:FormatBonus(bonus, formatNumber)
	return TextTemplates.bonus:format(self:FormatValue(bonus, formatNumber))
end

function DataProvider:SetupTooltip(tooltip, refreshTooltip)
	local value, max = self:GetValues()

	if self.GetLabel then
		GameTooltip_SetTitle(tooltip, self:GetLabel())
	end
	self:AddTooltipProgress(tooltip, tonumber(value) or 0, tonumber(max) or 0)
end

function DataProvider:AddTooltipProgress(tooltip, value, max)
	local progress = TextTemplates.progress:format(BreakUpLargeNumbers(value), BreakUpLargeNumbers(max))
	local percent = self:FormatPercent(value, max)
	GameTooltip_AddHighlightLine(tooltip, percent and TextTemplates.detail:format(progress, percent) or progress)
end

Addon.TextTemplates = TextTemplates

Addon.textFormats = TEXT_FORMATS

function Addon.GetMaxPlayerLevel()
	return (GetMaxLevelForPlayerExpansion or GetMaxPlayerLevel)()
end

Addon.DataProvider = DataProvider

Addon.dataProviders = setmetatable({}, {
	__newindex = function(providers, mode, provider)
		for _, method in ipairs({ 'GetValues', 'GetColor', 'IsActive' }) do
			assert(provider[method], ('provider %q needs a %s method'):format(mode, method))
		end

		rawset(providers, mode, setmetatable(provider, inheritDataProvider))
	end
})

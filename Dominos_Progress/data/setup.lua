local _, Addon = ...
local TEXT_FORMATS = {
	'value',
	'valueRemaining',
	'valuePercent',
	'valueRemainingPercent',
	'valueMax',
	'valueMaxRemaining',
	'valueMaxPercent',
	'valueMaxRemainingPercent',
	'percent',
	'remaining',
	'remainingPercent',
}
local TEXT_FORMAT_PARTS = {
	value = { value = true },
	valueRemaining = { value = true, remaining = true },
	valuePercent = { value = true, percent = true },
	valueRemainingPercent = { value = true, remaining = true, percent = true },
	valueMax = { value = true, max = true },
	valueMaxRemaining = { value = true, max = true, remaining = true },
	valueMaxPercent = { value = true, max = true, percent = true },
	valueMaxRemainingPercent = { value = true, max = true, remaining = true, percent = true },
	percent = { percent = true },
	remaining = { remaining = true },
	remainingPercent = { remaining = true, percent = true },
}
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
	separator = ', ',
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
	local parts = TEXT_FORMAT_PARTS[textFormat] or TEXT_FORMAT_PARTS.valueMax
	local text

	if parts.value then
		text = self:FormatValue(value, formatNumber)

		if parts.max and max > 0 then
			text = TextTemplates.progress:format(text, self:FormatValue(max, formatNumber))
		end
	end

	local detail

	if parts.remaining and value < max then
		local remaining = self:FormatRemaining(max - value, formatNumber)

		if text then
			detail = remaining
		else
			text = remaining
		end
	end

	local percent = parts.percent and self:FormatPercent(value, max)

	if percent then
		if not text then
			text = percent
		elseif detail then
			detail = detail .. TextTemplates.separator .. percent
		else
			detail = percent
		end
	end

	if detail then
		return TextTemplates.detail:format(text, detail)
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

function DataProvider:SetupTooltip(tooltip, refreshTooltip, formatNumber)
	local value, max = self:GetValues()

	if self.GetLabel then
		GameTooltip_SetTitle(tooltip, self:GetLabel())
	end

	self:AddTooltipProgress(tooltip, tonumber(value) or 0, tonumber(max) or 0, formatNumber)
end

function DataProvider:AddTooltipProgress(tooltip, value, max, formatNumber)
	formatNumber = formatNumber or BreakUpLargeNumbers
	local progress = TextTemplates.progress:format(formatNumber(value), formatNumber(max))
	local percent = self:FormatPercent(value, max)
	GameTooltip_AddHighlightLine(tooltip, percent and TextTemplates.detail:format(progress, percent) or progress)
end

Addon.TextTemplates = TextTemplates
Addon.textFormats = TEXT_FORMATS
Addon.DataProvider = DataProvider
Addon.dataProviders = setmetatable({}, {
	__newindex = function(providers, mode, provider)

		for _, method in ipairs({ 'GetValues', 'GetColor', 'IsActive' }) do
			assert(provider[method], ('provider %q needs a %s method'):format(mode, method))
		end

		rawset(providers, mode, setmetatable(provider, inheritDataProvider))
	end
})

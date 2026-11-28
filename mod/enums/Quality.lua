local Quality = {}

-- Item tiers since patch 2.0 (see RPGManager.GetItemTierFromName)
local qualityNames = {
	'Common', -- 1
	'CommonPlus', -- 2
	'Uncommon', -- 3
	'UncommonPlus', -- 4
	'Rare', -- 5
	'RarePlus', -- 6
	'Epic', -- 7
	'EpicPlus', -- 8
	'Legendary', -- 9
	'LegendaryPlus', -- 10
	'LegendaryPlusPlus', -- 11
}

local baseNames = {
	'Common', -- 1
	'Uncommon', -- 2
	'Rare', -- 3
	'Epic', -- 4
	'Legendary', -- 5
}

local baseValues = {}

for index, name in ipairs(baseNames) do
	baseValues[name] = index
end

local qualityValues = {}

for index, name in ipairs(qualityNames) do
	qualityValues[name] = index
end

local qualityColors = {
	['Common'] = 0xffcccccc,
	['Uncommon'] = 0xff85ed1e, -- #1eed85
	['Rare'] = 0xffff9936,
	['Epic'] = 0xffff42bd, -- #a537ff
	['Legendary'] = 0xff3195fa,
}

-- Base quality without "Plus" suffixes
function Quality.toBase(name)
	if type(name) ~= 'string' then
		return name
	end

	return (name:gsub('Plus', ''))
end

-- Index of the base quality (1 - Common ... 5 - Legendary)
function Quality.toBaseValue(name)
	return baseValues[Quality.toBase(name)]
end

function Quality.toName(value)
	return qualityNames[value]
end

function Quality.toValue(name)
	return qualityValues[name]
end

-- Tier value as used by the game (Quality * 2 + IsItemPlus)
function Quality.toTier(name)
	local value = qualityValues[name]

	return value and (value - 1) or nil
end

function Quality.fromTier(tier)
	tier = math.floor(tier + 0.5)

	if tier < 0 then
		tier = 0
	elseif tier > #qualityNames - 1 then
		tier = #qualityNames - 1
	end

	return qualityNames[tier + 1]
end

function Quality.isValid(name)
	return qualityValues[name] ~= nil
end

function Quality.maxValue()
	return #qualityNames
end

function Quality.toColor(name)
	return qualityColors[Quality.toBase(name)]
end

function Quality.all()
	return qualityNames
end

-- Lists all qualities up to the max quality (including its "Plus" tiers)
function Quality.upTo(max)
	local list = {}
	local maxBase = Quality.toBase(max)
	local reached = false

	for _, quality in ipairs(qualityNames) do
		if reached and Quality.toBase(quality) ~= maxBase then
			break
		end

		table.insert(list, quality)

		if quality == maxBase then
			reached = true
		end
	end

	return list
end

-- Limits the quality by the max base quality (the "Plus" tiers of the max quality are allowed)
function Quality.min(quality, max)
	local qualityBase = Quality.toValue(Quality.toBase(quality))
	local maxBase = Quality.toValue(Quality.toBase(max))

	if not qualityBase or not maxBase then
		return quality
	end

	if qualityBase > maxBase then
		return Quality.toBase(max)
	end

	return quality
end

return Quality

local mod = ...

local perks = mod.load('mod/data/perks')
local skills = mod.load('mod/data/skills')
local attributes = mod.load('mod/data/attributes')

local perksByAlias = {}

for _, perk in ipairs(perks) do
	perksByAlias[perk.alias] = perk
end

local perkGroups = {
	{ name = "Body", label = "Body" },
	{ name = "Reflexes", label = "Reflexes" },
	{ name = "TechnicalAbility", label = "Technical Ability" },
	{ name = "Intelligence", label = "Intelligence" },
	{ name = "Cool", label = "Cool" },
	{ name = "Relic", label = "Relic (Phantom Liberty)" },
}

local perkTiers = {
	Novice = "Rookie",
	Adept = "Adept",
	Expert = "Expert",
	Master = "Master",
	Espionage = "Relic",
}

local function specTimestamp()
	return os.date('%d.%m.%Y %H:%M:%S')
end

local function localizePerkName(perk)
	local success, name = pcall(function()
		local locKey = TweakDB:GetFlat('NewPerks.' .. perk.type .. '.loc_name_key')

		if type(locKey) == 'string' and locKey ~= '' then
			return GetLocalizedText(locKey)
		end
	end)

	if success and type(name) == 'string' and name ~= '' and not name:find('^LocKey#') then
		return name
	end

	return nil
end

local function perkDescription(_, node)
	local perk = perksByAlias[node.name]

	if not perk then
		return ''
	end

	local comment = ('Max: %d'):format(perk.max)

	if perk.relic then
		comment = comment .. (' / Cost: %d Relic point(s)'):format(perk.cost or 1)
	elseif perk.req > 0 then
		comment = comment .. (' / %s: %s %d'):format(perkTiers[perk.tier] or perk.tier, perk.attr, perk.req)
	end

	local name = localizePerkName(perk)

	if name then
		comment = comment .. ' / ' .. name
	end

	if perk.desc and perk.desc ~= '' then
		comment = comment .. ' / ' .. perk.desc:gsub('%s+', ' '):gsub('^%s', '')
	end

	return comment
end

local function attributeNodes()
	local nodes = {}

	for _, attribute in ipairs(attributes) do
		table.insert(nodes, { name = attribute.alias })
	end

	return nodes
end

local function skillNodes()
	local nodes = {}

	for _, skill in ipairs(skills) do
		table.insert(nodes, { name = skill.alias })
	end

	return nodes
end

local function perkNodes()
	local groups = {}

	for _, group in ipairs(perkGroups) do
		local groupNode = {
			name = group.name,
			scope = "Perks",
			children = {},
		}

		for _, perk in ipairs(perks) do
			if perk.attr == group.name then
				table.insert(groupNode.children, { name = perk.alias, comment = perkDescription })
			end
		end

		table.insert(groups, groupNode)
	end

	return groups
end

return {
	comment = specTimestamp,
	children = {
		{
			name = "Character",
			children = {
				{ name = "Level", scope = "Level" },
				{ name = "StreetCred", scope = "Level" },
				{
					name = "Attributes",
					margin = true,
					children = attributeNodes(),
				},
				{
					name = "Skills",
					scope = "Skills",
					margin = true,
					children = skillNodes(),
				},
				{
					name = "Progression",
					scope = "Progression",
					nullable = true,
					margin = true,
					children = skillNodes(),
				},
				{
					name = "Perks",
					scope = "Perks",
					nullable = true,
					margin = true,
					children = perkNodes(),
				},
				{
					name = "PerkShards",
					scope = "PerkShards",
					margin = true,
				},
				{
					name = "AttributeShards",
					scope = "AttributeShards",
				},
				{
					name = "RelicPoints",
					scope = "RelicPoints",
				},
			},
		},
		{
			name = "Inventory",
			aliases = {
				"Equipment",
				"Cyberware",
				"Backpack",
			},
			margin = true,
			spacing = true,
			table = {
				{
					name = "id",
					inline = true,
					format = {
						number = "0x%016X",
					},
					children = {
						{ name = "hash", format = "0x%08X" },
						{ name = "length" }
					}
				},
				{ name = "seed" },
				{ name = "upgrade" },
				{
					name = "slots",
					table = {
						{ name = "slot" },
						{
							name = "id",
							inline = true,
							format = {
								number = "0x%016X",
							},
							children = {
								{ name = "hash", format = "0x%08X" },
								{ name = "length" }
							}
						},
						{ name = "seed" },
						{ name = "upgrade" },
					}
				},
				{ name = "equip" },
				{ name = "quest" },
				{ name = "qty" },
			}
		},
		{
			name = "Crafting",
			margin = true,
			children = {
				{
					name = "Components",
					children = {
						{ name = "CommonItem" },
						{ name = "UncommonItem" },
						{ name = "RareItem" },
						{ name = "EpicItem" },
						{ name = "LegendaryItem" },
						{ name = "UncommonQuickhack" },
						{ name = "RareQuickhack" },
						{ name = "EpicQuickhack" },
						{ name = "LegendaryQuickhack" },
					}
				},
				{
					name = "Recipes",
					format = {
						number = "0x%010X"
					}
				},
			},
		},
		{
			name = "Vehicles",
			margin = true,
		},
	}
}
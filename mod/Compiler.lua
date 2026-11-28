local mod = ...
local Quality = mod.require('mod/enums/Quality')

local Compiler = {}
Compiler.__index = Compiler

function Compiler:new()
	local this = {}

	setmetatable(this, self)

	return this
end

function Compiler:run()
	self:rehashTweakDbIds()
	self:collectTweakDbInfo()
	self:collectPerkInfo()
	self:compileSamplePacks()
	self:writeDefaultConfig()
end

function Compiler:rehashTweakDbIds(stringsListPath, hashNamesDbPath, hashNamesCsvPath)
	if not stringsListPath then
		stringsListPath = mod.path('mod/data/tweakdb-strings.txt')
	end

	local fin = io.open(stringsListPath, 'r')

	if not fin then
		return
	end

	if not hashNamesDbPath then
		hashNamesDbPath = mod.path('mod/data/tweakdb-ids.lua')
	end

	if not hashNamesCsvPath then
		hashNamesCsvPath = mod.path('mod/data/tweakdb-ids.csv')
	end

	local TweakDb = mod.require('mod/helpers/TweakDb')

	local fdb = io.open(hashNamesDbPath, 'w')
	local fcsv = io.open(hashNamesCsvPath, 'w')

	fdb:write('return {\n')

	local allowedGroups = {
		Ammo = true,
		AttachmentSlots = true,
		Items = true,
		Vehicle = true,
	}

	for line in fin:lines() do
		local group, name = line:match('^(%w+)%.(.+)$')
		local valid = false

		if not group then
			name = line:match('^(<TDBID:[0-9A-Z]+:[0-9A-Z]+>)$')
			if name then
				valid = true
			end
		elseif allowedGroups[group] and not name:find('%.') and not name:find('_inline%d+$') then
			valid = (group ~= 'Vehicle' or name:find('^v_'))
			if valid then
				name = group .. '.' .. name
			end
		end

		if valid then
            local hash = TweakDb.toKey(name)

			fdb:write(string.format('[0x%016X] = %q,\n', hash, name))
			fcsv:write(string.format('%s,0x%016X\n', name, hash))
		end
	end

	fdb:write('}')

	fin:close()
	fdb:close()
	fcsv:close()

	if mod.debug then
		print(('[DEBUG] Respector: Rehashed TweakDBIDs using list %q.'):format(stringsListPath))
	end
end

function Compiler:collectTweakDbInfo(outputCsvPath)
	if not outputCsvPath then
		outputCsvPath = mod.path('mod/data/tweakdb-info.csv')
	end

	local fcsv = io.open(outputCsvPath, 'w')

	local TweakDb = mod.require('mod/helpers/TweakDb')
	local tweakDb = TweakDb:new('mod/data/tweakdb-ids')

	local normalize = function(str)
		return str:gsub('"', '""'):gsub('“', '""'):gsub('’', '\''):gsub('–', '-')
	end

	local bool = function(value)
		return value and 'TRUE' or 'FALSE'
	end

	local boolopt = function(value)
		return value and 'TRUE' or ''
	end

	local iconicModId = TweakDBID('Quality.IconicItem')

	for key, id in tweakDb:each() do
		local record = TweakDB:GetRecord(TweakDb.toTweakId(key))

		if record and record:IsA('gamedataBaseObject_Record') then
			local name = GetLocalizedTextByKey(record:DisplayName())
			local desc = ''
			local ability = ''
			local category = ''
			local quality = ''
			local craftable = false
			local iconic = false

			if record:IsA('gamedataItem_Record') and (record:ItemCategory() or record:IsPart()) then
				desc = GetLocalizedTextByKey(record:LocalizedDescription())
				category = record:IsPart() and 'Mod' or NameToString(record:ItemCategory():Name())

				local qualityData = record:Quality()
				if qualityData and qualityData:Value() > 0 then
					quality = ('%d-%s'):format(qualityData:Value() + 1, qualityData:Name())
				end

				local attachData = record:GetOnAttachItem(0)
				if attachData then
					local uiData = attachData:UIData()
					if uiData then
						ability = GetLocalizedText(uiData:LocalizedDescription())
					end
				end

				local craftingData = record:CraftingData()
				if craftingData then
					craftable = true
				end

				for _, statMod in ipairs(record:StatModifiers()) do
                    if statMod:GetID() == iconicModId then
                        iconic = true
                        break
                    end
				end
			elseif record:IsA('gamedataVehicle_Record') then
				category = 'Vehicle'
			end

			if name ~= '' and category ~= '' then
				fcsv:write(('0x%016X,%s,"%s","%s","%s","%s","%s","%s","%s"\n'):format(
				    key, id, normalize(name), normalize(desc), normalize(ability),
				    category, quality, boolopt(iconic), bool(craftable)
				))
			end
		end
	end

	tweakDb:unload()

	fcsv:close()

	if mod.debug then
		print(('[DEBUG] Respector: Collected TweakDB display names and descriptions.'))
	end
end

-- Collects the perks (patch 2.0+) from TweakDB in the format of "mod/data/perks.lua".
-- The result contains localized names and can be used to update the bundled perks data.
function Compiler:collectPerkInfo(outputInfoPath)
	if not outputInfoPath then
		outputInfoPath = mod.path('mod/data/perks-info.lua')
	end

	local attributeDatas = {
		{ id = "NewPerks.BodyAttributeData", attr = "Body" },
		{ id = "NewPerks.ReflexesAttributeData", attr = "Reflexes" },
		{ id = "NewPerks.TechnicalAbilityAttributeData", attr = "TechnicalAbility" },
		{ id = "NewPerks.IntelligenceAttributeData", attr = "Intelligence" },
		{ id = "NewPerks.CoolAttributeData", attr = "Cool" },
		{ id = "NewPerks.EspionageAttributeData", attr = "Relic", relic = true },
	}

	local espionageMilestones = {
		Espionage_Central_Milestone_1 = true,
		Espionage_Left_Milestone_Perk = true,
		Espionage_Right_Milestone_1 = true,
	}

	local finfo = io.open(outputInfoPath, 'w')
	finfo:write('return {\n')

	for index, attributeData in ipairs(attributeDatas) do
		local attrRecord = TweakDB:GetRecord(attributeData.id)

		if attrRecord then
			if index > 1 then
				finfo:write('\n')
			end

			finfo:write(('\t-- %s\n'):format(attributeData.attr))

			for _, perkRecord in ipairs(attrRecord:Perks()) do
				local perkType = perkRecord:EnumName().value
				local perkMax = perkRecord:GetLevelsCount()
				local tierRecord = perkRecord:Tier()
				local tier = tierRecord and tierRecord:EnumName().value:gsub('NewPerkTier$', '') or ''
				local req = tierRecord and tierRecord:RequiredAttributePoints() or 0
				local categoryRecord = perkRecord:Category()
				local kind = categoryRecord and categoryRecord:EnumName():gsub('NewPerkCategory$', '') or ''
				local name = GetLocalizedText(perkRecord:Loc_name_key())
				local desc = perkRecord:EnumComment()

				local requires = {}

				for _, reqRecord in ipairs(perkRecord:RequiresPerks()) do
					table.insert(requires, ('%q'):format(reqRecord:EnumName().value))
				end

				local extra = ''

				if attributeData.relic then
					extra = ', relic = true'

					if espionageMilestones[perkType] then
						extra = extra .. ', cost = 3'
					end
				end

				finfo:write(
					('\t{ alias = %q, type = %q, attr = %q, tier = %q, req = %d, max = %d, kind = %q, requires = { %s }%s, name = %q, desc = %q },\n')
					:format(perkType, perkType, attributeData.attr, tier, req, perkMax, kind, table.concat(requires, ', '), extra, name, desc)
				)
			end
		end
	end

	finfo:write('}\n')
	finfo:close()

	if mod.debug then
		print(('[DEBUG] Respector: Collected perks info.'))
	end
end

function Compiler:compileSamplePacks(samplePacksDir, samplePacks)
	if not samplePacksDir then
		samplePacksDir = mod.dir('samples/packs')
	end

	if not samplePacks then
		samplePacks = mod.load('mod/data/sample-packs')
	end

	local partSlots = mod.load('mod/data/attachment-slots')

	local SpecStore = mod.require('mod/stores/SpecStore')
	local specStore = SpecStore:new(samplePacksDir)

	local TweakDb = mod.require('mod/helpers/TweakDb')
	local tweakDb = TweakDb:new(true)

	for _, samplePack in ipairs(samplePacks) do
		if mod.debug then
			print(('[DEBUG] Respector: Creating sample pack %q...'):format(samplePack.name))
		end

		local specName = samplePack.name
		local specData = {}

		specData._comment = samplePack.desc or ''

		if samplePack.items then
			local itemSpecs = {}

			samplePack.items.ref = false

			for _, itemMeta in tweakDb:filter(samplePack.items) do
				if itemMeta.kind ~= 'Pack' then
					local itemSpec = {}

					itemSpec._comment = tweakDb:describe(itemMeta, true, true)
					itemSpec._order = tweakDb:order(itemMeta)

					if itemMeta.comment then
						itemSpec._comment = itemSpec._comment .. '\n' .. itemMeta.comment --itemMeta.comment:gsub('([.!?]) ', '%1\n')
					end

					if itemMeta.desc then
						itemSpec._comment = itemSpec._comment .. '\n' .. itemMeta.desc:gsub('([.!?]) ', '%1\n')
					end

					itemSpec.id = TweakDb.toItemAlias(itemMeta.id)

					if samplePack.items.kind == 'Cyberware' then
						local itemSlots = {}

						for _, partSlot in ipairs(partSlots) do
							if tweakDb:match(itemMeta, partSlot.criteria) then
								local matched = true

								if itemMeta.group2 == 'Cyberdeck' then
									local slotsNum = (Quality.toBaseValue(itemMeta.quality) or 1) + 1

									if partSlot.index > slotsNum then
										matched = false
									end
								end

								if matched then
									table.insert(itemSlots, { slot = partSlot.slot })
								end
							end
						end

						if #itemSlots > 0 then
							itemSpec.slots = itemSlots
							itemSpec._inline = false
						end

					elseif samplePack.name == 'stash-wall' then
						if itemMeta.quest then
							itemSpec.quest = false
						end
					end

					table.insert(itemSpecs, itemSpec)
				end
			end

			tweakDb:sort(itemSpecs)

			specData.Inventory = itemSpecs
		end

		if samplePack.vehicles then
			local vehicleSpecs = {}

			samplePack.vehicles.ref = false

			for _, vehicleMeta in tweakDb:filter(samplePack.vehicles) do
				local vehicleSpec = {}

				vehicleSpec[1] = vehicleMeta.id
				vehicleSpec._comment = tweakDb:describe(vehicleMeta)
				vehicleSpec._order = tweakDb:order(vehicleMeta)

				table.insert(vehicleSpecs, vehicleSpec)
			end

			tweakDb:sort(vehicleSpecs)

			specData.Vehicles = vehicleSpecs
		end

		specStore:writeSpec(specName, specData)
	end

	tweakDb:unload()
end

function Compiler:writeDefaultConfig(configPath)
	local Configuration = mod.require('mod/Configuration')
	local configuration = Configuration:new()

	configuration:writeDefaults(configPath)
end

function Compiler:writeDefaultSpec()
	local SpecStore = mod.require('mod/stores/SpecStore')
	local specStore = SpecStore:new()

	specStore:writeSpec(nil, {
		_comment = {
			'This is just a placeholder.',
			'If you want to try to load a spec then copy "samples/Noname.lua" here.',
		}
	})
end

return Compiler
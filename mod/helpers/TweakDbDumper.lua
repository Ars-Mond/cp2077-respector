local mod = ...

-- Dumps items and vehicles from TweakDB with localized names into "tweakdb-dump.lua"
-- in the mod directory. The dump is used to rebuild the bundled database (mod/data/tweakdb-meta.lua).
-- Usage in the CET console: GetMod("respector").DumpTweakDb()

local TweakDbDumper = {}

local recordTypes = {
	'gamedataItem_Record',
	'gamedataWeaponItem_Record',
	'gamedataClothing_Record',
	'gamedataConsumableItem_Record',
	'gamedataGadget_Record',
	'gamedataVehicle_Record',
}

local batchSize = 500

local running = false

local function safe(fn)
	local success, result = pcall(fn)

	if success then
		return result
	end

	return nil
end

local function localize(locKey)
	if not locKey then
		return ''
	end

	return safe(function()
		return Game.GetLocalizedTextByKey(locKey)
	end) or ''
end

local function enumValue(fn)
	return safe(function()
		local value = fn()

		return value and value.value or nil
	end)
end

local function describeItem(record)
	local entry = {}

	entry.name = localize(safe(function() return record:DisplayName() end))
	entry.desc = localize(safe(function() return record:LocalizedDescription() end))
	entry.category = safe(function() return record:ItemCategory():Name().value end)
	entry.type = enumValue(function() return record:ItemType():Type() end)
	entry.quality = safe(function() return record:Quality():Name() end)
	entry.area = enumValue(function() return record:EquipArea():Type() end)
	entry.part = safe(function() return record:IsPart() end)
	entry.craft = safe(function() return record:CraftingData() ~= nil end)

	local tags = safe(function() return record:Tags() end)

	if type(tags) == 'table' and #tags > 0 then
		local tagNames = {}

		for _, tag in ipairs(tags) do
			table.insert(tagNames, tag.value)
		end

		entry.tags = table.concat(tagNames, ',')
	end

	return entry
end

local function describeVehicle(record)
	local entry = {}

	entry.name = localize(safe(function() return record:DisplayName() end))
	entry.category = 'Vehicle'
	entry.type = safe(function() return record:Type():Type().value end)
	entry.manufacturer = safe(function() return record:Manufacturer():EnumName() end)

	return entry
end

local function writeEntry(file, recordType, recordId, entry)
	local fields = { ('id = %q'):format(recordId), ('record = %q'):format(recordType) }

	for _, field in ipairs({ 'name', 'desc', 'category', 'type', 'quality', 'area', 'manufacturer', 'tags' }) do
		local value = entry[field]

		if type(value) == 'string' and value ~= '' then
			table.insert(fields, ('%s = %q'):format(field, value))
		end
	end

	for _, field in ipairs({ 'part', 'craft' }) do
		if entry[field] == true then
			table.insert(fields, ('%s = true'):format(field))
		end
	end

	file:write('{ ', table.concat(fields, ', '), ' },\n')
end

function TweakDbDumper.run(outputPath)
	if running then
		print('Respector: TweakDB dump is already running.')
		return false
	end

	outputPath = outputPath or mod.path('tweakdb-dump.lua')

	local file = io.open(outputPath, 'w')

	if not file then
		print(('Respector: Can\'t write %q.'):format(outputPath))
		return false
	end

	local queue = {}

	for _, recordType in ipairs(recordTypes) do
		local records = TweakDB:GetRecords(recordType)

		if type(records) == 'table' then
			for _, record in ipairs(records) do
				table.insert(queue, { type = recordType, record = record })
			end
		end
	end

	file:write('-- TweakDB dump for Respector. Game language: ', tostring(safe(function()
		return Game.GetSettingsSystem():GetVar('/language', 'OnScreen'):GetValue().value
	end) or 'unknown'), '\n')
	file:write('return {\n')

	print(('Respector: Dumping %d records...'):format(#queue))

	running = true

	local index = 0
	local written = 0

	mod.every(0.05, function(timer)
		local last = math.min(index + batchSize, #queue)

		for i = index + 1, last do
			local item = queue[i]
			local recordId = safe(function() return item.record:GetID().value end)

			if recordId then
				local entry

				if item.type == 'gamedataVehicle_Record' then
					entry = describeVehicle(item.record)
				else
					entry = describeItem(item.record)
				end

				if entry and entry.name ~= '' then
					writeEntry(file, item.type, recordId, entry)
					written = written + 1
				end
			end
		end

		index = last

		if index >= #queue then
			file:write('}\n')
			file:close()

			running = false
			mod.halt(timer.id)

			print(('Respector: TweakDB dump saved to %q (%d entries).'):format(outputPath, written))
		end
	end)

	return true
end

return TweakDbDumper

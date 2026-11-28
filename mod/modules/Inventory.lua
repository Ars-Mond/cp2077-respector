local mod = ...
local Quality = mod.require('mod/enums/Quality')
local RarityFilter = mod.require('mod/enums/RarityFilter')
local TweakDb = mod.require('mod/helpers/TweakDb')
local SimpleDb = mod.require('mod/helpers/SimpleDb')

local InventoryModule = {}
InventoryModule.__index = InventoryModule

function InventoryModule:new()
	local this = {
		tweakDb = TweakDb:new(),
		equipAreaDb = SimpleDb:new(),
	}

	setmetatable(this, self)

	return this
end

function InventoryModule:prepare()
	local scriptableSystemsContainer = Game.GetScriptableSystemsContainer()
	local equipmentSystem = scriptableSystemsContainer:Get('EquipmentSystem')

	self.player = Game.GetPlayer()
	self.transactionSystem = Game.GetTransactionSystem()
	self.playerEquipmentData = equipmentSystem:GetPlayerData(self.player)
	self.playerInventoryData = self.playerEquipmentData:GetInventoryManager()
	self.itemModSystem = scriptableSystemsContainer:Get('ItemModificationSystem')

	self.tweakDb:load('mod/data/tweakdb-meta')
	self.equipAreaDb:load('mod/data/equipment-areas')

	self.attachmentSlots = mod.load('mod/data/attachment-slots')
	self.attachmentSlotsByKey = {}
	self.attachmentSlotsByName = {}

	for slotOrder, slotMeta in ipairs(self.attachmentSlots) do
		slotMeta.order = slotOrder
		slotMeta.tweakId = TweakDBID.new(slotMeta.id)

		self.attachmentSlotsByKey[TweakDb.toKey(slotMeta.tweakId)] = slotMeta
		self.attachmentSlotsByName[slotMeta.slot] = slotMeta
	end

	self.equipSlotCounts = {}
end

function InventoryModule:release()
	self.player = nil
	self.transactionSystem = nil
	self.playerEquipmentData = nil
	self.playerInventoryData = nil
	self.itemModSystem = nil

	self.tweakDb:unload()
	self.equipAreaDb:unload()

	self.attachmentSlots = nil
	self.attachmentSlotsByKey = nil
	self.attachmentSlotsByName = nil

	self.equipSlotCounts = nil
end

function InventoryModule:fillSpec(specData, specOptions)
	if specOptions.equipment then
		specData.Equipment = self:getEquipmentItems(specOptions)
	end

	if specOptions.cyberware then
		specData.Cyberware = self:getCyberwareItems(specOptions)
	end

	if specOptions.backpack then
		specData.Backpack = self:getBackpackItems(specOptions)
	end
end

function InventoryModule:applySpec(specData, specOptions)
	local equipedSlots = {}
	local updateEquipment = false
	local updateCyberware = false
	local updateInventory = false

	if specData.Equipment then
		self:applyItemSpecs(specData.Equipment, specOptions, equipedSlots)
		updateEquipment = true
	end

	if specData.Cyberware then
		self:applyItemSpecs(specData.Cyberware, specOptions, equipedSlots)
		updateCyberware = true
	end

	if specData.Backpack and #specData.Backpack > 0 then
		self:applyItemSpecs(specData.Backpack, specOptions)
	end

	if specData.Inventory and #specData.Inventory > 0 then
		self:applyItemSpecs(specData.Inventory, specOptions, equipedSlots)
		updateInventory = true
	end

	if updateEquipment or updateCyberware or updateInventory then
		self:equipUsedSlots(equipedSlots, specOptions.cheat)

		mod.after(0.5, function()
			if updateEquipment then
				self:unequipUnusedSlots({ kind = { 'Weapon', 'Clothing', 'Grenade', 'Consumable' } }, equipedSlots)
			end

			if updateCyberware then
				self:unequipUnusedSlots({ kind = 'Cyberware' }, equipedSlots)
			end
		end)
	end

	if not specOptions.cheat then
		mod.after(0.5, function()
			self:validateEquipment()
		end)
	end
end

-- Equipment areas

function InventoryModule:hasEquipArea(equipAreaType)
	local success, areaIndex = pcall(function()
		return self.playerEquipmentData['GetEquipAreaIndex;gamedataEquipmentArea'](self.playerEquipmentData, equipAreaType)
	end)

	return success and type(areaIndex) == 'number' and areaIndex >= 0
end

-- Returns the number of slots in the equipment area
-- (unlockedOnly excludes slots locked by perks, eg. the third Skeleton slot)
function InventoryModule:getEquipSlotCount(equipArea, unlockedOnly)
	local cacheKey = equipArea.type .. (unlockedOnly and ':unlocked' or '')

	if self.equipSlotCounts[cacheKey] then
		return self.equipSlotCounts[cacheKey]
	end

	local slotCount = 0

	if self:hasEquipArea(equipArea.type) then
		local success, result = pcall(function()
			return self.playerEquipmentData:GetNumberOfSlots(equipArea.type, not unlockedOnly)
		end)

		if success and type(result) == 'number' then
			slotCount = result
		else
			slotCount = equipArea.max
		end
	end

	self.equipSlotCounts[cacheKey] = slotCount

	return slotCount
end

function InventoryModule:getItemInEquipSlot(equipAreaType, slotIndex)
	return self.playerEquipmentData['GetItemInEquipSlot;gamedataEquipmentAreaInt32'](self.playerEquipmentData, equipAreaType, slotIndex)
end

function InventoryModule:getEquipAreaOfItem(itemId)
	local itemEquipAreaData = self.playerEquipmentData:GetEquipAreaFromItemID(itemId)

	if not itemEquipAreaData or not itemEquipAreaData.areaType then
		return nil
	end

	return self.equipAreaDb:find({ type = itemEquipAreaData.areaType.value })
end

function InventoryModule:getSlotIndex(itemId)
	return self.playerEquipmentData['GetSlotIndex;ItemID'](self.playerEquipmentData, itemId)
end

function InventoryModule:getEquippedItems(criteria)
	local itemIds = {}

	for _, equipArea in self.equipAreaDb:filter(criteria) do
		for slotIndex = 1, self:getEquipSlotCount(equipArea) do
			local itemId = self:getItemInEquipSlot(equipArea.type, slotIndex - 1)

			if itemId and itemId.id.hash ~= 0 then
				table.insert(itemIds, itemId)
			end
		end
	end

	return itemIds
end

-- Collecting items

function InventoryModule:getEquipmentItems(specOptions)
	local itemIds = self:getEquippedItems({ kind = { 'Weapon', 'Clothing', 'Grenade', 'Consumable' } })

	return self:getItemsById(itemIds, specOptions)
end

function InventoryModule:getCyberwareItems(specOptions)
	local itemIds = self:getEquippedItems({ kind = 'Cyberware' })

	return self:getItemsById(itemIds, specOptions)
end

function InventoryModule:getBackpackItems(specOptions)
	local itemIds = {}

	local baseCriteria = { kind = { 'Weapon', 'Clothing', 'Cyberware', 'Mod', 'Grenade', 'Consumable', 'Quickhack' } }
	local extraCriteria

	if specOptions.rarity then
		extraCriteria = RarityFilter.asCriteria(specOptions.rarity)
	end

	for _, itemData in ipairs(self:getBackpackItemsData()) do
		local itemMatch = false

		if extraCriteria then
			if extraCriteria.quality ~= nil and not itemMatch then
				local itemQualityIndex = Quality.toValue(self:getItemQuality(itemData))
				local criteriaQualityIndex = Quality.toValue(extraCriteria.quality)
				if itemQualityIndex and criteriaQualityIndex and itemQualityIndex >= criteriaQualityIndex then
					itemMatch = true
				end
			end

			if extraCriteria.iconic ~= nil and not itemMatch then
				local itemIconic = self:isItemIconic(itemData)
				if extraCriteria.iconic == itemIconic then
					itemMatch = true
				end
			end
		else
			itemMatch = true
		end

		if itemMatch then
			local itemId = itemData:GetID()
			local itemMeta = self.tweakDb:resolve(itemId.id)

			if itemMeta and self.tweakDb:match(itemMeta, baseCriteria) then
				table.insert(itemIds, itemId)
			end
		end
	end

	local itemSpecs = self:getItemsById(itemIds, specOptions)

	if itemSpecs and #itemSpecs > 0 then
		self.tweakDb:sort(itemSpecs)
	end

	return itemSpecs
end

function InventoryModule:getBackpackItemsData()
	local success, items = pcall(function()
		return self.playerInventoryData:GetPlayerInventoryItemsExcludingLoadout()
	end)

	if success and type(items) == 'table' then
		return items
	end

	-- Fallback to the raw item list
	local itemList = {}
	local listed, allItems = self.transactionSystem:GetItemList(self.player)

	if listed and type(allItems) == 'table' then
		for _, itemData in ipairs(allItems) do
			if itemData and not self:isEquipped(itemData:GetID()) then
				table.insert(itemList, itemData)
			end
		end
	end

	return itemList
end

function InventoryModule:getItemsById(itemIds, specOptions)
	local itemSpecs = {}
	local itemSpecsByTweakDbId = {}

	for _, itemId in ipairs(itemIds) do
		local itemData = self.transactionSystem:GetItemData(self.player, itemId)

		-- Sometimes equipment system bugs out and gives ItemID for an actually empty slot.
		-- When this happens, GetItemData() will return nil, so we have to check that.
		if itemData ~= nil then
			local itemKey = TweakDb.toKey(itemId.id)
			local itemMeta = self.tweakDb:resolve(itemKey)
			local itemQty = self.transactionSystem:GetItemQuantity(self.player, itemId)
			local itemQuality = self:getItemQuality(itemData)
			local itemSkip = false

			if itemData:HasTag('Quest') then
				itemSkip = true

			elseif itemSpecsByTweakDbId[itemKey] and itemMeta and not itemMeta.rng then
				local itemSpec = itemSpecsByTweakDbId[itemKey]

				if itemMeta.quality or itemSpec.upgrade == itemQuality then
					if not itemSpec.qty then
						itemSpec.qty = 1
					end

					itemSpec.qty = itemSpec.qty + itemQty

					itemSkip = true
				end
			end

			if not itemSkip then
				local itemSpec = {}
				local itemEquipArea, itemSlotIndex

				if self:isEquipped(itemId) then
					itemEquipArea = self:getEquipAreaOfItem(itemId)
					itemSlotIndex = self:getSlotIndex(itemId) + 1
				end

				if itemMeta ~= nil then
					if itemMeta.id ~= '' and specOptions.itemFormat == 'auto' then
						itemSpec.id = TweakDb.toItemAlias(itemMeta.id)
					elseif specOptions.itemFormat == 'struct' then
						itemSpec.id = TweakDb.toStruct(itemKey)
					else
						itemSpec.id = itemKey
					end

					if itemMeta.rng or specOptions.keepSeed == 'always' then
						itemSpec.seed = itemId.rng_seed
					end

					if itemMeta.quality == nil and Quality.isValid(itemQuality) then
						itemSpec.upgrade = itemQuality
					end

					itemSpec._comment = self.tweakDb:describe(itemMeta, true)
					itemSpec._order = self.tweakDb:order(itemMeta, true)
				else
					if specOptions.itemFormat == 'struct' then
						itemSpec.id = TweakDb.toStruct(itemKey)
					else
						itemSpec.id = itemKey
					end

					itemSpec.seed = itemId.rng_seed

					if Quality.isValid(itemQuality) then
						itemSpec.upgrade = itemQuality
					end

					itemSpec._comment = self:describeUnknownItem(itemId)
					itemSpec._order = self.tweakDb:orderLast()

					if itemEquipArea then
						itemSpec._comment = itemSpec._comment .. ' / ' .. itemEquipArea.name
						itemSpec._order = itemSpec._order .. '::' .. itemEquipArea.name
					end
				end

				if (not itemMeta or not itemMeta.quality) and Quality.isValid(itemQuality) then
					itemSpec._comment = itemSpec._comment .. ' / ' .. itemQuality
				end

				if self:isItemIconic(itemData) and not (itemMeta and itemMeta.iconic) then
					itemSpec._comment = itemSpec._comment .. ' / Iconic'
				end

				self:appendStatsComment(itemSpec, itemMeta, itemData)

				if not itemMeta or (itemMeta.kind ~= 'Mod' and itemMeta.kind ~= 'Quickhack') then
					local partSpecs = self:getItemPartSpecs(itemData, specOptions)

					if #partSpecs > 0 then
						itemSpec.slots = partSpecs
						itemSpec._inline = false
					end
				end

				if itemEquipArea then
					if self:getEquipSlotCount(itemEquipArea) > 1 then
						itemSpec.equip = itemSlotIndex
					else
						itemSpec.equip = true
					end
				end

				if itemMeta and itemMeta.quest then
					itemSpec.quest = itemData:HasTag('Quest')
				else
					if itemData:HasTag('Quest') then
						itemSpec.quest = true
					end
				end

				if itemQty > 1 then
					itemSpec.qty = itemQty
				end

				table.insert(itemSpecs, itemSpec)

				itemSpecsByTweakDbId[itemKey] = itemSpec
			end
		end
	end

	if #itemSpecs == 0 then
		return nil
	end

	return itemSpecs
end

function InventoryModule:getItemPartSpecs(itemData, specOptions)
	local partEntries = {}

	for _, part in ipairs(itemData:GetItemParts()) do
		local slotId = InnerItemData.GetSlotID(part)
		local slotMeta = self.attachmentSlotsByKey[TweakDb.toKey(slotId)]

		if slotMeta then
			table.insert(partEntries, { part = part, slotMeta = slotMeta })
		end
	end

	table.sort(partEntries, function(a, b)
		return a.slotMeta.order < b.slotMeta.order
	end)

	local partSpecs = {}

	for _, partEntry in ipairs(partEntries) do
		local part = partEntry.part
		local partSpec = {}

		local partId = InnerItemData.GetItemID(part)
		local partKey = TweakDb.toKey(partId.id)
		local partMeta = self.tweakDb:resolve(partKey)
		local partQuality = self:getPartQuality(part)

		partSpec.slot = partEntry.slotMeta.slot

		if partMeta ~= nil then
			if partMeta.id ~= '' and specOptions.itemFormat == 'auto' then
				partSpec.id = TweakDb.toItemAlias(partMeta.id)
			elseif specOptions.itemFormat == 'struct' then
				partSpec.id = TweakDb.toStruct(partKey)
			else
				partSpec.id = partKey
			end

			if partMeta.rng or specOptions.keepSeed == 'always' then
				partSpec.seed = partId.rng_seed
			end

			if partMeta.quality == nil and Quality.isValid(partQuality) then
				partSpec.upgrade = partQuality
			end

			partSpec._comment = self.tweakDb:describe(partMeta)
		else
			if specOptions.itemFormat == 'struct' then
				partSpec.id = TweakDb.toStruct(partKey)
			else
				partSpec.id = partKey
			end

			partSpec.seed = partId.rng_seed

			if Quality.isValid(partQuality) then
				partSpec.upgrade = partQuality
			end

			partSpec._comment = self:describeUnknownItem(partId)
		end

		if (not partMeta or partMeta.quality == nil) and Quality.isValid(partQuality) then
			partSpec._comment = partSpec._comment .. ' / ' .. partQuality
		end

		if partMeta and partMeta.kind == 'Mod' and partMeta.group == 'Scope' then
			local ads = InnerItemData.GetStatValueByType(part, 'AimInTime')
			local range = InnerItemData.GetStatValueByType(part, 'EffectiveRange')

			partSpec._comment = partSpec._comment .. '\n' .. ('ADS Time %.2f%% / Range +%.2f'):format(ads, range)
		end

		table.insert(partSpecs, partSpec)
	end

	return partSpecs
end

function InventoryModule:appendStatsComment(itemSpec, itemMeta, itemData)
	if itemMeta and itemMeta.kind == 'Mod' and itemMeta.group == 'Scope' then
		local ads = itemData:GetStatValueByType('AimInTime')
		local range = itemData:GetStatValueByType('EffectiveRange')

		itemSpec._comment = itemSpec._comment .. '\n' .. ('ADS Time %.2f%% / Range +%.2f'):format(ads, range)
	end
end

-- Items unknown to the bundled database (e.g. added in patch 2.0+)
function InventoryModule:describeUnknownItem(itemId)
	local comment

	pcall(function()
		local record = TweakDB:GetRecord(itemId.id)

		if record then
			local name = Game.GetLocalizedTextByKey(record:DisplayName())

			if name and name ~= '' then
				comment = name
			end
		end
	end)

	return comment or '???'
end

-- Quality

-- Returns the item tier name including "Plus" (eg. "EpicPlus")
function InventoryModule:getItemQuality(itemData)
	local baseQuality = RPGManager.GetItemDataQuality(itemData)
	local baseName = baseQuality and baseQuality.value or 'Invalid'

	if not Quality.isValid(baseName) then
		return baseName
	end

	local qualityStat = itemData:GetStatValueByType('Quality')
	local plusStat = itemData:GetStatValueByType('IsItemPlus')
	local tierName = Quality.fromTier(qualityStat * 2 + plusStat)

	if Quality.toBase(tierName) ~= baseName then
		return baseName
	end

	return tierName
end

function InventoryModule:getPartQuality(part)
	if not InnerItemData.HasStatData(part, 'Quality') then
		return 'Invalid'
	end

	local qualityStat = InnerItemData.GetStatValueByType(part, 'Quality')
	local plusStat = InnerItemData.GetStatValueByType(part, 'IsItemPlus')

	return Quality.fromTier(qualityStat * 2 + plusStat)
end

function InventoryModule:isItemIconic(itemData)
	return itemData:GetStatValueByType('IsItemIconic') > 0
end

-- Applying items

function InventoryModule:applyItemSpecs(itemSpecs, specOptions, equipedSlots)
	for _, itemSpec in ipairs(itemSpecs) do
		self:applyItemSpec(itemSpec, specOptions, equipedSlots)
	end
end

function InventoryModule:applyItemSpec(itemSpec, specOptions, equipedSlots)
	itemSpec = self:completeItemSpec(itemSpec)

	local removedParts = {}

	-- Resolve item

	local tweakId = TweakDb.toItemTweakId(itemSpec.id)
	local itemMeta = self.tweakDb:resolve(tweakId) or { rng = true }
	local itemId, itemCopy

	if itemMeta.stack then
		itemCopy = 1
		if not itemSpec.qty then
			itemSpec.qty = 1
		end
	else
		if itemSpec.seed then
			-- Cannot have more than one item with the same seed
			itemCopy = 1
		else
			itemCopy = (itemSpec.qty or 1)
		end
	end

	for _ = 1, itemCopy do
		itemId = TweakDb.toItemId(tweakId, itemSpec.seed)

		local itemEquip = itemSpec.equip == true or type(itemSpec.equip) == 'number'
		local itemEquipIndex = itemSpec.equip and math.max(1, type(itemSpec.equip) == 'number' and itemSpec.equip or 1)

		-- Add item to inventory

		local skipCopy = false
		local currentQty = self.transactionSystem:GetItemQuantity(self.player, itemId)
		local currentEquipIndex = self:getSlotIndex(itemId) + 1

		if itemMeta.stack then
			local addQty = itemSpec.add and itemSpec.qty or itemSpec.qty - currentQty

			if addQty > 0 then
				self.transactionSystem:GiveItem(self.player, itemId, addQty)
			elseif addQty < 0 then
				self.transactionSystem:RemoveItem(self.player, itemId, -addQty)
			end
		else
			-- Never add the exact same item (hash + seed) if it's already in inventory
			if currentQty == 0 then
				self.transactionSystem:GiveItem(self.player, itemId, 1)
			else
				if self:isEquipped(itemId) then
					if not equipedSlots then
						skipCopy = true
					else
						if itemMeta.kind == 'Clothing' or itemMeta.group == 'Operating System' then
							self.playerEquipmentData:RemoveItemFromEquipSlot(itemId)
							self:unequipItem(itemId)
						elseif not itemEquip or itemEquipIndex ~= currentEquipIndex then
							self:unequipItem(itemId)
						end
					end
				end
			end
		end

		local itemData = self.transactionSystem:GetItemData(self.player, itemId)

		if itemData ~= nil and not skipCopy then
			local itemType = itemData:GetItemType().value

			-- Guarantee max number of slots (removes blockers from legacy clothing)

			if itemSpec.slots == 'max' then
				for _, part in ipairs(itemData:GetItemParts()) do
					local slotId = InnerItemData.GetSlotID(part)
					local partItemId = InnerItemData.GetItemID(part)

					if TweakDb.isSlotBlocker(partItemId.id) then
						self.itemModSystem:RemoveItemPart(self.player, itemId, slotId, true)
						table.insert(removedParts, partItemId)
					end
				end
			end

			-- Manage mods and attachments

			if type(itemSpec.slots) == 'table' then
				for _, part in ipairs(itemData:GetItemParts()) do
					local slotId = InnerItemData.GetSlotID(part)

					if self.attachmentSlotsByKey[TweakDb.toKey(slotId)] then
						local partItemId = self.itemModSystem:RemoveItemPart(self.player, itemId, slotId, true)

						if partItemId and partItemId.id.hash ~= 0 then
							table.insert(removedParts, partItemId)
						end
					end
				end

				for key, slotSpec in pairs(itemSpec.slots) do
					if type(slotSpec) == 'string' then
						slotSpec = {
							id = slotSpec
						}
					end

					if type(key) == 'string' then
						slotSpec.slot = key
					end

					if slotSpec.slot and slotSpec.id then
						local partTweakId = TweakDb.toItemTweakId(slotSpec.id)

						if not TweakDb.isSlotBlocker(partTweakId) then
							local slotId = self:resolveSlotTweakId(slotSpec.slot, itemMeta, itemType)
							local partItemId = self:applyItemSpec(slotSpec, specOptions)

							self.itemModSystem:InstallItemPart(self.player, itemId, partItemId, slotId)
						end
					end
				end
			end

			-- Keep item up to level

			pcall(function()
				CraftingSystem.SetItemLevel(self.player, itemData)
			end)

			-- Upgrade item quality

			if itemSpec.upgrade then
				local itemQuality

				if type(itemSpec.upgrade) == 'string' then
					itemQuality = itemSpec.upgrade

					if itemMeta and type(itemMeta.max) == 'string' and not specOptions.cheat then
						itemQuality = Quality.min(itemQuality, itemMeta.max)
					end
				else
					itemQuality = self:getItemQuality(itemData)
				end

				if Quality.isValid(itemQuality) then
					RPGManager.ForceItemTier(self.player, itemData, itemQuality)
				end
			end

			-- Equip item

			if itemEquip then
				if equipedSlots then
					local itemEquipArea = self:getEquipAreaOfItem(itemId)

					if itemEquipArea then
						if not equipedSlots[itemEquipArea.type] then
							equipedSlots[itemEquipArea.type] = {}
						end

						equipedSlots[itemEquipArea.type][itemEquipIndex] = itemId
					end
				end
			end

			-- Force quest flag

			if itemSpec.quest ~= nil then
				if itemSpec.quest then
					if not itemData:HasTag('Quest') then
						itemData:SetDynamicTag('Quest')
					end
				else
					if itemData:HasTag('Quest') then
						itemData:RemoveDynamicTag('Quest')
					end
				end
			end
		end
	end

	if #removedParts > 0 then
		mod.after(1.5, function()
			local player = Game.GetPlayer()
			local transactionSystem = Game.GetTransactionSystem()

			for _, partItemId in ipairs(removedParts) do
				if transactionSystem:HasItem(player, partItemId) then
					transactionSystem:RemoveItem(player, partItemId, 1)
				end
			end
		end)
	end

	return itemId
end

function InventoryModule:resolveSlotTweakId(slotAlias, itemMeta, itemType)
	-- Full slot name (AttachmentSlots.<name>)
	local slotMeta = self.attachmentSlotsByName[slotAlias]

	if slotMeta then
		return slotMeta.tweakId
	end

	if type(slotAlias) == 'string' and slotAlias:find('%.') then
		return TweakDBID.new(slotAlias)
	end

	-- Legacy short name (pre 2.0 specs)
	return self.tweakDb:toSlotTweakId(slotAlias, itemMeta.mod and itemMeta or itemType)
end

function InventoryModule:completeItemSpec(itemSpec)
	if type(itemSpec) ~= 'table' then
		itemSpec = { id = itemSpec }
	end

	return itemSpec
end

-- Equipping

function InventoryModule:isEquipped(itemId)
	return self.playerEquipmentData:IsEquipped(itemId)
end

function InventoryModule:equipItem(itemId, slotIndex)
	if not self.playerEquipmentData:IsEquipped(itemId) then
		self.playerEquipmentData['EquipItem;ItemIDInt32BoolBool'](self.playerEquipmentData, itemId, slotIndex - 1, true, true)
	end
end

function InventoryModule:unequipItem(itemId)
	if self.playerEquipmentData:IsEquipped(itemId) then
		self.playerEquipmentData['UnequipItem;ItemID'](self.playerEquipmentData, itemId)
	end
end

function InventoryModule:equipUsedSlots(equipedSlots, cheatMode)
	for equipAreaType, equipedItems in pairs(equipedSlots) do
		for slotIndex, itemId in pairs(equipedItems) do
			local equipArea = self.equipAreaDb:find({ type = equipAreaType })

			if equipArea and slotIndex <= self:getEquipSlotCount(equipArea, not cheatMode) then
				if equipArea.type == 'Weapon' then
					mod.after(0.5, function()
						self:equipItem(itemId, slotIndex)
					end)
				else
					self:equipItem(itemId, slotIndex)
				end
			end
		end
	end
end

function InventoryModule:unequipUnusedSlots(slotCriteria, equipedSlots)
	for _, equipArea in self.equipAreaDb:filter(slotCriteria) do
		for slotIndex = 1, self:getEquipSlotCount(equipArea) do
			if not equipedSlots or not equipedSlots[equipArea.type] or not equipedSlots[equipArea.type][slotIndex] then
				local equipedItemId = self:getItemInEquipSlot(equipArea.type, slotIndex - 1)

				if equipedItemId and equipedItemId.id.hash ~= 0 then
					self:unequipItem(equipedItemId)
				end
			end
		end
	end
end

function InventoryModule:validateEquipment()
	for _, equipArea in self.equipAreaDb:filter({ kind = { 'Weapon', 'Clothing', 'Cyberware' } }) do
		for slotIndex = 1, self:getEquipSlotCount(equipArea) do
			local equipedItemId = self:getItemInEquipSlot(equipArea.type, slotIndex - 1)

			if equipedItemId and equipedItemId.id.hash ~= 0 then
				local equipedItemData = self.transactionSystem:GetItemData(self.player, equipedItemId)

				if equipedItemData and not self.playerEquipmentData:IsEquippable(equipedItemData) then
					self:unequipItem(equipedItemId)
				end
			end
		end
	end
end

return InventoryModule

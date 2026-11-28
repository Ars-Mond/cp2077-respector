local mod = ...
local SimpleDb = mod.require('mod/helpers/SimpleDb')

local EquipmentHelper = {}

-- Returns the equipment data of the player
function EquipmentHelper.getPlayerEquipmentData(player)
	local equipmentSystem = Game.GetScriptableSystemsContainer():Get('EquipmentSystem')

	return equipmentSystem:GetPlayerData(player or Game.GetPlayer())
end

-- Checks if the player has the equipment area (some areas were removed in patch 2.0)
function EquipmentHelper.hasEquipArea(playerEquipmentData, equipAreaType)
	local success, areaIndex = pcall(function()
		return playerEquipmentData['GetEquipAreaIndex;gamedataEquipmentArea'](playerEquipmentData, equipAreaType)
	end)

	return success and type(areaIndex) == 'number' and areaIndex >= 0
end

-- Returns the number of slots in the equipment area
function EquipmentHelper.getSlotCount(playerEquipmentData, equipArea)
	if not EquipmentHelper.hasEquipArea(playerEquipmentData, equipArea.type) then
		return 0
	end

	local success, slotCount = pcall(function()
		return playerEquipmentData:GetNumberOfSlots(equipArea.type, true)
	end)

	if success and type(slotCount) == 'number' then
		return slotCount
	end

	return equipArea.max
end

-- Returns IDs of the equipped items matching the equipment area criteria
function EquipmentHelper.getEquippedItems(criteria, player)
	local playerEquipmentData = EquipmentHelper.getPlayerEquipmentData(player)
	local equipAreaDb = SimpleDb:new('mod/data/equipment-areas')
	local itemIds = {}

	for _, equipArea in equipAreaDb:filter(criteria) do
		for slotIndex = 1, EquipmentHelper.getSlotCount(playerEquipmentData, equipArea) do
			local itemId = playerEquipmentData['GetItemInEquipSlot;gamedataEquipmentAreaInt32'](playerEquipmentData, equipArea.type, slotIndex - 1)

			if itemId and itemId.id.hash ~= 0 then
				table.insert(itemIds, itemId)
			end
		end
	end

	equipAreaDb:unload()

	return itemIds
end

return EquipmentHelper

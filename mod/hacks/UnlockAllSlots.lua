local mod = ...
local TweakDb = mod.require('mod/helpers/TweakDb')
local EquipmentHelper = mod.require('mod/helpers/EquipmentHelper')

-- Removes slot blockers from the equipped items.
-- Mostly irrelevant since patch 2.0, because clothing mods were removed from the game.
return function()
	local player = Game.GetPlayer()
	local transactionSystem = Game.GetTransactionSystem()
	local itemModSystem = Game.GetScriptableSystemsContainer():Get('ItemModificationSystem')

	for _, itemId in ipairs(EquipmentHelper.getEquippedItems({ kind = { 'Clothing', 'Weapon' } }, player)) do
		local itemData = transactionSystem:GetItemData(player, itemId)

		if itemData ~= nil then
			for _, part in ipairs(itemData:GetItemParts()) do
				local slotId = InnerItemData.GetSlotID(part)
				local partId = InnerItemData.GetItemID(part)

				if TweakDb.isSlotBlocker(partId.id) then
					itemModSystem:RemoveItemPart(player, itemId, slotId, true)
					transactionSystem:RemoveItem(player, partId, 1)
				end
			end
		end
	end
end

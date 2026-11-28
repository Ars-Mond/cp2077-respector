local mod = ...
local EquipmentHelper = mod.require('mod/helpers/EquipmentHelper')

-- Scales the equipped items to the player's level
return function()
	local player = Game.GetPlayer()
	local transactionSystem = Game.GetTransactionSystem()

	for _, itemId in ipairs(EquipmentHelper.getEquippedItems({}, player)) do
		local itemData = transactionSystem:GetItemData(player, itemId)

		if itemData ~= nil then
			CraftingSystem.SetItemLevel(player, itemData)
		end
	end
end

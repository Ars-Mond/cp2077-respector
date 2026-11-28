local mod = ...
local EquipmentHelper = mod.require('mod/helpers/EquipmentHelper')

-- Removes the quest mark from the equipped items
return function()
	local player = Game.GetPlayer()
	local transactionSystem = Game.GetTransactionSystem()

	for _, itemId in ipairs(EquipmentHelper.getEquippedItems({ kind = { 'Weapon', 'Clothing' } }, player)) do
		local itemData = transactionSystem:GetItemData(player, itemId)

		if itemData ~= nil and itemData:HasTag('Quest') then
			itemData:RemoveDynamicTag('Quest')
		end
	end
end

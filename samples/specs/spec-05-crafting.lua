--
-- The Crafting section defines crafting components and crafting recipes (specs).
--
return {
	Crafting = {
		-- Upgrade components were removed in the patch 2.0, they are ignored when loading.
		Components = {
			CommonItem = 23466,
			UncommonItem = 13685,
			RareItem = 7402,
			EpicItem = 1107,
			LegendaryItem = 363,
			UncommonQuickhack = 1054,
			RareQuickhack = 613,
			EpicQuickhack = 230,
			LegendaryQuickhack = 98,
		},

		Recipes = {
			-- Each recipe is defined by the item ID to craft, not by the item ID of a recipe as a loot.
			-- Each recipe entry has comment with the name of the item and a rarity if rarity is fixed.
			"Preset_Nekomata_Breakthrough", -- BREAKTHROUGH / Epic
			"Preset_Pulsar_Buzzsaw", -- BUZZSAW / Rare
			"SimpleFabricEnhancer01", -- ARMADILLO

			-- If the mod doesn't know the textual item ID, then the hash value will be used.
			0x16BCFB0A12, -- OZOB'S NOSE / Legendary
		},
	},
}
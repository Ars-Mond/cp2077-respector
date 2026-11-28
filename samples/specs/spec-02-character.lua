--
-- The Character section is very simple and self-explanatory.
-- It defines the character level, street cred, attributes, skills,
-- perks, and extra attribute, perk and relic points.
--
-- This format is for the game version 2.0+ (Phantom Liberty update).
-- Skills and perks from the specs saved in the game version 1.x are ignored.
--
return {
	Character = {
		-- Max level is 60 with Phantom Liberty, otherwise 50.
		Level = 1,
		StreetCred = 1,

		-- Every attribute is from 3 to 20.
		-- In the Balanced Mode the attributes are limited by the available Attribute Points.
		Attributes = {
			Body = 3,
			Reflexes = 3,
			TechnicalAbility = 3,
			Intelligence = 3,
			Cool = 3,
		},

		-- Skills since the patch 2.0 (from 1 to 60):
		-- Solo (Body), Shinobi (Reflexes), Engineer (Technical Ability),
		-- Netrunner (Intelligence), Headhunter (Cool).
		-- Each skill gives 1 extra Perk Point at the levels 15 and 35.
		Skills = {
			Solo = 1,
			Shinobi = 1,
			Engineer = 1,
			Netrunner = 1,
			Headhunter = 1,
		},

		-- Progression in each skill for the current skill level (not from the level 1).
		-- The experience can only be added.
		Progression = {
			Solo = 0,
			Shinobi = 0,
			Engineer = 0,
			Netrunner = 0,
			Headhunter = 0,
		},

		-- For the full Perk list see "samples/specs/spec-03-perks.lua".
		Perks = {...},

		-- Extra Perk Points earned from Perk Shards and rewards.
		PerkShards = 0,

		-- Extra Attribute Points earned from Attribute Shards and rewards.
		AttributeShards = 0,

		-- Relic Points earned in Phantom Liberty (from 0 to 15).
		-- Requires Phantom Liberty in the Balanced Mode.
		RelicPoints = 0,
	},
}

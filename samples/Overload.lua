-- Overload Mode.
-- Max level character with all perks. Works only in the Unlimited Mode.
return {
	Character = {
		Level = 60,
		StreetCred = 50,

		Attributes = {
			Body = 20,
			Reflexes = 20,
			TechnicalAbility = 20,
			Intelligence = 20,
			Cool = 20,
		},

		Skills = {
			Solo = true,
			Shinobi = true,
			Engineer = true,
			Netrunner = true,
			Headhunter = true,
		},

		-- "true" means all perks of the attribute at max level
		Perks = {
			Body = true,
			Reflexes = true,
			TechnicalAbility = true,
			Intelligence = true,
			Cool = true,
			Relic = true,
		},

		RelicPoints = 15,
	},
}

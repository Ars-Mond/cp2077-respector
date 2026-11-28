-- Skills introduced in patch 2.0 (gamedataProficiencyType).
-- perkPoints is a fallback table of perk points granted when reaching a skill level,
-- used only if the values can't be read from TweakDB at runtime.
return {
	{ alias = "Solo", type = "StrengthSkill", attr = "Body", name = "Solo", min = 1, max = 60, perkPoints = { [15] = 1, [35] = 1 } },
	{ alias = "Shinobi", type = "ReflexesSkill", attr = "Reflexes", name = "Shinobi", min = 1, max = 60, perkPoints = { [15] = 1, [35] = 1 } },
	{ alias = "Engineer", type = "TechnicalAbilitySkill", attr = "TechnicalAbility", name = "Engineer", min = 1, max = 60, perkPoints = { [15] = 1, [35] = 1 } },
	{ alias = "Netrunner", type = "IntelligenceSkill", attr = "Intelligence", name = "Netrunner", min = 1, max = 60, perkPoints = { [15] = 1, [35] = 1 } },
	{ alias = "Headhunter", type = "CoolSkill", attr = "Cool", name = "Headhunter", min = 1, max = 60, perkPoints = { [15] = 1, [35] = 1 } },
}

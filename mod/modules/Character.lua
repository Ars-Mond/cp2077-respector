local mod = ...

local CharacterModule = {}
CharacterModule.__index = CharacterModule

function CharacterModule:new()
	local this = {}

	setmetatable(this, self)

	return this
end

local playerLevelMin = 1
local playerLevelMaxDefault = 60
local streetCredMaxDefault = 50

local attrLevelMin = 3
local attrLevelMax = 20
local attrCount = 5
local attrTotalMin = attrLevelMin * attrCount
local attrTotalMax = attrLevelMax * attrCount
local attrStartPoints = 7 -- Points distributed during the character creation

local skillLevelMin = 1
local skillLevelMaxDefault = 60

local relicLevelMaxDefault = 16 -- Espionage proficiency, gives 1 Relic point per level

local perkPointsType = 'Primary'
local attrPointsType = 'Attribute'
local relicPointsType = 'Espionage'

local perkAttributeData = {
	Body = 'BodyAttributeData',
	Reflexes = 'ReflexesAttributeData',
	TechnicalAbility = 'TechnicalAbilityAttributeData',
	Intelligence = 'IntelligenceAttributeData',
	Cool = 'CoolAttributeData',
	Relic = 'EspionageAttributeData',
}

---@public
function CharacterModule:prepare()
	self.player = Game.GetPlayer()
	self.playerId = self.player:GetEntityID()
	self.statsSystem = Game.GetStatsSystem()
	self.statsDataSystem = Game.GetStatsDataSystem()
	self.playerDevData = PlayerDevelopmentSystem.GetData(self.player)

	self.aliases = mod.load('mod/data/dev-type-aliases')
	self.attributes = mod.load('mod/data/attributes')
	self.skills = mod.load('mod/data/skills')
	self.perks = mod.load('mod/data/perks')

	self.attributesByAlias = {}
	for _, attribute in ipairs(self.attributes) do
		self.attributesByAlias[attribute.alias] = attribute
	end

	self.skillsByAlias = {}
	for _, skill in ipairs(self.skills) do
		self.skillsByAlias[skill.alias] = skill
	end

	self.perksByAlias = {}
	for _, perk in ipairs(self.perks) do
		self.perksByAlias[perk.alias] = perk
	end

	self.perksOrdered = self:sortPerksByRequirements(self.perks)
end

---@public
function CharacterModule:release()
	self.player = nil
	self.playerId = nil
	self.statsSystem = nil
	self.statsDataSystem = nil
	self.playerDevData = nil

	self.aliases = nil
	self.attributes = nil
	self.attributesByAlias = nil
	self.skills = nil
	self.skillsByAlias = nil
	self.perks = nil
	self.perksByAlias = nil
	self.perksOrdered = nil
	self.skillPerkPoints = nil
end

---@public
function CharacterModule:fillSpec(specData, specOptions)
	if specOptions.character then
		local characterSchema = (mod.load('mod/data/spec-schema'))['children'][1]
		local characterData = self:collectExperience(characterSchema, specOptions)

		specData.Character = characterData
	end
end

---@public
function CharacterModule:applySpec(specData, specOptions)
	if specData.Character then
		self:compatSpec(specData)

		local characterSpec = specData.Character

		-- Skills and perks from the specs created before the patch 2.0 can't be applied
		if self:isLegacySection(characterSpec.Skills, self.skillsByAlias) then
			print('Respector: Skills in the spec are in the pre-2.0 format and were skipped.')
			characterSpec.Skills = nil
			characterSpec.Progression = nil
		end

		if self:isLegacySection(characterSpec.Perks, self.perksByAlias, perkAttributeData) then
			print('Respector: Perks in the spec are in the pre-2.0 format and were skipped.')
			characterSpec.Perks = nil
			characterSpec.PerkShards = nil
		end

		local levelApplied = false
		local attrsApplied = false
		local skillsApplied = false

		-- Extra points earned outside of leveling up (shards, rewards)
		-- Must be determined before any changes
		local perkExtraPoints = self:getPerkExtraPoints()
		local attrExtraPoints = self:getAttributeExtraPoints()

		if type(characterSpec.PerkShards) == 'number' then
			perkExtraPoints = math.max(0, math.floor(characterSpec.PerkShards))
		end

		if type(characterSpec.AttributeShards) == 'number' then
			attrExtraPoints = math.max(0, math.floor(characterSpec.AttributeShards))
		end

		-- Apply player level
		if characterSpec.Level then
			self:applyLevel(characterSpec.Level)
			levelApplied = true
		end

		-- Apply street cred level
		if characterSpec.StreetCred then
			self:applyStreetCred(characterSpec.StreetCred)
		end

		-- Apply attributes
		if characterSpec.Attributes then
			self:applyAttributes(characterSpec.Attributes, specOptions, attrExtraPoints)
			attrsApplied = true
		elseif levelApplied then
			self:applyAttributes({}, specOptions, attrExtraPoints, true) -- Enforce legit attributes levels
			attrsApplied = true
		end

		-- Apply skills
		if characterSpec.Skills then
			self:applySkills(characterSpec.Skills, specOptions)
			skillsApplied = true
		end

		-- Apply skills progression
		if characterSpec.Progression then
			self:applyProgression(characterSpec.Progression)
		end

		-- Apply relic points (Phantom Liberty)
		if characterSpec.RelicPoints then
			self:applyRelicPoints(characterSpec.RelicPoints, specOptions)
		end

		local needPerks = characterSpec.Perks ~= nil
		local needEnforce = needPerks or levelApplied or attrsApplied or skillsApplied or characterSpec.RelicPoints ~= nil
			or characterSpec.PerkShards ~= nil or characterSpec.AttributeShards ~= nil

		-- Skills and some effectors grant development points asynchronously,
		-- so perks and points are processed with a small delay.
		if needEnforce then
			mod.after(0.5, function()
				self:prepare()

				self:enforceAttributePoints(attrExtraPoints, specOptions.cheat)

				if needPerks then
					self:applyPerks(characterSpec.Perks, specOptions, perkExtraPoints)
				else
					self:applyPerks({}, specOptions, perkExtraPoints, true) -- Enforce legit perks
				end

				self:enforcePerkPoints(perkExtraPoints, specOptions.cheat)
				self:enforceRelicPoints(specOptions.cheat)

				self:release()
			end)
		end
	end
end

-- Checks if the non-empty section has no known keys
---@private
function CharacterModule:isLegacySection(sectionSpec, ...)
	if type(sectionSpec) ~= 'table' or next(sectionSpec) == nil then
		return false
	end

	for key, _ in pairs(sectionSpec) do
		for _, knownKeys in ipairs({ ... }) do
			if knownKeys[key] ~= nil then
				return false
			end
		end
	end

	return true
end

---@private
function CharacterModule:compatSpec(specData)
	if specData.Character and specData.Character.Points and specData.Character.Points.Perk then
		specData.Character.PerkShards = specData.Character.Points.Perk
	end
end

-- Level & Street Cred

---@public
function CharacterModule:getLevel()
	return self:getProficiencyLevel('Level')
end

---@public
function CharacterModule:getLevelMax()
	return self:getProficiencyMaxLevel('Level', playerLevelMaxDefault)
end

---@private
function CharacterModule:applyLevel(playerLevel)
	playerLevel = self:clamp(playerLevel, playerLevelMin, self:getLevelMax())

	if playerLevel ~= self:getLevel() then
		self.playerDevData:SetLevel('Level', playerLevel, 'Gameplay', true)
	end
end

---@private
function CharacterModule:applyStreetCred(streetCred)
	streetCred = self:clamp(streetCred, playerLevelMin, self:getProficiencyMaxLevel('StreetCred', streetCredMaxDefault))

	if streetCred ~= self:getProficiencyLevel('StreetCred') then
		self.playerDevData:SetLevel('StreetCred', streetCred, 'Gameplay', true)
	end
end

-- Attributes

---@public
function CharacterModule:getAttributeLevel(attrAlias)
	return self:getStatValue(attrAlias)
end

---@public
function CharacterModule:getAttributeLevels()
	local attributesSpec = {}

	for _, attribute in ipairs(self.attributes) do
		attributesSpec[attribute.alias] = self:getStatValue(attribute.type)
	end

	return attributesSpec
end

---@public
function CharacterModule:getAttributeMinLevel()
	return attrLevelMin
end

---@public
function CharacterModule:getAttributeMaxLevel()
	return attrLevelMax
end

---@public
function CharacterModule:getAttributePoints()
	return math.floor(self.playerDevData:GetDevPoints(attrPointsType))
end

---@public
function CharacterModule:getAttributeExtraPoints()
	return self:getAttributePointsUsage().extraPoints
end

-- Total sum of all attribute levels the player can have
---@public
function CharacterModule:getAttributeEarnedPoints(cheatMode)
	if cheatMode then
		return attrTotalMax
	end

	local usage = self:getAttributePointsUsage()

	return math.min(attrTotalMax, attrTotalMin + usage.totalPoints)
end

---@public
function CharacterModule:getAttributePointsUsage(extraPoints, cheatMode)
	local usage = {}

	local playerLevel = self:getLevel()

	-- Attribute points distributed during the character creation
	usage.startPoints = attrStartPoints

	-- Attribute points earned from leveling up the character
	usage.levelPoints = 0

	for level = playerLevelMin + 1, playerLevel do
		usage.levelPoints = usage.levelPoints + self:getDevPointsForLevel(level, attrPointsType)
	end

	usage.earnedPoints = usage.startPoints + usage.levelPoints

	-- Attribute points spent on attributes
	usage.usedPoints = 0

	for _, attribute in ipairs(self.attributes) do
		usage.usedPoints = usage.usedPoints + self:getAttributeCost(attribute.type, self:getAttributeLevel(attribute.type))
	end

	-- Available attribute points at the moment (might be invalid)
	usage.currentPoints = self:getAttributePoints()

	-- Extra attribute points earned from shards and rewards
	if extraPoints then
		usage.extraPoints = math.max(0, extraPoints)
	else
		usage.extraPoints = math.max(0, usage.usedPoints + usage.currentPoints - usage.earnedPoints)
	end

	usage.totalPoints = usage.earnedPoints + usage.extraPoints

	if cheatMode then
		usage.totalPoints = math.max(usage.totalPoints, attrTotalMax - attrTotalMin)
	end

	-- Available attribute points
	usage.unusedPoints = math.max(0, usage.totalPoints - usage.usedPoints)

	return usage
end

---@private
function CharacterModule:applyAttributes(attributesSpec, specOptions, attrExtraPoints, mergeAttrs)
	local usage = self:getAttributePointsUsage(attrExtraPoints, specOptions.cheat)
	local attrFreePoints = usage.totalPoints

	for _, attribute in ipairs(self.attributes) do
		local playerAttrLevel = self:getStatValue(attribute.type)

		local attrLevel = attributesSpec[attribute.alias]

		if type(attrLevel) == 'number' then
			attrLevel = self:clamp(attrLevel, attrLevelMin, attrLevelMax)
		elseif attrLevel == true then
			attrLevel = attrLevelMax
		elseif mergeAttrs then
			attrLevel = self:clamp(playerAttrLevel, attrLevelMin, attrLevelMax)
		else
			attrLevel = attrLevelMin
		end

		while attrLevel > attrLevelMin and self:getAttributeCost(attribute.type, attrLevel) > attrFreePoints do
			attrLevel = attrLevel - 1
		end

		if attrLevel ~= playerAttrLevel then
			self.playerDevData:SetAttribute(attribute.type, attrLevel)
		end

		attrFreePoints = math.max(0, attrFreePoints - self:getAttributeCost(attribute.type, attrLevel))
	end

	self:enforceAttributePoints(attrExtraPoints, specOptions.cheat)
end

---@private
function CharacterModule:enforceAttributePoints(attrExtraPoints, cheatMode)
	local usage = self:getAttributePointsUsage(attrExtraPoints, cheatMode)

	self:setDevPoints(attrPointsType, usage.unusedPoints, usage.currentPoints)
end

-- Points needed to raise the attribute from the min level to the given level
---@private
function CharacterModule:getAttributeCost(attrType, attrLevel)
	local cost = 0

	attrType = self:getStatType(attrType)

	for level = attrLevelMin + 1, attrLevel do
		local levelCost = self:getCurveValue('player_attributeLevelToCostIncrease', level, attrType)

		if levelCost < 1 then
			levelCost = 1
		end

		cost = cost + levelCost
	end

	return cost
end

-- Skills

---@public
function CharacterModule:getSkillLevel(skillAlias)
	return self:getProficiencyLevel(skillAlias)
end

---@public
function CharacterModule:getSkillMaxLevel(skillAlias)
	return self:getProficiencyMaxLevel(skillAlias, skillLevelMaxDefault)
end

---@private
function CharacterModule:applySkills(skillsSpec, specOptions)
	for _, skill in ipairs(self.skills) do
		local playerSkillLevel = self:getSkillLevel(skill.type)
		local skillLevelMax = self:getSkillMaxLevel(skill.type)

		local skillLevel = skillsSpec[skill.alias]

		if type(skillLevel) == 'number' then
			skillLevel = self:clamp(skillLevel, skillLevelMin, skillLevelMax)
		elseif skillLevel == true then
			skillLevel = skillLevelMax
		else
			skillLevel = skillLevelMin
		end

		if skillLevel ~= playerSkillLevel and playerSkillLevel >= 0 then
			self.playerDevData:SetLevel(skill.type, skillLevel, 'Gameplay', true)
		end
	end
end

---@public
function CharacterModule:getProgressionLevel(skillAlias)
	return math.max(0, math.floor(self.playerDevData:GetCurrentLevelProficiencyExp(self:getStatType(skillAlias))))
end

---@private
function CharacterModule:applyProgression(progressionSpec)
	for skillAlias, skillExp in pairs(progressionSpec) do
		local skill = self.skillsByAlias[skillAlias]

		if skill and type(skillExp) == 'number' then
			local playerSkillExp = self:getProgressionLevel(skill.type)

			-- The experience can only be added
			if skillExp > playerSkillExp and not self.playerDevData:IsProficiencyMaxLvl(skill.type) then
				self.playerDevData:AddExperience(math.floor(skillExp - playerSkillExp), skill.type, 'Gameplay', true)
			end
		end
	end
end

-- Relic (Phantom Liberty)

---@public
function CharacterModule:isRelicAvailable()
	local success, result = pcall(function()
		return IsEP1()
	end)

	return success and result == true
end

---@public
function CharacterModule:getRelicPoints()
	return math.floor(self.playerDevData:GetDevPoints(relicPointsType))
end

-- Relic points earned from the Espionage proficiency
---@public
function CharacterModule:getRelicEarnedPoints()
	return math.max(0, self:getProficiencyLevel('Espionage') - 1)
end

---@private
function CharacterModule:applyRelicPoints(relicPoints, specOptions)
	if type(relicPoints) ~= 'number' then
		return
	end

	if not specOptions.cheat and not self:isRelicAvailable() then
		return
	end

	local relicLevel = self:clamp(relicPoints + 1, 1, self:getProficiencyMaxLevel('Espionage', relicLevelMaxDefault))

	if relicLevel ~= self:getProficiencyLevel('Espionage') then
		self.playerDevData:SetLevel('Espionage', relicLevel, 'Gameplay', true)
	end
end

---@public
function CharacterModule:getRelicPointsUsage(cheatMode)
	local usage = {}

	usage.earnedPoints = self:getRelicEarnedPoints()
	usage.usedPoints = 0

	for _, perk in ipairs(self.perks) do
		if perk.relic then
			usage.usedPoints = usage.usedPoints + self:getPerkLevel(perk.alias) * (perk.cost or 1)
		end
	end

	usage.currentPoints = self:getRelicPoints()
	usage.totalPoints = usage.earnedPoints

	if cheatMode then
		usage.totalPoints = math.max(usage.totalPoints, usage.usedPoints)
	end

	usage.unusedPoints = math.max(0, usage.totalPoints - usage.usedPoints)

	return usage
end

---@private
function CharacterModule:enforceRelicPoints(cheatMode)
	local usage = self:getRelicPointsUsage(cheatMode)

	self:setDevPoints(relicPointsType, usage.unusedPoints, usage.currentPoints)
end

-- Perks

---@public
function CharacterModule:getPerkLevel(perkAlias)
	local perk = self.perksByAlias[perkAlias]

	if not perk then
		return 0
	end

	local perkLevel = self.playerDevData:IsNewPerkBought(perk.type)

	if not perkLevel or perkLevel < 0 then
		return 0
	end

	return math.floor(perkLevel)
end

---@public
function CharacterModule:getPerkPoints()
	return math.floor(self.playerDevData:GetDevPoints(perkPointsType))
end

---@public
function CharacterModule:getPerkExtraPoints()
	return self:getPerkPointsUsage().extraPoints
end

---@public
function CharacterModule:getPerkPointsUsage(extraPoints, cheatMode)
	local usage = {}

	-- Perk points earned from leveling up the character
	usage.levelPoints = 0

	for level = playerLevelMin + 1, self:getLevel() do
		usage.levelPoints = usage.levelPoints + self:getDevPointsForLevel(level, perkPointsType)
	end

	-- Perk points earned from leveling up the skills
	usage.skillPoints = 0

	for _, skill in ipairs(self.skills) do
		local skillPerkPoints = self:getSkillPerkPoints(skill)

		for level = skillLevelMin + 1, self:getSkillLevel(skill.type) do
			usage.skillPoints = usage.skillPoints + (skillPerkPoints[level] or 0)
		end
	end

	-- All perk points earned from leveling up
	usage.earnedPoints = usage.levelPoints + usage.skillPoints

	-- Perk points spent on perks
	usage.usedPoints = 0

	for _, perk in ipairs(self.perks) do
		if not perk.relic then
			usage.usedPoints = usage.usedPoints + self:getPerkLevel(perk.alias)
		end
	end

	-- Available perk points at the moment (might be invalid)
	usage.currentPoints = self:getPerkPoints()

	-- Extra perk points earned from Perk Shards and rewards
	if extraPoints then
		usage.extraPoints = math.max(0, extraPoints)
	else
		usage.extraPoints = math.max(0, usage.usedPoints + usage.currentPoints - usage.earnedPoints)
	end

	usage.totalPoints = usage.earnedPoints + usage.extraPoints

	-- Available perk points
	usage.unusedPoints = math.max(0, usage.totalPoints - usage.usedPoints)

	return usage
end

---@private
function CharacterModule:applyPerks(perkSpecs, specOptions, perkExtraPoints, mergePerks)
	local cheatMode = specOptions.cheat

	-- Resolve the target perk levels

	local targetLevels = {}
	local currentLevels = {}

	for _, perk in ipairs(self.perks) do
		local playerPerkLevel = self:getPerkLevel(perk.alias)
		local perkLevel = perkSpecs[perk.alias]
		local perkGroupSpec = perkSpecs[perk.attr]

		if perkLevel == nil then
			if type(perkGroupSpec) == 'table' then
				perkLevel = perkGroupSpec[perk.alias]
			elseif perkGroupSpec == true then
				-- All perks of the attribute at max level
				perkLevel = true
			end
		end

		if type(perkLevel) == 'number' then
			perkLevel = self:clamp(perkLevel, 0, perk.max)
		elseif perkLevel == true then
			perkLevel = perk.max
		elseif mergePerks then
			perkLevel = playerPerkLevel
		else
			perkLevel = 0
		end

		currentLevels[perk.type] = playerPerkLevel
		targetLevels[perk.type] = perkLevel
	end

	-- Validate the perk tree

	if not cheatMode then
		self:validatePerkRequirements(targetLevels)

		local perkPoints = self:getPerkPointsUsage(perkExtraPoints).totalPoints
		local relicPoints = self:isRelicAvailable() and self:getRelicEarnedPoints() or 0

		for _, perk in ipairs(self.perksOrdered) do
			local perkLevel = targetLevels[perk.type]

			if perkLevel > 0 then
				local perkCost = perk.cost or 1

				if perk.relic then
					perkLevel = math.min(perkLevel, math.floor(relicPoints / perkCost))
					relicPoints = relicPoints - perkLevel * perkCost
				else
					perkLevel = math.min(perkLevel, perkPoints)
					perkPoints = perkPoints - perkLevel * perkCost
				end

				targetLevels[perk.type] = perkLevel
			end
		end

		-- Some perks could lose their requirements after the points limit
		self:validatePerkRequirements(targetLevels)
	end

	-- Remove perks starting from the end of the tree

	local perksChanged = false

	for i = #self.perksOrdered, 1, -1 do
		local perk = self.perksOrdered[i]
		local perkLevel = currentLevels[perk.type]

		while perkLevel > targetLevels[perk.type] do
			local success = self.playerDevData:ForceSellNewPerk(perk.type)

			if not success then
				break
			end

			self:notifyPerkSold(perk.type, perkLevel)

			perkLevel = perkLevel - 1
			perksChanged = true
		end
	end

	-- Add perks starting from the root of the tree

	for _, perk in ipairs(self.perksOrdered) do
		local perkLevel = self:getPerkLevel(perk.alias)
		local targetLevel = targetLevels[perk.type]

		if targetLevel > perkLevel then
			if not self.playerDevData:IsNewPerkUnlocked(perk.type) then
				self.playerDevData:UnlockNewPerk(perk.type)
			end

			-- Forced purchase skips the max level check, so the game data is the final authority
			local maxLevel = self.playerDevData:GetNewPerkMaxLevel(perk.type)

			if maxLevel and maxLevel > 0 then
				targetLevel = math.min(targetLevel, maxLevel)
			end

			while perkLevel < targetLevel do
				local success = self.playerDevData:BuyNewPerk(perk.type, true)

				if not success then
					break
				end

				perkLevel = perkLevel + 1
				perksChanged = true
			end
		end
	end

	-- Refresh locked / unlocked state of the perks

	if perksChanged then
		self:refreshPerksAvailability()
	end
end

---@private
function CharacterModule:validatePerkRequirements(targetLevels)
	local changed = true

	while changed do
		changed = false

		for _, perk in ipairs(self.perksOrdered) do
			if targetLevels[perk.type] > 0 and not self:isPerkAvailable(perk, targetLevels) then
				targetLevels[perk.type] = 0
				changed = true
			end
		end
	end
end

---@private
function CharacterModule:isPerkAvailable(perk, perkLevels)
	-- Attribute level required by the perk tier
	if perk.req > 0 and perk.attr and self.attributesByAlias[perk.attr] then
		if self:getAttributeLevel(perk.attr) < perk.req then
			return false
		end
	end

	-- All required perks must be maxed out
	for _, reqPerkType in ipairs(perk.requires) do
		local reqPerk = self.perksByAlias[reqPerkType]

		if reqPerk then
			local reqLevel

			if perkLevels then
				reqLevel = perkLevels[reqPerk.type]
			else
				reqLevel = self:getPerkLevel(reqPerk.alias)
			end

			if (reqLevel or 0) < reqPerk.max then
				return false
			end
		end
	end

	return true
end

---@private
function CharacterModule:refreshPerksAvailability()
	-- Lock perks that are not bought and no longer available
	for _, perk in ipairs(self.perks) do
		if self:getPerkLevel(perk.alias) == 0 and not self:isPerkAvailable(perk) then
			if self.playerDevData:IsNewPerkUnlocked(perk.type) then
				self.playerDevData:LockNewPerk(perk.type)
			end
		end
	end

	-- Unlock perks that became available (same as when opening the perks screen)
	for _, attributeData in pairs(perkAttributeData) do
		self.playerDevData:UnlockFreeNewPerks(attributeData)
	end
end

---@private
function CharacterModule:notifyPerkSold(perkType, perkLevelSold)
	pcall(function()
		local soldEvent = NewPerkSoldEvent.new()
		soldEvent.perkType = perkType
		soldEvent.perkLevelSold = perkLevelSold

		self.player:QueueEvent(soldEvent)
		Game.GetUISystem():QueueEvent(soldEvent)
	end)
end

---@private
function CharacterModule:enforcePerkPoints(perkExtraPoints, cheatMode)
	local usage = self:getPerkPointsUsage(perkExtraPoints, cheatMode)

	self:setDevPoints(perkPointsType, usage.unusedPoints, usage.currentPoints)
end

-- Orders the perks so that the required perks always come first
---@private
function CharacterModule:sortPerksByRequirements(perks)
	local perksByType = {}
	local depths = {}

	for _, perk in ipairs(perks) do
		perksByType[perk.type] = perk
	end

	local function depthOf(perk, guard)
		if depths[perk.type] then
			return depths[perk.type]
		end

		if guard > 16 then
			return 0
		end

		local depth = 0

		for _, reqPerkType in ipairs(perk.requires) do
			local reqPerk = perksByType[reqPerkType]

			if reqPerk then
				depth = math.max(depth, depthOf(reqPerk, guard + 1) + 1)
			end
		end

		depths[perk.type] = depth

		return depth
	end

	local ordered = {}

	for index, perk in ipairs(perks) do
		table.insert(ordered, { perk = perk, depth = depthOf(perk, 0), index = index })
	end

	table.sort(ordered, function(a, b)
		if a.depth ~= b.depth then
			return a.depth < b.depth
		end

		return a.index < b.index
	end)

	for i, entry in ipairs(ordered) do
		ordered[i] = entry.perk
	end

	return ordered
end

-- Perk points granted by the skill passive bonuses indexed by skill level
---@private
function CharacterModule:getSkillPerkPoints(skill)
	if not self.skillPerkPoints then
		self.skillPerkPoints = {}
	end

	if self.skillPerkPoints[skill.type] then
		return self.skillPerkPoints[skill.type]
	end

	local perkPoints

	local success = pcall(function()
		local skillRecord = TweakDB:GetRecord('Proficiencies.' .. skill.type)

		if not skillRecord then
			return
		end

		local points = {}
		local bonusCount = skillRecord:GetPassiveBonusesCount()

		for bonusIndex = 0, bonusCount - 1 do
			local bonusRecord = skillRecord:GetPassiveBonusesItem(bonusIndex)

			if bonusRecord then
				local effectorRecord = bonusRecord:EffectorToTrigger()

				if effectorRecord and effectorRecord:IsA('gamedataAddDevelopmentPointEffector_Record') then
					if effectorRecord:PointsType() == perkPointsType then
						-- The bonus with index N is granted when reaching the level N + 1
						local level = bonusIndex + 1
						points[level] = (points[level] or 0) + effectorRecord:AmountOfPoints()
					end
				end
			end
		end

		if bonusCount > 0 then
			perkPoints = points
		end
	end)

	if not success or not perkPoints then
		perkPoints = skill.perkPoints or {}
	end

	self.skillPerkPoints[skill.type] = perkPoints

	return perkPoints
end

-- Replicates PlayerDevelopmentData.GetDevPointsForLevel() for the player level
---@private
function CharacterModule:getDevPointsForLevel(level, devPointsType)
	if devPointsType == relicPointsType then
		return 0
	end

	if devPointsType == attrPointsType and level % 2 == 0 then
		return 1
	end

	return math.max(0, self:getCurveValue('player_levelToXP', level, 'perk_point_award_from_level'))
end

---@private
function CharacterModule:getCurveValue(curveSetName, input, columnName)
	local success, result = pcall(function()
		return self.statsDataSystem:GetValueFromCurve(curveSetName, input, columnName)
	end)

	if success and type(result) == 'number' then
		return math.floor(result)
	end

	return 0
end

---@private
function CharacterModule:setDevPoints(devPointsType, targetPoints, currentPoints)
	if currentPoints == nil then
		currentPoints = math.floor(self.playerDevData:GetDevPoints(devPointsType))
	end

	if targetPoints ~= currentPoints then
		self.playerDevData:AddDevelopmentPoints(targetPoints - currentPoints, devPointsType)
	end
end

-- Helpers

---@private
function CharacterModule:getProficiencyLevel(alias)
	local level = self.playerDevData:GetProficiencyLevel(self:getStatType(alias))

	if not level then
		return -1
	end

	return math.floor(level)
end

---@private
function CharacterModule:getProficiencyMaxLevel(alias, default)
	local success, result = pcall(function()
		return self.playerDevData:GetProficiencyAbsoluteMaxLevel(self:getStatType(alias))
	end)

	if success and type(result) == 'number' and result > 0 then
		return math.floor(result)
	end

	return default
end

---@private
function CharacterModule:getStatType(alias)
	return self.aliases[alias] or alias
end

---@public
function CharacterModule:getStatValue(statAlias)
	return math.floor(self.statsSystem:GetStatValue(self.playerId, self:getStatType(statAlias)))
end

---@private
function CharacterModule:clamp(value, min, max)
	return math.max(min, math.min(max, math.floor(value)))
end

---@private
function CharacterModule:collectExperience(parent, specOptions)
	local data = {}
	local count = 0

	for _, node in ipairs(parent.children) do

		if node.children then
			local children = self:collectExperience(node, specOptions)
			if children ~= nil then
				data[node.name] = children
				count = count + 1
			end

		elseif node.name then
			if parent.scope == 'Perks' then
				local perkLevel = self:getPerkLevel(node.name)
				if perkLevel > 0 or specOptions.allPerks then
					data[node.name] = perkLevel
					count = count + 1
				end

			elseif parent.scope == 'Skills' then
				data[node.name] = self:getSkillLevel(node.name)
				count = count + 1

			elseif parent.scope == 'Progression' then
				local expLevel = self:getProgressionLevel(node.name)
				if expLevel > 0 then
					data[node.name] = expLevel
					count = count + 1
				end

			elseif node.scope == 'Level' then
				data[node.name] = self:getProficiencyLevel(node.name)
				count = count + 1

			elseif node.scope == 'PerkShards' then
				local extraPoints = self:getPerkExtraPoints()
				if extraPoints > 0 then
					data[node.name] = extraPoints
					count = count + 1
				end

			elseif node.scope == 'AttributeShards' then
				local extraPoints = self:getAttributeExtraPoints()
				if extraPoints > 0 then
					data[node.name] = extraPoints
					count = count + 1
				end

			elseif node.scope == 'RelicPoints' then
				local relicPoints = self:getRelicEarnedPoints()
				if relicPoints > 0 then
					data[node.name] = relicPoints
					count = count + 1
				end

			else
				data[node.name] = self:getStatValue(node.name)
				count = count + 1
			end
		end
	end

	if count == 0 then
		return nil
	end

	return data
end

return CharacterModule

local mod = ...
local TweakDb = mod.require('mod/helpers/TweakDb')

local TransportModule = {}
TransportModule.__index = TransportModule

function TransportModule:new()
	local this = { tweakDb = TweakDb:new() }

	setmetatable(this, self)

	return this
end

function TransportModule:prepare()
	self.vehicleSystem = Game.GetVehicleSystem()
end

function TransportModule:release()
	self.vehicleSystem = nil
end

function TransportModule:fillSpec(specData, specOptions)
	if specOptions.vehicles then
		local vehicleSpecs = self:getVehicles()

		if vehicleSpecs then
			specData.Vehicles = vehicleSpecs
		end
	end
end

function TransportModule:applySpec(specData)
	if specData.Vehicles and #specData.Vehicles > 0 then
		self:unlockVehicles(specData.Vehicles)
	end
end

function TransportModule:getVehicles()
	self.tweakDb:load('mod/data/tweakdb-meta')

	local vehicleSpecs = {}
	local vehicles = self.vehicleSystem:GetPlayerUnlockedVehicles()

	for _, vehicle in ipairs(vehicles or {}) do
		local vehicleMeta = self.tweakDb:resolve(vehicle.recordID)
		local vehicleSpec = {}

		if vehicleMeta then
			vehicleSpec[1] = TweakDb.toVehicleAlias(vehicleMeta.id)
			vehicleSpec._comment = self.tweakDb:describe(vehicleMeta)
			vehicleSpec._order = self.tweakDb:order(vehicleMeta)
		else
			-- Vehicles added after patch 1.6 are not in the bundled database
			local vehicleId = self:getVehicleRecordName(vehicle.recordID)

			if vehicleId then
				vehicleSpec[1] = vehicleId
				vehicleSpec._comment = self:getVehicleDisplayName(vehicle.recordID) or '???'
				vehicleSpec._order = self.tweakDb:orderLast() .. '|' .. vehicleId
			end
		end

		if vehicleSpec[1] then
			table.insert(vehicleSpecs, vehicleSpec)
		end
	end

	self.tweakDb:unload()

	if #vehicleSpecs == 0 then
		return nil
	end

	self.tweakDb:sort(vehicleSpecs)

	return vehicleSpecs
end

function TransportModule:unlockVehicle(vehicle)
	local vehicleType = TweakDb.toVehicleType(vehicle)

	self.vehicleSystem:EnablePlayerVehicle(vehicleType, true, false)
end

function TransportModule:unlockVehicles(vehicles)
	for _, vehicle in ipairs(vehicles) do
		self:unlockVehicle(vehicle)
	end
end

function TransportModule:isVehicleUnlocked(vehicle)
	local tweakId = TweakDb.toVehicleTweakId(vehicle)

	local success, unlocked = pcall(function()
		return self.vehicleSystem:IsVehiclePlayerUnlocked(tweakId)
	end)

	if success and type(unlocked) == 'boolean' then
		return unlocked
	end

	local vehicles = self.vehicleSystem:GetPlayerUnlockedVehicles()

	for _, unlockedVehicle in ipairs(vehicles or {}) do
		if tweakId == unlockedVehicle.recordID then
			return true
		end
	end

	return false
end

-- Resolves the record name (eg. "Vehicle.v_sport1_quadra_turbo_r_player") of a vehicle unknown to the database
function TransportModule:getVehicleRecordName(recordID)
	local name = recordID.value

	-- Unresolved names are returned in the debug format (<TDBID:XXXXXXXX:XX>),
	-- which is also supported when loading the spec
	if type(name) == 'string' and name ~= '' then
		return name
	end

	return nil
end

function TransportModule:getVehicleDisplayName(recordID)
	local displayName

	pcall(function()
		local record = TweakDB:GetRecord(recordID)

		if record then
			displayName = Game.GetLocalizedTextByKey(record:DisplayName())
		end
	end)

	if displayName == '' then
		return nil
	end

	return displayName
end

function TransportModule:isVehicleUnlockable(vehicleId)
	return (vehicleId:find('_player$')) and true or false
end

return TransportModule
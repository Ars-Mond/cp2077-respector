local mod = ...
local TweakDb = mod.require('mod/helpers/TweakDb')

-- Spawns a vehicle in front of the player
return function(vehicleTweakId, spawnDistance, unlockDoors)
	vehicleTweakId = TweakDb.toVehicleTweakId(vehicleTweakId)

	if spawnDistance == nil then
		spawnDistance = 7
	end

	if unlockDoors == nil then
		unlockDoors = true
	end

	local player = Game.GetPlayer()
	local playerPosition = player:GetWorldPosition()
	local forwardVector = player:GetWorldForward()

	local spawnPosition = Vector4.new(
		playerPosition.x + forwardVector.x * spawnDistance,
		playerPosition.y + forwardVector.y * spawnDistance,
		playerPosition.z + forwardVector.z,
		1.0
	)

	local spawnTransform = WorldTransform.new()
	spawnTransform:SetPosition(spawnPosition)
	spawnTransform:SetOrientation(player:GetWorldOrientation())

	-- The entity spawner provided by Cyber Engine Tweaks
	local spawned, vehicleEntityId = pcall(function()
		return exEntitySpawner.SpawnRecord(vehicleTweakId, spawnTransform)
	end)

	if not spawned or not vehicleEntityId or vehicleEntityId.hash == 0 then
		-- Fallback to the game spawner (can't track the spawned entity)
		pcall(function()
			Game.GetPreventionSpawnSystem():RequestUnitSpawn(vehicleTweakId, spawnTransform)
		end)

		return
	end

	if unlockDoors then
		local attempts = 0

		mod.every(0.5, function(timer)
			local vehicleHandle = Game.FindEntityByID(vehicleEntityId)

			attempts = attempts + 1

			if vehicleHandle then
				pcall(function()
					vehicleHandle:GetVehiclePS():UnlockAllVehDoors()
				end)

				mod.halt(timer.id)
			elseif attempts > 20 then
				mod.halt(timer.id)
			end
		end)
	end
end

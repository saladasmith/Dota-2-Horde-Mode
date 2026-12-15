
require('internal/util')
require('maplogic/init')
require('gamemode')
require('precache')



local PrecacheList = {}
_G.AddToPrecache = function (typeName, resource)
	--print("AddToPrecache", typeName, resource)
	table.insert(PrecacheList, {typeName, resource})
end

require('libraries/wearable')

function Precache( context )
	print("Precaching cosmetic content...")

	for _, resource in pairs(PrecacheList) do
		-- print("Precaching", resource[1], resource[2])
		PrecacheResource(resource[1], resource[2], context)
	end

	print( "Precaching Horde assets..." )

	--
	---------------------- Items ----------------------
	for _,Item in pairs( g_ItemPrecache ) do
		PrecacheItemByNameSync( Item, context )
	end
	print( "Items precached" )
	-----------------------------------------------------

	--[[
	----------------------- Units -----------------------
	for _,Unit in pairs( g_UnitPrecache ) do
		PrecacheUnitByNameSync( Unit, context, -1 )
	end
	print( "Units precached" )]]
	-----------------------------------------------------

	--[[]]
	---------------------- Models -----------------------
	for _,Model in pairs( g_ModelPrecache ) do
		PrecacheResource( "model", Model, context )
	end

	for _,Model in pairs( g_CosmeticModels ) do
		PrecacheResource( "model", Model, context )
	end

	print( "Models precached" )
	-----------------------------------------------------

	
	--------------------- Particles ---------------------
	for _,Particle in pairs( g_ParticlePrecache ) do
		PrecacheResource( "particle", Particle, context )
	end
	print( "Particles precached" )
	-----------------------------------------------------

	PrecacheUnitByNameSync( "npc_dota_creature_helpful_precacher", context, -1 )
	
	------------------ Particle Folders ------------------
	for _,ParticleFolder in pairs( g_ParticleFolderPrecache ) do
		PrecacheResource( "particle_folder", ParticleFolder, context )
	end
	print( "Particle folders precached" )
	-----------------------------------------------------

	----------------------- Bosses -----------------------
	for _,Boss in pairs( g_BossPrecache ) do
		PrecacheUnitByNameSync( Boss, context, -1 )
	end
	print( "Bosses precached" )
	-----------------------------------------------------


	---------------------- Sounds -----------------------
	for _,Sound in pairs( g_SoundPrecache ) do
		PrecacheResource( "soundfile", Sound, context )
	end
	print( "Sounds precached" )
	-----------------------------------------------------
end

-- Create the game mode when we activate
function Activate()
	--print( "Linking modifiers..." )
	

	GameRules.GameMode = GameMode()
	GameRules.GameMode:InitGameMode()
end



require("tower_buff") -- v7.1

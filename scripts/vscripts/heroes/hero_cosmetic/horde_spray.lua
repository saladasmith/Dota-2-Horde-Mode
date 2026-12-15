horde_spray = class({})

------------------------------------------------------------------------------------------

function horde_spray:Precache( context )
	PrecacheResource("particle", "particles/sprays/spray_placement.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/spray_ayaya.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/pepe_ez.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/pepehands_pepe.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/spray_anya.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/spray_aqua_tears.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/spray_ayaya.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/spray_bing_chilling.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/sprays/spray_clown_pepe.vpcf", context)
end

------------------------------------------------------------------------------------------

function horde_spray:Spawn()
	if IsClient() then return end
	self:SetLevel(1)
	self.nSprayFX = nil
end

------------------------------------------------------------------------------------------

function horde_spray:IsStealable()
	return false
end

------------------------------------------------------------------------------------------

function horde_spray:IsCosmetic(hEntity)
	return true
end

------------------------------------------------------------------------------------------

function horde_spray:OnSpellStart()
	local hCaster = self:GetCaster()
	local nPlayerID = hCaster:GetPlayerOwnerID()
	local vPosition = hCaster:GetAbsOrigin() + hCaster:GetForwardVector() * 350 - hCaster:GetRightVector() * 35

	if self.nSprayFX then
		ParticleManager:DestroyParticle(self.nSprayFX, true)
		ParticleManager:ReleaseParticleIndex(self.nSprayFX)
		self.nSprayFX = nil
	end
	
	local nSprayFX = ParticleManager:CreateParticle(CosmeticContent:GetSprayParticleForPlayer(nPlayerID), PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nSprayFX, 0, vPosition )
	ParticleManager:SetParticleControl(nSprayFX, 1, Vector( 196, 0, 0 ) )
	self.nSprayFX = nSprayFX

	local nSmokeFX = ParticleManager:CreateParticle("particles/sprays/spray_placement.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nSmokeFX, 0, vPosition + Vector(0, 0, 10))
	ParticleManager:ReleaseParticleIndex(nSmokeFX)

	EmitSoundOnLocationWithCaster(vPosition, "Spraywheel.Paint", hCaster)
	--EmitSoundOnLocationWithCaster(vPosition, CosmeticContent:GetSpraySoundForPlayer(nPlayerID), hCaster)

	local hSoundThinker = CreateModifierThinker(hCaster, self, "", {duration = 5}, vPosition, hCaster:GetTeam(), false)
	--hSoundThinker:EmitSound(CosmeticContent:GetSpraySoundForPlayer(nPlayerID)) -- works with vo switch
	hSoundThinker:EmitSound("HordeSpray.Ayaya")
end

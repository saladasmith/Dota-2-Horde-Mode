LinkLuaModifier( "modifier_tiny_boss_meteor_rain", 			"bosses/tiny/tiny_boss_meteor_rain", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_tiny_boss_meteor_rain_thinker", 	"bosses/tiny/tiny_boss_meteor_rain", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------

tiny_boss_meteor_rain = class({})

--------------------------------------------------------------------------------

function tiny_boss_meteor_rain:Precache( context )
	PrecacheResource( "particle", "particles/abilities/bosses/meteor_storm_aoe.vpcf", context )
	PrecacheResource( "particle", "particles/abilities/bosses/meteor_storm_spell.vpcf", context )
end

--------------------------------------------------------------------------------

function tiny_boss_meteor_rain:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("meteor_duration")

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/items/lifestealer/ls_ti10_immortal/ls_ti10_immortal_infest_gold_shockwave.vpcf", PATTACH_ABSORIGIN, hCaster))

	hCaster:AddNewModifier(hCaster, self, "modifier_tiny_boss_meteor_rain", {duration = flDuration})
	EmitSoundOn("MeteorStorm.Cast", hCaster)
	EmitSoundOn("MeteorStorm.CastLayer", hCaster)
end

-----------------------------------------------------------------------------

modifier_tiny_boss_meteor_rain = class({})

function modifier_tiny_boss_meteor_rain:IsPurgable()		return false end
function modifier_tiny_boss_meteor_rain:IsPurgeException()	return false end
function modifier_tiny_boss_meteor_rain:RemoveOnDeath()		return true end
-----------------------------------------------------------------------------

function modifier_tiny_boss_meteor_rain:OnCreated(kv)
	local hAbility = self:GetAbility()
	local flInterval = hAbility:GetSpecialValueFor("meteor_interval")
	self.nMaxDistance = hAbility:GetSpecialValueFor("meteor_max_distance")

	if IsServer() then
		EmitSoundOn("Hero_Tiny.TreeChannel", self:GetParent())

		self:OnIntervalThink()
		self:StartIntervalThink(flInterval)
	end
end

-----------------------------------------------------------------------------

function modifier_tiny_boss_meteor_rain:OnDestroy()
	if IsServer() then
		StopSoundOn('Hero_Tiny.TreeChannel', self:GetParent())
	end
end

-----------------------------------------------------------------------------

function modifier_tiny_boss_meteor_rain:OnIntervalThink()
	local hCaster = self:GetCaster()
	local nMaxAttempts = 10
	local nAttempts = 0
	local vPos = nil

	repeat
		vPos = hCaster:GetOrigin() + RandomVector( RandomInt( 50, self.nMaxDistance ) )

		vPos.z = GetGroundPosition(vPos, nil).z

		local hThinkersNearby = Entities:FindAllByClassnameWithin( "npc_dota_thinker", vPos, 550 )
		local hOverlappingThinkers = {}

		for _, hThinker in pairs( hThinkersNearby ) do
			if ( hThinker:HasModifier( "modifier_tiny_boss_meteor_rain_thinker" ) ) then
				table.insert( hOverlappingThinkers, hThinker )
			end
		end
		nAttempts = nAttempts + 1
		if nAttempts >= nMaxAttempts then
			break
		end
	until ( #hOverlappingThinkers == 0 )

	CreateModifierThinker(hCaster, self:GetAbility(), "modifier_tiny_boss_meteor_rain_thinker", {}, vPos, hCaster:GetTeamNumber(), false)
end

-----------------------------------------------------------------------------

modifier_tiny_boss_meteor_rain_thinker = class({})
-----------------------------------------------------------------------------

function modifier_tiny_boss_meteor_rain_thinker:OnCreated( kv )
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		self.flDelay = hAbility:GetSpecialValueFor("meteor_delay")
		self.flLandTime = hAbility:GetSpecialValueFor("land_time")
		self.nRadius = hAbility:GetSpecialValueFor("meteor_radius")
		self.nDamage = hAbility:GetSpecialValueFor("meteor_damage")
		self.flStunDuration = hAbility:GetSpecialValueFor("stun_duration")
		self.nBuildingMulitplier = hAbility:GetSpecialValueFor("building_damage")

		self:StartIntervalThink( self.flDelay )

		local nMeteorFX = ParticleManager:CreateParticle("particles/abilities/bosses/meteor_storm_aoe.vpcf", PATTACH_WORLDORIGIN, nil)
		ParticleManager:SetParticleControl(nMeteorFX, 0, hParent:GetAbsOrigin())
		ParticleManager:SetParticleControl(nMeteorFX, 1, Vector(self.nRadius, self.nRadius, self.nRadius))
		ParticleManager:ReleaseParticleIndex(nMeteorFX)

		EmitSoundOn("DOTA_Item.MeteorHammer.Channel", hParent)
	end
end

-----------------------------------------------------------------------------

function modifier_tiny_boss_meteor_rain_thinker:OnIntervalThink()
	if IsServer() then
		local hCaster = self:GetCaster()
		local hParent = self:GetParent()
		local vPosition = hParent:GetAbsOrigin()

		StopSoundOn("DOTA_Item.MeteorHammer.Channel", hParent)

		local nLandFX = ParticleManager:CreateParticle("particles/abilities/bosses/meteor_storm_spell.vpcf", PATTACH_WORLDORIGIN, hCaster)
		ParticleManager:SetParticleControl(nLandFX, 0, vPosition + Vector(0,0,1000))
		ParticleManager:SetParticleControl(nLandFX, 1, vPosition)
		ParticleManager:SetParticleControl(nLandFX, 2, Vector(self.flLandTime, self.flLandTime, self.flLandTime))
		ParticleManager:ReleaseParticleIndex(nLandFX)

		Timers:CreateTimer(self.flLandTime, function() if self and not self:IsNull() then self:DropMeteor(vPosition) end end)

		self:StartIntervalThink(-1)

	end
end

-----------------------------------------------------------------------------

function modifier_tiny_boss_meteor_rain_thinker:DropMeteor(vPosition)
	if not self or self:IsNull() or not self:GetAbility() then return end
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	local hDamageTable = {
		attacker = hCaster,
		damage_type = hAbility:GetAbilityDamageType(),
		ability = hAbility
	}

	EmitSoundOn("MeteorStorm.Impact", hParent)
	GridNav:DestroyTreesAroundPoint(vPosition, self.nRadius, true)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vPosition, nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_BUILDING, 0, FIND_ANY_ORDER, false)
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, hAbility, "modifier_stunned", {duration = self.flStunDuration * (1 - hEnemy:GetStatusResistance())})

		hDamageTable.victim = hEnemy

		if hEnemy:IsBuilding() then
			hDamageTable.damage = self.nDamage * self.nBuildingMulitplier / 100
		else
			hDamageTable.damage = self.nDamage
		end

		ApplyDamage(hDamageTable)
	end

	UTIL_Remove(hParent)
end

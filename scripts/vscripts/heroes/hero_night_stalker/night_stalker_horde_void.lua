night_stalker_horde_void = class({})
LinkLuaModifier("modifier_night_stalker_horde_void", "heroes/hero_night_stalker/night_stalker_horde_void", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function night_stalker_horde_void:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_night_stalker/nightstalker_void.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_night_stalker/nightstalker_void_hit.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/nightstalker/nightstalker_black_nihility/nightstalker_black_nihility_void_hit.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/nightstalker/nightstalker_black_nihility/nightstalker_black_nihility_void.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function night_stalker_horde_void:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.Spear_Projectiles = {}
		self.pHit = "particles/units/heroes/hero_night_stalker/nightstalker_void_hit.vpcf"
		self.pEffect = "particles/units/heroes/hero_night_stalker/nightstalker_void.vpcf"
		self.pSound = "Hero_Nightstalker.Void"
	end
end

-------------------------------------------------------------------------------------------------------------------------

function night_stalker_horde_void:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function night_stalker_horde_void:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pHit = sIconToEffectPath[CustomEffects.texture][1]
		self.pEffect = sIconToEffectPath[CustomEffects.texture][2]
		self.pSound = sIconToEffectPath[CustomEffects.texture][3]
	end
end

--------------------------------------------------------------------------------

function night_stalker_horde_void:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_OPTIONAL_POINT + DOTA_ABILITY_BEHAVIOR_AOE
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function night_stalker_horde_void:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function night_stalker_horde_void:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vPosition = self:GetCursorPosition() 

	local nDamage = self:GetSpecialValueFor("damage")
	local nRadius = self:GetSpecialValueFor("radius")
	local flStunDuration = self:GetSpecialValueFor("ministun")

	local bIsEmpowered = not GameRules:IsDaytime() or hCaster:HasModifier("modifier_night_stalker_void_zone")
	local flDuration = bIsEmpowered and self:GetSpecialValueFor("duration_night") or self:GetSpecialValueFor("duration_day")

	local hDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}
	
	if hTarget and hTarget:TriggerSpellAbsorb(self) then
		return
	end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vPosition, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)

		hEnemy:AddNewModifier(hCaster, self, "modifier_night_stalker_horde_void", {duration = flDuration * (1 - hEnemy:GetStatusResistance()), pEffect = self.pEffect})

		if bIsEmpowered then
			hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flStunDuration * (1 - hEnemy:GetStatusResistance())})
		end

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(self.pHit, PATTACH_ABSORIGIN, hEnemy))
		EmitSoundOn(self.pSound, hEnemy)
	end

	--[[if self:GetSpecialValueFor("shard_zone_duration") > 0 then
		CreateModifierThinker(hCaster, self, "modifier_night_stalker_void_zone_thinker", {duration = self:GetSpecialValueFor("shard_zone_duration")}, vPosition, hCaster:GetTeamNumber(), false)
		EmitSoundOnLocationWithCaster(vPosition, self.pSound, hCaster)
	end]]
end

--------------------------------------------------------------------------------

modifier_night_stalker_horde_void = class({})

--------------------------------------------------------------------------------

function modifier_night_stalker_horde_void:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nMoveSlow = hAbility:GetSpecialValueFor("movespeed_slow")
	self.nAttackSlow = hAbility:GetSpecialValueFor("attackspeed_slow")

	if IsServer() then
		local nVoidFX = ParticleManager:CreateParticle(kv.pEffect, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(nVoidFX, false, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------

function modifier_night_stalker_horde_void:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_night_stalker_horde_void:GetModifierMoveSpeedBonus_Percentage(params)
	return self.nMoveSlow
end

--------------------------------------------------------------------------------

function modifier_night_stalker_horde_void:GetModifierAttackSpeedBonus_Constant(params)
	return self.nAttackSlow
end
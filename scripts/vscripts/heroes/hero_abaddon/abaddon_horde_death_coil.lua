LinkLuaModifier("modifier_abaddon_horde_death_coil", 						"heroes/hero_abaddon/abaddon_horde_death_coil", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_abaddon_horde_borrowed_time_damage_redirect", 	"heroes/hero_abaddon/abaddon_horde_death_coil", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_abaddon_horde_borrowed_time_damage_redirect_aura","heroes/hero_abaddon/abaddon_horde_death_coil", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------------------------------

abaddon_horde_death_coil = class({})

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_abaddon/abaddon_death_coil.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_abaddon/abaddon_death_coil_explosion.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_abaddon.vsndevts", context)
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:GetIntrinsicModifierName()
	return "modifier_abaddon_horde_death_coil"
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:CastFilterResultTarget(hTarget)
	return (hTarget == self:GetCaster()) and UF_FAIL_CUSTOM or hTarget:IsBuilding() and UF_FAIL_BUILDING or UF_SUCCESS
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:GetCustomCastErrorTarget(hTarget)
	if hTarget == self:GetCaster() then
		return "#dota_hud_error_cant_cast_on_self"
	end
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nRadius = self:GetSpecialValueFor("radius")
	local nSelfDamage = self:GetSpecialValueFor("self_damage")
	local nTargetDamage = self:GetSpecialValueFor("target_damage")
	local flDamage = nTargetDamage

	if hCaster:HasTalent("special_bonus_unique_abaddon_2") then
		flDamage = nTargetDamage + hCaster:GetTalentValue("special_bonus_unique_abaddon_2")
	end

	flDamage = flDamage * nSelfDamage / 100

	EmitSoundOn("Hero_Abaddon.DeathCoil.Cast", hCaster)

	ApplyDamage({
		victim = hCaster,
		attacker = hCaster,
		damage = flDamage,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NON_LETHAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL,
		ability = self
	})

	local hCoilProjectile = {
		EffectName = "particles/units/heroes/hero_abaddon/abaddon_death_coil.vpcf",
		Ability = self,
		Source = hCaster,
		bProvidesVision = false,
		Target = nil,
		iMoveSpeed = self:GetSpecialValueFor("missile_speed"),
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
	}

	local hUnits = FindUnitsInRadius(hCaster:GetTeam(), hTarget:GetOrigin(), hTarget, nRadius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hUnit in pairs(hUnits) do
		if hUnit ~= hCaster then
			hCoilProjectile.Target = hUnit
			ProjectileManager:CreateTrackingProjectile(hCoilProjectile)
		end
	end 

	if hCaster:GetName() == "npc_dota_hero_abaddon" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeAbaddon.DeathCoilCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:LaunchCoil(hTarget, bSound)
	local hCaster = self:GetCaster()

	

	if bSound then 
		EmitSoundOn("Hero_Abaddon.DeathCoil.Cast", hCaster)
	end
end

------------------------------------------------------------------------------------------

function abaddon_horde_death_coil:OnProjectileHit(hTarget, vLocation)
	if not hTarget or not hTarget:IsAlive() then
		return 0
	end
	
	local hCaster = self:GetCaster()
	local nTargetDamage = self:GetSpecialValueFor("target_damage")
	local nHeal = self:GetSpecialValueFor("heal_amount")
	local nCreepHealPct = self:GetSpecialValueFor("non_hero_heal")

	if hCaster:HasTalent("special_bonus_unique_abaddon_2") then
		nTargetDamage = nTargetDamage + hCaster:GetTalentValue("special_bonus_unique_abaddon_2")
		nHeal = nHeal + hCaster:GetTalentValue("special_bonus_unique_abaddon_2")
	end

	if hTarget:GetTeamNumber() == hCaster:GetTeamNumber() then
		if not hTarget:IsHero() and not hTarget:IsCreepHero() and not hTarget:IsConsideredHero() then
			nHeal = nHeal * nCreepHealPct / 100
		end

		hTarget:Heal(nHeal, self)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget))
	else
		if hTarget:TriggerSpellAbsorb(self) then return end

		ApplyDamage({
			victim = hTarget,
			attacker = hCaster,
			damage = nTargetDamage,
			damage_type = self:GetAbilityDamageType(),
			ability = self
		})

		--[[if hCaster:HasShard() then
			hCaster:PerformAttack(hTarget, false, true, true, false, false, false, true)
		end]]
	end

	EmitSoundOn("Hero_Abaddon.DeathCoil.Target", hTarget)
end

--------------------------------------------------------------------------------------------------------

modifier_abaddon_horde_death_coil = class({})

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_death_coil:IsHidden()		return true end
function modifier_abaddon_horde_death_coil:IsPurgable() 	return false end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_death_coil:OnCreated()
	if IsServer() then
		if not self:GetParent():HasAbility("abaddon_borrowed_time") then self:Destroy() end
	end
end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_death_coil:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST
	}
	return funcs
end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_death_coil:OnAbilityFullyCast(params)
	if params.unit == self:GetParent() and params.ability:GetName() == "abaddon_borrowed_time" and self:GetParent():HasScepter() then
		if self:GetParent():HasModifier("modifier_abaddon_borrowed_time") and self:GetParent():HasModifier("modifier_abaddon_borrowed_time_damage_redirect") then
			self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_abaddon_horde_borrowed_time_damage_redirect", {duration = -1})
		end
	end
end

--------------------------------------------------------------------------------------------------------

modifier_abaddon_horde_borrowed_time_damage_redirect = class({})

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect:IsHidden()		return true end
function modifier_abaddon_horde_borrowed_time_damage_redirect:IsPurgable() 		return false end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect:OnCreated()
	if IsServer() then
		self.radius = self:GetCaster():FindAbilityByName("abaddon_borrowed_time"):GetSpecialValueFor("redirect_range_scepter")
		self:StartIntervalThink(0.1)
	end
end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect:IsAura()						return true end
function modifier_abaddon_horde_borrowed_time_damage_redirect:IsAuraActiveOnDeath()			return false end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAuraRadius()				return self.radius end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAuraDuration()				return 0 end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAuraSearchFlags()			return 0 end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetModifierAura()				return "modifier_abaddon_horde_borrowed_time_damage_redirect_aura" end
function modifier_abaddon_horde_borrowed_time_damage_redirect:GetAuraEntityReject(hEntity) 	return hEntity == self:GetParent() end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect:OnIntervalThink()
	if not self:GetParent():HasModifier("modifier_abaddon_borrowed_time_damage_redirect") then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------------------------------

modifier_abaddon_horde_borrowed_time_damage_redirect_aura = class({})

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect_aura:IsHidden()			return true end
function modifier_abaddon_horde_borrowed_time_damage_redirect_aura:IsPurgable() 		return false end
function modifier_abaddon_horde_borrowed_time_damage_redirect_aura:GetAttributes()		return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect_aura:OnCreated()
	if IsServer() then
		local borrowed_time = self:GetCaster():FindAbilityByName("abaddon_borrowed_time")
		self.damageBuffer = 0
		self.ally_threshold_scepter = borrowed_time:GetSpecialValueFor("ally_threshold_scepter")

		self.hCoilProjectile = {
			EffectName = "particles/units/heroes/hero_abaddon/abaddon_death_coil.vpcf",
			Ability = self:GetAbility(),
			Source = self:GetCaster(),
			bProvidesVision = false,
			Target = nil,
			iMoveSpeed = self:GetAbility():GetSpecialValueFor("missile_speed"),
			bDodgeable = true,
			bReplaceExisting = false,
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
		}
	end
end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect_aura:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

------------------------------------------------------------------------------------------

function modifier_abaddon_horde_borrowed_time_damage_redirect_aura:OnTakeDamage(params)
	if not IsServer() then return end
	if params.unit == self:GetParent() then
		self.damageBuffer = self.damageBuffer + params.damage
		if self:GetParent() ~= self:GetCaster() and self.damageBuffer >= self.ally_threshold_scepter then
			self.hCoilProjectile.Target = self:GetParent()
			ProjectileManager:CreateTrackingProjectile(self.hCoilProjectile)
			self.damageBuffer = self.damageBuffer - self.ally_threshold_scepter
		end
	end
end

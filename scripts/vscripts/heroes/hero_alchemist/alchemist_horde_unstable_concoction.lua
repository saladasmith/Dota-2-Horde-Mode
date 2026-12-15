LinkLuaModifier("modifier_alchemist_horde_unstable_concoction", 		"heroes/hero_alchemist/alchemist_horde_unstable_concoction", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_alchemist_horde_unstable_concoction_debuff", 	"heroes/hero_alchemist/alchemist_horde_unstable_concoction", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------------------------------

alchemist_horde_unstable_concoction = class({})

------------------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_projectile.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_alchemist.vsndevts", context)
end

------------------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction:GetAssociatedSecondaryAbilities()
	return "alchemist_horde_unstable_concoction_throw"
end

------------------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction:GetCooldown(iLevel)
	if self:GetCaster():HasModifier("modifier_alchemist_chemical_rage") then
		return self.BaseClass.GetCooldown(self, iLevel) * (1 - self:GetSpecialValueFor("chemical_rage_cooldown_reduction_pct") / 100)
	end

	return self.BaseClass.GetCooldown(self, iLevel)
end

------------------------------------------------------------------------------------------

function alchemist_horde_unstable_concoction:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("brew_explosion")

	hCaster:AddNewModifier(hCaster, self, "modifier_alchemist_horde_unstable_concoction", {duration = flDuration})
	EmitSoundOn("Hero_Alchemist.UnstableConcoction.Fuse", hCaster)

	local hThrowAbility = hCaster:FindAbilityByName("alchemist_horde_unstable_concoction_throw")
	hThrowAbility:SetLevel(self:GetLevel())
	hCaster:SwapAbilities(self:GetAbilityName(), hThrowAbility:GetAbilityName(), false, true)

	if hCaster:GetName() == "npc_dota_hero_alchemist" then
		EmitSoundOnEntityForPlayer("HordeAlchemist.ConcoctionCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------------------------------

modifier_alchemist_horde_unstable_concoction = class({})

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:IsHidden()	return false end
function modifier_alchemist_horde_unstable_concoction:IsPurgable() 	return false end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:OnCreated()
	local hAbility = self:GetAbility()

	self.brew_time = hAbility:GetSpecialValueFor("brew_time")
	self.brew_explosion = hAbility:GetSpecialValueFor("brew_explosion")
	self.max_stun = hAbility:GetSpecialValueFor("max_stun")
	self.max_damage = hAbility:GetSpecialValueFor("max_damage")
	self.radius = hAbility:GetSpecialValueFor("radius")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("move_speed")
	self.notimesound = false

	if self:GetParent():HasTalent("special_bonus_unique_alchemist_2") then
		self.max_damage = self.max_damage + self:GetParent():GetTalentValue("special_bonus_unique_alchemist_2")
	end

	if IsServer() then
		local nBrewFX = ParticleManager:CreateParticle("particles/units/heroes/hero_alchemist/alchemist_unstableconc_bottles.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControlEnt(nBrewFX, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "alchem_wr", self:GetParent():GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nBrewFX, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "alchem_wl", self:GetParent():GetAbsOrigin(), true)
		self:AddParticle(nBrewFX, false, false, -1, false, false)

		self:StartIntervalThink(0.5)
	end
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_Alchemist.UnstableConcoction.Fuse", self:GetParent())
		self:GetCaster():SwapAbilities("alchemist_horde_unstable_concoction_throw", self:GetAbility():GetAbilityName(), false, true)
	end
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:OnIntervalThink()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	local remaining = self:GetRemainingTime() - 0.5
	local number = math.ceil(remaining)
	local decimal = 8

	if number - remaining > 0.5 then
		decimal = 1
	end

	if number <= 1 and hParent:GetName() == "npc_dota_hero_alchemist" and self.notimesound ~= true then
		self.notimesound = true
		EmitSoundOnEntityForPlayer("HordeAlchemist.ConcoctionNoTime", hParent, hParent:GetPlayerOwnerID())
	end

	if decimal == 1 and number < 0.5 then
		if hParent:GetName() == "npc_dota_hero_alchemist" then
			EmitSoundOnEntityForPlayer("HordeAlchemist.ConcoctionSelfBlow", hParent, hParent:GetPlayerOwnerID())
		end

		local hDamageTable = {
			victim = hParent,
			attacker = hParent,
			damage = self.max_damage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		}

		if not hParent:IsInvulnerable() and not hParent:IsMagicImmune() and not hParent:HasModifier("modifier_alchemist_chemical_rage_transform") then
			ApplyDamage(hDamageTable)
			hParent:AddNewModifier(hParent, hAbility, "modifier_alchemist_horde_unstable_concoction_debuff", {duration = self.max_stun * (1 - hParent:GetStatusResistance())})
		end

		EmitSoundOn("Hero_Alchemist.UnstableConcoction.Stun", hParent)
		local units = FindUnitsInRadius(hParent:GetTeam(), hParent:GetOrigin(), hParent, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _,unit in pairs(units) do
			if unit and not unit:IsNull() and IsValidEntity(unit) and unit:IsAlive() then
				hDamageTable.victim = unit
				ApplyDamage(hDamageTable)
				unit:AddNewModifier(hParent, hAbility, "modifier_alchemist_horde_unstable_concoction_debuff", {duration = self.max_stun * (1 - unit:GetStatusResistance())})
			end
		end
	else
		local nTimerFX = ParticleManager:CreateParticle("particles/units/heroes/hero_alchemist/alchemist_unstable_concoction_timer.vpcf", PATTACH_OVERHEAD_FOLLOW, hParent)
		ParticleManager:SetParticleControl(nTimerFX, 1, Vector(0, number, decimal))
		ParticleManager:SetParticleControl(nTimerFX, 2, Vector(2, 0, 0))
		ParticleManager:DestroyParticle(nTimerFX, false)
		ParticleManager:ReleaseParticleIndex(nTimerFX)
	end
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:DeclareFunctions()
	return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION, MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction:GetOverrideAnimation()
	return ACT_DOTA_ALCHEMIST_CONCOCTION
end

--------------------------------------------------------------------------------------------------------

modifier_alchemist_horde_unstable_concoction_debuff = class({})

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:IsHidden()			return false end
function modifier_alchemist_horde_unstable_concoction_debuff:IsPurgable() 		return false end
function modifier_alchemist_horde_unstable_concoction_debuff:IsPurgeException() return true end
function modifier_alchemist_horde_unstable_concoction_debuff:IsDebuff()			return true end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_OVERRIDE_ANIMATION}
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:CheckState()
	return {[MODIFIER_STATE_STUNNED] = true}
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:GetOverrideAnimation()
	return ACT_DOTA_DISABLED
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

------------------------------------------------------------------------------------------

function modifier_alchemist_horde_unstable_concoction_debuff:GetTexture()
	return "alchemist_unstable_concoction_throw"
end
LinkLuaModifier("modifier_necrolyte_horde_reapers_scythe", 			"heroes/hero_necrolyte/necrolyte_horde_reapers_scythe", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_necrolyte_horde_reapers_scythe_bonus", 	"heroes/hero_necrolyte/necrolyte_horde_reapers_scythe", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

necrolyte_horde_reapers_scythe = class({})

--------------------------------------------------------------------------------

function necrolyte_horde_reapers_scythe:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_necrolyte/necrolyte_scythe_start.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_necrolyte/necrolyte_scythe.vpcf", context)
end

--------------------------------------------------------------------------------

function necrolyte_horde_reapers_scythe:GetIntrinsicModifierName()
	return "modifier_necrolyte_horde_reapers_scythe_bonus"
end

--------------------------------------------------------------------------------

function necrolyte_horde_reapers_scythe:GetCastRange(...)
	return self.BaseClass.GetCastRange(self, ...) + self:GetCaster():GetTalentValue("special_bonus_unique_necrophos_6")
end

--------------------------------------------------------------------------------

function necrolyte_horde_reapers_scythe:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("stun_duration")

	if hTarget:TriggerSpellAbsorb(self) then return end

	hTarget:AddNewModifier(hCaster, self, "modifier_necrolyte_horde_reapers_scythe", {duration = flDuration})

	EmitSoundOn("Hero_Necrolyte.ReapersScythe.Cast", hCaster)
	EmitSoundOn("Hero_Necrolyte.ReapersScythe.Target", hTarget)

	local nScytheStartFX = ParticleManager:CreateParticle("particles/units/heroes/hero_necrolyte/necrolyte_scythe_start.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(nScytheStartFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nScytheStartFX, 1, hTarget, PATTACH_ABSORIGIN_FOLLOW, nil, hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nScytheStartFX)

	local nScytheFX = ParticleManager:CreateParticle("particles/units/heroes/hero_necrolyte/necrolyte_scythe.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
	ParticleManager:SetParticleControlEnt(nScytheFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nScytheFX)
end

--------------------------------------------------------------------------------

modifier_necrolyte_horde_reapers_scythe = class({})

function modifier_necrolyte_horde_reapers_scythe:IsPurgable() 		return false end
function modifier_necrolyte_horde_reapers_scythe:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.flDamagePerHP = hAbility:GetSpecialValueFor("damage_per_health")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.flDamagePerHP = hAbility:GetSpecialValueFor("damage_per_health")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:OnDestroy()
	if IsServer() then
		local hCaster = self:GetCaster()
		local hAbility = self:GetAbility()
		local hParent = self:GetParent()
		local nMissingHealth = hParent:GetMaxHealth() - hParent:GetHealth()

		ApplyDamage({
			victim = hParent,
			attacker = self:GetCaster(),
			damage = math.min(nMissingHealth * self.flDamagePerHP, self.nMaxDamage),
			damage_type = hAbility:GetAbilityDamageType(),
			ability = hAbility
		})

		if hParent:IsNull() or not hParent:IsAlive() then
			if hCaster:GetName() == "npc_dota_hero_necrolyte" and RollPseudoRandomPercentage(30, 0, self) then
				EmitSoundOnEntityForPlayer("HordeNecrolyte.ScytheKill", hCaster, hCaster:GetPlayerOwnerID())
			end

			local hModifier = hCaster:FindModifierByName("modifier_necrolyte_horde_reapers_scythe_bonus")
			if hModifier then
				hModifier:IncrementStackCount()
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:DeclareFunctions()
	return {MODIFIER_PROPERTY_MIN_HEALTH, MODIFIER_PROPERTY_OVERRIDE_ANIMATION}
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:CheckState()
	return {[MODIFIER_STATE_STUNNED] = true}
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:GetMinHealth()
	return 1
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:GetOverrideAnimation()
	return ACT_DOTA_DISABLED
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe:GetPriority()
	return MODIFIER_PRIORITY_HIGH
end


--------------------------------------------------------------------------------

modifier_necrolyte_horde_reapers_scythe_bonus = class({})

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe_bonus:IsPurgable() 	return false end
function modifier_necrolyte_horde_reapers_scythe_bonus:IsHidden() 		return self:GetStackCount() < 1 end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe_bonus:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nHealthPerStack = hAbility:GetSpecialValueFor("hp_per_kill")
	self.nManaPerStack = hAbility:GetSpecialValueFor("mana_per_kill")
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe_bonus:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.nHealthPerStack = hAbility:GetSpecialValueFor("hp_per_kill")
	self.nManaPerStack = hAbility:GetSpecialValueFor("mana_per_kill")
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe_bonus:DeclareFunctions()
	return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, MODIFIER_PROPERTY_MANA_REGEN_CONSTANT}
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe_bonus:GetModifierConstantHealthRegen()
	return self.nHealthPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_necrolyte_horde_reapers_scythe_bonus:GetModifierConstantManaRegen()
	return self.nManaPerStack * self:GetStackCount()
end
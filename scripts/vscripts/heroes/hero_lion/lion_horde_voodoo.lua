LinkLuaModifier("modifier_lion_horde_voodoo", "heroes/hero_lion/lion_horde_voodoo", LUA_MODIFIER_MOTION_NONE)

----------------------------------------------------------------------------------------------

lion_horde_voodoo = class({})

----------------------------------------------------------------------------------------------

function lion_horde_voodoo:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_lion/lion_spell_voodoo.vpcf", context )
end

----------------------------------------------------------------------------------------------

function lion_horde_voodoo:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

----------------------------------------------------------------------------------------------

function lion_horde_voodoo:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local iRadius = self:GetSpecialValueFor("radius")
	local flDuration = self:GetSpecialValueFor("duration")

	if hTarget:TriggerSpellAbsorb(self) then return end

	if hCaster:HasTalent("special_bonus_unique_lion_4") then
		iRadius = iRadius + hCaster:GetTalentValue("special_bonus_unique_lion_4")
	end

	local hEnemies = FindUnitsInRadius( hCaster:GetTeamNumber(), hTarget:GetOrigin(), hTarget, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_lion_horde_voodoo", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
	end

	if hCaster:GetName() == "npc_dota_hero_lion" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeLion.VoodooCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

----------------------------------------------------------------------------------------------------

if modifier_lion_horde_voodoo == nil then modifier_lion_horde_voodoo = class({}) end

----------------------------------------------------------------------------------------------------

function modifier_lion_horde_voodoo:IsPurgable()		return false end
function modifier_lion_horde_voodoo:RemoveOnDeath()		return true end

----------------------------------------------------------------------------------------------------

function modifier_lion_horde_voodoo:OnCreated( kv )
	self.movespeed = self:GetAbility():GetSpecialValueFor( "movespeed" )

	if not IsServer() then return end

	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_lion/lion_spell_voodoo.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	)

	EmitSoundOn("Hero_Lion.Voodoo", self:GetParent())

	if self:GetParent():IsIllusion() then
		self:GetParent():Kill( self:GetAbility(), self:GetCaster() )
	end
end

function modifier_lion_horde_voodoo:OnDestroy()
	if not IsServer() or not self:GetAbility() then return end

	local ability = self:GetAbility()
	local damage = ability:GetSpecialValueFor("int_damage") * self:GetCaster():GetIntellect(true) / 100

	ApplyDamage({
		attacker = self:GetCaster(),
		victim = self:GetParent(),
		damage = damage,
		damage_type = ability:GetAbilityDamageType(),
		ability = ability
	})

	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), damage, nil)
end

----------------------------------------------------------------------------------------------------

function modifier_lion_horde_voodoo:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
		MODIFIER_PROPERTY_MODEL_CHANGE,
	}
end

----------------------------------------------------------------------------------------------------

function modifier_lion_horde_voodoo:CheckState()
	return {
		[MODIFIER_STATE_HEXED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
	}
end

----------------------------------------------------------------------------------------------------

function modifier_lion_horde_voodoo:GetModifierMoveSpeedOverride()
	return self.movespeed
end

----------------------------------------------------------------------------------------------------

function modifier_lion_horde_voodoo:GetModifierModelChange()
	return "models/props_gameplay/frog.vmdl"
end
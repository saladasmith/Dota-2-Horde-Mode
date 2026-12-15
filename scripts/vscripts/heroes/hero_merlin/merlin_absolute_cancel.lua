LinkLuaModifier("modifier_merlin_absolute_cancel", 		"heroes/hero_merlin/merlin_absolute_cancel", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

merlin_absolute_cancel = class({})

--------------------------------------------------------------------------------

function merlin_absolute_cancel:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_absolute_cancel.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/merlin/merlin_absolute_cancel_buff.vpcf", context)
end

--------------------------------------------------------------------------------

function merlin_absolute_cancel:GetAOERadius()
	return self:GetSpecialValueFor("push_radius")
end

--------------------------------------------------------------------------------

function merlin_absolute_cancel:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vOrigin = hTarget:GetAbsOrigin()
	
	local nRadius = self:GetSpecialValueFor("push_radius")
	local nStunDuration = self:GetSpecialValueFor("stun_duration")
	local nShieldDuration = self:GetSpecialValueFor("shield_duration")
	
	hTarget:AddNewModifier(hCaster, self, "modifier_merlin_absolute_cancel", {duration = self:GetSpecialValueFor("duration")})
	hTarget:Purge(false, true, false, true, true)

	local hDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = self:GetSpecialValueFor("damage"),
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	local hKnockbackKV = {
		center_x = vOrigin.x,
		center_y = vOrigin.y,
		center_z = vOrigin.z,
		should_stun = false, 
		duration = self:GetSpecialValueFor("push_duration"),
		knockback_duration = self:GetSpecialValueFor("push_duration"),
		knockback_distance = nRadius,
		knockback_height = 0,
	}

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vOrigin, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		hKnockbackKV.knockback_distance = math.abs(nRadius - (hEnemy:GetAbsOrigin() - vOrigin):Length2D())

		ApplyDamage(hDamageTable)
		
		hEnemy:AddNewModifier(hCaster, self, "modifier_stunned", {duration = nStunDuration * (1 - hEnemy:GetStatusResistance())})
		hEnemy:AddNewModifier(hCaster, self, "modifier_knockback", hKnockbackKV)
	end

	EmitSoundOn("Merlin.AbsoluteCancel.Cast", hTarget)
	local nCancelFX = ParticleManager:CreateParticle("particles/units/heroes/merlin/merlin_absolute_cancel.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
	ParticleManager:SetParticleControlEnt(nCancelFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:ReleaseParticleIndex(nCancelFX)
end

--------------------------------------------------------------------------------

modifier_merlin_absolute_cancel = class({})

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:OnCreated(kv)
	if not IsServer() then return end
	self:StartIntervalThink(0.1)
end

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:OnIntervalThink()
	self:GetParent():Purge(false, true, false, true, true)
end

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:CheckState()
	return {[MODIFIER_STATE_STUNNED] = false}
end

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:GetPriority()
	return MODIFIER_PRIORITY_SUPER_ULTRA
end

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:GetEffectName()
	return "particles/units/heroes/merlin/merlin_absolute_cancel_buff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_merlin_absolute_cancel:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end
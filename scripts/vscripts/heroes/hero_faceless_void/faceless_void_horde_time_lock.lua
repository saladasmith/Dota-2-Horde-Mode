LinkLuaModifier("modifier_faceless_void_horde_time_lock", "heroes/hero_faceless_void/faceless_void_horde_time_lock.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

faceless_void_horde_time_lock = class({})

--------------------------------------------------------------------------------

function faceless_void_horde_time_lock:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_faceless_void/faceless_void_time_lock_bash.vpcf", context)
end

--------------------------------------------------------------------------------

function faceless_void_horde_time_lock:GetIntrinsicModifierName()
    return "modifier_faceless_void_horde_time_lock"
end

--------------------------------------------------------------------------------

modifier_faceless_void_horde_time_lock = class({})

function modifier_faceless_void_horde_time_lock:IsPurgable()				return false end
function modifier_faceless_void_horde_time_lock:IsHidden()					return true end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_lock:OnCreated(kv)
	local hAbility = self:GetAbility()

	if IsServer() then
		if self:GetParent():IsIllusion() then
			self:Destroy()
			return
		end
	end

	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.nChance = hAbility:GetSpecialValueFor("chance_pct")
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nRadius = hAbility:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_lock:OnRefresh(kv)
	local hAbility = self:GetAbility()

	self.nChance = hAbility:GetSpecialValueFor("chance_pct")
	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_lock:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ATTACK_LANDED}
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_lock:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target
		local bInstant = params.no_attack_cooldown

		if hAttacker ~= self:GetParent() or hAbility == nil or hTarget == nil then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hAttacker:GetTeam() == hTarget:GetTeam() then
			return 0
		end

		if hAttacker:PassivesDisabled() or not RollPseudoRandom(self.nChance, hAbility) then
			return 0
		end

		local bApplyModifiers = hAttacker:HasTalent("special_bonus_unique_faceless_void_time_lock_modifiers")

		if bInstant == false then
			if hAttacker:HasTalent("special_bonus_unique_faceless_void_time_lock_radius") then
				self.nRadius = hAbility:GetSpecialValueFor("radius") + hAttacker:GetTalentValue("special_bonus_unique_faceless_void_time_lock_radius")
			end

			local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
			for _, hEnemy in pairs(hEnemies) do
				if hEnemy:IsInvulnerable() == false then
					local bMain = hTarget == hEnemy
					self:TimeLock(hEnemy, bApplyModifiers or bMain)
				end
			end
		else
			self:TimeLock(hTarget, bApplyModifiers)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_faceless_void_horde_time_lock:TimeLock(hTarget, bApplyModifiers)
	if not hTarget then
		return 0
	end

	local hAttacker = self:GetParent()
	local hAbility = self:GetAbility()
	local flDuration = self.flDuration

	if hAttacker:HasTalent("special_bonus_unique_faceless_void_time_lock_duration") then
		flDuration = flDuration + hAttacker:GetTalentValue("special_bonus_unique_faceless_void_time_lock_duration")
	end

	hTarget:AddNewModifier(hAttacker, hAbility, "modifier_faceless_void_timelock_freeze", {duration = flDuration * (1 - hTarget:GetStatusResistance())})

	EmitSoundOn("Hero_FacelessVoid.TimeLockImpact", hTarget)

	local nTimeLockFx = ParticleManager:CreateParticle("particles/units/heroes/hero_faceless_void/faceless_void_time_lock_bash.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nTimeLockFx, 0, hTarget:GetAbsOrigin())
	ParticleManager:SetParticleControl(nTimeLockFx, 1, hTarget:GetAbsOrigin())
	ParticleManager:SetParticleControlEnt(nTimeLockFx, 2, hAttacker, PATTACH_CUSTOMORIGIN, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nTimeLockFx)


	Timers:CreateTimer(0.4, function()
		if not hAbility:IsNull() and hTarget:IsAlive() then
			if not hTarget:IsNull() and hTarget:IsAlive() then
				hAttacker:PerformAttack(hTarget, false, bApplyModifiers, true, false, false, false, false)
			
				ApplyDamage({
					ability = hAbility,
					attacker = hAttacker,
					damage = self.nDamage,
					damage_type = DAMAGE_TYPE_MAGICAL,
					victim = hTarget
				})
			end
		end
	end)
end

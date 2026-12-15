LinkLuaModifier("modifier_naga_siren_horde_ensnare", 	"heroes/hero_naga_siren/naga_siren_horde_ensnare", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

naga_siren_horde_ensnare = class({})

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_siren/siren_net_projectile.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_siren/siren_net.vpcf", context)
end

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_NO_TARGET
	else
		return self.BaseClass.GetBehavior(self)
	end
end

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local iRadius = self:GetSpecialValueFor("radius")
	local flSpeed = self:GetSpecialValueFor("net_speed")

	EmitSoundOn("Hero_NagaSiren.Ensnare.Cast", hCaster)

	if hCaster:HasScepter() then
		hTarget = hCaster
		iRadius = self:GetCastRange(hCaster:GetAbsOrigin(), nil)
	end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), hTarget, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		self:LaunchNet(hEnemy)
	end

	if hCaster:HasScepter() and not hCaster:IsIllusion() then
		local hAllies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetAbsOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED, 0, false)
		for _, hAlly in pairs(hAllies) do
			if hAlly:IsIllusion() and hAlly:HasAbility(self:GetAbilityName()) and hAlly:GetUnitName() == hCaster:GetUnitName() then
				self:IllusionCast(hAlly)
			end
		end
	end

	if hCaster:GetName() == "npc_dota_hero_naga_siren" and RollPseudoRandomPercentage(50, 0, self) then
		EmitSoundOnEntityForPlayer("HordeNagaSiren.EnsnareCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:IllusionCast(hAlly)
	hAlly:StartGesture(self:GetCastAnimation())
	Timers:CreateTimer(self:GetCastPoint(), function()
		if not hAlly:IsAlive() then
			return
		end

		hAlly:FindAbilityByName(self:GetAbilityName()):CastAbility()
	end)
end

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:LaunchNet(hTarget)
	if not hTarget:IsAlive() then
		return 0
	end

	local hCaster = self:GetCaster()
	local flSpeed = self:GetSpecialValueFor("net_speed")

	local hEnsnareProjectile = {
		EffectName = "particles/units/heroes/hero_siren/siren_net_projectile.vpcf",
		Ability = self,
		Source = hCaster,
		bProvidesVision = false,
		Target = hTarget,
		iMoveSpeed = flSpeed,
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
	}
	ProjectileManager:CreateTrackingProjectile(hEnsnareProjectile)
end

--------------------------------------------------------------------------------

function naga_siren_horde_ensnare:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	hTarget:AddNewModifier(self:GetCaster(), self, "modifier_naga_siren_horde_ensnare", {duration = flDuration * (1 - hTarget:GetStatusResistance())})
	EmitSoundOn("HordeNagaSiren.EnsnareTargetFX", hTarget)
end

--------------------------------------------------------------------------------

modifier_naga_siren_horde_ensnare = class({})

--------------------------------------------------------------------------------

function modifier_naga_siren_horde_ensnare:OnCreated(kv)
	if IsServer() then
		self.hParent = self:GetParent()
		self.flIllusionPercent = self:GetAbility():GetSpecialValueFor("scepter_illusion_pct")
		self.damageTable = {
			victim = self.hParent,
			attacker = nil,
			damage = 0,
			damage_type = DAMAGE_TYPE_MAGICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			ability = self
		}

		self.bPassivesDisabled = self:GetAbility():GetSpecialValueFor("does_break") == 1
	end
end

--------------------------------------------------------------------------------

function modifier_naga_siren_horde_ensnare:DeclareFunctions()
	local funcs = {}
	if self:GetCaster():HasScepter() then
		table.insert(funcs, MODIFIER_EVENT_ON_ATTACK_LANDED) 
	end
	return funcs
end

--------------------------------------------------------------------------------

function modifier_naga_siren_horde_ensnare:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_INVISIBLE] = false,
		[MODIFIER_STATE_PASSIVES_DISABLED] = self.bPassivesDisabled
	}
end

--------------------------------------------------------------------------------

function modifier_naga_siren_horde_ensnare:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target

		if not hTarget or hTarget ~= self.hParent or not hAttacker or not hAttacker:IsIllusion() then
			return 0
		end

		self.damageTable.damage = hAttacker:GetAttackDamage() * self.flIllusionPercent / 100
		self.damageTable.attacker = hAttacker
		ApplyDamage(self.damageTable)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, self.damageTable.damage, nil)
	end
end

--------------------------------------------------------------------------------

function modifier_naga_siren_horde_ensnare:GetEffectName()
	return "particles/units/heroes/hero_siren/siren_net.vpcf"
end

--------------------------------------------------------------------------------

function modifier_naga_siren_horde_ensnare:GetEffectAttachType()
	return PATTACH_ABSORIGIN
end
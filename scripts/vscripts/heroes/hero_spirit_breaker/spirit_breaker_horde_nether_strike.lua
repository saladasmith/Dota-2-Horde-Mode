LinkLuaModifier("modifier_spirit_breaker_horde_nether_strike_vision",	"heroes/hero_spirit_breaker/spirit_breaker_horde_nether_strike", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_spirit_breaker_horde_nether_strike_break",	"heroes/hero_spirit_breaker/spirit_breaker_horde_nether_strike", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

spirit_breaker_horde_nether_strike = class({})

--------------------------------------------------------------------------------

function spirit_breaker_horde_nether_strike:Precache( context )
	PrecacheResource("particle", "particles/generic_gameplay/generic_break.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_greater_bash.vpcf", context)
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_nether_strike:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_nether_strike:OnAbilityPhaseStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flCastPoint = self:GetCastPoint()

	EmitSoundOn("Hero_Spirit_Breaker.NetherStrike.Begin", hCaster)	

	hTarget:AddNewModifier(hCaster, self, "modifier_spirit_breaker_horde_nether_strike_vision", {duration = flCastPoint})

	return true 
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_nether_strike:OnAbilityPhaseInterrupted()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local hVisionModifier = hTarget:FindModifierByName("modifier_spirit_breaker_horde_nether_strike_vision")
		
	StopSoundOn("Hero_Spirit_Breaker.NetherStrike.Begin", hCaster)

	if hVisionModifier then
		hVisionModifier:Destroy()
	end
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_nether_strike:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nDamage = self:GetSpecialValueFor("damage")
	local nRadius = self:GetSpecialValueFor("radius")
	local nShardImmunityDuration = self:GetSpecialValueFor("shard_immunity_duration")
	local nShardBreakDuration = self:GetSpecialValueFor("shard_break_duration")
	local hBashAbility = hCaster:FindAbilityByName("spirit_breaker_horde_greater_bash")
	local hBashModifier = hCaster:FindModifierByName(hBashAbility:GetIntrinsicModifierName())
	local bShouldBash = false
	local nKnockbackAmpDuration = self:GetSpecialValueFor("knockback_amp_duration")

	if hBashAbility and hBashAbility:IsTrained() then
		bShouldBash = true
	end

	local vTargetOrigin = hTarget:GetAbsOrigin()
	local vFinalDirection = vTargetOrigin - hCaster:GetAbsOrigin()
	

	vFinalDirection.z = 0
	vFinalDirection = vFinalDirection:Normalized()

	local vFinalPosition = vTargetOrigin + vFinalDirection * 54
	
	FindClearSpaceForUnit(hCaster, vFinalPosition, true)
	
	hCaster:SetForwardVector(vTargetOrigin)
	hCaster:FaceTowards(vTargetOrigin)

	if bHasShard then
		hCaster:AddNewModifier(hCaster, self, "modifier_black_king_bar_immune", {duration = nShardImmunityDuration})
		nDamage = nDamage + self:GetSpecialValueFor("shard_extra_damage")
	end

	local hDamageTable = {
		victim = nil,
		attacker = hCaster,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	--------------------------------------------------------------------------------

	local hEnemies = FindUnitsInRadius(hCaster:GetTeam(), vTargetOrigin, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if bShouldBash then
			hBashModifier:Bash(hEnemy, hBashAbility)
		end

		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
		EmitSoundOn("Hero_Spirit_Breaker.NetherStrike.End", hCaster)

		if nKnockbackAmpDuration > 0 then
			hEnemy:AddNewModifier(hCaster, self, "modifier_spirit_breaker_knockback_amp_aura", {duration = nKnockbackAmpDuration})
		end
	end

	--------------------------------------------------------------------------------

	if hCaster:GetName() == "npc_dota_hero_spirit_breaker" then
		EmitSoundOnEntityForPlayer("HordeSpiritBreaker.NetherStrikeCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_spirit_breaker_horde_nether_strike_vision = class({})

function modifier_spirit_breaker_horde_nether_strike_vision:IsHidden()		return true end
function modifier_spirit_breaker_horde_nether_strike_vision:IsPurgable()	return false end
--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_nether_strike_vision:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_PROVIDES_FOW_POSITION,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_nether_strike_vision:GetModifierProvidesFOWVision()
	return 1
end

--------------------------------------------------------------------------------

modifier_spirit_breaker_horde_nether_strike_break = class({})

function modifier_spirit_breaker_horde_nether_strike_break:IsPurgable()		return false end
--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_nether_strike_break:DeclareFunctions()
	local state = {
		[MODIFIER_STATE_PASSIVES_DISABLED] = true
	}

	return state
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_nether_strike_break:GetEffectName()
	return "particles/generic_gameplay/generic_break.vpcf"
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_nether_strike_break:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_nether_strike_break:ShouldUseOverheadOffset()
	return true
end
LinkLuaModifier("modifier_accursed_demon_assault_mode", 	"heroes/hero_accursed_demon/accursed_demon_assault_mode.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

accursed_demon_assault_mode = class({})

--------------------------------------------------------------------------------

function accursed_demon_assault_mode:Precache( context )
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_demon_edge_buff.vpcf", context)
end

--------------------------------------------------------------------------------

function accursed_demon_assault_mode:GetAssociatedSecondaryAbilities()
	return "accursed_demon_demon_edge"
end

--------------------------------------------------------------------------------

function accursed_demon_assault_mode:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")
	local sEdge = self:GetAssociatedSecondaryAbilities()
	local hEdgeAbility = self:GetCaster():FindAbilityByName(sEdge)

	if hCaster:HasModifier("modifier_accursed_demon_assault_mode") then
		hCaster:RemoveModifierByName("modifier_accursed_demon_assault_mode")
	end

	hCaster:Hold()
	hCaster:AddNewModifier(hCaster, self, "modifier_accursed_demon_assault_mode", {duration = -1, nDur = flDuration})
	if not hCaster:HasScepter() then
		hCaster:StartGesture(ACT_DOTA_VICTORY)
	end

	Timers:CreateTimer(3, function()
		hCaster:FadeGesture(ACT_DOTA_VICTORY)
	end)


	hCaster:SwapAbilities(self:GetAbilityName(), sEdge, false, true)
	hEdgeAbility:SetLevel(self:GetLevel())
	hEdgeAbility:StartCooldown(1)

	EmitSoundOn("AccursedDemon.AssaultMode", hCaster)
end

--------------------------------------------------------------------------------

modifier_accursed_demon_assault_mode = modifier_accursed_demon_assault_mode or class({})

function modifier_accursed_demon_assault_mode:IsPurgable() 			return false end
function modifier_accursed_demon_assault_mode:IsPurgeException()	return false end
function modifier_accursed_demon_assault_mode:RemoveOnDeath()		return true end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:OnCreated(params)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_move_speed")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.flActivationDelay = hAbility:GetSpecialValueFor("activation_delay")
	self.flKnockbackDelay = hAbility:GetSpecialValueFor("knockback_delay")
	self.flInterval = hAbility:GetSpecialValueFor("attack_interval")
	self.nRadius = hAbility:GetSpecialValueFor("attack_radius")

	if hParent:HasTalent("special_bonus_unique_accursed_demon_assault_mode_max_ms") then
		self.bUnlockMoveSpeed = 1
		self.nTalentSpeed = hParent:GetTalentValue("special_bonus_unique_accursed_demon_assault_mode_max_ms")
	end
	

	self.bActivating = true
	self.bInitialPhase = true

	if not IsServer() then return end
	self.nDuration = params.nDur
	local hTrillionDark = hParent:FindAbilityByName("accursed_demon_trillion_dark")

	if hTrillionDark then
		hTrillionDark:SetActivated(true)
	end
	
	self:StartIntervalThink(self.flKnockbackDelay)
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local hTrillionDark = hParent:FindAbilityByName("accursed_demon_trillion_dark")

		if hTrillionDark and not hParent:HasShard() then
			hTrillionDark:SetActivated(false)
		end

		if hAbility:IsHidden() then
			hParent:SwapAbilities(hAbility:GetAssociatedSecondaryAbilities(), hAbility:GetAbilityName(), false, true)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:OnIntervalThink()
	if self.bInitialPhase then		
		self:StartIntervalThink(self.flActivationDelay - self.flKnockbackDelay)
		self.bInitialPhase = false
		self:InitialKnockback()
		return
	elseif self.bActivating then
		self.bActivating = false
		self:StartIntervalThink(self.flInterval)
		self:SetDuration(self.nDuration, true)
		return
	end

	self:AttackOnInterval()
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:InitialKnockback()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()
	local vOrigin = hParent:GetAbsOrigin()
	local nDistance = hAbility:GetSpecialValueFor("knockback_distance")
	local flDuration = hAbility:GetSpecialValueFor("knockback_duration")

	local hKV = {
		center_x = vOrigin.x,
		center_y = vOrigin.y,
		center_z = vOrigin.z,
		should_stun = false, 
		duration = flDuration,
		knockback_duration = flDuration,
		knockback_distance = nDistance,
		knockback_height = 0,
	}

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), vOrigin, nil, nDistance, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hKV.knockback_distance = math.abs(300 - (hEnemy:GetAbsOrigin() - vOrigin):Length2D())
		hEnemy:AddNewModifier(hParent, self:GetAbility(), "modifier_knockback", hKV)
	end

	EmitSoundOn("AccursedDemon.AssaultModeLayer", hParent)
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:AttackOnInterval()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hParent:PerformAttack(hEnemy, false, true, true, false, false, false, false)
		break
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT
	}
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:GetModifierIgnoreMovespeedLimit()
	return self.bUnlockMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:GetModifierMoveSpeed_Limit()
	return self.nTalentSpeed
end


--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:CheckState()
	if self.bActivating then
		if self:GetParent():HasScepter() then
			return {
				[MODIFIER_STATE_INVULNERABLE] = true,
				[MODIFIER_STATE_NO_HEALTH_BAR] = true
			}
		else
			return {
				[MODIFIER_STATE_INVULNERABLE] = true,
				[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
				[MODIFIER_STATE_NO_HEALTH_BAR] = true
			}
		end
	else
		return {}
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:GetEffectName()
	return "particles/accursed_demon/accursed_demon_demon_edge_buff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_assault_mode:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
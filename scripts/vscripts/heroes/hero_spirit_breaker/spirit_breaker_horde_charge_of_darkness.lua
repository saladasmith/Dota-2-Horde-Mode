LinkLuaModifier("modifier_spirit_breaker_horde_charge_of_darkness", 		"heroes/hero_spirit_breaker/spirit_breaker_horde_charge_of_darkness.lua", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_spirit_breaker_horde_charge_of_darkness_target", 	"heroes/hero_spirit_breaker/spirit_breaker_horde_charge_of_darkness.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_spirit_breaker_horde_bull_rush", 					"heroes/hero_spirit_breaker/spirit_breaker_horde_charge_of_darkness.lua", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

spirit_breaker_horde_charge_of_darkness = class({})

--------------------------------------------------------------------------------

function spirit_breaker_horde_charge_of_darkness:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge_tree.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge.vpcf", context)
    PrecacheResource("particle", "particles/status_fx/status_effect_charge_of_darkness.vpcf", context)
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_charge_of_darkness:GetCastPoint()
	return self:GetSpecialValueFor("AbilityCastPoint")
end

--------------------------------------------------------------------------------

function spirit_breaker_horde_charge_of_darkness:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()

	if hTarget:TriggerSpellAbsorb(self) then
		return 0
	end

	EmitSoundOn("Hero_Spirit_Breaker.ChargeOfDarkness", hCaster)

	hCaster:AddNewModifier(hCaster, self, "modifier_spirit_breaker_horde_charge_of_darkness", {duration = -1, hTarget = hTarget:entindex()})
	hTarget:AddNewModifier(hCaster, self, "modifier_spirit_breaker_horde_charge_of_darkness_target", {duration = -1})

	self:SetActivated(false)

	if hCaster:GetName() == "npc_dota_hero_spirit_breaker" and RollPseudoRandomPercentage(50, 0, self) then
		EmitSoundOnEntityForPlayer("HordeSpiritBreaker.ChargeCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_spirit_breaker_horde_charge_of_darkness = class({})

function modifier_spirit_breaker_horde_charge_of_darkness:IsPurgable()			return false end
function modifier_spirit_breaker_horde_charge_of_darkness:IsPurgeException()	return false end
function modifier_spirit_breaker_horde_charge_of_darkness:RemoveOnDeath()		return true end
function modifier_spirit_breaker_horde_charge_of_darkness:IsHidden()			return false end
--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nBonusSpeed = hAbility:GetSpecialValueFor("movement_speed")
	self.flStunDuration = hAbility:GetSpecialValueFor("stun_duration")
	self.nBashRadius = hAbility:GetSpecialValueFor("bash_radius")

	self.nWindUpTime = hAbility:GetSpecialValueFor("windup_time")
	self.nMinBonusPct = hAbility:GetSpecialValueFor("min_movespeed_bonus_pct") / 100

	self.nMinLinger = hAbility:GetSpecialValueFor("linger_time_min")
	self.nMaxLinger = hAbility:GetSpecialValueFor("linger_time_max")
	self.nTimeForMaxLinger = hAbility:GetSpecialValueFor("charge_for_max_linger")
	
	self.vHitEnemies = {}
	self.vHitTrees = {}

	if IsServer() then
		self.vForbiddenCommands = {
			[DOTA_UNIT_ORDER_STOP] = true,
			[DOTA_UNIT_ORDER_HOLD_POSITION] = true,
			[DOTA_UNIT_ORDER_MOVE_TO_POSITION] = true,
			[DOTA_UNIT_ORDER_MOVE_TO_TARGET] = true,
			[DOTA_UNIT_ORDER_ATTACK_MOVE] = true,
			[DOTA_UNIT_ORDER_ATTACK_TARGET] = true,
			[DOTA_UNIT_ORDER_CAST_POSITION]	= true,
			[DOTA_UNIT_ORDER_CAST_TARGET] = true,
			[DOTA_UNIT_ORDER_CAST_TARGET_TREE] = true,
			[DOTA_UNIT_ORDER_MOVE_TO_DIRECTION] = true,
			[DOTA_UNIT_ORDER_PATROL] = true,
			[DOTA_UNIT_ORDER_VECTOR_TARGET_POSITION] = true
		}

		self.hTarget = EntIndexToHScript(kv.hTarget)

		EmitSoundOn("Hero_Spirit_Breaker.ChargeOfDarkness.FP", hParent)

		if self:ApplyHorizontalMotionController() == false then 
			self:Destroy()
			return
		end
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:OnDestroy()
	if IsServer() then
		local hAbility = self:GetAbility()
		local hParent = self:GetParent()

		hAbility:SetActivated(true)
		hAbility:StartCooldown(hAbility:GetCooldown(hAbility:GetLevel()) * hParent:GetCooldownReduction())		

		hParent:RemoveHorizontalMotionController( self )
		GridNav:DestroyTreesAroundPoint(hParent:GetAbsOrigin(), 150, false)

		StopSoundOn("Hero_Spirit_Breaker.ChargeOfDarkness.FP", hParent)

		if self.hTarget and self.hTarget:HasModifier("modifier_spirit_breaker_horde_charge_of_darkness_target") then
			self.hTarget:RemoveModifierByName("modifier_spirit_breaker_horde_charge_of_darkness_target")
		end

		if self.nTimeForMaxLinger > 0 then
			local nLingerTime = math.min(1, self:GetElapsedTime() / self.nTimeForMaxLinger)
			local nDuration = self.nMinLinger + (self.nMaxLinger - self.nMinLinger) * nLingerTime

			hParent:AddNewModifier(hParent, hAbility, "modifier_spirit_breaker_horde_bull_rush", {duration = nDuration, nMoveSpeed = self:GetCurrentMoveSpeedBonus()})
		end
	end
end

--------------------------------------------------------------------------------


function modifier_spirit_breaker_horde_charge_of_darkness:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ORDER,
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
	}
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:CheckState()
	return {
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
	}
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:UpdateHorizontalMotion(hParent, dt)
	if IsServer() then
		local hBashAbility = hParent:FindAbilityByName("spirit_breaker_horde_greater_bash")
		local hBashModifier = nil
		local vDirection = (self.hTarget:GetAbsOrigin() - hParent:GetAbsOrigin()):Normalized()
		local nSpeed = hParent:GetMoveSpeedModifier(hParent:GetBaseMoveSpeed(), false)

		if hBashAbility and hBashAbility:IsTrained() then
			hBashModifier = hParent:FindModifierByName(hBashAbility:GetIntrinsicModifierName())
		end

		self:CheckSelf(hParent)
		self:CheckTarget(hParent)

		if not self.hTarget or self.hTarget:IsNull() then
			self:Destroy()
			return 0
		end

		self:CheckUnits(hParent, hBashModifier)

		if self:CheckDistance(hParent, hBashModifier) then
			return 0
		end
		
		hParent:FaceTowards(self.hTarget:GetAbsOrigin())
		hParent:SetAbsOrigin(hParent:GetAbsOrigin() + nSpeed * vDirection * dt)
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:CheckSelf(hParent)
	if hParent:IsStunned() or hParent:IsHexed() or hParent:IsRooted() or hParent:IsFrozen() or hParent:IsNightmared() or hParent:IsChanneling() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:CheckTarget(hParent)
	if not self.hTarget or not self.hTarget:IsAlive() then
		local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), self.hTarget:GetAbsOrigin(), nil, 4000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
		if #hEnemies > 0 then
			self.hTarget = hEnemies[1]
			self.hTarget:AddNewModifier(hParent, self:GetAbility(), "modifier_spirit_breaker_horde_charge_of_darkness_target", {duration = -1})
		end
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:CheckUnits(hParent, hBashModifier)
	local hTrees = GridNav:GetAllTreesAroundPoint(hParent:GetAbsOrigin(), hParent:GetHullRadius(), false)
	for _, hTree in pairs(hTrees) do
		if not self.vHitTrees[hTree] then
			self.vHitTrees[hTree] = true
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge_tree.vpcf", PATTACH_POINT, hParent))
		end
	end

	if hBashModifier then
		local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nBashRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
		for _, hEnemy in pairs(hEnemies) do
			if not self.vHitEnemies[hEnemy:entindex()] and hEnemy ~= self.hTarget then
				self.vHitEnemies[hEnemy:entindex()] = true
				hBashModifier:Bash(hEnemy)
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:CheckDistance(hParent, hBashModifier)
	local flDistance = (self.hTarget:GetAbsOrigin() - hParent:GetAbsOrigin()):Length2D()

	if flDistance <= 128 then
		
		if hBashModifier then
			hBashModifier:Bash(self.hTarget)
		end

		hParent:StartGesture(ACT_DOTA_SPIRIT_BREAKER_CHARGE_END)

		if not self.hTarget:IsMagicImmune() then
			self.hTarget:AddNewModifier(hParent, self:GetAbility(), "modifier_stunned", {duration = self.flStunDuration})
		end

		EmitSoundOn("Hero_Spirit_Breaker.Charge.Impact", hParent)

		if hParent:GetName() == "npc_dota_hero_spirit_breaker" then
			EmitSoundOnEntityForPlayer("HordeSpiritBreaker.ChargeTarget", hParent, hParent:GetPlayerOwnerID())
		end

		self:Destroy()

		return true
	else
		return false
	end	
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:OnOrder(params)
	if IsServer() then
		local hUnit = params.unit
		local nOrder = params.order_type

		if not hUnit or hUnit ~= self:GetParent() then
			return 0
		end

		if self.vForbiddenCommands[nOrder] then
			self:Destroy()
		end
	end
end

function modifier_spirit_breaker_horde_charge_of_darkness:GetCurrentMoveSpeedBonus()
	return self.nBonusSpeed * math.max(self.nMinBonusPct, math.min(1, self:GetElapsedTime() / self.nWindUpTime))
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetModifierIgnoreMovespeedLimit()
	return 1
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetModifierMoveSpeedBonus_Constant()
	return self:GetCurrentMoveSpeedBonus()
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetOverrideAnimation( params )
	return ACT_DOTA_RUN
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetActivityTranslationModifiers()
	return "charge"
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetEffectName()
	return "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge.vpcf"
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness:GetStatusEffectName()
	return "particles/status_fx/status_effect_charge_of_darkness.vpcf"
end

--------------------------------------------------------------------------------

modifier_spirit_breaker_horde_charge_of_darkness_target = class({})

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness_target:IsHidden()			return true end
function modifier_spirit_breaker_horde_charge_of_darkness_target:IsPurgable()		return false end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness_target:CheckState()
	return {
		[MODIFIER_STATE_PROVIDES_VISION] = true
	}
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness_target:GetEffectName()
	return "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge_target.vpcf"
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness_target:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_charge_of_darkness_target:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

modifier_spirit_breaker_horde_bull_rush = class({})

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bull_rush:OnCreated(kv)
	if IsClient() then return end

	self.nMoveSpeed = kv.nMoveSpeed

	self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bull_rush:OnRefresh(kv)
	if IsClient() then return end

	self.nMoveSpeed = kv.nMoveSpeed

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bull_rush:AddCustomTransmitterData()
	return {nMoveSpeed = self.nMoveSpeed}
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bull_rush:HandleCustomTransmitterData(data)
	self.nMoveSpeed = data.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bull_rush:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT}
end

--------------------------------------------------------------------------------

function modifier_spirit_breaker_horde_bull_rush:GetModifierMoveSpeedBonus_Constant()
	return self.nMoveSpeed
end
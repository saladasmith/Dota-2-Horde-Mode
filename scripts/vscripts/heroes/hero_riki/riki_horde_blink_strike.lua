riki_horde_blink_strike = class({})
LinkLuaModifier("modifier_riki_horde_blink_strike", 		"heroes/hero_riki/riki_horde_blink_strike", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_riki_horde_blink_strike_slow", 	"heroes/hero_riki/riki_horde_blink_strike", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

function riki_horde_blink_strike:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_riki/riki_blink_strike.vpcf", context)
end

--------------------------------------------------------------------------------

function riki_horde_blink_strike:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function riki_horde_blink_strike:CastFilterResultTarget( hTarget )
	if hTarget ~= nil and hTarget == self:GetCaster() then
		return UF_FAIL_CUSTOM
	end
	
	return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_COURIER, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, self:GetCaster():GetTeamNumber())
end

--------------------------------------------------------------------------------

function riki_horde_blink_strike:GetCustomCastErrorTarget( hTarget )
	return "#dota_hud_error_cant_cast_on_self"
end

--------------------------------------------------------------------------------

function riki_horde_blink_strike:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local nDamage = self:GetSpecialValueFor("bonus_damage")
	local nRadius = self:GetSpecialValueFor("radius")
	local flSlowDuration = self:GetSpecialValueFor("slow")
	local nAgility = hCaster.GetAgility and hCaster:GetAgility() or 0

	--------------------------------------------------------------------------------

	if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() and hTarget:TriggerSpellAbsorb(self) then
		return 0
	end

	--------------------------------------------------------------------------------

	local hInnate = hCaster:FindAbilityByName("riki_horde_innate_backstab")
	local vCasterOrigin = hCaster:GetAbsOrigin()
	local vTargetOrigin = hTarget:GetAbsOrigin()
	local vBackDirection = -hTarget:GetForwardVector() * 58
	local vPosition = vTargetOrigin + vBackDirection
	local nBackstabMultiplier = 0

	if hInnate and hInnate:IsTrained() then
		nBackstabMultiplier = hInnate:GetSpecialValueFor("damage_multiplier")
	end

	local hDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = nDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	--------------------------------------------------------------------------------

	EmitSoundOn("Hero_Riki.Blink_Strike", hCaster)

	local nBlinkStrikeFX = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_blink_strike.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControl(nBlinkStrikeFX, 0, vCasterOrigin)
	ParticleManager:SetParticleControl(nBlinkStrikeFX, 1, vTargetOrigin)
	ParticleManager:ReleaseParticleIndex(nBlinkStrikeFX)

	FindClearSpaceForUnit(hCaster, vPosition, true)
	hCaster:SetForwardVector(vTargetOrigin)

	--------------------------------------------------------------------------------

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), vTargetOrigin, nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		hDamageTable.victim = hEnemy
		ApplyDamage(hDamageTable)
		self:Backstab(hCaster, hEnemy, nBackstabMultiplier, nAgility)
		hEnemy:AddNewModifier(hCaster, self, "modifier_riki_horde_blink_strike_slow", {duration = flSlowDuration})
	end

	--------------------------------------------------------------------------------

	hCaster:AddNewModifier(hCaster, self, "modifier_riki_horde_blink_strike", {duration = 1})

	if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() then
		local hOrder = {
			UnitIndex = hCaster:entindex(),
			OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
			TargetIndex = hTarget:entindex(),
			AbilityIndex = self,
			Queue = false
		}

		ExecuteOrderFromTable(hOrder)
	end
end

--------------------------------------------------------------------------------

function riki_horde_blink_strike:Backstab(hAttacker, hTarget, nMultiplier, nAgility)
	if not hTarget or not hAttacker then
		return 0
	end

	if nMultiplier == 0 then
		return 0
	end

	local hDamageTable = {
		attacker = hAttacker,
		victim = hTarget,
		damage = nAgility * nMultiplier,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		ability = self
	}

	ApplyDamage(hDamageTable)

	EmitSoundOn("Hero_Riki.Backstab", hTarget)
	local nBackstabFX = ParticleManager:CreateParticle("particles/units/heroes/hero_riki/riki_backstab.vpcf", PATTACH_CUSTOMORIGIN, hAttacker)
	ParticleManager:SetParticleControlEnt(nBackstabFX, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nBackstabFX)
end

--------------------------------------------------------------------------------

modifier_riki_horde_blink_strike = class({})

function modifier_riki_horde_blink_strike:IsPurgable()			return false end
function modifier_riki_horde_blink_strike:IsPurgeException()	return false end
function modifier_riki_horde_blink_strike:IsHidden()			return true end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK
	}
end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike:GetModifierAttackSpeedBonus_Constant()
	return 1000
end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike:GetModifierBaseAttackTimeConstant()
	return 0.1
end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike:OnAttack(params)
	if IsServer() then
		if params.attacker ~= self:GetParent() then
			return 0
		end

		self:Destroy()
	end
end


--------------------------------------------------------------------------------

modifier_riki_horde_blink_strike_slow = class({})

function modifier_riki_horde_blink_strike_slow:IsPurgable()	return true end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike_slow:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nSlow = -hAbility:GetSpecialValueFor("slow_value")
end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike_slow:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_riki_horde_blink_strike_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nSlow
end
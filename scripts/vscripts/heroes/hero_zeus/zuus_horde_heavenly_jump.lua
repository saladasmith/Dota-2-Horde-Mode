LinkLuaModifier("modifier_zuus_horde_heavenly_jump", 			"heroes/hero_zeus/zuus_horde_heavenly_jump", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_zuus_horde_heavenly_jump_boost", 		"heroes/hero_zeus/zuus_horde_heavenly_jump", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_zuus_horde_heavenly_jump_slow", 		"heroes/hero_zeus/zuus_horde_heavenly_jump", LUA_MODIFIER_MOTION_NONE)

---------------------------------------------------------------------

if zuus_horde_heavenly_jump == nil then
	zuus_horde_heavenly_jump = class({})
end

---------------------------------------------------------------------

function zuus_horde_heavenly_jump:GetCastRange(vLocation, hTarget)
	return self:GetSpecialValueFor("range")
end

---------------------------------------------------------------------

function zuus_horde_heavenly_jump:OnSpellStart()
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()

	EmitSoundOn("Hero_Zuus.StaticField", hCaster)

	if hCaster:GetName() == "npc_dota_thinker" then
		Timers:CreateTimer(0.1, function() self:DamagePhase() end)
		return
	end

	AddFOWViewer(hCaster:GetTeamNumber(), vOrigin, self:GetSpecialValueFor("vision_radius"), self:GetSpecialValueFor("vision_duration"), false)
	hCaster:AddNewModifier(hCaster, self, "modifier_zuus_horde_heavenly_jump", {duration = self:GetSpecialValueFor("hop_duration")})
end

---------------------------------------------------------------------

function zuus_horde_heavenly_jump:DamagePhase()
	local hCaster = self:GetCaster()
	local nRadius = self:GetEffectiveCastRange(hCaster:GetAbsOrigin(), hCaster)
	local nTargetCount = self:GetSpecialValueFor("targets")
	local hDamagedTargets = {}


	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)

	for _, hEnemy in pairs(hEnemies) do
		hDamagedTargets[hEnemy:entindex()] = true
		self:ProcOnTarget(hEnemy)
		nTargetCount = nTargetCount - 1

		if nTargetCount == 0 then break end
	end

	if nTargetCount > 0 then
		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)

		for _, hEnemy in pairs(hEnemies) do
			if not hDamagedTargets[hEnemy:entindex()] then
				self:ProcOnTarget(hEnemy)
				nTargetCount = nTargetCount - 1

				if nTargetCount == 0 then break end
			end
		end
	end
end

---------------------------------------------------------------------

function zuus_horde_heavenly_jump:ProcOnTarget(hTarget)
	local hCaster = self:GetCaster()
	local nDuration = self:GetSpecialValueFor("duration")
	local hStaticField = hCaster:FindAbilityByName("zuus_static_field")

	ApplyDamage({
		attacker = hCaster,
		victim = hTarget,
		damage = self:GetSpecialValueFor("damage"),
		damage_type = self:GetAbilityDamageType(),
		ability = self
	})

	hTarget:AddNewModifier(hCaster, self, "modifier_zuus_horde_heavenly_jump_slow", {duration = nDuration})

	if hStaticField and hStaticField:GetLevel() > 0 then
		local nDamagePct = hStaticField:GetSpecialValueFor("damage_health_pct")
		local nDamagePctMin = hStaticField:GetSpecialValueFor("damage_health_pct_max_close")
		local nDamagePctMax = hStaticField:GetSpecialValueFor("damage_health_pct_min_close")
		local nMinDistance = hStaticField:GetSpecialValueFor("distance_threshold_min")
		local nMaxDistance = hStaticField:GetSpecialValueFor("distance_threshold_max")
		local nDamagePctUsed = nDamagePct

		if nDamagePctMin > 0 then
			local nDistance = (hCaster:GetOrigin() - hTarget:GetOrigin()):Length2D()
	
			if nDistance < nMinDistance then
				nDamagePctUsed = nDamagePctMax
			elseif nDistance < nMaxDistance then
				nDamagePctUsed = nDamagePctMax - (nDamagePctMax - nDamagePctMin) * ((nDistance - nMinDistance) / (nMaxDistance - nMinDistance))
			end
		end

		ApplyDamage({
			attacker = hCaster,
			victim = hTarget,
			damage = hTarget:GetHealth() * nDamagePctUsed / 100,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = hStaticField
		})
	end

	EmitSoundOn("Hero_Zuus.ArcLightning.Target", hTarget)

	local nJumpHitFX = ParticleManager:CreateParticle("particles/units/heroes/hero_zuus/zuus_shard_head.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)

	if hCaster:ScriptLookupAttachment("attach_attack1") ~= 0 then
		ParticleManager:SetParticleControlEnt(nJumpHitFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0, 0, 0), true)
		ParticleManager:SetParticleControlEnt(nJumpHitFX, 2, hCaster, PATTACH_ABSORIGIN_FOLLOW, "attach_attack1", Vector(0, 500, 0), true)
	else
		ParticleManager:SetParticleControl(nJumpHitFX, 0, hCaster:GetAbsOrigin())
		ParticleManager:SetParticleControl(nJumpHitFX, 2, hCaster:GetAbsOrigin())
	end

	ParticleManager:SetParticleControlEnt(nJumpHitFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:ReleaseParticleIndex(nJumpHitFX)
end

---------------------------------------------------------------------

if modifier_zuus_horde_heavenly_jump == nil then
	modifier_zuus_horde_heavenly_jump = class({})
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:IsHidden() 	return true end
function modifier_zuus_horde_heavenly_jump:IsPurgable()	return false end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:OnCreated(params)
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local bMoving = hParent:IsMoving()
	self.nDistance = hAbility:GetSpecialValueFor("hop_distance")
	self.nHeight = hAbility:GetSpecialValueFor("hop_height")
	self.nHopDuration = hAbility:GetSpecialValueFor("hop_duration")

	self.nInitialHeight = GetGroundHeight(hParent:GetAbsOrigin(), nil)
	self.nSpeed = self.nDistance / self.nHopDuration
	self.vDirection = hParent:GetForwardVector()

	if not self:ApplyVerticalMotionController() or not self:ApplyHorizontalMotionController() then		
		self:Destroy()
		return
	end

	self:StartIntervalThink(0.1)
end

--------------------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:OnDestroy()
	if not IsServer() then return end
	local hParent = self:GetParent()

	hParent:RemoveHorizontalMotionController(self)
	hParent:RemoveVerticalMotionController(self)

	if hParent:HasTalent("special_bonus_unique_zeus_jump_postjump_movespeed") then
		hParent:AddNewModifier(hParent, self:GetAbility(), "modifier_zuus_horde_heavenly_jump_boost", {duration = self:GetAbility():GetSpecialValueFor("postjump_movespeed_duration")})
	end
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:OnIntervalThink()
	self:GetAbility():DamagePhase()
	self:StartIntervalThink(-1)
end

--------------------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:OnVerticalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:CheckState()
	return {[MODIFIER_STATE_NO_UNIT_COLLISION] = true}
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:DeclareFunctions()
	return {MODIFIER_PROPERTY_DISABLE_TURNING}
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:GetModifierDisableTurning()
	return 1
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:UpdateHorizontalMotion(hParent, dt)
	if not IsServer() then return end

	hParent:SetAbsOrigin(hParent:GetAbsOrigin() + self.nSpeed * self.vDirection * dt)
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump:UpdateVerticalMotion(hParent, nDT)
	if not IsServer() then return end
	local vPos = hParent:GetAbsOrigin()
	local nGroundHeight =  GetGroundHeight(vPos, hParent)
	local nVerticalDistance = -self:GetElapsedTime() * (self:GetElapsedTime() - self.nHopDuration) * self.nHeight / math.pow(self.nHopDuration * 0.5, 2) + self.nInitialHeight

	hParent:SetAbsOrigin(vPos * Vector(1, 1, 0) + Vector(0, 0, nVerticalDistance))

	if vPos.z < nGroundHeight and self:GetElapsedTime() > 0.1 then
		self:Destroy()
	end
end

---------------------------------------------------------------------

if modifier_zuus_horde_heavenly_jump_slow == nil then
	modifier_zuus_horde_heavenly_jump_slow = class({})
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_slow:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nMoveSlow = -hAbility:GetSpecialValueFor("move_slow")
	self.nAttackSpeedSlow = -hAbility:GetSpecialValueFor("aspd_slow")
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_slow:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSlow
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_slow:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeedSlow
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_slow:GetEffectName()
	return "particles/units/heroes/hero_zuus/zuus_shard_slow.vpcf"
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_slow:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

---------------------------------------------------------------------

if modifier_zuus_horde_heavenly_jump_boost == nil then
	modifier_zuus_horde_heavenly_jump_boost = class({})
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_boost:OnCreated(kv)
	self.nMoveSpeed = self:GetAbility():GetSpecialValueFor("postjump_movespeed")
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_boost:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT}
end

---------------------------------------------------------------------

function modifier_zuus_horde_heavenly_jump_boost:GetModifierMoveSpeedBonus_Constant()
	return self.nMoveSpeed
end
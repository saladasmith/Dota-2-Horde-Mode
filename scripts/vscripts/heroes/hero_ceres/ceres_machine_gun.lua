LinkLuaModifier("modifier_ceres_machine_gun", "heroes/hero_ceres/ceres_machine_gun", LUA_MODIFIER_MOTION_NONE)
------------------------------------------------------------------------------------------


ceres_machine_gun = class({})
------------------------------------------------------------------------------------------

function ceres_machine_gun:Precache( context )
	PrecacheResource("particle", "particles/econ/items/gyrocopter/hero_gyrocopter_gyrotechnics/gyro_rocket_barrage.vpcf", context)
end

------------------------------------------------------------------------------------------

function ceres_machine_gun:GetCooldown(iLevel)
	if self:GetCaster():HasTalent("special_bonus_unique_ceres_machine_gun_cooldown") then
		return self.BaseClass.GetCooldown(self, iLevel) - self:GetCaster():GetTalentValue("special_bonus_unique_ceres_machine_gun_cooldown")
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

--------------------------------------------------------------------------------

function ceres_machine_gun:CastFilterResult()
	if self:GetCaster():HasModifier("modifier_ceres_explosive_bullets_active") then
		return UF_FAIL_CUSTOM
	else
		return UF_SUCCESS
	end
end

--------------------------------------------------------------------------------

function ceres_machine_gun:GetCustomCastError()
	return "#dota_hud_error_explosive_bullets_active"
end

------------------------------------------------------------------------------------------

function ceres_machine_gun:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	if hCaster:HasTalent("special_bonus_unique_ceres_machine_gun_duration") then
		flDuration = flDuration + hCaster:GetTalentValue("special_bonus_unique_ceres_machine_gun_duration")
	end

	hCaster:AddNewModifier(hCaster, self, "modifier_ceres_machine_gun", {duration = flDuration + self:GetSpecialValueFor("transform_duration")})
	EmitSoundOn("Ceres.MachineGunCast", hCaster)
	EmitSoundOnEntityForPlayer("Ceres.VO.MachineGunCast", hCaster, hCaster:GetPlayerOwnerID())
end

------------------------------------------------------------------------------------------

modifier_ceres_machine_gun = class({})

function modifier_ceres_machine_gun:IsPurgable()	return false end
------------------------------------------------------------------------------------------

function modifier_ceres_machine_gun:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nRangeReduction = hAbility:GetSpecialValueFor("range_reduction") * -1
	self.flBaseAttackTime = hAbility:GetSpecialValueFor("base_attack_time")
	self.nDamageReductionPercent = hAbility:GetSpecialValueFor("damage_reduction")
	self.nTransformDelay = hAbility:GetSpecialValueFor("transform_duration")

	if hParent:HasTalent("special_bonus_unique_ceres_machine_gun_damage_reduction") then
		self.nDamageReductionPercent = self.nDamageReductionPercent - hParent:GetTalentValue("special_bonus_unique_ceres_machine_gun_damage_reduction")
	end

	if IsServer() then
		self.bTransforming = true
		self:StartIntervalThink(self.nTransformDelay)

		self:SetHasCustomTransmitterData(true)

		local nCurrentDamage = hParent:GetAverageTrueAttackDamage(nil)
		self.nDamageReduction = nCurrentDamage * self.nDamageReductionPercent / 100 * -1

		self:SendBuffRefreshToClients()
		self:SendBuffRefreshToClients()
		Timers:CreateTimer(0.2, function() self:SendBuffRefreshToClients() end)
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_muerta/muerta_ultimate_form_finish.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent))
		EmitSoundOn("Ceres.MachineGunEnd", hParent)
	end
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:OnIntervalThink()
	self:StartIntervalThink(-1)
	self.bTransforming = false
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:AddCustomTransmitterData( )
	return
	{
		nDamageReduction = self.nDamageReduction,
	}
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:HandleCustomTransmitterData(hData)
	if IsClient() then
		if hData.nDamageReduction ~= nil then
			self.nDamageReduction = tonumber(hData.nDamageReduction)
		end
	end
end
--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:CheckState()
	return {[MODIFIER_STATE_STUNNED] = self.bTransforming}
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:DeclareFunctions()
	return {
		--Visuals
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_PROPERTY_MODEL_SCALE,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_PROPERTY_TRANSLATE_ATTACK_SOUND,
		--Changes
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_ceres_machine_gun:GetModifierModelChange()
	return "models/heroes/muerta/muerta_ult.vmdl"
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetModifierModelScale()
	return 30
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetModifierProjectileName()
	return "particles/units/heroes/hero_muerta/muerta_ultimate_projectile.vpcf"
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetAttackSound()
	return "Ceres.MachineGunAttack"
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetModifierPreAttack_BonusDamage()
	return self.nDamageReduction
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetModifierAttackRangeBonus()
	return self.nRangeReduction
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetModifierBaseAttackTimeConstant()
	return self.flBaseAttackTime
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:OnTooltip()
    return self.nDamageReductionPercent
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetEffectName()
	return "particles/units/heroes/hero_muerta/muerta_ultimate_form_ethereal.vpcf"
end

--------------------------------------------------------------------------------

function modifier_ceres_machine_gun:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
LinkLuaModifier("modifier_lina_horde_super_charged", 		"heroes/hero_lina/lina_horde_laguna_blade", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lina_horde_laguna_blade_barrier", "heroes/hero_lina/lina_horde_laguna_blade", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------------------------

lina_horde_laguna_blade = class({})

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_laguna_blade.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_laguna_blade_shard_units_hit.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_supercharge_buff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_laguna_blade_shard_scorch.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_lina/lina_spell_laguna_blade_shard_end_scorch.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/lina/lina_ti6/lina_ti6_laguna_blade.vpcf", context)
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:Spawn()
    if IsServer() then
        self:InitCustomTexture()
        self.pLaguna = "particles/units/heroes/hero_lina/lina_spell_laguna_blade.vpcf"
		self.pSound = "Ability.LagunaBlade"
		self.pSoundImpact = "Ability.LagunaBladeImpact"
    end
end

-------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:GetAbilityTextureName()
    return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function lina_horde_laguna_blade:CosmeticChanged()
    local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
    if CustomEffects and CustomEffects.texture then
        self.pLaguna = sIconToEffectPath[CustomEffects.texture][1]
        self.pSound = sIconToEffectPath[CustomEffects.texture][2]
        self.pSoundImpact = sIconToEffectPath[CustomEffects.texture][3]
    end
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:GetBehavior()
	if self:GetCaster():HasTalent("special_bonus_unique_lina_7") then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
	else
		return self.BaseClass.GetBehavior(self)
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:GetAbilityDamageType()
	if self:GetCaster():HasTalent("special_bonus_unique_lina_7") then
		return DAMAGE_TYPE_PURE
	else
		return self.BaseClass.GetAbilityDamageType(self)
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vPosition = self:GetCursorPosition()

	if hCaster:HasTalent("special_bonus_unique_lina_7") then
		self:CastTalentLagunaBlade(vPosition)
	else
		local nLagunaFx = ParticleManager:CreateParticle(self.pLaguna, PATTACH_ABSORIGIN, hCaster)
		ParticleManager:SetParticleControlEnt(nLagunaFx, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(nLagunaFx, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nLagunaFx)

		self:CastTargetLagunaBlade(hTarget, hCaster)
	end

	hCaster:EmitSound(self.pSound)

	if hCaster:HasShard() then
		local hSupercharge = hCaster:AddNewModifier(hCaster, self, "modifier_lina_horde_super_charged", {duration = self:GetSpecialValueFor("supercharge_duration")})
		hSupercharge:SetStackCount(self:GetSpecialValueFor("supercharge_stacks"))
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:CastTalentLagunaBlade(vPosition)
	local hCaster = self:GetCaster()
	local vCasterOrigin = hCaster:GetAbsOrigin()
	local vDirection = (vPosition - vCasterOrigin):Normalized()

	local flLineLength = self:GetCastRange(vPosition, nil) + hCaster:GetCastRangeBonus()
	local flLineWidth = self:GetSpecialValueFor("extension_width")

	local vEndPosition = vCasterOrigin + vDirection * flLineLength
	local vGroundEndPosition = GetGroundPosition(vEndPosition, nil)

	self:DisplayShardCasterEffects(vGroundEndPosition)

	local hEnemies =  FindUnitsInLine(hCaster:GetTeamNumber(), vCasterOrigin, vEndPosition, nil, flLineWidth, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, self:GetAbilityTargetFlags())
	for _, hEnemy in pairs(hEnemies) do
		self:CastTargetLagunaBlade(hEnemy, true)
	end
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:CastTargetLagunaBlade(hTarget, bShardEffect)
	if not hTarget then
		return 0
	end
	
	local hCaster = self:GetCaster()
	local nDamage = self:GetSpecialValueFor("damage")
	local nAttackDamage = self:GetSpecialValueFor("attack_damage")
	local nCurrentDamage = hCaster:GetAverageTrueAttackDamage(nil)
	local flFinalDamage = nDamage + (nCurrentDamage * nAttackDamage / 100)

	local hFierySoul = hCaster:FindAbilityByName("lina_horde_fiery_soul")

	local hDamageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = flFinalDamage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	local hInnate = hCaster:FindAbilityByName("lina_horde_slow_burn")

	if hInnate then
		hTarget:AddNewModifier(hCaster, hInnate, "modifier_lina_horde_slow_burn", {duration = hInnate:GetSpecialValueFor("burn_duration") * (1 - hTarget:GetStatusResistance()), damage = flFinalDamage})
	end

	ApplyDamage(hDamageTable)

	--[[if hCaster:HasTalent("special_bonus_unique_lina_7") then
		hCaster:AddNewModifier(hCaster, self, "modifier_lina_horde_laguna_blade_barrier", {duration = self:GetSpecialValueFor("barrier_duration"), damage = hDamageTable.damage})
	end]]

	if hFierySoul then
		hFierySoul:CriticalMark(hTarget)
	end

	if bShardEffect then
		local nShardFx = ParticleManager:CreateParticle("particles/units/heroes/hero_lina/lina_spell_laguna_blade_shard_units_hit.vpcf", PATTACH_ABSORIGIN, hTarget)
		ParticleManager:SetParticleControlEnt(nShardFx, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(nShardFx, 1, hCaster:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(nShardFx)
	end

	EmitSoundOn(self.pSoundImpact, hTarget)
end

-----------------------------------------------------------------------------------------------------------------------------

function lina_horde_laguna_blade:DisplayShardCasterEffects(vGroundEndPosition)
	local hCaster = self:GetCaster()

	local nLagunaFx = ParticleManager:CreateParticle(self.pLaguna, PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControlEnt(nLagunaFx, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_attack1", hCaster:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(nLagunaFx, 1, vGroundEndPosition)
	ParticleManager:ReleaseParticleIndex(nLagunaFx)

	local nLagunaScorchFx = ParticleManager:CreateParticle("particles/units/heroes/hero_lina/lina_spell_laguna_blade_shard_scorch.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControlForward(nLagunaScorchFx, 0, -hCaster:GetForwardVector())
	ParticleManager:SetParticleControl(nLagunaScorchFx, 1, vGroundEndPosition)
	ParticleManager:ReleaseParticleIndex(nLagunaScorchFx)

	local nLagunaScorchEndFx = ParticleManager:CreateParticle("particles/units/heroes/hero_lina/lina_spell_laguna_blade_shard_end_scorch.vpcf", PATTACH_ABSORIGIN, hCaster)
	ParticleManager:SetParticleControl(nLagunaScorchEndFx, 1, vGroundEndPosition)
	ParticleManager:ReleaseParticleIndex(nLagunaScorchEndFx)
end

--------------------------------------------------------------------------------

modifier_lina_horde_super_charged = class({})

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:OnCreated()
	local hAbility = self:GetCaster():FindAbilityByName("lina_horde_fiery_soul")

	if not hAbility then
		self:Destroy()
		return
	end

	self.nAttackSpeedPerStack = hAbility:GetSpecialValueFor("fiery_soul_attack_speed_bonus")
	self.nMoveSpeedPerStack = hAbility:GetSpecialValueFor("fiery_soul_move_speed_bonus")
	self.nMagicResistPerStack = hAbility:GetSpecialValueFor("fiery_soul_magic_resist")

	if IsClient() then return end

	self.nFierySoulFX = ParticleManager:CreateParticle("particles/units/heroes/hero_lina/lina_fiery_soul.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.nFierySoulFX, 1, Vector(self:GetStackCount(), 0, 0))
	self:AddParticle(self.nFierySoulFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:OnStackCountChanged(iStackCount)
	if IsClient() then return end
	ParticleManager:SetParticleControl(self.nFierySoulFX, 1, Vector(self:GetStackCount(), 0, 0))
end

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
	}
end

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeedPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeedPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:GetModifierMagicalResistanceBonus()
	return self.nMagicResistPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_super_charged:GetEffectName()
	return "particles/units/heroes/hero_lina/lina_supercharge_buff.vpcf"
end

--------------------------------------------------------------------------------

modifier_lina_horde_laguna_blade_barrier = class({})

--------------------------------------------------------------------------------

function modifier_lina_horde_laguna_blade_barrier:OnCreated(kv)
	if IsClient() then return end

	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nShieldValue = kv.damage * hAbility:GetSpecialValueFor("barrier_pct") / 100
	self.nMaxShield = self.nShieldValue

	
	self:SetHasCustomTransmitterData(true)
end

--------------------------------------------------------------------------------

function modifier_lina_horde_laguna_blade_barrier:OnRefresh(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()

	self.nShieldValue = math.max(self.nShieldValue, kv.damage * hAbility:GetSpecialValueFor("barrier_pct") / 100)
	self.nMaxShield = math.max(self.nShieldValue, self.nMaxShield)

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_lina_horde_laguna_blade_barrier:AddCustomTransmitterData()
	return {
		nShieldValue = self.nShieldValue,
		nMaxShield = self.nMaxShield
	}
end

--------------------------------------------------------------------------------

function modifier_lina_horde_laguna_blade_barrier:HandleCustomTransmitterData(data)
	self.nShieldValue = data.nShieldValue
	self.nMaxShield = data.nMaxShield
end

--------------------------------------------------------------------------------

function modifier_lina_horde_laguna_blade_barrier:DeclareFunctions()
	return {MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT}
end

--------------------------------------------------------------------------------


function modifier_lina_horde_laguna_blade_barrier:GetModifierIncomingDamageConstant(event)
	if IsServer() then		
		local nDamage = event.damage
		local nReduction = -self.nShieldValue

		self.nShieldValue = math.max(0, self.nShieldValue - nDamage)

		if self.nShieldValue <= 0 then
			self:Destroy()
		end

		self:SendBuffRefreshToClients()

		return nReduction
	else
		return event.report_max and self.nMaxShield or self.nShieldValue
	end
end
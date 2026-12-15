if item_ataraxia == nil then item_ataraxia = class({}) end
LinkLuaModifier( "modifier_item_ataraxia", 					"items/item_ataraxia.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_ataraxia_stun", 			"items/item_ataraxia.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_ataraxia_harmonic_strikes", "items/item_ataraxia.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_ataraxia_cooldown",	 		"items/item_ataraxia.lua", LUA_MODIFIER_MOTION_NONE )


function item_ataraxia:Precache(context)
	PrecacheResource("particle", "particles/items/ataraxia/ataraxia_impact.vpcf", context)
	PrecacheResource("particle", "particles/items/ataraxia/ataraxia.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_nevermore/nevermore_shadowraze_end_smoke.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_nevermore/nevermore_shadowraze_ember.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_nevermore/nevermore_shadowraze_glow.vpcf", context)
	PrecacheResource("particle", "particles/items/ataraxia/ataraxia_launch.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/lifestealer/lifestealer_immortal_backbone/status_effect_life_stealer_immortal_rage.vpcf", context)
end

function item_ataraxia:GetAbilityTextureName()
	if self and self:GetCaster() and self:GetCaster():HasModifier("modifier_item_ataraxia_harmonic_strikes") then
		return "ataraxia_active"
	else
		return "ataraxia"
	end
end

function item_ataraxia:GetAOERadius()
	return self:GetSpecialValueFor("bash_radius")
end

function item_ataraxia:GetIntrinsicModifierName()
	return "modifier_item_ataraxia" 
end


function item_ataraxia:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("stun_duration")
	local iRadius = self:GetSpecialValueFor("bash_radius")


	local vPosition = hTarget:GetAbsOrigin()
	local vOrigin = hCaster:GetAbsOrigin()
	local vRightPosition = RotatePosition(hCaster:GetAbsOrigin(), QAngle(0, -25, 0), vPosition)
	local vLeftPosition = RotatePosition(hCaster:GetAbsOrigin(), QAngle(0, 25, 0), vPosition)



	----------------------------------------------------------------------------------------------------

	if hTarget:TriggerSpellAbsorb(self) then
		return nil
	end

	EmitSoundOn("Item.AbyssalBlade.Blink", hCaster)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/abyssal_blink_start.vpcf", PATTACH_ABSORIGIN, hCaster))
	FindClearSpaceForUnit(hCaster, vPosition - hCaster:GetForwardVector() * math.random(-100,100), false)
	Timers:CreateTimer(FrameTime(), function() ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items_fx/abyssal_blink_end.vpcf", PATTACH_ABSORIGIN, hCaster))end)
	EmitSoundOn("Ataraxia.Cast", hTarget)

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetOrigin(), hTarget, iRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _, hEnemy in pairs(hEnemies) do
		hEnemy:AddNewModifier(hCaster, self, "modifier_item_ataraxia_stun", {duration = flDuration * (1 - hEnemy:GetStatusResistance())})
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/ataraxia/ataraxia_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, hEnemy))
	end

	hCaster:AddNewModifier(hCaster, self, "modifier_item_ataraxia_cooldown", {duration = self:GetSpecialValueFor("bash_cooldown")})

	if hCaster:IsMeleeAttacker() then
		hCaster:AddNewModifier(hCaster, self, "modifier_item_ataraxia_harmonic_strikes", {duration = -1, bSingleAttack = 0}):SetStackCount(self:GetSpecialValueFor("swords"))
	end

end


function item_ataraxia:CreateSword(hTarget, nOffset)--vOrigin, vVelocity)
	local hCaster = self:GetCaster()
	local vOrigin = hCaster:GetAbsOrigin()
	local vPosition = hTarget:GetAbsOrigin()
	local vSpawnOrigin = vOrigin + (vPosition - vOrigin):Normalized() * -600
	local vOffsetPosition = RotatePosition(vOrigin, QAngle(0, nOffset, 0), vSpawnOrigin)

	local vDirection = vPosition - vOffsetPosition
	vDirection.z = 0
	vDirection = vDirection:Normalized()

	local hSwordProjectile = {
		Ability				= nil,
		EffectName			= "particles/items/ataraxia/ataraxia.vpcf",
		vSpawnOrigin		= vOffsetPosition,
		fDistance			= 120,
		fStartRadius		= 300,
		fEndRadius			= 300,
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + 10.0,
		bDeleteOnHit		= false,
		vVelocity			= vDirection * 75,
		bProvidesVision		= true,
		iVisionRadius 		= 120,
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	ProjectileManager:CreateLinearProjectile(hSwordProjectile)

	EmitSoundOnLocationWithCaster(vOffsetPosition, "Ataraxia.BladeSpawn", hCaster)
	local nCreationFX = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_shadowraze_end_smoke.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nCreationFX, 0, vOffsetPosition)
	ParticleManager:ReleaseParticleIndex(nCreationFX)

	local nCreationFX2 = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_shadowraze_ember.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nCreationFX2, 0, vOffsetPosition)
	ParticleManager:ReleaseParticleIndex(nCreationFX2)

	local nCreationFX3 = ParticleManager:CreateParticle("particles/units/heroes/hero_nevermore/nevermore_shadowraze_glow.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nCreationFX3, 0, vOffsetPosition)
	ParticleManager:ReleaseParticleIndex(nCreationFX3)


	local vLaunchPosition = vOffsetPosition + (vOrigin - vOffsetPosition):Normalized() * 100
	Timers:CreateTimer(120/77, function()
		self:LaunchSword(vLaunchPosition, vDirection*4000)
		EmitSoundOnLocationWithCaster(vLaunchPosition, "Ataraxia.Blades", hCaster)
	end)

end

function item_ataraxia:LaunchSword(vOrigin, vVelocity)
	local hCaster = self:GetCaster()

	local hSwordProjectile = {
		Ability				= self,
		EffectName			= "particles/items/ataraxia/ataraxia_launch.vpcf",
		vSpawnOrigin		= vOrigin,
		fDistance			= 1700,
		fStartRadius		= 50,
		fEndRadius			= 50,
		Source				= hCaster,
		bHasFrontalCone		= true,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + 10.0,
		bDeleteOnHit		= true,
		vVelocity			= vVelocity,
		bProvidesVision		= true,
		iVisionRadius 		= 120,
		iVisionTeamNumber 	= hCaster:GetTeamNumber(),
	}

	ProjectileManager:CreateLinearProjectile(hSwordProjectile)

end

function item_ataraxia:OnProjectileHit(hTarget, vLocation)
	self:GetCaster():PerformAttack(hTarget, false, true, true, true, false, false, true)
	return true
end

if modifier_item_ataraxia == nil then modifier_item_ataraxia = class({}) end


function modifier_item_ataraxia:IsHidden()		return true end
function modifier_item_ataraxia:IsPurgable()	return false end
function modifier_item_ataraxia:RemoveOnDeath()	return false end
function modifier_item_ataraxia:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end


function modifier_item_ataraxia:OnCreated()
	self.bash = false
	local hAbility = self:GetAbility()
	self.bash_radius = hAbility:GetSpecialValueFor("bash_radius")
	self.block_chance = hAbility:GetSpecialValueFor("block_chance")
	self.bonus_damage = hAbility:GetSpecialValueFor("bonus_damage")
	self.bonus_health = hAbility:GetSpecialValueFor("bonus_health")
	self.bash_cooldown = hAbility:GetSpecialValueFor("bash_cooldown")
	self.bash_duration = hAbility:GetSpecialValueFor("bash_duration")
	self.bonus_strength = hAbility:GetSpecialValueFor("bonus_strength")
	self.bash_chance_melee = hAbility:GetSpecialValueFor("bash_chance_melee")
	self.bonus_health_regen = hAbility:GetSpecialValueFor("bonus_health_regen")
	self.bash_chance_ranged = hAbility:GetSpecialValueFor("bash_chance_ranged")
	self.block_damage_melee = hAbility:GetSpecialValueFor("block_damage_melee")
	self.block_damage_ranged = hAbility:GetSpecialValueFor("block_damage_ranged")

	self.bonus_attack_speed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.bonus_intellect = hAbility:GetSpecialValueFor("bonus_intellect")
	self.bonus_mana_regen = hAbility:GetSpecialValueFor("bonus_mana_regen")

	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,
	}
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:GetModifierBonusStats_Strength()
	return self.bonus_strength
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:GetModifierHealthBonus()
	return self.bonus_health
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:GetModifierConstantHealthRegen()
	return self.bonus_health_regen
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:GetModifierConstantManaRegen()
	return self.bonus_mana_regen
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:GetModifierPhysical_ConstantBlock()
	if self:GetAbility() and RollPseudoRandom(self.block_chance, self:GetAbility()) then
		if self:GetParent():IsRangedAttacker() then
			return self.block_damage_ranged
		else
			return self.block_damage_melee
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_ataraxia:OnAttack(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()
		local sAttackerName = hAttacker:GetName()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if not hTarget.IsBuilding or hTarget:IsBuilding() or hTarget:IsOther() then
			return 0
		end

		if hAttacker:IsMonkeyClone() or sAttackerName == "npc_dota_hero_spirit_breaker" or sAttackerName == "npc_dota_hero_faceless_void" or sAttackerName == "npc_dota_hero_slardar" or hAttacker:IsIllusion() then
			return 0
		end

		if hAbility:GetSecondaryCharges() ~= 1 or hAttacker:HasModifier("modifier_item_ataraxia_cooldown") then
			return 0
		end

		if not self:GetParent():IsMeleeAttacker() then
			if RollPseudoRandom(self.bash_chance_ranged, hAbility) then
				self.bash = true
			end
		else
			if RollPseudoRandom(self.bash_chance_melee, hAbility) then
				self.bash = true
			end
		end
	end
end

function modifier_item_ataraxia:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if self.bash ~= true then
			return 0
		end

		self.bash = false

		hAttacker:AddNewModifier(hAttacker, hAbility, "modifier_item_ataraxia_cooldown", {duration = self.bash_cooldown})
		
		local damage_table = {
			ability = hAbility,
			attacker = hAttacker,
			victim = nil,
			damage = hAttacker:GetAverageTrueAttackDamage(nil) * hAbility:GetSpecialValueFor("major_attack_damage_pct") / 100,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
		}

		hTarget:EmitSound("DOTA_Item.SkullBasher")

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/ataraxia/ataraxia_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget))

		local enemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hTarget:GetOrigin(), hTarget, self.bash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #enemies > 0 then
			for _,enemy in pairs(enemies) do
				damage_table.victim = enemy
				ApplyDamage(damage_table)
				enemy:AddNewModifier(hAttacker, hAbility, "modifier_item_ataraxia_stun", {duration = self.bash_duration * (1 - enemy:GetStatusResistance())})
			end
		end
		if hAttacker:IsMeleeAttacker() then
			hAttacker:AddNewModifier(hAttacker, hAbility, "modifier_item_ataraxia_harmonic_strikes", {duration = -1, bSingleAttack = 1}):SetStackCount(1)
		end
	end
end

----------------------------------------------------------------------------------------------------
if modifier_item_ataraxia_stun == nil then modifier_item_ataraxia_stun = class({}) end


function modifier_item_ataraxia_stun:IsHidden()			return false end
function modifier_item_ataraxia_stun:IsStunDebuff()		return true end
function modifier_item_ataraxia_stun:IsPurgeException()	return true end
function modifier_item_ataraxia_stun:RemoveOnDeath()	return true end

function modifier_item_ataraxia_stun:OnCreated(kv)
	if not IsServer() then return 0 end
	local bashedFx = ParticleManager:CreateParticle("particles/items_fx/basher.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	ParticleManager:SetParticleControlEnt(bashedFx, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(bashedFx, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(bashedFx, 2, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetCaster():GetAbsOrigin(), true)
	if self:GetCaster():ScriptLookupAttachment( "attach_attack2" )~=0 then 
		ParticleManager:SetParticleControlEnt(bashedFx, 3, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetCaster():GetAbsOrigin(), true)
	end
	ParticleManager:ReleaseParticleIndex(bashedFx)
end

function modifier_item_ataraxia_stun:GetTexture()	
	return "item_ataraxia"
end

function modifier_item_ataraxia_stun:CheckState()	
	return {
		[MODIFIER_STATE_STUNNED] = true
	}
end

function modifier_item_ataraxia_stun:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}
end

function modifier_item_ataraxia_stun:GetOverrideAnimation()
	return ACT_DOTA_DISABLED
end

function modifier_item_ataraxia_stun:GetEffectName()
	return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_item_ataraxia_stun:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

--------------------------------------------------------------------------------------------------------

modifier_item_ataraxia_harmonic_strikes = modifier_item_ataraxia_harmonic_strikes or class({})

function modifier_item_ataraxia_harmonic_strikes:IsHidden() 		return false end
function modifier_item_ataraxia_harmonic_strikes:IsPurgable() 		return false end
function modifier_item_ataraxia_harmonic_strikes:RemoveOnDeath()	return true end

function modifier_item_ataraxia_harmonic_strikes:OnCreated(kv)
	local hAbility = self:GetAbility()
	if hAbility == nil then self:Destroy() end
	self.nAttackSpeed = hAbility:GetSpecialValueFor("harmonic_attack_speed")
	if IsServer() then
		self.nOffset = -60
		if kv.bSingleAttack == 1 then
			self.nOffset = self.nOffset + 30* RandomInt(0, 5)
		end
	end
end

function modifier_item_ataraxia_harmonic_strikes:DeclareFunctions()
	return 
	{
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_item_ataraxia_harmonic_strikes:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

function modifier_item_ataraxia_harmonic_strikes:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil then
			return 0
		end

		if not hAbility or not hAttacker:HasModifier("modifier_item_ataraxia") then
			self:Destroy()
			return
		end

		if params.no_attack_cooldown == true then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() then
			self:DecrementStackCount()
			if self:GetStackCount() == 0 then
				self:Destroy()
			end
		end

		hAbility:CreateSword(hTarget, self.nOffset)

		self:DecrementStackCount()
		self.nOffset = self.nOffset + 30

		if self:GetStackCount() == 0 then
			self:Destroy()
		end
	end
end

function modifier_item_ataraxia_harmonic_strikes:GetTexture()
	return "item_ataraxia_active"
end

function modifier_item_ataraxia_harmonic_strikes:GetStatusEffectName()
	return "particles/econ/items/lifestealer/lifestealer_immortal_backbone/status_effect_life_stealer_immortal_rage.vpcf"
end

--------------------------------------------------------------------------------------------------------


modifier_item_ataraxia_cooldown = modifier_item_ataraxia_cooldown or class({})

function modifier_item_ataraxia_cooldown:IsHidden() 		return true end
function modifier_item_ataraxia_cooldown:IsPurgable() 	return false end
function modifier_item_ataraxia_cooldown:RemoveOnDeath()	return true end

--------------------------------------------------------------------------------------------------------

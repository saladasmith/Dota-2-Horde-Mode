LinkLuaModifier( "modifier_item_horde_mjollnir", 			"items/item_horde_mjollnir.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier( "modifier_item_horde_mjollnir_static",		"items/item_horde_mjollnir.lua", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

if item_horde_mjollnir == nil then item_horde_mjollnir = class({}) end

------------------------------------------------------------------------------------------------

function item_horde_mjollnir:Precache(context)
	PrecacheResource("particle", "particles/items_fx/chain_lightning.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/mjollnir_shield.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/mjollnir_shield_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/mjollnir_shield_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/mjollnir_shield_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/mjollnir_shield_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/mjollnir_shield_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/mjollnir_shield_nemestice.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/mjollnir/mjollnir_shield_fall2022.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function item_horde_mjollnir:GetIntrinsicModifierName()
	return "modifier_item_horde_mjollnir"
end

-------------------------------------------------------------------------------------------------------------------------

function item_horde_mjollnir:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("static_duration")

	if hTarget:HasModifier("modifier_item_exalted_mjollnir_static") then
		hTarget:RemoveModifierByName("modifier_item_exalted_mjollnir_static")
	end

	hTarget:AddNewModifier(hCaster, self, "modifier_item_horde_mjollnir_static", {duration = flDuration})
	EmitSoundOn("DOTA_Item.Mjollnir.Activate", hTarget)
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_item_horde_mjollnir == nil then modifier_item_horde_mjollnir = class({}) end

function modifier_item_horde_mjollnir:IsHidden() 		return true end
function modifier_item_horde_mjollnir:IsPurgable() 		return false end
function modifier_item_horde_mjollnir:GetAttributes() 	return MODIFIER_ATTRIBUTE_MULTIPLE end
-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:OnCreated()
	if not self:GetAbility() then self:Destroy() return end

	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nBonusDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.nBonusAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nChance = hAbility:GetSpecialValueFor("chain_chance")
	self.nChainDamage = hAbility:GetSpecialValueFor("chain_damage")
	self.nStrikes = hAbility:GetSpecialValueFor("chain_strikes")
	self.nRadius = hAbility:GetSpecialValueFor("chain_radius")
	self.flDelay = hAbility:GetSpecialValueFor("chain_delay")
	self.nCooldown = hAbility:GetSpecialValueFor("chain_cooldown")
	
	if IsServer() then
		self.bInCooldown = false

		self.hDamageTable = {
			victim = nil, 
			attacker = hParent,
			damage = self.nChainDamage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = hAbility
		}

		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:OnDestroy()
	if IsServer() then
		for _, hModifier in pairs(self:GetParent():FindAllModifiersByName(self:GetName())) do
			hModifier:GetAbility():SetSecondaryCharges(_)
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:GetModifierPreAttack_BonusDamage()
	return self.nBonusDamage
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:GetModifierAttackSpeedBonus_Constant()
	return self.nBonusAttackSpeed
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target

		if hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if self.bInCooldown or hAttacker:HasModifier("modifier_item_exalted_mjollnir") or hAbility:GetSecondaryCharges() ~= 1 then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hAttacker:IsIllusion() then
			return 0
		end

		if RollPseudoRandom(self.nChance, hAbility) then
			self:Lightning(hAttacker, hTarget, self.nStrikes, true, {})

			self.bInCooldown = true
			Timers:CreateTimer(self.nCooldown, function()
				self.bInCooldown = false
			end)
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:Lightning(hOrigin, hVictim, nBounces, bMainTarget, hEnemies)
	if not hVictim then
		return 0
	end

	self.hDamageTable.victim = hVictim

    hEnemies[hVictim:entindex()] = true

	local nLightningFX = ParticleManager:CreateParticle(self:GetParent().maelstromFx or "particles/items_fx/chain_lightning.vpcf", PATTACH_ABSORIGIN_FOLLOW, hOrigin)
	ParticleManager:SetParticleControlEnt(nLightningFX, 0, hOrigin, PATTACH_POINT_FOLLOW, "attach_hitloc", hOrigin:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nLightningFX, 1, hVictim, PATTACH_POINT_FOLLOW, "attach_hitloc", hVictim:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nLightningFX)
	ApplyDamage(self.hDamageTable)

	if bMainTarget then
		EmitSoundOn("Item.Maelstrom.Chain_Lightning", hOrigin)
	else
		EmitSoundOn("Item.Maelstrom.Chain_Lightning.Jump", hVictim)
	end

	nBounces = nBounces - 1
	local hNextTarget = self:GetNextTarget(hVictim, hEnemies)

	if nBounces > 0 and hNextTarget then
		Timers:CreateTimer(self.flDelay, function() 
			self:Lightning(hVictim, hNextTarget, nBounces, false, hEnemies)
		end)
	else
		for i=0, #hEnemies do hEnemies[i]=nil end
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir:GetNextTarget(hOrigin, Victims)
	local hEnemies = FindUnitsInRadius(self:GetParent():GetTeamNumber(), hOrigin:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
	for _, hEnemy in pairs(hEnemies) do
		if Victims[hEnemy:entindex()] ~= true then
			return hEnemy
		end
	end

	return nil
end

-------------------------------------------------------------------------------------------------------------------------

if modifier_item_horde_mjollnir_static == nil then modifier_item_horde_mjollnir_static = class({}) end

function modifier_item_horde_mjollnir_static:IsHidden() 		return false end
function modifier_item_horde_mjollnir_static:IsPurgable() 		return true end
function modifier_item_horde_mjollnir_static:GetAttributes() 	return MODIFIER_ATTRIBUTE_NONE end
-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:OnCreated()
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nChance = hAbility:GetSpecialValueFor("static_chance")
	self.nStrikes = hAbility:GetSpecialValueFor("static_strikes")
	self.nStaticDamage = hAbility:GetSpecialValueFor("static_damage")
	self.nRadius = hAbility:GetSpecialValueFor("static_radius")
	self.nCooldown = hAbility:GetSpecialValueFor("static_cooldown")

	if IsServer() then
		local nShieldFX = ParticleManager:CreateParticle(hParent.shieldFx or "particles/items2_fx/mjollnir_shield.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
		self:AddParticle(nShieldFX, false, false, -1, false, false)

		EmitSoundOn("DOTA_Item.Mjollnir.Loop", hParent)

		self.bInCooldown = false

		self.hDamageTable = {
			victim = nil, 
			attacker = hParent,
			damage = self.nStaticDamage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = hAbility
		}
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()

		StopSoundOn("DOTA_Item.Mjollnir.Loop", hParent)
		EmitSoundOn("DOTA_Item.Mjollnir.DeActivate", hParent)
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:OnTooltip()
	return self.nChance
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:OnTooltip2()
	return self.nStrikes
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:OnTakeDamage(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.unit

		if hTarget == nil or hTarget ~= self:GetParent() or hAttacker == nil or hTarget == hAttacker or hAbility == nil then
			return 0
		end

		if self.bInCooldown or bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then
			return 0
		end

		if hAttacker:IsBuilding() or hAttacker:IsOther() then
			return 0
		end

		if RollPseudoRandom(self.nChance, self) then
			self:StaticLightning(hAttacker, self.nStrikes)
			
			self.bInCooldown = true
			Timers:CreateTimer(self.nCooldown, function()
				self.bInCooldown = false
			end)
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:StaticLightning(hVictim, nBounces)
	if not hVictim then
		return 0
	end
	
	local hParent = self:GetParent()
	local nDistance = (hParent:GetAbsOrigin() - hVictim:GetAbsOrigin()):Length2D()
	local pLightningFX = "particles/items_fx/chain_lightning.vpcf"
	local hTargets = {}

	if hParent.maelstromFx then
		pLightningFX = hParent.maelstromFx
	end

	self.hDamageTable.victim = hVictim

	EmitSoundOn("Item.Maelstrom.Chain_Lightning", hParent)


	ApplyDamage(self.hDamageTable)
	hTargets[hVictim:entindex()] = true

	local nLightningFX = ParticleManager:CreateParticle(pLightningFX, PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nLightningFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nLightningFX, 1, hVictim, PATTACH_POINT_FOLLOW, "attach_hitloc", hVictim:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nLightningFX)		
	EmitSoundOn("Item.Maelstrom.Chain_Lightning.Jump", hVictim)

	local hEnemies = FindUnitsInRadius(hParent:GetTeamNumber(), hParent:GetAbsOrigin(), hParent, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_ANY_ORDER, false)
	for _, hEnemy in pairs(hEnemies) do
		if hTargets[hEnemy:entindex()] ~= true and nBounces > 0 then
			self:StaticLightningJump(hEnemy, pLightningFX, hParent)
			hTargets[hEnemy:entindex()] = true

			nBounces = nBounces - 1
		end
	end
	for i=0, #hTargets do hTargets[i]=nil end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:StaticLightningJump(hEnemy, pLightningFX, hParent)
	self.hDamageTable.victim = hEnemy
	ApplyDamage(self.hDamageTable)

	local nLightningFX = ParticleManager:CreateParticle(pLightningFX, PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nLightningFX, 0, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(nLightningFX, 1, hEnemy, PATTACH_POINT_FOLLOW, "attach_hitloc", hEnemy:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(nLightningFX)
	EmitSoundOn("Item.Maelstrom.Chain_Lightning.Jump", hEnemy)
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_item_horde_mjollnir_static:GetStatusEffectName()
	return "particles/status_fx/status_effect_mjollnir_shield.vpcf"
end
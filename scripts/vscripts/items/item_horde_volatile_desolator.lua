LinkLuaModifier( "modifier_item_horde_volatile_desolator", 			"items/item_horde_volatile_desolator.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_volatile_desolator_debuff", 	"items/item_horde_volatile_desolator.lua", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------------------------------

if item_horde_volatile_desolator == nil then item_horde_volatile_desolator = class({}) end

if GameRules.DesoChargeKeeper == nil then
    GameRules.DesoChargeKeeper = {}
end

------------------------------------------------------------------------------------------

function item_horde_volatile_desolator:GetIntrinsicModifierName()
	return "modifier_item_horde_volatile_desolator" 
end

--------------------------------------------------------------------------------------------------------

if modifier_item_horde_volatile_desolator == nil then modifier_item_horde_volatile_desolator = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:IsHidden()		return true end
function modifier_item_horde_volatile_desolator:IsPurgable()		return false end
function modifier_item_horde_volatile_desolator:RemoveOnDeath()	return false end
function modifier_item_horde_volatile_desolator:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nDamage = hAbility:GetSpecialValueFor("bonus_damage")
	self.flDuration = hAbility:GetSpecialValueFor("corruption_duration")
	self.nKillBonus = hAbility:GetSpecialValueFor("bonus_damage_per_kill")
	self.nRequiredKills = hAbility:GetSpecialValueFor("kills_per_step")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")

	if IsServer() then
		if hParent:IsRealHero() and not hParent:IsTempestDouble() and not GameRules.DesoChargeKeeper[hParent:GetPlayerOwnerID()] then
			GameRules.DesoChargeKeeper[hParent:GetPlayerOwnerID()] = 0
		end
		
		if hParent:IsRealHero() and hAbility:GetCurrentCharges() == 0 then
			hAbility:SetCurrentCharges(math.min(self.nMaxDamage, GameRules.DesoChargeKeeper[hParent:GetPlayerOwnerID()]))
		end

		self.nStreak = 0
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_DEATH
	}

	return hFunctions
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:GetModifierProjectileName()
	if self:CanUseProjectile() then
		return "particles/items_fx/desolator_projectile.vpcf"
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:GetModifierPreAttack_BonusDamage()
	return self.nDamage + self:GetAbility():GetCurrentCharges()
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil or hAttacker:IsIllusion() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_volatile_desolator_debuff", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})
		EmitSoundOn("Item_Desolator.Target", hTarget)
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:OnDeath(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local hAbility = self:GetAbility()

		if hAttacker == nil or hTarget == nil or hAbility == nil or hAttacker ~= self:GetParent() then
			return 0
		end

		if hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end

		local nCharges = hAbility:GetCurrentCharges()
		self.nStreak = self.nStreak + 1

		if nCharges < self.nMaxDamage and self.nStreak == self.nRequiredKills then
			self.nStreak = 0
			hAbility:SetCurrentCharges(math.min(nCharges + self.nKillBonus, self.nMaxDamage))
			if hAttacker:IsRealHero() then
				GameRules.DesoChargeKeeper[hAttacker:GetPlayerOwnerID()] = hAbility:GetCurrentCharges()
			end
		end
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator:CanUseProjectile()
	local hAttacker = self:GetParent()

	if hAttacker:HasModifier("modifier_item_horde_lance") then
		local hModifier = hAttacker:FindModifierByName("modifier_item_horde_lance")
		if hModifier.split_shot_target == true and not hModifier.global_apply_modifiers then 
			return false
		end
	end

	return true
end

--------------------------------------------------------------------------------------------------------

if modifier_item_horde_volatile_desolator_debuff == nil then modifier_item_horde_volatile_desolator_debuff = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator_debuff:IsHidden()		return false end
function modifier_item_horde_volatile_desolator_debuff:IsDebuff()		return true end
function modifier_item_horde_volatile_desolator_debuff:IsPurgable()		return true end
function modifier_item_horde_volatile_desolator_debuff:RemoveOnDeath()	return true end
function modifier_item_horde_volatile_desolator_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator_debuff:OnCreated()
	self.nReduction = -self:GetAbility():GetSpecialValueFor("corruption_armor")
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator_debuff:DeclareFunctions()
	return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator_debuff:GetModifierPhysicalArmorBonus()
	return self.nReduction
end

------------------------------------------------------------------------------------------

function modifier_item_horde_volatile_desolator_debuff:GetTexture()	
	return "item_volatile_desolator"
end
LinkLuaModifier( "modifier_item_horde_mind_breaker", 			"items/item_horde_mind_breaker.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_item_horde_mind_breaker_silence", 	"items/item_horde_mind_breaker.lua", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------

if item_horde_mind_breaker == nil then item_horde_mind_breaker = class({}) end

--------------------------------------------------------------------------------

function item_horde_mind_breaker:GetIntrinsicModifierName()
	return "modifier_item_horde_mind_breaker" 
end

--------------------------------------------------------------------------------

if modifier_item_horde_mind_breaker == nil then modifier_item_horde_mind_breaker = class({}) end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker:IsHidden()		return true end
function modifier_item_horde_mind_breaker:IsPurgable()		return false end
function modifier_item_horde_mind_breaker:RemoveOnDeath()	return false end
function modifier_item_horde_mind_breaker:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker:OnCreated(kv)
	if not self:GetAbility() then self:Destroy() return end

	local hAbility = self:GetAbility()

	self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.nMagicDamage = hAbility:GetSpecialValueFor("magic_damage")
	self.flDuration = hAbility:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_MAGICAL,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker:GetModifierProcAttack_BonusDamage_Magical()
	return self.nMagicDamage
end 

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker:OnAttackLanded(params)
	if IsServer() then
		local hAbility = self:GetAbility()
		local hAttacker = params.attacker
		local hTarget = params.target

		if hAttacker ~= self:GetParent() or not hTarget or not hAbility then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:IsMagicImmune() then
			return 0
		end

		if hAttacker:IsIllusion() or hAttacker:IsMonkeyClone() or not hAbility:IsCooldownReady() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_horde_mind_breaker_silence", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})
		hAbility:UseResources(false, false, false, true)
	end
end

----------------------------------------------------------------------------------------------------

if modifier_item_horde_mind_breaker_silence == nil then modifier_item_horde_mind_breaker_silence = class({}) end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker_silence:IsPurgable()		return false end
function modifier_item_horde_mind_breaker_silence:RemoveOnDeath()	return false end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker_silence:GetTexture()	
	return "item_mind_breaker"
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker_silence:CheckState()
	return {[MODIFIER_STATE_SILENCED] = true}
end

----------------------------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker_silence:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker_silence:GetEffectName()
	return "particles/generic_gameplay/generic_silence.vpcf"
end

--------------------------------------------------------------------------------

function modifier_item_horde_mind_breaker_silence:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end
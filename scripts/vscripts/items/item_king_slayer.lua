LinkLuaModifier("modifier_item_king_slayer", 		"items/item_king_slayer.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_king_slayer_debuff", "items/item_king_slayer.lua", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------
--	Item Definition
-----------------------------------------------------------------------------------------------------------
if item_king_slayer == nil then item_king_slayer = class({}) end

function item_king_slayer:GetIntrinsicModifierName()
	return "modifier_item_king_slayer" 
end


function item_king_slayer:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	EmitSoundOn("DOTA_Item.BlackKingBar.Activate", hCaster)
	hCaster:AddNewModifier(hCaster, self, "modifier_black_king_bar_immune", {duration = flDuration})
end

if modifier_item_king_slayer == nil then modifier_item_king_slayer = class({}) end


function modifier_item_king_slayer:IsHidden()		return true end
function modifier_item_king_slayer:IsPurgable()		return false end
function modifier_item_king_slayer:RemoveOnDeath()	return false end
function modifier_item_king_slayer:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_king_slayer:OnCreated()
	local hAbility = self:GetAbility()
	self.bonus_damage = hAbility:GetSpecialValueFor("bonus_damage")
	self.bonus_attack_speed = hAbility:GetSpecialValueFor("bonus_attack_speed")
	self.bonus_magical_armor = hAbility:GetSpecialValueFor("bonus_magical_armor")
	self.debuff_duration = hAbility:GetSpecialValueFor("debuff_duration")
end

function modifier_item_king_slayer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_item_king_slayer:GetModifierPreAttack_BonusDamage()
	return self.bonus_damage
end

function modifier_item_king_slayer:GetModifierAttackSpeedBonus_Constant()
	return self.bonus_attack_speed
end

function modifier_item_king_slayer:GetModifierMagicalResistanceBonus()
	return self.bonus_magical_armor
end


function modifier_item_king_slayer:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
			return 0
		end

		if hAttacker:IsBuilding() or hAttacker:IsOther() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, hAbility, "modifier_item_king_slayer_debuff", {duration = self.debuff_duration})
	end
end

----------------------------------------------------------------------------------------------------
if modifier_item_king_slayer_debuff == nil then modifier_item_king_slayer_debuff = class({}) end


function modifier_item_king_slayer_debuff:IsPurgable()		return true end
function modifier_item_king_slayer_debuff:RemoveOnDeath()	return true end
function modifier_item_king_slayer_debuff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_king_slayer_debuff:GetTexture()	
	return "item_king_slayer"
end

function modifier_item_king_slayer_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE
	}
end

function modifier_item_king_slayer_debuff:GetModifierSpellAmplify_Percentage()	
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("spell_amp_debuff")
	end
end

function modifier_item_king_slayer_debuff:GetEffectName()
	return "particles/items3_fx/mage_slayer_debuff.vpcf"
end

function modifier_item_king_slayer_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end
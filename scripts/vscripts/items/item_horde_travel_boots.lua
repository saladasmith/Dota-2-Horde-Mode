LinkLuaModifier( "modifier_item_horde_travel_boots", "items/item_horde_travel_boots", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------------

if item_horde_travel_boots == nil then item_horde_travel_boots = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_travel_boots:GetIntrinsicModifierName()
	return "modifier_item_horde_travel_boots" 
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_travel_boots == nil then modifier_item_horde_travel_boots = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots:IsHidden()		return true end
function modifier_item_horde_travel_boots:IsPurgable()		return false end
function modifier_item_horde_travel_boots:RemoveOnDeath()	return false end
function modifier_item_horde_travel_boots:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots:OnCreated()
	local ability = self:GetAbility()
	local parent = self:GetParent()

	if not ability then return end

	self.bonus_movement_speed = ability:GetSpecialValueFor("bonus_movement_speed")
	
	if not IsServer() or ability.sold_extra_scrolls then return end

	local tp_scrolls = parent:FindItemInInventory("item_horde_tpscroll")

	if tp_scrolls and not tp_scrolls.is_free_tp then
		parent:SellItem(tp_scrolls)
	end

	local new_tp = parent:AddItemByName("item_horde_tpscroll")
	new_tp.is_free_tp = true
	new_tp:SetCurrentCharges(1)

	ability.sold_extra_scrolls = true
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end
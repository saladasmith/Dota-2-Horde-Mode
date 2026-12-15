LinkLuaModifier( "modifier_item_horde_travel_boots_2", "items/item_horde_travel_boots_2", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------------

if item_horde_travel_boots_2 == nil then item_horde_travel_boots_2 = class({}) end

-----------------------------------------------------------------------------------------------------------

function item_horde_travel_boots_2:GetIntrinsicModifierName()
	return "modifier_item_horde_travel_boots_2" 
end

-----------------------------------------------------------------------------------------------------------

if modifier_item_horde_travel_boots_2 == nil then modifier_item_horde_travel_boots_2 = class({}) end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots_2:IsHidden()			return true end
function modifier_item_horde_travel_boots_2:IsPurgable()		return false end
function modifier_item_horde_travel_boots_2:RemoveOnDeath()		return false end
function modifier_item_horde_travel_boots_2:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots_2:OnCreated()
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

function modifier_item_horde_travel_boots_2:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_horde_travel_boots_2:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement_speed
end
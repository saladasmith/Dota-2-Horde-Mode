LinkLuaModifier( "modifier_item_ataraxia", "items/item_ataraxia.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if item_ataraxia == nil then
	item_ataraxia = class({})
end
function item_ataraxia:GetIntrinsicModifierName()
	return "modifier_item_ataraxia"
end
---------------------------------------------------------------------
--Modifiers
if modifier_item_ataraxia == nil then
	modifier_item_ataraxia = class({})
end
function modifier_item_ataraxia:OnCreated(params)
	if IsServer() then
	end
end
function modifier_item_ataraxia:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_item_ataraxia:OnDestroy()
	if IsServer() then
	end
end
function modifier_item_ataraxia:DeclareFunctions()
	return {
	}
end
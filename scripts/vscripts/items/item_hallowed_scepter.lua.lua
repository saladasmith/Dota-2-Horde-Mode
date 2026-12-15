LinkLuaModifier( "modifier_item_hallowed_scepter", "items/item_hallowed_scepter.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if item_hallowed_scepter == nil then
	item_hallowed_scepter = class({})
end
function item_hallowed_scepter:GetIntrinsicModifierName()
	return "modifier_item_hallowed_scepter"
end
---------------------------------------------------------------------
--Modifiers
if modifier_item_hallowed_scepter == nil then
	modifier_item_hallowed_scepter = class({})
end
function modifier_item_hallowed_scepter:OnCreated(params)
	if IsServer() then
	end
end
function modifier_item_hallowed_scepter:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_item_hallowed_scepter:OnDestroy()
	if IsServer() then
	end
end
function modifier_item_hallowed_scepter:DeclareFunctions()
	return {
	}
end
LinkLuaModifier( "modifier_midnight_pulse", "heroes/hero_enigma/midnight_pulse.lua.lua", LUA_MODIFIER_MOTION_NONE )
--Abilities
if midnight_pulse == nil then
	midnight_pulse = class({})
end
function midnight_pulse:GetIntrinsicModifierName()
	return "modifier_midnight_pulse"
end
---------------------------------------------------------------------
--Modifiers
if modifier_midnight_pulse == nil then
	modifier_midnight_pulse = class({})
end
function modifier_midnight_pulse:OnCreated(params)
	if IsServer() then
	end
end
function modifier_midnight_pulse:OnRefresh(params)
	if IsServer() then
	end
end
function modifier_midnight_pulse:OnDestroy()
	if IsServer() then
	end
end
function modifier_midnight_pulse:DeclareFunctions()
	return {
	}
end
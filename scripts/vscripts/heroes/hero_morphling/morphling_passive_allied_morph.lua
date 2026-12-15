LinkLuaModifier("modifier_morphling_passive_allied_morph", "heroes/hero_morphling/morphling_passive_allied_morph.lua", LUA_MODIFIER_MOTION_NONE)

--needs more work

--------------------------------------------------------------------------------------------------------------------------------
morphling_passive_allied_morph = class({})


function morphling_passive_allied_morph:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

function morphling_passive_allied_morph:GetIntrinsicModifierName()
    return "modifier_morphling_passive_allied_morph"
end
--------------------------------------------------------------------------------------------------------------------------------


modifier_morphling_passive_allied_morph = modifier_morphling_passive_allied_morph or class({})

function modifier_morphling_passive_allied_morph:IsHidden()			return true end
function modifier_morphling_passive_allied_morph:IsPurgable()		return false end
function modifier_morphling_passive_allied_morph:IsPurgeException()	return false end
function modifier_morphling_passive_allied_morph:IsPermanent()		return true end
function modifier_morphling_passive_allied_morph:RemoveOnDeath()	return false end
function modifier_morphling_passive_allied_morph:GetAttributes()	return MODIFIER_ATTRIBUTE_PERMANENT end

function modifier_morphling_passive_allied_morph:OnCreated(kv)
	if IsServer() then
		if self:GetParent():GetName() ~= "npc_dota_hero_morphling" then
			self:Destroy()
		end
	end
end

function modifier_morphling_passive_allied_morph:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_IS_SCEPTER,
	}

	return funcs
end

function modifier_morphling_passive_allied_morph:GetModifierScepter()
	return 1
end



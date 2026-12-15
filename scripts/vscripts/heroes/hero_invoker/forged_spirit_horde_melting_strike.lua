LinkLuaModifier("modifier_forged_spirit_horde_melting_strike", 			"heroes/hero_invoker/forged_spirit_horde_melting_strike.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_forged_spirit_horde_melting_strike_debuff", 	"heroes/hero_invoker/forged_spirit_horde_melting_strike.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

forged_spirit_horde_melting_strike = class({})
--------------------------------------------------------------------------------

function forged_spirit_horde_melting_strike:Spawn()
    if IsServer() then
		local hCaster = self:GetCaster()
		local hOwner = hCaster:GetOwner()
		local hExortAbility = hOwner:FindAbilityByName("invoker_exort")

		if not hExortAbility then
			local hHeroes = HeroList:GetAllHeroes()
			for _, hAlly in pairs(hHeroes) do
				if hAlly:GetName() == "npc_dota_hero_invoker" then
					hExortAbility = hAlly:FindAbilityByName("invoker_exort")
					break
				end
			end
		end

		if hExortAbility then
			self:SetLevel(hExortAbility:GetLevel() - 1)
		end

		if hOwner:HasScepter() then
			self:UpgradeAbility(true)
		end
	end

end

--------------------------------------------------------------------------------

function forged_spirit_horde_melting_strike:GetIntrinsicModifierName()
    return "modifier_forged_spirit_horde_melting_strike"
end

--------------------------------------------------------------------------------


modifier_forged_spirit_horde_melting_strike = class({})

function modifier_forged_spirit_horde_melting_strike:IsPurgable()	return false end
function modifier_forged_spirit_horde_melting_strike:IsHidden()		return true end
--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.flDuration = hAbility:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target

		if hAttacker ~= self:GetParent() or hTarget:IsBuilding() or hTarget:IsMagicImmune() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker:GetOwner(), self:GetAbility(), "modifier_forged_spirit_horde_melting_strike_debuff", {duration = self.flDuration * (1 - hTarget:GetStatusResistance())})
	end
end

--------------------------------------------------------------------------------

modifier_forged_spirit_horde_melting_strike_debuff = class({})

function modifier_forged_spirit_horde_melting_strike_debuff:IsPurgable()	return false end
--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike_debuff:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()
	self.flArmor = hAbility:GetSpecialValueFor("armor_removed") * -1
	self.nMaxCount = hAbility:GetSpecialValueFor("max_stacks")

	if IsServer() then
		self:SetStackCount(1)
	end
end

--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike_debuff:OnRefresh(kv)
	if IsServer() then
		self:SetStackCount(math.min(self:GetStackCount() + 1, self.nMaxCount))
	end
end

--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike_debuff:DeclareFunctions()
	local funcs =	{
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_forged_spirit_horde_melting_strike_debuff:GetModifierPhysicalArmorBonus()
	return self.flArmor * self:GetStackCount()
end
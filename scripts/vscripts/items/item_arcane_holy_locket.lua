LinkLuaModifier("modifier_item_arcane_holy_locket", 		"items/item_arcane_holy_locket", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------------------------

dBossList = {
    ["npc_dota_creature_beast"] = true,
    ["npc_dota_creature_king_golem"] = true,
    ["npc_dota_creature_king_zombie"] = true,
    ["npc_dota_creature_king_spider"] = true,
    ["npc_dota_creature_roshan_boss"] = true,
    ["npc_dota_creature_big_nyx"] = true,
    ["npc_dota_creature_big_bear"] = true,
    ["npc_dota_creature_big_satyr"] = true,
    ["npc_dota_creature_ogre_boss"] = true,
    ["npc_dota_creature_stump"] = true,
    ["npc_dota_creature_king_treant"] = true,
    ["npc_dota_creature_great_hound"] = true,
    ["npc_dota_creature_disco_pony"] = true,
    ["npc_dota_creature_tiny_boss"] = true,
    ["npc_dota_creature_big_ghost"] = true,
    ["npc_dota_centaur_boss"] = true,
    ["npc_dota_creature_troll_warlord_boss"] = true,
    ["npc_dota_creature_fuck_you"] = true,
    ["npc_dota_creature_primordial_lifeform"] = true,
    ["npc_dota_creature_map_boss"] = true,
    ["npc_dota_creature_map_boss_2"] = true,
    ["npc_dota_creature_map_boss_legion"] = true
}

--------------------------------------------------------------------------------------------------

if GameRules.StickChargeKeeper == nil then
    GameRules.StickChargeKeeper = {}
end

--------------------------------------------------------------------------------------------------

if item_arcane_holy_locket == nil then item_arcane_holy_locket = class({}) end

--------------------------------------------------------------------------------------------------

function item_arcane_holy_locket:GetIntrinsicModifierName()
	return "modifier_item_arcane_holy_locket" 
end

--------------------------------------------------------------------------------------------------

function item_arcane_holy_locket:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local charges = self:GetCurrentCharges()
	local heal = self:GetSpecialValueFor("restore_per_charge")

	target:Heal(charges * heal, caster)
	target:GiveMana(charges * heal)

	self:SetCurrentCharges(0)
	caster.stickCharges = 0

	EmitSoundOn("DOTA_Item.MagicWand.Activate", target)
	local effect = ParticleManager:CreateParticle("particles/items2_fx/magic_wand.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:SetParticleControlEnt(effect, 0, target, PATTACH_CUSTOMORIGIN, "attach_hitloc", target:GetOrigin(), true)
	ParticleManager:SetParticleControl(effect, 1, Vector(target:GetModelRadius(),0,0))
	ParticleManager:ReleaseParticleIndex(effect)
end

--------------------------------------------------------------------------------------------------

if modifier_item_arcane_holy_locket == nil then modifier_item_arcane_holy_locket = class({}) end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:IsHidden()				return true  end
function modifier_item_arcane_holy_locket:IsPurgable()				return false end
function modifier_item_arcane_holy_locket:RemoveOnDeath()			return false end
function modifier_item_arcane_holy_locket:GetAttributes()			return MODIFIER_ATTRIBUTE_MULTIPLE end
function modifier_item_arcane_holy_locket:AllowIllusionDuplicate() 	return false end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:OnCreated()
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	if IsServer() then
		if hParent.IsIllusion and hParent:IsIllusion() then
			self:Destroy()
			return
		end

		if hParent:IsRealHero() and not hParent:IsClone() and not hParent:HasModifier("modifier_arc_warden_tempest_double") and not GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] then
			GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] = 0
		end

		if not hAbility.charges then
			hAbility.charges = GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] or 0
		end

		hAbility:SetCurrentCharges(hAbility.charges)
		
		self:StartIntervalThink(hAbility:GetSpecialValueFor("charge_gain_timer"))
	end
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:OnIntervalThink()
	if not IsServer() then return end
	local charges = self:GetAbility():GetCurrentCharges()
	local maxCharges = self:GetAbility():GetSpecialValueFor("max_charges")
	if charges < maxCharges then
		self:GetAbility():SetCurrentCharges(charges+1)
	end
	self:GetAbility().charges = self:GetAbility():GetCurrentCharges()
	GameRules.StickChargeKeeper[self:GetParent():GetPlayerOwnerID()] = self:GetAbility():GetCurrentCharges()
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS, 
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_SOURCE,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_EVENT_ON_ABILITY_EXECUTED,
		
	}
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:OnAbilityExecuted(event)
	if not IsServer() then return end
	local hCaster = event.unit
	local hAbility = event.ability

	if hCaster ~= self:GetParent() or not hAbility:IsItem() or not self:IsRefreshingItem(hAbility:GetName()) then return end

	hAbility = self:GetAbility()

	local nMaxCharges = hAbility:GetSpecialValueFor("max_charges")

	hAbility:SetCurrentCharges(nMaxCharges)
	hAbility.charges = hAbility:GetCurrentCharges()
	GameRules.StickChargeKeeper[hCaster:GetPlayerOwnerID()] = hAbility:GetCurrentCharges()
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:IsRefreshingItem(sName)
	return sName == "item_refresher" or sName == "item_refresher_shard" or sName == "item_hallowed_scepter"
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierBonusStats_Agility()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_all_stats")
	end
end 

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierBonusStats_Strength()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_all_stats")
	end
end 

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierBonusStats_Intellect()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_all_stats")
	end
end 

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierHealthBonus()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_health")
	end
end 

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierManaBonus()
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("bonus_mana")
	end
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierHealAmplify_PercentageSource(params)
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("heal_increase")
	end
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:GetModifierHealAmplify_PercentageTarget(params)
	if self:GetAbility() then
		return self:GetAbility():GetSpecialValueFor("heal_increase")
	end
end

--------------------------------------------------------------------------------------------------

function modifier_item_arcane_holy_locket:OnDeath( params )
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local hUnit = params.unit

		if hParent:GetTeamNumber() == hUnit:GetTeamNumber() or hUnit:IsBuilding() then
			return 0
		end

		local exists = dBossList[hUnit:GetUnitName()]
		local distance = CalcDistanceBetweenEntityOBB(hUnit, hParent)

		if distance > hAbility:GetSpecialValueFor("charge_radius") then
			return 0
		end

		local charges = hAbility:GetCurrentCharges()
		local maxCharges = hAbility:GetSpecialValueFor("max_charges")

		if charges < maxCharges then
			if exists ~= nil then
				if charges + hAbility:GetSpecialValueFor("boss_charge") < maxCharges then
					hAbility:SetCurrentCharges(charges+hAbility:GetSpecialValueFor("boss_charge"))
				else
					hAbility:SetCurrentCharges(maxCharges)
				end
			else
				hAbility:SetCurrentCharges(charges + hAbility:GetSpecialValueFor("enemy_death_charge"))
			end
		end
		hAbility.charges = hAbility:GetCurrentCharges()

		if hParent.GetPlayerOwnerID then
			GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] = hAbility:GetCurrentCharges()
		end
	end
end
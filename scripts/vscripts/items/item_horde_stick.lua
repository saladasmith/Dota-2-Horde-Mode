LinkLuaModifier( "modifier_item_horde_stick", "items/item_horde_stick.lua", LUA_MODIFIER_MOTION_NONE )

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

if GameRules.StickChargeKeeper == nil then
    GameRules.StickChargeKeeper = {}
end

if item_horde_stick == nil then item_horde_stick = class({}) end
item_horde_magic_wand = item_horde_stick
item_horde_magic_stick = item_horde_stick




function item_horde_stick:GetIntrinsicModifierName()
	return "modifier_item_horde_stick" 
end

function item_horde_stick:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local charges = self:GetCurrentCharges()
	local heal = self:GetSpecialValueFor("restore_per_charge")
	local pfx = "particles/items2_fx/magic_stick.vpcf"
	local sfx = "DOTA_Item.MagicStick.Activate"

	if self:GetSpecialValueFor("bonus_all_stats") > 0 then 
		pfx = "particles/items2_fx/magic_wand.vpcf"
		sfx = "DOTA_Item.MagicWand.Activate" 
	end

	caster:Heal(charges * heal, caster)
	caster:GiveMana(charges * heal)
	self:SetCurrentCharges(0)
	self.charges = 0
	if not caster:IsClone() and not caster:HasModifier("modifier_arc_warden_tempest_double") then
		GameRules.StickChargeKeeper[caster:GetPlayerOwnerID()] = 0
	end

	EmitSoundOn(sfx, caster)
	local effect = ParticleManager:CreateParticle(pfx, PATTACH_ABSORIGIN_FOLLOW, caster)
	ParticleManager:SetParticleControlEnt(effect, 0, caster, PATTACH_CUSTOMORIGIN, "attach_hitloc", caster:GetOrigin(), true)
	ParticleManager:SetParticleControl(effect, 1, Vector(caster:GetModelRadius(),0,0))
	ParticleManager:ReleaseParticleIndex(effect)
end



if modifier_item_horde_stick == nil then modifier_item_horde_stick = class({}) end

function modifier_item_horde_stick:IsHidden()		return true  end
function modifier_item_horde_stick:IsPurgable()		return false end
function modifier_item_horde_stick:RemoveOnDeath()	return false end
function modifier_item_horde_stick:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_horde_stick:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.bonus_all_stats = hAbility:GetSpecialValueFor("bonus_all_stats")
	
	if IsServer() then
		if hParent:IsRealHero() and not hParent:IsClone() and not hParent:HasModifier("modifier_arc_warden_tempest_double") and not GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] then
			GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] = 0
		end

		if not hAbility.charges then 
			hAbility.charges = GameRules.StickChargeKeeper[hParent:GetPlayerOwnerID()] or 0
		end

		hAbility:SetCurrentCharges(hAbility.charges)
	end
end

function modifier_item_horde_stick:DeclareFunctions()
	if self:GetParent().IsIllusion and self:GetParent():IsIllusion() then
		return {
			MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
			MODIFIER_PROPERTY_STATS_STRENGTH_BONUS, 
			MODIFIER_PROPERTY_STATS_INTELLECT_BONUS
		}
	else
		return {
			MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
			MODIFIER_PROPERTY_STATS_STRENGTH_BONUS, 
			MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
			MODIFIER_EVENT_ON_DEATH
		}
	end
end

function modifier_item_horde_stick:GetModifierBonusStats_Agility()
	return self.bonus_all_stats
end 

function modifier_item_horde_stick:GetModifierBonusStats_Strength()
	return self.bonus_all_stats
end 

function modifier_item_horde_stick:GetModifierBonusStats_Intellect()
	return self.bonus_all_stats
end 


function modifier_item_horde_stick:OnDeath( params )
	if not IsServer() then return end
	local parent = self:GetParent()

	local ability = self:GetAbility()
	if parent:GetTeamNumber()==params.unit:GetTeamNumber() then return end
	if params.unit:IsBuilding() then return end
	local exists = dBossList[params.unit:GetUnitName()]
	local distance = CalcDistanceBetweenEntityOBB(params.unit, parent)
	if distance > ability:GetSpecialValueFor("charge_radius") then return end
	local charges = ability:GetCurrentCharges()
	local maxCharges = ability:GetSpecialValueFor("max_charges")
	if charges < maxCharges then
		if exists ~= nil then
			if charges + ability:GetSpecialValueFor("boss_charge") < maxCharges then
				ability:SetCurrentCharges(charges+ability:GetSpecialValueFor("boss_charge"))
			else
				ability:SetCurrentCharges(maxCharges)
			end
		else
			ability:SetCurrentCharges(charges+1)
		end
	end
	ability.charges = ability:GetCurrentCharges()
	GameRules.StickChargeKeeper[parent:GetPlayerOwnerID()] = ability:GetCurrentCharges()
end
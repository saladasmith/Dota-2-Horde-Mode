require("libraries/popups")

------------------------------------------------------------------------------------------

LinkLuaModifier("modifier_item_horde_guardian_greaves_aura", 		"items/item_horde_guardian_greaves", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_guardian_greaves_aura_buff", 	"items/item_horde_guardian_greaves", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_guardian_greaves_noheal", 		"items/item_horde_guardian_greaves", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------
	
if item_horde_guardian_greaves == nil then item_horde_guardian_greaves = class({}) end

------------------------------------------------------------------------------------------

function item_horde_guardian_greaves:Precache(context)
	PrecacheResource("particle", "particles/items3_fx/warmage.vpcf", context)
	PrecacheResource("particle", "particles/items3_fx/warmage_recipient.vpcf", context)
	PrecacheResource("particle", "particles/items3_fx/warmage_recipient_nonhero.vpcf", context)
end

------------------------------------------------------------------------------------------

function item_horde_guardian_greaves:GetIntrinsicModifierName()
	return "modifier_item_horde_guardian_greaves_aura"
end

------------------------------------------------------------------------------------------

function item_horde_guardian_greaves:OnSpellStart()
	local caster = self:GetCaster()
	local replenish_health = self:GetSpecialValueFor("replenish_health")
	local replenish_mana = self:GetSpecialValueFor("replenish_mana")
	local replenish_radius = self:GetSpecialValueFor("replenish_radius")
	local healPfx = "particles/items3_fx/warmage.vpcf"
	local healRecipientPfx = "particles/items3_fx/warmage_recipient.vpcf"
	local healRecipientCreepPfx = "particles/items3_fx/warmage_recipient_nonhero.vpcf"

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(healPfx, PATTACH_ABSORIGIN_FOLLOW, caster))
	EmitSoundOn("Item.GuardianGreaves.Activate", caster)

	local allies = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), caster, replenish_radius, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD, FIND_ANY_ORDER, false)
	if #allies > 0 then
		for _,ally in pairs(allies) do
			ally:GiveMana(replenish_mana)
			PopupMana(ally, replenish_mana)
			if not ally:HasModifier("modifier_item_horde_guardian_greaves_noheal") and not ally:HasModifier("modifier_item_horde_mekansm_noheal") and not ally:HasModifier("modifier_item_arcane_guardian_greaves_noheal") then
				ally:Heal(replenish_health, caster)
				ally:AddNewModifier(caster, self, "modifier_item_horde_guardian_greaves_noheal", {duration = (self:GetCooldown(self:GetLevel()) * caster:GetCooldownReduction())-1})
				PopupHealing(ally, replenish_health)
				EmitSoundOn("Item.GuardianGreaves.Target", ally)
				if ally:IsHero() or ally:IsConsideredHero() then
					ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(healRecipientPfx, PATTACH_ABSORIGIN_FOLLOW, ally))
				else
					ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(healRecipientCreepPfx, PATTACH_ABSORIGIN_FOLLOW, ally))
				end
			end
		end
	end

	caster:Purge(false, true, false, false, false)
end

------------------------------------------------------------------------------------------

if modifier_item_horde_guardian_greaves_aura == nil then modifier_item_horde_guardian_greaves_aura = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:IsHidden() 		return true end
function modifier_item_horde_guardian_greaves_aura:IsPurgable() 	return false end
function modifier_item_horde_guardian_greaves_aura:RemoveOnDeath() 	return false end
function modifier_item_horde_guardian_greaves_aura:GetAttributes()	return MODIFIER_ATTRIBUTE_MULTIPLE end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local ability = self:GetAbility()
	self.bonus_movement = ability:GetSpecialValueFor("bonus_movement")
	self.mana_regen = ability:GetSpecialValueFor("mana_regen")
	self.bonus_armor = ability:GetSpecialValueFor("bonus_armor")
	self.bonus_mana = ability:GetSpecialValueFor("bonus_mana")
	self.aura_radius = ability:GetSpecialValueFor("aura_radius")
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:GetModifierManaBonus()
	return self.bonus_mana
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:GetModifierConstantManaRegen()
	return self.mana_regen
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura:IsAura() 					return true end
function modifier_item_horde_guardian_greaves_aura:IsAuraActiveOnDeath()		return false end
function modifier_item_horde_guardian_greaves_aura:GetAuraRadius()				return self.aura_radius end
function modifier_item_horde_guardian_greaves_aura:GetAuraSearchFlags()			return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_horde_guardian_greaves_aura:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_horde_guardian_greaves_aura:GetAuraSearchType()			return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER end
function modifier_item_horde_guardian_greaves_aura:GetModifierAura()			return "modifier_item_horde_guardian_greaves_aura_buff" end

------------------------------------------------------------------------------------------------------------------------

modifier_item_horde_guardian_greaves_aura_buff = class({})

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:IsPurgable() 	return false end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:GetTexture()
	return "item_guardian_greaves"
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local ability = self:GetAbility()

    self.aura_health_regen = ability:GetSpecialValueFor("aura_health_regen")
	self.aura_mana_regen = ability:GetSpecialValueFor("aura_mana_regen")
    self.aura_armor = ability:GetSpecialValueFor("aura_armor")
    self.aura_health_regen_bonus = ability:GetSpecialValueFor("aura_health_regen_bonus")
	self.aura_mana_regen_bonus = ability:GetSpecialValueFor("aura_mana_regen_bonus")
    self.aura_armor_bonus = ability:GetSpecialValueFor("aura_armor_bonus")
    self.aura_bonus_threshold = ability:GetSpecialValueFor("aura_bonus_threshold")

    self:SetHasCustomTransmitterData(true)
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:AddCustomTransmitterData( )
    return
    {
        aura_health_regen = self.aura_health_regen,
		aura_mana_regen = self.aura_mana_regen,
        aura_armor = self.aura_armor,
        aura_health_regen_bonus = self.aura_health_regen_bonus,
		aura_mana_regen_bonus = self.aura_mana_regen_bonus,
        aura_armor_bonus = self.aura_armor_bonus,
        aura_bonus_threshold = self.aura_bonus_threshold
    }
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:HandleCustomTransmitterData(data)
    self.aura_health_regen = data.aura_health_regen
	self.aura_mana_regen = data.aura_mana_regen
    self.aura_armor = data.aura_armor
    self.aura_health_regen_bonus = data.aura_health_regen_bonus
	self.aura_mana_regen_bonus = data.aura_mana_regen_bonus
    self.aura_armor_bonus = data.aura_armor_bonus
    self.aura_bonus_threshold = data.aura_bonus_threshold
end

function modifier_item_horde_guardian_greaves_aura_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS		
	}
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:GetModifierConstantHealthRegen()
	if self:GetParent():IsHero() then
		if self:GetParent():GetHealthPercent() > self.aura_bonus_threshold  then
			return self.aura_health_regen
		else
			return self.aura_health_regen_bonus
		end
	else
		return self.aura_health_regen
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:GetModifierConstantManaRegen()
	if self:GetParent():IsHero() then
		if self:GetParent():GetHealthPercent() > self.aura_bonus_threshold  then
			return self.aura_mana_regen
		else
			return self.aura_mana_regen_bonus
		end
	else
		return self.aura_mana_regen
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_aura_buff:GetModifierPhysicalArmorBonus()
	if self:GetParent():IsHero() then
		if self:GetParent():GetHealthPercent() > self.aura_bonus_threshold then
			return self.aura_armor
		else
			return self.aura_armor_bonus
		end
	else
		return self.aura_armor
	end
end

------------------------------------------------------------------------------------------------------------------------

modifier_item_horde_guardian_greaves_noheal = class({})

------------------------------------------------------------------------------------------

function modifier_item_horde_guardian_greaves_noheal:IsPurgable() 		return false end
function modifier_item_horde_guardian_greaves_noheal:RemoveOnDeath() 	return true end
LinkLuaModifier("modifier_item_arcane_guardian_greaves_aura", 		"items/item_arcane_guardian_greaves.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_arcane_guardian_greaves_aura_buff", 	"items/item_arcane_guardian_greaves.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_arcane_guardian_greaves_noheal", 	"items/item_arcane_guardian_greaves.lua", LUA_MODIFIER_MOTION_NONE)

require("libraries/popups")
	
if item_arcane_guardian_greaves == nil then item_arcane_guardian_greaves = class({}) end

function item_arcane_guardian_greaves:Precache(context)
	PrecacheResource("particle", "particles/items3_fx/warmage.vpcf", context)
	PrecacheResource("particle", "particles/items3_fx/warmage_recipient.vpcf", context)
	PrecacheResource("particle", "particles/items3_fx/warmage_recipient_nonhero.vpcf", context)
	PrecacheResource("particle", "particles/items/arcane_greaves/arcane_warmage.vpcf", context)
	PrecacheResource("particle", "particles/items/arcane_greaves/arcane_guardian_greaves.vpcf", context)
end

function item_arcane_guardian_greaves:GetIntrinsicModifierName()
	return "modifier_item_arcane_guardian_greaves_aura"
end

function item_arcane_guardian_greaves:OnSpellStart()
	local hCaster = self:GetCaster()
	local flBaseHeal = self:GetSpecialValueFor("replenish_health")
	local nPercentHeal = self:GetSpecialValueFor("replenish_health_pct")
	local flBaseMana = self:GetSpecialValueFor("replenish_mana")
	local nPercentMana = self:GetSpecialValueFor("replenish_mana_pct")
	local flCooldown = (self:GetCooldown(self:GetLevel()) * hCaster:GetCooldownReduction())-1
	local nTeam = hCaster:GetTeamNumber()

	hCaster:Purge(false, true, false, false, false)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/arcane_greaves/arcane_warmage.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
	EmitSoundOn("ArcaneGuardianGreaves.Mend", hCaster)

	local hHeroes = HeroList:GetAllHeroes()
	for _, hHero in pairs(hHeroes) do
		if hHero:IsAlive() and hHero:GetTeamNumber() == nTeam then
			EmitSoundOn("ArcaneGuardianGreaves.Target", hHero)
			local flTotalMana = math.floor(flBaseMana + hHero:GetMaxMana() * nPercentMana / 100)
			hHero:GiveMana(flTotalMana)
			PopupMana(hHero, flTotalMana)
			if not hHero:HasModifier("modifier_item_arcane_guardian_greaves_noheal") and not hHero:HasModifier("modifier_item_horde_mekansm_noheal") and not hHero:HasModifier("modifier_item_horde_guardian_greaves_noheal") then
				local flTotalHeal = math.floor(flBaseHeal + hHero:GetMaxHealth() * nPercentHeal / 100)
				hHero:Purge(false, true, false, false, false)
				hHero:Heal(flTotalHeal, hCaster)
				PopupHealing(hHero, flTotalHeal)
				hHero:AddNewModifier(hCaster, self, "modifier_item_arcane_guardian_greaves_noheal", {duration = flCooldown})
				
				ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, hHero))
			end
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items/arcane_greaves/arcane_guardian_greaves.vpcf", PATTACH_ABSORIGIN, hHero))
		end
	end

	local hAllies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, self:GetSpecialValueFor("aura_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC, 0, FIND_ANY_ORDER, false)
	for _, hAlly in pairs(hAllies) do
		local flTotalMana = math.floor(flBaseMana + hAlly:GetMaxMana() * nPercentMana / 100)
		hAlly:GiveMana(flTotalMana)
		PopupMana(hAlly, flTotalMana)
		EmitSoundOn("ArcaneGuardianGreaves.TargetCreep", hAlly)
		if not hAlly:HasModifier("modifier_item_arcane_guardian_greaves_noheal") and not hAlly:HasModifier("modifier_item_horde_mekansm_noheal") and not hAlly:HasModifier("modifier_item_horde_guardian_greaves_noheal") then
			local flTotalHeal = math.floor(flBaseHeal + hAlly:GetMaxHealth() * nPercentHeal / 100)
			hAlly:Purge(false, true, false, false, false)
			hAlly:Heal(flTotalHeal, hCaster)
			PopupHealing(hAlly, flTotalHeal)
			
			hAlly:AddNewModifier(hCaster, self, "modifier_item_arcane_guardian_greaves_noheal", {duration = flCooldown})
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient_nonhero.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAlly))
		end
	end
end


if modifier_item_arcane_guardian_greaves_aura == nil then modifier_item_arcane_guardian_greaves_aura = class({}) end

function modifier_item_arcane_guardian_greaves_aura:IsHidden() 			return true end
function modifier_item_arcane_guardian_greaves_aura:IsPurgable() 		return false end
function modifier_item_arcane_guardian_greaves_aura:RemoveOnDeath() 	return false end
function modifier_item_arcane_guardian_greaves_aura:GetAttributes()		return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_item_arcane_guardian_greaves_aura:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	local ability = self:GetAbility()
	self.bonus_movement = ability:GetSpecialValueFor("bonus_movement")
	self.mana_regen = ability:GetSpecialValueFor("mana_regen")
	self.bonus_armor = ability:GetSpecialValueFor("bonus_armor")
	self.bonus_mana = ability:GetSpecialValueFor("bonus_mana")
	self.aura_radius = ability:GetSpecialValueFor("aura_radius")
end

function modifier_item_arcane_guardian_greaves_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS
	}
end

function modifier_item_arcane_guardian_greaves_aura:GetModifierManaBonus()
	return self.bonus_mana
end

function modifier_item_arcane_guardian_greaves_aura:GetModifierMoveSpeedBonus_Special_Boots()
	return self.bonus_movement
end

function modifier_item_arcane_guardian_greaves_aura:GetModifierConstantManaRegen()
	return self.mana_regen
end

function modifier_item_arcane_guardian_greaves_aura:GetModifierPhysicalArmorBonus()
	return self.bonus_armor
end


function modifier_item_arcane_guardian_greaves_aura:IsAura() 					return true end
function modifier_item_arcane_guardian_greaves_aura:IsAuraActiveOnDeath()		return false end
function modifier_item_arcane_guardian_greaves_aura:GetAuraRadius()				return self.aura_radius end
function modifier_item_arcane_guardian_greaves_aura:GetAuraSearchFlags()		return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_item_arcane_guardian_greaves_aura:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_item_arcane_guardian_greaves_aura:GetAuraSearchType()			return DOTA_UNIT_TARGET_ALL - DOTA_UNIT_TARGET_BUILDING - DOTA_UNIT_TARGET_OTHER end
function modifier_item_arcane_guardian_greaves_aura:GetModifierAura()			return "modifier_item_arcane_guardian_greaves_aura_buff" end


------------------------------------------------------------------------------------------------------------------------
modifier_item_arcane_guardian_greaves_aura_buff = class({})

function modifier_item_arcane_guardian_greaves_aura_buff:IsHidden() 		return false end
function modifier_item_arcane_guardian_greaves_aura_buff:IsPurgable() 	return false end
function modifier_item_arcane_guardian_greaves_aura_buff:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_arcane_guardian_greaves_aura_buff:GetTexture()
	return "item_arcane_guardian_greaves"
end

function modifier_item_arcane_guardian_greaves_aura_buff:OnCreated()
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

function modifier_item_arcane_guardian_greaves_aura_buff:AddCustomTransmitterData( )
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

function modifier_item_arcane_guardian_greaves_aura_buff:HandleCustomTransmitterData(data)
    self.aura_health_regen = data.aura_health_regen
	self.aura_mana_regen = data.aura_mana_regen
    self.aura_armor = data.aura_armor
    self.aura_health_regen_bonus = data.aura_health_regen_bonus
	self.aura_mana_regen_bonus = data.aura_mana_regen_bonus
    self.aura_armor_bonus = data.aura_armor_bonus
    self.aura_bonus_threshold = data.aura_bonus_threshold
end

------------------------------------------------------------------------------------------

function modifier_item_arcane_guardian_greaves_aura_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS		
	}
end

------------------------------------------------------------------------------------------

function modifier_item_arcane_guardian_greaves_aura_buff:GetModifierConstantHealthRegen()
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

function modifier_item_arcane_guardian_greaves_aura_buff:GetModifierConstantManaRegen()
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

function modifier_item_arcane_guardian_greaves_aura_buff:GetModifierPhysicalArmorBonus()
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
modifier_item_arcane_guardian_greaves_noheal = class({})

function modifier_item_arcane_guardian_greaves_noheal:IsHidden()	 	return false end
function modifier_item_arcane_guardian_greaves_noheal:IsPurgable() 		return false end
function modifier_item_arcane_guardian_greaves_noheal:RemoveOnDeath() 	return true end
function modifier_item_arcane_guardian_greaves_noheal:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_item_arcane_guardian_greaves_noheal:GetTexture()
	return "item_arcane_guardian_greaves"
end
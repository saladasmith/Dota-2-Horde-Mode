if aura_mage_creep == nil then aura_mage_creep = class({}) end
if modifier_aura_mage_creep == nil then modifier_aura_mage_creep = class({}) end
if modifier_aura_mage_creep_ally == nil then modifier_aura_mage_creep_ally = class({}) end
function aura_mage_creep:GetIntrinsicModifierName() return "modifier_aura_mage_creep" end
function modifier_aura_mage_creep:IsHidden() return true end
function modifier_aura_mage_creep:IsPurgable() return false end
function modifier_aura_mage_creep:RemoveOnDeath() return false end
function modifier_aura_mage_creep:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_aura_mage_creep:DeclareFunctions() return {MODIFIER_PROPERTY_AURA, MODIFIER_PROPERTY_AURA_RADIUS} end
function modifier_aura_mage_creep:GetModifierAura() return "modifier_aura_mage_creep_ally" end
function modifier_aura_mage_creep:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("radius") end
function modifier_aura_mage_creep:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_aura_mage_creep:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO | DOTA_UNIT_TARGET_BASIC end
function modifier_aura_mage_creep_ally:IsHidden() return false end
function modifier_aura_mage_creep_ally:IsDebuff() return false end
function modifier_aura_mage_creep_ally:IsPurgable() return false end
function modifier_aura_mage_creep_ally:DeclareFunctions() return {MODIFIER_PROPERTY_MANA_REGEN_CONSTANT, MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS} end
function modifier_aura_mage_creep_ally:GetModifierConstantManaRegen() return self:GetAbility():GetSpecialValueFor("mana_regen") end
function modifier_aura_mage_creep_ally:GetModifierMagicalResistanceBonus() return self:GetAbility():GetSpecialValueFor("magic_resist") end
function modifier_aura_mage_creep_ally:GetTexture() return "creep_enhancer" end

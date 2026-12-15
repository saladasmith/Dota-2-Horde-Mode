if aura_chief_warrior == nil then aura_chief_warrior = class({}) end
if modifier_aura_chief_warrior == nil then modifier_aura_chief_warrior = class({}) end
if modifier_aura_chief_warrior_ally == nil then modifier_aura_chief_warrior_ally = class({}) end
function aura_chief_warrior:GetIntrinsicModifierName() return "modifier_aura_chief_warrior" end
function modifier_aura_chief_warrior:IsHidden() return true end
function modifier_aura_chief_warrior:IsPurgable() return false end
function modifier_aura_chief_warrior:RemoveOnDeath() return false end
function modifier_aura_chief_warrior:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_aura_chief_warrior:DeclareFunctions() return {MODIFIER_PROPERTY_AURA, MODIFIER_PROPERTY_AURA_RADIUS} end
function modifier_aura_chief_warrior:GetModifierAura() return "modifier_aura_chief_warrior_ally" end
function modifier_aura_chief_warrior:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("radius") end
function modifier_aura_chief_warrior:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_aura_chief_warrior:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO | DOTA_UNIT_TARGET_BASIC end
function modifier_aura_chief_warrior_ally:IsHidden() return false end
function modifier_aura_chief_warrior_ally:IsDebuff() return false end
function modifier_aura_chief_warrior_ally:IsPurgable() return false end
function modifier_aura_chief_warrior_ally:DeclareFunctions() return {MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS} end
function modifier_aura_chief_warrior_ally:GetModifierHealthRegenConstant() return self:GetAbility():GetSpecialValueFor("hp_regen") end
function modifier_aura_chief_warrior_ally:GetModifierPhysicalArmorBonus() return self:GetAbility():GetSpecialValueFor("armor") end
function modifier_aura_chief_warrior_ally:GetTexture() return "creep_enhancer" end

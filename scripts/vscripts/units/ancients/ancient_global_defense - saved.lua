
modifier_give_vision = class({})
ancient_global_defense = class({})
modifier_ancient_global_defense_buff = class({})
modifier_ancient_global_defense_creep_buff_emitter = class({})
modifier_ancient_global_defense_creep_buff = class({})
modifier_ancient_global_defense_tower_buff_emitter = class({})
modifier_ancient_global_defense_normal_buff_emitter = class({})
modifier_ancient_global_defense_tower_buff = class({})
modifier_ancient_global_defense_normal_buff = class({})

function ancient_global_defense:GetIntrinsicModifierName()
    return "modifier_ancient_global_defense_buff"
end

------------------------------------------------------------------------------------


function modifier_ancient_global_defense_buff:IsHidden()
    return true
end

function modifier_ancient_global_defense_buff:OnCreated()
    if not IsServer() then return end
    self.creep_buff = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ancient_global_defense_creep_buff_emitter", {})
    self.tower_buff = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ancient_global_defense_tower_buff_emitter", {})
    self.normal_buff = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ancient_global_defense_normal_buff_emitter", {})
end

function modifier_ancient_global_defense_buff:OnRefresh()
    if not IsServer() then return end
    --------------------------------------------------------------------------------------------------------------------------------------------------------
    if self:GetParent():FindModifierByName("modifier_ancient_global_defense_creep_buff_emitter") and self.creep_buff then
        self.creep_buff:ForceRefresh()
    else
        self.creep_buff = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ancient_global_defense_creep_buff_emitter", {})
    end
    --------------------------------------------------------------------------------------------------------------------------------------------------------
    if self:GetParent():FindModifierByName("modifier_ancient_global_defense_tower_buff_emitter") and self.tower_buff then
        self.tower_buff:ForceRefresh()
    else
        self.tower_buff = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ancient_global_defense_tower_buff_emitter", {})
    end 
    --------------------------------------------------------------------------------------------------------------------------------------------------------
    if self:GetParent():FindModifierByName("modifier_ancient_global_defense_normal_buff_emitter") and self.normal_buff then
        self.normal_buff:ForceRefresh()
    else
        self.normal_buff = self:GetParent():AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_ancient_global_defense_normal_buff_emitter", {})
    end 
    --------------------------------------------------------------------------------------------------------------------------------------------------------

end

------------------------------------------------------------------------------------


function modifier_ancient_global_defense_creep_buff_emitter:IsHidden()
	return true
end

function modifier_ancient_global_defense_creep_buff_emitter:OnCreated()
    if not self:GetAbility() then self:Destroy() return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_ancient_global_defense_creep_buff_emitter:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_ancient_global_defense_creep_buff_emitter:IsAura()                      return true end
function modifier_ancient_global_defense_creep_buff_emitter:IsAuraActiveOnDeath()         return false end

function modifier_ancient_global_defense_creep_buff_emitter:GetAuraRadius()               return self.radius end
function modifier_ancient_global_defense_creep_buff_emitter:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_ancient_global_defense_creep_buff_emitter:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ancient_global_defense_creep_buff_emitter:GetAuraSearchType()           return DOTA_UNIT_TARGET_BASIC end
function modifier_ancient_global_defense_creep_buff_emitter:GetModifierAura()             return "modifier_ancient_global_defense_creep_buff" end

-----------------------------------------------------------------------------------------------------------------------------


function modifier_ancient_global_defense_creep_buff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_ancient_global_defense_creep_buff:IsHidden()
    return false
end

function modifier_ancient_global_defense_creep_buff:OnCreated()
    if not self:GetAbility() then self:Destroy() return end
    self.bonus_armor_creep = self:GetAbility():GetSpecialValueFor("bonus_armor_creep")
    self.bonus_resist_creep = self:GetAbility():GetSpecialValueFor("bonus_resist_creep")
end

function modifier_ancient_global_defense_creep_buff:OnRefresh()
    self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.bonus_resist_creep = self:GetAbility():GetSpecialValueFor("bonus_resist_creep")
end

function modifier_ancient_global_defense_creep_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_defense_creep_buff:GetModifierPhysicalArmorBonus( params )
    return self.bonus_armor_creep
end

function modifier_ancient_global_defense_creep_buff:GetModifierMagicalResistanceBonus( params )
    return self.bonus_resist_creep
end

function modifier_ancient_global_defense_creep_buff:GetTexture()
    return "global_armor_buff"
end


------------------------------------------------------------------------------------


function modifier_ancient_global_defense_tower_buff_emitter:IsHidden()
    return true
end

function modifier_ancient_global_defense_tower_buff_emitter:OnCreated()
    if not self:GetAbility() then self:Destroy() return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_ancient_global_defense_tower_buff_emitter:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_ancient_global_defense_tower_buff_emitter:IsAura()                      return true end
function modifier_ancient_global_defense_tower_buff_emitter:IsAuraActiveOnDeath()         return false end

function modifier_ancient_global_defense_tower_buff_emitter:GetAuraRadius()               return self.radius end
function modifier_ancient_global_defense_tower_buff_emitter:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_ancient_global_defense_tower_buff_emitter:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ancient_global_defense_tower_buff_emitter:GetAuraSearchType()           return DOTA_UNIT_TARGET_BUILDING end
function modifier_ancient_global_defense_tower_buff_emitter:GetModifierAura()             return "modifier_ancient_global_defense_tower_buff" end

-----------------------------------------------------------------------------------------------------------------------------


function modifier_ancient_global_defense_tower_buff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_ancient_global_defense_tower_buff:IsHidden()
    return false
end

function modifier_ancient_global_defense_tower_buff:OnCreated()
    if not self:GetAbility() then self:Destroy() return end
    self.bonus_armor_tower = self:GetAbility():GetSpecialValueFor("bonus_armor_tower")
    self.bonus_resist_tower = self:GetAbility():GetSpecialValueFor("bonus_resist_tower")
end

function modifier_ancient_global_defense_tower_buff:OnRefresh()
    self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.bonus_resist_tower = self:GetAbility():GetSpecialValueFor("bonus_resist_tower")
end

function modifier_ancient_global_defense_tower_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_defense_tower_buff:GetModifierPhysicalArmorBonus( params )
    return self.bonus_armor_tower
end

function modifier_ancient_global_defense_tower_buff:GetModifierMagicalResistanceBonus( params )
    return self.bonus_resist_tower
end

function modifier_ancient_global_defense_tower_buff:GetTexture()
    return "global_armor_buff"
end

------------------------------------------------------------------------------------


function modifier_ancient_global_defense_normal_buff_emitter:IsHidden()
    return true
end

function modifier_ancient_global_defense_normal_buff_emitter:OnCreated()
    if not self:GetAbility() then self:Destroy() return end
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
end

function modifier_ancient_global_defense_normal_buff_emitter:OnRefresh()
    self.radius = self:GetAbility():GetSpecialValueFor("aura_radius")
end


function modifier_ancient_global_defense_normal_buff_emitter:IsAura()                      return true end
function modifier_ancient_global_defense_normal_buff_emitter:IsAuraActiveOnDeath()         return false end

function modifier_ancient_global_defense_normal_buff_emitter:GetAuraRadius()               return self.radius end
function modifier_ancient_global_defense_normal_buff_emitter:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_ancient_global_defense_normal_buff_emitter:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ancient_global_defense_normal_buff_emitter:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO end
function modifier_ancient_global_defense_normal_buff_emitter:GetModifierAura()             return "modifier_ancient_global_defense_normal_buff" end

-----------------------------------------------------------------------------------------------------------------------------


function modifier_ancient_global_defense_normal_buff:GetAttributes()      return MODIFIER_ATTRIBUTE_NONE end

function modifier_ancient_global_defense_normal_buff:IsHidden()
    return false
end

function modifier_ancient_global_defense_normal_buff:OnCreated()
    if not self:GetAbility() then self:Destroy() return end
    self.bonus_armor = self:GetAbility():GetSpecialValueFor("bonus_armor")
    self.bonus_resist = self:GetAbility():GetSpecialValueFor("bonus_resist")
end

function modifier_ancient_global_defense_normal_buff:OnRefresh()
    self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage")
    self.bonus_resist = self:GetAbility():GetSpecialValueFor("bonus_resist")
end

function modifier_ancient_global_defense_normal_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ancient_global_defense_normal_buff:GetModifierPhysicalArmorBonus( params )
    return self.bonus_armor
end

function modifier_ancient_global_defense_normal_buff:GetModifierMagicalResistanceBonus( params )
    return self.bonus_resist
end

function modifier_ancient_global_defense_normal_buff:GetTexture()
    return "global_armor_buff"
end


function modifier_give_vision:IsHidden()                        return true end
function modifier_give_vision:IsPurgable()                      return false end
function modifier_give_vision:IsPurgeException()                return false end
function modifier_give_vision:DeclareFunctions()                return {MODIFIER_PROPERTY_PROVIDES_FOW_POSITION} end
function modifier_give_vision:GetModifierProvidesFOWVision()    return 1 end
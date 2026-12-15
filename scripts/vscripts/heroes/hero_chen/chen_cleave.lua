LinkLuaModifier("modifier_chen_cleave", "heroes/hero_chen/chen_cleave", LUA_MODIFIER_MOTION_NONE)

chen_cleave = chen_cleave or class({})

function chen_cleave:GetIntrinsicModifierName()
    return "modifier_chen_cleave"
end


modifier_chen_cleave = modifier_chen_cleave or class({})

function modifier_chen_cleave:IsPurgable() return false end
function modifier_chen_cleave:IsPermanent() return true end
function modifier_chen_cleave:IsHidden() return true end

function modifier_chen_cleave:OnCreated()
    self.cleave_starting_width = self:GetAbility():GetSpecialValueFor("cleave_starting_width")
    self.cleave_ending_width = self:GetAbility():GetSpecialValueFor("cleave_ending_width")
    self.cleave_distance = self:GetAbility():GetSpecialValueFor("cleave_distance")
    self.cleave_damage = self:GetAbility():GetSpecialValueFor("cleave_damage")
end

function modifier_chen_cleave:OnRefresh()
    self.cleave_starting_width = self:GetAbility():GetSpecialValueFor("cleave_starting_width")
    self.cleave_ending_width = self:GetAbility():GetSpecialValueFor("cleave_ending_width")
    self.cleave_distance = self:GetAbility():GetSpecialValueFor("cleave_distance")
    self.cleave_damage = self:GetAbility():GetSpecialValueFor("cleave_damage")
end


function modifier_chen_cleave:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_chen_cleave:OnAttackLanded( params )
    if not IsServer() then return end
    local parent = self:GetParent()
    local target = params.target
    if params.attacker == parent and target:GetTeamNumber() ~= parent:GetTeamNumber() and not target:IsBuilding() and not target:IsOther() then
        DoCleaveAttack(parent, target, self:GetAbility(), params.damage * self.cleave_damage / 100, self.cleave_starting_width, self.cleave_ending_width, self.cleave_distance, "particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf" )
    end
end
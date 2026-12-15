LinkLuaModifier("modifier_summoner_cleave", "units/summoner_cleave", LUA_MODIFIER_MOTION_NONE)

summoner_cleave = summoner_cleave or class({})

cleave_icon = {}
cleave_icon[1] = "summoner_cleave_lv1"
cleave_icon[2] = "summoner_cleave_lv2"

function summoner_cleave:GetAbilityTextureName()
    return cleave_icon[self:GetLevel()]
end

function summoner_cleave:GetIntrinsicModifierName()
    return "modifier_summoner_cleave"
end


modifier_summoner_cleave = modifier_summoner_cleave or class({})

function modifier_summoner_cleave:IsPurgable() return false end
function modifier_summoner_cleave:IsPermanent() return true end
function modifier_summoner_cleave:IsHidden() return true end

function modifier_summoner_cleave:OnCreated()
    if IsServer() then
        local hAbility = self:GetAbility()

        self.cleave_starting_width = hAbility:GetSpecialValueFor("cleave_starting_width")
        self.cleave_ending_width = hAbility:GetSpecialValueFor("cleave_ending_width")
        self.cleave_distance = hAbility:GetSpecialValueFor("cleave_distance")
        self.cleave_damage = hAbility:GetSpecialValueFor("cleave_damage")
    end
end

function modifier_summoner_cleave:OnRefresh()
    if IsServer() then
        local hAbility = self:GetAbility()

        self.cleave_starting_width = hAbility:GetSpecialValueFor("cleave_starting_width")
        self.cleave_ending_width = hAbility:GetSpecialValueFor("cleave_ending_width")
        self.cleave_distance = hAbility:GetSpecialValueFor("cleave_distance")
        self.cleave_damage = hAbility:GetSpecialValueFor("cleave_damage")
    end
end


function modifier_summoner_cleave:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_summoner_cleave:OnAttackLanded( params )
    if IsServer() then
        local attacker = params.attacker
        local target = params.target
        
        if attacker == self:GetParent() and target  and target:GetTeamNumber() ~= attacker:GetTeamNumber() and not target:IsBuilding() and not target:IsOther() then
            DoCleaveAttack(attacker, target, self:GetAbility(), params.damage * self.cleave_damage / 100, self.cleave_starting_width, self.cleave_ending_width, self.cleave_distance, "particles/units/heroes/hero_sven/sven_spell_great_cleave.vpcf")
        end
    end
end
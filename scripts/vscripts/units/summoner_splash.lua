LinkLuaModifier("modifier_summoner_splash", "units/summoner_splash", LUA_MODIFIER_MOTION_NONE)

summoner_splash = summoner_splash or class({})

splash_icon = {}
splash_icon[1] = "summoner_splash_lv1"
splash_icon[2] = "summoner_splash_lv2"

function summoner_splash:GetAbilityTextureName()
    return splash_icon[self:GetLevel()]
end

function summoner_splash:GetIntrinsicModifierName()
    return "modifier_summoner_splash"
end


modifier_summoner_splash = modifier_summoner_splash or class({})

function modifier_summoner_splash:IsPurgable() return false end
function modifier_summoner_splash:IsPermanent() return true end
function modifier_summoner_splash:IsHidden() return true end

function modifier_summoner_splash:OnCreated()
    self.splash_damage = self:GetAbility():GetSpecialValueFor("splash_damage")
    self.splash_radius = self:GetAbility():GetSpecialValueFor("splash_radius")
end

function modifier_summoner_splash:OnRefresh()
    self.splash_damage = self:GetAbility():GetSpecialValueFor("splash_damage")
    self.splash_radius = self:GetAbility():GetSpecialValueFor("splash_radius")
end


function modifier_summoner_splash:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_summoner_splash:OnAttackLanded( params )
    if not IsServer() then return end
    local parent = self:GetParent()
    local target = params.target

    if params.attacker ~= parent or not target then
        return 0
    end
    
    if target:GetTeamNumber() ~= parent:GetTeamNumber() and not target:IsBuilding() and not target:IsOther() then
        local damageTable = {
            attacker = parent,
            damage = params.damage * self.splash_damage / 100,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            ability = self:GetAbility(),
        }
        local enemies = FindUnitsInRadius(parent:GetTeamNumber(), target:GetAbsOrigin(), target, self.splash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
        for _, enemy in pairs(enemies) do
            if enemy ~= target then
                damageTable.victim = enemy
                ApplyDamage(damageTable)
            end
        end
    end
end
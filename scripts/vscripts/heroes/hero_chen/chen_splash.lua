LinkLuaModifier("modifier_chen_splash", "heroes/hero_chen/chen_splash", LUA_MODIFIER_MOTION_NONE)

chen_splash = chen_splash or class({})

function chen_splash:GetIntrinsicModifierName()
    return "modifier_chen_splash"
end


modifier_chen_splash = modifier_chen_splash or class({})

function modifier_chen_splash:IsPurgable() return false end
function modifier_chen_splash:IsPermanent() return true end
function modifier_chen_splash:IsHidden() return true end

function modifier_chen_splash:OnCreated()
    self.splash_damage = self:GetAbility():GetSpecialValueFor("splash_damage")
    self.splash_radius = self:GetAbility():GetSpecialValueFor("splash_radius")
end

function modifier_chen_splash:OnRefresh()
    self.splash_damage = self:GetAbility():GetSpecialValueFor("splash_damage")
    self.splash_radius = self:GetAbility():GetSpecialValueFor("splash_radius")
end


function modifier_chen_splash:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_chen_splash:OnAttackLanded( params )
    if not IsServer() then return end
    local parent = self:GetParent()
    local target = params.target
    if params.attacker == parent and target:GetTeamNumber() ~= parent:GetTeamNumber() and not target:IsBuilding() and not target:IsOther() then
        local damageTable = {
            attacker = parent,
            damage = params.damage * self.splash_damage / 100,
            damage_type = DAMAGE_TYPE_PHYSICAL,
            ability = self:GetAbility(),
        }
        local enemies = FindUnitsInRadius(parent:GetTeamNumber(), target:GetAbsOrigin(), target, self.splash_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
        if #enemies > 0 then
            for _, enemy in pairs(enemies) do
                if enemy ~= target then
                    damageTable.victim = enemy
                    ApplyDamage(damageTable)
                end
            end
        end
    end
end
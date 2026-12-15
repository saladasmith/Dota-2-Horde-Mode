
tower_radiant_multi_shot = class({})
modifier_tower_radiant_multi_shot = class({})

function tower_radiant_multi_shot:GetIntrinsicModifierName()
    return "modifier_tower_radiant_multi_shot"
end

function modifier_tower_radiant_multi_shot:IsHidden()
	return true
end

function modifier_tower_radiant_multi_shot:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then self:Destroy() end
    self.bIsActive = self:GetAbility():GetLevel() > 0
    self.hParent = self:GetParent()
    self.iRange = self.hParent:Script_GetAttackRange() + 50
    self.nMaxHits = self:GetAbility():GetSpecialValueFor("split_count")
end

function modifier_tower_radiant_multi_shot:OnRefresh()
    if not IsServer() then return end
    if not self:GetAbility() then self:Destroy() end
    self.bIsActive = self:GetAbility():GetLevel() > 0
    self.nMaxHits = self:GetAbility():GetSpecialValueFor("split_count")
end

function modifier_tower_radiant_multi_shot:DeclareFunctions()
    local funcs = {
        MODIFIER_EVENT_ON_ATTACK
    }
    return funcs
end

function modifier_tower_radiant_multi_shot:OnAttack(params)
    if IsServer() then
        local hAttacker = params.attacker
        local hTarget = params.target

        if not self.bIsActive or hAttacker == nil or hAttacker ~= self.hParent or hTarget == nil or params.no_attack_cooldown == true then
            return 0
        end

        local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hAttacker:GetAbsOrigin(), nil, self.iRange, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, FIND_CLOSEST, false)
        local nHits = 0
        for _, hEnemy in pairs(hEnemies) do
            if hEnemy ~= hTarget then
                hAttacker:PerformAttack(hEnemy, false, false, true, false, true, false, false)
                nHits = nHits + 1
                if nHits >= self.nMaxHits then
                    break
                end
            end
        end

    end
end
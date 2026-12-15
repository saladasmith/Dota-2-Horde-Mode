tower_anti_sniper = class({})

function tower_anti_sniper:GetIntrinsicModifierName()
    return "modifier_tower_anti_sniper"
end


modifier_tower_anti_sniper = class({})
function modifier_tower_anti_sniper:IsHidden()
	return true
end

function modifier_tower_anti_sniper:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then self:Destroy() end
    self.nStacks = 0
    self.flLastAttacked = nil
    self:StartIntervalThink(1)
end


function modifier_tower_anti_sniper:OnIntervalThink()
    if not IsServer() then return end
    if self.nStacks == 0 then return end
    if self.flLastAttacked ~= nil and math.floor(GameRules:GetGameTime()) > self.flLastAttacked + 5 then
        self:SetStackCount(0)
    end
end

function modifier_tower_anti_sniper:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }
end

function modifier_tower_anti_sniper:GetModifierAttackRangeBonus()
    return self:GetStackCount() * 50
end


function modifier_tower_anti_sniper:OnAttackLanded(params)
    if IsServer() then
        local hAttacker = params.attacker
        local hTarget = params.target

        if hTarget == nil or hTarget ~= self:GetParent() or hAttacker == nil then
            return 0
        end

        local flDistance = (hAttacker:GetAbsOrigin() - hTarget:GetAbsOrigin()):Length2D()
        local flCurrentRange = hTarget:Script_GetAttackRange()
        local flBaseRange = hTarget:GetBaseAttackRange()

        self.flLastAttacked = math.floor(GameRules:GetGameTime())

        if flDistance > flCurrentRange then
            if flDistance < 1600 then
                self.nStacks = math.floor(((flDistance - flBaseRange) / 50)) + 4
                self:SetStackCount(self.nStacks)
            end
        end

    end
end
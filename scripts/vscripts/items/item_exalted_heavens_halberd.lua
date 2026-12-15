item_exalted_heavens_halberd = class({})
LinkLuaModifier("modifier_item_exalted_heavens_halberd", "items/item_exalted_heavens_halberd.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_exalted_heavens_halberd_active", "items/item_exalted_heavens_halberd.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_exalted_heavens_halberd_cooldown", "items/item_exalted_heavens_halberd.lua", LUA_MODIFIER_MOTION_NONE)


function item_exalted_heavens_halberd:Precache( context )
    PrecacheResource( "particle", "particles/items2_fx/exalted_heavens_halberd_lua.vpcf", context )
end

function item_exalted_heavens_halberd:GetIntrinsicModifierName()
    return "modifier_item_exalted_heavens_halberd"
end


function item_exalted_heavens_halberd:GetAOERadius()
    return self:GetSpecialValueFor( "disarm_aoe" )
end


function item_exalted_heavens_halberd:OnSpellStart()
  local target = self:GetCursorTarget()
  local caster = self:GetCaster()
  local cast_aoe = self:GetSpecialValueFor( "disarm_aoe" )
  local duration = self:GetSpecialValueFor( "disarm_duration" ) 

    if caster == nil or target == nil then
        return
    end


    local enemies = FindUnitsInRadius( self:GetCaster():GetTeam(), target:GetOrigin(), target, cast_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
    if #enemies > 0 then
        target:EmitSound("DOTA_Item.HeavensHalberd.Activate")
        for _,enemy in pairs(enemies) do
            if enemy ~= nil then
                enemy:AddNewModifier(caster, enemy, "modifier_item_exalted_heavens_halberd_active", {duration = duration * (1 - enemy:GetStatusResistance())})
                local particle = ParticleManager:CreateParticle("particles/items2_fx/exalted_heavens_halberd_lua.vpcf",  PATTACH_ABSORIGIN_FOLLOW, enemy)

                Timers:CreateTimer(duration, function()
                    ParticleManager:DestroyParticle(particle, false)
                end)
            end
        end
    end
end

----------------------------------------------------------------------------------------------------------------
modifier_item_exalted_heavens_halberd = class({})

function modifier_item_exalted_heavens_halberd:IsHidden() 
    return true 
end

function modifier_item_exalted_heavens_halberd:GetAttributes() 
    return MODIFIER_ATTRIBUTE_MULTIPLE
end


function modifier_item_exalted_heavens_halberd:OnCreated( kv )
    if not self:GetAbility() then self:Destroy() return end
    self.ability = self:GetAbility()
    self.str = self.ability:GetSpecialValueFor( "bonus_strength" )
    self.amp = self.ability:GetSpecialValueFor( "health_regen_amp" )
    self.eva = self.ability:GetSpecialValueFor( "evasion" )
    self.res = self.ability:GetSpecialValueFor( "resistance" )
    self.dmg = self.ability:GetSpecialValueFor( "bonus_damage" )
    self.passive_disarm_chance = self.ability:GetSpecialValueFor("passive_disarm_chance")
    self.passive_disarm_duration = self.ability:GetSpecialValueFor("passive_disarm_duration")
    self.internal_cooldown = self.ability:GetSpecialValueFor("internal_cooldown")
end


function modifier_item_exalted_heavens_halberd:DeclareFunctions()
    local funcs = {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK,
        MODIFIER_EVENT_ON_ATTACK_LANDED
    }

    return funcs
end

function modifier_item_exalted_heavens_halberd:GetModifierBonusStats_Strength( params )
    return self.str
end

function modifier_item_exalted_heavens_halberd:GetModifierEvasion_Constant( params )
    return self.eva
end

function modifier_item_exalted_heavens_halberd:GetModifierHPRegenAmplify_Percentage( params )
    return self.amp
end

function modifier_item_exalted_heavens_halberd:GetModifierStatusResistanceStacking( params )
    return self.res
end

function modifier_item_exalted_heavens_halberd:GetModifierPreAttack_BonusDamage( params )
    return self.dmg
end

function modifier_item_exalted_heavens_halberd:GetModifierLifestealRegenAmplify_Percentage( params )
    return self.amp
end

function modifier_item_exalted_heavens_halberd:OnAttack(params)
    if IsServer() then
        if not self.ability or params.attacker ~= self:GetParent() or not params.target.IsBuilding then return end
        if params.attacker:IsIllusion() then return end
        if params.attacker:FindAllModifiersByName(self:GetName())[1] ~= self or params.attacker:HasModifier("modifier_item_exalted_heavens_halberd_cooldown") then return end
        if RollPseudoRandom(self.passive_disarm_chance, self.ability) then
            self.disarm = true
        end
    end
end

function modifier_item_exalted_heavens_halberd:OnAttackLanded(params)
    if self.ability and params.attacker == self:GetParent() and self.disarm == true and not params.target:IsBuilding() and not params.target:IsOther() then
        self.disarm = false
        self:GetParent():AddNewModifier(self:GetCaster(), self.ability, "modifier_item_exalted_heavens_halberd_cooldown", {duration = self.internal_cooldown})
        params.target:EmitSound("DOTA_Item.HeavensHalberd.Activate")
        params.target:AddNewModifier(self:GetParent(), self.ability, "modifier_item_exalted_heavens_halberd_active", {duration = self.passive_disarm_duration * (1 - params.target:GetStatusResistance())})
        local particle = ParticleManager:CreateParticle("particles/items2_fx/exalted_heavens_halberd_lua.vpcf",  PATTACH_ABSORIGIN_FOLLOW, params.target)
        Timers:CreateTimer(self.passive_disarm_duration, function()
            ParticleManager:DestroyParticle(particle, false)
        end)
    end
end

function modifier_item_exalted_heavens_halberd:RollChance( chance )
    local rand = math.random()
    if rand<chance/100 then
        return true
    end
    return false
end

----------------------------------------------------------------------------------------------------------------
modifier_item_exalted_heavens_halberd_active = class({})

function modifier_item_exalted_heavens_halberd_active:CheckState()
    local state = {
        [MODIFIER_STATE_DISARMED] = true
    }
    return state
end


function modifier_item_exalted_heavens_halberd_active:IsDebuff()
    return true
end

function modifier_item_exalted_heavens_halberd_active:GetEffectName()
    return "particles/generic_gameplay/generic_disarm.vpcf"
end

function modifier_item_exalted_heavens_halberd_active:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end


function modifier_item_exalted_heavens_halberd_active:IsHidden() 
    return false
end

function modifier_item_exalted_heavens_halberd_active:IsPurgeable() 
    return false
end

function modifier_item_exalted_heavens_halberd_active:GetTexture()
    return "item_exalted_heavens_halberd"
end



--------------------------------------------------------------------------------------------------------------
modifier_item_exalted_heavens_halberd_cooldown = modifier_item_exalted_heavens_halberd_cooldown or class({})

function modifier_item_exalted_heavens_halberd_cooldown:IsHidden()      return true end
function modifier_item_exalted_heavens_halberd_cooldown:IsPurgable()    return false end
function modifier_item_exalted_heavens_halberd_cooldown:RemoveOnDeath() return true end
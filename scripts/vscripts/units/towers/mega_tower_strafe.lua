--LinkLuaModifier("modifier_mega_tower_strafe", "units/towers/mega_tower_strafe", LUA_MODIFIER_MOTION_NONE)
--LinkLuaModifier("modifier_generic_stunned_lua", "generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE)


mega_tower_strafe = mega_tower_strafe or class({})
modifier_mega_tower_strafe = modifier_mega_tower_strafe or class({})

function mega_tower_strafe:GetIntrinsicModifierName()
    return "modifier_mega_tower_strafe"
end

function modifier_mega_tower_strafe:IsHidden()
	return true
end

function modifier_mega_tower_strafe:OnCreated()
    if not IsServer() then return end
    if not self:GetAbility() then return end
    self.parent = self:GetParent()
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed_bonus")
    self.damage_block = self:GetAbility():GetSpecialValueFor("damage_block")
    self.hp_percent  = self:GetAbility():GetSpecialValueFor("hp_percent") / 100
    self.true_strike_chance = self:GetAbility():GetSpecialValueFor("true_strike")
    self:SetHasCustomTransmitterData(true)

    self.damage_table = {
        attacker = self.parent, 
        victim = nil, 
        ability = self:GetAbility(), 
        damage = nil, 
        damage_type = DAMAGE_TYPE_MAGICAL,
    }
    self.pierce = true
end

function modifier_mega_tower_strafe:OnRefresh()
    self.attack_speed = self:GetAbility():GetSpecialValueFor("attack_speed_bonus")
    self.damage_block = self:GetAbility():GetSpecialValueFor("damage_block")
    self.hp_percent  = self:GetAbility():GetSpecialValueFor("hp_percent") / 100
    self.true_strike_chance = self:GetAbility():GetSpecialValueFor("true_strike")
    self:SetHasCustomTransmitterData(true)
end

function modifier_mega_tower_strafe:AddCustomTransmitterData( )
    return
    {
        attack_speed = self.attack_speed,
        damage_block = self.damage_block,
        hp_percent = self.hp_percent,
        true_strike_chance = self.true_strike_chance
    }
end

function modifier_mega_tower_strafe:HandleCustomTransmitterData( data )
    self.attack_speed = data.attack_speed
    self.damage_block = data.damage_block
    self.hp_percent = data.hp_percent
    self.true_strike_chance = data.true_strike_chance
end


function modifier_mega_tower_strafe:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK,

        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_EVENT_ON_ATTACK_RECORD
    }
end

function modifier_mega_tower_strafe:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed
end

function modifier_mega_tower_strafe:GetModifierPhysical_ConstantBlock()
    return self.damage_block
end

function modifier_mega_tower_strafe:GetModifierProcAttack_Feedback( params )
    if IsServer() then

        if RollPseudoRandom(self.true_strike_chance, self:GetAbility()) then
            self.pierce = true
            params.target:AddNewModifier(self:GetParent(), self:GetAbility(), "modifier_generic_stunned_lua", {duration = 0.2 * (1 - params.target:GetStatusResistance())})
            self.damage_table.victim = params.target
            self.damage_table.damage = params.target:GetMaxHealth() * self.hp_percent
            ApplyDamage(self.damage_table)
            params.target:EmitSound("DOTA_Item.MKB.Minibash")
        else
            self.pierce = false
        end
    end
end

function modifier_mega_tower_strafe:CheckState()
    local state = {}
    
    if self.pierce == true then
        state = {[MODIFIER_STATE_CANNOT_MISS] = true}
    end

    return state
end


function modifier_mega_tower_strafe:RollChance( chance )
    local rand = math.random()
    if rand<chance/100 then
        return true
    end
    return false
end
undying_horde_decay = class({})
LinkLuaModifier("modifier_undying_horde_decay_buff",      "heroes/hero_undying/undying_horde_decay.lua", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_undying/undying_decay.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_undying/undying_decay_strength_xfer.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_undying/undying_decay_strength_buff.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay_strength_xfer.vpcf", context)
    PrecacheResource("particle", "particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay_strength_buff.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:Spawn()
    if IsServer() then
        self:InitCustomTexture()
        self.pDecay = "particles/units/heroes/hero_undying/undying_decay.vpcf"
        self.pXfer = "particles/units/heroes/hero_undying/undying_decay_strength_xfer.vpcf"
        self.pBuff = "particles/units/heroes/hero_undying/undying_decay_strength_buff.vpcf"
        self.pSoundCast = "Hero_Undying.Decay.Cast"
        self.pSoundTarget = "Hero_Undying.Decay.Target"
        self.pSoundTransfer = "Hero_Undying.Decay.Transfer"
    end
end

-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:GetAbilityTextureName()
    return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function undying_horde_decay:CosmeticChanged()
    local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
    if CustomEffects and CustomEffects.texture then
        self.pDecay = sIconToEffectPath[CustomEffects.texture][1]
        self.pXfer = sIconToEffectPath[CustomEffects.texture][2]
        self.pBuff = sIconToEffectPath[CustomEffects.texture][3]
        self.pSoundCast = sIconToEffectPath[CustomEffects.texture][4]
        self.pSoundTarget = sIconToEffectPath[CustomEffects.texture][5]
        self.pSoundTransfer = sIconToEffectPath[CustomEffects.texture][6]
    end
end

-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:GetIntrinsicModifierName()
    return "modifier_undying_horde_decay_buff"
end

-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:GetCooldown(iLevel)
    if self:GetCaster():HasTalent("special_bonus_unique_undying_2") then
        return self.BaseClass.GetCooldown(self, iLevel) - self:GetCaster():GetTalentValue("special_bonus_unique_undying_2")
    else
        return self.BaseClass.GetCooldown(self, iLevel)
    end
end

-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

-------------------------------------------------------------------------------------------------------------------------

function undying_horde_decay:OnSpellStart()
    local caster = self:GetCaster()
    local position = self:GetCursorPosition()
    local damage = self:GetSpecialValueFor("decay_damage")
    local area = self:GetAOERadius()
    local duration = self:GetSpecialValueFor("duration")

    if caster:HasTalent("special_bonus_unique_undying_decay_damage") then
        damage = damage + ((caster.GetStrength and caster:GetStrength() or 0) * caster:GetTalentValue("special_bonus_unique_undying_decay_damage") / 100)
    end

    local intrinsic_modifier = caster:FindModifierByName("modifier_undying_horde_decay_buff")

    local stacks = 0

    local damageTable = {
        ability = self,
        attacker = caster,
        damage = damage,
        damage_type = self:GetAbilityDamageType(),
        victim = nil
    }

    EmitSoundOnLocationWithCaster(position, self.pSoundCast, caster)
    local decayFx = ParticleManager:CreateParticle(self.pDecay, PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(decayFx, 0, GetGroundPosition(position, nil))
    ParticleManager:SetParticleControl(decayFx, 1, Vector(radius, 0, 0))
    ParticleManager:SetParticleControl(decayFx, 2, caster:GetAbsOrigin())    
    ParticleManager:ReleaseParticleIndex(decayFx)

    local enemies = FindUnitsInRadius( caster:GetTeamNumber(), position, nil, area, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	if #enemies > 0 then
		for _,enemy in pairs(enemies) do
			if not enemy:IsInvulnerable() then
			    local strengthXferFx = ParticleManager:CreateParticle(self.pXfer, PATTACH_ABSORIGIN_FOLLOW, enemy)
                ParticleManager:SetParticleControlEnt(strengthXferFx, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
                ParticleManager:SetParticleControlEnt(strengthXferFx, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
                ParticleManager:ReleaseParticleIndex(strengthXferFx)
                EmitSoundOn(self.pSoundTransfer, caster)

                damageTable.victim = enemy
                ApplyDamage(damageTable)
			    EmitSoundOn(self.pSoundTarget, enemy)

                stacks = stacks + 1
			end
		end
	end      

    intrinsic_modifier:SetStackCount(intrinsic_modifier:GetStackCount() + stacks)
    
    if caster.CalculateStatBonus then
        caster:CalculateStatBonus(false)
    end
    
    Timers:CreateTimer(duration, function()
        if not intrinsic_modifier or intrinsic_modifier:IsNull() then return end

        intrinsic_modifier:SetStackCount(intrinsic_modifier:GetStackCount() - stacks)
        if caster.CalculateStatBonus then
            caster:CalculateStatBonus(false)
        end
    end)
end



----------------------------------------------------------------------------------------------
modifier_undying_horde_decay_buff = class({})

function modifier_undying_horde_decay_buff:IsHidden()   return self:GetStackCount() == 0 end

-------------------------------------------------------------------------------------------------------------------------

function modifier_undying_horde_decay_buff:OnStackCountChanged(iStackCount)
    if IsServer() then
        if iStackCount > 0 and not self.nBuffFX and not self:GetParent():GetName() == "npc_dota_thinker" then
            self.nBuffFX = ParticleManager:CreateParticle(self:GetAbility().pBuff, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        elseif iStackCount <= 0 and self.nBuffFX then
            ParticleManager:DestroyParticle(self.nBuffFX, false)
        end
    end
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_undying_horde_decay_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING
    }
end

-------------------------------------------------------------------------------------------------------------------------

function modifier_undying_horde_decay_buff:GetModifierBonusStats_Strength()
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("strength_stolen") * self:GetStackCount()
    end

    return 0
end
corpselord_decay = class({})
LinkLuaModifier("modifier_corpselord_decay_hud", "bosses/corpselord_decay.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_corpselord_decay_buff", "bosses/corpselord_decay.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_corpselord_decay_hud_debuff", "bosses/corpselord_decay.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_corpselord_decay_debuff", "bosses/corpselord_decay.lua", LUA_MODIFIER_MOTION_NONE)

local hud_modifier = "modifier_corpselord_decay_hud"
local hud_modifier_debuff = "modifier_corpselord_decay_hud_debuff"

function corpselord_decay:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end


function corpselord_decay:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorPosition()
    local damage = self:GetSpecialValueFor("damage")
    local area = self:GetAOERadius()
    local duration = self:GetSpecialValueFor("duration")
    local transfer_fx = "particles/econ/items/undying/undying_pale_augur/undying_pale_augur_decay_strength_xfer.vpcf"

    local sound_cast = "Hero_Undying.Decay.Cast.PaleAugur"
    local sound_target = "Hero_Undying.Decay.Target.PaleAugur"
    local sound_transfer = "Hero_Undying.Decay.Transfer.PaleAugur"
    EmitSoundOnLocationWithCaster(target, sound_cast, caster)

    local enemies = FindUnitsInRadius( caster:GetTeam(), target, nil, area, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	if #enemies > 0 then
		for _,enemy in pairs(enemies) do
			if enemy ~= nil then
				if enemy:IsRealHero() then
			    	caster:AddNewModifier(caster, self, "modifier_corpselord_decay_buff", {duration = duration})
			    	enemy:AddNewModifier(enemy, self, "modifier_corpselord_decay_debuff", {duration = duration})

			    	local strength_transfer_particle = ParticleManager:CreateParticle(transfer_fx, PATTACH_ABSORIGIN_FOLLOW, enemy)
                	ParticleManager:SetParticleControlEnt(strength_transfer_particle, 0, enemy, PATTACH_POINT_FOLLOW, "attach_hitloc", enemy:GetAbsOrigin(), true)
                	ParticleManager:SetParticleControlEnt(strength_transfer_particle, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
                	ParticleManager:ReleaseParticleIndex(strength_transfer_particle)
                	EmitSoundOn(sound_transfer, caster)

			    end
			    ApplyDamage({
					ability = self,
					attacker = caster,
					damage = damage,
					damage_type = self:GetAbilityDamageType(),
					victim = enemy
			    })
			    EmitSoundOn(sound_target, enemy)
			end
		end
	end   
    
    local decay_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_decay.vpcf", PATTACH_WORLDORIGIN, caster)
    ParticleManager:SetParticleControl(decay_particle, 0, target + Vector(0,0,20))
    ParticleManager:SetParticleControl(decay_particle, 1, Vector(radius, 0, 0))
    ParticleManager:SetParticleControl(decay_particle, 2, caster:GetAbsOrigin())    
    ParticleManager:ReleaseParticleIndex(decay_particle)
end



----------------------------------------------------------------------------------------------
modifier_corpselord_decay_hud = class({})


function modifier_corpselord_decay_hud:IsBuff()
    return true
end


function modifier_corpselord_decay_hud:GetTexture()
    return "undying_decay"
end


function modifier_corpselord_decay_hud:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,
    }
end


function modifier_corpselord_decay_hud:GetModifierExtraHealthBonus()
    return self:GetAbility():GetSpecialValueFor("tooltip_hp") * self:GetAbility():GetSpecialValueFor("strength_stolen") * self:GetStackCount()
end
----------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------
modifier_corpselord_decay_buff = class({})


function modifier_corpselord_decay_buff:IsHidden()
    return true
end


function modifier_corpselord_decay_buff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end


if IsServer() then
    function modifier_corpselord_decay_buff:OnCreated()
        local caster = self:GetCaster()
        if not caster:HasModifier(hud_modifier) then
            caster:AddNewModifier(caster, self:GetAbility(), hud_modifier, {})
        end
        local mod = caster:FindModifierByName(hud_modifier)
        mod:SetStackCount(mod:GetStackCount() + 1)
    end


    function modifier_corpselord_decay_buff:OnDestroy()
        local caster = self:GetCaster()
        if caster:HasModifier(hud_modifier) then
            local modifier = caster:FindModifierByName(hud_modifier)

            if modifier:GetStackCount() > 1 then
                modifier:SetStackCount(modifier:GetStackCount() - 1)
            else 
                modifier:Destroy()
            end
        end
    end
end
----------------------------------------------------------------------------------------------



----------------------------------------------------------------------------------------------
modifier_corpselord_decay_hud_debuff = class({})


function modifier_corpselord_decay_hud_debuff:IsDebuff()
    return true
end


function modifier_corpselord_decay_hud_debuff:GetTexture()
    return "undying_decay"
end

function modifier_corpselord_decay_hud_debuff:OnCreated()
    self.str = self:GetAbility():GetSpecialValueFor("strength_stolen")
end


function modifier_corpselord_decay_hud_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
    }
end 


function modifier_corpselord_decay_hud_debuff:GetModifierBonusStats_Strength()
        return self.str * self:GetStackCount() * (-1)
end
----------------------------------------------------------------------------------------------

----------------------------------------------------------------------------------------------
modifier_corpselord_decay_debuff = class({})


function modifier_corpselord_decay_debuff:IsHidden()
    return true
end


function modifier_corpselord_decay_debuff:GetAttributes()
    return MODIFIER_ATTRIBUTE_MULTIPLE
end


if IsServer() then
    function modifier_corpselord_decay_debuff:OnCreated()
        local caster = self:GetCaster()
        if not caster:HasModifier(hud_modifier_debuff) then
            caster:AddNewModifier(caster, self:GetAbility(), hud_modifier_debuff, {})
        end
        local mod = caster:FindModifierByName(hud_modifier_debuff)
        mod:SetStackCount(mod:GetStackCount() + 1)
    end


    function modifier_corpselord_decay_debuff:OnDestroy()
        local caster = self:GetCaster()
        if caster:HasModifier(hud_modifier_debuff) then
            local modifier = caster:FindModifierByName(hud_modifier_debuff)

            if modifier:GetStackCount() > 1 then
                modifier:SetStackCount(modifier:GetStackCount() - 1)
            else 
                modifier:Destroy()
            end
        end
    end
end
----------------------------------------------------------------------------------------------
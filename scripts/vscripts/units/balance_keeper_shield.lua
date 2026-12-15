LinkLuaModifier("modifier_balance_keeper_shield",           "units/balance_keeper_shield", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_balance_keeper_shield_enemy",     "units/balance_keeper_shield", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_balance_keeper_shield_thinker",   "units/balance_keeper_shield", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

balance_keeper_shield = class({})

--------------------------------------------------------------------------------

function balance_keeper_shield:Precache( context )
    PrecacheResource("particle",    "particles/units/heroes/hero_arc_warden/arc_warden_magnetic.vpcf", context)
    PrecacheResource("soundfile",   "soundevents/game_sounds_heroes/game_sounds_arc_warden.vsndevts", context)
end

--------------------------------------------------------------------------------

function balance_keeper_shield:OnSpellStart()
    local caster = self:GetCaster()

    CreateModifierThinker(
        caster, 
        self, 
        "modifier_balance_keeper_shield_thinker", 
        {duration = self:GetSpecialValueFor("duration")},
        self:GetCursorPosition(),
        caster:GetTeam(),
        false
    )

    caster:EmitSound("Hero_ArcWarden.MagneticField.Cast")
end

--------------------------------------------------------------------------------

modifier_balance_keeper_shield_thinker = class({})

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield_thinker:IsHidden()	            return true end
function modifier_balance_keeper_shield_thinker:IsPurgable()	        return false end

function modifier_balance_keeper_shield_thinker:IsAura()                      return true end
function modifier_balance_keeper_shield_thinker:IsAuraActiveOnDeath()         return false end
function modifier_balance_keeper_shield_thinker:GetAuraRadius()               return self.radius end
function modifier_balance_keeper_shield_thinker:GetAuraSearchFlags()          return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end
function modifier_balance_keeper_shield_thinker:GetAuraSearchTeam()           return DOTA_UNIT_TARGET_TEAM_BOTH end
function modifier_balance_keeper_shield_thinker:GetAuraSearchType()           return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_balance_keeper_shield_thinker:GetModifierAura()             return self.aura_modifier end

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield_thinker:GetAuraEntityReject(hEntity)
	self.aura_modifier = hEntity:GetTeamNumber() == self:GetParent():GetTeamNumber() and "modifier_balance_keeper_shield" or "modifier_balance_keeper_shield_enemy"
	return false
end

--------------------------------------------------------------------------------


function modifier_balance_keeper_shield_thinker:OnCreated(kv)
	local ability = self:GetAbility()
    local parent = self:GetParent()

	self.radius = ability:GetSpecialValueFor("radius")
    self.aura_modifier = "modifier_balance_keeper_shield"

    if not IsServer() then return end
    self:GetParent():EmitSound("Hero_ArcWarden.MagneticField")

    local field_fx = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_magnetic.vpcf", PATTACH_ABSORIGIN, parent)
    ParticleManager:SetParticleControl(field_fx, 1, Vector(self.radius, 0, 0))
    self:AddParticle(field_fx, false, false, -1, false, false)
end

--------------------------------------------------------------------------------

modifier_balance_keeper_shield = class({})

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield:IsPurgable()    return false end

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield:OnCreated(kv)
	local ability = self:GetAbility()

    self.attack_speed = ability:GetSpecialValueFor("attack_speed_bonus")
    self.evasion_chance = ability:GetSpecialValueFor("evasion_chance")
end

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield:GetModifierEvasion_Constant(event)
    if IsClient() then
        return self.evasion_chance
    else
        local attacker = event.attacker

        if not attacker or not attacker:HasModifier("modifier_balance_keeper_shield_enemy") then
            return self.evasion_chance
        else
            return 0
        end
    end
end

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield:GetModifierAttackSpeedBonus_Constant(event)
    return self.attack_speed
end

--------------------------------------------------------------------------------

modifier_balance_keeper_shield_enemy = class({})

--------------------------------------------------------------------------------

function modifier_balance_keeper_shield_enemy:IsHidden()    return true end
function modifier_balance_keeper_shield_enemy:IsPurgable()  return false end
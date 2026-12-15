LinkLuaModifier("modifier_skeleton_boss_doom", "bosses/spooky_meme/skeleton_boss_doom", LUA_MODIFIER_MOTION_NONE)

skeleton_boss_doom = class({})

function skeleton_boss_doom:Precache( context )
	PrecacheResource( "particle", "particles/status_fx/status_effect_doom.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_doom_bringer/doom_bringer_doom.vpcf", context )
	PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_doombringer.vsndevts", context )
end

function skeleton_boss_doom:OnSpellStart()
	local target = self:GetCursorTarget()
	local duration = self:GetSpecialValueFor("duration")

	if target:TriggerSpellAbsorb( self ) then return end

	EmitSoundOn("SK_Doom", self:GetCaster())
	EmitSoundOn("Hero_DoomBringer.Doom", target)

	if GetMapName() ~= "Horde_5p" then
		duration = duration * 0.5
		print("ok")
	end

	target:AddNewModifier(self:GetCaster(), self, "modifier_skeleton_boss_doom", {duration = duration * (1 - target:GetStatusResistance())})
	
end


----------------------------------------------------------------------------------------------------
if modifier_skeleton_boss_doom == nil then modifier_skeleton_boss_doom = class({}) end

function modifier_skeleton_boss_doom:IsHidden()			return false end
function modifier_skeleton_boss_doom:IsDebuff()			return true end
function modifier_skeleton_boss_doom:IsPurgable()		return false end
function modifier_skeleton_boss_doom:IsPurgeException() return false end
function modifier_skeleton_boss_doom:RemoveOnDeath()	return true end
function modifier_skeleton_boss_doom:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

function modifier_skeleton_boss_doom:OnCreated()
	self.caster = self:GetCaster()
	self.damage = self:GetAbility():GetSpecialValueFor("damage")
	self.deniable_pct = self:GetAbility():GetSpecialValueFor("deniable_pct")
	if not IsServer() then return end
	self.damageTable = {
		attacker = self.caster,
		victim = self:GetParent(),
		damage = self.damage,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self:GetAbility()
	}
	self:StartIntervalThink(1 * (1 - self:GetParent():GetStatusResistance()))
	self:GetParent():Purge(true, false, false, false, false)
end

function modifier_skeleton_boss_doom:OnDestroy()
	StopSoundOn("Hero_DoomBringer.Doom", self:GetParent())
end

function modifier_skeleton_boss_doom:OnIntervalThink()
	if not IsServer() then return end
	ApplyDamage(self.damageTable)
end

function modifier_skeleton_boss_doom:CheckState()
	local deniable = false
	if self:GetParent():GetHealthPercent() < self.deniable_pct then
		deniable = true
	end

	local state = {
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
		[MODIFIER_STATE_PASSIVES_DISABLED] = true,
		[MODIFIER_STATE_SPECIALLY_DENIABLE] = deniable
	}

	return state
end

function modifier_skeleton_boss_doom:DeclareFunctions()
	local funcs = {
        MODIFIER_PROPERTY_TOOLTIP
    }
    return funcs
end

function modifier_skeleton_boss_doom:OnTooltip()
	return self.damage
end

function modifier_skeleton_boss_doom:GetEffectName()
	return "particles/units/heroes/hero_doom_bringer/doom_bringer_doom.vpcf"
end

function modifier_skeleton_boss_doom:GetStatusEffectName()
	return "particles/status_fx/status_effect_doom.vpcf"
end

function modifier_skeleton_boss_doom:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_skeleton_boss_doom:StatusEffectPriority()
	return MODIFIER_PRIORITY_SUPER_ULTRA
end
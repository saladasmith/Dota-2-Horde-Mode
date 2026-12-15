LinkLuaModifier("modifier_shadow_shaman_horde_voodoo", 			"heroes/hero_shadow_shaman/shadow_shaman_horde_voodoo", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_shadow_shaman_horde_voodoo_passive", 	"heroes/hero_shadow_shaman/shadow_shaman_horde_voodoo", LUA_MODIFIER_MOTION_NONE)

----------------------------------------------------------------------------------------------------

shadow_shaman_horde_voodoo = class({})

----------------------------------------------------------------------------------------------------

function shadow_shaman_horde_voodoo:Precache( context )
	PrecacheResource("particle", "particles/status_fx/status_effect_shaman_shackle.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_shadowshaman/shadowshaman_shackle.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_shadowshaman.vsndevts", context )
end

----------------------------------------------------------------------------------------------------

function shadow_shaman_horde_voodoo:Spawn()
	if IsClient() then return end

	Timers:CreateTimer(0.1, function()
		local hPlayerHero = PlayerResource:GetSelectedHeroEntity(self:GetCaster():GetPlayerOwnerID())

		if not hPlayerHero or hPlayerHero:IsNull() or hPlayerHero.bAddedVodoo then return end

		hPlayerHero.bAddedVodoo = true
		
		hPlayerHero:AddAbility("shadow_shaman_voodoo")
	end)
end

----------------------------------------------------------------------------------------------------

function shadow_shaman_horde_voodoo:OnUpgrade()
	local hOriginal = self:GetCaster():FindAbilityByName("shadow_shaman_voodoo")

	if hOriginal then hOriginal:SetLevel(self:GetLevel()) end
end

----------------------------------------------------------------------------------------------------

function shadow_shaman_horde_voodoo:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

----------------------------------------------------------------------------------------------------

function shadow_shaman_horde_voodoo:CastFilterResultTarget(hTarget)
	if self:GetSpecialValueFor("can_target_allies") == 1 then
		return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, self:GetCaster():GetTeamNumber())
	end

	return self.BaseClass.CastFilterResultTarget(self, hTarget)
end

----------------------------------------------------------------------------------------------------

function shadow_shaman_horde_voodoo:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local hOriginal = self:GetCaster():FindAbilityByName("shadow_shaman_voodoo")

	if caster:GetTeam() == target:GetTeam() and hOriginal then
		hOriginal:OnSpellStart()
		return
	end

	local radius = self:GetSpecialValueFor("radius")
	local duration = self:GetSpecialValueFor("duration")

	local enemies = FindUnitsInRadius( caster:GetTeam(), target:GetOrigin(), target, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	if #enemies > 0 then
		for _,enemy in pairs(enemies) do
			enemy:AddNewModifier(self:GetCaster(), self, "modifier_shadow_shaman_horde_voodoo", {duration = duration * (1 - enemy:GetStatusResistance())})
			enemy:EmitSound("General.Illusion.Create")
		end
	end

	if caster:GetName() == "npc_dota_hero_shadow_shaman" and RollPseudoRandomPercentage(30, 0, self) then
		EmitSoundOnEntityForPlayer("HordeShadowShaman.VoodooCast", caster, caster:GetPlayerOwnerID())
	end
end

----------------------------------------------------------------------------------------------------

if modifier_shadow_shaman_horde_voodoo == nil then modifier_shadow_shaman_horde_voodoo = class({}) end

----------------------------------------------------------------------------------------------------

function modifier_shadow_shaman_horde_voodoo:IsPurgable()		return false end

----------------------------------------------------------------------------------------------------

function modifier_shadow_shaman_horde_voodoo:OnCreated( kv )
	local ability = self:GetAbility()
	local parent = self:GetParent()

	self.movespeed = ability:GetSpecialValueFor( "movespeed" )
	self.damage_amp = ability:GetSpecialValueFor( "damage_amp" )

	if not IsServer() then return end

	ParticleManager:ReleaseParticleIndex(
		ParticleManager:CreateParticle("particles/units/heroes/hero_shadowshaman/shadowshaman_voodoo.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
	)

	EmitSoundOn("Hero_ShadowShaman.Hex.Target", parent)

	if parent:IsIllusion() then
		parent:Kill( ability, self:GetCaster() )
	end
end

----------------------------------------------------------------------------------------------------


function modifier_shadow_shaman_horde_voodoo:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BASE_OVERRIDE,
		MODIFIER_PROPERTY_MODEL_CHANGE,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
	}
end

----------------------------------------------------------------------------------------------------

function modifier_shadow_shaman_horde_voodoo:CheckState()
	return {
		[MODIFIER_STATE_HEXED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
	}
end

----------------------------------------------------------------------------------------------------

function modifier_shadow_shaman_horde_voodoo:GetModifierIncomingDamage_Percentage()
	return self.damage_amp
end

----------------------------------------------------------------------------------------------------

function modifier_shadow_shaman_horde_voodoo:GetModifierMoveSpeedOverride()
	return self.movespeed
end

----------------------------------------------------------------------------------------------------

function modifier_shadow_shaman_horde_voodoo:GetModifierModelChange()
	return "models/props_gameplay/chicken.vmdl"
end

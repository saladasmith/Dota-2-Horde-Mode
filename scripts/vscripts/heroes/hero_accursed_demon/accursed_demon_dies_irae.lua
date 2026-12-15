LinkLuaModifier("modifier_accursed_demon_dies_irae", 			"heroes/hero_accursed_demon/accursed_demon_dies_irae.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_accursed_demon_dies_irae_thinker", 	"heroes/hero_accursed_demon/accursed_demon_dies_irae.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

accursed_demon_dies_irae = class({})

--------------------------------------------------------------------------------

function accursed_demon_dies_irae:Precache( context )
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_dies_irae.vpcf", context)
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_dies_irae_lightning.vpcf", context)
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae:GetAssociatedSecondaryAbilities()
	return "accursed_demon_dies_irae_teleport"
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae:OnUpgrade()
	local hTeleportAbility = self:GetCaster():FindAbilityByName("accursed_demon_dies_irae_teleport")
	if hTeleportAbility and not hTeleportAbility:IsTrained() then
		hTeleportAbility:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae:GetCastRange(vLocation,  hTarget)
	if self:GetCaster():HasTalent("special_bonus_unique_accursed_demon_dies_irae_range") then
		return 100000
	else
		return self.BaseClass.GetCastRange(self, vLocation,  hTarget)
	end
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local flDelay = self:GetSpecialValueFor("delay")
	local flDuration = self:GetSpecialValueFor("teleport_window") + flDelay + 0.2
	local sTeleport = self:GetAssociatedSecondaryAbilities()

	local hThinker = CreateModifierThinker(hCaster, self, "modifier_accursed_demon_dies_irae_thinker", {duration = flDuration}, vPosition, hCaster:GetTeamNumber(), false)
	AddFOWViewer(hCaster:GetTeamNumber(), vPosition, self:GetSpecialValueFor("radius"), flDuration - 0.2, false)

	hCaster:FindAbilityByName(self:GetAssociatedSecondaryAbilities()):StartCooldown(flDelay + 0.2)
	hCaster:SwapAbilities(self:GetAbilityName(), sTeleport, false, true)

	local hMod = hCaster:AddNewModifier(hCaster, self, "modifier_accursed_demon_dies_irae", {duration = flDuration - 0.2})
	hMod.vPosition = vPosition
	hMod.nThinkerID = hThinker:entindex()

	EmitSoundOnLocationWithCaster(vPosition, "AccursedDemon.DiesIraePortal", hCaster)
	EmitSoundOnLocationWithCaster(vPosition, "AccursedDemon.DiesIraePortalLayer", hCaster)
end

--------------------------------------------------------------------------------

modifier_accursed_demon_dies_irae = modifier_accursed_demon_dies_irae or class({})

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae:IsPurgable() 		return false end
function modifier_accursed_demon_dies_irae:IsPurgeException() 	return false end
function modifier_accursed_demon_dies_irae:RemoveOnDeath()		return true end
function modifier_accursed_demon_dies_irae:IsHidden()			return true end
function modifier_accursed_demon_dies_irae:GetAttributes()		return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae:OnDestroy()
	if IsServer() then
		if not self.bManualDestruction then
			local hAbility = self:GetAbility()
			self:GetParent():SwapAbilities(hAbility:GetAssociatedSecondaryAbilities(), hAbility:GetAbilityName(), false, true)
		end
	end
end

--------------------------------------------------------------------------------

modifier_accursed_demon_dies_irae_thinker = modifier_accursed_demon_dies_irae_thinker or class({})

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_thinker:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local hCaster = self:GetCaster()

	self.nRadius = hAbility:GetSpecialValueFor("radius")
	self.flStunDuration = hAbility:GetSpecialValueFor("mini_stun")

	if hCaster:HasTalent("special_bonus_unique_accursed_demon_dies_irae_stun") then
		self.flStunDuration = self.flStunDuration + hCaster:GetTalentValue("special_bonus_unique_accursed_demon_dies_irae_stun")
	end

	if IsServer() then
		self.hDamageTable = {
			victim = nil,
			attacker = self:GetCaster(),
			damage = hAbility:GetSpecialValueFor("damage"),
			damage_type = hAbility:GetAbilityDamageType(),
			damage_flags = 0,
			ability = hAbility,
		}

		local nPortalFX = ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(nPortalFX, 0, hParent:GetAbsOrigin() + Vector(0, 0, 500))
		ParticleManager:SetParticleControl(nPortalFX, 6, hParent:GetAbsOrigin() + Vector(0, 0, 500))
		self:AddParticle(nPortalFX, false, false, -1, false, false)

		self:StartIntervalThink(hAbility:GetSpecialValueFor("delay"))
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_thinker:OnIntervalThink()
	self:StartIntervalThink(-1)

	local hParent = self:GetParent()
	local hEnemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hParent:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

	if #hEnemies > 0 then
		EmitSoundOnLocationWithCaster(hParent:GetAbsOrigin(), "AccursedDemon.DiesIraePortalDamage", self:GetCaster())
	end

	for _, hEnemy in pairs(hEnemies) do
		self.hDamageTable.victim = hEnemy
		ApplyDamage(self.hDamageTable)

		hEnemy:AddNewModifier(hParent, self:GetAbility(), "modifier_stunned", {duration = self.flStunDuration * (1 - hEnemy:GetStatusResistance())})

		local nLightningFX = ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_lightning.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(nLightningFX, 0, hParent:GetAbsOrigin() + Vector(0, 0, 500))
		ParticleManager:SetParticleControlEnt(nLightningFX, 1, hEnemy, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		ParticleManager:ReleaseParticleIndex(nLightningFX)
		EmitSoundOn("AccursedDemon.DiesIraePortalTarget", hEnemy)
	end
end
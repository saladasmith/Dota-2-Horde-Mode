LinkLuaModifier("modifier_enigma_horde_malefice", 	"heroes/hero_enigma/enigma_horde_malefice", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

enigma_horde_malefice = class({})

--------------------------------------------------------------------------------

function enigma_horde_malefice:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_enigma/enigma_malefice.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_enigma_malefice.vpcf", context)
end

--------------------------------------------------------------------------------

function enigma_horde_malefice:GetAOERadius()
	return self:GetSpecialValueFor("radius")
end

--------------------------------------------------------------------------------

function enigma_horde_malefice:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local flDuration = self:GetSpecialValueFor("duration")
	local nRadius = self:GetSpecialValueFor("radius")

	if hCaster:HasTalent("special_bonus_unique_enigma_2") then
		flDuration = flDuration + hCaster:GetTalentValue("special_bonus_unique_enigma_2")
	end

	if hTarget:TriggerSpellAbsorb(self) then
		return 0
	end

	local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hTarget:GetOrigin(), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)
	for _, hEnemy in pairs(hEnemies) do
		if hEnemy and not hEnemy:IsNull() and IsValidEntity(hEnemy) and hEnemy:IsAlive() then
			hEnemy:AddNewModifier(hCaster, self, "modifier_enigma_horde_malefice", {duration = flDuration * (1 - hTarget:GetStatusResistance()), bMain = hEnemy == hTarget})
			EmitSoundOn("Hero_Enigma.Malefice", hEnemy)
		end
	end

end

--------------------------------------------------------------------------------

modifier_enigma_horde_malefice = class({})

function modifier_enigma_horde_malefice:IsPurgable()	return true end
--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:OnCreated(kv)
	local hCaster = self:GetCaster()
	local hAbility = self:GetAbility()
	self.flRate = hAbility:GetSpecialValueFor("tick_rate")
	self.flStunDuration = hAbility:GetSpecialValueFor("stun_duration")
	self.nDamage = hAbility:GetSpecialValueFor("damage")

	if hCaster:HasTalent("special_bonus_unique_enigma_6") then
		self.flStunDuration = self.flStunDuration + hCaster:GetTalentValue("special_bonus_unique_enigma_6")
	end

	if hCaster:HasTalent("special_bonus_unique_enigma_5") then
		self.nDamage = self.nDamage + hCaster:GetTalentValue("special_bonus_unique_enigma_5")
	end
	
	if IsServer() then
		self.hDamageTable = {
			victim = self:GetParent(),
			attacker = self:GetCaster(),
			damage = self.nDamage,
			damage_type = hAbility:GetAbilityDamageType(),
			ability = self
		}

		self.bMain = ParseBool(kv.bMain)

		self:StartIntervalThink(self.flRate)
		self:OnIntervalThink()
	end
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:OnIntervalThink()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	ApplyDamage(self.hDamageTable)

	hParent:AddNewModifier(hCaster, self:GetAbility(), "modifier_stunned", {duration = self.flStunDuration * (1 - hParent:GetStatusResistance())})
	EmitSoundOn("Hero_Enigma.MaleficeTick", hParent)

	if hCaster:HasShard() and self.bMain then
		local hSpawnAbility = hParent:FindAbilityByName("enigma_demonic_conversion")
		if not hSpawnAbility then hSpawnAbility = self:GetAbility() end

		local hEidolon = CreateUnitByName("npc_dota_dire_eidolon", hParent:GetAbsOrigin(), true, hCaster, hCaster, hCaster:GetTeamNumber())
		hEidolon:SetControllableByPlayer(hCaster:GetPlayerID(), true)

		hEidolon:AddNewModifier(hCaster, hSpawnAbility, "modifier_demonic_conversion", {duration = 40})
		FindClearRandomPositionAroundUnit(hEidolon, hParent, hParent:GetPaddedCollisionRadius())
	end
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2
	}
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:OnTooltip()
	return self.nDamage
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:OnTooltip2()
	return self.flStunDuration
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:GetEffectName()
	return "particles/units/heroes/hero_enigma/enigma_malefice.vpcf"
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------

function modifier_enigma_horde_malefice:GetStatusEffectName()
	return "particles/status_fx/status_effect_enigma_malefice.vpcf"
end
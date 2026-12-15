LinkLuaModifier( "modifier_bloodseeker_horde_bloodrage", "heroes/hero_bloodseeker/bloodseeker_horde_bloodrage", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------


bloodseeker_horde_bloodrage = class({})
--------------------------------------------------------------------------------

function bloodseeker_horde_bloodrage:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_bloodrage.vpcf", context)
end

--------------------------------------------------------------------------------

function bloodseeker_horde_bloodrage:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("duration")

	hCaster:AddNewModifier(hCaster, self, "modifier_bloodseeker_horde_bloodrage", {duration = flDuration})

	EmitSoundOn("hero_bloodseeker.bloodRage", hCaster)

	if hCaster:GetName() == "npc_dota_hero_bloodseeker" then
		EmitSoundOnEntityForPlayer("HordeBloodseeker.BloodrageCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_bloodseeker_horde_bloodrage = class({})

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:IsPurgable()	return true end

--------------------------------------------------------------------------------
function modifier_bloodseeker_horde_bloodrage:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local interval = 0.75
	self.nAttackSpeed = hAbility:GetSpecialValueFor("attack_speed")
	self.nSpellAmp = hAbility:GetSpecialValueFor("spell_amp")
	self.flHealthCost = hAbility:GetSpecialValueFor("damage_pct") * interval

	if not IsServer() then return end	

	self.hSelfDamageTable = {
		ability = hAbility,
		victim = hParent,
		attacker = hParent,
		damage = 1,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_NON_LETHAL
	}

	self:StartIntervalThink(interval)
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:OnRefresh(kv)
	local hAbility = self:GetAbility()
	self.nAttackSpeed = hAbility:GetSpecialValueFor("attack_speed")
	self.nSpellAmp = hAbility:GetSpecialValueFor("spell_amp")
	self.flHealthCost = hAbility:GetSpecialValueFor("damage_pct")
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:OnIntervalThink()
	local hParent = self:GetParent()

	if not hParent:IsInvulnerable() then
		self.hSelfDamageTable.damage = hParent:GetMaxHealth() * self.flHealthCost / 100
		ApplyDamage(self.hSelfDamageTable)
	end
end

--------------------------------------------------------------------------------
function modifier_bloodseeker_horde_bloodrage:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
	}
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:GetModifierProcAttack_BonusDamage_Pure(event)
	if not IsServer() then return end
	local hAttacker = event.attacker
	local hTarget = event.target
	local hAbility = self:GetAbility()

	if hAttacker ~= self:GetCaster() or not hAttacker:HasShard() or not hTarget then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() then
		return 0
	end

	local nDamage = hAbility:GetSpecialValueFor("max_health_dmg_pct") / 100
	local nDamageMax = hAbility:GetSpecialValueFor("max_health_dmg_pct_max")

	return math.min(nDamageMax, hTarget:GetMaxHealth() * nDamage)
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:GetModifierSpellAmplify_Percentage()
	return self.nSpellAmp
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:GetEffectName()
	return "particles/units/heroes/hero_bloodseeker/bloodseeker_bloodrage.vpcf"
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_horde_bloodrage:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
LinkLuaModifier("modifier_tidehunter_horde_blubber",	"heroes/hero_tidehunter/tidehunter_horde_blubber", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

tidehunter_horde_blubber = class({})
--------------------------------------------------------------------------------

function tidehunter_horde_blubber:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_tidehunter/tidehunter_krakenshell_purge.vpcf", context)
end

--------------------------------------------------------------------------------

function tidehunter_horde_blubber:GetIntrinsicModifierName()
    return "modifier_tidehunter_horde_blubber"
end

--------------------------------------------------------------------------------

modifier_tidehunter_horde_blubber = class({})

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_blubber:IsPurgable()		return false end
function modifier_tidehunter_horde_blubber:IsHidden()		return true end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_blubber:OnCreated(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nThreshold = hAbility:GetSpecialValueFor("damage_cleanse")
	self.nResetInterval = hAbility:GetSpecialValueFor("damage_reset_interval")

	if IsServer() then
		self.nCurrentDamage = 0
		self.flLastDamageInstance = -1
		self:StartIntervalThink(0.1)
	end
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_blubber:OnRefresh(kv)
	local hParent = self:GetParent()
	local hAbility = self:GetAbility()

	self.nThreshold = hAbility:GetSpecialValueFor("damage_cleanse")
	self.nResetInterval = hAbility:GetSpecialValueFor("damage_reset_interval")
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_blubber:OnIntervalThink()
	if GameRules:GetGameTime() > self.flLastDamageInstance + self.nResetInterval then
		self.nCurrentDamage = 0
	end
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_blubber:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_tidehunter_horde_blubber:OnTakeDamage(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local flDamage = params.damage
		local hAbility = params.inflictor

		if hTarget ~= self:GetParent() or hTarget:PassivesDisabled() then
			return 0
		end
		self.flLastDamageInstance = GameRules:GetGameTime()
		self.nCurrentDamage = self.nCurrentDamage + flDamage

		if self.nCurrentDamage >= self.nThreshold then
			self.nCurrentDamage = 0
			hTarget:Purge(false, true, false, true, true)
			
			EmitSoundOn("Hero_Tidehunter.KrakenShell", hTarget)
			ParticleManager:ReleaseParticleIndex(
				ParticleManager:CreateParticle("particles/units/heroes/hero_tidehunter/tidehunter_krakenshell_purge.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
			)

			if self:GetAbility():GetSpecialValueFor("smash_on_purge") > 0 then
				local hAnchorSmash = hTarget:FindAbilityByName("tidehunter_anchor_smash")
				if not hAnchorSmash or not hAnchorSmash:IsTrained() then return end
				hAnchorSmash:OnSpellStart()
			end
		end
	end
end
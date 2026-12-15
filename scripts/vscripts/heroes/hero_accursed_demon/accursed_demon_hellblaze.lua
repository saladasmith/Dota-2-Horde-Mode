LinkLuaModifier("modifier_accursed_demon_hellblaze", 		"heroes/hero_accursed_demon/accursed_demon_hellblaze.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_accursed_demon_hellblaze_debuff", "heroes/hero_accursed_demon/accursed_demon_hellblaze.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

accursed_demon_hellblaze = class({})
--------------------------------------------------------------------------------

function accursed_demon_hellblaze:Precache( context )
    PrecacheResource("particle", "particles/accursed_demon/accursed_demon_hellblaze.vpcf", context)
end

--------------------------------------------------------------------------------

function accursed_demon_hellblaze:GetIntrinsicModifierName()
    return "modifier_accursed_demon_hellblaze"
end

--------------------------------------------------------------------------------

modifier_accursed_demon_hellblaze = class({})

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze:IsPurgable()	return false end
function modifier_accursed_demon_hellblaze:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze:OnCreated(kv)
	local hParent = self:GetParent()

	if hParent:IsIllusion() then
		self:Destroy()
		return
	end

	local hAbility = self:GetAbility()

	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.nDamagePct = hAbility:GetSpecialValueFor("damage_pct")

	if IsServer() then
		self.hMarkedTargets = {}

		self.hDamageTable = {
			victim = nil,
			attacker = hParent,
			damage = 0,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			ability = hAbility,
		}
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze:OnRefresh(kv)
	local hAbility = self:GetAbility()
	
	self.flDuration = hAbility:GetSpecialValueFor("duration")
	self.nDamagePct = hAbility:GetSpecialValueFor("damage_pct")
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker ~= self:GetParent() or hAttacker:PassivesDisabled() then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
			return 0
		end

		self.hDamageTable.damage = hAttacker:GetAverageTrueAttackDamage(nil) * self.nDamagePct / 100

		--print(self.hDamageTable.damage)

		for _, hEnemy in pairs(self.hMarkedTargets) do
			if hEnemy and not hEnemy:IsNull() and hEnemy:IsAlive() then
				self.hDamageTable.victim = hEnemy
				ApplyDamage(self.hDamageTable)
				PopupDamage(hEnemy, math.floor(self.hDamageTable.damage))
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze:OnTakeDamage(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.unit
		local flDamage = params.damage
		local hAbility = params.inflictor

		if hAttacker ~= self:GetParent() or hTarget == nil or hAttacker == hTarget then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hAttacker:PassivesDisabled() then
			return 0
		end

		if bit.band( params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION ) == DOTA_DAMAGE_FLAG_REFLECTION then
			return 0
		end

		if hAbility and hAbility == self:GetAbility() then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_accursed_demon_hellblaze_debuff", {duration = self.flDuration})
	end
end


--------------------------------------------------------------------------------

modifier_accursed_demon_hellblaze_debuff = class({})

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze_debuff:IsPurgable()	return true end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze_debuff:OnCreated(kv)
	if IsServer() then
		local hParent = self:GetParent()
		local hCaster = self:GetCaster()

		self.hModifier = self:GetCaster():FindModifierByName("modifier_accursed_demon_hellblaze")
		self.hModifier.hMarkedTargets[hParent:entindex()] = hParent
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze_debuff:OnDestroy()
	if IsServer() then
		if self.hModifier and not self.hModifier:IsNull() then
			self.hModifier.hMarkedTargets[self:GetParent():entindex()] = nil
		end
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze_debuff:GetEffectName()
	return "particles/accursed_demon/accursed_demon_hellblaze.vpcf"
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_hellblaze_debuff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
LinkLuaModifier("modifier_undead_bandit_zero_sign", 		"heroes/hero_undead_bandit/undead_bandit_zero_sign", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------

undead_bandit_zero_sign = class({})

--------------------------------------------------------------------------------

function undead_bandit_zero_sign:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_zero_sign/undead_bandit_zero_sign.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_zero_sign_right_claw.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_zero_sign_left_claw.vpcf", context)
	
end

--------------------------------------------------------------------------------

function undead_bandit_zero_sign:OnSpellStart()
	local hCaster = self:GetCaster()
	
	hCaster:AddNewModifier(hCaster, self, "modifier_undead_bandit_zero_sign", {duration = self:GetSpecialValueFor("duration")})
end

--------------------------------------------------------------------------------

modifier_undead_bandit_zero_sign = class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nPureDamagePct = hAbility:GetSpecialValueFor("pure_damage_pct") / 100

	if not IsServer() then return end
	self:SetStackCount(hAbility:GetSpecialValueFor("attack_count"))
	
	self:GetParent():AddNoDraw()

	local nZeroSignFX = ParticleManager:CreateParticle("particles/units/heroes/undead_bandit/undead_bandit_zero_sign/undead_bandit_zero_sign.vpcf", PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControlEnt(nZeroSignFX, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nZeroSignFX, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nZeroSignFX, 2, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:SetParticleControlEnt(nZeroSignFX, 3, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 150), true)
	ParticleManager:SetParticleControlEnt(nZeroSignFX, 4, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 150), true)
	self:AddParticle(nZeroSignFX, false, false, -1, false, false)

	EmitSoundOn("UndeadBandit.ZeroSign.Loop", self:GetParent())
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:OnDestroy()
	if not IsServer() then return end
	self:GetParent():RemoveNoDraw()
	StopSoundOn("UndeadBandit.ZeroSign.Loop", self:GetParent())
	EmitSoundOn("UndeadBandit.ZeroSign.End", self:GetParent())
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PURE,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:CheckState()
	return {
		[MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_UNTARGETABLE] = true,
	}
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:OnTooltip()
	return self.nPureDamagePct * 100
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:GetModifierProcAttack_BonusDamage_Pure(params)
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.target
	local sSwipeFX = "particles/units/heroes/undead_bandit/undead_bandit_zero_sign_right_claw.vpcf"

	if not hAttacker or not hTarget then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() then
		self:DecrementStackCount()
		return 0
	end

	local nDamage = math.floor(hAttacker:GetAverageTrueAttackDamage(nil) * self.nPureDamagePct)

	PopupDamage(hTarget, nDamage)

	if hAttacker:GetSequence() == "attack_anim" then
		sSwipeFX = "particles/units/heroes/undead_bandit/undead_bandit_zero_sign_left_claw.vpcf"
	end

	local nDiff = hTarget:GetAttachmentOrigin(hTarget:ScriptLookupAttachment("attach_hitloc")) - hAttacker:GetAttachmentOrigin(hAttacker:ScriptLookupAttachment("attach_hitloc"))

	local nSwipeFX = ParticleManager:CreateParticle(sSwipeFX, PATTACH_ABSORIGIN_FOLLOW, hTarget)
	ParticleManager:SetParticleControlEnt(nSwipeFX, 0, hAttacker, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", Vector(0, 0, nDiff.z), true)
	ParticleManager:ReleaseParticleIndex(nSwipeFX)

	self:DecrementStackCount()

	return nDamage
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:OnStackCountChanged(iStackCount)
	if self:GetStackCount() < 1 then
		self:Destroy()
	end
end

-----------------------------------------------------------------------------------------------------------

function modifier_undead_bandit_zero_sign:GetPriority()
	return 9999999
end
LinkLuaModifier("modifier_undead_bandit_banishing_kill", 		"heroes/hero_undead_bandit/undead_bandit_banishing_kill", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undead_bandit_banishing_kill_buff", 	"heroes/hero_undead_bandit/undead_bandit_banishing_kill", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

undead_bandit_banishing_kill = class({})

--------------------------------------------------------------------------------

function undead_bandit_banishing_kill:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_banishing_kill_buff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_banishing_kill_last_hit.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/undead_bandit/undead_bandit_banishing_kill_last_hit_tgt.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_undead_bandit/undead_bandit_banishing_kill_last_hit_layer.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function undead_bandit_banishing_kill:GetIntrinsicModifierName()
    return "modifier_undead_bandit_banishing_kill"
end

-------------------------------------------------------------------------------------------------------------------------

function undead_bandit_banishing_kill:OnSpellStart()
	local hCaster = self:GetCaster()
    
	hCaster:AddNewModifier(hCaster, self, "modifier_undead_bandit_banishing_kill_buff", {duration = self:GetSpecialValueFor("duration")})
	
	EmitSoundOn("UndeadBandit.BanishingStrike.Cast", hCaster)
end

--------------------------------------------------------------------------------

modifier_undead_bandit_banishing_kill = modifier_undead_bandit_banishing_kill or class({})

function modifier_undead_bandit_banishing_kill:IsPurgable() 		return false end
function modifier_undead_bandit_banishing_kill:IsPurgeException()	return false end
function modifier_undead_bandit_banishing_kill:GetAttributes()		return MODIFIER_ATTRIBUTE_PERMANENT end

--------------------------------------------------------------------------------

modifier_undead_bandit_banishing_kill_buff = modifier_undead_bandit_banishing_kill_buff or class({})

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:OnCreated(params)
	local hAbility = self:GetAbility()

	self.nDamagePerStack = hAbility:GetSpecialValueFor("damage_per_stack")
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:DeclareFunctions()
	return {
    	MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
    }
end

function modifier_undead_bandit_banishing_kill_buff:GetStackedDamage()
	return self.nDamagePerStack * self:GetCaster():GetModifierStackCount("modifier_undead_bandit_banishing_kill", self:GetCaster())
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:GetModifierPreAttack_BonusDamage()
	if IsServer() then
		return self:ShouldDamage() and self:GetStackedDamage() or 0
	else
		return 0
	end
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:OnTooltip()
	return self:GetStackedDamage()
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:ShouldDamage()
	local hTarget = self:GetParent():GetAggroTarget()
	return hTarget and not hTarget:IsBuilding() and not hTarget:IsOther() and hTarget:GetTeamNumber() ~= self:GetParent():GetTeamNumber()
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:OnAttackLanded(params)
	if not IsServer() then return end

	local hAttacker = params.attacker
	local hTarget = params.target
	local hAbility = self:GetAbility()
	local hMod = hAttacker:FindModifierByName("modifier_undead_bandit_banishing_kill")

	if hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or not hTarget or not hAbility then
		return 0
	end

	if hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
		return 0
	end

	if hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() then
		return 0
	end

	Timers:CreateTimer(FrameTime(), function()
		if hTarget:IsAlive() then return end
		hMod:IncrementStackCount()

		local nLastHitFX = ParticleManager:CreateParticle("particles/units/heroes/undead_bandit/undead_bandit_banishing_kill_last_hit.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
		ParticleManager:SetParticleControlEnt(nLastHitFX, 1, hAttacker, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
		ParticleManager:ReleaseParticleIndex(nLastHitFX)

		local nLayerFX = ParticleManager:CreateParticle("particles/units/heroes/hero_undead_bandit/undead_bandit_banishing_kill_last_hit_layer.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
		ParticleManager:SetParticleControlEnt(nLayerFX, 1, hAttacker, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
		ParticleManager:ReleaseParticleIndex(nLayerFX)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/undead_bandit/undead_bandit_banishing_kill_last_hit_tgt.vpcf", PATTACH_ABSORIGIN, hTarget))

		EmitSoundOn("UndeadBandit.BanishingStrike.LastHit", hTarget)
	end)

	SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, hTarget, self:GetStackedDamage(), hAttacker:GetPlayerOwner())
	self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:GetEffectName()
	return "particles/units/heroes/undead_bandit/undead_bandit_banishing_kill_buff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_undead_bandit_banishing_kill_buff:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
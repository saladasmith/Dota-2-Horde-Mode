LinkLuaModifier("modifier_inner_demon_purge", 			"bosses/inner_demon/inner_demon_purge", LUA_MODIFIER_MOTION_NONE)

inner_demon_purge = class({})

function inner_demon_purge:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_axe/axe_counterhelix.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_axe.vsndevts", context)
end



function inner_demon_purge:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local duration = self:GetDuration()
	target:Purge(true, false, false, false, false)
	target:AddNewModifier(caster, self, "modifier_inner_demon_purge", {duration = duration * (1 - target:GetStatusResistance())})
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_shadow_demon/shadow_demon_demonic_purge_cast.vpcf", PATTACH_ABSORIGIN, target))
	EmitSoundOn("Hero_ShadowDemon.DemonicPurge.Cast", caster)
end

modifier_inner_demon_purge = class({})

function modifier_inner_demon_purge:IsPurgable()		return false end
function modifier_inner_demon_purge:IsPurgeException()	return false end
function modifier_inner_demon_purge:RemoveOnDeath()		return true end

function modifier_inner_demon_purge:OnCreated()
	self.caster = self:GetCaster()
	self.max_duration = self:GetAbility():GetSpecialValueFor("duration")
	self.purge_damage = self:GetAbility():GetSpecialValueFor("purge_damage")
	self.max_slow = self:GetAbility():GetSpecialValueFor("max_slow")
	self.min_slow = self:GetAbility():GetSpecialValueFor("min_slow")
	self.current_slow = self.max_slow
	EmitSoundOn("Hero_ShadowDemon.DemonicPurge.Impact", self:GetParent())
	if IsServer() then
		self.damageTable = {
			attacker = self.caster,
			victim = self:GetParent(),
			damage = self.purge_damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility()
		}
		local direction = (self:GetParent():GetAbsOrigin() - self.caster:GetAbsOrigin()):Normalized()
		local purgedFx = ParticleManager:CreateParticle("particles/units/heroes/hero_shadow_demon/shadow_demon_demonic_purge.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControl(purgedFx, 0, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(purgedFx, 1, self:GetParent():GetAbsOrigin())
		ParticleManager:SetParticleControl(purgedFx, 3, direction)
		ParticleManager:SetParticleControl(purgedFx, 4, self:GetParent():GetAbsOrigin())
		self:AddParticle(purgedFx, false, false, -1, false, false)
		self:StartIntervalThink(0.1)
	end
end

function modifier_inner_demon_purge:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_ShadowDemon.DemonicPurge.Impact", self:GetParent())
		if self:GetCaster() then
			ApplyDamage(self.damageTable)
		end
		EmitSoundOn("Hero_ShadowDemon.DemonicPurge.Damage", self:GetParent())
	end
end

function modifier_inner_demon_purge:OnIntervalThink()
	self:GetParent():Purge(true, false, false, false, false)
end

function modifier_inner_demon_purge:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
	return funcs
end

function modifier_inner_demon_purge:CheckState()
	if self:GetRemainingTime() / self.max_duration > 0.66 then
		local state = {
			[MODIFIER_STATE_PASSIVES_DISABLED] = true
		}
		return state
	end
	return 0
end

function modifier_inner_demon_purge:GetModifierMoveSpeedBonus_Percentage()
	return -math.max(self.min_slow, self.current_slow * (self:GetRemainingTime() / self.max_duration))
end


LinkLuaModifier("modifier_zombie_king_rot","bosses/mini_boss/zombie_king/zombie_king_rot", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_zombie_king_rot_slow","bosses/mini_boss/zombie_king/zombie_king_rot", LUA_MODIFIER_MOTION_NONE)

zombie_king_rot	= zombie_king_rot or class({})
modifier_zombie_king_rot = modifier_zombie_king_rot or class({})
modifier_zombie_king_rot_slow = modifier_zombie_king_rot_slow or class({})

function zombie_king_rot:GetIntrinsicModifierName()
	return "modifier_zombie_king_rot"
end


function modifier_zombie_king_rot:IsPurgable() 			
	return false 
end
function modifier_zombie_king_rot:IsPermanent()			
	return false 
end

function modifier_zombie_king_rot:OnCreated()
	if not self:GetAbility() then self:Destroy() return end
	self.rot_radius	= self:GetAbility():GetSpecialValueFor("rot_radius")
	self.rot_tick = self:GetAbility():GetSpecialValueFor("rot_tick")
	self.rot_damage	= self:GetAbility():GetSpecialValueFor("rot_damage")
	self.stack_damage = self:GetAbility():GetSpecialValueFor("stack_damage")
	if not IsServer() then return end
	self.damage_per_tick = self.rot_damage * self.rot_tick
	local pEffect = "particles/econ/items/pudge/pudge_immortal_arm/pudge_immortal_arm_rot.vpcf"
	-----------------------------------
	self.checker = 0
	self.addStacks = 0
	-----------------------------------
	self.pfx = ParticleManager:CreateParticle(pEffect, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, 0, 0))
	self:AddParticle(self.pfx, false, false, -1, false, false)	
	
	self:StartIntervalThink(self.rot_tick)
	
	EmitSoundOn("Hero_Pudge.Rot", self:GetParent())
end

function modifier_zombie_king_rot:OnIntervalThink()
	if not self:GetAbility() then self:Destroy() return end
	
	if self.pfx then
		ParticleManager:SetParticleControl(self.pfx, 1, Vector(self.radius, 0, 0))
	end
	self.damage_per_tick = (self.rot_damage + self:GetStackCount() * self.stack_damage) * self.rot_tick

	self.checker = self.checker + self.rot_tick
	if self.checker >= 1 then 
		self.addStacks = 1
		self.checker = 0
	end

	for _, enemy in pairs(FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetParent():GetAbsOrigin(), nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)) do
		if enemy:FindModifierByNameAndCaster("modifier_zombie_king_rot_slow", self:GetCaster()) then
			ApplyDamage({
				victim 			= enemy,
				damage 			= self.damage_per_tick,
				damage_type		= DAMAGE_TYPE_MAGICAL,
				damage_flags 	= DOTA_DAMAGE_FLAG_NONE,
				attacker 		= self:GetCaster(),
				ability 		= self:GetAbility()
			})
			if self.addStacks == 1 then self:SetStackCount(self:GetStackCount()+1) end
		end
	end
	if self.addStacks == 1 then self.addStacks = 0 end
end

function modifier_zombie_king_rot:OnDestroy()
	if not IsServer() then return end
	
	StopSoundOn("Hero_Pudge.Rot", self:GetParent())
end

function modifier_zombie_king_rot:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_zombie_king_rot:OnTooltip()
	return self.stack_damage
end

function modifier_zombie_king_rot:IsAura()						return true end
function modifier_zombie_king_rot:IsAuraActiveOnDeath() 		return false end

function modifier_zombie_king_rot:GetAuraRadius()				return self:GetAbility():GetSpecialValueFor("rot_radius") end
function modifier_zombie_king_rot:GetAuraSearchFlags()			return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_zombie_king_rot:GetAuraSearchTeam()			return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_zombie_king_rot:GetAuraSearchType()			return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_zombie_king_rot:GetModifierAura()				return "modifier_zombie_king_rot_slow" end

----------------------------------
-- MODIFIER_zombie_king_rot_SLOW --
----------------------------------

function modifier_zombie_king_rot_slow:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_zombie_king_rot_slow:GetModifierMoveSpeedBonus_Percentage()
	if not self:GetAbility() then self:Destroy() return end

	self.rot_slow = self:GetAbility():GetSpecialValueFor("rot_slow")

	return self.rot_slow
end
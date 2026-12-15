modifier_generic_forced_attack = class({})


function modifier_generic_forced_attack:IsDebuff()
	return false
end

function modifier_generic_forced_attack:IsHidden()
	return true
end

function modifier_generic_forced_attack:IsPermanent()
	return false
end

function modifier_generic_forced_attack:RemoveOnDeath()
	return true
end

function modifier_generic_forced_attack:OnCreated(table)
	self:StartIntervalThink(1.6)
end

function modifier_generic_forced_attack:OnIntervalThink()
	if not IsServer() then return end
	local enemies = FindUnitsInRadius( self:GetParent():GetTeam(), self:GetParent():GetOrigin(), self:GetParent(), self:GetParent():Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false )
	if #enemies > 0 and enemies[1]:IsAlive() then
		self:GetParent():FaceTowards(enemies[1]:GetOrigin())
		self:GetParent():StartGesture(ACT_DOTA_ATTACK)
		self:GetParent():PerformAttack(enemies[1], true, true, true--[[]], true, true, false, false)
	end
end

LinkLuaModifier( "modifier_bloodseeker_blood_frenzy_lua", "heroes/hero_bloodseeker/bloodseeker_blood_frenzy_lua", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

bloodseeker_blood_frenzy_lua = class({})

--------------------------------------------------------------------------------

function bloodseeker_blood_frenzy_lua:GetIntrinsicModifierName()
	return "modifier_bloodseeker_blood_frenzy_lua"
end

--------------------------------------------------------------------------------

modifier_bloodseeker_blood_frenzy_lua = class({})

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:IsPurgable()				return false end
function modifier_bloodseeker_blood_frenzy_lua:AllowIllusionDuplicate()	return false end
function modifier_bloodseeker_blood_frenzy_lua:IsPermanent()			return true end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:OnCreated( kv )
	if not IsServer() then return end

	if self:GetCaster():IsIllusion() then
		self:Destroy()
		return
	end

	local ability = self:GetAbility()

	self.bloodFx = false
	self.current_stacks = 0

	self.max_stacks = ability:GetSpecialValueFor("max_stacks")
	self.duration = ability:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:OnRefresh( kv )
	if not IsServer() then return end

	local ability = self:GetAbility()
	self.duration = ability:GetSpecialValueFor("duration")
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
	}
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:OnDeath( params )
	if not IsServer() then return end
	local hAttacker = params.attacker
	local hTarget = params.unit
	local hAbility = self:GetAbility()

	if hAttacker == nil or hAttacker ~= self:GetParent() or hTarget == nil or hAbility == nil then
		return 0
	end

	if hTarget:IsBuilding() or hTarget:IsOther() then
		return 0
	end

	if hAttacker:PassivesDisabled() then
		return 0
	end
	
	self.current_stacks = self.current_stacks + 1
	self:SetStackCount(math.min(self.max_stacks, self.current_stacks))

	Timers:CreateTimer(self.duration, function() 
		self.current_stacks = self.current_stacks - 1
		self:SetStackCount(math.min(self.max_stacks, self.current_stacks))
	end)
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:OnStackCountChanged(iStackCount)
	if not IsServer() then return end

	if self:GetStackCount() ~= 0 then
		if self.bloodFx == false then
			self.bloodFx = true
			self.blood_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_thirst_owner.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
			self:AddParticle(self.blood_particle, false, false, -1, false, false)
		end
	else
		if self.bloodFx == true then
			self.bloodFx = false
			ParticleManager:DestroyParticle(self.blood_particle, false)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:GetModifierMoveSpeedBonus_Percentage()
	return self:GetStackCount() * self:GetAbility():GetSpecialValueFor("bonus_move_speed")
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:GetModifierBaseAttackTimeConstant()
	if self:GetCaster():HasTalent("special_bonus_unique_bloodseeker_frenzy") then
		if self.bat_check ~= true then
			self.bat_check = true
	        local current_bat = self:GetParent():GetBaseAttackTime()
	        local bat_reduction = self:GetParent():GetTalentValue("special_bonus_unique_bloodseeker_frenzy")
	        local new_bat = current_bat - bat_reduction * self:GetStackCount() / 100
	        self.bat_check = false
	        return new_bat
	    end
	end
end 

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:GetModifierIgnoreMovespeedLimit()
	return self:GetStackCount() > 0 and 1 or 0
end

--------------------------------------------------------------------------------

function modifier_bloodseeker_blood_frenzy_lua:GetModifierMoveSpeed_Limit()
	return self:GetAbility():GetSpecialValueFor("active_max_movespeed")
end
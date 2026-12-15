modifier_wraith_king_mortal_strike_lua = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_wraith_king_mortal_strike_lua:IsHidden()
	return self:GetStackCount()==0
end

function modifier_wraith_king_mortal_strike_lua:IsDebuff()
	return false
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_wraith_king_mortal_strike_lua:OnCreated( kv )
	-- references
	self.crit_chance = self:GetAbility():GetSpecialValueFor( "crit_chance" ) -- special value
	self.crit_mult = self:GetAbility():GetSpecialValueFor( "crit_mult" ) -- special value
	self.mortal_chance = self:GetAbility():GetSpecialValueFor( "mortal_chance" ) -- special value
	self.max_skeleton_charges = self:GetAbility():GetSpecialValueFor( "max_skeleton_charges" ) -- special value

	self.amountKilled = 0

end

function modifier_wraith_king_mortal_strike_lua:OnRefresh( kv )
	-- references
	self.crit_chance = self:GetAbility():GetSpecialValueFor( "crit_chance" ) -- special value
	self.crit_mult = self:GetAbility():GetSpecialValueFor( "crit_mult" ) -- special value
	self.mortal_chance = self:GetAbility():GetSpecialValueFor( "mortal_chance" ) -- special value
	self.max_skeleton_charges = self:GetAbility():GetSpecialValueFor( "max_skeleton_charges" ) -- special value

end

function modifier_wraith_king_mortal_strike_lua:OnDestroy( kv )

end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_wraith_king_mortal_strike_lua:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
	}

	return funcs
end

function modifier_wraith_king_mortal_strike_lua:GetModifierPreAttack_CriticalStrike( params )
	if IsServer() then
		local pass = false
		if params.target:GetTeamNumber()~=self:GetParent():GetTeamNumber() then
			pass = true
		end

		if pass and self:RollChance(self.crit_chance) then
			self.attack_record = params.record
			return self.crit_mult
		end
	end
	return 0
end
function modifier_wraith_king_mortal_strike_lua:GetModifierProcAttack_Feedback( params )
	if IsServer() then
		-- filter
		local pass = false
		if self.attack_record and params.record==self.attack_record then
			pass = true
			self.attack_record = nil
		end

		-- logic
		if pass then
			self:PlayEffects( params.target, self:GetCaster() )
		end
	end
end

function modifier_wraith_king_mortal_strike_lua:OnDeath( params )
	if not IsServer() then return end
	if params.attacker~=self:GetParent() then return end
	if self:GetCaster():GetTeamNumber()==params.unit:GetTeamNumber() then return end
	if params.unit:IsBuilding() then return end
	if self:GetParent():PassivesDisabled() then return end

	self.amountKilled = self.amountKilled + 1
	if self.amountKilled == 2 then 
		self:AddStack()
		self.amountKilled = 0
	end

end


--------------------------------------------------------------------------------
-- Graphics & Animations
function modifier_wraith_king_mortal_strike_lua:PlayEffects( target, caster )
	-- get resource
	local particle_impact = "particles/units/heroes/hero_skeletonking/skeleton_king_weapon_blur_critical.vpcf" -- remove
	local sound_impact = "Hero_SkeletonKing.CriticalStrike"


	-- play effect
	 local effect_impact = ParticleManager:CreateParticle( particle_impact, PATTACH_ABSORIGIN_FOLLOW, caster ) -- remove 
	-- -- todo: find correct particle control
	ParticleManager:SetParticleControl( effect_impact, 2, target:GetOrigin() ) -- remove 
	ParticleManager:ReleaseParticleIndex( effect_impact ) -- remove 

	-- play sound
	EmitSoundOn( sound_impact, target )
end

--------------------------------------------------------------------------------
-- Helper function
function modifier_wraith_king_mortal_strike_lua:RollChance( chance )
	local rand = math.random()
	local play_rate = 1 / self:GetCaster():GetSecondsPerAttack()
	if rand<chance/100 then
		self:GetCaster():StartGestureWithPlaybackRate( ACT_DOTA_ATTACK_EVENT, play_rate * 1.5 )
		return true
	end
	return false
end

function modifier_wraith_king_mortal_strike_lua:AddStack()

	local caster = self:GetParent()
   	if caster:HasAbility("special_bonus_unique_wraith_king_5") then
    	if caster:FindAbilityByName("special_bonus_unique_wraith_king_5"):GetLevel() > 0 then
    		self.max_skeleton_charges = self:GetAbility():GetSpecialValueFor( "max_skeleton_charges" ) + caster:FindAbilityByName("special_bonus_unique_wraith_king_5"):GetSpecialValueFor("value")
    	end
	end

	local target = self:GetStackCount() + 1
	if target <= self.max_skeleton_charges then
		self:IncrementStackCount()
	end
end
-- Improved much more by Nocturne of Shadows


wraith_king_mortal_strike_lua = class({})
LinkLuaModifier( "modifier_wraith_king_mortal_strike_lua", 	"heroes/hero_skeleton_king/wraith_king_mortal_strike_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_wraith_king_skeleton_reviver", 	"heroes/hero_skeleton_king/wraith_king_mortal_strike_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_wraith_king_summon_timer", 		"heroes/hero_skeleton_king/wraith_king_mortal_strike_lua", LUA_MODIFIER_MOTION_NONE )

function wraith_king_mortal_strike_lua:Precache( context )
	PrecacheResource("particle", "particles/neutral_fx/skeleton_spawn.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_skeletonking/skeleton_king_weapon_blur_critical.vpcf", context )
end

--------------------------------------------------------------------------------
-- Passive Modifier
function wraith_king_mortal_strike_lua:GetIntrinsicModifierName()
	return "modifier_wraith_king_mortal_strike_lua"
end

--------------------------------------------------------------------------------
-- Ability Phase Start
function wraith_king_mortal_strike_lua:OnAbilityPhaseStart()
	return true -- if success
end

--------------------------------------------------------------------------------
-- Ability Start
function wraith_king_mortal_strike_lua:OnSpellStart()
	-- unit identifier
	caster = self:GetCaster()
	target = self:GetCursorTarget()
	point = self:GetCursorPosition()

	-- get resources
	local delay = self:GetSpecialValueFor("spawn_interval")
	local unit_duration = self:GetSpecialValueFor("skeleton_duration")
	local unit_name = "npc_dota_wraith_king_skeleton_warrior"

	if caster:HasAbility("special_bonus_unique_wraith_king_6") then
    	if caster:FindAbilityByName("special_bonus_unique_wraith_king_6"):GetLevel() > 0 then
    		unit_name = "npc_dota_wraith_king_skeleton_warrior_upgraded"
    	end
	end

	

	-- get modifier
	local modifier = self:GetCaster():FindModifierByNameAndCaster( "modifier_wraith_king_mortal_strike_lua", self:GetCaster() )
	local charges = modifier:GetStackCount()


	EmitSoundOn("Hero_SkeletonKing.MortalStrike.Cast", caster)
	-- spawn skeletons
	for i=1,charges do

		Timers:CreateTimer(i*0.25, function()
			local summoned_unit = CreateUnitByName(
				unit_name, -- szUnitName
				self:GetCaster():GetOrigin() + RandomVector( RandomFloat( 100, 150)), -- vLocation,
				true, -- bFindClearSpace,
				self:GetCaster(), -- hNPCOwner,
				self:GetCaster(), -- hUnitOwner,
				self:GetCaster():GetTeamNumber() -- iTeamNumber
			)
			GridNav:DestroyTreesAroundPoint(summoned_unit:GetAbsOrigin(), 100, false)

			local particle = ParticleManager:CreateParticle("particles/neutral_fx/skeleton_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, summoned_unit)
			ParticleManager:SetParticleControl(particle, 0, summoned_unit:GetAbsOrigin())

			-- dominate units
			summoned_unit:SetControllableByPlayer( self:GetCaster():GetPlayerID(), false ) -- (playerID, bSkipAdjustingPosition)
			summoned_unit:SetOwner( self:GetCaster() )
			summoned_unit:AddNewModifier(self:GetCaster(), self, "modifier_wraith_king_summon_timer", {duration = unit_duration})
			summoned_unit:AddNewModifier(self:GetCaster(), self, "modifier_wraith_king_skeleton_reviver", {duration = -1})
			

		-- delay
		end)
		
	end

	modifier:SetStackCount( 0 )
end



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



modifier_wraith_king_skeleton_reviver = class({})

--------------------------------------------------------------------------------
function modifier_wraith_king_skeleton_reviver:IsHidden() 	return true end
function modifier_wraith_king_skeleton_reviver:IsPurgable() return false end

function modifier_wraith_king_skeleton_reviver:OnCreated()
	if not IsServer() then return end
	self.time = GameRules:GetGameTime()
	self.duration = self:GetAbility():GetSpecialValueFor("skeleton_duration")
	self.parent = self:GetParent()
	self.owner = self.parent:GetOwner()
	self.unitname = self.parent:GetUnitName()
end

function modifier_wraith_king_skeleton_reviver:OnDestroy()
	if not IsServer() then return end
	local respawnOrigin = self.parent:GetAbsOrigin()
	local endsAt = self.time + self.duration
	Timers:CreateTimer(3, function()
		if endsAt - 1 > GameRules:GetGameTime() then
			local summoned_unit = CreateUnitByName(self.unitname, respawnOrigin, true, self.owner, self.owner, self.owner:GetTeamNumber())
			local remainingDuration = endsAt - GameRules:GetGameTime()
			local particle = ParticleManager:CreateParticle("particles/neutral_fx/skeleton_spawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, summoned_unit)
			ParticleManager:SetParticleControl(particle, 0, summoned_unit:GetAbsOrigin())

			summoned_unit:SetControllableByPlayer( self.owner:GetPlayerID(), false )
			summoned_unit:SetOwner( self.owner )
			summoned_unit:AddNewModifier(self.owner, self.owner:FindAbilityByName("wraith_king_mortal_strike_lua"), "modifier_wraith_king_summon_timer", {duration = remainingDuration})
		end
	end)
end






modifier_wraith_king_summon_timer = class({})

--------------------------------------------------------------------------------
-- Classifications
function modifier_wraith_king_summon_timer:IsDebuff()	return false end
function modifier_wraith_king_summon_timer:IsHidden()	return false end
function modifier_wraith_king_summon_timer:IsPurgable()	return false end

function modifier_wraith_king_summon_timer:OnCreated()
	if not IsServer() then return end
	self.owner = self:GetParent():GetOwner()
	if self.owner:HasAbility("skeleton_king_vampiric_aura") and self.owner:FindAbilityByName("skeleton_king_vampiric_aura"):GetLevel() > 0 then
		self.lifestealAbility = self.owner:FindAbilityByName("skeleton_king_vampiric_aura")
		self:StartIntervalThink(0.2)
	end
end

function modifier_wraith_king_summon_timer:OnIntervalThink()
	if not IsServer() then return end
	if CalcDistanceBetweenEntityOBB(self.owner, self:GetParent()) < self.lifestealAbility:GetSpecialValueFor("vampiric_aura_radius") then
		if not self:GetParent():HasModifier("modifier_skeleton_king_vampiric_aura_buff") then
			self:GetParent():AddNewModifier(self.owner, self.lifestealAbility, "modifier_skeleton_king_vampiric_aura_buff", {duration = -1})
		end
	else
		if self:GetParent():HasModifier("modifier_skeleton_king_vampiric_aura_buff") then
			self:GetParent():RemoveModifierByName("modifier_skeleton_king_vampiric_aura_buff")
		end
	end
end

--------------------------------------------------------------------------------
-- Initializations
function modifier_wraith_king_summon_timer:OnDestroy()
	if IsServer() then
		self:GetParent():ForceKill( false )
	end
end

--------------------------------------------------------------------------------
-- Declare Functions
function modifier_wraith_king_summon_timer:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_LIFETIME_FRACTION
	}

	return funcs
end

function modifier_wraith_king_summon_timer:GetUnitLifetimeFraction( params )
	return ( ( self:GetDieTime() - GameRules:GetGameTime() ) / self:GetDuration() )
end

--------------------------------------------------------------------------------

slark_horde_pounce = class({})
LinkLuaModifier( "modifier_slark_horde_pounce", 		"heroes/hero_slark/slark_horde_pounce", LUA_MODIFIER_MOTION_BOTH )
LinkLuaModifier( "modifier_slark_horde_pounce_leash", 	"heroes/hero_slark/slark_horde_pounce", LUA_MODIFIER_MOTION_NONE )


function slark_horde_pounce:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_slark/slark_pounce_start.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_slark/slark_pounce_trail.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_slark/slark_pounce_ground.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_slark/slark_pounce_leash.vpcf", context)
	PrecacheResource("particle", "particles/status_fx/status_effect_frost.vpcf", context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_slark.vsndevts", context)
end

function slark_horde_pounce:OnSpellStart()
	local caster = self:GetCaster()
	local pounce_distance = self:GetSpecialValueFor("pounce_distance")
	local pounce_speed = self:GetSpecialValueFor("pounce_speed")
	local duration = pounce_distance/pounce_speed

	EmitSoundOn("HordeSlark.PounceCast", caster)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_slark/slark_pounce_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster()))

	caster:AddNewModifier(caster, self, "modifier_slark_horde_pounce", {duration = duration})

	if caster:GetName() == "npc_dota_hero_slark" then
		caster:StartGesture(ACT_DOTA_SLARK_POUNCE)
	end
end


-----------------------------------------------------------------------------------------------------------------------------------------

modifier_slark_horde_pounce = class({})

function modifier_slark_horde_pounce:IsHidden()			return true end
function modifier_slark_horde_pounce:IsPurgable()		return false end

-----------------------------------------------------------------------------------------------------------------------------------------

function modifier_slark_horde_pounce:OnCreated( kv )
	if not IsServer() then return end
	self.pounce_distance = self:GetAbility():GetSpecialValueFor("pounce_distance")
	self.pounce_speed = self:GetAbility():GetSpecialValueFor("pounce_speed")
	self.pounce_acceleration = self:GetAbility():GetSpecialValueFor("pounce_acceleration")
	self.pounce_radius = self:GetAbility():GetSpecialValueFor("pounce_radius")
	self.leash_duration = self:GetAbility():GetSpecialValueFor("leash_duration")
	self.leash_attacks = self:GetAbility():GetSpecialValueFor("leash_attacks")
	self.leash_attacks_radius = self:GetAbility():GetSpecialValueFor("leash_attacks_radius")
	self.duration = self.pounce_distance / self.pounce_speed
	self.attacked = 0
	self.bEssenceShift = self:GetAbility():GetSpecialValueFor("essence_stacks") > 0
	
	-- credits to dota Imba for these 2
	self.vertical_velocity		= 4 * 150 / self.duration
	self.vertical_acceleration	= -(8 * 150) / (self.duration * self.duration)

	self.front = self:GetParent():GetForwardVector()

	if self:ApplyHorizontalMotionController() == false then 
		self:Destroy()
	end

	if self:ApplyVerticalMotionController() == false then 
		self:Destroy()
	end
end

function modifier_slark_horde_pounce:OnDestroy()
	if not IsServer() then return end
	self:GetParent():InterruptMotionControllers( true )

	GridNav:DestroyTreesAroundPoint( self:GetParent():GetAbsOrigin(), 100, true )

	local hCaster = self:GetCaster()

	if hCaster:GetName() == "npc_dota_hero_slark" then
		hCaster:FadeGesture(ACT_DOTA_SLARK_POUNCE)
		if self.latched ~= true then
			EmitSoundOn("HordeSlark.PounceCastFailure", self:GetParent())
		else
			EmitSoundOn("HordeSlark.PounceCastSuccess", self:GetParent())
		end
	end
end

function modifier_slark_horde_pounce:UpdateHorizontalMotion(me, dt)
	local parent = self:GetParent()
	local latched = false
	local enemies = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), parent, self.pounce_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
	local enemies_to_attack = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), parent, self.leash_attacks_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
	local hEssenceModifier = parent:FindModifierByName("modifier_slark_horde_essence_shift")

	if #enemies > 0 then
		self.latched = true
		for _, enemy in pairs(enemies) do
			enemy:EmitSound("Hero_Slark.Pounce.Impact")
			enemy:AddNewModifier(parent, self:GetAbility(), "modifier_slark_horde_pounce_leash", {duration = self.leash_duration})
			break
		end
		for _, enemy in pairs(enemies_to_attack) do
			self.attacked = self.attacked +1

			if hEssenceModifier then hEssenceModifier.bNoEssenceShift = not self.bEssenceShift end
			parent:PerformAttack(enemy, false, true, true, false, false, false, true)
			if hEssenceModifier then hEssenceModifier.bNoEssenceShift = false end

			if self.attacked == self.leash_attacks then
				break
			end
		end
		self:Destroy()
	end

	me:SetAbsOrigin( me:GetAbsOrigin() + self.pounce_speed * self.front * dt )
end


function modifier_slark_horde_pounce:UpdateVerticalMotion(me, dt)	
	me:SetAbsOrigin( me:GetAbsOrigin() + Vector(0, 0, self.vertical_velocity) * dt )
	
	self.vertical_velocity = self.vertical_velocity + (self.vertical_acceleration * dt)
end

function modifier_slark_horde_pounce:OnHorizontalMotionInterrupted()
	self:Destroy()
end

function modifier_slark_horde_pounce:OnVerticalMotionInterrupted()
	self:Destroy()
end

function modifier_slark_horde_pounce:PerformAttacks()
	local enemies = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), parent, self.pounce_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
	if #enemies > 0 then
		for _, enemy in pairs(enemies) do
			enemy:EmitSound("Hero_Slark.Pounce.Impact")
			enemy:AddNewModifier(parent, self:GetAbility(), "modifier_slark_horde_pounce_leash", {duration = self.leash_duration})
			self:Destroy()
			break
		end
	end
end


function modifier_slark_horde_pounce:CheckState()
	local state = {
		[MODIFIER_STATE_DISARMED] = true
	}
	return state
end

function modifier_slark_horde_pounce:GetEffectName()
	return "particles/units/heroes/hero_slark/slark_pounce_trail.vpcf"
end

function modifier_slark_horde_pounce:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end


-----------------------------------------------------------------------------------------------------------------------------------------

modifier_slark_horde_pounce_leash = class({})

function modifier_slark_horde_pounce_leash:IsHidden()			return false end
function modifier_slark_horde_pounce_leash:IsPurgable()			return false end

function modifier_slark_horde_pounce_leash:OnCreated( kv )
	local parent = self:GetParent()
	local caster = self:GetCaster()
	self.leash_radius = self:GetAbility():GetSpecialValueFor("leash_radius")
	self.origin = self:GetParent():GetAbsOrigin()

	local pfx = "particles/units/heroes/hero_slark/slark_pounce_ground.vpcf"
	local pfx2 = "particles/units/heroes/hero_slark/slark_pounce_leash.vpcf"

	local groundFx = ParticleManager:CreateParticle(pfx, PATTACH_WORLDORIGIN, caster)
	ParticleManager:SetParticleControlEnt(groundFx, 0, caster, PATTACH_WORLDORIGIN, "attach_hitloc", caster:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(groundFx, 3, parent:GetAbsOrigin())
	ParticleManager:SetParticleControl(groundFx, 4, Vector( self.leash_radius, 0, 0 ))
	self:AddParticle(groundFx, false, false, -1, false, false)

	local leashFx = ParticleManager:CreateParticle(pfx2, PATTACH_ABSORIGIN_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(leashFx, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(leashFx, 3, parent:GetAbsOrigin())
	self:AddParticle(leashFx, false, false, -1, false, false)

	EmitSoundOn("Hero_Slark.Pounce.Leash", parent)

	self.max_speed = 550
	self.min_speed = 0.1
	self.max_min = self.max_speed-self.min_speed
	self.half_width = 50

end

function modifier_slark_horde_pounce_leash:OnDestroy()
	if not IsServer() then return end
	local hParent = self:GetParent()

	StopSoundOn("Hero_Slark.Pounce.Leash", hParent)
	EmitSoundOn("Hero_Slark.Pounce.End", hParent)
end

function modifier_slark_horde_pounce_leash:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_LIMIT}
end

function modifier_slark_horde_pounce_leash:CheckState()
	return {[MODIFIER_STATE_TETHERED] = true}
end

function modifier_slark_horde_pounce_leash:GetModifierMoveSpeed_Limit()
	if not IsServer() then return end
	-- Credits to Elfansoer for this part
	local parent_vector = self:GetParent():GetOrigin() - self.origin
	local parent_direction = parent_vector:Normalized()
	local actual_distance = parent_vector:Length2D()
	local wall_distance = self.leash_radius - actual_distance

	local parent_angle = VectorToAngles(parent_direction).y
	local unit_angle = self:GetParent():GetAnglesAsVector().y
	local wall_angle = math.abs(AngleDiff( parent_angle, unit_angle ))

	local limit = 0
	if wall_angle<=90 then
		-- facing outside
		if wall_distance<0 then
			-- at max radius
			limit = 0.1
			-- self:RemoveMotions()
		else
			-- about to max radius, interpolate
			limit = (wall_distance/self.half_width)*self.max_min + self.min_speed
		end
	end

	return limit

end

function modifier_slark_horde_pounce_leash:GetStatusEffectName()
	return "particles/status_fx/status_effect_frost.vpcf"
end
--[[
	Credits to Elfansoer for most of the ability
	Changes:
	- No hit count limit
	- Scepter upgrade (BAT reduction)
	- Working animation (previously actions/moving would break it)
	- Working debuff effect
	- Vanilla's knockback modifier
	- Better support for stolen behavior (?)
	- Fixed range finder lingering when releasing early
]]

hoodwink_horde_sharpshooter = class({})
LinkLuaModifier( "modifier_hoodwink_horde_sharpshooter", 			"heroes/hero_hoodwink/hoodwink_horde_sharpshooter", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_hoodwink_horde_sharpshooter_debuff", 	"heroes/hero_hoodwink/hoodwink_horde_sharpshooter", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter:Precache( context )
	PrecacheResource( "particle", "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_projectile.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_impact.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_target.vpcf", context )
	PrecacheResource( "particle", "particles/items_fx/force_staff.vpcf", context )
end

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter:GetAssociatedSecondaryAbilities()
	return "hoodwink_horde_sharpshooter_release"
end

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = self:GetCursorPosition()
	local duration = self:GetSpecialValueFor( "misfire_time" )

	local hAbility =  hCaster:FindAbilityByName( "hoodwink_horde_sharpshooter_release" )
	if hAbility then
		hAbility:SetLevel(self:GetLevel())
	end

	hCaster:AddNewModifier(hCaster, self, "modifier_hoodwink_horde_sharpshooter", {duration = duration, x = vPosition.x, y = vPosition.y,})
end

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter:OnProjectileThink_ExtraData( vLocation, ExtraData )
	local hSoundThinker = EntIndexToHScript(ExtraData.sound)

	if not hSoundThinker or hSoundThinker:IsNull() then
		return
	end

	hSoundThinker:SetOrigin(vLocation)
end

--------------------------------------------------------------------------------

function hoodwink_horde_sharpshooter:OnProjectileHit_ExtraData( hTarget, location, ExtraData )
	if not hTarget then
		local hSoundThinker = EntIndexToHScript(ExtraData.sound)
		StopSoundOn("Hero_Hoodwink.Sharpshooter.Projectile", hSoundThinker)
		UTIL_Remove(hSoundThinker)
		return
	end

	local hCaster = self:GetCaster()

	local damageTable = {
		victim = hTarget,
		attacker = hCaster,
		damage = ExtraData.damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	if hCaster:HasTalent("special_bonus_unique_hoodwink_sharpshooter_pure_damage") then
		damageTable.damage_flag = DAMAGE_TYPE_PURE
	end

	ApplyDamage(damageTable)

	hTarget:AddNewModifier(hCaster, self, "modifier_hoodwink_horde_sharpshooter_debuff", {duration = ExtraData.duration, x = ExtraData.x, y = ExtraData.y})

	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, hTarget, ExtraData.damage, hCaster:GetPlayerOwner())
	AddFOWViewer(hCaster:GetTeamNumber(), hTarget:GetOrigin(), 300, 4, false)

	local vDirection = Vector(ExtraData.x, ExtraData.y, 0):Normalized()

	local nImpactFX = ParticleManager:CreateParticle( "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget )
	ParticleManager:SetParticleControl( nImpactFX, 0, hTarget:GetOrigin() )
	ParticleManager:SetParticleControl( nImpactFX, 1, hTarget:GetOrigin() )
	ParticleManager:SetParticleControlForward( nImpactFX, 1, vDirection )
	ParticleManager:ReleaseParticleIndex( nImpactFX )
	EmitSoundOn( "Hero_Hoodwink.Sharpshooter.Target", hTarget )

	return false
end

--------------------------------------------------------------------------------
modifier_hoodwink_horde_sharpshooter = class({})

function modifier_hoodwink_horde_sharpshooter:IsPurgable()		return false end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter:OnCreated( kv )
	self.caster = self:GetCaster()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.team = self.parent:GetTeamNumber()

	self.charge = self:GetAbility():GetSpecialValueFor( "max_charge_time" )
	self.damage = self:GetAbility():GetSpecialValueFor( "max_damage" )
	self.duration = self:GetAbility():GetSpecialValueFor( "max_slow_debuff_duration" )
	self.turn_rate = self:GetAbility():GetSpecialValueFor( "turn_rate" )

	self.recoil_distance = self:GetAbility():GetSpecialValueFor( "recoil_distance" )
	self.recoil_duration = self:GetAbility():GetSpecialValueFor( "recoil_duration" )
	self.recoil_height = self:GetAbility():GetSpecialValueFor( "recoil_height" )

	self.interval = 0.03 
	self:StartIntervalThink( self.interval )

	if not IsServer() then return end

	self.projectile_speed = self:GetAbility():GetSpecialValueFor( "arrow_speed" )
	self.projectile_range = self:GetAbility():GetSpecialValueFor( "arrow_range" )
	self.projectile_width = self:GetAbility():GetSpecialValueFor( "arrow_width" )
	local projectile_vision = self:GetAbility():GetSpecialValueFor( "arrow_vision" )

	-- init turn logic
	local vec = Vector( kv.x, kv.y, 0 )
	self:SetDirection( vec )
	self.current_dir = self.target_dir
	self.face_target = true
	self.parent:SetForwardVector( self.current_dir )
	self.turn_speed = self.interval*self.turn_rate

	self.info = {
		Source = self.parent,
		Ability = self:GetAbility(),
		
	    bDeleteOnHit = false,
	    
	    iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
	    iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
	    iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,

	    EffectName = "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_projectile.vpcf",
	    fDistance = self.projectile_range,
	    fStartRadius = self.projectile_width,
	    fEndRadius = self.projectile_width,
	
		bHasFrontalCone = false,
		bReplaceExisting = false,
		
		bProvidesVision = true,
		iVisionRadius = projectile_vision,
		iVisionTeamNumber = self.caster:GetTeamNumber()
	}

	if self.caster:HasTalent("special_bonus_unique_hoodwink_sharpshooter_pure_damage") then
		self.info.iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
	end

	self.caster:SwapAbilities( "hoodwink_horde_sharpshooter", "hoodwink_horde_sharpshooter_release", false, true )

	-- play effects
	self:PlayEffects1()
	self:PlayEffects2()
end

function modifier_hoodwink_horde_sharpshooter:OnDestroy()
	if not IsServer() then return end

	local vDirection = self.current_dir
	local pct = math.min( self:GetElapsedTime(), self.charge )/self.charge

	ParticleManager:DestroyParticle(self.effect_cast, true)
	ParticleManager:ReleaseParticleIndex(self.effect_cast)

	-- Launch projectile
	self.info.vSpawnOrigin = self.parent:GetOrigin()
	self.info.vVelocity = vDirection * self.projectile_speed

	-- Create thinker for sound
	local sound = CreateModifierThinker(self.caster, self, "", {}, self.caster:GetOrigin(), self.team, false)
	EmitSoundOn( "Hero_Hoodwink.Sharpshooter.Projectile", sound )

	self.info.ExtraData = {
		damage = self.damage * pct,
		duration = self.duration * pct,
		x = vDirection.x,
		y = vDirection.y,
		sound = sound:entindex(),
	}
	ProjectileManager:CreateLinearProjectile( self.info )

	local vCenter = self.caster:GetAbsOrigin() + self.caster:GetForwardVector() * 50

	local kv =
	{
		center_x = vCenter.x,
		center_y = vCenter.y,
		center_z = vCenter.z,
		should_stun = false, 
		duration = self.recoil_duration,
		knockback_duration = self.recoil_duration,
		knockback_distance = self.recoil_distance,
		knockback_height = self.recoil_height,
	}

	local mod = self.caster:AddNewModifier(self.caster, self, "modifier_knockback", kv)

	self.caster:SwapAbilities( "hoodwink_horde_sharpshooter", "hoodwink_horde_sharpshooter_release", true, false )
	self:PlayEffects4( mod )
end

--------------------------------------------------------------------------------
-- Modifier Effects
function modifier_hoodwink_horde_sharpshooter:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ORDER,
		MODIFIER_PROPERTY_DISABLE_TURNING,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION
	}

	return funcs
end

function modifier_hoodwink_horde_sharpshooter:GetOverrideAnimation(params)
	return ACT_DOTA_CHANNEL_ABILITY_6
end

function modifier_hoodwink_horde_sharpshooter:OnOrder( params )
	if params.unit~=self:GetParent() then return end

	if 	params.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION or
		params.order_type==DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
	then
		self:SetDirection( params.new_pos )
	elseif 
		params.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET or
		params.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET
	then
		self:SetDirection( params.target:GetOrigin() )
	end
end

function modifier_hoodwink_horde_sharpshooter:GetModifierMoveSpeed_Limit()
	return 0.1
end

function modifier_hoodwink_horde_sharpshooter:GetModifierTurnRate_Percentage()
	return -self.turn_rate
end

function modifier_hoodwink_horde_sharpshooter:GetModifierDisableTurning()
	return 1
end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter:CheckState()
	local state = {
		[MODIFIER_STATE_DISARMED] = true,
	}

	return state
end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter:OnIntervalThink()
	if not IsServer() then
		self:UpdateStack()
		return
	end

	self:TurnLogic()

	-- vision
	local startpos = self.parent:GetOrigin()
	local visions = self.projectile_range/self.projectile_width
	local delta = self.parent:GetForwardVector() * self.projectile_width
	for i=1,visions do
		AddFOWViewer( self.team, startpos, self.projectile_width, 0.1, false )
		startpos = startpos + delta
	end

	-- max charge sound
	if not self.charged and self:GetElapsedTime()>self.charge then
		self.charged = true
		EmitSoundOnClient( "Hero_Hoodwink.Sharpshooter.MaxCharge", self.parent:GetPlayerOwner() )
	end

	-- timer particle
	local remaining = self:GetRemainingTime()
	local seconds = math.ceil( remaining )
	local isHalf = (seconds-remaining)>0.5
	if isHalf then seconds = seconds-1 end

	if self.half~=isHalf then
		self.half = isHalf

		-- play effects
		self:PlayEffects3( seconds, isHalf )
	end

	-- update paticle
	self:UpdateEffect()
end

--------------------------------------------------------------------------------
-- Helper
function modifier_hoodwink_horde_sharpshooter:SetDirection( vec )
	self.target_dir = ((vec-self.parent:GetOrigin())*Vector(1,1,0)):Normalized()
	self.face_target = false
end

function modifier_hoodwink_horde_sharpshooter:TurnLogic()
	-- only rotate when target changed
	if self.face_target then return end

	local current_angle = VectorToAngles( self.current_dir ).y
	local target_angle = VectorToAngles( self.target_dir ).y
	local angle_diff = AngleDiff( current_angle, target_angle )

	local sign = -1
	if angle_diff<0 then sign = 1 end

	if math.abs( angle_diff )<1.1*self.turn_speed then
		-- end rotating
		self.current_dir = self.target_dir
		self.face_target = true
	else
		-- rotate
		self.current_dir = RotatePosition( Vector(0,0,0), QAngle(0, sign*self.turn_speed, 0), self.current_dir )
	end

	-- set facing when not motion controlled
	local a = self.parent:IsCurrentlyHorizontalMotionControlled()
	local b = self.parent:IsCurrentlyVerticalMotionControlled()
	if not (a or b) then
		self.parent:SetForwardVector( self.current_dir )
	end
end

function modifier_hoodwink_horde_sharpshooter:UpdateStack()
	local pct = math.min( self:GetElapsedTime(), self.charge )/self.charge
	pct = math.floor( pct*100 )
	self:SetStackCount( pct )
end

--------------------------------------------------------------------------------
-- Filter
function modifier_hoodwink_horde_sharpshooter:OrderFilter( data )
	if #data.units>1 then return true end

	local unit
	for _,id in pairs(data.units) do
		unit = EntIndexToHScript( id )
	end
	if unit~=self.parent then return true end

	if data.order_type==DOTA_UNIT_ORDER_MOVE_TO_POSITION then
		data.order_type = DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
	elseif data.order_type==DOTA_UNIT_ORDER_ATTACK_TARGET or data.order_type==DOTA_UNIT_ORDER_MOVE_TO_TARGET then
		local pos = EntIndexToHScript( data.entindex_target ):GetOrigin()

		data.order_type = DOTA_UNIT_ORDER_MOVE_TO_DIRECTION
		data.position_x = pos.x
		data.position_y = pos.y
		data.position_z = pos.z
	end

	return true
end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter:PlayEffects1()
	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent )
	ParticleManager:SetParticleControlEnt(effect_cast, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetOrigin(), true)
	self:AddParticle(effect_cast, false, false, -1, false, false)

	EmitSoundOn( "Hero_Hoodwink.Sharpshooter.Channel", self.parent )
end

function modifier_hoodwink_horde_sharpshooter:PlayEffects2()
	local startpos = self.parent:GetAbsOrigin()
	local endpos = startpos + self.parent:GetForwardVector() * self.projectile_range
	local effect_cast = ParticleManager:CreateParticleForPlayer( "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_range_finder.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent, self.parent:GetPlayerOwner() )
	ParticleManager:SetParticleControl( effect_cast, 0, startpos )
	ParticleManager:SetParticleControl( effect_cast, 1, endpos )
	self:AddParticle(effect_cast, false, false, -1, false, false)

	self.effect_cast = effect_cast
end

function modifier_hoodwink_horde_sharpshooter:PlayEffects3( seconds, half )
	local mid = 1
	if half then mid = 8 end

	local len = 2
	if seconds<1 then
		len = 1
		if not half then return end
	end

	local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_timer.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( 1, seconds, mid ) )
	ParticleManager:SetParticleControl( effect_cast, 2, Vector( len, 0, 0 ) )
end

function modifier_hoodwink_horde_sharpshooter:PlayEffects4( modifier )
	local effect_cast = ParticleManager:CreateParticle( "particles/items_fx/force_staff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent )
	modifier:AddParticle(effect_cast, false, false, -1, false, false)

	StopSoundOn( "Hero_Hoodwink.Sharpshooter.Channel", self.caster )
	EmitSoundOn( "Hero_Hoodwink.Sharpshooter.Cast", self.caster )
end

function modifier_hoodwink_horde_sharpshooter:UpdateEffect()
	local startpos = self.parent:GetAbsOrigin()
	local endpos = startpos + self.current_dir * self.projectile_range

	ParticleManager:SetParticleControl( self.effect_cast, 0, startpos )
	ParticleManager:SetParticleControl( self.effect_cast, 1, endpos )
end



--------------------------------------------------------------------------------
modifier_hoodwink_horde_sharpshooter_debuff = class({})

function modifier_hoodwink_horde_sharpshooter_debuff:IsPurgable() return true end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter_debuff:OnCreated( kv )
	self.parent = self:GetParent()
	self.slow = -self:GetAbility():GetSpecialValueFor( "slow_move_pct" )

	if not IsServer() then return end
	
	local direction = Vector( kv.x, kv.y, 0 ):Normalized()

	local nHitFX = ParticleManager:CreateParticle( "particles/units/heroes/hero_hoodwink/hoodwink_sharpshooter_debuff.vpcf", PATTACH_POINT_FOLLOW, self.parent )
	ParticleManager:SetParticleControlEnt(nHitFX, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_hitloc", self.parent:GetOrigin(), true)
	ParticleManager:SetParticleControlForward( nHitFX, 2, direction )
	self:AddParticle(nHitFX, false, false, -1, false, false)
end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter_debuff:DeclareFunctions()
	local funcs = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}

	return funcs
end

function modifier_hoodwink_horde_sharpshooter_debuff:GetModifierMoveSpeedBonus_Percentage()
	return self.slow
end

--------------------------------------------------------------------------------
function modifier_hoodwink_horde_sharpshooter_debuff:CheckState()
	local state = {
		[MODIFIER_STATE_PASSIVES_DISABLED] = true,
	}

	return state
end

--------------------------------------------------------------------------------

function modifier_hoodwink_horde_sharpshooter_debuff:ShouldUseOverheadOffset()
	return true
end

--------------------------------------------------------------------------------

function modifier_hoodwink_horde_sharpshooter_debuff:GetEffectName()
	return "particles/generic_gameplay/generic_break.vpcf"
end

--------------------------------------------------------------------------------

function modifier_hoodwink_horde_sharpshooter_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end
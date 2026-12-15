LinkLuaModifier( "modifier_sandking_horde_burrowstrike", "heroes/hero_sand_king/sandking_horde_burrowstrike", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------


sandking_horde_burrowstrike = class({})

--------------------------------------------------------------------------------

function sandking_horde_burrowstrike:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_sandking/sandking_burrowstrike.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/sand_king/sandking_barren_crown/sandking_rubyspire_burrowstrike.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function sandking_horde_burrowstrike:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.pBurrow = "particles/units/heroes/hero_sandking/sandking_burrowstrike.vpcf"
	end
end

-------------------------------------------------------------------------------------------------------------------------

function sandking_horde_burrowstrike:OnUpgrade()
	if IsServer() then
		local hBurrowStrike = self:GetCaster():FindAbilityByName("sandking_burrowstrike")

		if hBurrowStrike then
			hBurrowStrike:SetLevel(self:GetLevel())
		end
	end
end

-------------------------------------------------------------------------------------------------------------------------

function sandking_horde_burrowstrike:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function sandking_horde_burrowstrike:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pBurrow = sIconToEffectPath[CustomEffects.texture][1]
	end
end

--------------------------------------------------------------------------------

function sandking_horde_burrowstrike:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vPosition = self:GetCursorPosition()

	if hTarget then vPosition = hTarget:GetOrigin() end

	local iWidth = self:GetSpecialValueFor("burrow_width")
	local flAnimationTime = self:GetSpecialValueFor("burrow_anim_time")
	local vOrigin = hCaster:GetAbsOrigin()

	local vDirection = (vPosition - vOrigin)
	vDirection.z = 0
	vDirection:Normalized()

	local flDistance = (vPosition - vOrigin):Length2D()

	local hBurrowProjectile = {
		Source = hCaster,
		Ability = self,
		vSpawnOrigin = hCaster:GetAbsOrigin(),
		
	    bDeleteOnHit = false,
	    
	    iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
	    iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
	    iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
	    
	    EffectName = self.pBurrow,
	    fDistance = flDistance,
	    fStartRadius = iWidth,
	    fEndRadius = iWidth,
		vVelocity = vDirection * self:GetSpecialValueFor("burrow_speed"),
	}

	ProjectileManager:CreateLinearProjectile(hBurrowProjectile)

	hCaster:StartGesture(ACT_DOTA_SAND_KING_BURROW_IN)

	Timers:CreateTimer(FrameTime(), function()
		hCaster:AddNewModifier(hCaster, self, "modifier_sandking_horde_burrowstrike", {duration = flAnimationTime / 2, x = vPosition.x, y = vPosition.y, z = vPosition.z})
	end)

	local nBurrowFX = ParticleManager:CreateParticle(self.pBurrow, PATTACH_WORLDORIGIN, hCaster)
	ParticleManager:SetParticleControl(nBurrowFX, 0, vOrigin)
	ParticleManager:SetParticleControl(nBurrowFX, 1, vPosition)
	ParticleManager:ReleaseParticleIndex(nBurrowFX)

	EmitSoundOn("Ability.SandKing_BurrowStrike", hCaster)
end
--------------------------------------------------------------------------------
function sandking_horde_burrowstrike:OnProjectileHit(hTarget, vLocation)
	if not hTarget then
		return 0
	end

	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("burrow_duration")
	local flKnockbackDuration = self:GetSpecialValueFor("burrow_anim_time")

	if hTarget:TriggerSpellAbsorb(self) then
		return
	end

	local kv =
	{
		center_x = vLocation.x,
		center_y = vLocation.y,
		center_z = vLocation.z,
		should_stun = false, 
		duration = flKnockbackDuration,
		knockback_duration = flKnockbackDuration,
		knockback_distance = 0,
		knockback_height = 350,
	}
	
	hTarget:AddNewModifier(hCaster, self, "modifier_stunned", {duration = flDuration * (1 - hTarget:GetStatusResistance())})
	hTarget:AddNewModifier(hCaster, self, "modifier_knockback", kv)

	local hCausticFinaleAbility = hCaster:FindAbilityByName("sandking_caustic_finale")
	if hCausticFinaleAbility and hCausticFinaleAbility:IsTrained() then
		hTarget:AddNewModifier(hCaster, hCausticFinaleAbility, "modifier_sand_king_caustic_finale_orb", {duration = hCausticFinaleAbility:GetSpecialValueFor("caustic_finale_duration") * (1 - hTarget:GetStatusResistance())})
	end

	local hDamageTable = 
	{
		victim = hTarget,
		attacker = hCaster,
		damage = self:GetAbilityDamage(),
		damage_type = DAMAGE_TYPE_MAGICAL,
		ability = self,
	}

	Timers:CreateTimer(flKnockbackDuration, function()
		if hTarget:IsAlive() then
			ApplyDamage(hDamageTable)
		end
	end)
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

modifier_sandking_horde_burrowstrike = class({})

function modifier_sandking_horde_burrowstrike:IsHidden()	return true end
function modifier_sandking_horde_burrowstrike:IsPurgable()	return false end

--------------------------------------------------------------------------------
function modifier_sandking_horde_burrowstrike:OnCreated( kv )
	if IsServer() then
		self.vPosition = Vector(kv.x, kv.y, kv.z)
	end
end

function modifier_sandking_horde_burrowstrike:OnDestroy( kv )
	if IsServer() then
		FindClearSpaceForUnit(self:GetParent(), self.vPosition, true)
		self:GetParent():FadeGesture(ACT_DOTA_SAND_KING_BURROW_IN)
		self:GetParent():StartGesture(ACT_DOTA_SAND_KING_BURROW_OUT)
	end
end

--------------------------------------------------------------------------------
function modifier_sandking_horde_burrowstrike:CheckState()
	local state = {
		[MODIFIER_STATE_STUNNED] = true,
	}

	return state
end

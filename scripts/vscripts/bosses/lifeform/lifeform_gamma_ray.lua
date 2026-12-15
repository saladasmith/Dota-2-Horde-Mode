require('libraries/timers')
lifeform_gamma_ray = lifeform_gamma_ray or class({})

LinkLuaModifier("modifier_lifeform_gamma_ray_thinker", "bosses/lifeform/lifeform_gamma_ray", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_lifeform_gamma_ray_damage", "bosses/lifeform/lifeform_gamma_ray", LUA_MODIFIER_MOTION_NONE)


function lifeform_gamma_ray:Precache( context )
	PrecacheResource( "particle", "particles/darkmoon_creep_warning.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_phoenix/gamma_ray_debuff.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_enigma/enigma_blackhole_c.vpcf", context )
	PrecacheResource( "particle", "particles/econ/events/ti10/portal/gammaray_portal_open.vpcf", context )
	PrecacheResource( "particle", "particles/econ/items/phoenix/phoenix_solar_forge/gammaray.vpcf", context )
	PrecacheResource( "particle", "particles/econ/items/enigma/enigma_world_chasm/gammaray_ring_spiral.vpcf", context )
	PrecacheResource( "particle", "particles/econ/items/shadow_fiend/sf_fire_arcana/gammaray_trail_ground_cracks.vpcf", context )
	PrecacheResource( "particle", "particles/econ/items/antimage/antimage_weapon_basher_ti5/antimage_manavoid_ti_5.vpcf", context )

	PrecacheResource( "soundfile", "sounds/weapons/hero/void_spirit/dissimilate_portal01.vsnd", context )
	PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_huskar.vsndevts", context )
	PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_phoenix.vsndevts", context )
	PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_void_spirit.vsndevts", context )
end


--------------------------------------------------------------------------------

function lifeform_gamma_ray:OnAbilityPhaseStart()
	if IsServer() then
		EmitSoundOn( "Lifeform.MindControl.Alert", self:GetCaster() )
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {duration = self:GetCastPoint()})

		self.nPreviewFX = ParticleManager:CreateParticle( "particles/darkmoon_creep_warning.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
		ParticleManager:SetParticleControlEnt( self.nPreviewFX, 0, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetCaster():GetOrigin(), true )
		ParticleManager:SetParticleControl( self.nPreviewFX, 1, Vector( 150, 150, 150 ) )
		ParticleManager:SetParticleControl( self.nPreviewFX, 15, Vector( 70, 36, 247 ) )
	end

	return true
end

--------------------------------------------------------------------------------

function lifeform_gamma_ray:OnAbilityPhaseInterrupted()
	if IsServer() then
		ParticleManager:DestroyParticle( self.nPreviewFX, false )
		StopSoundOn( "Lifeform.MindControl.Alert", self:GetCaster() )
	end 
end

--------------------------------------------------------------------------------


function lifeform_gamma_ray:OnSpellStart()
	ParticleManager:DestroyParticle( self.nPreviewFX, false )

	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("ray_duration")
	local rays = self:GetSpecialValueFor("rays")
	local spawn_interval = self:GetSpecialValueFor("interval")

	EmitSoundOn("PL_GammaRay", self:GetCaster())

	local originalPosition = caster:GetAbsOrigin()
	

	for i=0,rays do 
		Timers:CreateTimer(i*spawn_interval, function()
			local spawnArea = originalPosition + RandomVector(math.random(300,1200))
			if caster and caster:IsAlive() then
				spawnArea = caster:GetAbsOrigin() + RandomVector(math.random(300,1200))
			else
				return nil
			end
			CreateModifierThinker(
				caster,
				self, 
				"modifier_lifeform_gamma_ray_thinker", 
				{ duration = duration }, 
				spawnArea,
				caster:GetTeamNumber(),
				false
			)
		end)
	end
end



modifier_lifeform_gamma_ray_thinker = class({})

--------------------------------------------------------------------------------
function modifier_lifeform_gamma_ray_thinker:IsHidden()
	return true
end

--------------------------------------------------------------------------------
function modifier_lifeform_gamma_ray_thinker:OnCreated( kv )
	self.ray_duration = self:GetAbility():GetSpecialValueFor("ray_duration")
	self.radius = self:GetAbility():GetSpecialValueFor("radius")
	self.base_damage = self:GetAbility():GetSpecialValueFor("base_damage")
	self.percent_damage = self:GetAbility():GetSpecialValueFor("percent_damage")
	self.seekSpeed = math.sqrt(self:GetAbility():GetSpecialValueFor("seekSpeed") / 1.75) -- approximate calculation of speed, mostly accurate 
	self.seekRange = self:GetAbility():GetSpecialValueFor("seekRange")
	self.casterTeam = self:GetCaster():GetTeamNumber() -- in case caster dies while beams still goin 
	
	self.crackCounter = 0
	local interval = FrameTime()

	if IsServer() then
		if not self:GetCaster():IsAlive() then self:Destroy() end
		self.casterFirstOrigin = self:GetCaster():GetOrigin() -- in case caster dies while beams still goin

		GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self.radius, true )
		self.damageTable = {
			-- victim = target,
			attacker = self:GetCaster(),
			damage = self.base_damage,
			damage_type = self:GetAbility():GetAbilityDamageType(),
			ability = self:GetAbility(), 
		}
		self:StartIntervalThink( interval )
		self:PlayEffects()
	end
end

function modifier_lifeform_gamma_ray_thinker:OnDestroy()
	if IsServer() then
		UTIL_Remove( self:GetParent() )
		local open_sfx = "Lifeform.GammaRay.Start"
		local close_sfx = "Lifeform.GammaRay.End"
		local close_sfx_2 = "Lifeform.GammaRay.PortalEnd"
		StopSoundEvent(open_sfx, nil)
		if self:GetCaster():IsAlive() then
			EmitSoundOnLocationWithCaster(self.saved_location, close_sfx, self:GetCaster())
			EmitSoundOnLocationWithCaster(self.saved_location, close_sfx_2, self:GetCaster())
		end
	end
end

--------------------------------------------------------------------------------
function modifier_lifeform_gamma_ray_thinker:OnIntervalThink()

	local fx6 = "particles/econ/items/shadow_fiend/sf_fire_arcana/gammaray_trail_ground_cracks.vpcf"
	if self.crackCounter == 5 then
		self.crackCounter = 0
		self.pfx6 = ParticleManager:CreateParticle(fx6, PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		ParticleManager:ReleaseParticleIndex(self.pfx6)
		ParticleManager:DestroyParticle(self.pfx6, false)
	else
		self.crackCounter = self.crackCounter + 1
	end

	if self.tracked ~= nil and not self.tracked:IsAlive() then
		self.tracked = nil
	end

	self.stop = false

	local designatedOrigin = self.casterFirstOrigin

	if self:GetCaster() ~= nil then
		designatedOrigin = self:GetCaster():GetOrigin() -- in case caster dies while beams still goin 
	end

	local seeker = FindUnitsInRadius(
		self.casterTeam,	
		designatedOrigin,	
		nil,	
		self.seekRange,	
		DOTA_UNIT_TARGET_TEAM_ENEMY,	
		DOTA_UNIT_TARGET_HERO,	
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,	
		0,	
		false
	)
	if #seeker == 0 then
		seeker = FindUnitsInRadius(
			self.casterTeam,	
			designatedOrigin,	
			nil,	
			self.seekRange,	
			DOTA_UNIT_TARGET_TEAM_ENEMY,	
			DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	
			DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,	
			0,	
			false
		)
	end

	if self.tracked == nil then
		self.tracked = self:GetRandomUnique(seeker)
	end

	if self.tracked then 


		local currentPos = GetGroundPosition(self:GetParent():GetOrigin(), nil)
		local direction = self.tracked:GetOrigin() - currentPos
		direction = direction:Normalized()


		local proximitySeeker = FindUnitsInRadius(
			self:GetCaster():GetTeamNumber(),
			self:GetParent():GetOrigin(),
			nil,
			50,
			DOTA_UNIT_TARGET_TEAM_ENEMY,
			DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
			DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,	
			0,
			false
		)
		for _,enemy in pairs(proximitySeeker) do
			if enemy == self.tracked then
				self.stop = true
			end
		end
		if self.stop ~= true then
			self:GetParent():SetOrigin(currentPos - direction * Vector(-self.seekSpeed,-self.seekSpeed,0))
			ParticleManager:SetParticleControl(self.pfx, 1, self:GetParent():GetOrigin())
			ParticleManager:SetParticleControl(self.pfx, 9, self:GetParent():GetOrigin())
		end

	end


	local enemies = FindUnitsInRadius(
		self:GetCaster():GetTeamNumber(),	-- int, your team number
		self:GetParent():GetOrigin(),	-- point, center point
		nil,	-- handle, cacheUnit. (not known)
		self.radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
		DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,	-- int, flag filter
		0,	-- int, order filter
		false	-- bool, can grow cache
	)

	

	for _,enemy in pairs(enemies) do
		-- apply damage
		if not enemy:IsMagicImmune() then
			enemy:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_lifeform_gamma_ray_damage", {duration = 0.5})
		end
	end
	if IsServer() then
		GridNav:DestroyTreesAroundPoint( self:GetParent():GetOrigin(), self.radius, true )
	end

end

--------------------------------------------------------------------------------
-- Graphics & Animations
function modifier_lifeform_gamma_ray_thinker:PlayEffects()

	local fx = "particles/econ/items/phoenix/phoenix_solar_forge/gammaray.vpcf"
	local fx2 = "particles/econ/events/ti10/portal/gammaray_portal_open.vpcf"
	local fx3 = "particles/econ/items/enigma/enigma_world_chasm/gammaray_ring_spiral.vpcf"
	local fx4 = "particles/econ/items/antimage/antimage_weapon_basher_ti5/antimage_manavoid_ti_5.vpcf"
	local fx5 = "particles/units/heroes/hero_enigma/enigma_blackhole_c.vpcf"

	
	

	local openingVector = RandomVector(math.random(300,800)) + Vector(0,0,500)

	self.pfx = ParticleManager:CreateParticle( fx, PATTACH_CUSTOMORIGIN, nil )
	ParticleManager:SetParticleControl(self.pfx, 0, self:GetCaster():GetAbsOrigin() + openingVector )
	ParticleManager:SetParticleControl(self.pfx, 1, self:GetParent():GetOrigin())
	ParticleManager:SetParticleControl(self.pfx, 9, self:GetParent():GetOrigin())

	self.saved_location = self:GetCaster():GetAbsOrigin() + openingVector

	local open_sfx = "Lifeform.GammaRay.Start"
	StartSoundEventFromPosition(open_sfx, self:GetCaster():GetAbsOrigin() + openingVector)
	local beam_sfx = "Lifeform.GammaRay.Loop"
	StartSoundEventFromPosition(beam_sfx, self:GetCaster():GetAbsOrigin() + openingVector)

	self.pfx2 = ParticleManager:CreateParticle(fx2, PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(self.pfx2, 0, self:GetCaster():GetAbsOrigin() + openingVector )
	self.pfx3 = ParticleManager:CreateParticle(fx3, PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(self.pfx3, 0, self:GetCaster():GetAbsOrigin() + openingVector )
	self.pfx4 = ParticleManager:CreateParticle(fx4, PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(self.pfx4, 0, self:GetCaster():GetAbsOrigin() + openingVector )
	self.pfx5 = ParticleManager:CreateParticle(fx5, PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(self.pfx5, 0, self:GetCaster():GetAbsOrigin() + openingVector + Vector(0,0,10))
	

	self:AddParticle(
		self.pfx,
		false, -- bDestroyImmediately
		false, -- bStatusEffect
		-1, -- iPriority
		false, -- bHeroEffect
		false -- bOverheadEffect
	)

	self:AddParticle(
		self.pfx2,
		false, -- bDestroyImmediately
		false, -- bStatusEffect
		-1, -- iPriority
		false, -- bHeroEffect
		false -- bOverheadEffect
	)

	self:AddParticle(
		self.pfx3,
		false, -- bDestroyImmediately
		false, -- bStatusEffect
		-1, -- iPriority
		false, -- bHeroEffect
		false -- bOverheadEffect
	)
	self:AddParticle(
		self.pfx4,
		false, -- bDestroyImmediately
		false, -- bStatusEffect
		-1, -- iPriority
		false, -- bHeroEffect
		false -- bOverheadEffect
	)
	self:AddParticle(
		self.pfx5,
		false, -- bDestroyImmediately
		false, -- bStatusEffect
		-1, -- iPriority
		false, -- bHeroEffect
		false -- bOverheadEffect
	)

end


function modifier_lifeform_gamma_ray_thinker:GetRandomUnique( Array, BlacklistValues, bRemoveFromTable )
	if Array == nil then
		return nil
	end
	local Candidate = nil
	local nIndex = 1
	for i=1,#Array do
		nIndex = RandomInt(1,#Array)
		Candidate = Array[ nIndex ]
		if BlacklistValues == nil or not TableContainsValue( BlacklistValues, Candidate ) then	
			break
		end
	end

	if bRemoveFromTable == true then
		table.remove( Array, nIndex )
	end

	return Candidate
end





modifier_lifeform_gamma_ray_damage = class({})

--------------------------------------------------------------------------------
function modifier_lifeform_gamma_ray_damage:IsHidden()
	return false
end

function modifier_lifeform_gamma_ray_damage:IsDebuff()
	return true
end

function modifier_lifeform_gamma_ray_damage:GetAttributes()
	return MODIFIER_ATTRIBUTE_NONE
end
--------------------------------------------------------------------------------
function modifier_lifeform_gamma_ray_damage:OnCreated( kv )
	self.base_damage = self:GetAbility():GetSpecialValueFor("base_damage")
	self.percent_damage = self:GetAbility():GetSpecialValueFor("percent_damage")
	local sound_cast = "Hero_Huskar.Burning_Spear"
	EmitSoundOn( sound_cast, self:GetParent() )
	local interval = 0.1

	if IsServer() then
		self.damageTable = {
			-- victim = target,
			attacker = self:GetCaster(),
			damage = self.base_damage,
			damage_type = self:GetAbility():GetAbilityDamageType(),
			ability = self:GetAbility(), 
		}
		self:StartIntervalThink( interval )
	end
end

--------------------------------------------------------------------------------
function modifier_lifeform_gamma_ray_damage:OnIntervalThink()
	if self:GetParent():IsMagicImmune() then self:Destroy() end
	self.damageTable.victim = self:GetParent()
	local percentDPS = (self:GetParent():GetMaxHealth() * self.percent_damage) / 100
	local totalDPS = percentDPS + self.base_damage
	self.damageTable.damage = totalDPS * 0.1
	ApplyDamage( self.damageTable )
	local sound_cast = "Hero_Huskar.Burning_Spear.Cast"	
	EmitSoundOn( sound_cast, self:GetParent() )
end


function modifier_lifeform_gamma_ray_damage:DeclareFunctions()
	local funcs = {
        MODIFIER_PROPERTY_TOOLTIP,
    }
    return funcs
end


function modifier_lifeform_gamma_ray_damage:OnTooltip()
    return self.percent_damage
end

function modifier_lifeform_gamma_ray_damage:GetEffectName()
	return "particles/units/heroes/hero_phoenix/gamma_ray_debuff.vpcf"
end

function modifier_lifeform_gamma_ray_damage:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_lifeform_gamma_ray_damage:OnRemoved()
	local sound_cast = "Hero_Huskar.Burning_Spear"
	StopSoundOn( sound_cast, self:GetParent() )
end
-- Created by Elfansoer
--------------------------------------------------------------------------------
LinkLuaModifier( "modifier_skywrath_mage_mystic_flare_lua_thinker", "heroes/hero_skywrath_mage/skywrath_mage_mystic_flare_lua", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------

skywrath_mage_mystic_flare_lua = class({})

--------------------------------------------------------------------------------

function skywrath_mage_mystic_flare_lua:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_skywrath_mage/skywrath_mage_mystic_flare_ambient.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_skywrath_mage.vsndevts", context)
	PrecacheResource("particle", "particles/econ/items/skywrath_mage/skywrath_mage_weapon_empyrean/skywrath_mage_mystic_flare_ambient_empyrean.vpcf", context)
end

--------------------------------------------------------------------------------

function skywrath_mage_mystic_flare_lua:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pCast = "particles/units/heroes/hero_skywrath_mage/skywrath_mage_mystic_flare_ambient.vpcf"
		self.pSound = "Hero_SkywrathMage.MysticFlare"
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_mystic_flare_lua:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function skywrath_mage_mystic_flare_lua:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pCast = sIconToEffectPath[CustomEffects.texture][1]
		self.pSound = sIconToEffectPath[CustomEffects.texture][2]
	end
end

--------------------------------------------------------------------------------

function skywrath_mage_mystic_flare_lua:GetAOERadius()
	return self:GetSpecialValueFor( "radius" )
end

--------------------------------------------------------------------------------
-- Ability Start
function skywrath_mage_mystic_flare_lua:OnSpellStart()
	-- unit identifier
	local caster = self:GetCaster()
	local point = self:GetCursorPosition()

	-- load data
	local duration = self:GetSpecialValueFor( "duration" )
	local radius = self:GetSpecialValueFor( "radius" )
	

	-- create thinker
	CreateModifierThinker(
		caster, -- player source
		self, -- ability source
		"modifier_skywrath_mage_mystic_flare_lua_thinker", -- modifier name
		{ duration = duration }, -- kv
		point,
		caster:GetTeamNumber(),
		false
	)

	-- play effects
	local sound_cast = "Hero_SkywrathMage.MysticFlare.Cast"
	EmitSoundOn( sound_cast, caster )

	-- scepter effect
	if caster:HasScepter() then
		for i=1, 2 do
			local scepter_radius = self:GetSpecialValueFor( "scepter_radius" )
			
			-- find nearby enemies
			local enemies = FindUnitsInRadius(
				caster:GetTeamNumber(),	-- int, your team number
				point,	-- point, center point
				nil,	-- handle, cacheUnit. (not known)
				scepter_radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
				DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
				DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
				DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,	-- int, flag filter
				0,	-- int, order filter
				false	-- bool, can grow cache
			)

			local target = nil
			local creep = nil
			-- prioritize hero
			for _,enemy in pairs(enemies) do
				-- only enemies outside cast aoe
				if (enemy:GetOrigin()-point):Length2D()>radius then
					if enemy:IsHero() then
						target = enemy
						break
					elseif not creep then
						-- store first found creep
						creep = enemy
					end
				end
			end
			-- no secondary hero found, find creep
			if not target then
				target = creep
			end

			if target then
				-- create thinker
				CreateModifierThinker(
					caster, -- player source
					self, -- ability source
					"modifier_skywrath_mage_mystic_flare_lua_thinker", -- modifier name
					{ duration = duration }, -- kv
					target:GetOrigin(),
					caster:GetTeamNumber(),
					false
				)
			end
		end
	end

	if caster:GetName() == "npc_dota_hero_skywrath_mage" and RollPseudoRandomPercentage(75, 0, self) then
		EmitSoundOnEntityForPlayer("HordeSkywrathMage.MysticFlareCast", caster, caster:GetPlayerOwnerID())
	end

end


--------------------------------------------------------------------------------
modifier_skywrath_mage_mystic_flare_lua_thinker = class({})

--------------------------------------------------------------------------------
-- Initializations
function modifier_skywrath_mage_mystic_flare_lua_thinker:OnCreated( kv )
	-- references
	local caster = self:GetCaster()
	local interval = self:GetAbility():GetSpecialValueFor( "damage_interval" )
	self.damage = self:GetAbility():GetSpecialValueFor( "damage" )
	self.radius = self:GetAbility():GetSpecialValueFor( "radius" )

	if IsServer() then

		if caster:HasAbility("special_bonus_unique_skywrath_5") then
    		if caster:FindAbilityByName("special_bonus_unique_skywrath_5"):GetLevel() > 0 then
    			self.damage = self.damage + caster:FindAbilityByName("special_bonus_unique_skywrath_5"):GetSpecialValueFor("value")
    		end
		end


		-- precache damage
		self.damage = self.damage*interval/kv.duration
		self.damageTable = {
			-- victim = target,
			attacker = self:GetCaster(),
			-- damage = damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self:GetAbility(), --Optional.
			-- damage_flags = DOTA_DAMAGE_FLAG_NONE, --Optional.
		}

		-- Start interval
		self:StartIntervalThink( interval )
		self:OnIntervalThink()

		-- play effects
		self:PlayEffects( self.radius, kv.duration, interval )
	end
end

function modifier_skywrath_mage_mystic_flare_lua_thinker:OnRemoved()
end

function modifier_skywrath_mage_mystic_flare_lua_thinker:OnDestroy()
	if IsServer() then
		UTIL_Remove( self:GetParent() )
	end
end

--------------------------------------------------------------------------------
-- Interval Effects
function modifier_skywrath_mage_mystic_flare_lua_thinker:OnIntervalThink()
	-- find heroes
	local heroes = FindUnitsInRadius(
		self:GetCaster():GetTeamNumber(),	-- int, your team number
		self:GetParent():GetOrigin(),	-- point, center point
		nil,	-- handle, cacheUnit. (not known)
		self.radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
		DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
		0,	-- int, flag filter
		0,	-- int, order filter
		false	-- bool, can grow cache
	)

	for _,hero in pairs(heroes) do
		self.damageTable.victim = hero
		self.damageTable.damage = self.damage --/#heroes
		ApplyDamage( self.damageTable )
		EmitSoundOn("Hero_SkywrathMage.MysticFlare.Target", self.damageTable.victim)
	end
end

--------------------------------------------------------------------------------
-- Graphics & Animations
function modifier_skywrath_mage_mystic_flare_lua_thinker:PlayEffects( radius, duration, interval )
	-- Get Resources
	local particle_cast = self:GetAbility().pCast
	local sound_cast = self:GetAbility().pSound

	-- Create Particle
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN, self:GetParent() )
	ParticleManager:SetParticleControl( effect_cast, 1, Vector( radius, duration, interval ) )
	assert(loadfile("heroes/hero_rubick/rubick_spell_steal_lua_color"))(self,effect_cast)
	ParticleManager:ReleaseParticleIndex( effect_cast )

	-- Create Sound
	EmitSoundOn( sound_cast, self:GetParent() )
end
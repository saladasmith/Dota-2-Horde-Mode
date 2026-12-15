LinkLuaModifier("modifier_generic_stunned_lua", "generic/modifier_generic_stunned_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_fire_blast_lua_slow", "bosses/spooky_meme/modifier/modifier_fire_blast_lua_slow", LUA_MODIFIER_MOTION_NONE )

fire_blast_lua = class({})

function fire_blast_lua:GetAOERadius()
	return self:GetSpecialValueFor( "bolt_aoe" )
end


function fire_blast_lua:OnSpellStart()
	-- get references
	local target = self:GetCursorTarget()
	local projectile_speed = self:GetSpecialValueFor("blast_speed")
	local projectile_name = "particles/units/bosses/spooky_meme/stun.vpcf"
	local bolt_aoe = self:GetSpecialValueFor("bolt_aoe")

	EmitSoundOn("SK_Blast", self:GetCaster())


	local enemies = FindUnitsInRadius( self:GetCaster():GetTeam(), target:GetOrigin(), target, bolt_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false )
		if #enemies > 0 then
			self.maxSfx = 0
			for _,enemy in pairs(enemies) do
				if enemy ~= nil then


					local particleIndex = ParticleManager:CreateParticleForTeam( "particles/units/heroes/hero_doom_bringer/doom_bringer_lvl_death.vpcf", PATTACH_CUSTOMORIGIN, nil,DOTA_TEAM_GOODGUYS )
					ParticleManager:SetParticleControl(particleIndex, 0, enemy:GetOrigin())
					ParticleManager:SetParticleControl(particleIndex, 1, enemy:GetOrigin())
					ParticleManager:SetParticleControl(particleIndex, 2, enemy:GetOrigin())
					ParticleManager:SetParticleControl(particleIndex, 3, enemy:GetOrigin())
					ParticleManager:ReleaseParticleIndex(particleIndex)




					-- create tracking projectile
					local info = {
						EffectName = projectile_name,
						Ability = self,
						iMoveSpeed = projectile_speed,
						Source = self:GetCaster(),
						Target = enemy,
						iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2
					}
					ProjectileManager:CreateTrackingProjectile( info )

					self:PlayEffects1()
				end
			end
		end
end

function fire_blast_lua:OnProjectileHit( hTarget, vLocation )
	-- check target
	if hTarget ~= nil and ( not hTarget:IsInvulnerable() ) and ( not hTarget:IsMagicImmune() ) and ( not hTarget:TriggerSpellAbsorb( self ) ) then
		local stun_duration = self:GetSpecialValueFor( "blast_stun_duration" )
		local stun_damage = self:GetAbilityDamage()
		local dot_duration = self:GetSpecialValueFor( "blast_dot_duration" )

		-- apply initial damage
		local damage = {
			victim = hTarget,
			attacker = self:GetCaster(),
			damage = stun_damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self
		}
		ApplyDamage( damage )

		-- apply stun debuff
		hTarget:AddNewModifier( self:GetCaster(), self, "modifier_generic_stunned_lua", { duration = stun_duration } )
		
		-- apply slow debuff
		hTarget:AddNewModifier( self:GetCaster(), self, "modifier_fire_blast_lua_slow", { duration = dot_duration } )

		self:PlayEffects2( hTarget )
	end

	return true
end

function fire_blast_lua:PlayEffects1()
	self.maxSfx = self.maxSfx + 1
	-- get resource
	local sound_cast = "Hero_SkeletonKing.Hellfire_Blast"

	-- play sound
	if self.maxSfx < 2 then
		EmitSoundOn( sound_cast, self:GetCaster() )
	end
end
function fire_blast_lua:PlayEffects2( target )
	-- get resource
	local sound_impact = "Hero_SkeletonKing.Hellfire_BlastImpact"

	-- play sound
	EmitSoundOn( sound_impact, target )
end

sniper_assassinate_dm2017 = class({})

function sniper_assassinate_dm2017:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_sniper/sniper_assassinate.vpcf", context )
end


--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:GetAOERadius()
	return self:GetSpecialValueFor( "scepter_radius" )
end

--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:GetBehavior()
	if self:GetCaster():HasScepter() then
		return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
	end

	return self.BaseClass.GetBehavior( self )
end

--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:GetCastPoint()
	if self:GetCaster():HasScepter() then
		return self:GetSpecialValueFor("scepter_cast_point")
	end
	return self.BaseClass.GetCastPoint(self)
end

--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:OnAbilityPhaseStart()
	if IsServer() then
		local aim_duration = self:GetSpecialValueFor( "aim_duration" )
		local hTarget = self:GetCursorTarget()
		
		if hTarget ~= nil then
			hTarget:AddNewModifier( self:GetCaster(), self, "modifier_sniper_assassinate", { duration = aim_duration } )
		elseif self:GetCaster():HasScepter() then
			self.hScepterTargets = {}
			local scepter_radius = self:GetSpecialValueFor( "scepter_radius" )
			local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), self:GetCaster(), scepter_radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
			if #enemies > 0 then
				for _,enemy in pairs(enemies) do
					enemy:AddNewModifier( self:GetCaster(), self, "modifier_sniper_assassinate", { duration = aim_duration + 0.5 } )
					table.insert( self.hScepterTargets, enemy )
				end
			end
		end

		EmitSoundOn( "Ability.AssassinateLoad", self:GetCaster() )
	end

	return true
end

--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:OnAbilityPhaseInterrupted()
	if IsServer() then
		local hTarget = self:GetCursorTarget()
		if hTarget ~= nil and hTarget.HasModifier and hTarget:HasModifier("modifier_sniper_assassinate") then
			hTarget:RemoveModifierByName( "modifier_sniper_assassinate" )
		elseif self:GetCaster():HasScepter() then
			for i=1,#self.hScepterTargets do
				local enemy = self.hScepterTargets[i]
				if enemy then
					if enemy:HasModifier("modifier_sniper_assassinate") then
						enemy:RemoveModifierByName( "modifier_sniper_assassinate" )
					end
					table.remove( self.hScepterTargets, i )
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:OnSpellStart()	
	if IsServer() then
		self.bInBuckshot = false
		local hTarget = self:GetCursorTarget()
		if hTarget ~= nil then
			local info = 
			{
				EffectName = "particles/units/heroes/hero_sniper/sniper_assassinate.vpcf";
				Target = hTarget,
				Source = self:GetCaster(),
				Ability = self,
				iMoveSpeed = self:GetSpecialValueFor( "projectile_speed" )
			}

			ProjectileManager:CreateTrackingProjectile( info )
			EmitSoundOn( "Ability.Assassinate", self:GetCaster() )
			EmitSoundOn( "Hero_Sniper.AssassinateProjectile", self:GetCaster() )
		elseif self:GetCaster():HasScepter() then
			local scepter_radius = self:GetSpecialValueFor( "scepter_radius" )
			local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), self:GetCaster(), FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
			for _,enemy in pairs(enemies) do
				if enemy:FindModifierByName( "modifier_sniper_assassinate" ) ~= nil then
					ProjectileManager:CreateTrackingProjectile({
						EffectName = "particles/units/heroes/hero_sniper/sniper_assassinate.vpcf";
						Target = enemy,
						Source = self:GetCaster(),
						Ability = self,
						iMoveSpeed = self:GetSpecialValueFor( "projectile_speed" )
					})

					EmitSoundOn( "Ability.Assassinate", self:GetCaster() )
					EmitSoundOn( "Hero_Sniper.AssassinateProjectile", self:GetCaster() )
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function sniper_assassinate_dm2017:OnProjectileHit( hTarget, vLocation )
	if not hTarget then
		return 0
	end

	if hTarget:HasModifier("modifier_sniper_assassinate") then
		hTarget:RemoveModifierByName( "modifier_sniper_assassinate" )
	end

	if not hTarget:IsInvulnerable() then
		if self:GetCaster():HasScepter() then
			ApplyDamage({
				victim = hTarget,
				attacker = self:GetCaster(),
				ability = self,
				damage = self:GetSpecialValueFor( "assassinate_damage"),
				damage_type = DAMAGE_TYPE_MAGICAL,
			})

			ApplyDamage({
				victim = hTarget,
				attacker = self:GetCaster(),
				ability = self,
				damage = self:GetCaster():GetAverageTrueAttackDamage(nil) * self:GetSpecialValueFor("scepter_crit_bonus") / 100,
				damage_type = DAMAGE_TYPE_PHYSICAL,
			})

			EmitSoundOn("Hero_Sniper.AssassinateDamage", hTarget)
			hTarget:AddNewModifier( self:GetCaster(), self, "modifier_stunned", { duration = self:GetSpecialValueFor( "stun_duration" ) } )
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL , hTarget, damage.damage, nil)
		else
			if self.bInBuckshot == false then
				ApplyDamage({
					victim = hTarget,
					attacker = self:GetCaster(),
					ability = self,
					damage = self:GetSpecialValueFor( "assassinate_damage"),
					damage_type = DAMAGE_TYPE_MAGICAL,
				})

				EmitSoundOn( "Hero_Sniper.AssassinateDamage", hTarget )

				-- stun the main target
				hTarget:AddNewModifier( self:GetCaster(), self, "modifier_stunned", { duration = self:GetSpecialValueFor( "stun_duration" ) } )

				local vToTarget = hTarget:GetOrigin() - self:GetCaster():GetOrigin() 
				vToTarget = vToTarget:Normalized()

				local vSideTarget = Vector( vToTarget.y, -vToTarget.x, 0.0 )
				local scatter_range = self:GetSpecialValueFor( "scatter_range" )
				local scatter_width = self:GetSpecialValueFor( "scatter_width" )

				local enemies = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), hTarget:GetOrigin(), self:GetCaster(), scatter_range + scatter_width, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
				for _,enemy in pairs(enemies) do
					if not enemy:IsInvulnerable() then
						local vToPotentialTarget = enemy:GetOrigin() - hTarget:GetOrigin()
						local flSideAmount = math.abs( vToPotentialTarget.x * vSideTarget.x + vToPotentialTarget.y * vSideTarget.y + vToPotentialTarget.z * vSideTarget.z )
						local flLengthAmount = ( vToPotentialTarget.x * vToTarget.x + vToPotentialTarget.y * vToTarget.y + vToPotentialTarget.z * vToTarget.z )
						if ( flSideAmount < scatter_width ) and ( flLengthAmount > 0.0 ) and ( flLengthAmount < scatter_range ) then
							local info = 
							{
								EffectName = "particles/units/heroes/hero_sniper/sniper_assassinate.vpcf";
								Target = enemy,
								Source = hTarget,
								Ability = self,
								iMoveSpeed = self:GetSpecialValueFor( "projectile_speed" ) / 2
							}

							ProjectileManager:CreateTrackingProjectile( info )
							EmitSoundOn( "Hero_Sniper.AssassinateProjectile_Scatter", enemy )
						end
					end
				end
				self.bInBuckshot = true
			else
				local damage = 
				{
					victim = hTarget,
					attacker = self:GetCaster(),
					ability = self,
					damage = self:GetSpecialValueFor( "assassinate_damage") * 0.4,
					damage_type = DAMAGE_TYPE_MAGICAL,
				}

				ApplyDamage( damage )
				EmitSoundOn( "Hero_Sniper.AssassinateDamage_Scatter", hTarget )
			end
		end
	end

	return true
end

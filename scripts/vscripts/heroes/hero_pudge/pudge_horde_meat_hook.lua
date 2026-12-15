LinkLuaModifier("modifier_pudge_horde_meat_hook", 	"heroes/hero_pudge/pudge_horde_meat_hook", LUA_MODIFIER_MOTION_HORIZONTAL)
--------------------------------------------------------------------------------

pudge_horde_meat_hook = class({})

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_pudge/pudge_meathook.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_pudge/pudge_meathook_impact.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_bloodseeker/bloodseeker_rupture.vpcf", context)
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:OnAbilityPhaseStart()
	self:GetCaster():StartGesture( ACT_DOTA_OVERRIDE_ABILITY_1 )
	return true
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:OnAbilityPhaseInterrupted()
	self:GetCaster():RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 )
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:ClearVictims()
	if self.hVictims then
		for i=0, #self.hVictims do
			if self.hVictims[i]  ~= nil and not self.hVictims[i]:IsNull() then
				self.hVictims[i]:InterruptMotionControllers( true )
				self.hVictims[i] = nil
			end	
		end
	end

	if self.hAllyVictim ~= nil and not self.hAllyVictim:IsNull() then
		self.hAllyVictim:InterruptMotionControllers(true)
	end

	self.hRune = nil
	self.hAllyVictim = nil
	self.hVictims = nil
	self.hVictims = {}
	self.nVictimCount = 0
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:OnSpellStart()
	self:ClearVictims()
	self.bChainAttached = false

	local hCaster = self:GetCaster()

	self.hook_damage = self:GetSpecialValueFor( "damage" )
	self.flDamageMultiplier = self:GetSpecialValueFor("damage_multiplier") / 100
	self.flStrengthMultiplier = self:GetSpecialValueFor("strength_multiplier") / 100
	self.nMaxUnits = self:GetSpecialValueFor("max_units")

	self.hook_speed = self:GetSpecialValueFor( "hook_speed" )
	self.hook_width = self:GetSpecialValueFor( "hook_width" )
	self.hook_distance = self:GetEffectiveCastRange(hCaster:GetAbsOrigin(), hCaster)

	self.vision_radius = self:GetSpecialValueFor( "vision_radius" )  
	self.vision_duration = self:GetSpecialValueFor( "vision_duration" ) 

	self.bFriendlyHook = self:GetAutoCastState()
	
	if hCaster and hCaster:IsHero() then
		local hHook = hCaster:GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
		if hHook ~= nil then
			hHook:AddEffects( EF_NODRAW )
		end
	end

	self.vStartPosition = hCaster:GetOrigin() + hCaster:GetForwardVector() * 20
	self.vRuneFinalPosition = hCaster:GetOrigin() + hCaster:GetForwardVector() * 100
	self.vProjectileLocation = vStartPosition

	local vDirection = self:GetCursorPosition() - self.vStartPosition
	vDirection.z = 0.0

	local vDirection = ( vDirection:Normalized() ) * self.hook_distance
	self.vTargetPosition = self.vStartPosition + vDirection

	local flFollowthroughDuration = ( self.hook_distance / self.hook_speed * self:GetSpecialValueFor("self_stun_duration_percent") )
	hCaster:AddNewModifier( hCaster, self, "modifier_followthrough", { duration = flFollowthroughDuration } )

	self.vHookOffset = Vector( 0, 0, 96 )
	local vHookTarget = self.vTargetPosition + self.vHookOffset
	local vKillswitch = Vector( ( ( self.hook_distance / self.hook_speed ) * 2 ), 0, 0 )

	self.nChainParticleFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_pudge/pudge_meathook.vpcf", PATTACH_CUSTOMORIGIN, hCaster )
	ParticleManager:SetParticleAlwaysSimulate( self.nChainParticleFXIndex )
	ParticleManager:SetParticleControlEnt( self.nChainParticleFXIndex, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", hCaster:GetOrigin() + self.vHookOffset, true )
	ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 1, vHookTarget )
	ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 2, Vector( self.hook_speed, self.hook_distance, self.hook_width ) )
	ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 3, vKillswitch )
	ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 4, Vector( 1, 0, 0 ) )
	ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 5, Vector( 0, 0, 0 ) )
	ParticleManager:SetParticleControlEnt( self.nChainParticleFXIndex, 7, hCaster, PATTACH_CUSTOMORIGIN, nil, hCaster:GetOrigin(), true )

	EmitSoundOn( "Hero_Pudge.AttackHookExtend", hCaster )

	local info = {
		Ability = self,
		vSpawnOrigin = hCaster:GetOrigin(),
		vVelocity = vDirection:Normalized() * self.hook_speed,
		fDistance = self.hook_distance,
		fStartRadius = self.hook_width ,
		fEndRadius = self.hook_width ,
		Source = hCaster,
		iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_BOTH,
		iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
	}

	ProjectileManager:CreateLinearProjectile( info )

	self.bRetracting = false
	self.bDiedInHook = false
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:OnProjectileHit( hTarget, vLocation )
	local hCaster = self:GetCaster()

	if hTarget and hTarget == hCaster then
		return false
	end

	if self.bRetracting == false then
		if hTarget ~= nil and ( not ( hTarget:IsCreep() or hTarget:IsConsideredHero() ) ) then
			return false
		end

		local bTargetPulled = false
		if hTarget ~= nil then
			if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() then
				EmitSoundOn( "HordePudge.MeatHookDamage", hTarget )

				local damage = {
					victim = hTarget,
					attacker = hCaster,
					damage = self.hook_damage * self.flDamageMultiplier,
					damage_type = DAMAGE_TYPE_PURE,		
					ability = self
				}
				ApplyDamage( damage )
		
				local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_pudge/pudge_meathook_impact.vpcf", PATTACH_CUSTOMORIGIN, hTarget )
				ParticleManager:SetParticleControlEnt( nFXIndex, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetOrigin(), true )
				ParticleManager:ReleaseParticleIndex( nFXIndex )
			else
				if self.bFriendlyHook then
					hTarget:SetForwardVector(self.vStartPosition)
					hTarget:FaceTowards(self.vStartPosition)

					EmitSoundOn( "Hero_Pudge.AttackHookImpact", hTarget )

					hTarget:AddNewModifier(hCaster, self, "modifier_pudge_horde_meat_hook", nil )
					bTargetPulled = true
					self.hAllyVictim = hTarget
				end
			end
		end

		if hTarget == nil or self.hAllyVictim then
			local vHookPos = self.vTargetPosition
			local flPad = hCaster:GetPaddedCollisionRadius()
			if hTarget ~= nil then
				vHookPos = hTarget:GetOrigin()
				flPad = flPad + hTarget:GetPaddedCollisionRadius()
			end

			local vVelocity = self.vStartPosition - vHookPos
			vVelocity.z = 0.0

			local flDistance = vVelocity:Length2D() - flPad
			vVelocity = vVelocity:Normalized() * self.hook_speed

			local info = {}

			-- Extend hook a bit further to fix weirdness
			vHookPos = vHookPos + (vHookPos - self.vStartPosition):Normalized() * 150

			if self.bFriendlyHook then
				info = {
					Ability = self,
					vSpawnOrigin = vHookPos,
					vVelocity = vVelocity,
					fDistance = flDistance,
					Source = hCaster,
				}
			else
				info = {
					Ability = self,
					vSpawnOrigin = vHookPos,
					vVelocity = vVelocity,
					fDistance = flDistance,
					Source = hCaster,

					fStartRadius = self.hook_width ,
					fEndRadius = self.hook_width ,
					iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_BOTH,
					iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
					iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS + DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
				}
			end

			ProjectileManager:CreateLinearProjectile( info )
			self.vProjectileLocation = vHookPos

			if hTarget ~= nil and ( not hTarget:IsInvisible() ) and bTargetPulled then
				ParticleManager:SetParticleControlEnt( self.nChainParticleFXIndex, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetOrigin() + self.vHookOffset, true )
				ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 4, Vector( 0, 0, 0 ) )
				ParticleManager:SetParticleControl( self.nChainParticleFXIndex, 5, Vector( 1, 0, 0 ) )
			else
				ParticleManager:SetParticleControlEnt( self.nChainParticleFXIndex, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", hCaster:GetOrigin() + self.vHookOffset, true);
			end

			EmitSoundOn( "Hero_Pudge.AttackHookRetract", hTarget )

			if hCaster:IsAlive() then
				hCaster:RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 );
				hCaster:StartGesture( ACT_DOTA_CHANNEL_ABILITY_1 );
			end

			self.bRetracting = true
		end
	else
		if hTarget and not self.bFriendlyHook then
			if (hTarget ~= nil and ( not ( hTarget:IsCreep() or hTarget:IsConsideredHero() ) )) or self.nVictimCount >= self.nMaxUnits then
				return false
			end

			self.nVictimCount = self.nVictimCount + 1

			if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() then
				hTarget:SetForwardVector(self.vStartPosition)
				hTarget:FaceTowards(self.vStartPosition)

				hTarget:AddNewModifier( hCaster, self, "modifier_pudge_horde_meat_hook", nil )
				EmitSoundOn( "Hero_Pudge.AttackHookImpact", hTarget )
				AddFOWViewer( hCaster:GetTeamNumber(), hTarget:GetOrigin(), self.vision_radius, self.vision_duration, false )
				hTarget.HookVector = RandomVector(10)
				self.hVictims[#self.hVictims+1] = hTarget
				bTargetPulled = true
			end
			
			if hTarget:GetTeamNumber() ~= hCaster:GetTeamNumber() then
				local damage = {
					victim = hTarget,
					attacker = hCaster,
					damage = (self.hook_damage * self.flDamageMultiplier) + ((hCaster.GetStrength and hCaster:GetStrength() or 0) * self.flStrengthMultiplier),
					damage_type = DAMAGE_TYPE_PURE,		
					ability = self
				}
				ApplyDamage( damage )

				if not hTarget:IsAlive() then
					self.bDiedInHook = true
				end

				if not hTarget:IsMagicImmune() then
					hTarget:Interrupt()
				end
		
				local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_pudge/pudge_meathook_impact.vpcf", PATTACH_CUSTOMORIGIN, hTarget )
				ParticleManager:SetParticleControlEnt( nFXIndex, 0, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetOrigin(), true )
				ParticleManager:ReleaseParticleIndex( nFXIndex )
			end
		elseif not self.bFriendlyHook or (self.bFriendlyHook and not hTarget) then
			if hCaster and hCaster:IsHero() then
				local hHook = hCaster:GetTogglableWearable( DOTA_LOADOUT_TYPE_WEAPON )
				if hHook ~= nil then
					hHook:RemoveEffects( EF_NODRAW )
				end
			end

			if #self.hVictims > 0 or self.hAllyVictim or self.hRune then
				local vFinalHookPos = vLocation

				for _, hVictim in pairs(self.hVictims) do
					if hVictim and not hVictim:IsNull() and hVictim:IsAlive() then
						hVictim:InterruptMotionControllers( true )
						hVictim:RemoveModifierByName( "modifier_pudge_horde_meat_hook" )

						local vVictimPosCheck = hVictim:GetOrigin() - vFinalHookPos 
						local flPad = hCaster:GetPaddedCollisionRadius() + hVictim:GetPaddedCollisionRadius()
						if vVictimPosCheck:Length2D() > flPad then
							FindClearSpaceForUnit( hVictim, self.vStartPosition, false )
						end
					end
				end

				if self.hAllyVictim and not self.hAllyVictim:IsNull() and self.hAllyVictim:IsAlive() then
					self.hAllyVictim:InterruptMotionControllers( true )
					self.hAllyVictim:RemoveModifierByName( "modifier_pudge_horde_meat_hook" )

					local vVictimPosCheck = self.hAllyVictim:GetOrigin() - vFinalHookPos 
					local flPad = hCaster:GetPaddedCollisionRadius() + self.hAllyVictim:GetPaddedCollisionRadius()
					if vVictimPosCheck:Length2D() > flPad then
						FindClearSpaceForUnit( self.hAllyVictim, self.vStartPosition, false )
					end
				end

				if self.hRune and not self.hRune:IsNull() then
					self.hRune:SetAbsOrigin(self.vRuneFinalPosition)
				end
			end

			ParticleManager:DestroyParticle( self.nChainParticleFXIndex, true )
			EmitSoundOn( "Hero_Pudge.AttackHookRetractStop", hCaster )
		end
	end

	if self.hAllyVictim then
		local nAllyCD = self:GetSpecialValueFor("cooldown_reduction_pct_allied_hook")

		if nAllyCD > 0 then
			local nCurrentCooldown = self:GetCooldownTimeRemaining()
			self:EndCooldown()
			self:StartCooldown(nCurrentCooldown * self:GetSpecialValueFor("cooldown_reduction_pct_allied_hook") / 100)
		end

		return true
	else
		return not hTarget
	end
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:OnProjectileThink( vLocation )
	self.vProjectileLocation = vLocation

	if self.bRetracting then
		if self.hRune and not self.hRune:IsNull() then
			self.hRune:SetAbsOrigin(self.vProjectileLocation)
		else
			local hRunes = Entities:FindAllByClassnameWithin("dota_item_rune", self.vProjectileLocation, self.hook_width+50)
			if hRunes and #hRunes > 0 then
				self.hRune = hRunes[1]
				EmitSoundOn( "Hero_Pudge.AttackHookImpact", self.hRune )
			end
		end
	end
end

--------------------------------------------------------------------------------

function pudge_horde_meat_hook:OnOwnerDied()
	self:GetCaster():RemoveGesture( ACT_DOTA_OVERRIDE_ABILITY_1 );
	self:GetCaster():RemoveGesture( ACT_DOTA_CHANNEL_ABILITY_1 );
end

--------------------------------------------------------------------------------

modifier_pudge_horde_meat_hook = class({})

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:IsDebuff()		return true end
function modifier_pudge_horde_meat_hook:IsStunDebuff()	return true end
function modifier_pudge_horde_meat_hook:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:OnCreated( kv )
	if IsServer() then
		local hAbility = self:GetAbility()

		self.nDistanceToDamage = hAbility:GetSpecialValueFor("distance_to_damage") / 100
		self.nMinDistanceToDamage = hAbility:GetSpecialValueFor("min_distance_damage")
		self.nLastOrigin = self:GetParent():GetOrigin()

		if self.nDistanceToDamage > 0 and self:GetParent():GetTeam() ~= self:GetCaster():GetTeam() then
			self.bRupture = true
			local nRuptureFX = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_rupture.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
			self:AddParticle(nRuptureFX, false, false, -1, false, false)
		end

		if self:ApplyHorizontalMotionController() == false then 
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:OnDestroy( kv )
	if IsServer() then
		StopSoundOn("Hero_Pudge.AttackHookRetract", self:GetParent())
	end
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
		MODIFIER_PROPERTY_DISABLE_TURNING
	}
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:GetOverrideAnimation( params )
	return ACT_DOTA_FLAIL
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:GetModifierDisableTurning()
	return 1
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:CheckState()
	if IsServer() then
		if self:GetCaster() ~= nil and self:GetParent() ~= nil then
			if self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber() and ( not self:GetParent():IsMagicImmune() ) then
				return {[MODIFIER_STATE_STUNNED] = true}
			end
		end
	end

	return {}
end

--------------------------------------------------------------------------------

function modifier_pudge_horde_meat_hook:UpdateHorizontalMotion( me, dt )
	if IsServer() then
		local hAbility = self:GetAbility()
		local hCaster = self:GetCaster()

		if not me.HookVector then me.HookVector = Vector(0,0,0) end

		me:SetOrigin( hAbility.vProjectileLocation + me.HookVector)
		local vToCaster = hAbility.vStartPosition - hCaster:GetOrigin()
		local flDist = vToCaster:Length2D()
		if hAbility.bChainAttached == false and flDist > 128.0 then 
			hAbility.bChainAttached = true  
			ParticleManager:SetParticleControlEnt( hAbility.nChainParticleFXIndex, 0, hCaster, PATTACH_CUSTOMORIGIN, "attach_hitloc", hCaster:GetOrigin(), true )
			ParticleManager:SetParticleControl( hAbility.nChainParticleFXIndex, 0, hAbility.vStartPosition + hAbility.vHookOffset )
		end  


		if self.bRupture then
			local nDistance = (me:GetOrigin() - self.nLastOrigin):Length2D()
			
			if nDistance >= self.nMinDistanceToDamage then
				ApplyDamage({
					attacker = hCaster,
					victim = me,
					damage = self.nDistanceToDamage * nDistance,
					damage_type = DAMAGE_TYPE_PURE,
					ability = hAbility
				})
			end


			self.nLastOrigin = me:GetOrigin()
		end
	end
end

--------------------------------------------------------------------------------
function modifier_pudge_horde_meat_hook:OnHorizontalMotionInterrupted()
	if IsServer() then
		if self:GetAbility() and self:GetAbility().nChainParticleFXIndex then
			ParticleManager:SetParticleControlEnt( self:GetAbility().nChainParticleFXIndex, 1, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_weapon_chain_rt", self:GetCaster():GetAbsOrigin() + self:GetAbility().vHookOffset, true )
		end
		
		self:Destroy()
	end
end
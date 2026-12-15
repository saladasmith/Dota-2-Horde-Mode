--------------------------------------------------------------------------------
creature_ice_blast = class({})
LinkLuaModifier( "modifier_creature_ice_blast", "units/creature_ice_blast", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_creature_ice_vortex", "units/creature_ice_blast", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_creature_ice_vortex_thinker", "units/creature_ice_blast", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function creature_ice_blast:Precache( context )
	PrecacheResource( "particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_marker.vpcf", context )
	PrecacheResource( "particle", "particles/frostivus_gameplay/holdout_ancient_apparition_ice_blast_final.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_debuff.vpcf", context )
	PrecacheResource( "particle", "particles/status_fx/status_effect_frost.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_death.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_ancient_apparition/ancient_ice_vortex.vpcf", context )

	PrecacheResource( "soundfile", "soundevents/game_sounds_heroes/game_sounds_ancient_apparition.vsndevts", context )
end



function creature_ice_blast:OnSpellStart()
	local pos = self:GetCursorPosition()
	local caster = self:GetCaster()
	local cOrigin = caster:GetAbsOrigin()

	if pos == cOrigin then
		caster:SetCursorPosition(pos + caster:GetForwardVector())
	end

	EmitSoundOn("Hero_Ancient_Apparition.IceBlastRelease.Cast", caster)

	local vector = pos - cOrigin
	vector.z = 0.0

	local velocity	= vector:Normalized() * math.max(vector:Length2D() / 3.5, 1000)

	local marker_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_marker.vpcf", PATTACH_WORLDORIGIN, caster)
	ParticleManager:SetParticleControl(marker_particle, 0, pos)
	ParticleManager:SetParticleControl(marker_particle, 1, Vector(300, 1, 1))

	AddFOWViewer(caster:GetTeamNumber(), pos, 650, 4, false)

	local linear_projectile = {
		Ability				= self,
		EffectName			= "particles/frostivus_gameplay/holdout_ancient_apparition_ice_blast_final.vpcf",
		vSpawnOrigin		= cOrigin,
		fDistance			= vector:Length2D(),
		fStartRadius		= 300,
		fEndRadius			= 300,
		Source				= caster,
		bHasFrontalCone		= false,
		bReplaceExisting	= false,
		iUnitTargetTeam		= DOTA_UNIT_TARGET_TEAM_NONE,
		iUnitTargetFlags	= DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		iUnitTargetType		= DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime 		= GameRules:GetGameTime() + 10.0,
		bDeleteOnHit		= true,
		vVelocity			= velocity,
		bProvidesVision		= true,
		iVisionRadius 		= 500,
		iVisionTeamNumber 	= caster:GetTeamNumber(),
		
		ExtraData			=
		{
			marker_particle	= marker_particle,
			final_radius	= 300
		}
	}

	self.initial_projectile = ProjectileManager:CreateLinearProjectile(linear_projectile)
	CreateModifierThinker(self:GetCaster(), self, "modifier_creature_ice_vortex_thinker", {duration = 5}, pos, caster:GetTeamNumber(), false)
end

function creature_ice_blast:OnProjectileThink_ExtraData(location, data)
	local caster = self:GetCaster()
	AddFOWViewer(caster:GetTeamNumber(), location, 500, 3, false)

	local enemies = FindUnitsInRadius(caster:GetTeamNumber(), location, nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
	
	local duration = 6

	for _, enemy in pairs(enemies) do			
		enemy:AddNewModifier(caster, self, "modifier_creature_ice_blast", 
			{
				duration		= duration * (1 - enemy:GetStatusResistance()),
				dot_damage		= 50,
				kill_pct		= 5
			}
		)
	end
end

function creature_ice_blast:OnProjectileHit_ExtraData(target, location, data)
	if not target and self and not self:IsNull() then
		EmitSoundOnLocationWithCaster(location, "Hero_Ancient_Apparition.IceBlast.Target", self:GetCaster())
	
		if data.marker_particle then
			ParticleManager:DestroyParticle(data.marker_particle, false)
			ParticleManager:ReleaseParticleIndex(data.marker_particle)
		end

		local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), location, nil, 300, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
	
		local damageTable = {
			victim 			= nil,
			damage 			= 600,
			damage_type		= DAMAGE_TYPE_MAGICAL,
			damage_flags 	= DOTA_DAMAGE_FLAG_NONE,
			attacker 		= self:GetCaster(),
			ability 		= self
		}
		
		local duration = 6
		
	
		for _, enemy in pairs(enemies) do
			if enemy:IsInvulnerable() then
				enemy:AddNewModifier(enemy, self, "modifier_creature_ice_blast", 
					{
						duration		= duration * (1 - enemy:GetStatusResistance()),
						dot_damage		= 50,
						kill_pct		= 5,
						caster_entindex	= self:GetCaster():entindex()
					}
				)
			else
				enemy:AddNewModifier(self:GetCaster(), self, "modifier_creature_ice_blast", 
					{
						duration		= duration * (1 - enemy:GetStatusResistance()),
						dot_damage		= 50,
						kill_pct		= 5
					}
				)
			end
		
			if not enemy:IsMagicImmune() then
				damageTable.victim = enemy
				ApplyDamage(damageTable)
			end
		end

	end
end


modifier_creature_ice_blast = class({})

function modifier_creature_ice_blast:IsDebuff()		return true end
function modifier_creature_ice_blast:IsPurgable()	return false end

function modifier_creature_ice_blast:GetEffectName()
	return "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_debuff.vpcf"
end

function modifier_creature_ice_blast:GetStatusEffectName()
	return "particles/status_fx/status_effect_frost.vpcf"
end

function modifier_creature_ice_blast:OnCreated(params)
	if not IsServer() then return end
	
	self.dot_damage		= params.dot_damage
	self.kill_pct		= params.kill_pct
	
	if params.caster_entindex then
		self.caster = EntIndexToHScript(params.caster_entindex)
	else
		self.caster = self:GetCaster()
	end
	
	self.damage_table	= {
		victim 			= self:GetParent(),
		damage 			= self.dot_damage,
		damage_type		= DAMAGE_TYPE_MAGICAL,
		damage_flags 	= DOTA_DAMAGE_FLAG_NONE,
		attacker 		= self.caster,
		ability 		= self:GetAbility()
	}
	
	self:StartIntervalThink(1 - self:GetParent():GetStatusResistance())
end

function modifier_creature_ice_blast:OnRefresh(params)
	self:OnCreated(params)
end

function modifier_creature_ice_blast:OnIntervalThink()
	self:GetParent():EmitSound("Hero_Ancient_Apparition.IceBlastRelease.Tick")

	ApplyDamage(self.damage_table)
	
	SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, self:GetParent(), self.dot_damage, nil)
end

function modifier_creature_ice_blast:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DISABLE_HEALING,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_TOOLTIP2,
		MODIFIER_EVENT_ON_TAKEDAMAGE_KILLCREDIT,
	}
end

function modifier_creature_ice_blast:GetDisableHealing()
	return 1
end

function modifier_creature_ice_blast:OnTooltip()
	return 50
end

function modifier_creature_ice_blast:OnTooltip2()
	return 5
end

function modifier_creature_ice_blast:OnTakeDamageKillCredit(keys)
	if keys.target == self:GetParent() and (self:GetParent():GetHealth() / self:GetParent():GetMaxHealth()) * 100 <= self.kill_pct then
		if keys.attacker == self:GetParent() and not self:GetParent():IsInvulnerable() then
			self:GetParent():Kill(self:GetAbility(), self.caster)
		else
			self:GetParent():Kill(self:GetAbility(), keys.attacker)
		end
		
		if not self:GetParent():IsAlive() then
			local ice_blast_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_death.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
			ParticleManager:ReleaseParticleIndex(ice_blast_particle)
		end
	end
end

function modifier_creature_ice_blast:GetTexture()
	return "ancient_apparition_ice_blast"
end


modifier_creature_ice_vortex_thinker = class({})

function modifier_creature_ice_vortex_thinker:OnCreated()
	self.radius				= 300
	self.vortex_duration	= 5

	if not IsServer() then return end
	
	self:GetParent():EmitSound("Hero_Ancient_Apparition.IceVortexCast")
	self:GetParent():EmitSound("Hero_Ancient_Apparition.IceVortex.lp")
	
	local vortex_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_ice_vortex.vpcf", PATTACH_WORLDORIGIN, self:GetParent())
	ParticleManager:SetParticleControl(vortex_particle, 0, self:GetParent():GetAbsOrigin())
	ParticleManager:SetParticleControl(vortex_particle, 5, Vector(self.radius, 0, 0))
	self:AddParticle(vortex_particle, false, false, -1, false, false)
end

function modifier_creature_ice_vortex_thinker:OnDestroy()
	if not IsServer() then return end
	
	self:GetParent():StopSound("Hero_Ancient_Apparition.IceVortex.lp")
	self:GetParent():RemoveSelf()
end

function modifier_creature_ice_vortex_thinker:IsHidden()				return true end

function modifier_creature_ice_vortex_thinker:IsAura() 				return true end
function modifier_creature_ice_vortex_thinker:IsAuraActiveOnDeath() 	return false end

function modifier_creature_ice_vortex_thinker:GetAuraRadius()		return self.radius end
function modifier_creature_ice_vortex_thinker:GetAuraSearchFlags()	return DOTA_UNIT_TARGET_FLAG_NONE end

function modifier_creature_ice_vortex_thinker:GetAuraSearchTeam()	return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_creature_ice_vortex_thinker:GetAuraSearchType()	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_creature_ice_vortex_thinker:GetModifierAura()		return "modifier_creature_ice_vortex" end


modifier_creature_ice_vortex = class({})

function modifier_creature_ice_vortex:GetStatusEffectName()
	return "particles/status_fx/status_effect_frost.vpcf"
end

function modifier_creature_ice_vortex:OnCreated()
	self.radius				= 300
	self.movement_speed_pct	= -30
	self.spell_resist_pct	= -20
end

function modifier_creature_ice_vortex:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
	}	
end

function modifier_creature_ice_vortex:GetModifierMoveSpeedBonus_Percentage()
	if self:GetAbility() then
		return self.movement_speed_pct
	end
end

function modifier_creature_ice_vortex:GetModifierMagicalResistanceBonus()
	if self:GetAbility() then
		return self.spell_resist_pct
	end
end

function modifier_creature_ice_vortex:GetTexture()
	return "ancient_apparition_ice_vortex"
end

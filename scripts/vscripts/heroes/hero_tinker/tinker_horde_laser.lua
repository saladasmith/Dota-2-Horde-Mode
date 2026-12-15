LinkLuaModifier( "modifier_tinker_horde_laser", "heroes/hero_tinker/tinker_horde_laser", LUA_MODIFIER_MOTION_NONE )
--------------------------------------------------------------------------------

tinker_horde_laser = class({})

--------------------------------------------------------------------------------

function tinker_horde_laser:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_laser.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_tinker/tinker_laser_aghs.vpcf", context)
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_tinker.vsndevts", context)
	PrecacheResource("particle", "particles/econ/items/tinker/tinker_ti10_immortal_laser/tinker_ti10_immortal_laser.vpcf", context)
	PrecacheResource("particle", "particles/econ/items/tinker/tinker_ti10_immortal_laser/tinker_ti10_immortal_laser_aghs.vpcf", context)
end

--------------------------------------------------------------------------------

function tinker_horde_laser:Spawn()
	if IsServer() then
		self:InitCustomTexture()

		self.pCast = "particles/units/heroes/hero_tinker/tinker_laser.vpcf"
		self.pCastAghs = "particles/units/heroes/hero_tinker/tinker_laser_aghs.vpcf"
	end
end

--------------------------------------------------------------------------------

function tinker_horde_laser:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function tinker_horde_laser:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pCast = sIconToEffectPath[CustomEffects.texture][1]
		self.pCastAghs = sIconToEffectPath[CustomEffects.texture][1]
	end
end

--------------------------------------------------------------------------------

function tinker_horde_laser:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local duration_creep = self:GetSpecialValueFor("duration_creep")
	local laser_damage = self:GetSpecialValueFor("laser_damage")
	local bounce_range = self:GetSpecialValueFor("bounce_range")
	local bounces = self:GetSpecialValueFor("bounces")

	if caster:HasTalent("special_bonus_unique_tinker_4") then
		duration_creep = duration_creep + caster:GetTalentValue("special_bonus_unique_tinker_4")
	end

	if caster:HasTalent("special_bonus_unique_tinker") then
		laser_damage = laser_damage + caster:GetTalentValue("special_bonus_unique_tinker")
	end

	if target:TriggerSpellAbsorb(self) then return end

	local damageTable = {
		victim = target, 
		attacker = caster,
		damage = laser_damage,
		damage_type = self:GetAbilityDamageType(),
		ability = self
	}

	self.victims = {}
	local previous = target
	
	caster:EmitSound("Hero_Tinker.Laser")
	self:Laser(caster, target, damageTable, true)
	self.victims[target:entindex()] = true

	while bounces > 0 do
		target = self:GetNextTarget(target)
		if target then
			self:Laser(previous, target, damageTable, false)
			previous = target
			bounces = bounces - 1
			self.victims[previous:entindex()] = true
		else
			break
		end
	end

	if caster:GetName() == "npc_dota_hero_tinker" and RollPseudoRandomPercentage(25, 0, self) then
		EmitSoundOnEntityForPlayer("HordeTinker.LaserCast", caster, caster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

function tinker_horde_laser:GetNextTarget(hOrigin)
	local bounce_range = self:GetSpecialValueFor("bounce_range")
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hOrigin:GetAbsOrigin(), hOrigin, bounce_range, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, FIND_CLOSEST, false)
	if #enemies > 0 then
		for _, enemy in pairs(enemies) do
			if self.victims[enemy:entindex()] ~= true then
				return enemy
			end
		end
	end
	return nil
end

--------------------------------------------------------------------------------

function tinker_horde_laser:Laser(hOrigin, hVictim, damageTable, Tinker)
	local caster = self:GetCaster()
	local duration_creep = self:GetSpecialValueFor("duration_creep")
	local originAttach = "attach_hitloc"
	local pParticle = self.pCastAghs

	if Tinker then 
		originAttach = "ArbitraryChain8_plc8"
		pParticle = self.pCast
	end

	damageTable.victim = hVictim
	ApplyDamage(damageTable)

	local laserFx = ParticleManager:CreateParticle(pParticle, PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
	ParticleManager:SetParticleControlEnt(laserFx, 1, hVictim, PATTACH_POINT_FOLLOW, "attach_hitloc", hVictim:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(laserFx, 9, hOrigin, PATTACH_POINT_FOLLOW, originAttach, hOrigin:GetAbsOrigin(), true)
	ParticleManager:ReleaseParticleIndex(laserFx)

	hVictim:AddNewModifier(caster, self, "modifier_tinker_horde_laser", {duration = duration_creep * (1 - hVictim:GetStatusResistance())})
	EmitSoundOn("Hero_Tinker.LaserImpact", hVictim)
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_tinker_horde_laser = class({})

function modifier_tinker_horde_laser:IsHidden()		return false end
function modifier_tinker_horde_laser:IsPurgable()	return true end

--------------------------------------------------------------------------------

function modifier_tinker_horde_laser:OnCreated( kv )
	self.miss_rate = self:GetAbility():GetSpecialValueFor("miss_rate")
end

--------------------------------------------------------------------------------

function modifier_tinker_horde_laser:DeclareFunctions()
	return {MODIFIER_PROPERTY_MISS_PERCENTAGE}
end

--------------------------------------------------------------------------------

function modifier_tinker_horde_laser:GetModifierMiss_Percentage()
	return self.miss_rate
end
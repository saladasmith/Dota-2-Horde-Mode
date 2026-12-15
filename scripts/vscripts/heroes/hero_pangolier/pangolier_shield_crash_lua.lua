----------------------------------------------------------------------------
--------------------------------- SHIELD CRASH -----------------------------
--- Taken from Dota IMBA, used with respect to their Apache 2.0 Licence. ---
--------------------- Mostly vanillafied + Fixed bugs ----------------------
----------------------------------------------------------------------------

pangolier_shield_crash_lua = pangolier_shield_crash_lua or class({})

--------------------------------------------------------------------------------

LinkLuaModifier("modifier_shield_crash_buff_lua", "heroes/hero_pangolier/pangolier_shield_crash_lua", LUA_MODIFIER_MOTION_NONE) -- Damage reduction
LinkLuaModifier("modifier_shield_crash_jump_lua", "heroes/hero_pangolier/pangolier_shield_crash_lua", LUA_MODIFIER_MOTION_BOTH) -- movement

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:Precache( context )
	PrecacheResource("soundfile", "soundevents/game_sounds_heroes/game_sounds_pangolier.vsndevts", context)
	PrecacheResource("soundfile", "soundevents/voscripts/game_sounds_vo_pangolin.vsndevts", context)
	PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_tailthump_cast.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_swashbuckler.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_tailthump.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_tailthump_buff.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_tailthump_buff_egg.vpcf", context )
	PrecacheResource("particle", "particles/units/heroes/hero_pangolier/pangolier_tailthump_buff_streaks.vpcf", context )
end

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:GetCooldown(level)
	local hCaster = self:GetCaster()
	local hGyroshell = hCaster:FindAbilityByName("pangolier_gyroshell")

	if hCaster:HasModifier("modifier_pangolier_gyroshell") and hGyroshell then
		return hGyroshell:GetSpecialValueFor("shield_crash_cooldown")
	end

	return self.BaseClass.GetCooldown(self, level)
end

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:GetManaCost(iLevel)
	local hCaster = self:GetCaster()

	if self:GetSpecialValueFor("can_double_jump") > 0 and hCaster:HasModifier("modifier_shield_crash_jump_lua") and hCaster:GetModifierStackCount("modifier_shield_crash_jump_lua", hCaster) == 0 then
		return 0
	end

	return self.BaseClass.GetManaCost(self, iLevel)
end

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:OnSpellStart()
	local hCaster = self:GetCaster()
	local bCanDoubleJump = self:GetSpecialValueFor("can_double_jump") > 0
	local hJumpModifier = hCaster:FindModifierByName("modifier_shield_crash_jump_lua")

	if bCanDoubleJump then
		if hJumpModifier and hJumpModifier:GetStackCount() == 0 then
			hJumpModifier:SetStackCount(-1)
			hJumpModifier.nFirstJumpDuration = hJumpModifier:GetElapsedTime()
			self:DoubleJump()
			self:UseResources(false, false, false, true)
		else
			self:Jump()
			self:EndCooldown()
		end
	else
		self:Jump()
	end
	
	hCaster:FadeGesture(ACT_DOTA_CAST_ABILITY_2)
	hCaster:StartGesture(ACT_DOTA_CAST_ABILITY_2)
end

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:Jump()
	local hCaster = self:GetCaster()
	local gyroshell_ability = hCaster:FindAbilityByName("pangolier_gyroshell")

	local jump_duration = self:GetSpecialValueFor("jump_duration")
	local jump_duration_gyroshell = self:GetSpecialValueFor("jump_duration_gyroshell")
	local jump_height = self:GetSpecialValueFor("jump_height")
	local jump_height_gyroshell = self:GetSpecialValueFor("jump_height_gyroshell")
	local jump_horizontal_distance = self:GetSpecialValueFor("jump_horizontal_distance")

	if not hCaster:GetName() == "npc_dota_thinker" then
		local dust = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthump_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
	end

	hCaster:EmitSound("Hero_Pangolier.TailThump.Cast")
	
	local hJumpModifier = hCaster:AddNewModifier(hCaster, self, "modifier_shield_crash_jump_lua", {})

	if hJumpModifier then
		hJumpModifier.dust_particle = dust

		if self:IsStolen() then --Avoid errors because gyroshell isn't associated to Shield Crash when stolen
			hJumpModifier.target_point = hCaster:GetAbsOrigin() + hCaster:GetForwardVector():Normalized() * jump_horizontal_distance
			hJumpModifier.jump_height = jump_height
			hJumpModifier.jump_duration = jump_duration
		else

			local gyroshell_horizontal_distance
			if gyroshell_ability then
				gyroshell_horizontal_distance = jump_duration_gyroshell * gyroshell_ability:GetSpecialValueFor("forward_move_speed")
			end

			--if Pangolier is rolling, the jump will be longer
			if hCaster:HasModifier("modifier_pangolier_gyroshell") then
				hJumpModifier.target_point = hCaster:GetAbsOrigin() + hCaster:GetForwardVector():Normalized() * gyroshell_horizontal_distance
				hJumpModifier.jump_height = jump_height_gyroshell
				hJumpModifier.jump_duration = jump_duration_gyroshell
				self.final_duration = jump_duration_gyroshell
			else --shorter jump
				hJumpModifier.target_point = hCaster:GetAbsOrigin() + hCaster:GetForwardVector():Normalized() * jump_horizontal_distance
				hJumpModifier.jump_height = jump_height
				hJumpModifier.jump_duration = jump_duration
				self.final_duration = jump_duration
			end
		end
	end

	if hCaster:HasScepter() then
		self:Swashbuckle()
	end
end

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:DoubleJump()
	local hCaster = self:GetCaster()
	local hJumpModifier = hCaster:AddNewModifier(hCaster, self, "modifier_shield_crash_jump_lua", {})
	
	local jump_duration = self:GetSpecialValueFor("jump_duration")
	local jump_duration_gyroshell = self:GetSpecialValueFor("jump_duration_gyroshell")
	local jump_height = self:GetSpecialValueFor("jump_height")
	local jump_height_gyroshell = self:GetSpecialValueFor("jump_height_gyroshell")
	local jump_horizontal_distance = self:GetSpecialValueFor("jump_horizontal_distance")

	if hJumpModifier then
		if self:IsStolen() then --Avoid errors because gyroshell isn't associated to Shield Crash when stolen
			hJumpModifier.target_point = hCaster:GetAbsOrigin() + hCaster:GetForwardVector():Normalized() * jump_horizontal_distance
			hJumpModifier.jump_height = jump_height
			hJumpModifier.jump_duration = jump_duration
		else

			local gyroshell_horizontal_distance
			if gyroshell_ability then
				gyroshell_horizontal_distance = jump_duration_gyroshell * gyroshell_ability:GetSpecialValueFor("forward_move_speed")
			end

			--if Pangolier is rolling, the jump will be longer
			if hCaster:HasModifier("modifier_pangolier_gyroshell") then
				hJumpModifier.target_point = hCaster:GetAbsOrigin() + hCaster:GetForwardVector():Normalized() * gyroshell_horizontal_distance
				hJumpModifier.jump_height = jump_height_gyroshell
				hJumpModifier.jump_duration = jump_duration_gyroshell
				self.final_duration = jump_duration_gyroshell
			else --shorter jump
				hJumpModifier.target_point = hCaster:GetAbsOrigin() + hCaster:GetForwardVector():Normalized() * jump_horizontal_distance
				hJumpModifier.jump_height = jump_height
				hJumpModifier.jump_duration = jump_duration
				self.final_duration = jump_duration
			end
		end
	end

	hCaster:EmitSound("Hero_Pangolier.TailThump.Cast")
end

--------------------------------------------------------------------------------

function pangolier_shield_crash_lua:Swashbuckle()
	local hCaster = self:GetCaster()
	local hSwashbuckle = hCaster:FindAbilityByName("pangolier_swashbuckle")

	if not hSwashbuckle or not hSwashbuckle:IsTrained() then return end

	local vOrigin = hCaster:GetOrigin()
	local nRadius = hSwashbuckle:GetSpecialValueFor("end_radius") or hSwashbuckle:GetSpecialValueFor("start_radius")
	local nRange = hSwashbuckle:GetSpecialValueFor("range")
	
	local tDamageTable = {
		attacker = hCaster,
		victim = nil,
		damage = hSwashbuckle:GetSpecialValueFor("damage"),
		damage_type = DAMAGE_TYPE_PHYSICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		ability = hSwashbuckle
	}
	
	for pulses = 0, 1 do
		Timers:CreateTimer(0.1 * pulses, function()
			-- No, you can't stack 8 hits on someone in one cast
			local tEnemiesHit = {}
		
			for slash = 1, 4 do
				local vDirection = RotatePosition(Vector(0, 0, 0), QAngle(0, 90 * slash, 0), hCaster:GetForwardVector())
				local hEnemies = FindUnitsInLine(hCaster:GetTeam(), vOrigin, vOrigin + (vDirection * nRange), nil, nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE)

				for _, hEnemy in pairs(hEnemies) do
					if not tEnemiesHit[hEnemy] then
						tEnemiesHit[hEnemy] = true
						hCaster:PerformAttack(enemy, true, true, true, true, false, true, true)
						tDamageTable.victim = hEnemy
						ApplyDamage(tDamageTable)

						--EmitSoundOn("Hero_Pangolier.Swashbuckle.Damage", hEnemy)
						hEnemy:EmitSound("Hero_Pangolier.Swashbuckle.Damage")
					end
				end

				hCaster:EmitSound("Hero_Pangolier.Swashbuckle")
				local nSlashFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_swashbuckler.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
				ParticleManager:SetParticleControl(nSlashFX, 1, vDirection)

				Timers:CreateTimer(0.5, function ()
					ParticleManager:DestroyParticle(nSlashFX, false)
					ParticleManager:ReleaseParticleIndex(nSlashFX)
				end)
			end
		end)
	end
end

--------------------------------------------------------------------------------

modifier_shield_crash_jump_lua = class({})

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:OnCreated()
	local hAbility = self:GetAbility()

	self.buff_modifier = "modifier_shield_crash_buff_lua"
	self.gyroshell = "modifier_pangolier_gyroshell" --Vanilla

	-- Ability specials
	self.radius = hAbility:GetSpecialValueFor("radius")
	self.unit_stacks = hAbility:GetSpecialValueFor("unit_stacks")
	self.damage = hAbility:GetSpecialValueFor("damage")
	self.jump_duration = hAbility:GetSpecialValueFor("jump_duration")

	if IsServer() then
		self.distance	= hAbility:GetSpecialValueFor("jump_horizontal_distance")
		self.direction	= self:GetCaster():GetForwardVector()
		self.duration	= hAbility:GetSpecialValueFor("jump_duration")
		if self:GetParent():HasModifier("modifier_pangolier_gyroshell") then
			self.duration = hAbility:GetSpecialValueFor("jump_duration_gyroshell")
		end
		self.height		= hAbility:GetSpecialValueFor("jump_height")
		
		if self:GetParent():IsRooted() then
			self.height		= 1
		end
		
		-- Velocity = Displacement/Time
		self.velocity		= self.direction * self.distance / self.duration

		self.vertical_velocity		= 4 * self.height / self.duration
		self.vertical_acceleration	= -(8 * self.height) / (self.duration * self.duration)
		
		self:GetParent():RemoveHorizontalMotionController(self)
		
		if self:ApplyVerticalMotionController() == false then 
			self:Destroy()
		end
		
		-- Do NOT continue with motion controllers if rooted; trying to be finnicky with this will cause crashes
		if self:GetParent():IsRooted() then return end
		
		if not self:GetParent():HasModifier("modifier_pangolier_gyroshell") and self:ApplyHorizontalMotionController() == false then 
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:OnRefresh()
	if IsClient() then return end

	local hAbility = self:GetAbility()
		
	-- Velocity = Displacement/Time
	self.velocity = self.direction * self.distance / self.duration

	self.vertical_velocity		= 4 * self.height / self.duration
	self.vertical_acceleration	= -(8 * self.height) / (self.duration * self.duration)
end

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:OnDestroy()
	if not IsServer() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	
	hParent:RemoveHorizontalMotionController(self)
	hParent:RemoveVerticalMotionController(self)

	local nBarrierMultiplier = 1

	local hEnemies = FindUnitsInRadius(hParent:GetTeam(), hParent:GetAbsOrigin(), nil, self.radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)

	local tDamageTable = {
		attacker = hParent,
		victim = nil,
		damage = self.damage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
		ability = hAbility
	}

	if hAbility and hAbility:GetSpecialValueFor("can_double_jump") > 0 then
		local nMinDuration = self.jump_duration
		local nMaxDuration = self.jump_duration * 2
		local nMinDamagePct = hAbility:GetSpecialValueFor("min_damage_increase_pct") / 100
		local nMaxDamagePct = hAbility:GetSpecialValueFor("max_damage_increase_pct") / 100
		local nMaxShieldIncrease = hAbility:GetSpecialValueFor("max_barrier_increase_pct_tooltip")
		local nElapsedTime = math.min(nMinDuration, self:GetElapsedTime())
		
		if self.nFirstJumpDuration then
			nElapsedTime = nElapsedTime + math.min(nMinDuration, self.nFirstJumpDuration)
		end

		local nMultiplierPct = math.max(0, nElapsedTime - nMinDuration) / nMinDuration

		tDamageTable.damage = tDamageTable.damage + (tDamageTable.damage * ((nMultiplierPct * (nMaxDamagePct - nMinDamagePct)) + nMinDamagePct))
		nBarrierMultiplier = nBarrierMultiplier + (nMultiplierPct * nMaxShieldIncrease) / 100
		if hAbility:GetCooldownTimeRemaining() < 1 then
			hAbility:UseResources(false, false, false, true)
		end
	end

	for _, hEnemy in pairs(hEnemies) do
		tDamageTable.victim = hEnemy
		ApplyDamage(tDamageTable)
	end

	if #hEnemies > 0 and hAbility and not hAbility:IsNull() then
		hParent:AddNewModifier(hParent, hAbility, "modifier_shield_crash_buff_lua", {duration = hAbility:GetSpecialValueFor("duration"), count = #hEnemies, multiplier = nBarrierMultiplier})
	end

	local nSmashFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthump.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(nSmashFX, 0, hParent:GetAbsOrigin() + Vector(0,0,100))
	ParticleManager:ReleaseParticleIndex(nSmashFX)
	hParent:EmitSound("Hero_Pangolier.TailThump")

	if self.dust_particle then
		ParticleManager:DestroyParticle(self.dust_particle, false)
		ParticleManager:ReleaseParticleIndex(self.dust_particle)
	end
end

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:CheckState()
	return {
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	}
end

function modifier_shield_crash_jump_lua:DeclareFunctions()

end

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:UpdateHorizontalMotion(me, dt)
	me:SetOrigin( me:GetOrigin() + self.velocity * dt )
end

--------------------------------------------------------------------------------

-- This typically gets called if the caster uses a position breaking tool (ex. Blink Dagger) while in mid-motion
function modifier_shield_crash_jump_lua:OnHorizontalMotionInterrupted()
	self:Destroy()
end

--------------------------------------------------------------------------------

-- This typically gets called if the caster uses a position breaking tool (ex. Earth Spike) while in mid-motion
function modifier_shield_crash_jump_lua:OnVerticalMotionInterrupted()
	self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_shield_crash_jump_lua:UpdateVerticalMotion(me, dt)
	me:SetOrigin( me:GetOrigin() + Vector(0, 0, self.vertical_velocity) * dt )
	
	if GetGroundHeight(self:GetParent():GetAbsOrigin(), nil) > self:GetParent():GetAbsOrigin().z then
		self:Destroy()
	else
		self.vertical_velocity = self.vertical_velocity + (self.vertical_acceleration * dt)
	end
end

--------------------------------------------------------------------------------

modifier_shield_crash_buff_lua = modifier_shield_crash_buff_lua or class ({})

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:IsPurgable() return false end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:OnCreated(kv)
	if IsClient() then return end

	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nShieldValue = (kv.count * hAbility:GetSpecialValueFor("hero_shield") * kv.multiplier)
	self.nMaxShield = self.nShieldValue
	
	self:SetHasCustomTransmitterData(true)

	hParent:EmitSound("Hero_Pangolier.TailThump.Shield")

	local nBuffFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthump_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nBuffFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0,0,0), false)
	self:AddParticle(nBuffFX, false, false, -1, true, false)

	local nEggFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthump_buff_egg.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nEggFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0,0,0), false)
	self:AddParticle(nEggFX, false, false, -1, true, false)

	local nStreaksFX = ParticleManager:CreateParticle("particles/units/heroes/hero_pangolier/pangolier_tailthump_buff_streaks.vpcf", PATTACH_ABSORIGIN_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(nStreaksFX, 1, hParent, PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0,0,0), false)
	self:AddParticle(nStreaksFX, false, false, -1, true, false)
end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:OnRefresh(kv)
	if IsClient() then return end
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	local nAddedShield = (kv.count * hAbility:GetSpecialValueFor("hero_shield") * kv.multiplier)

	self.nShieldValue = self.nShieldValue + nAddedShield
	self.nMaxShield = self.nMaxShield + nAddedShield

	hParent:EmitSound("Hero_Pangolier.TailThump.Shield")

	self:SendBuffRefreshToClients()
end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:AddCustomTransmitterData()
	return {
		nShieldValue = self.nShieldValue,
		nMaxShield = self.nMaxShield
	}
end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:HandleCustomTransmitterData(data)
	self.nShieldValue = data.nShieldValue
	self.nMaxShield = data.nMaxShield
end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:OnTooltip()
	return self.nShieldValue
end

--------------------------------------------------------------------------------

function modifier_shield_crash_buff_lua:GetModifierIncomingDamageConstant(event)
	if IsServer() then		
		local nDamage = event.damage
		local nReduction = -self.nShieldValue

		self.nShieldValue = math.max(0, self.nShieldValue - nDamage)

		if self.nShieldValue <= 0 then
			self:Destroy()
		end

		self:SendBuffRefreshToClients()

		return nReduction
	else
		return event.report_max and self.nMaxShield or self.nShieldValue
	end
end
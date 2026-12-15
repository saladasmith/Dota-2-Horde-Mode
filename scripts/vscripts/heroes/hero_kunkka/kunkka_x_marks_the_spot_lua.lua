kunkka_x_marks_the_spot_lua = class({})
LinkLuaModifier("modifier_x_marks_the_spot_lua", "heroes/hero_kunkka/kunkka_x_marks_the_spot_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_x_marks_the_spot_lua_return", "heroes/hero_kunkka/kunkka_x_marks_the_spot_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kunkka_horde_hightide", "heroes/hero_kunkka/kunkka_x_marks_the_spot_lua", LUA_MODIFIER_MOTION_NONE)

function kunkka_x_marks_the_spot_lua:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_kunkka/kunkka_spell_x_spot.vpcf", context )
end

function kunkka_x_marks_the_spot_lua:GetAbilityTextureName()
	return "kunkka_x_marks_the_spot"
end

function kunkka_x_marks_the_spot_lua:Spawn()
	if IsClient() then return end
	local hCaster = self:GetCaster()

	if hCaster:HasAbility("kunkka_tidebringer") and not hCaster:IsIllusion() and hCaster:IsRealHero() and hCaster:GetName() == "npc_dota_hero_kunkka" then
		hCaster:AddNewModifier(hCaster, self, "modifier_kunkka_horde_hightide", {})
	end
end

function kunkka_x_marks_the_spot_lua:OnSpellStart()
	if IsServer() then
		local caster = self:GetCaster()
		local target = self:GetCursorTarget()
		local duration = self:GetSpecialValueFor("duration") * (1 - target:GetStatusResistance())
		local sec_duration = self:GetSpecialValueFor("sec_duration") * (1 - target:GetStatusResistance())
		local talent_hits = false

			local radius = self:GetSpecialValueFor("mark_radius")
			-- Finds affected enemies
			local enemies = FindUnitsInRadius(caster:GetTeam(), target:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
			for _,enemy in pairs(enemies) do
				if enemy ~= target then
					talent_hits = true
					enemy:AddNewModifier(caster, self, "modifier_x_marks_the_spot_lua", {duration = duration, sec_duration = sec_duration})
					self:CreateVisibilityNode(enemy:GetAbsOrigin(), 300, 8)
				end
			end

		if caster:GetTeam() == target:GetTeam() then
			duration = self:GetSpecialValueFor("allied_duration")
			sec_duration = 0
		end
		self:CreateVisibilityNode(target:GetAbsOrigin(), 300, 8)
		if target:TriggerSpellAbsorb(self) then
			if talent_hits then caster:AddNewModifier(caster, self, "modifier_x_marks_the_spot_lua_return", {duration = duration}) end
			return nil
		end
		caster:AddNewModifier(caster, self, "modifier_x_marks_the_spot_lua_return", {duration = duration})
		target:AddNewModifier(caster, self, "modifier_x_marks_the_spot_lua", {duration = duration, sec_duration = sec_duration})
	end
end

function kunkka_x_marks_the_spot_lua:GetAOERadius()
	return self:GetSpecialValueFor("mark_radius")
end

function kunkka_x_marks_the_spot_lua:OnUpgrade()
	local ability_handle = self:GetCaster():FindAbilityByName("kunkka_return_lua")
	self.positions = self.positions or {}

	if ability_handle then
		-- Upgrades Return to level 1 and make it inactive, if it hasn't already
		if ability_handle:GetLevel() < 1 then
			ability_handle:SetLevel(1)
			ability_handle:SetActivated(false)
		end
	end
end

function kunkka_x_marks_the_spot_lua:GetAssociatedSecondaryAbilities()
	return "kunkka_return_lua"
end

function kunkka_x_marks_the_spot_lua:IsHiddenWhenStolen()
	return false
end

modifier_x_marks_the_spot_lua = class({})


function modifier_x_marks_the_spot_lua:IsPurgable() 	return false end
function modifier_x_marks_the_spot_lua:RemoveOnDeath() 	return true end
function modifier_x_marks_the_spot_lua:IsDebuff() 		return self:GetCaster():GetTeamNumber() ~= self:GetParent():GetTeamNumber() end

function modifier_x_marks_the_spot_lua:OnCreated( params )
	local parent = self:GetParent()
	local caster = self:GetCaster()
	local ability = self:GetAbility()
	self.nMoveSpeed = ability:GetSpecialValueFor("ally_ms")

	if parent:GetTeamNumber() ~= caster:GetTeamNumber() then
		self.nMoveSpeed = -self.nMoveSpeed
	end

	if IsServer() then
		self.position = parent:GetAbsOrigin()
		self.sec_duration = params.sec_duration

		-- Positions for Aghanims Boat
		self.position_id = params.position_id or 0
		if self.position_id == 0 then
			table.insert(ability.positions , self.position)
			self.position_id = #ability.positions
		end

		EmitSoundOn("Ability.XMarksTheSpot.Target", caster)
		EmitSoundOn("Ability.XMark.Target_Movement", parent)

		self.x_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_kunkka/kunkka_spell_x_spot.vpcf", PATTACH_CUSTOMORIGIN, caster)
		ParticleManager:SetParticleControlEnt(self.x_pfx, 0, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(self.x_pfx, 1, parent, PATTACH_ABSORIGIN_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	end
end

function modifier_x_marks_the_spot_lua:OnDestroy( params )
	if IsClient() then return end
	local caster = self:GetCaster()
	local parent = self:GetParent()
	local ability = self:GetAbility()
	local position = self.position
	local duration = self.sec_duration or 0

	parent:StopSound("Ability.XMark.Target_Movement")
	self.sec_duration = 0

	EmitSoundOn("Ability.XMarksTheSpot.Return", parent)

	if self.x_pfx then
		ParticleManager:DestroyParticle(self.x_pfx, false)
		ParticleManager:ReleaseParticleIndex(self.x_pfx)
	end


	if (math.random(1,5) < 2) and (caster:GetName() == "npc_dota_hero_kunkka") then
		caster:EmitSound("kunkka_kunk_ability_xmark_0"..math.random(1,5))
	end

	if parent:IsAlive() and not ( parent:IsMagicImmune() or parent:IsInvulnerable() ) then
		FindClearSpaceForUnit(parent, self.position, true)
		ability.positions[self.position_id] = nil
	end


	if ability:GetSpecialValueFor("rum_allies_radius") > 0 then
		local nDuration = ability:GetSpecialValueFor("buff_duration")
		local hAllies = FindUnitsInRadius(caster:GetTeamNumber(), parent:GetAbsOrigin(), nil, ability:GetSpecialValueFor("rum_allies_radius"), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, 0, false)

		for _, hAlly in pairs(hAllies) do
			hAlly:AddNewModifier(caster, ability, "modifier_kunkka_ghost_ship_damage_absorb", {duration = nDuration})	
		end
	end
end

function modifier_x_marks_the_spot_lua:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE}
end

function modifier_x_marks_the_spot_lua:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end

function modifier_x_marks_the_spot_lua:GetTexture()
	return "kunkka_x_marks_the_spot"
end


modifier_x_marks_the_spot_lua_return = class({})

function modifier_x_marks_the_spot_lua_return:IsHidden()
	return true
end

function modifier_x_marks_the_spot_lua_return:GetTexture()
	return "kunkka_x_marks_the_spot"
end

function modifier_x_marks_the_spot_lua_return:IsPurgable()
	return false
end

function modifier_x_marks_the_spot_lua_return:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_x_marks_the_spot_lua_return:OnCreated( params )
	if IsServer() then
		local ability_handle = self:GetCaster():FindAbilityByName("kunkka_return_lua")
		if ability_handle then
			ability_handle:SetActivated(true)
			self:GetCaster():SwapAbilities("kunkka_x_marks_the_spot_lua", "kunkka_return_lua", false, true)
		end
	end
end

function modifier_x_marks_the_spot_lua_return:OnDestroy( params )
	if IsServer() then
		local caster = self:GetCaster()
		local ability = self:GetAbility()

		if not caster:HasModifier("modifier_x_marks_the_spot_lua_return") and caster:HasAbility("kunkka_return_lua") then
			caster:FindAbilityByName("kunkka_return_lua"):SetActivated(false)
			caster:SwapAbilities("kunkka_x_marks_the_spot_lua", "kunkka_return_lua", true, false)
		end
	end
end


-------------------------------------------
--			   RETURN
-------------------------------------------

kunkka_return_lua = class({})

function kunkka_return_lua:GetAbilityTextureName()
	return "kunkka_return"
end

function kunkka_return_lua:IsNetherWardStealable() return false end

function kunkka_return_lua:OnSpellStart()
	if IsServer() then
		local caster = self:GetCaster()
		local targets = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS + DOTA_UNIT_TARGET_FLAG_DEAD + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 0, false)
		for _,target in pairs(targets) do
			if target:HasModifier("modifier_x_marks_the_spot_lua") then
				local modifiers = target:FindAllModifiersByName("modifier_x_marks_the_spot_lua")
				for _, modifier in pairs( modifiers ) do
					if (( modifier:GetCaster() == self:GetCaster() ) and ( (modifier.sec_duration > 0) or (modifier:IsDebuff() == false))) then
						modifier:Destroy()
					end
				end
			end
		end
		for _, modifier in pairs( caster:FindAllModifiersByName("modifier_x_marks_the_spot_lua_return") ) do
			if modifier and not modifier:IsNull() then
				modifier:Destroy()
			end
		end
	end
end

function kunkka_return_lua:IsHiddenWhenStolen()
	return true
end

function kunkka_return_lua:IsStealable()
	return false
end

function kunkka_return_lua:GetAssociatedPrimaryAbilities()
	return "kunkka_x_marks_the_spot_lua"
end

--------------------------------------------------------------------------------

modifier_kunkka_horde_hightide = class({})

--------------------------------------------------------------------------------

function modifier_kunkka_horde_hightide:IsHidden()		return true end
function modifier_kunkka_horde_hightide:IsPurgable()	return false end
function modifier_kunkka_horde_hightide:IsPermanent()	return true end
function modifier_kunkka_horde_hightide:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------

function modifier_kunkka_horde_hightide:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

--------------------------------------------------------------------------------

function modifier_kunkka_horde_hightide:OnTakeDamage(event)
	if IsClient() or not event.inflictor or event.inflictor:GetName() ~= "kunkka_tidebringer" then return end
	local hAbility = event.inflictor

	if hAbility:GetSpecialValueFor("cooldown_reduction_per_hero_hit") > 0 and event.unit:IsConsideredHero() then
		Timers:CreateTimer(0.01, function()
			local nCD = hAbility:GetCooldownTimeRemaining()
			
			hAbility:EndCooldown()
			hAbility:StartCooldown(math.max(0, nCD - hAbility:GetSpecialValueFor("cooldown_reduction_per_hero_hit")))
		end)
	end
end
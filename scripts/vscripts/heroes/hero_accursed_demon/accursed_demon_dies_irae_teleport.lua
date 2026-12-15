LinkLuaModifier("modifier_accursed_demon_dies_irae_teleporting", 	"heroes/hero_accursed_demon/accursed_demon_dies_irae_teleport.lua", LUA_MODIFIER_MOTION_BOTH)

--------------------------------------------------------------------------------

accursed_demon_dies_irae_teleport = class({})

--------------------------------------------------------------------------------

function accursed_demon_dies_irae_teleport:GetAssociatedPrimaryAbilities()
	return "accursed_demon_dies_irae"
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae_teleport:IsStealable()
	return false
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae_teleport:IsHiddenWhenStolen()
	return true
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae_teleport:OnSpellStart()
	local hCaster = self:GetCaster()
	local bTalent = hCaster:HasTalent("special_bonus_unique_accursed_demon_dies_irae_illusion")
	local hTeleportModifier = hCaster:FindModifierByName("modifier_accursed_demon_dies_irae")
	local hPrimaryAbility = hCaster:FindAbilityByName("accursed_demon_dies_irae")

	if hTeleportModifier == nil or hPrimaryAbility == nil then
		return
	end

	EmitSoundOnLocationWithCaster(hCaster:GetAbsOrigin(), "AccursedDemon.DiesIraePortalTeleportOut", hCaster)

	if bTalent then
		self:SpawnIllusion(hCaster:GetAbsOrigin())
	end

	local hThinker = EntIndexToHScript(hTeleportModifier.nThinkerID)

	hCaster:FaceTowards(hThinker:GetAbsOrigin())

	hThinker:FindModifierByName("modifier_accursed_demon_dies_irae_thinker"):Destroy()

	hCaster:AddNewModifier(hCaster, self, "modifier_accursed_demon_dies_irae_teleporting", {duration = 1}).vPosition = hTeleportModifier.vPosition

	hTeleportModifier.bManualDestruction = true
	hTeleportModifier:Destroy()

	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_disappear.vpcf", PATTACH_ABSORIGIN, hCaster))
end

--------------------------------------------------------------------------------

function accursed_demon_dies_irae_teleport:SpawnIllusion(vPosition)
	local hCaster = self:GetCaster()
	local hTalent = hCaster:FindAbilityByName("special_bonus_unique_accursed_demon_dies_irae_illusion")
	local nDealt = hTalent:GetSpecialValueFor("value_dealt")
	local nTaken = hTalent:GetSpecialValueFor("value_taken")
	local flDuration = hTalent:GetSpecialValueFor("value")

	local hParams = {
		outgoing_damage = nDealt - 100,
		incoming_damage = nTaken - 100,
		bounty_base = 0,
        bounty_growth = 0,
        outgoing_damage_structure = nDealt - 100,
        outgoing_damage_roshan = nDealt - 100,
        duration = flDuration
	}

	local hIllusion = CreateIllusions(hCaster, hCaster, hParams, 1, 0, false, true)[1]
	hIllusion:SetOrigin(vPosition)

	--Wearable:Wear(hIllusion, 21397, nil)
	
	ExecuteOrderFromTable({
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		UnitIndex = hIllusion:entindex(),
		Position = vPosition
	})

	--[[Timers:CreateTimer(flDuration - 0.1, function()
		for _, sCurrentSlot in pairs(vCustomHeroes[hCaster:GetUnitName()]["slots"]) do
			Wearable:TakeOffSlot(hIllusion, sCurrentSlot)
		end
	end)]] -- internal/events/spawn
end

--------------------------------------------------------------------------------

modifier_accursed_demon_dies_irae_teleporting = modifier_accursed_demon_dies_irae_teleporting or class({})

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:IsPurgable() 		return false end
function modifier_accursed_demon_dies_irae_teleporting:IsPurgeException() 	return false end
function modifier_accursed_demon_dies_irae_teleporting:RemoveOnDeath()		return true end
function modifier_accursed_demon_dies_irae_teleporting:IsHidden()			return true end
function modifier_accursed_demon_dies_irae_teleporting:GetAttributes()		return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:OnCreated(kv)
	if IsServer() then
		local hCaster = self:GetCaster()
		local hAbility = self:GetAbility()
		self.nRadius = hAbility:GetSpecialValueFor("radius")
		self.nTicks = 1


		if not self:ApplyVerticalMotionController() or not self:ApplyHorizontalMotionController() then
			self:Destroy()
			return
		end

		for _, sCurrentSlot in pairs(vCustomHeroes[hCaster:GetUnitName()]["slots"]) do
			Wearable:TakeOffSlot(hCaster, sCurrentSlot)
		end

		hCaster:AddNoDraw()
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:OnDestroy()
	if IsServer() then
		local hAbility = self:GetAbility()
		local hCaster = self:GetCaster()
		local hEnemies = FindUnitsInRadius(hCaster:GetTeamNumber(), hCaster:GetAbsOrigin(), nil, self.nRadius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false)

		hCaster:SwapAbilities(hAbility:GetAssociatedPrimaryAbilities(), hAbility:GetAbilityName(), true, false)

		for _, hEnemy in pairs(hEnemies) do
			hCaster:PerformAttack(hEnemy, false, true, true, false, false, false, false)
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_teleport_slash.vpcf", PATTACH_OVERHEAD_FOLLOW, hEnemy))
		end

		Timers:CreateTimer(0.1, function()
			ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_impact.vpcf", PATTACH_ABSORIGIN, hCaster))
		end)
	end
end
--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:OnHorizontalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:OnVerticalMotionInterrupted()
	if IsServer() then
		self:Destroy()
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:UpdateHorizontalMotion(hParent,  dt )
	if IsServer() then
		hParent:SetAbsOrigin(self.vPosition + self:GetParent():GetForwardVector() * self.nTicks * 25)

		if self.nTicks > 3 and not self.bRemovedNoDraw then
			self.bRemovedNoDraw = true

			local hCaster = self:GetCaster()
			local nID = hCaster:GetPlayerOwnerID()
			local sName = hCaster:GetUnitName()
			local vSlots = vCustomHeroes[sName]["slots"]

			Battlepass:EquipArmoryItem({id = vCustomHeroes[sName]["fullset"], playerid = nID, rewardname = vCustomHeroes[sName]["fullname"], slots = vSlots, abilityname = "", style = 0, slot = "bundle"})
		    if vCustomHeroes[sName]["weapon"] then
		        Battlepass:EquipArmoryItem({id = vCustomHeroes[sName]["weapon"], playerid = nID, rewardname = "", slots = vSlots, abilityname = "", style = 0, slot = "weapon"})
		    end

		    hCaster:RemoveNoDraw()

		    ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/accursed_demon/accursed_demon_dies_irae_appear.vpcf", PATTACH_ABSORIGIN, hParent))

		    EmitSoundOnLocationWithCaster(hParent:GetAbsOrigin(), "AccursedDemon.DiesIraePortalTeleportIn", hParent)
		    EmitSoundOn("AccursedDemon.DiesIraePortalTeleportSlash", hParent)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_accursed_demon_dies_irae_teleporting:UpdateVerticalMotion(hParent, dt)
	if IsServer() then
		if self.nTicks > 1 and self.nTicks < 4 then
			self.nTicks = self.nTicks + 1
			return
		end

		

		local vPos = hParent:GetAbsOrigin()
		local nHeight = GetGroundHeight(vPos, hParent)
		local nCurrentHeight = nHeight + 200 - self.nTicks * 20
		

		hParent:SetAbsOrigin(self.vPosition + Vector(0, 0, nCurrentHeight))

		if math.abs(nCurrentHeight - nHeight) <= 1 then
			hParent:InterruptMotionControllers(true)
		end

		self.nTicks = self.nTicks + 1
	end
end
LinkLuaModifier("modifier_dark_seer_horde_normal_punch", 	"heroes/hero_dark_seer/dark_seer_horde_normal_punch.lua", LUA_MODIFIER_MOTION_NONE)
-------------------------------------------------------------------------------------------------------------------------

dark_seer_horde_normal_punch = class({})

--------------------------------------------------------------------------------

function dark_seer_horde_normal_punch:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_dark_seer/dark_seer_normal_punch_glove.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_dark_seer/dark_seer_attack_normal_punch.vpcf", context )
end

--------------------------------------------------------------------------------

function dark_seer_horde_normal_punch:Spawn()
	if IsServer() then
		self:SetLevel(1)
	end
end

--------------------------------------------------------------------------------

function dark_seer_horde_normal_punch:GetCastRange(vLocation, hTarget)
	return self:GetCaster():Script_GetAttackRange()
end

-------------------------------------------------------------------------------------------------------------------------

function dark_seer_horde_normal_punch:GetIntrinsicModifierName()
    return "modifier_dark_seer_horde_normal_punch"
end

--------------------------------------------------------------------------------

modifier_dark_seer_horde_normal_punch = modifier_dark_seer_horde_normal_punch or class({})

function modifier_dark_seer_horde_normal_punch:IsHidden()			return true end
function modifier_dark_seer_horde_normal_punch:IsPurgable() 		return false end
function modifier_dark_seer_horde_normal_punch:GetAttributes()		return MODIFIER_ATTRIBUTE_PERMANENT end
--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.flRecentDuration = hAbility:GetSpecialValueFor("recent_duration")
	self.flMaxStun = hAbility:GetSpecialValueFor("max_stun")
	self.nMaxDamage = hAbility:GetSpecialValueFor("max_damage")
	self.nMaxDistance = hAbility:GetSpecialValueFor("max_distance")
	self.nKnockbackDistance = hAbility:GetSpecialValueFor("knockback_distance")
	self.flIllusionDuration = hAbility:GetSpecialValueFor("illusion_duration")
	self.flCreationDelay = hAbility:GetSpecialValueFor("normal_punch_illusion_delay")

	if IsServer() then
		self:InitValues()
		self:StartIntervalThink(0.1)
	end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:InitValues()
	local vOrigin = self:GetParent():GetAbsOrigin()
	self.bEnabled = false
	self.nCurrentDistance = 0
	self.vPositions = {}
	self.nDistSlots = self.flRecentDuration / 0.1	

	for i = 1, self.nDistSlots + 1 do
		table.insert(self.vPositions, vOrigin)
	end

	self.hDamageTable = {
		victim = nil,
		attacker = self:GetParent(),
		damage = 0,
		damage_type = self:GetAbility():GetAbilityDamageType(),
		ability = self:GetAbility(),
	}

	self.sBossList = {
		["npc_dota_centaur_boss"] = true,
		["npc_dota_creature_beast"] = true,
		["npc_dota_creature_big_bear"] = true,
		["npc_dota_creature_big_ghost"] = true,
		["npc_dota_creature_big_nyx"] = true,
		["npc_dota_creature_big_satyr"] = true,
		["npc_dota_creature_tiny_boss"] = true,
		["npc_dota_creature_fuck_you"] = true,
		["npc_dota_creature_great_hound"] = true,
		["npc_dota_creature_king_treant"] = true,
		["npc_dota_creature_disco_pony"] = true,
		["npc_dota_creature_map_boss"] = true,
		["npc_dota_creature_map_boss_2"] = true,
		["npc_dota_creature_map_boss_legion"] = true,
		["npc_dota_creature_ogre_boss"] = true,
		["npc_dota_creature_roshan_boss"] = true,
		["npc_dota_creature_stump"] = true,
		["npc_dota_creature_troll_warlord_boss"] = true,
		["npc_dota_creature_sentinel"] = true,
		["npc_dota_creature_king_spider"] = true,
		["npc_dota_creature_king_golem"] = true,
		["npc_dota_creature_king_zombie"] = true,
		["npc_dota_creature_primordial_lifeform"] = true
	}
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:OnIntervalThink()
	self:CheckShard()
	self:UpdateValues()
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:CheckShard()
	if not self.bEnabled and self:GetParent():HasScepter() then
		self.bEnabled = true
		--self:GetAbility():SetHidden(false)
	end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:UpdateValues()
	local vCurrentPosition = self:GetParent():GetAbsOrigin()

	for i = 1, self.nDistSlots do
		self.vPositions[i] = self.vPositions[i+1]
	end

	self.vPositions[#self.vPositions] = vCurrentPosition
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:CalculateDistance()
	local vCurrentPosition = self:GetParent():GetAbsOrigin()
	self.nCurrentDistance = 0

	for i = 1, self.nDistSlots do
		self.nCurrentDistance = self.nCurrentDistance + (self.vPositions[i] - vCurrentPosition):Length2D()
	end

	self.nCurrentDistance = math.min(self.nMaxDistance, self.nCurrentDistance)
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:CheckState()
	if self.bEnabled and self:GetAbility():IsFullyCastable() then
		return {[MODIFIER_STATE_CANNOT_MISS] = true}
	else
		return {}
	end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK_START,
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_CANCELLED,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
	}
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:OnAttackCancelled(params)
	if IsServer() then
		if self.nGloveFX then
			ParticleManager:DestroyParticle(self.nGloveFX, true)
			ParticleManager:ReleaseParticleIndex(self.nGloveFX)
			self.nGloveFX = nil
		end

		self.bNormalPunch = false
	end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:GetActivityTranslationModifiers(params)
	if self.bNormalPunch then
    	return "normal_punch"
    else
    	return ""
    end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:OnAttackStart(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or hAbility == nil or hTarget == nil then
			return 0
		end

		if not hAbility:IsFullyCastable() or self.bEnabled == false then
			return 0
		end

		if hAttacker:IsIllusion() or hTarget:IsIllusion() or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() or hTarget:IsMagicImmune() then
			return 0
		end

		self.bNormalPunch = true
	end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:OnAttack(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAbility == nil then
			return 0
		end

		if not hTarget or hTarget:IsNull() or not IsValidEntity(hTarget) or not hTarget:IsAlive() then
			return 0
		end

		if hAttacker:IsIllusion() or self.bEnabled == false then
			return 0
		end

		if self.bNormalPunch then
			self.nGloveFX = ParticleManager:CreateParticle("particles/units/heroes/hero_dark_seer/dark_seer_normal_punch_glove.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker)
			ParticleManager:SetParticleControlEnt(self.nGloveFX, 0, hAttacker, PATTACH_POINT_FOLLOW, "attach_attack1", hAttacker:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(self.nGloveFX, 1, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		end
	end
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:OnAttackLanded(params)
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target
		local hAbility = self:GetAbility()

		if hAttacker == nil or hAttacker ~= self:GetParent() or hAttacker:IsIllusion() or hAbility == nil then
			return 0
		end

		if not hTarget or hTarget:IsNull() or not IsValidEntity(hTarget) or not hTarget:IsAlive() then
			return 0
		end

		if hAttacker:IsIllusion() or hTarget:IsIllusion() or hTarget:GetClassname() == "dota_item_rune" or hTarget:GetClassname() == "dota_item_drop" then
			return 0
		end

		if not hAbility:IsFullyCastable() or self.bEnabled == false then
			return 0
		end

		if hTarget:IsBuilding() or hTarget:IsOther() or hTarget:GetTeamNumber() == hAttacker:GetTeamNumber() or hTarget:IsMagicImmune() then
			return 0
		end

		self:CalculateDistance()
		self:NormalPunch(hAttacker, hTarget, hAbility)
	end

	return 0
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:NormalPunch(hAttacker, hTarget, hAbility)
	local sSoundFX = "Hero_Dark_Seer.NormalPunch."
	local sSoundFXLevel = "Lv1"
	local flMultiplier = self.nCurrentDistance / self.nMaxDistance
	local flStunDuration = math.max(self.flMaxStun * flMultiplier, 0.2)
	local nDamage = math.max(math.ceil(self.nMaxDamage * flMultiplier), 10)
	local nKnockbackDistance = math.max(math.ceil(self.nKnockbackDistance * flMultiplier), 50)
	local vDirection = (hAttacker:GetAbsOrigin() - hTarget:GetAbsOrigin()):Normalized()
	local vCenter = hAttacker:GetAbsOrigin()
	self.bNormalPunch = false

	local hKV = {
		center_x = vCenter.x,
		center_y = vCenter.y,
		center_z = vCenter.z,
		should_stun = false, 
		duration = flStunDuration * 0.5,
		knockback_duration = flStunDuration * 0.5,
		knockback_distance = nKnockbackDistance,
		knockback_height = 0,
	}	

	hTarget:SetForwardVector(hAttacker:GetForwardVector())

	if self.nGloveFX then
		ParticleManager:DestroyParticle(self.nGloveFX, true)
		ParticleManager:ReleaseParticleIndex(self.nGloveFX)
		self.nGloveFX = nil
	end
	

	self:CreateParticles(hTarget, hAttacker)

	hAbility:UseResources(false, false, false, true)
	
	self.hDamageTable.damage = nDamage
	self.hDamageTable.victim = hTarget

	hTarget:AddNewModifier(hAttacker, hAbility, "modifier_stunned", {duration = flStunDuration})
	ApplyDamage(self.hDamageTable)
	hTarget:AddNewModifier(hAttacker, hAbility, "modifier_knockback", hKV)

	if self.nCurrentDistance == 900 then
		sSoundFXLevel = "Lv3"
	elseif self.nCurrentDistance >= 300 then
		sSoundFXLevel = "Lv2"
	end

	EmitSoundOn(sSoundFX .. sSoundFXLevel, hTarget)

	Timers:CreateTimer(self.flCreationDelay, function()
		self:NormalIllusion(hTarget, vDirection)
	end)
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:CreateParticles(hTarget, hAttacker)
	Timers:CreateTimer(FrameTime(), function()
		local nPunchFX = ParticleManager:CreateParticle("particles/units/heroes/hero_dark_seer/dark_seer_attack_normal_punch.vpcf", PATTACH_ABSORIGIN_FOLLOW, hAttacker)
		ParticleManager:SetParticleControlEnt(nPunchFX, 2, hTarget, PATTACH_POINT_FOLLOW, "attach_hitloc", hTarget:GetAbsOrigin(), true)
		ParticleManager:SetParticleControl(nPunchFX, 5, Vector(self.nCurrentDistance, self.nCurrentDistance, self.nCurrentDistance))
		ParticleManager:ReleaseParticleIndex(nPunchFX)

		self.nModelFX = ParticleManager:CreateParticle("particles/units/heroes/hero_dark_seer/dark_seer_attack_normal_punch_impact_impact_model.vpcf", PATTACH_ABSORIGIN_FOLLOW, hTarget)
		ParticleManager:SetParticleControlForward(self.nModelFX,  10, -hTarget:GetForwardVector())
		ParticleManager:SetParticleControlEnt(self.nModelFX, 10, hTarget, PATTACH_ABSORIGIN_FOLLOW, nil, hTarget:GetAbsOrigin(), true)

		--hTarget:SetForwardVector(-hAttacker:GetForwardVector())
	end)
end

--------------------------------------------------------------------------------

function modifier_dark_seer_horde_normal_punch:NormalIllusion(hTarget, vDirection)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()
	local nDamageDealt = hAbility:GetSpecialValueFor("illusion_damage_dealt") - 100
	local nDamageTaken = hAbility:GetSpecialValueFor("illusion_damage_taken") - 100
	local vOrigin = hTarget:GetAbsOrigin() - vDirection * self.nKnockbackDistance
	local hKV = {}

	if self.sBossList[hTarget:GetUnitName()] then
    	hKV =
    	{
    		duration = self.flIllusionDuration,
      		outgoing_damage = nDamageDealt * 2,
      		outgoing_damage_structure = nDamageDealt * 2,
        	outgoing_damage_roshan = nDamageDealt * 2,
      		incoming_damage = nDamageTaken * 2,
      	}
	else
		hKV =
		{
			duration = self.flIllusionDuration,
			outgoing_damage = nDamageDealt,
      		outgoing_damage_structure = nDamageDealt,
        	outgoing_damage_roshan = nDamageDealt,
			incoming_damage = nDamageTaken,
		}
    end

    ParticleManager:DestroyParticle(self.nModelFX, true)
    ParticleManager:ReleaseParticleIndex(self.nModelFX)

	local hIllusion = CreateUnitByName(hTarget:GetUnitName(), vOrigin, true, hParent, hParent, hParent:GetTeamNumber())

	if hIllusion ~= nil then
		hIllusion:AddNewModifier(hParent, hAbility, "modifier_illusion", hKV)
		hIllusion:AddNewModifier(hParent, hAbility, "modifier_darkseer_normal_punch_illusion", { duration = flDuration } )
		hIllusion:SetControllableByPlayer(hParent:GetPlayerID(), true)
		hIllusion:SetIdleAcquire(true)

		FindClearSpaceForUnit(hIllusion, hIllusion:GetOrigin(), true)

		for i = 0, hIllusion:GetAbilityCount() - 1 do
			local hAbility = hIllusion:GetAbilityByIndex(i)
			if hAbility ~= nil then
				hIllusion:RemoveAbilityByHandle(hAbility)
			end
		end

		for i = 0, DOTA_ITEM_MAX - 1 do
			local hItem = hIllusion:GetItemInSlot(i)
			if hItem ~= nil then
				hIllusion:RemoveItem(hItem)
			end
		end
	end
	
	ExecuteOrderFromTable({
		UnitIndex = hIllusion:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
		TargetIndex = hTarget:entindex(),
		Position = hTarget:GetOrigin(),
		Queue = false
	})
end
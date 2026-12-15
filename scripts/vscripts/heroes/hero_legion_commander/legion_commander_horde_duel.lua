LinkLuaModifier("modifier_legion_commander_horde_duel", 				"heroes/hero_legion_commander/legion_commander_horde_duel", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_legion_commander_horde_duel_damage_boost", 	"heroes/hero_legion_commander/legion_commander_horde_duel", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

legion_commander_horde_duel = class({})

--------------------------------------------------------------------------------

function legion_commander_horde_duel:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_legion_commander/legion_duel_ring.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_legion_commander/legion_commander_duel_victory.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/blink/blink_dagger_start_fall2022.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/blink/blink_dagger_end_fall2022.vpcf", context)
end

--------------------------------------------------------------------------------

function legion_commander_horde_duel:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.pDuelRing = "particles/units/heroes/hero_legion_commander/legion_duel_ring.vpcf"
		self.pSound = "Hero_LegionCommander.Duel.Cast"
		self.pVoiceCast = "HordeLegionCommander.DuelCast"
		self.pVoiceLoss = "HordeLegionCommander.DuelFailure"
	end
end

--------------------------------------------------------------------------------

function legion_commander_horde_duel:GetAbilityTextureName()
	return self:GetCustomTexture()
end

--------------------------------------------------------------------------------

function legion_commander_horde_duel:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pDuelRing = sIconToEffectPath[CustomEffects.texture][1]
		self.pSound = sIconToEffectPath[CustomEffects.texture][2]
	end
end

--------------------------------------------------------------------------------

function legion_commander_horde_duel:GetCastRange(vLocation,  hTarget)
	if self:GetSpecialValueFor("global_duel") > 0 then
		return 100000
	else
		return self.BaseClass.GetCastRange(self, vLocation,  hTarget)
	end
end

--------------------------------------------------------------------------------

function legion_commander_horde_duel:OnSpellStart()
	local hCaster = self:GetCaster()
	local hTarget = self:GetCursorTarget()
	local vOrigin = hCaster:GetOrigin()
	local flDuration = self:GetSpecialValueFor("duration")

	if hTarget:TriggerSpellAbsorb(self) then
		return 0
	end
	print((vOrigin - hTarget:GetOrigin()):Length2D())
	if (vOrigin - hTarget:GetOrigin()):Length2D() > 300 and self:GetSpecialValueFor("global_duel") > 0 then
		local nBlinkStart = ParticleManager:CreateParticle("particles/econ/events/fall_2022/blink/blink_dagger_start_fall2022.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(nBlinkStart, 0, vOrigin)
		ParticleManager:ReleaseParticleIndex(nBlinkStart)

		FindClearSpaceForUnit(hCaster, hTarget:GetOrigin() + RandomVector(100), true)

		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/econ/events/fall_2022/blink/blink_dagger_end_fall2022.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster))
	end

	local hCasterOrder = 
	{
		UnitIndex = hTarget:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
		TargetIndex = hCaster:entindex(),
		Queue = false
	}

	local hTargetOrder =
	{
		UnitIndex = hCaster:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
		TargetIndex = hTarget:entindex(),
		Queue = false
	}

	ExecuteOrderFromTable(hCasterOrder)
	ExecuteOrderFromTable(hTargetOrder)

	hTarget:SetForceAttackTarget(hCaster)
	hCaster:SetForceAttackTarget(hTarget)

	local duelFx = ParticleManager:CreateParticle(self.pDuelRing, PATTACH_ABSORIGIN, hCaster)

	hCaster:AddNewModifier(hCaster, self, "modifier_legion_commander_horde_duel", {duration = flDuration, oppositeIndex = hTarget:entindex(), pfx = duelFx, pVoiceLoss = self.pVoiceLoss})
	hTarget:AddNewModifier(hCaster, self, "modifier_legion_commander_horde_duel", {duration = flDuration, oppositeIndex = hCaster:entindex()})


	EmitSoundOn(self.pSound, hCaster)
	EmitSoundOn("Hero_LegionCommander.Duel.FP", hCaster)
	

	if hCaster:GetName() == "npc_dota_hero_legion_commander" then
		EmitSoundOnEntityForPlayer(self.pVoiceCast, hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_legion_commander_horde_duel = class({})

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:IsPurgable() 			return false end
function modifier_legion_commander_horde_duel:IsPurgeException()	return false end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:OnCreated(kv)
	if IsServer() then
		self.pVoiceLoss = kv.pVoiceLoss
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_legion_commander/legion_duel.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent()))
		local hCaster = self:GetCaster()
		local hAbility = self:GetAbility()
		self.hOppositeUnit = EntIndexToHScript(kv.oppositeIndex)

		if not self.hOppositeUnit or self.hOppositeUnit:IsNull() or not IsValidEntity(self.hOppositeUnit) or not self.hOppositeUnit:IsAlive() then
			self:StopDuel()
			return 0
		end

		if self:GetParent() == hCaster then
			self.hParticipatingUnits = {}

			self.hCaster = hCaster
			self.duelFx = kv.pfx
			self.reward_damage = hAbility:GetSpecialValueFor("reward_damage")
			self.HitEnemies = {}
			self.NoWinners = true

			self:OnIntervalThink()
			self:StartIntervalThink(0.1)
		end
		
	end
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:OnIntervalThink()
	if not self.hOppositeUnit or not self.hOppositeUnit:IsAlive() then
		self:StopDuel()
		return 0
	end

	if not self.hCaster or not self.hCaster:IsAlive() then
		self:StopDuel()
		return 0
	end

	if self.hCaster:HasModifier("modifier_pudge_swallow_hide") or self.hCaster:HasModifier("modifier_phoenix_supernova_hiding") then
		self:StopDuel()
	end

	if self.hOppositeUnit:HasModifier("modifier_pudge_swallow_hide") or self.hOppositeUnit:HasModifier("modifier_phoenix_supernova_hiding") then
		self:StopDuel()
	end

	if (self.hCaster:GetAbsOrigin() - self.hOppositeUnit:GetAbsOrigin()):Length2D() > 2000 then
		self:StopDuel()
	end
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:OnDestroy()
	if IsServer() then
		if self:GetParent() == self:GetCaster() then

			StopSoundOn("Hero_LegionCommander.Duel.FP", self.hCaster)

			if self.duelFx then
				ParticleManager:DestroyParticle(self.duelFx, false)
				ParticleManager:ReleaseParticleIndex(self.duelFx)
			end

			if self.hCaster then
				self.hCaster:SetForceAttackTarget(nil)
			end

			if self.hOppositeUnit then
				self.hOppositeUnit:SetForceAttackTarget(nil)
			end

			if self.NoWinners == true then
				if self.hCaster and self.hCaster:GetName() == "npc_dota_hero_legion_commander" then
					EmitSoundOnEntityForPlayer(self.pVoiceLoss, self.hCaster, self.hCaster:GetPlayerOwnerID())
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:CheckState()
	return {
		[MODIFIER_STATE_INVISIBLE] = false,
		[MODIFIER_STATE_SILENCED] = true,
		[MODIFIER_STATE_MUTED] = true,
		[MODIFIER_STATE_IGNORING_MOVE_AND_ATTACK_ORDERS] = true,
		[MODIFIER_STATE_IGNORING_STOP_ORDERS] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_TAUNTED] = true,
		[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true
	}
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:DeclareFunctions()
	local funcs = {}

	if self:GetParent() == self:GetCaster() then
		table.insert(funcs, MODIFIER_EVENT_ON_DEATH)
		table.insert(funcs, MODIFIER_EVENT_ON_TAKEDAMAGE)		
	end

	return funcs
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:OnTakeDamage(event)
	if IsClient() or event.unit ~= self.hOppositeUnit then return end
	local hUnit = event.unit
	local hAttacker = event.attacker
	
	if hAttacker == nil or hAttacker:IsBuilding() or hAttacker:IsIllusion() then
		return 0
	end

	if hAttacker == self:GetParent() or hAttacker:GetTeamNumber() ~= self:GetParent():GetTeamNumber() then
		return 0
	end

	if bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then
		return 0
	end

	self.hParticipatingUnits[hAttacker:entindex()] = true
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:OnDeath(params)
	local hTarget = params.unit
	local hAbility = self:GetAbility()

	if not self.hCaster or self.hCaster:IsNull() or not IsValidEntity(self.hCaster) then
		return 0
	end

	if not self.hOppositeUnit or self.hOppositeUnit:IsNull() or not IsValidEntity(self.hOppositeUnit) then
		return 0
	end

	if hTarget == self.hCaster or hTarget == self.hOppositeUnit then
		local hWinner = self.hCaster

		if hTarget == self.hCaster then
			hWinner = self.hOppositeUnit
		end

		self:EndDuel(hWinner)
	end
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:EndDuel(hWinner)
	self.NoWinners = false

	local hCaster = self:GetCaster()
	local hPressTheAttack = hCaster:FindAbilityByName("legion_commander_press_the_attack")
	local hAbility = self:GetAbility()

	if not hWinner or hWinner:IsNull() or not IsValidEntity(hWinner) then
		return 0
	end

	if hPressTheAttack ~= nil and hWinner == hCaster and hCaster:HasScepter() then
		hCaster:SetCursorCastTarget(hCaster)
		hPressTheAttack:OnSpellStart()
	end

	if hWinner ~= hCaster or (hWinner == hCaster and not self.hOppositeUnit:IsIllusion()) then
		if hWinner:HasModifier("modifier_legion_commander_horde_duel_damage_boost") then
			local hBuff = hWinner:FindModifierByName("modifier_legion_commander_horde_duel_damage_boost")
			hBuff:SetStackCount(hBuff:GetStackCount() + self.reward_damage)
		else
			local hBuff = hWinner:AddNewModifier(hCaster, hAbility, "modifier_legion_commander_horde_duel_damage_boost", {duration = -1})
			hBuff:SetStackCount(self.reward_damage)
		end

		if hAbility:GetSpecialValueFor("assist_reward_damage") > 0 then
			local nAssistDamage = hAbility:GetSpecialValueFor("assist_reward_damage")
			
			for nEntityID, _ in pairs(self.hParticipatingUnits) do
				local hUnit = EntIndexToHScript(nEntityID)
	
				if hUnit and not hUnit:IsNull() and hUnit ~= hWinner then
					if hUnit:HasModifier("modifier_legion_commander_horde_duel_damage_boost") then
						local hBuff = hUnit:FindModifierByName("modifier_legion_commander_horde_duel_damage_boost")
						hBuff:SetStackCount(hBuff:GetStackCount() + nAssistDamage)
					else
						local hBuff = hUnit:AddNewModifier(hCaster, hAbility, "modifier_legion_commander_horde_duel_damage_boost", {duration = -1})
						hBuff:SetStackCount(nAssistDamage)
					end
				end
			end
		end
	end

	EmitSoundOn("Hero_LegionCommander.Duel.Victory", hWinner)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_legion_commander/legion_commander_duel_victory.vpcf", PATTACH_OVERHEAD_FOLLOW, hWinner))

	self:StopDuel()
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:StopDuel()
	if not self.hOppositeUnit or self.hOppositeUnit:IsNull() or not IsValidEntity(self.hOppositeUnit) or not self.hOppositeUnit:IsAlive() then
		self:Destroy()
		return 0
	end

	local hModifier = self.hOppositeUnit:FindModifierByName("modifier_legion_commander_horde_duel")
	if hModifier then
		hModifier:Destroy()
	end

	for i=0, #self.HitEnemies do
		self.HitEnemies[i] = nil
	end

	self:Destroy()
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:GetStatusEffectName()
	return "particles/status_fx/status_effect_legion_commander_duel.vpcf"
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:GetEffectName()
	return "particles/units/heroes/hero_legion_commander/legion_commander_duel_buff.vpcf"
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

--------------------------------------------------------------------------------

modifier_legion_commander_horde_duel_damage_boost = class({})

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel_damage_boost:IsPurgable() 		return false end
function modifier_legion_commander_horde_duel_damage_boost:IsPurgeException()	return false end
function modifier_legion_commander_horde_duel_damage_boost:IsPermanent()		return true end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel_damage_boost:DeclareFunctions()
	return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE}
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel_damage_boost:GetModifierPreAttack_BonusDamage()
	return self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_legion_commander_horde_duel_damage_boost:GetTexture()
	return "legion_commander_duel"
end
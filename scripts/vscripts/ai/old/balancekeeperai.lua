--[[
Unit AI
]]
require( "AI/ai_core" )
require( "AI/basic_spell_casting_ai" )
require( "AI/ai_shared" )

behaviorSystem = {} -- create the global so we can assign to it

function Spawn( entityKeyValues )

	local fInitialDelay = RandomFloat( 0, 1.5 ) -- separating out the timing of all the ranged creeps' thinks

	thisEntity:SetContextThink( "AIThink", AIThink, fInitialDelay )
	behaviorSystem = AICore:CreateBehaviorSystem( { BehaviorAttackAncient } )--, BehaviorRun }-- } )

	thisEntity.field = thisEntity:FindAbilityByName( "balance_keeper_shield" )
	thisEntity.fieldAcquireRange = 800

	thisEntity.sphere = thisEntity:FindItemInInventory("item_sphere")
	thisEntity.sphereAcquireRange = 800

end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsOwnedByAnyPlayer() then
		return nil -- deactivate this think function
	end
	return behaviorSystem:Think()
end

BehaviorAttackAncient = {}

function BehaviorAttackAncient:Evaluate()
	local desire = 0
	
	local nonAAFriendCount = 0
	local allFriends = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, -1, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC, 0, 0, false )
	for _,friend in pairs(allFriends) do
		if not friend:IsNull() and friend:IsAlive() and friend:GetUnitName() ~= "npc_dota_creature_ancient_apparition" then
			nonAAFriendCount = nonAAFriendCount + 1
		end
	end

	if nonAAFriendCount < 3 then
		desire = 3
	end

	return desire
end

function BehaviorAttackAncient:Begin()
	if GameRules:IsGamePaused() == true then
		return
	end
	self.endTime = GameRules:GetGameTime() + 1
	local hAncient = Entities:FindByName( nil, "dota_goodguys_fort" )
	---------------------------------------------------------------------------------------
	local hTarget = thisEntity
	local hAllies = GetFarAlliedHeroesInRange( thisEntity, thisEntity.fieldAcquireRange )
	if #hAllies > 1 then
		for _,ally in pairs(hAllies) do
			if not ally:HasModifier("modifier_balance_keeper_shield") and ally:GetHealth() < hTarget:GetHealth() then
				hTarget = ally
				break
			end
		end
	end
	---------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------------
	local hTarget_2 = nil
	local hAllies_2 = GetFarAlliedHeroesInRange( thisEntity, thisEntity.sphereAcquireRange )
	if #hAllies_2 > 1 then
		for _,ally in pairs(hAllies_2) do
			if ally:GetHealth() < hTarget:GetHealth() then
				hTarget_2 = ally
				break
			end
		end
	end
	---------------------------------------------------------------------------------------


	if hTarget and thisEntity.field:IsFullyCastable() and hTarget:GetHealth() < ( hTarget:GetMaxHealth() * 0.8 ) and not hTarget:HasModifier("modifier_balance_keeper_shield") then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_POSITION,
			Position = hTarget:GetOrigin(),
			AbilityIndex = thisEntity.field:entindex(),
		}
	elseif hTarget_2 and thisEntity.sphere:IsFullyCastable() and hTarget_2:GetHealth() < ( hTarget_2:GetMaxHealth() * 0.6 ) and hTarget_2:GetHealth() > ( hTarget_2:GetMaxHealth() * 0.05 ) then
		self.order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
			AbilityIndex = thisEntity.sphere:entindex(),
			TargetIndex = hTarget_2:entindex(),
		}
	elseif hAncient ~= nil and not hAncient:IsInvulnerable() then
		self.order =
		{
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			UnitIndex = thisEntity:entindex(),
			Position = hAncient:GetOrigin()+Vector(350,350,0)
		}
	elseif hAncient ~= nil then
		local towers = FindUnitsInRadius(DOTA_TEAM_BADGUYS, hAncient:GetOrigin(), nil, 10000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
		for _, tower in pairs(towers) do
			if tower:IsTower() and not tower:IsInvulnerable() then
				self.order =
				{
					OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
					UnitIndex = thisEntity:entindex(),
					Position = tower:GetOrigin()
				}
				break
			end
		end
	end
end

BehaviorAttackAncient.Continue = BehaviorAttackAncient.Begin

function BehaviorAttackAncient:Think(dt)
end




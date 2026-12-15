require( "AI/Horde_Core_Basic" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:SetContextThink( "AIThink", AIThink, 3 )

	behaviorSystem = HordeAICore_Basic:CreateBehaviorSystem( thisEntity, { BehaviorDefendPosition } )
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() then
		return nil
	end
	return behaviorSystem:Think()
end


--------------------------------------------------------------------------------------------------------
BehaviorDefendPosition = {}

function BehaviorDefendPosition:Evaluate()
	return 1
end

function BehaviorDefendPosition:Begin()
	local orders = nil
	local waypointEntity = "lane_bot_pathcorner_goodguys_2"

	if thisEntity.targetWaypoint ~= nil then
		waypointEntity = thisEntity.targetWaypoint
	end

	local mEntity = Entities:FindByName( nil, waypointEntity )
	orders =
	{
		UnitIndex = thisEntity:entindex(),
		OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
		Position = mEntity:GetOrigin() + RandomVector(10)
	}

	return orders
end

BehaviorDefendPosition.Continue = BehaviorDefendPosition.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore_Basic.possibleBehaviors = { BehaviorDefendPosition }
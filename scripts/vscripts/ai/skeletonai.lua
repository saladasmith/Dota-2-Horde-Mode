require( "AI/Horde_Core" )

behaviorSystem = {}

function Spawn( entityKeyValues )
	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_fake_fly", {} )
	thisEntity:AddNewModifier( thisEntity, nil, "modifier_generic_animation_translate", {} )
	thisEntity.shivasFx = "particles/econ/events/newbloom_2015/shivas_guard_active_nian2015.vpcf"
	thisEntity.shivasImpactFx = "particles/econ/events/newbloom_2015/shivas_guard_impact_nian2015.vpcf"
	thisEntity:SetContextThink( "AIThink", AIThink, 0.5 )

    local pfx = ParticleManager:CreateParticle("particles/econ/items/wraith_king/wraith_king_arcana/wk_arc_ambient.vpcf", PATTACH_ABSORIGIN_FOLLOW, thisEntity)
    ParticleManager:SetParticleControlEnt(pfx, 0, thisEntity, PATTACH_POINT_FOLLOW, "attach_hitloc", thisEntity:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pfx)
    local pfx2 = ParticleManager:CreateParticle("particles/econ/items/wraith_king/wraith_king_arcana/wk_arc_weapon.vpcf", PATTACH_ABSORIGIN_FOLLOW, thisEntity)
    ParticleManager:SetParticleControlEnt(pfx2, 0, thisEntity, PATTACH_POINT_FOLLOW, "attach_weapon", thisEntity:GetAbsOrigin(), true)
    ParticleManager:ReleaseParticleIndex(pfx2)

	behaviorSystem = HordeAICore:CreateBehaviorSystem( thisEntity, { BehaviorAttackAncient, BehaviorFireBlast, BehaviorDoom, BehaviorShiva } )
end

function AIThink()
	if thisEntity == nil or thisEntity:IsNull() or not thisEntity:IsAlive() or thisEntity:IsControllableByAnyPlayer() or GameRules.GameIsFinished then
		return nil
	end
	return behaviorSystem:Think()
end


--------------------------------------------------------------------------------------------------------
BehaviorAttackAncient = {}

function BehaviorAttackAncient:Evaluate()
	return 1
end

function BehaviorAttackAncient:Begin()
	local hAncient = Entities:FindByName( nil, "dota_defenders_fort" )
	if not hAncient then return nil end
	local towers = FindUnitsInRadius(DOTA_TEAM_BADGUYS, hAncient:GetOrigin(), nil, 7000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_NONE, FIND_CLOSEST, false)
	local orders = nil

	if hAncient ~= nil and not hAncient:IsInvulnerable() then
		orders =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
			Position = hAncient:GetOrigin()+Vector(350,350,0)
		}
	else
		for _, tower in pairs(towers) do
			if tower:IsTower() and not tower:IsInvulnerable() then
				orders =
				{
					UnitIndex = thisEntity:entindex(),
					OrderType = DOTA_UNIT_ORDER_ATTACK_MOVE,
					Position = tower:GetOrigin()
				}
				break
			end
		end
	end
	return orders
end

BehaviorAttackAncient.Continue = BehaviorAttackAncient.Begin

--------------------------------------------------------------------------------------------------------

BehaviorFireBlast = {}

function BehaviorFireBlast:Evaluate()
	local desire = 0

	self.fireBlastAbility = thisEntity:FindAbilityByName( "fire_blast_lua" )
	if self.fireBlastAbility and self.fireBlastAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*4 + 1
		end
	end

	return desire
end

function BehaviorFireBlast:Begin()
	if self.fireBlastAbility and self.fireBlastAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.fireBlastAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorFireBlast.Continue = BehaviorFireBlast.Begin

--------------------------------------------------------------------------------------------------------

BehaviorDoom = {}

function BehaviorDoom:Evaluate()
	local desire = 0

	self.doomAbility = thisEntity:FindAbilityByName( "skeleton_boss_doom" )
	if self.doomAbility and self.doomAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 925, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*2 + 1
		end
	end

	return desire
end

function BehaviorDoom:Begin()
	if self.doomAbility and self.doomAbility:IsFullyCastable() then
		local hTarget = HordeAICore:ClosestEnemyHeroInRange( thisEntity, 1000 )
		if not hTarget then return nil end
		local order =
			{
				UnitIndex = thisEntity:entindex(),
				OrderType = DOTA_UNIT_ORDER_CAST_TARGET,
				AbilityIndex = self.doomAbility:entindex(),
				TargetIndex = hTarget:entindex(),
			}
		return order
	end

	return nil
end

BehaviorDoom.Continue = BehaviorDoom.Begin

--------------------------------------------------------------------------------------------------------

BehaviorShiva = {}

function BehaviorShiva:Evaluate()
	local desire = 0
	for i = 0, DOTA_ITEM_MAX - 1 do
		local item = thisEntity:GetItemInSlot( i )
		if item and item:GetAbilityName() == "item_veil_shivas" then
			self.ShivasAbility = item
		end
	end
	if self.ShivasAbility and self.ShivasAbility:IsFullyCastable() then
		local enemies = FindUnitsInRadius( DOTA_TEAM_BADGUYS, thisEntity:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NO_INVIS, 0, false )
		if ( #enemies >= 0 )  then
			desire = #enemies*2 + 1
		end
	end
	

	return desire
end

function BehaviorShiva:Begin()
	if self.ShivasAbility and self.ShivasAbility:IsFullyCastable() then
		local order =
		{
			UnitIndex = thisEntity:entindex(),
			OrderType = DOTA_UNIT_ORDER_CAST_NO_TARGET,
			AbilityIndex = self.ShivasAbility:entindex(),
			Queue = false,
		}
		return order
	end

	return nil
end

BehaviorShiva.Continue = BehaviorShiva.Begin

--------------------------------------------------------------------------------------------------------

HordeAICore.possibleBehaviors = { BehaviorAttackAncient, BehaviorFireBlast, BehaviorDoom, BehaviorShiva }
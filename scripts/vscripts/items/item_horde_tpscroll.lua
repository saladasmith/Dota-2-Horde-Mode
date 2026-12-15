LinkLuaModifier("modifier_generic_out_of_world", 		"generic/modifier_generic_out_of_world", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_tpscroll", 		"items/item_horde_tpscroll", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_tpscroll_active", 	"items/item_horde_tpscroll", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------------------

slot_color = {}
slot_color[0] = Vector( 0.2, 0.459, 1 )
slot_color[1] = Vector( 0.4, 1, 0.749 )
slot_color[2] = Vector( 0.749, 0, 0.749 )
slot_color[3] = Vector( 0.953, 0.94, 0.043 )
slot_color[4] = Vector( 1, 0.42, 0 ) 

------------------------------------------------------------------------------------------

if item_horde_tpscroll == nil then item_horde_tpscroll = class({}) end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:Precache( context )
    PrecacheResource("particle", "particles/items2_fx/teleport_start.vpcf", context)
    PrecacheResource("particle", "particles/items2_fx/teleport_end.vpcf", context)
	PrecacheModel("models/heroes/treant_protector/treant_eyes.vmdl", context)
	PrecacheUnitByNameSync("npc_dota_treant_eyes", context, -1)

	--BP
	PrecacheResource("particle", "particles/econ/events/ti6/teleport_start_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/teleport_start_wm07_lvl1.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/teleport_start_fm06_lvl1.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/teleport_start_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/teleport_start_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/teleport_start_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/teleport/teleport_start_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/teleport_start_spring_2021.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/teleport_start_fall_2021_lvl1.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/teleport/teleport_fall2022_lvl1.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/teleport_start_ti6_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/teleport_start_wm07_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/teleport_start_fm06_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/teleport_start_ti7_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/teleport_start_ti8_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/teleport_start_ti9_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/teleport/teleport_start_ti10_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/teleport_start_spring_2021_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/teleport_start_fall_2021_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/teleport/teleport_fall2022_lvl2.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/teleport_start_ti6_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/teleport_start_wm07_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/teleport_start_fm06_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/teleport_start_ti7_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/teleport_start_ti8_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/teleport_start_ti9_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/teleport/teleport_start_ti10_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/teleport_start_spring_2021_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/teleport_start_fall_2021_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/teleport/teleport_fall2022_lvl3.vpcf", context)


	PrecacheResource("particle", "particles/econ/events/ti6/teleport_end_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/teleport_end_wm07_lvl1.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/teleport_end_fm06.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/teleport_end_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/teleport_end_ti8.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/teleport_end_ti9.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/teleport/teleport_end_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/teleport_end_spring_2021.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/teleport_end_fall_2021_lvl1.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/teleport/teleport_fall2022_end_lvl1.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/teleport_end_ti6_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/teleport_end_wm07_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/teleport_end_fm06_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/teleport_end_ti7_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/teleport_end_ti8_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/teleport_end_ti9_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/teleport/teleport_end_ti10_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/teleport_end_spring_2021_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/teleport_end_fall_2021_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/teleport/teleport_fall2022_end_lvl2.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/teleport_end_ti6_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/teleport_end_wm07_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/teleport_end_fm06_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/teleport_end_ti7_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/teleport_end_ti8_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/teleport_end_ti9_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/teleport/teleport_end_ti10_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/teleport_end_spring_2021_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/teleport_end_fall_2021_lvl3.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/teleport/teleport_fall2022_end_lvl3.vpcf", context)
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:GetCooldown(iLevel)
	local caster = self:GetCaster()
	if caster:HasModifier("modifier_item_horde_travel_boots_2") or caster:HasModifier("modifier_item_horde_travel_boots") then
		return 40
	else
		return self.BaseClass.GetCooldown(self, iLevel)
	end
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:GetChannelTime()
	if self:GetCaster():HasModifier("modifier_item_horde_travel_boots_2") or self:GetCaster():HasModifier("modifier_item_boots_of_travel_3_passive") then
		return 2
	else
		return self.BaseClass.GetChannelTime(self)
	end
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:GetAbilityTextureName()
	return "item_tpscroll" 
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:CastFilterResultTarget(hTarget)
	if hTarget == self:GetCaster() then
		self.PanicTP = true
	else
		self.PanicTP = false
	end
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:OnSpellStart(params)
	local caster = self:GetCaster()
	local travel_1 = "modifier_item_horde_travel_boots"
	local travel_2 = "modifier_item_horde_travel_boots_2"
	local fountain_position = Vector(-6868.074219, -6848.320801, 549.840820) -- could use vector fountain > ancient but this is faster
	local target = self:GetCursorTarget()
	if caster == nil then
        return
    end

    if target then
    	if self.PanicTP == false and not caster:HasModifier(travel_1) and not caster:HasModifier(travel_2) then
    		self.position = self:GetClosestPosition(target:GetAbsOrigin())
			self:TeleportToPosition()
		else
		    if self.PanicTP == true then
		    	self.position = fountain_position
		    	self:TeleportToPosition()
		    else
		    	if target:GetTeamNumber() == caster:GetTeamNumber() and ((target:IsHero() and caster:HasModifier(travel_2)) or (not target:IsHero() and caster:HasModifier(travel_1))) then
		    		self.unit = target
		    		self:TeleportToUnit()
		    	elseif caster:HasModifier(travel_2) then
		    		self.unit = self:GetClosestUnit(target:GetAbsOrigin(), DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP)
		    		if self.unit == -1 then
		    			self.position = self:GetClosestPosition(self:GetCursorPosition())
		    			self:TeleportToPosition()
		    		else
		    			self:TeleportToUnit()
		    		end
		    	elseif caster:HasModifier(travel_1) then
		    		self.unit = self:GetClosestUnit(target:GetAbsOrigin(), DOTA_UNIT_TARGET_CREEP)
		    		if self.unit == -1 then
		    			self.position = self:GetClosestPosition(self:GetCursorPosition())
		    			self:TeleportToPosition()
		    		else
		    			self:TeleportToUnit()
		    		end
		    	elseif target:IsBuilding() then
		    		self.position = self:GetClosestPosition(target:GetAbsOrigin())
		    		self:TeleportToPosition()
	    		elseif target:GetTeamNumber() == caster:GetTeamNumber() then
	    			self.unit = target
	    			self:TeleportToUnit()
	    		else
	    			self.unit = self:GetClosestUnit(target:GetAbsOrigin(), DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP)
	    			if self.unit == -1 then
		    			self.position = self:GetClosestPosition(self:GetCursorPosition())
		    			self:TeleportToPosition()
		    		else
		    			self:TeleportToUnit()
		    		end
		    	end
		    end
		end
	else
		if caster:HasModifier(travel_2) then
			self.unit = self:GetClosestUnit(self:GetCursorPosition(), DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_CREEP)
			self.position = self:GetClosestPosition(self:GetCursorPosition())
			if self.unit == -1 or CalcDistanceToLineSegment2D(self.unit:GetAbsOrigin(), self:GetCursorPosition(), self:GetCursorPosition()) > CalcDistanceToLineSegment2D(self.position, self:GetCursorPosition(), self:GetCursorPosition()) then
    			self:TeleportToPosition()
    		else
    			self:TeleportToUnit()
    		end
	    elseif caster:HasModifier(travel_1) then
	    	self.unit = self:GetClosestUnit(self:GetCursorPosition(), DOTA_UNIT_TARGET_CREEP)
	    	self.position = self:GetClosestPosition(self:GetCursorPosition())
	    	if self.unit == -1 or CalcDistanceToLineSegment2D(self.unit:GetAbsOrigin(), self:GetCursorPosition(), self:GetCursorPosition()) > CalcDistanceToLineSegment2D(self.position, self:GetCursorPosition(), self:GetCursorPosition()) then
    			self:TeleportToPosition()
    		else
    			self:TeleportToUnit()
    		end
	    else
			self.position = self:GetClosestPosition(self:GetCursorPosition())
			self:TeleportToPosition()
		end
	end
	local cd = self:GetCooldown(self:GetLevel()) * caster:GetCooldownReduction()
	caster:AddNewModifier(caster, self, "modifier_item_horde_tpscroll", {duration = -1, endTime = GameRules:GetGameTime() + cd})
	caster:AddNewModifier(caster, self, "modifier_item_horde_tpscroll_active", {duration = self:GetChannelTime()})
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:TeleportToUnit()
	local caster = self:GetCaster()

	local pfx_start = "particles/items2_fx/teleport_start.vpcf"
    local pfx_end = "particles/items2_fx/teleport_end.vpcf"

    if caster.tpStartFx ~= nil then
    	pfx_start = caster.tpStartFx
    	pfx_end = caster.tpEndFx
		--print(pfx_start)
    end

    self.dummy = self.unit

    caster:StartGesture(ACT_DOTA_TELEPORT)

    self.effect_cast = ParticleManager:CreateParticle( pfx_start, PATTACH_ABSORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl(self.effect_cast, 2, slot_color[caster:GetPlayerOwnerID()])
    EmitSoundOn("Portal.Loop_Disappear", caster)

    self.effect_cast_2 = ParticleManager:CreateParticle(pfx_end, PATTACH_ABSORIGIN, caster)
	ParticleManager:SetParticleControlEnt(self.effect_cast_2, 0, self.dummy, PATTACH_ABSORIGIN_FOLLOW, nil, self.dummy:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(self.effect_cast_2, 1, self.dummy, PATTACH_ABSORIGIN_FOLLOW, nil, self.dummy:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.effect_cast_2, 2, slot_color[caster:GetPlayerOwnerID()])
	ParticleManager:SetParticleControlEnt(self.effect_cast_2, 3, caster, PATTACH_ABSORIGIN, "attach_hitloc", self.dummy:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.effect_cast_2, 4, Vector(1,0,0))
	ParticleManager:SetParticleControl(self.effect_cast_2, 5, Vector(self.dummy:GetAbsOrigin().x,self.dummy:GetAbsOrigin().y,self.dummy:GetAbsOrigin().z + 150))
	EmitSoundOn("Portal.Loop_Appear", self.dummy)

	local mPos = self.dummy:GetAbsOrigin()
	MinimapEvent(caster:GetTeamNumber(), caster, mPos.x, mPos.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, self:GetChannelTime())
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:TeleportToPosition()
	local caster = self:GetCaster()
	local duration = self:GetChannelTime()
	local vision_radius = self:GetSpecialValueFor("vision_radius")

	local pfx_start = "particles/items2_fx/teleport_start.vpcf"
    local pfx_end = "particles/items2_fx/teleport_end.vpcf"

    if caster.tpStartFx ~= nil then
    	pfx_start = caster.tpStartFx
    	pfx_end = caster.tpEndFx
    end
    self.dummy = CreateUnitByName("npc_dota_treant_eyes", self.position, false, caster, caster, caster:GetTeamNumber())

    caster:StartGesture(ACT_DOTA_TELEPORT)

    self.effect_cast = ParticleManager:CreateParticle( pfx_start, PATTACH_ABSORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl(self.effect_cast, 2, slot_color[caster:GetPlayerOwnerID()])
    EmitSoundOn("Portal.Loop_Disappear", caster)

    self.effect_cast_2 = ParticleManager:CreateParticle(pfx_end, PATTACH_ABSORIGIN, caster)
	ParticleManager:SetParticleControl(self.effect_cast_2, 0, self.dummy:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.effect_cast_2, 1, self.dummy:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.effect_cast_2, 2, slot_color[caster:GetPlayerOwnerID()])
	ParticleManager:SetParticleControlEnt(self.effect_cast_2, 3, caster, PATTACH_ABSORIGIN, "attach_hitloc", self.dummy:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.effect_cast_2, 4, Vector(1,0,0))
	ParticleManager:SetParticleControl(self.effect_cast_2, 5, self.dummy:GetAbsOrigin())	
	EmitSoundOn("Portal.Loop_Appear", self.dummy)

	self.dummy:AddNewModifier(caster, self, "modifier_generic_out_of_world", {duration = -1})
    self.dummy:SetDayTimeVisionRange(vision_radius)
    self.dummy:SetNightTimeVisionRange(vision_radius)

    MinimapEvent(caster:GetTeamNumber(), caster, self.position.x, self.position.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, self:GetChannelTime())
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:OnChannelFinish( bInterrupted )
	local caster = self:GetCaster()
	StopSoundOn("Portal.Loop_Disappear", caster)
	StopSoundOn("Portal.Loop_Appear", self.dummy)
	self:Consume()
	if caster:HasModifier("modifier_item_horde_tpscroll_active") then
		caster:RemoveModifierByName("modifier_item_horde_tpscroll_active")
	end

	if bInterrupted then
		ParticleManager:DestroyParticle(self.effect_cast, true)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
		ParticleManager:DestroyParticle(self.effect_cast_2, true)
		ParticleManager:ReleaseParticleIndex(self.effect_cast_2)

		MinimapEvent( caster:GetTeamNumber(), caster, 0, 0, DOTA_MINIMAP_EVENT_CANCEL_TELEPORTING, 0 )
	else
		ParticleManager:DestroyParticle(self.effect_cast, false)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
		ParticleManager:DestroyParticle(self.effect_cast_2, false)
		ParticleManager:ReleaseParticleIndex(self.effect_cast_2)

		FindClearSpaceForUnit(caster, self.dummy:GetAbsOrigin(), true)
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Appear", caster)
		caster:StartGesture(ACT_DOTA_TELEPORT_END)
		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Disappear", caster)
		GridNav:DestroyTreesAroundPoint(caster:GetAbsOrigin(), 200, false)
	end
	

	caster:RemoveGesture(ACT_DOTA_TELEPORT)
	
	if self.dummy:GetUnitName() ==  "npc_dota_treant_eyes" then self.dummy:ForceKill(false) end

	if caster.lastOrderWhileTP ~= nil then
		ExecuteOrderFromTable(caster.lastOrderWhileTP)
		caster.lastOrderWhileTP = nil
	end
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:GetClosestUnit(position, unit_type)
	local caster = self:GetCaster()

	local units = FindUnitsInRadius(caster:GetTeamNumber(), position, nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_FRIENDLY, unit_type, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_CLOSEST, false)

	if #units > 0 then
		for _,unit in pairs(units) do
			if unit ~=self:GetCaster() then
				return unit
			end
		end
	else
		return -1
	end
	return -1
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:GetClosestPosition(position)
	local caster = self:GetCaster()
	local minimun_distance = self:GetSpecialValueFor("minimun_distance")
	local maximum_distance = self:GetSpecialValueFor("maximum_distance")

	local buildings = FindUnitsInRadius(caster:GetTeamNumber(), position, nil, FIND_UNITS_EVERYWHERE, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_CLOSEST, false)

	if #buildings > 0 then
		local distance = CalcDistanceToLineSegment2D(buildings[1]:GetAbsOrigin(), position, position)
		if distance < maximum_distance then
			if distance > buildings[1]:GetModelRadius() then
				return position
			else
				return (position - buildings[1]:GetAbsOrigin()):Normalized() * buildings[1]:GetModelRadius() + buildings[1]:GetAbsOrigin()
			end
		else
			return (position - buildings[1]:GetAbsOrigin()):Normalized() * maximum_distance + buildings[1]:GetAbsOrigin()
		end			
	end
end

------------------------------------------------------------------------------------------

function item_horde_tpscroll:Consume()
	local caster = self:GetCaster()
	if not caster:HasModifier("modifier_item_horde_travel_boots") and not caster:HasModifier("modifier_item_horde_travel_boots_2") then
		self:SpendCharge(FrameTime())
	end
end

------------------------------------------------------------------------------------------

if modifier_item_horde_tpscroll == nil then modifier_item_horde_tpscroll = class({}) end

------------------------------------------------------------------------------------------

function modifier_item_horde_tpscroll:IsHidden()		return true end
function modifier_item_horde_tpscroll:IsPurgable()		return false end
function modifier_item_horde_tpscroll:RemoveOnDeath()	return false end
function modifier_item_horde_tpscroll:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end

------------------------------------------------------------------------------------------

function modifier_item_horde_tpscroll:OnCreated(params)
	if IsServer() then
		self.parent = self:GetParent()
		self.tEnd = params.endTime
		self:StartIntervalThink(0.1)
	end
end

------------------------------------------------------------------------------------------

function modifier_item_horde_tpscroll:OnIntervalThink()
	if self.parent:HasItemInInventory("item_horde_tpscroll") then
		local item = self.parent:FindItemInInventory("item_horde_tpscroll")
		if item:IsCooldownReady() then
			self:Destroy()
		else
			local remaining = math.max(self.tEnd - GameRules:GetGameTime(), 0)
			item:EndCooldown()
			item:StartCooldown(remaining)
		end
	end
end

------------------------------------------------------------------------------------------

if modifier_item_horde_tpscroll_active == nil then modifier_item_horde_tpscroll_active = class({}) end

function modifier_item_horde_tpscroll_active:IsHidden()			return false end
function modifier_item_horde_tpscroll_active:IsPurgable()		return false end
function modifier_item_horde_tpscroll_active:RemoveOnDeath()	return false end
function modifier_item_horde_tpscroll_active:GetAttributes()	return MODIFIER_ATTRIBUTE_NONE end
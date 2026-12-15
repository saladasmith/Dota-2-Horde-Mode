LinkLuaModifier("modifier_generic_out_of_world", 			"generic/modifier_generic_out_of_world", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_travel_3", 			"items/item_boots_of_travel_3", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_boots_of_travel_3_passive", 	"items/item_boots_of_travel_3", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_tpscroll_active", 		"items/item_horde_tpscroll", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------

slot_color = {}

slot_color[0] = Vector( 0, 0, 1 )
slot_color[1] = Vector( 0, 1, 1 )
slot_color[2] = Vector( 1, 0, 1 )
slot_color[3] = Vector( 1, 1, 0 )
slot_color[4] = Vector( 1, 0, 0 ) 

-- why can't i have the same colors though


if item_boots_of_travel_3 == nil then item_boots_of_travel_3 = class({}) end

function item_boots_of_travel_3:Precache( context )
    PrecacheResource("particle", "particles/items2_fx/teleport_start.vpcf", context )
    PrecacheResource("particle", "particles/items2_fx/teleport_end.vpcf", context)
end


function item_boots_of_travel_3:GetIntrinsicModifierName()
	return "modifier_item_boots_of_travel_3_passive" 
end

function item_boots_of_travel_3:GetAbilityTextureName()
	return "item_boots_of_travel_3" 
end

function item_boots_of_travel_3:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	self.position = self:GetCursorPosition()

	if target then
		if target == caster then
			self.position = Vector(-6868.074219, -6848.320801, 549.840820)
		else
			self.position = target:GetAbsOrigin()
		end
	end


	local duration = self:GetChannelTime()
	if caster == nil then
        return
    end
    local particle_cast = "particles/items2_fx/teleport_start.vpcf"
    local particle_cast_2 = "particles/items2_fx/teleport_end.vpcf"

    if caster.tpStartFx ~= nil then
    	particle_cast = caster.tpStartFx
    	particle_cast_2 = caster.tpEndFx
    end

    caster:StartGesture(ACT_DOTA_TELEPORT)



    self.effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_ABSORIGIN, self:GetCaster() )
    ParticleManager:SetParticleControl(self.effect_cast, 2, slot_color[caster:GetPlayerOwnerID()]) 

    self.dummy = CreateUnitByName("npc_dota_treant_eyes", self.position + Vector(0,0,0), false, caster, caster, caster:GetTeamNumber())
    self.effect_cast_2 = ParticleManager:CreateParticle(particle_cast_2, PATTACH_CUSTOMORIGIN, caster)
	ParticleManager:SetParticleControl(self.effect_cast_2, 0, self.dummy:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.effect_cast_2, 1, self.dummy:GetAbsOrigin())
	ParticleManager:SetParticleControl(self.effect_cast_2, 2, slot_color[caster:GetPlayerOwnerID()])
	ParticleManager:SetParticleControlEnt(self.effect_cast_2, 3, caster, PATTACH_CUSTOMORIGIN, "attach_hitloc", self.dummy:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.effect_cast_2, 4, Vector(1,0,0))
	ParticleManager:SetParticleControl(self.effect_cast_2, 5, self.dummy:GetAbsOrigin())
	


    self.dummy:AddNewModifier(caster, self, "modifier_generic_out_of_world", {duration = self.duration})
    self.dummy:SetDayTimeVisionRange(self:GetSpecialValueFor("vision_radius"))
    self.dummy:SetNightTimeVisionRange(self:GetSpecialValueFor("vision_radius"))

    local mPos = self.dummy:GetAbsOrigin()
    MinimapEvent(caster:GetTeamNumber(), caster, mPos.x, mPos.y, DOTA_MINIMAP_EVENT_TEAMMATE_TELEPORTING, self:GetChannelTime())

    
    local sound_leaving = "Portal.Loop_Disappear"
    local sound_arrival = "Portal.Loop_Appear"
	EmitSoundOn( sound_leaving, caster )
	EmitSoundOn( sound_arrival, self.dummy )

	caster:AddNewModifier(caster, self, "modifier_item_horde_tpscroll_active", {duration = self:GetChannelTime()})
end 


function item_boots_of_travel_3:OnChannelFinish( bInterrupted )
	local caster = self:GetCaster()
	StopSoundOn("Portal.Loop_Disappear", caster)
	StopSoundOn("Portal.Loop_Appear", self.dummy)
	UTIL_Remove(self.dummy)
	caster:RemoveGesture(ACT_DOTA_TELEPORT)
	caster:StartGesture(ACT_DOTA_TELEPORT_END)

	if caster:HasModifier("modifier_item_horde_tpscroll_active") then
		caster:RemoveModifierByName("modifier_item_horde_tpscroll_active")
	end
	

	if bInterrupted then
		ParticleManager:DestroyParticle(self.effect_cast, true)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
		ParticleManager:DestroyParticle(self.effect_cast_2, true)
		ParticleManager:ReleaseParticleIndex(self.effect_cast_2)

		self:EndCooldown()
		self:StartCooldown((self:GetCooldown(self:GetLevel()) / 2) * caster:GetCooldownReduction()) 
	else
		ParticleManager:DestroyParticle(self.effect_cast, false)
		ParticleManager:ReleaseParticleIndex(self.effect_cast)
		ParticleManager:DestroyParticle(self.effect_cast_2, false)
		ParticleManager:ReleaseParticleIndex(self.effect_cast_2)

		EmitSoundOnLocationWithCaster(caster:GetAbsOrigin(), "Portal.Hero_Disappear", caster)

		FindClearSpaceForUnit(caster, self.position, true)
		EmitSoundOnLocationWithCaster( caster:GetAbsOrigin(), "Portal.Hero_Appear", caster )
		caster:AddNewModifier(caster, self, "modifier_item_boots_of_travel_3", {duration = self:GetSpecialValueFor("buff_duration")})
	end


	if caster.lastOrderWhileTP ~= nil then
		ExecuteOrderFromTable(caster.lastOrderWhileTP)
		caster.lastOrderWhileTP = nil
	end
end

--------------------------------------------------------------------------------

modifier_item_boots_of_travel_3_passive = class({})

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3_passive:IsHidden()			return true end
function modifier_item_boots_of_travel_3_passive:IsPurgable()		return false end
function modifier_item_boots_of_travel_3_passive:RemoveOnDeath()	return false end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3_passive:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nMoveSpeed = hAbility:GetSpecialValueFor("bonus_movement_speed")
	self.nAttackSpeed = hAbility:GetSpecialValueFor("bonus_attack_speed")
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3_passive:DeclareFunctions()
	local hFunctions = {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_UNIQUE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
	}

	return hFunctions
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3_passive:GetModifierMoveSpeedBonus_Special_Boots()
	return self.nMoveSpeed
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3_passive:GetModifierAttackSpeedBonus_Constant()
	return self.nAttackSpeed
end

--------------------------------------------------------------------------------

modifier_item_boots_of_travel_3 = class({})

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:OnCreated(kv)
	local hAbility = self:GetAbility()

	self.nMoveSpeed = hAbility:GetSpecialValueFor("buff_move_speed")
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:OnDestroy()
	if IsServer() then
		local hParent = self:GetParent()
		local vOrigin = hParent:GetAbsOrigin()

		GridNav:DestroyTreesAroundPoint(vOrigin, 300, false)
		FindClearSpaceForUnit(hParent, vOrigin, true)
	end
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_LIMIT,
	}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:CheckState()
	return {[MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true}
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:GetModifierIgnoreMovespeedLimit()
	return 1
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:GetModifierMoveSpeed_Limit()
	return 1000
end

--------------------------------------------------------------------------------

function modifier_item_boots_of_travel_3:GetModifierMoveSpeedBonus_Percentage()
	return self.nMoveSpeed
end
----------------------------------------------------------------------------
--								DEATH WARD 								  --
--				Credits to Dota IMBA for the base ability 				  --
----------------------------------------------------------------------------
LinkLuaModifier("modifier_death_ward_lua", 			"heroes/hero_witch_doctor/witch_doctor_horde_death_ward", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_death_ward_lua_caster", 	"heroes/hero_witch_doctor/witch_doctor_horde_death_ward", LUA_MODIFIER_MOTION_NONE)

witch_doctor_horde_death_ward = class({})

function witch_doctor_horde_death_ward:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_attack.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_skull.vpcf", context )
end

-------------------------------------------

function witch_doctor_horde_death_ward:GetBehavior()
	if self:GetSpecialValueFor("no_channel") == 1 then
		return DOTA_ABILITY_BEHAVIOR_POINT
	end

	return self.BaseClass.GetBehavior(self)
end

-------------------------------------------

function witch_doctor_horde_death_ward:OnSpellStart()
	if IsServer() then
		local vPosition = self:GetCursorPosition()
		
		self.death_ward = self:CreateWard(vPosition)
		self.death_ward:EmitSound("Hero_WitchDoctor.Death_WardBuild")
		self.dance = nil
	end
end

-------------------------------------------

function witch_doctor_horde_death_ward:CreateWard(vPosition)
	local hCaster = self:GetCaster()
	local damage = self:GetSpecialValueFor("damage")

	local death_ward = CreateUnitByName("npc_dota_witch_doctor_death_ward_horde", vPosition, true, hCaster, hCaster, hCaster:GetTeam())

	if self:GetSpecialValueFor("replicate_items") > 0 then
		death_ward:ModifyIntellect(hCaster:GetBaseIntellect())
		death_ward:ModifyAgility(hCaster:GetBaseAgility())
		death_ward:ModifyStrength(hCaster:GetBaseStrength())

		for i = 0, DOTA_ITEM_SLOT_6 do
			local hItem = hCaster:GetItemInSlot(i)
			if hItem ~= nil then
				death_ward:AddItemByName(hItem:GetName())
			end
		end

		local hNeutralItem = hCaster:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
		if hNeutralItem then
			death_ward:AddItemByName(hNeutralItem:GetName())
		end
	end

	Timers:CreateTimer(FrameTime(), function()
		ResolveNPCPositions(vPosition, 128)
	end)

	death_ward:SetControllableByPlayer(hCaster:GetPlayerID(), true)
	death_ward:SetOwner(hCaster)
	death_ward:SetBaseAttackTime(self:GetSpecialValueFor("base_attack_time"))
	local death_ward_mod = death_ward:AddNewModifier(hCaster, self, "modifier_death_ward_lua", {duration = self:GetChannelTime()})
	
	
	death_ward:SetBaseDamageMax( damage )
	death_ward:SetBaseDamageMin( damage )
	-- For Attack-order
	self.mod_caster = hCaster:AddNewModifier(hCaster, self, "modifier_death_ward_lua_caster", {duration = self:GetChannelTime()})
	self.mod_caster.death_ward_mod = death_ward_mod
	local index = DoUniqueString("index")
	death_ward.index = index
	self[index] = death_ward
	return death_ward
end

function witch_doctor_horde_death_ward:GetCastAnimation()
	if self:GetSpecialValueFor("no_channel") < 1 then
		return ACT_DOTA_CAST_ABILITY_1_END
	end
end

function witch_doctor_horde_death_ward:GetChannelAnimation()
	if self.dance then return ACT_DOTA_VICTORY end
end

function witch_doctor_horde_death_ward:OnChannelFinish()
	if IsServer() then
		StopSoundOn("Hero_WitchDoctor.Death_WardBuild", self.death_ward)
		UTIL_Remove(self.death_ward)
		if self.mod_caster then self.mod_caster:Destroy() end
	end
end

function witch_doctor_horde_death_ward:OnProjectileHit_ExtraData(target, vLocation, ExtraData)
	if not target then
		return 0
	end
	
	if self[ExtraData.index] then
		if not self[ExtraData.index]:IsNull() then
			self[ExtraData.index]:PerformAttack(target, false, true, true, true, false, false, RollPseudoRandom(self:GetSpecialValueFor("bonus_accuracy"), self))

			if ExtraData.bounces_left >= 0 then
				ExtraData.bounces_left = ExtraData.bounces_left - 1
				ExtraData[tostring(target:GetEntityIndex())] = 1
				self:CreateBounceAttack(target, ExtraData)
			end
		end
	end
end

function witch_doctor_horde_death_ward:CreateBounceAttack(originalTarget, extraData)
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), originalTarget:GetAbsOrigin(), nil, self:GetSpecialValueFor("bounce_radius"), self:GetAbilityTargetTeam(), self:GetAbilityTargetType(), self:GetAbilityTargetFlags(), FIND_CLOSEST, false)
	local target = originalTarget
	for _,enemy in pairs(enemies) do
		if extraData[tostring(enemy:GetEntityIndex())] ~= 1 and not enemy:IsAttackImmune() and extraData.bounces_left > 0 then
			extraData[tostring(enemy:GetEntityIndex())] = 1
			local projectile = {
				Target = enemy,
				Source = originalTarget,
				Ability = self,
				EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_attack.vpcf",
				bDodgable = true,
				bProvidesVision = false,
				iMoveSpeed = 1500,
				iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_HITLOCATION,
				ExtraData = extraData
			}
			ProjectileManager:CreateTrackingProjectile(projectile)
			break
		end
	end
	EmitSoundOn("Hero_Jakiro.Attack" ,originalTarget)
end

-------------------------------------------
modifier_death_ward_lua_caster = class({})
function modifier_death_ward_lua_caster:IsDebuff() return false end
function modifier_death_ward_lua_caster:IsHidden() return true end
function modifier_death_ward_lua_caster:IsPurgable() return false end
function modifier_death_ward_lua_caster:IsPurgeException() return false end
function modifier_death_ward_lua_caster:IsStunDebuff() return false end
function modifier_death_ward_lua_caster:RemoveOnDeath() return true end
-------------------------------------------
modifier_death_ward_lua = class({})
function modifier_death_ward_lua:IsDebuff() return false end
function modifier_death_ward_lua:IsHidden() return true end
function modifier_death_ward_lua:IsPurgable() return false end
function modifier_death_ward_lua:IsPurgeException() return false end
function modifier_death_ward_lua:IsStunDebuff() return false end
function modifier_death_ward_lua:RemoveOnDeath() return true end
-------------------------------------------

function modifier_death_ward_lua:OnCreated()
	self.wardParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_ward_skull.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControlEnt(self.wardParticle, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetParent():GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.wardParticle, 2, self:GetParent():GetAbsOrigin())

	self.attack_range_bonus	=	self:GetAbility():GetSpecialValueFor("attack_range") - self:GetParent():Script_GetAttackRange()

	if IsServer() then
		self:StartIntervalThink(self:GetAbility():GetSpecialValueFor("base_attack_time"))
	end
end

function modifier_death_ward_lua:OnDestroy()
	if IsServer() then
		if self:GetAbility():GetSpecialValueFor("no_channel") == 1 then
			StopSoundOn("Hero_WitchDoctor.Death_WardBuild", self:GetParent())
			if self:GetAbility().mod_caster and not self:GetAbility().mod_caster:IsNull() then self:GetAbility().mod_caster:Destroy() end
			UTIL_Remove(self:GetParent())
		end
		--self:GetAbility()[self:GetParent().index] = nil
	end
end

function modifier_death_ward_lua:OnIntervalThink()
	if IsServer() then
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local bounces = hAbility:GetSpecialValueFor("bounces")
		local range = hParent:Script_GetAttackRange()
		if self.attack_target then
			if not ((((self.attack_target:GetAbsOrigin() - hParent:GetAbsOrigin()):Length2D()) <= range) and UnitFilter( self.attack_target, hAbility:GetAbilityTargetTeam(), hAbility:GetAbilityTargetType(), hAbility:GetAbilityTargetFlags(), self:GetCaster():GetTeamNumber()) == 0) then
				self.attack_target =  nil
			end
		end
		if not self.attack_target then
			local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), hParent:GetAbsOrigin(), nil, range, hAbility:GetAbilityTargetTeam(), hAbility:GetAbilityTargetType(), hAbility:GetAbilityTargetFlags(), FIND_ANY_ORDER, false)
			self.attack_target = units[1]
		end
		if self.attack_target then
			local projectile =
				{
					Target = self.attack_target,
					Source = hParent,
					Ability = hAbility,
					EffectName = "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_attack.vpcf",
					bDodgable = true,
					bProvidesVision = false,
					iMoveSpeed = hParent:GetProjectileSpeed(),
					iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,
					ExtraData = {index = hParent.index, bounces_left = bounces, [tostring(self.attack_target:GetEntityIndex())] = 1, bIsTalentWard = hParent.bIsTalentWard}
				}
			EmitSoundOn("Hero_WitchDoctor_Ward.Attack", hParent)
			ProjectileManager:CreateTrackingProjectile(projectile)
		end
	end
end

function modifier_death_ward_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
	}
end


function modifier_death_ward_lua:GetModifierAttackRangeBonus()
	return self.attack_range_bonus
end

function modifier_death_ward_lua:CheckState()
	local state = {
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_MUTED] = true,
	}
	return state
end

LinkLuaModifier("modifier_horde_death_ward_switcheroo", 				"heroes/hero_witch_doctor/witch_doctor_horde_voodoo_switcheroo", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_witch_doctor_horde_voodoo_switcheroo", 		"heroes/hero_witch_doctor/witch_doctor_horde_voodoo_switcheroo", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_witch_doctor_horde_voodoo_switcheroo_shard", 	"heroes/hero_witch_doctor/witch_doctor_horde_voodoo_switcheroo", LUA_MODIFIER_MOTION_NONE)

------------------------------------------------------------------------------

witch_doctor_horde_voodoo_switcheroo = class({})

------------------------------------------------------------------------------

function witch_doctor_horde_voodoo_switcheroo:Precache( context )
    PrecacheResource("particle", "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_attack.vpcf", context)
    PrecacheResource("particle", "particles/units/heroes/hero_witchdoctor/witchdoctor_ward_skull.vpcf", context )
end

------------------------------------------------------------------------------

function witch_doctor_horde_voodoo_switcheroo:OnSpellStart()
	local hCaster = self:GetCaster()
	local vPosition = hCaster:GetAbsOrigin()
	local hDeathWardAbility = hCaster:FindAbilityByName("witch_doctor_horde_death_ward")


	if not hDeathWardAbility then
		local hHeroes = HeroList:GetAllHeroes()
		for _, hAlly in pairs(hHeroes) do
			if hAlly:GetName() == "npc_dota_hero_witch_doctor" then
				hDeathWardAbility = hAlly:FindAbilityByName("witch_doctor_horde_death_ward")
				break
			end
		end
	end

	if not hDeathWardAbility or hDeathWardAbility:GetLevel() < 1 then
		return
	end

	self.hDeathWardAbility = hDeathWardAbility

	hCaster:AddNewModifier(hCaster, self, "modifier_witch_doctor_horde_voodoo_switcheroo", {duration = self:GetSpecialValueFor("duration")+0.1})

	self.death_ward = self:CreateWard(vPosition, hDeathWardAbility)
	EmitSoundOn("Hero_WitchDoctor.Death_WardBuild", hCaster)
end

------------------------------------------------------------------------------

function witch_doctor_horde_voodoo_switcheroo:CreateWard(vPosition, hDeathWardAbility)
	local hCaster = self:GetCaster()
	local flDamage = hDeathWardAbility:GetSpecialValueFor("damage")
	local flDuration = self:GetSpecialValueFor("duration")

	local hWard = CreateUnitByName("npc_dota_witch_doctor_death_ward_horde", vPosition, true, hCaster, hCaster, hCaster:GetTeamNumber())

	if hCaster:HasTalent("special_bonus_unique_witch_doctor_items") then
		hWard:ModifyIntellect(hCaster:GetBaseIntellect())
		hWard:ModifyAgility(hCaster:GetBaseAgility())
		hWard:ModifyStrength(hCaster:GetBaseStrength())

		for i = 0, DOTA_ITEM_SLOT_6 do
			local hItem = hCaster:GetItemInSlot(i)
			if hItem ~= nil then
				hWard:AddItemByName(hItem:GetName())
			end
		end

		local hNeutralItem = hCaster:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
		if hNeutralItem then
			hWard:AddItemByName(hNeutralItem:GetName())
		end
	end

	-- Set on a clear space
	Timers:CreateTimer(FrameTime(), function()
		ResolveNPCPositions(vPosition, 128)
	end)

	hWard:SetControllableByPlayer(hCaster:GetPlayerID(), true)
	hWard:SetBaseAttackTime( self:GetSpecialValueFor("base_attack_time") )	
	hWard:SetBaseDamageMax( flDamage )
	hWard:SetBaseDamageMin( flDamage )

	-- For Attack-order
	self.mod_caster = hCaster:AddNewModifier(hCaster, hDeathWardAbility, "modifier_death_ward_lua_caster", {duration = flDuration})
	self.mod_caster.death_ward_mod = hWard:AddNewModifier(hCaster, self, "modifier_horde_death_ward_switcheroo", {duration = flDuration})
	local index = DoUniqueString("index")
	hWard.index = index
	self[index] = hWard

	self:ScheduleRemoval(hWard)

	return hWard
end

------------------------------------------------------------------------------

function witch_doctor_horde_voodoo_switcheroo:ScheduleRemoval(hWard)
	Timers:CreateTimer(self:GetSpecialValueFor("duration"), function()
		StopSoundOn("Hero_WitchDoctor.Death_WardBuild", self:GetCaster())
		UTIL_Remove(hWard)
		if self.mod_caster and not self.mod_caster:IsNull() then self.mod_caster:Destroy() end
	end)
end

------------------------------------------------------------------------------

function witch_doctor_horde_voodoo_switcheroo:OnProjectileHit_ExtraData(target, vLocation, ExtraData)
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

------------------------------------------------------------------------------

function witch_doctor_horde_voodoo_switcheroo:CreateBounceAttack(originalTarget, extraData)
	local hDeathWardAbility = self.hDeathWardAbility
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), originalTarget:GetAbsOrigin(), nil, hDeathWardAbility:GetSpecialValueFor("bounce_radius"), hDeathWardAbility:GetAbilityTargetTeam(), hDeathWardAbility:GetAbilityTargetType(), hDeathWardAbility:GetAbilityTargetFlags(), FIND_CLOSEST, false)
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

------------------------------------------------------------------------------

modifier_horde_death_ward_switcheroo = class({})
function modifier_horde_death_ward_switcheroo:IsHidden() 		return true end
function modifier_horde_death_ward_switcheroo:RemoveOnDeath() 	return true end

------------------------------------------------------------------------------

function modifier_horde_death_ward_switcheroo:OnCreated(kv)
	if not IsServer() then return end
	local hParent = self:GetParent()
	local hCaster = PlayerResource:GetSelectedHeroEntity(hParent:GetPlayerOwnerID())

	local hDeathWardAbility = self:GetAbility().hDeathWardAbility

	self.wardParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_ward_skull.vpcf", PATTACH_POINT_FOLLOW, hParent)
	ParticleManager:SetParticleControlEnt(self.wardParticle, 0, hParent, PATTACH_POINT_FOLLOW, "attach_attack1", hParent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControl(self.wardParticle, 2, hParent:GetAbsOrigin())

	self.attack_range_bonus	= hDeathWardAbility:GetSpecialValueFor("attack_range") - hParent:Script_GetAttackRange()


	self:StartIntervalThink(hDeathWardAbility:GetSpecialValueFor("base_attack_time"))
end

------------------------------------------------------------------------------

function modifier_horde_death_ward_switcheroo:OnDestroy()
	if IsServer() then
		--self:GetCaster():FindAbilityByName("witch_doctor_horde_death_ward")[self:GetParent().index] = nil
	end
end

------------------------------------------------------------------------------

function modifier_horde_death_ward_switcheroo:OnIntervalThink()
	if IsServer() then
		local hCaster = self:GetCaster()
		local hParent = self:GetParent()
		local hAbility = self:GetAbility()
		local hDeathWardAbility = hAbility.hDeathWardAbility

		local bounces = hDeathWardAbility:GetSpecialValueFor("bounces")
		local range = hParent:Script_GetAttackRange()
		
		if self.attack_target then
			if not ((((self.attack_target:GetAbsOrigin() - hParent:GetAbsOrigin()):Length2D()) <= range) and UnitFilter( self.attack_target, hDeathWardAbility:GetAbilityTargetTeam(), hDeathWardAbility:GetAbilityTargetType(), hDeathWardAbility:GetAbilityTargetFlags(), hCaster:GetTeamNumber()) == 0) then
				self.attack_target =  nil
			end
		end

		if not self.attack_target then
			local units = FindUnitsInRadius(hCaster:GetTeamNumber(), hParent:GetAbsOrigin(), nil, range, hDeathWardAbility:GetAbilityTargetTeam(), hDeathWardAbility:GetAbilityTargetType(), hDeathWardAbility:GetAbilityTargetFlags(), FIND_ANY_ORDER, false)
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

------------------------------------------------------------------------------

function modifier_horde_death_ward_switcheroo:DeclareFunctions()
	return {MODIFIER_PROPERTY_ATTACK_RANGE_BONUS}
end

------------------------------------------------------------------------------

function modifier_horde_death_ward_switcheroo:GetModifierAttackRangeBonus()
	return self.attack_range_bonus
end

------------------------------------------------------------------------------

function modifier_horde_death_ward_switcheroo:CheckState()
	return {
		[MODIFIER_STATE_ATTACK_IMMUNE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_MUTED] = true,
	}
end

------------------------------------------------------------------------------

modifier_witch_doctor_horde_voodoo_switcheroo = class({})

------------------------------------------------------------------------------

function modifier_witch_doctor_horde_voodoo_switcheroo:IsHidden()			return true end
function modifier_witch_doctor_horde_voodoo_switcheroo:IsPurgable()			return false end
function modifier_witch_doctor_horde_voodoo_switcheroo:IsPurgeException()	return false end
function modifier_witch_doctor_horde_voodoo_switcheroo:IsHidden()			return true end

------------------------------------------------------------------------------

function modifier_witch_doctor_horde_voodoo_switcheroo:OnCreated(kv)
	if IsServer() then
		local nSwitchFx = ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_shard_switcheroo_cast.vpcf", PATTACH_CUSTOMORIGIN, nil)
		ParticleManager:SetParticleControl(nSwitchFx, 0, self:GetParent():GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(nSwitchFx)
		self:GetParent():AddNoDraw()
	end
end

------------------------------------------------------------------------------

function modifier_witch_doctor_horde_voodoo_switcheroo:OnDestroy()
	if IsServer() then
		ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_witchdoctor/witchdoctor_shard_switcheroo_end.vpcf", PATTACH_ABSORIGIN, self:GetParent()))
		self:GetParent():RemoveNoDraw()
	end
end

------------------------------------------------------------------------------

function modifier_witch_doctor_horde_voodoo_switcheroo:CheckState()
	return {
		[MODIFIER_STATE_NOT_ON_MINIMAP] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_MUTED] = true,
		[MODIFIER_STATE_SILENCED] = true,
	}
end
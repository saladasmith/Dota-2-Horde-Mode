LinkLuaModifier( "modifier_snapfire_horde_lil_shredder_buff", 	"heroes/hero_snapfire/snapfire_horde_lil_shredder", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_snapfire_horde_lil_shredder_debuff", "heroes/hero_snapfire/snapfire_horde_lil_shredder", LUA_MODIFIER_MOTION_NONE )

snapfire_horde_lil_shredder = class({})

-------------------------------------------------------------------------------------------------------------------------

function snapfire_horde_lil_shredder:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_snapfire/hero_snapfire_shells_buff.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_snapfire/hero_snapfire_shells_projectile.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_sniper/sniper_headshot_slow.vpcf", context)
	PrecacheResource("particle", "particles/items2_fx/medallion_of_courage_b.vpcf", context)
end

-------------------------------------------------------------------------------------------------------------------------

function snapfire_horde_lil_shredder:Spawn()
	if IsServer() then
		self:InitCustomTexture()
		self.pShells = "particles/units/heroes/hero_snapfire/hero_snapfire_shells_buff.vpcf"
		self.pProjectile = "particles/units/heroes/hero_snapfire/hero_snapfire_shells_projectile.vpcf"
		self.pHit = "particles/units/heroes/hero_sniper/sniper_headshot_slow.vpcf"
	end
end

-------------------------------------------------------------------------------------------------------------------------

function snapfire_horde_lil_shredder:GetAbilityTextureName()
	return self:GetCustomTexture()
end

-------------------------------------------------------------------------------------------------------------------------

function snapfire_horde_lil_shredder:OnUpgrade()
	local hShredder = self:GetCaster():FindAbilityByName("snapfire_lil_shredder")

	if hShredder then hShredder:SetLevel(self:GetLevel()) end
end

--------------------------------------------------------------------------------

function snapfire_horde_lil_shredder:CosmeticChanged()
	local CustomEffects = CustomNetTables:GetTableValue("player_table", self:GetAbilityName())
	if CustomEffects and CustomEffects.texture then
		self.pShells = sIconToEffectPath[CustomEffects.texture][1]
		self.pProjectile = sIconToEffectPath[CustomEffects.texture][2]
		self.pHit = sIconToEffectPath[CustomEffects.texture][3]
	end
end

--------------------------------------------------------------------------------

function snapfire_horde_lil_shredder:OnSpellStart()
	local hCaster = self:GetCaster()
	local flDuration = self:GetSpecialValueFor("buff_duration_tooltip")

	hCaster:AddNewModifier(hCaster, self, "modifier_snapfire_horde_lil_shredder_buff", {duration = flDuration, pShells = self.pShells, pProjectile = self.pProjectile, pHit = self.pHit})

	if hCaster:GetName() == "npc_dota_hero_snapfire" then
		EmitSoundOnEntityForPlayer("HordeSnapfire.LilShredderCast", hCaster, hCaster:GetPlayerOwnerID())
	end
end

--------------------------------------------------------------------------------

modifier_snapfire_horde_lil_shredder_buff = class({})

function modifier_snapfire_horde_lil_shredder_buff:IsPurgable()		return true end
function modifier_snapfire_horde_lil_shredder_buff:IsHidden()		return self:GetStackCount() <= 0 end
--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:OnCreated(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nAttacks = hAbility:GetSpecialValueFor("buffed_attacks")
	self.nAttackSpeed = hAbility:GetSpecialValueFor("attack_speed_bonus")
	self.nAttackRange = hAbility:GetSpecialValueFor("attack_range_bonus")
	self.flAttackTime = hAbility:GetSpecialValueFor("base_attack_time")
	self.flDebuffDuration = hAbility:GetSpecialValueFor("armor_duration")

	if IsServer() then
		self.AttackDamage = hAbility:GetSpecialValueFor("damage") + hAbility:GetSpecialValueFor("damage_pct") / 100 * ((hParent:GetBaseDamageMin() + hParent:GetBaseDamageMax()) / 2)
		self.pProjectile = kv.pProjectile
		self.pHit = kv.pHit
		self.AttackRecords = {}
		self:SetStackCount(self.nAttacks)
		EmitSoundOn("Hero_Snapfire.ExplosiveShells.Cast", hParent)

		local nShredderFX = ParticleManager:CreateParticle(kv.pShells, PATTACH_ABSORIGIN_FOLLOW, hParent)

		if kv.pShells == "particles/units/heroes/hero_snapfire/hero_snapfire_shells_buff.vpcf" then
			ParticleManager:SetParticleControlEnt(nShredderFX, 3, hParent, PATTACH_POINT_FOLLOW, "attach_vent_01_fx", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nShredderFX, 4, hParent, PATTACH_POINT_FOLLOW, "attach_vent_02_fx", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nShredderFX, 5, hParent, PATTACH_POINT_FOLLOW, "attach_hitloc", hParent:GetAbsOrigin(), true)
		else
			ParticleManager:SetParticleControlEnt(nShredderFX, 1, hParent.snap_armor, PATTACH_POINT_FOLLOW, "attach_cartridge_l", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nShredderFX, 2, hParent.snap_armor, PATTACH_POINT_FOLLOW, "attach_cartridge_r", hParent:GetAbsOrigin(), true)

			ParticleManager:SetParticleControlEnt(nShredderFX, 3, hParent.snap_armor, PATTACH_POINT_FOLLOW, "attach_exhaust_lrg_l", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nShredderFX, 4, hParent.snap_armor, PATTACH_POINT_FOLLOW, "attach_exhaust_lrg_r", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nShredderFX, 5, hParent.snap_armor, PATTACH_POINT_FOLLOW, "attach_exhaust_mid_l", hParent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(nShredderFX, 6, hParent.snap_armor, PATTACH_POINT_FOLLOW, "attach_exhaust_mid_r", hParent:GetAbsOrigin(), true)
		end
		self:AddParticle(nShredderFX, false, false, -1, false, false)
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:OnRefresh(kv)
	local hAbility = self:GetAbility()
	local hParent = self:GetParent()

	self.nAttacks = hAbility:GetSpecialValueFor("buffed_attacks")
	self.nAttackSpeed = hAbility:GetSpecialValueFor("attack_speed_bonus")
	self.nAttackRange = hAbility:GetSpecialValueFor("attack_range_bonus")
	self.flAttackTime = hAbility:GetSpecialValueFor("base_attack_time")
	self.flDebuffDuration = hAbility:GetSpecialValueFor("armor_duration")

	if IsServer() then
		self.AttackDamage = hAbility:GetSpecialValueFor("damage") + hAbility:GetSpecialValueFor("damage_pct") / 100 * ((hParent:GetBaseDamageMin() + hParent:GetBaseDamageMax()) / 2)
		self:SetStackCount(self.nAttacks)
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:OnDestroy()
	if IsServer() then
		StopSoundOn("Hero_Snapfire.ExplosiveShells.Cast", self:GetParent())
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ATTACK,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
		MODIFIER_PROPERTY_PROJECTILE_NAME,
		MODIFIER_PROPERTY_OVERRIDE_ATTACK_DAMAGE,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
	}
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:OnAttack( params )
	if IsServer() then
		local hAttacker = params.attacker
		local hTarget = params.target

		if not hAttacker or hAttacker ~= self:GetParent() or not hTarget then
			return 0
		end

		if self:GetStackCount() <= 0 then
			return 0
		end

		self.AttackRecords[params.record] = true

		EmitSoundOn("Hero_Snapfire.ExplosiveShellsBuff.Attack", hAttacker)

		if self:GetStackCount() > 0 and not params.no_attack_cooldown then
			self:DecrementStackCount()

			if hAttacker:HasTalent("special_bonus_unique_snapfire_8") then
				local nAttacksLeft = hAttacker:GetTalentValue("special_bonus_unique_snapfire_8")
				local hEnemies = FindUnitsInRadius(hAttacker:GetTeamNumber(), hAttacker:GetAbsOrigin(), nil, hAttacker:Script_GetAttackRange(), DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_NOT_ATTACK_IMMUNE, 0, false)
				for _, hEnemy in pairs(hEnemies) do
					if hEnemy ~= hTarget then
						hAttacker:PerformAttack(hEnemy, false, true, true, false, true, false, false)
						nAttacksLeft = nAttacksLeft - 1
						if nAttacksLeft == 0 then
							break
						end
					end
				end
			end

		end
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:OnAttackLanded( params )
	if self.AttackRecords[params.record] then
		local hTarget = params.target
		local hAttacker = self:GetParent()

		if not hTarget or not hAttacker then
			return 0
		end

		hTarget:AddNewModifier(hAttacker, self:GetAbility(), "modifier_snapfire_horde_lil_shredder_debuff", {duration = self.flDebuffDuration, pHit = self.pHit})

		EmitSoundOn("Hero_Snapfire.ExplosiveShellsBuff.Target", hTarget)
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:OnAttackRecordDestroy( params )
	if self.AttackRecords[params.record] then
		self.AttackRecords[params.record] = nil

		if next(self.AttackRecords) == nil and self:GetStackCount() <= 0 then
			self:Destroy()
		end
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:GetModifierProjectileName()
	if self:GetStackCount() > 0 then
		return self.pProjectile
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:GetModifierOverrideAttackDamage()
	if IsServer() then
		if self:GetStackCount() > 0 then
			return self.AttackDamage
		end
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:GetModifierAttackRangeBonus()
	if self:GetStackCount() > 0 then
		return self.nAttackRange
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:GetModifierAttackSpeedBonus_Constant()
	if self:GetStackCount() > 0 then
		return self.nAttackSpeed
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_buff:GetModifierBaseAttackTimeConstant()
	if self:GetStackCount() > 0 then
		return self.flAttackTime
	end
end

--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

modifier_snapfire_horde_lil_shredder_debuff = class({})

function modifier_snapfire_horde_lil_shredder_debuff:IsPurgable()	return true end
--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_debuff:OnCreated(kv)
	local hAbility = self:GetAbility()
	self.nArmorPerStack = hAbility:GetSpecialValueFor("armor_reduction_per_attack") * -1

	if IsServer() then
		self:SetStackCount(1)

		local nHitFX = ParticleManager:CreateParticle(kv.pHit, PATTACH_OVERHEAD_FOLLOW, self:GetParent())
		self:AddParticle(nHitFX, false, false, -1, false, true)
	end
end


--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_debuff:OnRefresh(kv)
	if IsServer() then
		self:IncrementStackCount()
	end
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_debuff:DeclareFunctions()
	local funcs =
	{
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
	}

	return funcs
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_debuff:GetModifierPhysicalArmorBonus()
	return self.nArmorPerStack * self:GetStackCount()
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_debuff:GetEffectName()
	return "particles/items2_fx/medallion_of_courage_b.vpcf"
end

--------------------------------------------------------------------------------

function modifier_snapfire_horde_lil_shredder_debuff:GetEffectAttachType()
	return PATTACH_OVERHEAD_FOLLOW
end

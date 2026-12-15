sunstrike_enhancer					= sunstrike_enhancer or class({})
modifier_cataclysm_thinker			= modifier_cataclysm_thinker or class({})
modifier_sunstrike_enhancer			= modifier_sunstrike_enhancer or class({})
modifier_sunstrike_spirit			= modifier_sunstrike_spirit or class({})

-----------------------------------------------------------------------------------------------------

LinkLuaModifier("cataclysm_modifier",						"heroes/hero_invoker/sunstrike_enhancer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_sunstrike_enhancer", 				"heroes/hero_invoker/sunstrike_enhancer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_sun_strike_lua_thinker", 	"heroes/hero_invoker/sunstrike_enhancer", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_sunstrike_spirit", 				"heroes/hero_invoker/sunstrike_enhancer", LUA_MODIFIER_MOTION_NONE )

-----------------------------------------------------------------------------------------------------

function sunstrike_enhancer:Precache( context )
	PrecacheResource("particle", "particles/units/heroes/hero_invoker/invoker_sun_strike_team.vpcf", context )
    PrecacheResource("particle", "particles/units/heroes/hero_invoker/invoker_sun_strike.vpcf", context )
end


-----------------------------------------------------------------------------------------------------

function sunstrike_enhancer:Spawn()
    if IsServer() then
        self:SetLevel(1)
    end
end

-----------------------------------------------------------------------------------------------------


function sunstrike_enhancer:GetIntrinsicModifierName()
	return "modifier_sunstrike_enhancer"
end

-----------------------------------------------------------------------------------------------------

---------------------------------------------------
-- Cataclysm Modifier -- Check on Sunstrike Cast --
---------------------------------------------------

function modifier_sunstrike_enhancer:IsHidden()	return true end

--------------------------------------------------------------------------------

function modifier_sunstrike_enhancer:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_FULLY_CAST,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

--------------------------------------------------------------------------------

function modifier_sunstrike_enhancer:OnTakeDamage(event)
	if IsClient() or event.attacker ~= self:GetParent() or not event.inflictor then return end

	local hAbility = event.inflictor
	local hTarget = event.unit
	
	if hAbility ~= self:GetAbility() and hAbility:GetName() ~= "invoker_sun_strike" then return end

	if not hTarget:IsHero() and not hTarget:IsConsideredHero() and not hTarget:IsHordeBoss() then return end

	local hSunstrike = self:GetParent():FindAbilityByName("invoker_sun_strike")

	if hSunstrike:GetSpecialValueFor("create_forged_spirit_on_hero_damage") > 0 then
		self:CreateForgeSpirit(hTarget)
	end
end

--------------------------------------------------------------------------------

function modifier_sunstrike_enhancer:CreateForgeSpirit(hTarget)
	local hCaster = self:GetCaster()
	local hForgeSpiritAbility = hCaster:FindAbilityByName("invoker_forge_spirit")
	local nExortLevel = hCaster:FindAbilityByName("invoker_exort"):GetLevel()
	local nQuasLevel = hCaster:FindAbilityByName("invoker_quas"):GetLevel()

	local nDamage = hForgeSpiritAbility:GetLevelSpecialValueFor("spirit_damage", nExortLevel)
	local nHealth = hForgeSpiritAbility:GetLevelSpecialValueFor("spirit_hp", nQuasLevel)
	local flDuration = hForgeSpiritAbility:GetLevelSpecialValueFor("spirit_duration", nQuasLevel)
	
	local vPosition = hTarget:GetAbsOrigin() + RandomVector(150)
	local vDirection = vPosition - hTarget:GetAbsOrigin()
	vDirection.z = 0
	vDirection:Normalized()

	local hSpirit = CreateUnitByName("npc_dota_invoker_forged_spirit", vPosition, true, hCaster, hCaster, hCaster:GetTeamNumber())
	hSpirit:SetControllableByPlayer(hCaster:GetPlayerID(), true)
	hSpirit:SetForwardVector(vDirection)

	hSpirit:SetBaseDamageMin(nDamage)
	hSpirit:SetBaseDamageMax(nDamage)
	hSpirit:SetMaxHealth(nHealth)
	hSpirit:SetBaseMaxHealth(nHealth)
	hSpirit:SetHealth(nHealth)


	hSpirit:AddNewModifier(hCaster, self, "modifier_kill", {duration = flDuration})
	hSpirit:AddNewModifier(hCaster, hForgeSpiritAbility, "modifier_sunstrike_spirit", {duration = flDuration})

	EmitSoundOn("Hero_Invoker.ForgeSpirit", hSpirit)
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle("particles/units/heroes/hero_venomancer/venomancer_ward_cast.vpcf", PATTACH_ABSORIGIN, hWard))

	hSpirit:CalculateGenericBonuses()
end

--------------------------------------------------------------------------------

function modifier_sunstrike_enhancer:OnAbilityFullyCast(keys)
	if not keys.unit then
		return 0
	end

	if (keys.unit == self:GetParent() or keys.unit:GetName() == "npc_dota_hero_rubick" or keys.unit:GetName() == "npc_dota_hero_morphling") and keys.ability:GetName() == "invoker_sun_strike" and keys.ability:GetCursorTarget() and keys.unit:HasScepter() then
		keys.unit:AddNewModifier(self:GetParent(), self:GetAbility(), "cataclysm_modifier", {duration = self:GetAbility():GetSpecialValueFor("duration")})
		keys.ability:EndCooldown()
		keys.ability:StartCooldown(60*keys.unit:GetCooldownReduction())
	end
end

--------------------------------------------------------------------------------

cataclysm_modifier = cataclysm_modifier or class ({})

--------------------------------------------------------------------------------

function cataclysm_modifier:IsPurgable()
	return false
end

--------------------------------------------------------------------------------

function cataclysm_modifier:OnCreated(table)
	if IsClient() then return end
	self.count = {}
	self.parent = self:GetParent()
	local hSunstrike = self.parent:FindAbilityByName("invoker_sun_strike")

	self.radius = hSunstrike:GetSpecialValueFor("area_of_effect")
	self.damage = hSunstrike:GetSpecialValueFor("damage")
	self.delay = hSunstrike:GetSpecialValueFor("delay")
	self.vision_dist = hSunstrike:GetSpecialValueFor("vision_distance")
	self.vision_dur = hSunstrike:GetSpecialValueFor("vision_duration")

	local interval = self:GetAbility():GetSpecialValueFor("interval")
	self.singleMax = self:GetAbility():GetSpecialValueFor("singleMax")

	self:StartIntervalThink(interval)
end

--------------------------------------------------------------------------------

function cataclysm_modifier:OnRefresh(table)
	self.count = nil
	self.count = {}
end

--------------------------------------------------------------------------------

function cataclysm_modifier:OnIntervalThink()
	local seeker = FindUnitsInRadius(
		self.parent:GetTeamNumber(),	
		self.parent:GetOrigin(),	
		nil,	
		1200,	--range
		DOTA_UNIT_TARGET_TEAM_ENEMY,	
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,	
		0, -- order
		false
	)
	for _,enemy in pairs(seeker) do
		if self.count[enemy] == nil then self.count[enemy] = 0 end
	end

	if #seeker > 0 then
		local target = self:GetRandomUnique(seeker)
		while self.count[target] > self.singleMax-1 and #seeker > 1 do
			local id = tablefind(seeker,target)
			table.remove(seeker, id)
			target = self:GetRandomUnique(seeker)
		end

		if self.count[target] > self.singleMax-1 and #seeker < 2 then return end

		self.count[target] = self.count[target] + 1
		-- create modifier thinker
		CreateModifierThinker(
			self:GetParent(),
			self:GetParent():FindAbilityByName("invoker_sun_strike"),
			"modifier_invoker_sun_strike_lua_thinker",
			{ duration = self.delay },
			target:GetAbsOrigin(),
			self:GetParent():GetTeamNumber(),
			false
		)
		-- create vision
		AddFOWViewer( self.parent:GetTeamNumber(), target:GetAbsOrigin(), self.vision_dist, self.vision_dur, false )
	end
end

--------------------------------------------------------------------------------

function cataclysm_modifier:GetRandomUnique( Array, BlacklistValues, bRemoveFromTable )
	if Array == nil then
		return nil
	end
	local Candidate = nil
	local nIndex = 1
	for i=1,#Array do
		nIndex = RandomInt(1,#Array)
		Candidate = Array[ nIndex ]
		if BlacklistValues == nil or not TableContainsValue( BlacklistValues, Candidate ) then	
			break
		end
	end

	if bRemoveFromTable == true then
		table.remove( Array, nIndex )
	end

	return Candidate
end


modifier_invoker_sun_strike_lua_thinker = class({})

--------------------------------------------------------------------------------

function modifier_invoker_sun_strike_lua_thinker:IsHidden() 	return true end
function modifier_invoker_sun_strike_lua_thinker:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_invoker_sun_strike_lua_thinker:OnCreated( kv )
	if IsClient() then return end
	local lvl = self:GetCaster():FindAbilityByName("invoker_exort"):GetLevel()
	self.damage = self:GetAbility():GetLevelSpecialValueFor("damage", lvl)
	self.radius = self:GetAbility():GetSpecialValueFor("area_of_effect")
	
	self:PlayEffects1()
end

function modifier_invoker_sun_strike_lua_thinker:OnDestroy( kv )
	if IsServer() then
		-- Damage enemies
		local damageTable = {
			-- victim = target,
			attacker = self:GetCaster(),
			-- damage = self.damage,
			damage_type = DAMAGE_TYPE_PURE,
			ability = self:GetAbility(), --Optional.
		}

		local enemies = FindUnitsInRadius(
			self:GetCaster():GetTeamNumber(),	-- int, your team number
			self:GetParent():GetOrigin(),	-- point, center point
			nil,	-- handle, cacheUnit. (not known)
			self.radius,	-- float, radius. or use FIND_UNITS_EVERYWHERE
			DOTA_UNIT_TARGET_TEAM_ENEMY,	-- int, team filter
			DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,	-- int, type filter
			DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,	-- int, flag filter
			0,	-- int, order filter
			false	-- bool, can grow cache
		)

		for _,enemy in pairs(enemies) do
			damageTable.victim = enemy
			damageTable.damage = self.damage/#enemies
			ApplyDamage(damageTable)
		end

		-- Play effects
		self:PlayEffects2()

		-- remove thinker
		UTIL_Remove( self:GetParent() )
	end
end

--------------------------------------------------------------------------------

function modifier_invoker_sun_strike_lua_thinker:PlayEffects1()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	local nSunStrikeTeamFX = ParticleManager:CreateParticleForTeam("particles/units/heroes/hero_invoker/invoker_sun_strike_team.vpcf", PATTACH_WORLDORIGIN, hCaster, hCaster:GetTeamNumber())
	ParticleManager:SetParticleControl(nSunStrikeTeamFX, 0, hParent:GetOrigin())
	ParticleManager:SetParticleControl(nSunStrikeTeamFX, 1, Vector(self.radius, 0, 0))
	ParticleManager:ReleaseParticleIndex(nSunStrikeTeamFX)

	EmitSoundOnLocationForAllies(hParent:GetOrigin(), "Hero_Invoker.SunStrike.Charge", hCaster)
end

--------------------------------------------------------------------------------

function modifier_invoker_sun_strike_lua_thinker:PlayEffects2()
	local hCaster = self:GetCaster()
	local hParent = self:GetParent()

	local nSunStrikeFX = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_sun_strike.vpcf", PATTACH_WORLDORIGIN, hCaster)
	ParticleManager:SetParticleControl(nSunStrikeFX, 0, hParent:GetOrigin())
	ParticleManager:SetParticleControl(nSunStrikeFX, 1, Vector(self.radius, 0, 0 ))
	ParticleManager:ReleaseParticleIndex(nSunStrikeFX)

	EmitSoundOnLocationWithCaster(hParent:GetOrigin(), "Hero_Invoker.SunStrike.Ignite", hCaster)
end

--------------------------------------------------------------------------------

function tablefind(tab,el)
    for index, value in pairs(tab) do
        if value == el then
            return index
        end
    end
end

--------------------------------------------------------------------------------

function modifier_sunstrike_spirit:IsHidden() 	return true end
function modifier_sunstrike_spirit:IsPurgable()	return false end

--------------------------------------------------------------------------------

function modifier_sunstrike_spirit:OnCreated( kv )
	local hAbility = self:GetAbility()
	local hCaster = self:GetCaster()

	local nExortLevel = hCaster:FindAbilityByName("invoker_exort"):GetLevel()
	local nQuasLevel = hCaster:FindAbilityByName("invoker_quas"):GetLevel()

	self.nMana = hAbility:GetLevelSpecialValueFor("spirit_mana", nExortLevel)
	self.nArmor = hAbility:GetLevelSpecialValueFor("spirit_armor", nExortLevel)
	self.nAttackRange = hAbility:GetLevelSpecialValueFor("spirit_attack_range", nQuasLevel)
end

--------------------------------------------------------------------------------

function modifier_sunstrike_spirit:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS,
		MODIFIER_PROPERTY_MANA_BONUS
	}
end

--------------------------------------------------------------------------------

function modifier_sunstrike_spirit:GetModifierManaBonus()
	return self.nMana - 5
end

--------------------------------------------------------------------------------

function modifier_sunstrike_spirit:GetModifierPhysicalArmorBonus()
	return self.nArmor
end

--------------------------------------------------------------------------------

function modifier_sunstrike_spirit:GetModifierAttackRangeBonus()
	return self.nAttackRange
end
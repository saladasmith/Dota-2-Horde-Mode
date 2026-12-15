item_watchers_gaze = class({})
LinkLuaModifier( "modifier_item_watchers_gaze", "items/neutral/item_watchers_gaze", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------

function item_watchers_gaze:Precache( context )
	PrecacheResource( "particle", "particles/units/heroes/hero_medusa/medusa_stone_gaze_cast.vpcf", context )
	PrecacheResource( "particle", "particles/units/heroes/hero_medusa/medusa_stone_gaze_active.vpcf", context )
end


--------------------------------------------------------------------------------

function item_watchers_gaze:OnSpellStart()
	if IsServer() then
		local hCaster = self:GetCaster()
		local vision_cone = self:GetSpecialValueFor( "vision_cone" )
		local FacingFX = {}

		local nFXIndex = ParticleManager:CreateParticle( "particles/units/heroes/hero_medusa/medusa_stone_gaze_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster )
		ParticleManager:SetParticleControlEnt( nFXIndex, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetOrigin(), true )
		Timers:CreateTimer(2, function()
			ParticleManager:DestroyParticle(nFXIndex, false)
			ParticleManager:ReleaseParticleIndex( nFXIndex )
		end)
		
		EmitSoundOn("WatchersGaze.Cast", hCaster)

		local enemies = FindUnitsInRadius( hCaster:GetTeamNumber(), hCaster:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
		for _,enemy in pairs( enemies ) do
			if enemy ~= nil then
				local vToTarget = enemy:GetOrigin() - hCaster:GetOrigin()
				vToTarget = vToTarget:Normalized()
				local flDirectionDot = DotProduct( vToTarget, hCaster:GetForwardVector() )
				local flAngle = 180 * math.acos( flDirectionDot ) / math.pi
				if flAngle < 60 then
					FacingFX[enemy:entindex()] = ParticleManager:CreateParticle( "particles/units/heroes/hero_medusa/medusa_stone_gaze_facing.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy )
					ParticleManager:SetParticleControlEnt( FacingFX[enemy:entindex()], 1, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", hCaster:GetOrigin(), true )
				end
			end
			
		end


		Timers:CreateTimer(self:GetSpecialValueFor("initial_delay"), function()
			for _, nFX in pairs (FacingFX) do
				ParticleManager:DestroyParticle(nFX, false)
				ParticleManager:ReleaseParticleIndex(nFX)
			end

			local hEnemies = FindUnitsInRadius( hCaster:GetTeamNumber(), hCaster:GetOrigin(), nil, 800, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, 0, false )
			for _, enemy in pairs( hEnemies ) do
				if enemy ~= nil then
					local vToTarget = enemy:GetOrigin() - hCaster:GetOrigin()
					vToTarget = vToTarget:Normalized()
					local flDirectionDot = DotProduct( vToTarget, hCaster:GetForwardVector() )
					local flAngle = 180 * math.acos( flDirectionDot ) / math.pi
					if flAngle < 60 then
						local nImpactFX = ParticleManager:CreateParticle("particles/units/heroes/hero_medusa/medusa_stone_gaze_impact.vpcf", PATTACH_ABSORIGIN, enemy)
						ParticleManager:ReleaseParticleIndex(nImpactFX)
						enemy:AddNewModifier( hCaster, self, "modifier_medusa_stone_gaze_stone", {duration = self:GetSpecialValueFor( "stone_duration" ) } )
						EmitSoundOn( "WatchersGaze.Target" ,enemy )
					end
				end
				
			end
		end)

	end
end

--------------------------------------------------------------------------------

function item_watchers_gaze:GetIntrinsicModifierName()
	return "modifier_item_watchers_gaze"
end


--------------------------------------------------------------------------------

modifier_item_watchers_gaze = class({})

------------------------------------------------------------------------------

function modifier_item_watchers_gaze:IsHidden() 
	return true
end

--------------------------------------------------------------------------------

function modifier_item_watchers_gaze:IsPurgable()
	return false
end
----------------------------------------

function modifier_item_watchers_gaze:OnCreated( kv )
	self.bonus_stats = self:GetAbility():GetSpecialValueFor( "bonus_stats" )
	self.bonus_physical_damage = self:GetAbility():GetSpecialValueFor("bonus_physical_damage")
end

----------------------------------------

function modifier_item_watchers_gaze:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
	}
	return funcs
end

----------------------------------------

function modifier_item_watchers_gaze:GetModifierBonusStats_Strength( params )
	return self.bonus_stats
end

----------------------------------------

function modifier_item_watchers_gaze:GetModifierBonusStats_Agility( params )
	return self.bonus_stats
end

----------------------------------------

function modifier_item_watchers_gaze:GetModifierBonusStats_Intellect( params )
	return self.bonus_stats
end

----------------------------------------

function modifier_item_watchers_gaze:GetModifierPreAttack_BonusDamage( params )
	return self.bonus_physical_damage
end

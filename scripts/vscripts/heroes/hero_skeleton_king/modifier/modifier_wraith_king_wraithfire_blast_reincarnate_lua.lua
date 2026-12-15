modifier_wraith_king_wraithfire_blast_reincarnate_lua = class({})

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_reincarnate_lua:IsHidden() return true end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_reincarnate_lua:DeclareFunctions()
	return {MODIFIER_EVENT_ON_DEATH}
end

--------------------------------------------------------------------------------

function modifier_wraith_king_wraithfire_blast_reincarnate_lua:OnDeath( params )
	if IsClient() then return end
	local hUnit = params.unit
	local hCaster = self:GetCaster()

	if not hUnit or not hCaster or hUnit ~= hCaster then
		return 0
	end

	local hAbility = hCaster:FindAbilityByName("skeleton_king_reincarnation")

	if not hAbility or (hAbility:GetSpecialValueFor("trigger_wraithfire_blast") < 1) then
		return 0
	end
	
	local target = hCaster
	local projectile_speed = self:GetAbility():GetSpecialValueFor("blast_speed")
	local projectile_name = "particles/units/heroes/hero_skeletonking/skeletonking_hellfireblast.vpcf"
	local bolt_aoe = 900

	local enemies = FindUnitsInRadius(hCaster:GetTeam(), target:GetOrigin(), nil, bolt_aoe, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	EmitSoundOn( "Hero_SkeletonKing.Hellfire_Blast", hCaster)
	print("woooooo")
	
	for _, enemy in pairs(enemies) do
		ProjectileManager:CreateTrackingProjectile({
			EffectName = projectile_name,
			Ability = self:GetAbility(),
			iMoveSpeed = projectile_speed,
			Source = hCaster,
			Target = enemy,
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2
		})				
	end

end

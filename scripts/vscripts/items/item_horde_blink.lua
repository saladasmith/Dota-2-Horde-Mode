if item_horde_blink == nil then item_horde_blink = class({}) end
item_horde_blink_2 = item_horde_blink
item_horde_blink_3 = item_horde_blink

------------------------------------------------------------------------------------------------------

function item_horde_blink:Precache(context)
	PrecacheResource("particle", "particles/econ/events/ti6/blink_dagger_start_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/blink_dagger_start_wm07.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/blink_dagger_start_fm06.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/blink_dagger_start_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/blink_dagger_ti8_start.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/blink_dagger_ti9_start.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/blink_dagger_start_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/blink_dagger_spring_2021_start.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/blink_dagger_fall_2021_start.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/blink/blink_dagger_start_fall2022.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/blink_dagger_start_ti6_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/blink/blink_dagger_start_wm07_lvl2_imitation.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/blink/blink_dagger_start_fm06_lvl2_imitation.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/blink_dagger_start_ti7_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/blink_dagger_ti8_start_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/blink_dagger_ti9_start_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/blink_dagger_start_ti10_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/blink_dagger_spring_2021_start_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/blink_dagger_fall_2021_start_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/blink/blink_dagger_fall_2022_start.vpcf", context)


	PrecacheResource("particle", "particles/econ/events/ti6/blink_dagger_end_ti6.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/winter_major_2017/blink_dagger_end_wm07.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_major_2016/blink_dagger_end_fm06.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/blink_dagger_end_ti7.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/blink_dagger_ti8_end.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/blink_dagger_ti9_end.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/blink_dagger_end_ti10.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/blink_dagger_spring_2021_end.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/blink_dagger_fall_2021_end.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/blink/blink_dagger_end_fall2022_lv0.vpcf", context)

	PrecacheResource("particle", "particles/econ/events/ti6/blink_dagger_end_ti6_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/blink/blink_dagger_end_wm07_lvl2_imitation.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/blink/blink_dagger_end_fm06_lvl2_imitation.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti7/blink_dagger_end_ti7_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti8/blink_dagger_ti8_end_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti9/blink_dagger_ti9_lvl2_end.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/ti10/blink_dagger_end_ti10_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/spring_2021/blink_dagger_spring_2021_end_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2021/blink_dagger_fall_2021_end_lvl2.vpcf", context)
	PrecacheResource("particle", "particles/econ/events/fall_2022/blink/blink_dagger_end_fall2022.vpcf", context)
end

------------------------------------------------------------------------------------------------------

function item_horde_blink:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()
	local point = self:GetCursorPosition()
	local startPoint = caster:GetAbsOrigin()


	local startPfx = "particles/items_fx/blink_dagger_start.vpcf"
	local endPfx = "particles/items_fx/blink_dagger_end.vpcf"

	if caster.blinkStartFx ~= nil then
		startPfx = caster.blinkStartFx
		endPfx = caster.blinkEndFx
	end

	EmitSoundOn("DOTA_Item.BlinkDagger.Activate", caster)


	local nFXStart = ParticleManager:CreateParticle(startPfx, PATTACH_CUSTOMORIGIN, nil)
	ParticleManager:SetParticleControl(nFXStart, 0, startPoint)
	ParticleManager:ReleaseParticleIndex(nFXStart )

	if target and not target:IsNull() then 
		if target == caster then
			self:PanicBlink()
		else
			point = target:GetAbsOrigin()
			self:Blink(point, startPoint)
		end
	else
		self:Blink(point, startPoint)
	end

	ProjectileManager:ProjectileDodge( caster )
	ParticleManager:ReleaseParticleIndex(ParticleManager:CreateParticle(endPfx, PATTACH_ABSORIGIN_FOLLOW, caster))
end

------------------------------------------------------------------------------------------------------

function item_horde_blink:PanicBlink()
	local caster = self:GetCaster()
	local blink_range = self:GetSpecialValueFor("blink_range")
	local blink_range_clamp = self:GetSpecialValueFor("blink_range_clamp")
	local fountain_position = Vector(-6868.074219, -6848.320801, 549.840820)
	local dist = (caster:GetAbsOrigin() - fountain_position):Length2D()

	if  dist <= blink_range then
		FindClearSpaceForUnit(caster, fountain_position, true)
		if dist >= blink_range_clamp then
			EmitSoundOn("DOTA_Item.BlinkDagger.NailedIt", caster)
		end
	else
		self:Blink(fountain_position, caster:GetAbsOrigin())
	end

end

------------------------------------------------------------------------------------------------------

function item_horde_blink:Blink(position, startPoint)
	local caster = self:GetCaster()
	local blink_range = self:GetSpecialValueFor("blink_range")
	local blink_range_clamp = self:GetSpecialValueFor("blink_range_clamp")
	local dist = (caster:GetAbsOrigin() - position):Length2D()
	
	if dist <= blink_range then
		FindClearSpaceForUnit(caster, position, true)
		if dist >= blink_range_clamp then
			EmitSoundOn("DOTA_Item.BlinkDagger.NailedIt", caster)
		end
	else
		local clamped_point = (position - startPoint):Normalized() * blink_range_clamp + startPoint
		FindClearSpaceForUnit(caster, clamped_point, true)
	end
end
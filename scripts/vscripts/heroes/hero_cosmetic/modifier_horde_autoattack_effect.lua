
modifier_horde_autoattack_effect = class({})

function modifier_horde_autoattack_effect:IsHidden()		return true end
function modifier_horde_autoattack_effect:IsPurgable() 		return false end
function modifier_horde_autoattack_effect:IsPermanent() 	return true end
function modifier_horde_autoattack_effect:RemoveOnDeath() 	return false end

function modifier_horde_autoattack_effect:DeclareFunctions()
	local funcs = {
		MODIFIER_EVENT_ON_ATTACK
	}

	return funcs
end

function modifier_horde_autoattack_effect:OnAttack(params)
	if params.attacker ~= self:GetParent() or not params.attacker:IsRangedAttacker() then return end
	local attacker = params.attacker
	local sequence = attacker:GetSequence()
	local attachOn = 1
	local heroName = attacker:GetName()
	if heroName == "npc_dota_hero_gyrocopter" and params.no_attack_cooldown then return end
	local particle_modifier = "particles/battlepass/attack_modifier/attack_modifier_ti9_linear.vpcf"

	if base_attack_identifier[heroName] and (not self:HasItemModifiers() or attacker:HasModifier("modifier_dark_willow_shadow_realm_buff")) then
		particle_modifier = string.gsub(particle_modifier, "linear", base_attack_identifier[heroName])
	end

	if string.find(sequence, "2") then
		attachOn = 2
	end


	if attachments[heroName] and attachments[heroName][sequence] then
		attachOn = attachments[heroName][sequence]
	end

	--print(sequence .. " : " .. attachOn)

	local proj = {
		EffectName = particle_modifier,
		Source = attacker,
		Target = params.target,
		iMoveSpeed = attacker:GetProjectileSpeed(),
		bDodgeable = true,
		bReplaceExisting = false,
		iSourceAttachment = attachOn,
	}
	ProjectileManager:CreateTrackingProjectile(proj)
end

function modifier_horde_autoattack_effect:HasItemModifiers()
	local parent = self:GetParent()
	if parent:HasModifier("modifier_item_horde_volatile_desolator")
	or parent:HasModifier("modifier_item_horde_infernal_desolator")
	or parent:HasModifier("modifier_item_desolator_2")
	or parent:HasModifier("modifier_item_horde_desolator")
	or parent:HasModifier("modifier_item_horde_eye_of_skadi")
	or parent:HasModifier("modifier_item_cursed_rapier_curse") then
		return true
	end
	return false
end


attachments = {
	["npc_dota_hero_crystal_maiden"] = {
		["cm_attack2_anim"] = 1
	},
	["npc_dota_hero_silencer"] = {
		["attack2_anim"] = 1
	},
	["npc_dota_hero_pugna"] = {
		["attack2_anim"] = 1
	},
	["npc_dota_hero_warlock"] = {
		["warlock_attack2_anim"] = 1
	},
	["npc_dota_hero_disruptor"] = {
		["attack2_anim"] = 1
	},
	["npc_dota_hero_obsidian_destroyer"] = {
		["attack2_anim"] = 1
	},
	["npc_dota_hero_templar_assassin"] = {
		["attack_L_anim"] = 2,
		["attack_01_anim"] = 2,
		["lanaya_attack_var2_anim"] = 1
	},
	["npc_dota_hero_gyrocopter"] = {
		["attack_othergun_anim"] = 2
	},
	["npc_dota_hero_keeper_of_the_light"] = {
		["baseAttack2"] = 1
	},
	["npc_dota_hero_snapfire"] = {
		["snapfire_attack_right_fast"] = 2
	},
	["npc_dota_hero_storm_spirit"] = {
		["attack_2_anim"] = 1
	},
	["npc_dota_hero_leshrac"] = {
		["attack_lhand_anim"] = 2
	},
	["npc_dota_hero_dazzle"] = {
		["attack_02_anim"] = 1
	},
	["npc_dota_hero_lina"] = {
		["attack2_anim"] = 1,
		["attack1_anim"] = 2 -- pepeg 
	},
	["npc_dota_hero_troll_warlord"] = {
		["tw_attack_ranged_alt_anim"] = 2
	},
	["npc_dota_hero_bane"] = {
		["attack_alt_anim"] = 2
	}
}

base_attack_identifier = {
	["npc_dota_hero_jakiro"] = 			"025025",
	["npc_dota_hero_furion"] = 			"025025",
	["npc_dota_hero_tinker"] = 			"025025",
	["npc_dota_hero_venomancer"] = 		"025025",
	["npc_dota_hero_viper"] = 			"025025",
	["npc_dota_hero_windrunner"] = 		"025025",
	["npc_dota_hero_drow_ranger"] = 	"0125015",
	["npc_dota_hero_lion"] = 			"0125015",
	["npc_dota_hero_queenofpain"] = 	"0125015",
	["npc_dota_hero_grimstroke"] = 		"01250125",
	["npc_dota_hero_nevermore"] = 		"01250125",
	["npc_dota_hero_death_prophet"] = 	"0205",
	["npc_dota_hero_skywrath_mage"] = 	"0205",
	["npc_dota_hero_enchantress"] = 	"02503",
	["npc_dota_hero_huskar"] = 			"02505",
	["npc_dota_hero_puck"] = 			"0503",
	["npc_dota_hero_dark_willow"] = 	"0503",
	["npc_dota_hero_medusa"] = 			"0202",
	["npc_dota_hero_mirana"] = 			"01025",
	["npc_dota_hero_techies"] = 		"0203",
	["npc_dota_hero_troll_warlord"] = 	"0208",
	["npc_dota_hero_weaver"] = 			"025035",
	["npc_dota_hero_witch_doctor"] = 	"015035",
	["npc_dota_hero_batrider"] = 		"035025"
}
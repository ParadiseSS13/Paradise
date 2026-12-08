RESTRICT_TYPE(/datum/ui_module/admin/secrets_panel)

#define CATEGORY_DEBUG "Debug"
#define CATEGORY_IC "IC Events"
#define CATEGORY_OOC "OOC Events"

#define SECTION_GAME "Game"
#define SECTION_BOMBS "Bombs"
#define SECTION_LISTS "Lists"
#define SECTION_POWER "Power"
#define SECTION_SEC "Security Level Elevated"
#define SECTION_CODER "Coder Secrets"
#define SECTION_TEAMS "Teams"
#define SECTION_SEC_LEVEL "Change Security Level"
#define SECTION_WEATHER "Create Weather"
#define SECTION_REINFORCE "Reinforce Station"
#define SECTION_THUNDERDOME "Thunderdome"
#define SECTION_CLOTHING "Clothing"
#define SECTION_TDM "TDM"
#define SECTION_ROUNDEND "Round-enders"
#define SECTION_MISC "Misc"
#define SECTION_SHUTTLES "Shuttles"

/datum/ui_module/admin/secrets_panel
	name = "Admin Secrets"
	var/list/tabs = list(CATEGORY_DEBUG, CATEGORY_IC, CATEGORY_OOC)
	/// All buttons in display order. Map of button ID -> list("tab", "section", "label", "verb", "args").
	var/list/buttons

/datum/ui_module/admin/secrets_panel/ui_interact(mob/user, datum/tgui/ui = null)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SecretsPanel", name)
		ui.open()

/datum/ui_module/admin/secrets_panel/proc/add_button(tab, section, label, verb_type, list/verb_args)
	var/id = "[verb_type]"
	// this just ensures button IDs are unique, doesn't get parsed out or anything (for e.g. sec levels)
	if(length(verb_args))
		id += ":[verb_args.Join(",")]"
	buttons[id] = list("tab" = tab, "section" = section, "label" = label, "verb" = verb_type, "args" = verb_args)

/datum/ui_module/admin/secrets_panel/proc/build_buttons()
	buttons = list()

	add_button(CATEGORY_DEBUG, SECTION_GAME,  "Show AI Laws", /datum/user_verb/check_ai_laws)
	add_button(CATEGORY_DEBUG, SECTION_GAME,  "Show Game Mode", /datum/user_verb/secret_show_game_mode)
	add_button(CATEGORY_DEBUG, SECTION_GAME,  "Show Crew Manifest", /datum/user_verb/secret_show_crew_manifest)
	add_button(CATEGORY_DEBUG, SECTION_GAME,  "Show current traitors and objectives", /datum/user_verb/check_antagonists)
	add_button(CATEGORY_DEBUG, SECTION_GAME,  "Show code phrases and responses", /datum/user_verb/secret_show_code_phrases)
	add_button(CATEGORY_DEBUG, SECTION_GAME,  "Set Night Shift Mode", /datum/user_verb/secret_set_night_shift)
	add_button(CATEGORY_DEBUG, SECTION_BOMBS, "Toggle bomb cap", /datum/user_verb/secret_set_bomb_cap)
	add_button(CATEGORY_DEBUG, SECTION_LISTS, "Show last signalers", /datum/user_verb/secret_list_signalers)
	add_button(CATEGORY_DEBUG, SECTION_LISTS, "Show last law changes", /datum/user_verb/secret_list_law_changes)
	add_button(CATEGORY_DEBUG, SECTION_LISTS, "List DNA (Blood)", /datum/user_verb/secret_list_dna)
	add_button(CATEGORY_DEBUG, SECTION_LISTS, "List Fingerprints", /datum/user_verb/secret_list_fingerprints)
	add_button(CATEGORY_DEBUG, SECTION_POWER, "Break all lights", /datum/user_verb/secret_break_all_lights)
	add_button(CATEGORY_DEBUG, SECTION_POWER, "Fix all lights", /datum/user_verb/secret_fix_all_lights)
	add_button(CATEGORY_DEBUG, SECTION_POWER, "Make all areas powered", /datum/user_verb/secret_power_all_areas)
	add_button(CATEGORY_DEBUG, SECTION_POWER, "Make all areas unpowered", /datum/user_verb/secret_unpower_all_areas)
	add_button(CATEGORY_DEBUG, SECTION_POWER, "Power all SMES", /datum/user_verb/secret_power_all_smes)
	add_button(CATEGORY_DEBUG, SECTION_SEC,   "Change all maintenance doors to engie/brig access only", /datum/user_verb/secret_maint_access_engiebrig)
	add_button(CATEGORY_DEBUG, SECTION_SEC,   "Change all maintenance doors to brig access only", /datum/user_verb/secret_maint_access_brig)
	add_button(CATEGORY_DEBUG, SECTION_SEC,   "Remove cap on security officers", /datum/user_verb/secret_infinite_sec)
	add_button(CATEGORY_DEBUG, SECTION_CODER, "Admin Log", /datum/user_verb/secret_admin_log)

	add_button(CATEGORY_IC, SECTION_TEAMS, "Send SIT - Syndicate Infiltration Team", /datum/user_verb/secret_send_sit)
	add_button(CATEGORY_IC, SECTION_TEAMS, "Send in a Syndie Strike Team", /datum/user_verb/secret_send_syndie_strike_team)
	add_button(CATEGORY_IC, SECTION_TEAMS, "Send in the Deathsquad", /datum/user_verb/secret_send_deathsquad)
	add_button(CATEGORY_IC, SECTION_TEAMS, "Send in a Gimmick Team", /datum/user_verb/secret_send_gimmick_team)

	for(var/level_name in SSsecurity_level.available_levels)
		var/datum/security_level/level = SSsecurity_level.available_levels[level_name]
		add_button(CATEGORY_IC, SECTION_SEC_LEVEL, level.name, /datum/user_verb/secret_set_security_level, list(level.number_level))

	add_button(CATEGORY_IC, SECTION_WEATHER,   "Weather - Ash Storm", /datum/user_verb/secret_ash_storm)
	add_button(CATEGORY_IC, SECTION_REINFORCE, "Move the Gamma Armory", /datum/user_verb/secret_move_gamma_armory)
	add_button(CATEGORY_IC, SECTION_REINFORCE, "Disable Fission Reactor Safeties", /datum/user_verb/secret_nuclear_overload)

	add_button(CATEGORY_OOC, SECTION_THUNDERDOME, "Start a Thunderdome match", /datum/user_verb/secret_thunderdome_start)
	add_button(CATEGORY_OOC, SECTION_THUNDERDOME, "Reset Thunderdome to default state", /datum/user_verb/secret_thunderdome_reset)
	add_button(CATEGORY_OOC, SECTION_CLOTHING,    "Remove 'internal' clothing", /datum/user_verb/secret_remove_internal_clothing)
	add_button(CATEGORY_OOC, SECTION_CLOTHING,    "Remove ALL clothing", /datum/user_verb/secret_remove_all_clothing)
	add_button(CATEGORY_OOC, SECTION_TDM,         "Everyone is the traitor", /datum/user_verb/secret_traitor_all)
	add_button(CATEGORY_OOC, SECTION_TDM,         "There can only be one!", /datum/user_verb/secret_only_one)
	add_button(CATEGORY_OOC, SECTION_TDM,         "There can only be me!", /datum/user_verb/secret_only_me)
	add_button(CATEGORY_OOC, SECTION_TDM,         "Dodgeball (TDM)!", /datum/user_verb/secret_only_one_team)
	add_button(CATEGORY_OOC, SECTION_ROUNDEND,    "The floor is lava! (DANGEROUS: extremely lame)", /datum/user_verb/secret_floor_lava)
	add_button(CATEGORY_OOC, SECTION_ROUNDEND,    "The floor is fake-lava! (non-harmful)", /datum/user_verb/secret_fake_lava)
	add_button(CATEGORY_OOC, SECTION_ROUNDEND,    "Turn all humans into monkeys", /datum/user_verb/secret_monkeyize_all)
	add_button(CATEGORY_OOC, SECTION_ROUNDEND,    "Make all items look like guns", /datum/user_verb/secret_fake_guns)
	add_button(CATEGORY_OOC, SECTION_ROUNDEND,    "Warp all Players to Prison", /datum/user_verb/secret_prison_warp)
	add_button(CATEGORY_OOC, SECTION_ROUNDEND,    "Make all players stupid", /datum/user_verb/secret_stupify)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Remove firesuits, grilles, and pods", /datum/user_verb/secret_remove_firesuits_grilles)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Triple AI mode (needs to be used in the lobby)", /datum/user_verb/secret_triple_ai)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Ghost Mode", /datum/user_verb/secret_ghost_mode)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Japanese Animes Mode", /datum/user_verb/secret_animes_mode)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Egalitarian Station Mode", /datum/user_verb/secret_egalitarian_station)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Summon Guns", /datum/user_verb/secret_summon_guns)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Summon Magic", /datum/user_verb/secret_summon_magic)
	add_button(CATEGORY_OOC, SECTION_MISC,        "Roll the Dice", /datum/user_verb/secret_roll_dice)
	add_button(CATEGORY_OOC, SECTION_SHUTTLES,    "Move Ferry", /datum/user_verb/secret_move_ferry)
	add_button(CATEGORY_OOC, SECTION_SHUTTLES,    "Move Mining Shuttle", /datum/user_verb/secret_move_mining_shuttle)
	add_button(CATEGORY_OOC, SECTION_SHUTTLES,    "Move Labor Shuttle", /datum/user_verb/secret_move_labor_shuttle)

/datum/ui_module/admin/secrets_panel/ui_static_data(mob/user)
	if(!buttons)
		build_buttons()

	var/list/visible_buttons = list()
	for(var/id in buttons)
		var/list/button = buttons[id]
		var/datum/user_verb/user_verb = SSuser_verbs.user_verbs_by_type[button["verb"]]
		if(!user_verb || !check_rights_client(user_verb.permissions, FALSE, user.client))
			continue
		visible_buttons += list(list(
			"id" = id,
			"tab" = button["tab"],
			"section" = button["section"],
			"label" = button["label"],
			"tooltip" = user_verb.description,
		))

	return list(
		"tabs" = tabs,
		"buttons" = visible_buttons,
	)

/datum/ui_module/admin/secrets_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(action != "invoke" || !buttons)
		return

	var/list/button = buttons[params["id"]]
	if(!button)
		return
	var/list/verb_args = list(ui.user, button["verb"])
	if(length(button["args"]))
		verb_args += button["args"]
	SSuser_verbs.invoke_verb(arglist(verb_args))

#undef CATEGORY_DEBUG
#undef CATEGORY_IC
#undef CATEGORY_OOC

#undef SECTION_GAME
#undef SECTION_BOMBS
#undef SECTION_LISTS
#undef SECTION_POWER
#undef SECTION_SEC
#undef SECTION_CODER
#undef SECTION_TEAMS
#undef SECTION_SEC_LEVEL
#undef SECTION_WEATHER
#undef SECTION_REINFORCE
#undef SECTION_THUNDERDOME
#undef SECTION_CLOTHING
#undef SECTION_TDM
#undef SECTION_ROUNDEND
#undef SECTION_MISC
#undef SECTION_SHUTTLES

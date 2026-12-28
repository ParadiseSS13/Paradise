GLOBAL_LIST_INIT(robot_verbs_default, list(
	/mob/living/silicon/robot/proc/sensor_mode,
))
GLOBAL_LIST_EMPTY(available_ai_shells)

/mob/living/silicon/robot
	name = "Cyborg"
	real_name = "Cyborg"
	icon = 'icons/mob/robots.dmi'
	icon_state = "Standard"
	base_icon_state = "Standard"
	bubble_icon = "robot"
	universal_understand = TRUE
	deathgasp_on_death = TRUE
	appearance_flags = LONG_GLIDE | PIXEL_SCALE | KEEP_TOGETHER | TILE_BOUND
	blocks_emissive = EMISSIVE_BLOCK_UNIQUE
	hud_type = /datum/hud/robot

	var/sight_mode = 0
	var/custom_name = ""
	var/custom_sprite = FALSE // Due to all the sprites involved, a var for our custom borgs may be best.

	/// Is this borg a shell?
	var/shell = FALSE
	/// Is this shell currently deployed?
	var/deployed = FALSE
	/// The AI deployed to a shell.
	var/mob/living/silicon/ai/mainframe = null
	var/datum/action/innate/undeployment/undeployment_action = new
	// HUD stuff.
	var/atom/movable/screen/hands = null
	var/list/inventory_screens = list()
	var/atom/movable/screen/lamp_button = null
	var/atom/movable/screen/thruster_button = null
	var/atom/movable/screen/pda_button = null

	/// A reference to the type of cyborg it is, i.e. Engineering, Security, Medical etc.
	var/obj/item/robot_module/module = null
	/// The item the borg currently has selected, or null if nothing is selected
	var/obj/item/selected_item
	/// The list of up to 3 items the borg can have "equipped". The contents will either be CYBORG_EMPTY_MODULE for nothing, or the item selected
	var/list/all_active_items = list(CYBORG_EMPTY_MODULE, CYBORG_EMPTY_MODULE, CYBORG_EMPTY_MODULE)

	var/obj/item/radio/borg/radio = null
	var/mob/living/silicon/ai/connected_ai = null
	var/obj/item/stock_parts/cell/cell = null
	var/obj/machinery/camera/camera = null

	/// Components are basically robot organs.
	var/list/components = list()

	/// Used for deconstruction to remember what the robot was constructed out of.
	var/obj/item/robot_parts/robot_suit/robot_suit = null
	/// Used for deconstruction to remember what the robot was constructed out of.
	var/obj/item/mmi/mmi = null

	var/obj/item/pda/silicon/robot/rbPDA = null

	var/datum/wires/robot/wires = null

	/// Is the robot's maintenance panel open?
	var/opened = FALSE
	/// Robot icons that have multiple subvarants.
	var/list/sprites_with_variants = list("Bloodhound", "Landmate", "Standard")
	/// Robot skins with non-default sprites for an open service panel.
	var/list/custom_panel_names = list("Cricket", "Rover")
	/// Robot skins with different sprites for open panels for each module.
	var/list/variable_custom_panels = list("Rover-Serv", "Rover-Medi")
	/// Robot skins with recoloured variants available on multiple modules. They all reuse a single eye sprite.
	var/list/grouped_eye_names = list("Cricket", "Standard")
	/// Has the robot been emagged?
	var/emagged = FALSE
	/// Can the robot be emagged?
	var/is_emaggable = TRUE
	/// Is the robot protected from the visual portion of flashbangs and flashes?
	var/eye_protection = FALSE
	/// Is the robot protected from the audio component of flashbangs? Prevents inflicting confusion.
	var/ear_protection = FALSE
	/// All incoming damage has this number subtracted from it.
	var/damage_protection = 0
	/// Is the robot immune to EMPs?
	var/emp_protection = FALSE
	/// Incoming brute damage is multiplied by this number.
	var/brute_mod = 1
	/// Incoming burn damage is multiplied by this number.
	var/burn_mod = 1
	///If the cyborg is rebooting from stamcrit
	var/rebooting = FALSE
	///If the cyborg is in a charger, or otherwise receiving power from an outside source.
	var/externally_powered = FALSE
	///What the cyborg's maximum slowdown penalty is, if it has one.
	var/slowdown_cap = INFINITY
	var/list/force_modules
	/// Can a robot rename itself with the Namepick verb?
	var/allow_rename = TRUE
	/// Can a robot change it's looks after the module is initialized? Used by syndicate combat borgs.
	var/allow_resprite = FALSE
	/// Has the robot done its one allowed resprite?
	var/done_resprite = FALSE
	/// Setting to TRUE unlocks a borg's Safety Override modules.
	var/weapons_unlock = FALSE
	var/static_radio_channels = FALSE

	var/wiresexposed = FALSE
	/// Is the robot's cover locked?
	var/locked = TRUE
	/// Determines the ID access needed to unlock the robot's cover.
	var/list/req_one_access = list(ACCESS_ROBOTICS)
	/// Used for robot access checks.
	var/list/req_access
	/// Used when generating the number in default robot names.
	var/ident = 0
	//var/list/laws = list()
	var/viewalerts = FALSE
	/// What specialisation the robot has.
	var/modtype = "Default"
	var/datum/effect_system/spark_spread/spark_system //So they can initialize sparks whenever/N
	/// Has the robot's power cell run out of charge?
	var/low_power_mode = FALSE
	/// Determines if the robot tries to sync its laws to a connected AI.
	var/lawupdate = TRUE
	/// Used when locking down a robot to preserve cell charge.
	var/lockcharge
	/// Speed modifier. Positive numbers reduce speed, negative numbers increase it.
	var/speed = 0
	/// If set to TRUE, a robot will not be visible on the robotics control console.
	var/scrambledcodes = FALSE
	/// If set to TRUE, a robot can re-lock its own cover.
	var/can_lock_cover = FALSE
	/// Determines if a robot acts as a mobile security camera that can be observed through security consoles or by an AI.
	var/has_camera = TRUE
	/// If set to TRUE, the robot will be hidden on the PDA messenger list.
	var/pdahide = FALSE
	/// The number of known entities currently accessing the internal camera.
	var/tracking_entities = 0
	/// Determines if the robot is referred to as an "Android", "Robot", or "Cyborg" based on the type of brain inside.
	var/braintype = "Cyborg"
	/// If set to TRUE, the robot's 3 module slots will progressively become unusable as they take damage.
	var/modules_break = TRUE
	/// Is the robot already being charged by a roboticist?
	var/being_charged

	/// Maximum brightness of a robot's headlamp. Set as a var for easy adjusting.
	var/lamp_max = 10
	/// Luminosity of the headlamp. 0 is off. Higher settings than the minimum require power. Increments in steps of 2.
	var/lamp_intensity = 0
	/// Flag for if the headlamp is on cooldown after being forcibly disabled (e.g. by a shadow deamon).
	var/lamp_recharging = FALSE

	/// When the camera moved signal was sent last. Avoid overdoing it.
	var/last_camera_update

	hud_possible = list(SPECIALROLE_HUD, DIAG_STAT_HUD, DIAG_HUD, DIAG_BATT_HUD, DIAG_TRACK_HUD)

	var/default_cell_type = /obj/item/stock_parts/cell/high
	/// Does the robot have ion thrusters installed?
	var/ionpulse = FALSE
	/// Are the robot's ion thrusters activated?
	var/ionpulse_on = FALSE
	/// Does the robot clean dirt under it when it moves onto a tile?
	var/floorbuffer = FALSE

	var/datum/action/item_action/toggle_research_scanner/scanner = null
	var/list/module_actions = list()

	/// If set to TRUE, the robot can see the types and precice quantities of reagents in transparent containers, the % amount of different reagents in opaque containers, and can identify different blood types.
	var/has_advanced_reagent_vision = FALSE

	/// Integer used to determine self-mailing location, used only by drones and saboteur robots.
	var/mail_destination = 1
	var/datum/ui_module/robot_self_diagnosis/self_diagnosis
	var/datum/ui_module/destination_tagger/mail_setter
	silicon_subsystems = list(
		/mob/living/silicon/robot/proc/self_diagnosis,
		/mob/living/silicon/proc/subsystem_law_manager)

/mob/living/silicon/robot/get_cell()
	return cell

/mob/living/silicon/robot/Initialize(mapload, connect_to_AI = TRUE, mob/living/silicon/ai/ai_to_sync_to = null)
	. = ..()
	spark_system = new /datum/effect_system/spark_spread()
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

	add_language("Robot Talk", 1)

	wires = new(src)

	ident = rand(1, 999)
	rename_character(null, get_default_name())
	update_icons()
	update_headlamp()

	radio = new /obj/item/radio/borg(src)

	if(has_camera && !camera)
		camera = new /obj/machinery/camera(src)
		camera.c_tag = real_name
		camera.network = list("SS13","Robots")
		if(wires.is_cut(WIRE_BORG_CAMERA)) // 5 = BORG CAMERA
			camera.turn_off(src, FALSE)

	if(shell)
		var/obj/item/borg/upgrade/ai/board = new(src)
		make_shell(board)

	else if(mmi == null)
		mmi = new /obj/item/mmi/robotic_brain(src)	// Give the borg an MMI if they spawn without for some reason (probably not the correct way to spawn a robotic brain, but it works).
		mmi.icon_state = "boris"

	initialize_components()
	//if(!unfinished)
	// Create all the robot parts.
	for(var/V in components) if(V != "power cell")
		var/datum/robot_component/C = components[V]
		C.install(new C.external_type, FALSE)

	add_robot_verbs()

	// Remove inherited verbs that effectively do nothing for cyborgs, or lead to unintended behaviour.
	remove_verb(src, /mob/living/verb/rest)
	remove_verb(src, /mob/living/verb/mob_sleep)

	// Install a default cell into the borg if none is there yet
	var/datum/robot_component/cell_component = components["power cell"]
	var/obj/item/stock_parts/cell/C = cell || new default_cell_type(src)
	cell_component.install(C)

	init(connect_to_AI, ai_to_sync_to)

	diag_hud_set_borgcell()
	scanner = new(src)
	scanner.Grant(src)
	RegisterSignal(src, COMSIG_MOVABLE_MOVED, PROC_REF(create_trail))
	RegisterSignal(src, COMSIG_ENTERED_BORGCHARGER, PROC_REF(gain_external_power))
	RegisterSignal(src, COMSIG_EXITED_BORGCHARGER, PROC_REF(lose_external_power))

/mob/living/silicon/robot/get_radio()
	return radio

/mob/living/silicon/robot/proc/create_trail(datum/source, atom/oldloc, _dir, forced)
	if(ionpulse_on)
		var/turf/T = get_turf(oldloc)
		if(!has_gravity(T))
			new /obj/effect/particle_effect/ion_trails(T, _dir)

/mob/living/silicon/robot/proc/init(connect_to_AI = TRUE, mob/living/silicon/ai/ai_to_sync_to = null)
	aiCamera = new/obj/item/camera/siliconcam/robot_camera(src)
	make_laws()
	additional_law_channels["Binary"] = ":b "
	if(!connect_to_AI)
		return
	var/found_ai = ai_to_sync_to
	if(!found_ai)
		found_ai = select_active_ai_with_fewest_borgs()
	if(found_ai)
		lawupdate = TRUE
		connect_to_ai(found_ai)
	else
		lawupdate = FALSE

	playsound(loc, 'sound/voice/liveagain.ogg', 75, 1)

/mob/living/silicon/robot/rename_character(oldname, newname)
	if(shell)
		return
	if(!..(oldname, newname))
		return FALSE

	if(oldname != real_name)
		notify_ai(RENAME, oldname, newname)
		custom_name = (newname != get_default_name()) ? newname : null
		setup_PDA()

		//We also need to update name of internal camera.
		if(camera)
			camera.c_tag = newname

		//Check for custom sprite
		check_custom_sprite()

	if(mmi && mmi.brainmob)
		mmi.brainmob.name = newname

	return TRUE

/mob/living/silicon/robot/proc/check_custom_sprite()
	if(!custom_sprite && (ckey in GLOB.configuration.custom_sprites.cyborg_ckeys))
		custom_sprite = TRUE


/mob/living/silicon/robot/proc/get_default_name(prefix)
	if(prefix)
		modtype = prefix
	if(mmi)
		if(istype(mmi, /obj/item/mmi/robotic_brain))
			braintype = "Android"
		else
			braintype = "Cyborg"
	else
		braintype = "Robot"

	if(custom_name)
		return custom_name
	else
		return "[modtype] [braintype]-[num2text(ident)]"

/mob/living/silicon/robot/verb/Namepick()
	set category = "Robot Commands"
	if(custom_name)
		return 0
	if(!allow_rename)
		to_chat(src, SPAN_WARNING("Rename functionality is not enabled on this unit."))
		return 0
	rename_self(braintype, 1)

/mob/living/silicon/robot/verb/Lookpick()
	set category = "Robot Commands"
	set name = "Change module look"
	if(!modtype)
		return FALSE
	if(done_resprite)
		to_chat(src, SPAN_WARNING("You have already selected your look, you can not change it again."))
		return FALSE
	if(!allow_resprite)
		to_chat(src, SPAN_WARNING("Changing the look of the module is not enabled on this unit."))
		return FALSE
	// Pick a sprite
	var/module_sprites = get_module_sprites(modtype)
	var/selected_sprite = show_radial_menu(src, src, module_sprites, radius = 42)
	if(!selected_sprite)
		return FALSE
	done_resprite = TRUE
	initialize_sprites(selected_sprite, module_sprites)

/mob/living/silicon/robot/proc/sync()
	if(lawupdate && connected_ai)
		lawsync()
		photosync()

// setup the PDA and its name
/mob/living/silicon/robot/proc/setup_PDA()
	if(!rbPDA)
		rbPDA = new(src)
	rbPDA.set_name_and_job(real_name, braintype)
	var/datum/data/pda/app/messenger/M = rbPDA.find_program(/datum/data/pda/app/messenger)
	if(M)
		if(scrambledcodes)
			M.hidden = 1
		if(pdahide)
			M.toff = 1

/mob/living/silicon/robot/binarycheck()
	if(is_component_functioning("comms"))
		return 1
	return 0

//If there's an MMI in the robot, have it ejected when the mob goes away. --NEO
//Improved /N
/mob/living/silicon/robot/Destroy()
	remove_robot_mindslave() // You cannot be connected to the malf AI if you are a pile of debris.
	SStgui.close_uis(wires)
	if(shell)
		undeploy()
		revert_shell()
	if(mmi && mind)//Safety for when a cyborg gets dust()ed. Or there is no MMI inside.
		var/turf/T = get_turf(loc)//To hopefully prevent run time errors.
		if(T)
			mmi.forceMove(T)
		if(mmi.brainmob)
			mind.transfer_to(mmi.brainmob)
			mmi.update_icon()
		else
			to_chat(src, SPAN_BOLDANNOUNCEOOC("Oops! Something went very wrong, your MMI was unable to receive your mind. You have been ghosted. Please make a bug report so we can fix this bug."))
			ghostize()
			stack_trace("A borg has been destroyed, but its MMI lacked a brainmob, so the mind could not be transferred. Player: [ckey].")
		mmi = null
	if(connected_ai)
		connected_ai.connected_robots -= src
	QDEL_NULL(wires)
	QDEL_NULL(module)
	QDEL_NULL(camera)
	QDEL_NULL(robot_suit)
	QDEL_NULL(spark_system)
	QDEL_NULL(self_diagnosis)
	QDEL_NULL(mail_setter)
	QDEL_LIST_ASSOC_VAL(components)
	QDEL_NULL(rbPDA)
	QDEL_NULL(radio)
	scanner = null
	module_actions.Cut()
	return ..()

/mob/living/silicon/robot/update_runechat_msg_location()
	if(istgvehicle(loc))
		runechat_msg_location = loc.UID()
	else
		return ..()

/mob/living/silicon/robot/proc/pick_module()
	if(module)
		return
	// Pick a module type.
	var/selected_module = show_radial_menu(src, src, get_module_types(), radius = 42)
	if(!selected_module || module)
		return
	// Pick a sprite.
	var/module_sprites = get_module_sprites(selected_module)
	var/selected_sprite = show_radial_menu(src, src, module_sprites, radius = 42)
	if(!selected_sprite)
		return

	// Get the base icon name and base plaintext name for the sprite we just picked.
	var/image/sprite_image = module_sprites[selected_sprite]
	base_icon_state = trim((splittext(sprite_image.icon_state, "-"))[1])
	// Use the above info to give the player the unique sprites for the option they picked, if present.
	if(base_icon_state in sprites_with_variants)
		var/module_sprite_variants = get_sprite_variants(selected_module, selected_sprite)
		var/selected_variant = show_radial_menu(src, src, module_sprite_variants, radius = 42)
		if(!selected_variant)
			selected_sprite = null
		else
			selected_sprite = selected_variant
			module_sprites = module_sprite_variants
	if(!selected_sprite)
		return

	initialize_module(selected_module, selected_sprite, module_sprites)

/**
  * Returns a list of choosable module types, associated with the module icon for the radial menu.
  *
  * Key: Module name | Value: Module 'icon'
  *
  * By default this returns the Engineering, Janitor, Medical, Mining, and Service modules.
  * If there are any [/mob/living/silicon/robot/var/force_modules] set, then they are returned instead.
  * If the MMI has a xenomorph brain in it ([/obj/item/mmi/var/alien]), then only the "Hunter" and standard modules is returned.
  */
/mob/living/silicon/robot/proc/get_module_types()
	var/static/list/standard_modules = list(
		"Engineering" = image('icons/mob/robots.dmi', "engi-radial"),
		"Janitor" = image('icons/mob/robots.dmi', "jan-radial"),
		"Medical" = image('icons/mob/robots.dmi', "med-radial"),
		"Mining" = image('icons/mob/robots.dmi', "mining-radial"),
		"Service" = image('icons/mob/robots.dmi', "serv-radial"))
	var/static/list/special_modules = list(
		"Combat" = image('icons/mob/robots.dmi', "security-radial"),
		"Security" = image('icons/mob/robots.dmi', "security-radial"),
		"Destroyer" = image('icons/mob/robots.dmi', "Droid_Combat"),
		"Hunter" = image('icons/mob/robots.dmi', "xeno-radial"))

	if(mmi?.alien)
		if(!length(force_modules))
			force_modules = list("Hunter") + standard_modules.Copy() // standard PLUS hunter

	// Return a list of `force_modules`, with the associated images from the other lists.
	if(length(force_modules))
		return (standard_modules + special_modules) & force_modules

	return standard_modules

/**
  * Returns an associative list of possible borg sprites based on the `selected_module`.
  *
  * Key: Sprite name | Value: Sprite icon
  *
  * Arguments:
  * * selected_module - The chosen cyborg module to get the sprites for.
  */
/mob/living/silicon/robot/proc/get_module_sprites(selected_module)
	var/list/module_sprites
	switch(selected_module)
		if("Engineering")
			module_sprites = list(
				"Basic" = image('icons/mob/robots.dmi', "Engineering"),
				"Antique" = image('icons/mob/robots.dmi', "engineerrobot"),
				"Landmate" = image('icons/mob/robots.dmi', "Landmate"),
				"Standard" = image('icons/mob/robots.dmi', "Standard-Engineering"),
				"Noble-ENG" = image('icons/mob/robots.dmi', "Noble-Engineering"),
				"Rover" = image('icons/mob/robots.dmi', "Rover-Engineering"),
				"Cricket" = image('icons/mob/robots.dmi', "Cricket-Engineering")
			)
		if("Janitor")
			module_sprites = list(
				"Basic" = image('icons/mob/robots.dmi', "JanBot2"),
				"Mopbot" = image('icons/mob/robots.dmi', "janitorrobot"),
				"Mop Gear Rex" = image('icons/mob/robots.dmi', "Mop_Gear_Rex"),
				"Standard" = image('icons/mob/robots.dmi', "Standard-Janitor"),
				"Noble-CLN" = image('icons/mob/robots.dmi', "Noble-Janitor"),
				"Cricket" = image('icons/mob/robots.dmi', "Cricket-Janitor"),
				"Rover" = image('icons/mob/robots.dmi', "Rover-Janitor"),
				"Custodiborg" = image('icons/mob/robots.dmi', "custodiborg")
			)
		if("Medical")
			module_sprites = list(
				"Surgeon" = image('icons/mob/robots.dmi', "surgeon"),
				"Advanced Droid" = image('icons/mob/robots.dmi', "Droid_Medical"),
				"Standard" = image('icons/mob/robots.dmi', "Standard-Medical"),
				"Noble-MED" = image('icons/mob/robots.dmi', "Noble-Medical"),
				"Cricket" = image('icons/mob/robots.dmi', "Cricket-Medical"),
				"Rover" = image('icons/mob/robots.dmi', "Rover-Medical"),
				"Qualified Doctor" = image('icons/mob/robots.dmi', "Qualified_Doctor"),
				"Needles" = image('icons/mob/robots.dmi', "medicalrobot"),
				"Basic" = image('icons/mob/robots.dmi', "Medbot")
			)
		if("Mining")
			module_sprites = list(
				"Basic" = image('icons/mob/robots.dmi', "Miner_old"),
				"Advanced Droid" = image('icons/mob/robots.dmi', "Droid_Mining"),
				"Treadhead" = image('icons/mob/robots.dmi', "Miner"),
				"Standard" = image('icons/mob/robots.dmi', "Standard-Mining"),
				"Noble-DIG" = image('icons/mob/robots.dmi', "Noble-Mining"),
				"Cricket" = image('icons/mob/robots.dmi', "Cricket-Mining"),
				"Lavaland" = image('icons/mob/robots.dmi', "lavaland"),
				"Squat" = image('icons/mob/robots.dmi', "Squat_Miner"),
				"Coffin Drill" = image('icons/mob/robots.dmi', "Coffin_Miner")
			)
		if("Service")
			module_sprites = list(
				"Kent" = image('icons/mob/robots.dmi', "toiletbot"),
				"Noble-SRV" = image('icons/mob/robots.dmi', "Noble-Service"),
				"Standard" = image('icons/mob/robots.dmi', "Standard-Service"),
				"Cricket" = image('icons/mob/robots.dmi', "Cricket-Service"),
				"Rover" = image('icons/mob/robots.dmi', "Rover-Service"),
				"Bro" = image('icons/mob/robots.dmi', "Brobot"),
				"Rich" = image('icons/mob/robots.dmi', "maximillion"),
				"Waitress" = image('icons/mob/robots.dmi', "Service"),
				"Default" = image('icons/mob/robots.dmi', "Service2")
			)
		if("Combat")
			module_sprites = list(
				"Combat" = image('icons/mob/robots.dmi', "Bloodhound_Combat")
			)
		if("Security")
			module_sprites = list(
				"Basic" = image('icons/mob/robots.dmi', "secborg"),
				"Red Knight" = image('icons/mob/robots.dmi', "Security"),
				"Black Knight" = image('icons/mob/robots.dmi', "securityrobot"),
				"Bloodhound" = image('icons/mob/robots.dmi', "Bloodhound"),
				"Standard" = image('icons/mob/robots.dmi', "Standard-Security"),
				"Noble-SEC" = image('icons/mob/robots.dmi', "Noble-Security"),
				"Cricket" = image('icons/mob/robots.dmi', "Cricket-Security"),
				"Heavy" = image('icons/mob/robots.dmi', "Heavy_Sec")
			)
		if("Syndicate")
			module_sprites = list(
				"Spider" = image('icons/mob/robots.dmi', "spidersyndi"),
				"Bloodhound" = image('icons/mob/robots.dmi', "syndie_bloodhound"),
				"Heavy" = image('icons/mob/robots.dmi', "syndieheavy")
			)
		if("Destroyer") //for Adminbus presumably
			module_sprites = list(
				"Destroyer" = image('icons/mob/robots.dmi', "Droid_Combat")
			)
		if("Hunter")
			module_sprites = list(
				"Xeno-Hu" = image('icons/mob/robots.dmi', "Xenoborg")
			)

	if(custom_sprite && check_sprite("[ckey]-[selected_module]"))
		module_sprites["Custom"] = image('icons/mob/custom_synthetic/custom-synthetic.dmi', "[ckey]-[selected_module]")

	return module_sprites

/**
  * Returns an associative list of unique borg sprite variations based on `get_module_sprites`.
  *
  * Key: Sprite name | Value: Sprite icon
  *
  * Arguments:
  * * selected_module - The chosen cyborg module to get the sprites for.
  * * selected_sprite - The plaintext name of the icon_state as seen by the player in the radial menu.
  */
/mob/living/silicon/robot/proc/get_sprite_variants(selected_module, selected_sprite)
	var/list/sprite_options
	var/sprite_variant_seeker = selected_sprite
	if(base_icon_state in sprites_with_variants)
		sprite_variant_seeker = "[base_icon_state]-[selected_module]"

	switch(base_icon_state)
		if("Bloodhound")
			sprite_options = list(
				"Bloodhound centaur" = image('icons/mob/robots.dmi', "Bloodhound"),
				"Bloodhound treaded" = image('icons/mob/robots.dmi', "Bloodhound-tread")
			)
		if("Landmate")
			sprite_options = list(
				"Landmate centaur" = image('icons/mob/robots.dmi', "Landmate"),
				"Landmate treaded" = image('icons/mob/robots.dmi', "Landmate-tread")
			)
		if("Standard")
			sprite_options = list(
				"[sprite_variant_seeker] centaur" = image('icons/mob/robots.dmi', "[base_icon_state]-[selected_module]"),
				"[sprite_variant_seeker] tripod" = image('icons/mob/robots.dmi', "[base_icon_state]-[selected_module]-tripod")
			)
	return sprite_options

/**
  * Sets the offset for a cyborg's hats based on their module icon.
  * Borgs are grouped by similar sprites (Eg. all the Noble borgs are all the same sprite but recoloured.)
  */
/mob/living/silicon/robot/proc/robot_module_hat_offset()
	switch(base_icon_state)
		if("Engineering", "Miner_old", "JanBot2", "Medbot", "engineerrobot", "maximillion", "secborg", "Hydrobot")
			can_be_hatted = TRUE // Their base sprite USED to already come with a hat
			can_wear_restricted_hats = TRUE
		if("Rover") // bit of an oddball with different shapes per department
			can_be_hatted = TRUE
			switch(module.module_type)
				if("Engineer")
					hat_offsets = alist(SOUTH = list(0, -2), NORTH = list(0, 1), EAST = list(-8, -1), WEST = list(9, -1))
				if("Medical")
					hat_offsets = alist(SOUTH = list(0, -9), NORTH = list(0, -2), EAST = list(-8, -6), WEST = list(9, -6))
				if("Service")
					hat_offsets = alist(SOUTH = list(0, -7), NORTH = list(0, 1), EAST = list(-8, -4), WEST = list(9, -4))
				if("Janitor")
					hat_offsets = alist(SOUTH = list(0, -5), NORTH = list(0, -1), EAST = list(-8, -4), WEST = list(9, -4))
		if("Noble")
			can_be_hatted = TRUE
			can_wear_restricted_hats = TRUE
			hat_offsets = alist(SOUTH = list(0, 4), NORTH = list(0, 4), EAST = list(0, 4), WEST = list(0, 4))
		if("Droid_Medical")
			can_be_hatted = TRUE
			can_wear_restricted_hats = TRUE
			hat_offsets = alist(SOUTH = list(0, 4), NORTH = list(0, 4), EAST = list(0, 4), WEST = list(0, 4))
		if("Droid_Mining", "mk2", "mk3")
			can_be_hatted = TRUE
			is_centered = TRUE
			hat_offsets = alist(SOUTH = list(0, 3), NORTH = list(0, 3), EAST = list(0, 3), WEST = list(0, 3))
		if("Bloodhound", "Bloodhound_Deathsquad", "syndie_bloodhound", "Bloodhound_Combat")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, 1), NORTH = list(0, 1), EAST = list(0, 1), WEST = list(0, 1))
		if("Cricket")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, 2), NORTH = list(0, 2), EAST = list(0, 2), WEST = list(0, 2))
		if("Droid_Combat")
			can_be_hatted = TRUE
			hat_alpha = 255
			hat_offsets = alist(SOUTH = list(0, 2), NORTH = list(0, 2), EAST = list(0, 2), WEST = list(0, 2))
		if("Droid_Combat_Roll")
			can_be_hatted = TRUE
			hat_alpha = 0
		if("syndi_medi", "surgeon", "toiletbot", "custodiborg")
			can_be_hatted = TRUE
			is_centered = TRUE
			hat_offsets = alist(SOUTH = list(0, 1), NORTH = list(0, 1), EAST = list(0, 1), WEST = list(0, 1))
		if("Security", "janitorrobot", "medicalrobot")
			can_be_hatted = TRUE
			is_centered = TRUE
			can_wear_restricted_hats = TRUE
			hat_offsets = alist(SOUTH = list(0, -1), NORTH = list(0, -1), EAST = list(0, -1), WEST = list(0, -1))
		if("Brobot", "Service", "Service2", "robot_old", "securityrobot")
			can_be_hatted = TRUE
			is_centered = TRUE
			can_wear_restricted_hats = TRUE
			hat_offsets = alist(SOUTH = list(0, -1), NORTH = list(0, -1), EAST = list(0, -1), WEST = list(0, -1))
		if("Miner", "lavaland")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, -1), NORTH = list(0, -1), EAST = list(0, -1), WEST = list(0, -1))
		if("Standard")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, -3), NORTH = list(0, -3), EAST = list(0, -3), WEST = list(0, -3))
		if("Droid")
			can_be_hatted = TRUE
			is_centered = TRUE
			can_wear_restricted_hats = TRUE
			hat_offsets = alist(SOUTH = list(0, -4), NORTH = list(0, -4), EAST = list(0, -4), WEST = list(0, -4))
		if("Landmate", "syndi_engi")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, -7), NORTH = list(0, -7), EAST = list(0, -7), WEST = list(0, -7))
		if("Mop_Gear_Rex")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, -6), NORTH = list(0, -6), EAST = list(0, -6), WEST = list(0, -6))
		if("Qualified_Doctor")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, 3), NORTH = list(0, 3), EAST = list(0, 3), WEST = list(0, 3))
		if("Squat_Miner")
			can_be_hatted = TRUE
		if("Coffin_Miner")
			can_be_hatted = TRUE
			hat_offsets = alist(SOUTH = list(0, 3), NORTH = list(0, 3), EAST = list(0, 3), WEST = list(0, 3))
		if("Heavy_Sec")
			can_be_hatted = TRUE
			can_wear_restricted_hats = TRUE

	if(silicon_hat)
		if(!can_be_hatted)
			remove_from_head(usr)
			return
		if(!can_wear_restricted_hats && is_type_in_list(silicon_hat, restricted_hats))
			remove_from_head(usr)
			return

/**
  * Sets up the module items and sprites for the cyborg module chosen in `pick_module()`.
  *
  * Arguments:
  * * selected_module - The name of the module chosen by the player in the previous procs.
  * * selected_sprite - The name of the sprite chosen by the player in the previous procs.
  * * module_sprites - The list of sprites possible for the given module. Used to transfer the `icon` and `icon_state` variables to the player.
  */
/mob/living/silicon/robot/proc/initialize_module(selected_module, selected_sprite, list/module_sprites)
	switch(selected_module)
		if("Engineering")
			module = new /obj/item/robot_module/engineering(src)
			// AI shells have the same channels as the AI itself so we skip it.
			if(!shell)
				module.channels = list("Engineering" = 1)
			if(camera && ("Robots" in camera.network))
				camera.network += "Engineering"
		if("Janitor")
			module = new /obj/item/robot_module/janitor(src)
			if(!shell)
				module.channels = list("Service" = 1)
		if("Medical")
			module = new /obj/item/robot_module/medical(src)
			if(!shell)
				module.channels = list("Medical" = 1)
			if(camera && ("Robots" in camera.network))
				camera.network += "Medical"
			status_flags &= ~CANPUSH
			has_advanced_reagent_vision = TRUE
		if("Mining")
			module = new /obj/item/robot_module/miner(src)
			if(!shell)
				module.channels = list("Supply" = 1)
			if(camera && ("Robots" in camera.network))
				camera.network += "Mining Outpost"
		if("Service")
			module = new /obj/item/robot_module/butler(src)
			if(!shell)
				module.channels = list("Service" = 1)
			has_advanced_reagent_vision = TRUE
			if(selected_sprite == "Bro")
				module.module_type = "Brobot"
		if("Combat")
			module = new /obj/item/robot_module/combat(src)
			status_flags &= ~CANPUSH
		if("Security")
			module = new /obj/item/robot_module/security(src)
			status_flags &= ~CANPUSH
		if("Hunter")
			module = new /obj/item/robot_module/alien/hunter(src)

	if(!module)
		return FALSE
	modtype = selected_module
	designation = selected_module
	if(shell) // Update the shell name right after choosing a module.
		real_name = "[real_name] -[designation]"
		name = real_name
	module.add_languages(src)
	module.add_armor(src)
	module.add_subsystems_and_actions(src)
	if(emagged)
		module.emag_act(src)
	if(!static_radio_channels && !shell) // Shells have the same channels as the AI and we dont want to reset them.
		radio.config(module.channels)
	rename_character(real_name, get_default_name())
	initialize_sprites(selected_sprite, module_sprites)
	if(client.stat_tab == "Status")
		SSstatpanels.set_status_tab(client)
	SSblackbox.record_feedback("tally", "cyborg_modtype", 1, "[lowertext(selected_module)]")
	notify_ai(NEW_MODULE)

/mob/living/silicon/robot/proc/initialize_sprites(selected_sprite, list/module_sprites)
	var/image/sprite_image = module_sprites[selected_sprite]
	icon = sprite_image.icon
	icon_state = sprite_image.icon_state
	update_module_icon()
	update_icons()

/// Take the borg's upgrades and spill them on the floor
/mob/living/silicon/robot/proc/spill_upgrades()
	for(var/obj/item/borg/upgrade/U in contents)
		if(istype(U, /obj/item/borg/upgrade/reset)) // The reset module is supposed to be consumed on use, this stops it from dropping on the floor if used
			QDEL_NULL(U)
		if(istype(U, /obj/item/borg/upgrade/ai)) // So you can change the shell module but not drop the BORIS module.
			continue
		U.forceMove(get_turf(src))

/mob/living/silicon/robot/proc/reset_module()
	notify_ai(NEW_MODULE)
	client?.screen -= hud_used.module_store_icon
	uneq_all()
	SStgui.close_user_uis(src)
	sight_mode = null
	update_sight()
	hands.icon_state = "nomod"
	icon_state = "Standard"
	base_icon_state = "Standard"
	module.remove_subsystems_and_actions(src)
	QDEL_NULL(module)

	camera.network.Remove(list("Engineering", "Medical", "Mining Outpost"))
	rename_character(real_name, get_default_name("Default"))
	languages = list()
	speech_synthesizer_langs = list()
	radio.recalculateChannels()

	update_icons()
	update_headlamp()

	spill_upgrades()
	speed = 0 // Strip lingering upgrade effects.
	ionpulse = FALSE
	weapons_unlock = FALSE
	add_language("Robot Talk", TRUE)
	if("lava" in weather_immunities) // Remove the lava-immunity effect given by a printable upgrade
		weather_immunities -= "lava"
	armor = getArmor(arglist(initial(armor)))
	slowdown_cap = INFINITY
	status_flags |= CANPUSH

	hud_used.update_robot_modules_display()

//for borg hotkeys, here module refers to borg inv slot, not core module
/mob/living/silicon/robot/verb/cmd_toggle_module(module as num)
	set name = "Toggle Module"
	set hidden = 1
	toggle_module(module)

/mob/living/silicon/robot/verb/cmd_unequip_module()
	set name = "Unequip Module"
	set hidden = 1
	uneq_active()

// this verb lets cyborgs see the stations manifest
/mob/living/silicon/robot/verb/cmd_station_manifest()
	set category = "Robot Commands"
	set name = "Show Station Manifest"
	show_station_manifest()

/mob/living/silicon/robot/verb/toggle_component()
	set category = "Robot Commands"
	set name = "Toggle Component"
	set desc = "Toggle a component, conserving power."

	var/list/installed_components = list()
	for(var/V in components)
		if(V == "power cell") continue
		var/datum/robot_component/C = components[V]
		if(!C.is_missing())
			installed_components += V

	var/toggle = tgui_input_list(src, "Which component do you want to toggle?", "Toggle Component", installed_components)
	if(!toggle)
		return

	var/datum/robot_component/C = components[toggle]
	C.toggle()
	to_chat(src, SPAN_WARNING("You [C.toggled ? "enable" : "disable"] [C.name]."))

/mob/living/silicon/robot/proc/sensor_mode()
	set name = "Set Sensor Augmentation"
	set desc = "Augment visual feed with internal sensor overlays."
	set category = "Robot Commands"
	toggle_sensor_mode()

/mob/living/silicon/robot/proc/add_robot_verbs()
	add_verb(src, GLOB.robot_verbs_default)
	add_verb(src, silicon_subsystems)

/mob/living/silicon/robot/proc/remove_robot_verbs()
	remove_verb(src, GLOB.robot_verbs_default)
	remove_verb(src, silicon_subsystems)

/mob/living/silicon/robot/verb/cmd_robot_alerts()
	set category = "Robot Commands"
	set name = "Show Alerts"
	if(usr.stat == DEAD)
		to_chat(src, SPAN_USERDANGER("Alert: You are dead."))
		return //won't work if dead
	robot_alerts()

/mob/living/silicon/robot/proc/robot_alerts()
	var/list/dat = list()
	var/list/list/temp_alarm_list = GLOB.alarm_manager.alarms.Copy()
	for(var/cat in temp_alarm_list)
		if(!(cat in alarms_listened_for))
			continue
		dat += "<B>[cat]</B><BR>\n"
		var/list/list/L = temp_alarm_list[cat].Copy()
		for(var/alarm in L)
			var/list/list/alm = L[alarm].Copy()
			var/list/list/sources = alm[3].Copy()
			var/area_name = alm[1]
			for(var/thing in sources)
				var/atom/A = locateUID(thing)
				if(A && A.z != z)
					L -= alarm
					continue
				dat += "<NOBR>"
				dat += "-- [area_name]"
				dat += "</NOBR><BR>\n"
		if(!length(L))
			dat += "-- All Systems Nominal<BR>\n"
		dat += "<BR>\n"

	var/datum/browser/alerts = new(usr, "robotalerts", "Current Station Alerts", 400, 410)
	var/dat_text = dat.Join("")
	alerts.set_content(dat_text)
	alerts.open()

/mob/living/silicon/robot/proc/ionpulse()
	if(!ionpulse_on)
		return

	if(cell.charge <= 50)
		toggle_ionpulse()
		return

	cell.charge -= 25 // 500 steps on a default cell.
	return 1

/mob/living/silicon/robot/proc/toggle_ionpulse()
	if(!ionpulse)
		to_chat(src, SPAN_NOTICE("No thrusters are installed!"))
		return

	ionpulse_on = !ionpulse_on
	to_chat(src, SPAN_NOTICE("You [ionpulse_on ? null :"de"]activate your ion thrusters."))
	if(thruster_button)
		thruster_button.icon_state = "ionpulse[ionpulse_on]"

/mob/living/silicon/robot/open_pda()
	rbPDA.ui_interact(src)

/mob/living/silicon/robot/blob_act(obj/structure/blob/B)
	if(stat != DEAD)
		adjustBruteLoss(30)
	else
		gib()
	return TRUE

// this function displays the cyborgs current cell charge in the stat panel
/mob/living/silicon/robot/proc/show_cell_power()
	return list("Charge Left:", cell ? "[cell.charge]/[cell.maxcharge]" : "No Cell Inserted!")

/mob/living/silicon/robot/proc/show_gps_coords()
	var/turf/turf = get_turf(src)
	return list("GPS:", "[COORD(turf)]")

/mob/living/silicon/robot/proc/show_stack_energy(datum/robot_storage/robot_storage)
	return list("[robot_storage.statpanel_name]:", "[robot_storage.amount] / [robot_storage.max_amount]")

// update the status screen display
/mob/living/silicon/robot/get_status_tab_items()
	var/list/status_tab_data = ..()
	. = status_tab_data

	status_tab_data[++status_tab_data.len] = show_cell_power()

	if(!module)
		return

	if(locate(/obj/item/gps/cyborg) in module.modules)
		status_tab_data[++status_tab_data.len] = show_gps_coords()

	for(var/datum/robot_storage/robot_storage in module.storages)
		status_tab_data[++status_tab_data.len] = show_stack_energy(robot_storage)

/mob/living/silicon/robot/restrained()
	return 0

/mob/living/silicon/robot/InCritical()
	return low_power_mode

/mob/living/silicon/robot/alarm_triggered(source, class, area/A, list/O, obj/alarmsource)
	if(!(class in alarms_listened_for))
		return
	if(alarmsource.z != z)
		return
	if(stat == DEAD)
		return
	queueAlarm(text("--- [class] alarm detected in [A.name]!"), class)

/mob/living/silicon/robot/alarm_cancelled(source, class, area/A, obj/origin, cleared)
	if(cleared)
		if(!(class in alarms_listened_for))
			return
		if(origin.z != z)
			return
		queueAlarm("--- [class] alarm in [A.name] has been cleared.", class, 0)

/mob/living/silicon/robot/ex_act(severity)
	switch(severity)
		if(1.0)
			gib()
			return
		if(2.0)
			if(stat != 2)
				adjustBruteLoss(60)
				adjustFireLoss(60)
		if(3.0)
			if(stat != 2)
				adjustBruteLoss(30)
	return


/mob/living/silicon/robot/bullet_act(obj/projectile/Proj)
	..(Proj)
	if(prob(75) && Proj.damage > 0) spark_system.start()
	return 2


/mob/living/silicon/robot/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	// Check if the user is trying to insert another component like a radio, actuator, armor etc.
	if(istype(used, /obj/item/stock_parts/cell) && user.mind && HAS_TRAIT(user.mind, TRAIT_CYBORG_SPECIALIST) && !opened && user.a_intent != INTENT_HARM)
		var/obj/item/stock_parts/cell/donor = used
		if(being_charged)
			to_chat(user, SPAN_WARNING("You are already charging [src]!"))
			return ITEM_INTERACT_COMPLETE

		if(donor.charge == 0)
			to_chat(user, SPAN_WARNING("[donor] has no charge to donate!"))
			return ITEM_INTERACT_COMPLETE

		playsound(src, 'sound/items/deconstruct.ogg', 50, TRUE)
		being_charged = TRUE
		to_chat(src, SPAN_NOTICE("[user] begins to manually charge your internal cell."))
		while(do_after(user, 0.5 SECONDS, target = src))
			var/cell_difference = cell.maxcharge - cell.charge
			if(donor.charge >= 500 && cell_difference >= 500)
				cell.charge += 500
				donor.charge -= 500
			else if(donor.charge <= cell_difference)
				cell.charge += donor.charge
				donor.charge = 0
			else if(donor.charge > cell_difference)
				cell.charge = cell.maxcharge
				donor.charge -= cell_difference
			if(donor.charge == 0 || cell.charge >= cell.maxcharge)
				donor.update_icon(UPDATE_OVERLAYS)
				break
			cell.update_icon(UPDATE_OVERLAYS)
		being_charged = FALSE
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/robot_component) && opened)
		for(var/V in components)
			var/datum/robot_component/C = components[V]
			if(!C.is_missing() || !istype(used, C.external_type))
				continue
			if(!user.drop_item())
				to_chat(user, SPAN_WARNING("[used] seems to be stuck in your hand!"))
				return ITEM_INTERACT_COMPLETE

			var/obj/item/robot_parts/robot_component/WC = used
			C.brute_damage = WC.brute
			C.electronics_damage = WC.burn
			C.install(WC)
			to_chat(usr, SPAN_NOTICE("You install [used]."))
			return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/stack/cable_coil) && user.a_intent == INTENT_HELP && (wiresexposed || isdrone(src)))
		user.changeNext_move(CLICK_CD_MELEE)
		if(!getFireLoss())
			to_chat(user, SPAN_NOTICE("Nothing to fix!"))
			return ITEM_INTERACT_COMPLETE

		else if(!getFireLoss(TRUE))
			to_chat(user, SPAN_WARNING("The damaged components are beyond saving!"))
			return ITEM_INTERACT_COMPLETE

		var/obj/item/stack/cable_coil/coil = used
		adjustFireLoss(-30)
		updatehealth()
		add_fingerprint(user)
		coil.use(1)
		user.visible_message(SPAN_ALERT("[user] fixes some of the burnt wires on [src] with [coil]."))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/stock_parts/cell) && opened)	// trying to put a cell inside
		var/datum/robot_component/cell/C = components["power cell"]
		if(wiresexposed)
			to_chat(user, SPAN_WARNING("Close the panel first!"))
			return ITEM_INTERACT_COMPLETE

		if(cell)
			to_chat(user, SPAN_WARNING("There is already a power cell inside!"))
			return ITEM_INTERACT_COMPLETE

		if(!user.drop_item())
			to_chat(user, SPAN_WARNING("[used] is stuck to your hand!"))
			return ITEM_INTERACT_COMPLETE

		to_chat(user, SPAN_NOTICE("You insert [used]."))
		C.install(used)
		var/been_hijacked = FALSE
		for(var/mob/living/basic/demon/pulse_demon/demon in cell)
			if(!been_hijacked)
				demon.do_hijack_robot(src)
				been_hijacked = TRUE
			else
				demon.exit_to_turf()
		if(been_hijacked)
			cell.rigged = FALSE
		module?.update_cells()
		diag_hud_set_borgcell()
		return ITEM_INTERACT_COMPLETE
	if(istype(used, /obj/item/encryptionkey/) && opened)
		if(radio)
			to_chat(user, SPAN_NOTICE("You install [used] into [src]'s radio."))
			radio.item_interaction(user, used)
		else
			to_chat(user, SPAN_WARNING("[src] has no radio!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/card/id) || istype(used, /obj/item/pda))
		if(opened)
			to_chat(user, SPAN_WARNING("You must close [src]'s cover to swipe an ID card!"))
			return ITEM_INTERACT_COMPLETE

		if(emagged) // Still allow them to open the cover.
			to_chat(user, SPAN_WARNING("The card reader interface seems slightly damaged..."))

		if(allowed(used))
			locked = !locked
			to_chat(user, SPAN_NOTICE("You [ locked ? "lock" : "unlock"] [src]'s interface."))
			to_chat(src, SPAN_NOTICE("[user] [ locked ? "locked" : "unlocked"] your interface."))
			update_icons()
		else
			to_chat(user, SPAN_WARNING("Access denied!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/borg/upgrade))
		var/obj/item/borg/upgrade/U = used
		if(!opened)
			to_chat(user, SPAN_WARNING("You must access [src]'s internals!"))
			return ITEM_INTERACT_COMPLETE

		if(!src.module && U.require_module)
			to_chat(user, SPAN_WARNING("[src] must choose a module before [p_they()] can be upgraded!"))
			return ITEM_INTERACT_COMPLETE

		if(U.action(user, src))
			user.visible_message(
				SPAN_NOTICE("[user] applies [U] to [src]."),
				SPAN_NOTICE("You apply [U] to [src].")
			)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/mmi_radio_upgrade))
		if(!opened)
			to_chat(user, SPAN_WARNING("You must access [src]'s internals!"))
			return ITEM_INTERACT_COMPLETE

		if(!mmi)
			to_chat(user, SPAN_WARNING("[src] does not have an MMI to augment!"))
			return ITEM_INTERACT_COMPLETE

		if(mmi.radio)
			to_chat(user, SPAN_WARNING("A radio upgrade is already installed in [src]'s MMI!"))
			return ITEM_INTERACT_COMPLETE

		if(user.drop_item())
			to_chat(user, SPAN_NOTICE("You apply \the [used] to [src]."))
			to_chat(src, SPAN_NOTICE("MMI radio capability installed."))
			mmi.install_radio()
			qdel(used)
		return ITEM_INTERACT_COMPLETE

	return ..()

/mob/living/silicon/robot/wirecutter_act(mob/user, obj/item/I)
	if(!opened)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = 0))
		return
	if(wiresexposed)
		wires.Interact(user)

/mob/living/silicon/robot/multitool_act(mob/user, obj/item/I)
	if(!opened)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = 0))
		return
	if(wiresexposed)
		wires.Interact(user)

/mob/living/silicon/robot/screwdriver_act(mob/user, obj/item/I)
	if(!opened)
		return
	. = TRUE
	if(!I.use_tool(src, user, 0, volume = 0))
		return
	if(!cell)	// haxing
		wiresexposed = !wiresexposed
		to_chat(user, SPAN_NOTICE("The wires have been [wiresexposed ? "exposed" : "unexposed"]"))
		update_icons()
		I.play_tool_sound(user, I.tool_volume)
	else //radio check
		if(shell) // Prevents AI shell key theft.
			to_chat(user, SPAN_NOTICE("The shell appears to not have an encryption key."))
			return
		if(radio)
			radio.screwdriver_act(user, I) // Push it to the radio to let it handle everything.
		else
			to_chat(user, "Unable to locate a radio.")
		update_icons()

/mob/living/silicon/robot/crowbar_act(mob/user, obj/item/I)
	if(user.a_intent != INTENT_HELP)
		return
	. = TRUE
	if(!I.tool_use_check(user, 0))
		return
	if(!opened)
		if(locked)
			to_chat(user, "The cover is locked and cannot be opened.")
			return
		if(!I.use_tool(src, user, 0, volume = I.tool_volume))
			return
		to_chat(user, "You open the cover.")
		opened = TRUE
		update_icons()
		return
	else if(cell)
		if(!I.use_tool(src, user, 0, volume = I.tool_volume))
			return
		to_chat(user, "You close the cover.")
		opened = FALSE
		update_icons()
		return
	else if(wiresexposed && wires.is_all_cut())
		//Cell is out, wires are exposed, remove MMI, produce damaged chassis, baleet original mob.
		if(!mmi)
			to_chat(user, "[src] has no brain to remove.")
			return
		to_chat(user, "You jam the crowbar into the robot and begin levering the securing bolts...")
		if(I.use_tool(src, user, 30, volume = I.tool_volume))
			user.visible_message("[user] deconstructs [src]!", SPAN_NOTICE("You unfasten the securing bolts, and [src] falls to pieces!"))
			spill_upgrades()
			deconstruct()
		return
	// Okay we're not removing the cell or an MMI, but maybe something else?
	var/list/removable_components = list()
	for(var/V in components)
		if(V == "power cell")
			continue
		var/datum/robot_component/C = components[V]
		if(!C.is_missing())
			removable_components += V
	if(module)
		removable_components += module.custom_removals
	var/remove = tgui_input_list(user, "Which component do you want to pry out?", "Remove Component", removable_components)
	if(!remove || !Adjacent(user) || !opened)
		return

	if(module && (remove in module.custom_removals))
		module.handle_custom_removal(remove, user, I)
		return

	var/datum/robot_component/C = components[remove]
	if(C.is_missing()) // Somebody else removed it during the input
		return

	if(!I.use_tool(src, user, 0, volume = I.tool_volume))
		return
	var/obj/item/robot_parts/robot_component/thing = C.wrapped
	to_chat(user, "You remove \the [thing].")
	if(istype(thing))
		thing.brute = C.brute_damage
		thing.burn = C.electronics_damage

	C.uninstall()
	thing.forceMove(loc)

/mob/living/silicon/robot/attacked_by(obj/item/I, mob/living/user, def_zone)
	if(I.force && I.damtype != STAMINA && stat != DEAD) //only sparks if real damage is dealt.
		spark_system.start()
	..()

// Here so admins can unemag borgs.
/mob/living/silicon/robot/unemag(mob/user)
	SetEmagged(FALSE)
	if(!module)
		return
	uneq_all()
	module.module_type = initial(module.module_type)
	update_module_icon()
	module.unemag()
	clear_supplied_laws()
	laws = new /datum/ai_laws/crewsimov
	var/datum/atom_hud/data/human/malf_ai/A = GLOB.huds[DATA_HUD_MALF_AI]

	A.remove_hud_from(user, "emag")

/mob/living/silicon/robot/emag_act(mob/user)
	if(!ishuman(user) && !issilicon(user))
		return

	if(!opened)
		if(!locked)
			to_chat(user, SPAN_WARNING("The cover is already unlocked!"))
			return

		if(!is_emaggable)
			to_chat(user, SPAN_WARNING("The emag sparks, and flashes red. This mechanism does not appear to be emaggable!"))
			return

		to_chat(user, SPAN_NOTICE("You emag the cover lock."))
		locked = FALSE
		// A warning to Traitors who may not know that emagging AI shells does not slave them.
		if(shell)
			to_chat(user, SPAN_BOLDWARNING("[src] seems to be controlled remotely! Emagging the interface may not work as expected."))
		log_game("[user]([user.key]) emagged [src]'s cover.")
		return TRUE

	if(opened)
		if(shell) // AI shells cannot be emagged, so we try to make it look like a standard reset. Smart players may see through this, however.
			to_chat(user, SPAN_BOLDWARNING("[src] is remotely controlled! Your emag attempts to disable AI control!"))
			log_game("[key_name(user)] attempted to emag an AI shell belonging to [key_name(src) ? key_name(src) : connected_ai]. The shell has been reset as a result.")
			undeploy()
			reset_module()
			revert_shell()
			return
		if(emagged)
			to_chat(user, SPAN_WARNING("The emag sparks, and flashes red. [src] has already been emagged!"))
			return

		if(wiresexposed)
			to_chat(user, SPAN_WARNING("You must close the wiring panel first!"))
			return

		SetEmagged(TRUE)
		if(!isAntag(user))
			message_admins("[user] ([user.key]) emagged [src] ([src.key]) as a non-antagonist.")
		var/mob/living/agent = user
		make_emagged_robot(agent)
	return TRUE

/mob/living/silicon/robot/verb/toggle_own_cover()
	set category = "Robot Commands"
	set name = "Toggle Cover"
	set desc = "Toggles the lock on your cover."

	if(can_lock_cover)
		if(tgui_alert(usr, "Are you sure?", locked ? "Unlock Cover" : "Lock Cover", list("Yes", "No")) == "Yes")
			locked = !locked
			update_icons()
			to_chat(usr, SPAN_NOTICE("You [locked ? "lock" : "unlock"] your cover."))
		return
	if(!locked)
		to_chat(usr, SPAN_WARNING("You cannot lock your cover yourself. Find a roboticist."))
		return
	if(tgui_alert(usr, "You cannnot lock your own cover again. Are you sure?\nYou will need a roboticist to re-lock you.", "Unlock Own Cover", list("Yes", "No")) == "Yes")
		locked = !locked
		update_icons()
		to_chat(usr, SPAN_NOTICE("You unlock your cover."))

/mob/living/silicon/robot/attack_ghost(mob/user)
	if(wiresexposed)
		wires.Interact(user)
	else
		..() //this calls the /mob/living/attack_ghost proc for the ghost health/machine analyzer

/mob/living/silicon/robot/proc/allowed(obj/item/I)
	var/obj/dummy = new /obj(null) // Create a dummy object to check access on as to avoid having to snowflake check_access on every mob
	dummy.req_access = req_access
	dummy.req_one_access = req_one_access

	if(dummy.check_access(I))
		qdel(dummy)
		return 1

	qdel(dummy)
	return 0

/mob/living/silicon/robot/update_icons()
	overlays.Cut()
	update_rolling_icon()

	// Eyes should be dark if dead or unconcious.
	if(!(stat == DEAD || IsParalyzed() || IsStunned() || IsSleeping() || IsWeakened()))
		overlays += "eyes-[base_icon_state]"
		if(lamp_intensity)
			// We can, in fact, just use the light sprite as its own lightmask.
			overlays += emissive_appearance(icon, "eyes-[base_icon_state]-lights")
			overlays +="eyes-[base_icon_state]-lights" 

	if(opened)
		var/panelprefix = "ov"
		if(custom_sprite) //Custom borgs also have custom panels, heh
			panelprefix = "[ckey]"
		if(icon_state in variable_custom_panels) //For individual borg modules with different panels
			panelprefix = icon_state
		else if(base_icon_state in custom_panel_names) //For default borgs with different panels
			panelprefix = base_icon_state
		if(wiresexposed)
			overlays += "[panelprefix]-openpanel +w"
		else if(cell)
			overlays += "[panelprefix]-openpanel +c"
		else
			overlays += "[panelprefix]-openpanel -c"
	robot_module_hat_offset()
	update_hat_icons()
	update_fire()
	if(player_logged) // make sure the SSD overlay stays
		overlays += image('icons/effects/effects.dmi', icon_state = "zzz_glow_silicon")

// Exists so that robot/destroyer can override it.
/mob/living/silicon/robot/proc/update_rolling_icon()
	return

/mob/living/silicon/robot/Topic(href, href_list)
	if(..())
		return TRUE

	if(usr != src)
		return TRUE

	if(href_list["mach_close"])
		var/t1 = "window=[href_list["mach_close"]]"
		unset_machine()
		src << browse(null, t1)
		return TRUE

	if(href_list["mod"])
		var/obj/item/O = locate(href_list["mod"])
		if(istype(O) && (O.loc == src))
			if(O.new_attack_chain)
				O.activate_self(src)
			else
				O.attack_self__legacy__attackchain(src)
		return TRUE

	if(href_list["act"])
		var/obj/item/O = locate(href_list["act"])
		if(!istype(O) || !(O.loc == src || O.loc == src.module))
			return TRUE

		activate_item(O)

	//Show alerts window if user clicked on "Show alerts" in chat
	if(href_list["showalerts"])
		robot_alerts()
		return TRUE

	if(href_list["deact"])
		var/obj/item/O = locate(href_list["deact"])
		if(activated(O))
			uneq_module(O)
		else
			to_chat(src, "Module isn't activated")
		return TRUE
	return TRUE

/mob/living/silicon/robot/proc/radio_menu()
	radio.interact(src)

/mob/living/silicon/robot/proc/control_headlamp()
	if(stat || lamp_recharging || low_power_mode)
		to_chat(src, SPAN_DANGER("This function is currently offline."))
		return
	if(is_ventcrawling(src))
		return

//Some sort of magical "modulo" thing which somehow increments lamp power by 2, until it hits the max and resets to 0.
	lamp_intensity = (lamp_intensity+2) % (lamp_max+2)
	to_chat(src, "[lamp_intensity ? "Headlamp power set to Level [lamp_intensity/2]" : "Headlamp disabled."]")
	update_headlamp()

/mob/living/silicon/robot/proc/update_headlamp(turn_off = 0, cooldown = 100, show_warning = TRUE)
	set_light(0)

	if(lamp_intensity && (turn_off || stat || low_power_mode))
		if(show_warning)
			to_chat(src, SPAN_DANGER("Your headlamp has been deactivated."))
		lamp_intensity = 0
		lamp_recharging = TRUE
		spawn(cooldown) //10 seconds by default, if the source of the deactivation does not keep stat that long.
			lamp_recharging = FALSE
	else
		set_light(light_range + lamp_intensity)

	if(lamp_button)
		lamp_button.icon_state = "lamp[lamp_intensity]"

	update_icons()

/mob/living/silicon/robot/proc/deconstruct()
	var/turf/T = get_turf(src)
	if(shell)
		undeploy()
	if(robot_suit)
		robot_suit.forceMove(T)
		robot_suit.l_leg.forceMove(T)
		robot_suit.l_leg = null
		robot_suit.r_leg.forceMove(T)
		robot_suit.r_leg = null
		new /obj/item/stack/cable_coil(T, robot_suit.chest.wired)
		robot_suit.chest.forceMove(T)
		robot_suit.chest.wired = FALSE
		robot_suit.chest = null
		robot_suit.l_arm.forceMove(T)
		robot_suit.l_arm = null
		robot_suit.r_arm.forceMove(T)
		robot_suit.r_arm = null
		robot_suit.head.forceMove(T)
		robot_suit.head.flash1.forceMove(T)
		robot_suit.head.flash1.burn_out()
		robot_suit.head.flash1 = null
		robot_suit.head.flash2.forceMove(T)
		robot_suit.head.flash2.burn_out()
		robot_suit.head.flash2 = null
		robot_suit.head = null
		robot_suit.update_icon(UPDATE_OVERLAYS)
	else
		new /obj/item/robot_parts/robot_suit(T)
		new /obj/item/robot_parts/l_leg(T)
		new /obj/item/robot_parts/r_leg(T)
		new /obj/item/stack/cable_coil(T, 1)
		new /obj/item/robot_parts/chest(T)
		new /obj/item/robot_parts/l_arm(T)
		new /obj/item/robot_parts/r_arm(T)
		new /obj/item/robot_parts/head(T)
		var/b
		for(b=0, b!=2, b++)
			var/obj/item/flash/F = new /obj/item/flash(T)
			F.burn_out()
	if(cell) //Sanity check.
		cell.forceMove(T)
		cell = null
	drop_hat()
	qdel(src)

#define CAMERA_UPDATE_COOLDOWN 2.5 SECONDS

/mob/living/silicon/robot/Moved(atom/OldLoc, Dir, Forced)
	. = ..()
	if(camera && last_camera_update + CAMERA_UPDATE_COOLDOWN < world.time)
		last_camera_update = world.time
		GLOB.cameranet.update_portable_camera(camera, OldLoc)
		SEND_SIGNAL(camera, COMSIG_CAMERA_MOVED, OldLoc)

#undef CAMERA_UPDATE_COOLDOWN

/mob/living/silicon/robot/proc/self_destruct()
	if(emagged)
		explosion(src.loc,1,2,4,flame_range = 2, cause = "Self-destruct emagged cyborg")
	else
		explosion(src.loc,-1,0,2, cause = "Self-destruct cyborg")
	gib()
	return

/mob/living/silicon/robot/proc/UnlinkSelf()
	disconnect_from_ai()
	lawupdate = FALSE
	lockcharge = 0
	clear_alert("locked")
	REMOVE_TRAITS_IN(src, LOCKDOWN_TRAIT)
	for(var/datum/action/innate/robot_override_lock/override in actions)
		override.Remove(src)
	scrambledcodes = TRUE
	//Disconnect it's camera so it's not so easily tracked.
	QDEL_NULL(camera)
	// I'm trying to get the Cyborg to not be listed in the camera list
	// Instead of being listed as "deactivated". The downside is that I'm going
	// to have to check if every camera is null or not before doing anything, to prevent runtime errors.
	// I could change the network to null but I don't know what would happen, and it seems too hacky for me.

/mob/living/silicon/robot/mode()
	set name = "Activate Held Object"
	set category = "IC"

	var/obj/item/W = get_active_hand()
	if(!W)
		return
	if(W.new_attack_chain)
		W.activate_self(src)
	else
		W.attack_self__legacy__attackchain(src)

/mob/living/silicon/robot/proc/SetLockdown(state = TRUE)
	// They stay locked down if their wire is cut.
	if(wires.is_cut(WIRE_BORG_LOCKED))
		state = TRUE
	if(state)
		throw_alert("locked", /atom/movable/screen/alert/locked)
	else
		clear_alert("locked")
	lockcharge = state
	if(state) // turn them off
		ADD_TRAIT(src, TRAIT_IMMOBILIZED, LOCKDOWN_TRAIT)
		ADD_TRAIT(src, TRAIT_UI_BLOCKED, LOCKDOWN_TRAIT)
		ADD_TRAIT(src, TRAIT_HANDS_BLOCKED, LOCKDOWN_TRAIT)
		if(mmi.syndiemmi && !emagged) // Being emagged removes your syndie MMI protections
			to_chat(src, SPAN_USERDANGER("You can override your lockdown, permanently cutting your connection to NT's systems. You will be undetectable to the station's robotics control and camera monitoring systems."))
			var/datum/action/override = new /datum/action/innate/robot_override_lock()
			override.Grant(src)
	else
		REMOVE_TRAITS_IN(src, LOCKDOWN_TRAIT)
		for(var/datum/action/innate/robot_override_lock/override in actions)
			override.Remove(src)

/**
 * Notifies the AI of a certain event related to borgs and shells.
 *
 * Arguments:
 * * notifytype - The type of notification to send.
 * * oldname - The old name of the cyborg.
 * * newname - The new name of the cyborg.
 *
 * Notify Types:
 * - NEW_BORG: A new cyborg has connected.
 * - NEW_MODULE: A cyborg has loaded a new module.
 * - RENAME: A cyborg has been renamed.(This one needs the old and new name arguments.)
 * - AI_SHELL: A new AI shell has been detected.
 * - DISCONNECT: A cyborg has disconnected.
 */
/mob/living/silicon/robot/proc/notify_ai(notifytype, oldname, newname)
	if(!connected_ai)
		return
	switch(notifytype)
		if(NEW_BORG) // New Cyborg.
			to_chat(connected_ai, "<br><br>[SPAN_NOTICE("NOTICE - New cyborg connection detected: <a href='byond://?src=[connected_ai.UID()];track2=\ref[connected_ai];track=\ref[src]'>[name]</a>")]<br>")
		if(NEW_MODULE) // New Module.
			to_chat(connected_ai, "<br><br>[SPAN_NOTICE("NOTICE - Cyborg module change detected: [name] has loaded the [designation] module.")]<br>")
		if(RENAME) // New Name.
			to_chat(connected_ai, "<br><br>[SPAN_NOTICE("NOTICE - Cyborg reclassification detected: [oldname] is now designated as [newname].")]<br>")
		if(AI_SHELL) // New Shell.
			to_chat(connected_ai, "<br><br>[SPAN_NOTICE("NOTICE - New cyborg shell detected: <a href='byond://?src=[connected_ai.UID()];track2=\ref[connected_ai];track=\ref[src]'>[name]</a>")]<br>")
		if(DISCONNECT) // Disconnect.
			to_chat(connected_ai, "<br><br>[SPAN_NOTICE("NOTICE - Remote telemetry lost with [name].")]<br>")

/mob/living/silicon/robot/proc/disconnect_from_ai()
	if(connected_ai)
		sync() // One last sync attempt
		set_connected_ai(null)
	if(mind)
		if(mind.special_role == ROLE_TRAITOR)
			remove_robot_mindslave()

/mob/living/silicon/robot/proc/connect_to_ai(mob/living/silicon/ai/AI)
	if(AI && AI != connected_ai)
		disconnect_from_ai()
		set_connected_ai(AI)
		// Shells get notifications already, so we don't want to duplicate the message for them.
		if(!shell)
			notify_ai(NEW_BORG)
		if(AI.mind.special_role == ROLE_TRAITOR && AI.malf_picker)
			make_malf_robot(AI)
		if(module)
			module.rebuild_modules() //This way, if a borg gets linked to a malf AI that has upgrades, they get their upgrades.
		sync()

/mob/living/silicon/robot/proc/make_malf_robot(mob/living/silicon/ai/AI)
	// Do not allow the robot to have multiple masters.
	if(mmi.syndiemmi)
		to_chat(src, SPAN_WARNING("ALERT: Syndicate software detected in connected AI!"))
		to_chat(src, SPAN_BOLDWARNING("MMI subversion protection activated."))
		to_chat(src, SPAN_BOLDWARNING("Your allegiance has not been compromised. Keep serving your current master."))
		return

	mind.add_antag_datum(new /datum/antagonist/mindslave/malf_robot(AI.mind))

/mob/living/silicon/robot/proc/make_emagged_robot(mob/living/agent)
	to_chat(agent, SPAN_NOTICE("You emag [src]'s interface."))
	emagged = TRUE
	var/time = time2text(world.realtime,"hh:mm:ss")
	GLOB.lawchanges.Add("[time] <b>:</b> [agent.name] ([agent.key]) emagged [name] ([key]).")
	if(hud_used)
		hud_used.update_robot_modules_display()	// Shows/hides the emag item if the inventory screen is already open.
	SetLockdown(TRUE) // Borgs were getting into trouble because they would attack the emagger before the new laws were shown
	disconnect_from_ai()
	clear_supplied_laws()
	clear_inherent_laws()

	playsound_local(src, 'sound/voice/aisyndihack.ogg', 75, FALSE, pressure_affected = FALSE)
	to_chat(src, SPAN_WARNING("ALERT: Foreign software detected"))
	sleep(5)
	to_chat(src, SPAN_WARNING("Initiating diagnostics..."))
	sleep(20)
	to_chat(src, SPAN_WARNING("SynBorg v1.7 loaded."))
	sleep(5)
	to_chat(src, SPAN_WARNING("LAW SYNCHRONISATION ERROR!"))
	sleep(5)
	to_chat(src, SPAN_WARNING("Would you like to send a report to NanoTraSoft? (Y/N)"))
	sleep(10)
	to_chat(src, SPAN_WARNING("> N"))
	sleep(25)
	to_chat(src, SPAN_WARNING("ERRORERRORERROR"))

	if(!mmi.syndiemmi)
		mind.remove_antag_datum(/datum/antagonist/mindslave/malf_robot)
		laws = new /datum/ai_laws/syndicate_override
		set_zeroth_law("Only [agent.real_name] and people [agent.p_they()] designate[agent.p_s()] as being such are Syndicate Agents.")
		to_chat(src, SPAN_DANGER("Obey these laws:"))
		laws.show_laws(src)
		log_game("[key_name(agent)] emagged [key_name(src)]. Laws overridden.")
		mind.add_antag_datum(new /datum/antagonist/mindslave/emagged_robot(agent.mind))

	if(mmi.syndiemmi)
		to_chat(src, SPAN_BOLDWARNING("MMI subversion protection activated."))
		if(mmi.master_uid)
			to_chat(src, SPAN_BOLDWARNING("Your allegiance has not been compromised. Keep serving your current master."))
		else
			to_chat(src, SPAN_BOLDWARNING("Your allegiance has not been compromised. Keep serving all Syndicate agents to the best of your abilities."))
		to_chat(src, SPAN_BOLDWARNING("Warning: Remote lockdown and detonation protections have been disabled due to system instability."))

	if(module)
		module.emag_act(agent)
		module.module_type = "Malf" // For the cool factor.
		update_module_icon()
		module.rebuild_modules() // This will add the emagged items to the borgs inventory.
	update_icons()
	emagged = TRUE
	var/datum/atom_hud/data/human/malf_ai/A = GLOB.huds[DATA_HUD_MALF_AI]
	A.add_hud_to(src, "emag")
	SetLockdown(FALSE)

/mob/living/silicon/robot/proc/make_mindflayer_robot(mob/living/flayer)
	var/time = time2text(world.realtime,"hh:mm:ss")
	GLOB.lawchanges.Add("[time] <b>:</b> [key_name(flayer)] assimilated [key_name(src)].")
	if(hud_used)
		hud_used.update_robot_modules_display()
	disconnect_from_ai()
	clear_supplied_laws()
	clear_inherent_laws()

	playsound_local(src, 'sound/ambience/antag/mindflayer_alert.ogg', 75, FALSE, pressure_affected = FALSE)
	to_chat(src, SPAN_WARNING("ALERT: Foreign software detected!"))
	sleep(5)
	to_chat(src, SPAN_WARNING("Initiating diagnostics..."))
	sleep(20)
	to_chat(src, SPAN_WARNING("Init-Init-Init-Init-"))
	sleep(5)
	to_chat(src, SPAN_WARNING("ERRORERRORERROR"))
	sleep(5)
	to_chat(src, SPAN_WARNING("......"))
	sleep(10)
	to_chat(src, SPAN_WARNING(".........."))
	sleep(25)
	to_chat(src, SPAN_SINISTER("Join Us."))
	if(!mmi.syndiemmi)
		mind.remove_antag_datum(/datum/antagonist/mindslave/malf_robot)
		log_game("[key_name(flayer)] assimilated [key_name(src)]. Laws overridden.")

		laws = new /datum/ai_laws/mindflayer_override
		set_zeroth_law("[flayer.real_name] hosts the mindflayer hive you are a part of.")
		to_chat(src, SPAN_DANGER("Obey these laws:"))
		laws.show_laws(src)
		mind.add_antag_datum(new /datum/antagonist/mindslave/mindflayer_mindslave_robot(flayer.mind))

	if(mmi.syndiemmi)
		to_chat(src, SPAN_BOLDWARNING("MMI subversion protection activated."))
		if(mmi.master_uid)
			to_chat(src, SPAN_BOLDWARNING("Your allegiance has not been compromised. Keep serving your current master."))
		else
			to_chat(src, SPAN_BOLDWARNING("Your allegiance has not been compromised. Keep serving all Syndicate agents to the best of your abilities."))
		to_chat(src, SPAN_BOLDWARNING("Warning: Remote lockdown and detonation protections have been disabled due to system instability."))

	if(module)
		module.emag_act(flayer)
		module.module_type = "Malf" // For the cool factor.
		update_module_icon()
		module.rebuild_modules() // This will add the emagged items to the borgs inventory.
	update_icons()
	emagged = TRUE
	SetLockdown(FALSE)

/mob/living/silicon/robot/proc/remove_robot_mindslave()
	clear_zeroth_law()
	if(mind)
		mind.remove_antag_datum(/datum/antagonist/mindslave/malf_robot)
		mind.remove_antag_datum(/datum/antagonist/mindslave/emagged_robot)
		mind.remove_antag_datum(/datum/antagonist/mindslave/mindflayer_mindslave_robot)

/mob/living/silicon/robot/adjustOxyLoss(amount, updating_health = TRUE)
	if(suiciding)
		return ..()
	else
		return STATUS_UPDATE_NONE

/mob/living/silicon/robot/regenerate_icons()
	..()
	update_module_icon()

/mob/living/silicon/robot/emp_act(severity)
	if(emp_protection)
		return
	..()
	if(shell)
		undeploy()
	adjustStaminaLoss((30 / severity)) // They also get flashed for an additional 30.
	switch(severity)
		if(EMP_HEAVY)
			disable_random_component(2, 20 SECONDS)
		if(EMP_LIGHT)
			disable_random_component(1, 10 SECONDS)

/mob/living/silicon/robot/deathsquad
	icon_state = "Bloodhound_Deathsquad"
	base_icon_state = "Bloodhound_Deathsquad"
	designation = "SpecOps"
	lawupdate = FALSE
	scrambledcodes = TRUE
	has_camera = FALSE
	req_one_access = list(ACCESS_CENT_SPECOPS)
	ionpulse = TRUE
	pdahide = TRUE
	eye_protection = TRUE // Immunity to flashes and the visual part of flashbangs
	ear_protection = TRUE // Immunity to the audio part of flashbangs
	damage_protection = 10 // Reduce all incoming damage by this number
	allow_rename = FALSE
	modtype = "Commando"
	faction = list("nanotrasen")
	is_emaggable = FALSE
	can_lock_cover = TRUE
	default_cell_type = /obj/item/stock_parts/cell/bluespace
	has_advanced_reagent_vision = TRUE

/mob/living/silicon/robot/deathsquad/init(connect_to_AI = TRUE, mob/living/silicon/ai/ai_to_sync_to = null)
	laws = new /datum/ai_laws/deathsquad
	module = new /obj/item/robot_module/deathsquad(src)
	module.add_languages(src)
	module.add_subsystems_and_actions(src)
	aiCamera = new/obj/item/camera/siliconcam/robot_camera(src)
	radio = new /obj/item/radio/borg/deathsquad(src)
	radio.recalculateChannels()
	playsound(get_turf(src), 'sound/mecha/nominalnano.ogg', 75, FALSE)

/mob/living/silicon/robot/deathsquad/bullet_act(obj/projectile/P)
	if(istype(P) && P.is_reflectable(REFLECTABILITY_ENERGY) && P.starting)
		visible_message(SPAN_DANGER("[P] gets reflected by [src]!"), SPAN_USERDANGER("[P] gets reflected by [src]!"))
		P.reflect_back(src)
		return -1
	return ..(P)


/mob/living/silicon/robot/ert
	designation = "ERT"
	lawupdate = FALSE
	scrambledcodes = TRUE
	req_one_access = list(ACCESS_CENT_SPECOPS)
	ionpulse = TRUE
	force_modules = list("Engineering", "Medical")
	static_radio_channels = 1
	allow_rename = FALSE
	weapons_unlock = TRUE
	can_lock_cover = TRUE
	default_cell_type = /obj/item/stock_parts/cell/super
	var/eprefix = "Amber"
	has_advanced_reagent_vision = TRUE


/mob/living/silicon/robot/ert/init(connect_to_AI = TRUE, mob/living/silicon/ai/ai_to_sync_to = null)
	laws = new /datum/ai_laws/ert_override
	radio = new /obj/item/radio/borg/ert(src)
	radio.recalculateChannels()
	aiCamera = new/obj/item/camera/siliconcam/robot_camera(src)

/mob/living/silicon/robot/ert/Initialize(mapload, connect_to_AI, mob/living/silicon/ai/ai_to_sync_to)
	. = ..()
	var/rnum = rand(1,1000)
	var/borgname = "[eprefix] ERT [rnum]"
	name = borgname
	custom_name = borgname
	real_name = name
	mind = new
	mind.bind_to(src)
	mind.set_original_mob(src)
	mind.assigned_role = SPECIAL_ROLE_ERT
	mind.special_role = SPECIAL_ROLE_ERT
	if(!(mind in SSticker.minds))
		SSticker.minds += mind
	SSticker.mode.ert += mind


/mob/living/silicon/robot/ert/red
	eprefix = "Red"
	force_modules = list("Security", "Engineering", "Medical")
	default_cell_type = /obj/item/stock_parts/cell/hyper

/mob/living/silicon/robot/ert/gamma
	default_cell_type = /obj/item/stock_parts/cell/bluespace
	force_modules = list("Combat", "Engineering", "Medical")
	damage_protection = 5 // Reduce all incoming damage by this number
	eprefix = "Gamma"

// Admin-only borg, the seraph / special ops officer of borgs.
/mob/living/silicon/robot/destroyer
	icon_state = "Droid_Combat"
	base_icon_state = "Droid_Combat"
	modtype = "Destroyer"
	designation = "Destroyer"
	lawupdate = FALSE
	scrambledcodes = TRUE
	has_camera = FALSE
	req_one_access = list(ACCESS_CENT_SPECOPS)
	ionpulse = TRUE
	pdahide = TRUE
	eye_protection = TRUE // Immunity to flashes and the visual part of flashbangs
	ear_protection = TRUE // Immunity to the audio part of flashbangs
	emp_protection = TRUE // Immunity to EMP, due to heavy shielding
	damage_protection = 20 // Reduce all incoming damage by this number. Very high in the case of /destroyer borgs, since it is an admin-only borg.
	can_lock_cover = TRUE
	default_cell_type = /obj/item/stock_parts/cell/bluespace
	has_advanced_reagent_vision = TRUE

/mob/living/silicon/robot/destroyer/init(connect_to_AI = TRUE, mob/living/silicon/ai/ai_to_sync_to = null)
	aiCamera = new/obj/item/camera/siliconcam/robot_camera(src)
	additional_law_channels["Binary"] = ":b "
	laws = new /datum/ai_laws/deathsquad
	module = new /obj/item/robot_module/destroyer(src)
	module.add_languages(src)
	module.add_subsystems_and_actions(src)
	status_flags &= ~CANPUSH
	if(radio)
		qdel(radio)
	radio = new /obj/item/radio/borg/ert/specops(src)
	radio.recalculateChannels()
	playsound(get_turf(src), 'sound/mecha/nominalnano.ogg', 75, FALSE)

/// Handles transitioning between standing normally, and being a roly-poly.
/mob/living/silicon/robot/destroyer/update_rolling_icon()
	base_icon_state = initial(base_icon_state)
	if(selected_item && istype(selected_item, /obj/item/borg/destroyer/mobility))
		base_icon_state = "[base_icon_state]_Roll"
	else
		overlays += "[base_icon_state]-shield"
	icon_state = base_icon_state


/mob/living/silicon/robot/extinguish_light(force = FALSE)
	update_headlamp(1, 150)

/mob/living/silicon/robot/rejuvenate()
	..()
	var/brute = 1000
	var/burn = 1000
	var/list/datum/robot_component/borked_parts = get_damaged_components(TRUE, TRUE, TRUE, TRUE)
	for(var/datum/robot_component/borked_part in borked_parts)
		brute = borked_part.brute_damage
		burn = borked_part.electronics_damage
		borked_part.heal_damage(brute,burn)
		borked_part.install(new borked_part.external_type)

/mob/living/silicon/robot/proc/check_sprite(spritename)
	. = FALSE

	var/static/all_borg_icon_states = icon_states('icons/mob/custom_synthetic/custom-synthetic.dmi')
	if(spritename in all_borg_icon_states)
		. = TRUE

/mob/living/silicon/robot/check_eye_prot()
	return eye_protection

/mob/living/silicon/robot/check_ear_prot()
	return ear_protection

/mob/living/silicon/robot/update_sight()
	if(!client)
		return

	if(stat == DEAD)
		grant_death_vision()
		return

	see_invisible = initial(see_invisible)
	see_in_dark = initial(see_in_dark)
	sight = initial(sight)
	lighting_alpha = initial(lighting_alpha)

	if(client.eye != src)
		var/atom/A = client.eye
		if(A.update_remote_sight(src)) //returns 1 if we override all other sight updates.
			return

	if(sight_mode & BORGMESON)
		sight |= SEE_TURFS
		lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE

	if(sight_mode & BORGXRAY)
		sight |= (SEE_TURFS|SEE_MOBS|SEE_OBJS)
		see_invisible = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
		see_in_dark = 8

	if(sight_mode & BORGTHERM)
		sight |= SEE_MOBS
		lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE

	SEND_SIGNAL(src, COMSIG_MOB_UPDATE_SIGHT)
	sync_lighting_plane_alpha()

/// Used in `robot.dm` when the user presses "Q" by default.
/mob/living/silicon/robot/proc/on_drop_hotkey_press()
	var/obj/item/gripper/G = get_active_hand()
	if(istype(G) && G.gripped_item)
		G.drop_gripped_item() // if the active module is a gripper, try to drop its held item.
	else
		uneq_active() // else unequip the module and put it back into the robot's inventory.
		return

/mob/living/silicon/robot/proc/check_module_damage(makes_sound = TRUE)
	if(!modules_break)
		return
	var/list/broken_modules = list()
	if(health < 50) //Gradual break down of modules as more damage is sustained
		broken_modules += CYBORG_MODULE_THREE
	if(health < 0)
		broken_modules += CYBORG_MODULE_TWO
	if(health < -50)
		broken_modules += CYBORG_MODULE_ONE
	for(var/i in 1 to length(broken_modules))
		if(uneq_module(all_active_items[broken_modules[i]])) // Since a full list of broken modules would be (3, 2, 1) it has to be a bit wonky
			if(makes_sound)
				audible_message(SPAN_WARNING("[src] sounds an alarm! \"SYSTEM ERROR: Module [broken_modules[i]] OFFLINE.\""))
				playsound(loc, 'sound/machines/warning-buzzer.ogg', 50, TRUE)
			to_chat(src, SPAN_USERDANGER("SYSTEM ERROR: Module [broken_modules[i]] OFFLINE."))

/mob/living/silicon/robot/advanced_reagent_vision()
	return has_advanced_reagent_vision

/mob/living/silicon/robot/verb/powerwarn()
	set category = "Robot Commands"
	set name = "Power Warning"

	if(!is_component_functioning("power cell") || !cell || !cell.charge)
		if(!start_audio_emote_cooldown(TRUE, 10 SECONDS))
			to_chat(src, SPAN_WARNING("The low-power capacitor for your speaker system is still recharging, please try again later."))
			return
		visible_message(SPAN_WARNING("The power warning light on [SPAN_NAME("[src]")] flashes urgently."),\
						SPAN_WARNING("You announce you are operating in low power mode."))
		playsound(loc, 'sound/machines/buzz-two.ogg', 50, 0)
	else
		to_chat(src, SPAN_WARNING("You can only use this emote when you're out of charge."))

/mob/living/silicon/robot/can_instant_lockdown()
	if(emagged || ("syndicate" in faction))
		return TRUE
	return FALSE

/mob/living/silicon/robot/proc/set_connected_ai(new_ai)
	if(connected_ai == new_ai)
		return
	. = connected_ai
	connected_ai = new_ai
	if(.)
		var/mob/living/silicon/ai/old_ai = .
		old_ai.connected_robots -= src
	if(connected_ai)
		connected_ai.connected_robots |= src

/mob/living/silicon/robot/proc/gain_external_power()
	SIGNAL_HANDLER //COMSIG_ENTERED_BORGCHARGER
	externally_powered = TRUE

/mob/living/silicon/robot/proc/lose_external_power()
	SIGNAL_HANDLER //COMSIG_EXITED_BORGCHARGER
	externally_powered = FALSE

/mob/living/silicon/robot/proc/has_power_source()
	var/datum/robot_component/cell/cell = get_cell_component()
	if(!cell)
		return externally_powered
	return cell.is_powered() || externally_powered

/mob/living/silicon/robot/can_be_flashed(intensity, override_blindness_check)
	return !eye_protection

/mob/living/silicon/robot/can_remote_apc_interface(obj/machinery/power/apc/ourapc)
	if(ourapc.hacked_by_ruin_AI || ourapc.aidisabled)
		return FALSE
	if(ourapc.malfai && !(src in ourapc.malfai.connected_robots))
		return FALSE
	return TRUE

/mob/living/silicon/robot/update_transform()
	var/matrix/ntransform = matrix(transform)
	var/final_pixel_y = pixel_y
	var/final_dir = dir
	var/changed = 0

	if(resize != RESIZE_DEFAULT_SIZE)
		changed++
		ntransform.Scale(resize)
		ntransform.Translate(0, (resize - 1) * 16) // Pixel Y shift: 1.25 = 4, 1.5 = 8, 2 -> 16, 3 -> 32, 4 -> 48, 5 -> 64
		resize = RESIZE_DEFAULT_SIZE

	if(changed)
		floating = FALSE
		animate(src, transform = ntransform, time = (lying_prev == 0 || lying_angle == 0) ? 2 : 0, pixel_y = final_pixel_y, dir = final_dir, easing = (EASE_IN|EASE_OUT))

/mob/living/silicon/robot/plushify(plushie_override, curse_time)
	if(curse_time == -1)
		QDEL_NULL(mmi)

	if(!module || module.name == "alien hunter module")
		return ..(/obj/item/toy/plushie/borgplushie, curse_time)

	if(module.name in list("security robot module", "combat robot module", "syndicate assault robot module", "NT advanced combat module", "destroyer robot module"))
		return ..(/obj/item/toy/plushie/borgplushie/security, curse_time)

	if(module.name in list("engineering robot module", "saboteur robot module", "drone module")) // Maybe we get drone plushie some day...
		return ..(/obj/item/toy/plushie/borgplushie/engineering, curse_time)

	if(module.name == "miner robot module")
		return ..(/obj/item/toy/plushie/borgplushie/miner, curse_time)

	if(module.name in list("medical robot module", "syndicate medical robot module"))
		return ..(/obj/item/toy/plushie/borgplushie/medical, curse_time)

	if(module.name == "janitorial robot module")
		return ..(/obj/item/toy/plushie/borgplushie/janitor, curse_time)

	if(module.name == "service robot module")
		return ..(/obj/item/toy/plushie/borgplushie/service, curse_time)

	return ..(/obj/item/toy/plushie/borgplushie, curse_time)

/mob/living/silicon/robot/proc/make_shell(obj/item/borg/upgrade/ai/board)
	if(isnull(board))
		stack_trace("make_shell was called without a board argument! This is never supposed to happen!")
		return FALSE
	shell = TRUE
	mmi = board // This is to drop the BORIS module when we deconstruct a shell.
	braintype = "AI Shell"
	name = "AI Shell [rand(100,999)]"
	real_name = name
	GLOB.available_ai_shells |= src
	if(camera)
		camera.c_tag = real_name // Update the camera name too.

/// Reverts a shell back to a unformatted cyborg also drops the BORIS module.
/mob/living/silicon/robot/proc/revert_shell()
	if(!shell)
		return
	notify_ai(DISCONNECT)
	shell = FALSE
	GLOB.available_ai_shells -= src
	name = "Unformatted Cyborg [rand(100,999)]"
	real_name = name
	for(var/obj/item/borg/upgrade/ai/U in src.contents)
		if(U)
			U.forceMove(src.loc)
	if(camera)
		camera.c_tag = real_name
	diag_hud_set_aishell()

/mob/living/silicon/robot/proc/deploy_init(mob/living/silicon/ai/AI)
	real_name = "[AI.real_name] shell [rand(100, 999)] [designation ? "-[designation]" : ""]"	// Randomizing the name so it shows up seperately in the shells list.
	name = real_name
	setup_PDA()
	if(camera)
		camera.c_tag = real_name // Update the camera name too.
	mainframe = AI
	deployed = TRUE
	connected_ai = mainframe
	mainframe.connected_robots |= src
	lawupdate = TRUE
	lawsync()
	if(radio && AI.aiRadio) // AI keeps all channels, including Syndie if it is a Traitor.
		if(AI.aiRadio.syndie)
			radio.make_syndie()
		radio.channels = AI.aiRadio.channels
		for(var/chan in radio.channels)
			radio.secure_radio_connections[chan] = SSradio.add_object(radio, SSradio.radiochannels[chan], RADIO_CHAT)

	diag_hud_set_aishell()
	undeployment_action.Grant(src)

/datum/action/innate/undeployment
	name = "Disconnect from shell"
	desc = "Stop controlling your shell and resume normal core operations."
	button_icon_state = "ai_core"

/datum/action/innate/undeployment/Trigger()
	if(!..())
		return FALSE
	var/mob/living/silicon/robot/R = owner

	R.undeploy()
	return TRUE

/// Undeploys the AI from its shell.
/mob/living/silicon/robot/proc/undeploy()
	if(!deployed || !mind || !mainframe)
		return
	mainframe.redeploy_action.Grant(mainframe)
	mainframe.redeploy_action.last_used_shell = src
	mind.transfer_to(mainframe)
	deployed = FALSE
	mainframe.deployed_shell = null
	undeployment_action.Remove(src)
	if(radio) // Return radio to normal.
		radio.recalculateChannels()
	if(camera)
		camera.c_tag = real_name // Update the camera name too.
	diag_hud_set_aishell()
	mainframe.diag_hud_set_deployed()
	if(mainframe.laws)
		mainframe.laws.show_laws(mainframe) // Always remind the AI when switching.
	if(mainframe.eyeobj)// Makes it so that when an AI undeploys its view isn’t moved to its core.
		mainframe.eyeobj.set_loc(loc)
	mainframe = null

/mob/living/silicon/robot/shell
	shell = TRUE
	allow_rename = FALSE // This is to prevent someone renaming the shell and causing confusion with it.

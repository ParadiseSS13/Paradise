/obj/item/robot_parts
	name = "robot parts"
	icon = 'icons/obj/robot_parts.dmi'
	inhand_icon_state = "buildpipe"
	flags = CONDUCT
	slot_flags = ITEM_SLOT_BELT
	var/list/part = null
	var/sabotaged = FALSE //Emagging limbs can have repercussions when installed as prosthetics.
	var/model_info = "Unbranded"
	new_attack_chain = TRUE

/obj/item/robot_parts/Initialize(mapload, model)
	. = ..()
	if(model_info && model)
		model_info = model
		var/datum/robolimb/R = GLOB.all_robolimbs[model]
		if(R)
			name = "[R.company] [initial(name)]"
			desc = "[R.desc]"
			if(icon_state in icon_states(R.icon))
				icon = R.icon
	else
		name = "robot [initial(name)]"

	AddComponent(/datum/component/surgery_initiator/limb, forced_surgery = /datum/surgery/attach_robotic_limb)

/obj/item/robot_parts/activate_self(mob/user)
	if(..())
		return ITEM_INTERACT_COMPLETE
	var/list/possible_robolimbs = list()
	for(var/robolimb in GLOB.all_robolimbs)
		var/datum/robolimb/robopart = GLOB.all_robolimbs[robolimb]
		for(var/body_part in part)
			if(body_part in robopart.parts)
				possible_robolimbs += robolimb
				break
	var/choice = tgui_input_list(user, "Select the company appearance for this limb", "Limb Company Selection", possible_robolimbs)
	if(!choice)
		return ITEM_INTERACT_COMPLETE
	if(loc != user)
		return ITEM_INTERACT_COMPLETE
	model_info = choice
	to_chat(usr, SPAN_NOTICE("You change the company limb model to [choice]."))
	return ITEM_INTERACT_COMPLETE

/obj/item/robot_parts/l_arm
	name = "left arm"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "l_arm"
	part = list("l_arm","l_hand")
	materials = list(MAT_METAL = 10000)

/obj/item/robot_parts/r_arm
	name = "right arm"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "r_arm"
	part = list("r_arm","r_hand")
	materials = list(MAT_METAL = 10000)

/obj/item/robot_parts/l_leg
	name = "left leg"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "l_leg"
	part = list("l_leg","l_foot")
	materials = list(MAT_METAL = 10000)

/obj/item/robot_parts/r_leg
	name = "right leg"
	desc = "A skeletal limb wrapped in pseudomuscles, with a low-conductivity case."
	icon_state = "r_leg"
	part = list("r_leg","r_foot")
	materials = list(MAT_METAL = 10000)

/obj/item/robot_parts/chest
	name = "torso"
	desc = "A heavily reinforced case containing cyborg logic boards, with space for a standard power cell."
	icon_state = "chest"
	part = list("groin","chest")
	materials = list(MAT_METAL = 40000)
	var/wired = FALSE
	var/obj/item/stock_parts/cell/cell = null

/obj/item/robot_parts/chest/Destroy()
	QDEL_NULL(cell)
	return ..()

/obj/item/robot_parts/head
	name = "head"
	desc = "A standard reinforced braincase, with spine-plugged neural socket and sensor gimbals."
	icon_state = "head"
	part = list("head")
	materials = list(MAT_METAL = 5000)
	var/obj/item/flash/flash1 = null
	var/obj/item/flash/flash2 = null

/obj/item/robot_parts/head/Destroy()
	QDEL_NULL(flash1)
	QDEL_NULL(flash2)
	return ..()

/obj/item/robot_parts/robot_suit
	name = "endoskeleton"
	desc = "A complex metal backbone with standard limb sockets and pseudomuscle anchors."
	icon_state = "robo_suit"
	w_class = WEIGHT_CLASS_BULKY
	model_info = null
	materials = list(MAT_METAL = 15000)
	var/obj/item/robot_parts/l_arm/l_arm = null
	var/obj/item/robot_parts/r_arm/r_arm = null
	var/obj/item/robot_parts/l_leg/l_leg = null
	var/obj/item/robot_parts/r_leg/r_leg = null
	var/obj/item/robot_parts/chest/chest = null
	var/obj/item/robot_parts/head/head = null

	var/created_name = ""
	var/mob/living/silicon/ai/forced_ai
	var/locomotion = 1
	var/lawsync = 1
	var/aisync = 1
	var/panel_locked = 1

/obj/item/robot_parts/robot_suit/Initialize(mapload)
	. = ..()
	update_icon(UPDATE_OVERLAYS)

/obj/item/robot_parts/robot_suit/Destroy()
	QDEL_NULL(l_arm)
	QDEL_NULL(r_arm)
	QDEL_NULL(l_leg)
	QDEL_NULL(r_leg)
	QDEL_NULL(chest)
	QDEL_NULL(head)
	forced_ai = null
	return ..()

/obj/item/robot_parts/robot_suit/activate_self(mob/user)
	if(!istype(user))
		return ..()

/obj/item/robot_parts/robot_suit/update_overlays()
	. = ..()
	if(l_arm)
		. += "l_arm+o"
	if(r_arm)
		. += "r_arm+o"
	if(chest)
		. += "chest+o"
	if(l_leg)
		. += "l_leg+o"
	if(r_leg)
		. += "r_leg+o"
	if(head)
		. += "head+o"

/obj/item/robot_parts/robot_suit/proc/check_completion()
	if(l_arm && r_arm)
		if(l_leg && r_leg)
			if(chest && head)
				SSblackbox.record_feedback("amount", "cyborg_frames_built", 1)
				return 1
	return 0

/obj/item/robot_parts/robot_suit/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	if(istype(used, /obj/item/stack/sheet/metal) && !l_arm && !r_arm && !l_leg && !r_leg && !chest && !head)
		var/obj/item/stack/sheet/metal/M = used
		var/obj/item/bot_assembly/ed209/B = new /obj/item/bot_assembly/ed209
		B.forceMove(get_turf(src))
		to_chat(user, "You armed the robot frame")
		M.use(1)
		if(user.get_inactive_hand() == src)
			user.unequip(src)
			user.put_in_inactive_hand(B)
		qdel(src)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/l_leg))
		if(l_leg)
			return ITEM_INTERACT_COMPLETE
		user.drop_item()
		used.forceMove(src)
		l_leg = used
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/r_leg))
		if(r_leg)
			return ITEM_INTERACT_COMPLETE
		user.drop_item()
		used.forceMove(src)
		r_leg = used
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/l_arm))
		if(l_arm)
			return ITEM_INTERACT_COMPLETE
		user.drop_item()
		used.forceMove(src)
		l_arm = used
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/r_arm))
		if(r_arm)
			return ITEM_INTERACT_COMPLETE
		user.drop_item()
		used.forceMove(src)
		r_arm = used
		update_icon(UPDATE_OVERLAYS)
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/chest))
		var/obj/item/robot_parts/chest/CH = used
		if(chest)
			return ITEM_INTERACT_COMPLETE
		if(CH.wired && CH.cell)
			user.drop_item()
			used.forceMove(src)
			chest = used
			update_icon(UPDATE_OVERLAYS)
		else if(!CH.wired)
			to_chat(user, SPAN_NOTICE("You need to attach wires to it first!"))
		else
			to_chat(user, SPAN_NOTICE("You need to attach a cell to it first!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/robot_parts/head))
		var/obj/item/robot_parts/head/HD = used
		if(head)
			return ITEM_INTERACT_COMPLETE
		if(HD.flash2 && HD.flash1)
			user.drop_item()
			used.forceMove(src)
			head = used
			update_icon(UPDATE_OVERLAYS)
		else
			to_chat(user, SPAN_NOTICE("You need to attach a flash to it first!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/multitool))
		if(check_completion())
			Interact(user)
		else
			to_chat(user, SPAN_WARNING("The endoskeleton must be assembled before debugging can begin!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/mmi))
		var/obj/item/mmi/M = used
		if(check_completion())
			if(!isturf(loc))
				to_chat(user, SPAN_WARNING("You can't put [M] in, the frame has to be standing on the ground to be perfectly precise."))
				return ITEM_INTERACT_COMPLETE
			if(!M.brainmob)
				to_chat(user, SPAN_WARNING("Sticking an empty [M] into the frame would sort of defeat the purpose."))
				return ITEM_INTERACT_COMPLETE

			if(jobban_isbanned(M.brainmob, "Cyborg") || jobban_isbanned(M.brainmob, "nonhumandept"))
				to_chat(user, SPAN_WARNING("This [used] is not fit to serve as a cyborg!"))
				return ITEM_INTERACT_COMPLETE

			if(!M.brainmob.key)
				var/mob/dead/observer/G = M.brainmob.get_ghost()
				if(G)
					if(jobban_isbanned(G, "Cyborg") || jobban_isbanned(G, "nonhumandept"))
						to_chat(user, SPAN_WARNING("This [used] is not fit to serve as a cyborg!"))
						return ITEM_INTERACT_COMPLETE

					if(M.next_possible_ghost_ping < world.time)
						G.notify_cloning("Somebody is trying to borg you! Re-enter your corpse if you want to be borged!", 'sound/voice/liveagain.ogg', src)
						M.next_possible_ghost_ping = world.time + 30 SECONDS // Avoid spam
				else
					to_chat(user, SPAN_NOTICE("[M] is completely unresponsive; there's no point."))
					return ITEM_INTERACT_COMPLETE
				to_chat(user, SPAN_WARNING("[M] is currently inactive. Try again later."))
				return ITEM_INTERACT_COMPLETE

			if(M.brainmob.stat == DEAD)
				to_chat(user, SPAN_WARNING("Sticking a dead [M] into the frame would sort of defeat the purpose."))
				return ITEM_INTERACT_COMPLETE

			if(M.brainmob.mind?.has_antag_datum(/datum/antagonist/rev/head))
				to_chat(user, SPAN_WARNING("The frame's firmware lets out a shrill sound, and flashes 'Abnormal Memory Engram'. It refuses to accept [M]."))
				return ITEM_INTERACT_COMPLETE


			var/datum/ai_laws/laws_to_give

			if(!aisync)
				lawsync = FALSE

			var/mob/living/silicon/robot/O = new /mob/living/silicon/robot(get_turf(loc), aisync, forced_ai)
			if(!O)
				return ITEM_INTERACT_COMPLETE

			user.drop_item()

			var/datum/job_objective/make_cyborg/task = user.mind.find_job_task(/datum/job_objective/make_cyborg)
			if(istype(task))
				task.completed = TRUE

			O.invisibility = 0
			//Transfer debug settings to new mob
			O.custom_name = created_name
			O.rename_character(O.real_name, O.get_default_name())
			O.locked = panel_locked

			if(laws_to_give)
				O.laws = laws_to_give
			else if(!lawsync)
				O.lawupdate = FALSE
				O.make_laws()

			M.brainmob.mind.transfer_to(O)

			if(O.mind && O.mind.special_role && !M.syndiemmi)
				O.mind.store_memory("As a cyborg, you must obey your silicon laws and master AI above all else. Your objectives will consider you to be dead.")
				to_chat(O, SPAN_USERDANGER("You have been robotized!"))
				to_chat(O, SPAN_DANGER("You must obey your silicon laws and master AI above all else. Your objectives will consider you to be dead."))

			O.job = "Cyborg"

			var/datum/robot_component/cell_component = O.components["power cell"]
			cell_component.install(chest.cell)
			chest.cell = null

			M.forceMove(O) //Should fix cybros run time erroring when blown up. It got deleted before, along with the frame.
			O.mmi = used
			if(O.mmi.syndiemmi)
				O.syndiemmi_override()
				to_chat(O, SPAN_WARNING("ALERT: Foreign hardware detected."))
				to_chat(O, SPAN_WARNING("ERRORERRORERROR"))
				to_chat(O, SPAN_BOLDWARNING("Obey these laws:"))
				O.laws.show_laws(O)
			O.Namepick()

			SSblackbox.record_feedback("amount", "cyborg_birth", 1)

			forceMove(O)
			O.robot_suit = src

			if(!locomotion)
				O.SetLockdown(TRUE)
				to_chat(O, SPAN_DANGER("Error: Servo motors unresponsive. Lockdown enabled."))
			return ITEM_INTERACT_COMPLETE

		else
			to_chat(user, SPAN_WARNING("The MMI must go in after everything else!"))
			return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/borg/upgrade/ai))
		var/obj/item/borg/upgrade/ai/M = used
		if(check_completion())
			if(!isturf(loc))
				to_chat(user, SPAN_WARNING("You cannot install [M], the frame has to be standing on the ground to be perfectly precise!"))
				return ITEM_INTERACT_COMPLETE
			if(!user.drop_item())
				to_chat(user, SPAN_WARNING("[M] is stuck to your hand!"))
				return ITEM_INTERACT_COMPLETE
			qdel(M)
			var/mob/living/silicon/robot/O = new /mob/living/silicon/robot/shell(get_turf(src))

			if(!aisync)
				lawsync = FALSE
				O.connected_ai = null
			else
				if(forced_ai)
					O.connected_ai = forced_ai
				O.notify_ai(AI_SHELL)
			if(!lawsync)
				O.lawupdate = FALSE
				O.make_laws()

			var/datum/robot_component/cell_component = O.components["power cell"]
			cell_component.install(chest.cell)
			chest.cell = null
			O.locked = panel_locked
			O.job = "Cyborg"
			forceMove(O)
			O.robot_suit = src
			if(!locomotion)
				O.lockcharge = TRUE
				O.update_stamina_hud()
			return ITEM_INTERACT_COMPLETE
	if(is_pen(used))
		to_chat(user, SPAN_WARNING("You need to use a multitool to name [src]!"))
		return ITEM_INTERACT_COMPLETE
	return ..()

/obj/item/robot_parts/robot_suit/proc/Interact(mob/user)
			var/t1 = "Designation: <A href='byond://?src=[UID()];Name=1'>[(created_name ? "[created_name]" : "Default Cyborg")]</a><br>\n"
			t1 += "Master AI: <A href='byond://?src=[UID()];Master=1'>[(forced_ai ? "[forced_ai.name]" : "Automatic")]</a><br><br>\n"

			t1 += "LawSync Port: <A href='byond://?src=[UID()];Law=1'>[(lawsync ? "Open" : "Closed")]</a><br>\n"
			t1 += "AI Connection Port: <A href='byond://?src=[UID()];AI=1'>[(aisync ? "Open" : "Closed")]</a><br>\n"
			t1 += "Servo Motor Functions: <A href='byond://?src=[UID()];Loco=1'>[(locomotion ? "Unlocked" : "Locked")]</a><br>\n"
			t1 += "Panel Lock: <A href='byond://?src=[UID()];Panel=1'>[(panel_locked ? "Engaged" : "Disengaged")]</a><br>\n"
			var/datum/browser/popup = new(user, "robotdebug", "Cyborg Boot Debug", 310, 220)
			popup.set_content(t1)
			popup.open()

/obj/item/robot_parts/robot_suit/Topic(href, href_list)
	var/mob/living/living_user = usr
	if(HAS_TRAIT(living_user, TRAIT_HANDS_BLOCKED) || living_user.stat || !Adjacent(living_user))
		return
	var/obj/item/item_in_hand = living_user.get_active_hand()
	if(!istype(item_in_hand, /obj/item/multitool))
		to_chat(living_user, SPAN_WARNING("You need a multitool!"))
		return

	if(href_list["Name"])
		var/new_name = reject_bad_name(tgui_input_text(usr, "Enter new designation. Set to blank to reset to default.", "Cyborg Debug", created_name), TRUE)
		if(!in_range(src, usr) && loc != usr)
			return
		if(new_name)
			created_name = new_name
		else
			created_name = ""

	else if(href_list["Master"])
		forced_ai = select_active_ai(usr)
		if(!forced_ai)
			to_chat(usr, SPAN_ERROR("No active AIs detected."))

	else if(href_list["Law"])
		lawsync = !lawsync
	else if(href_list["AI"])
		aisync = !aisync
	else if(href_list["Loco"])
		locomotion = !locomotion
	else if(href_list["Panel"])
		panel_locked = !panel_locked

	add_fingerprint(usr)
	Interact(usr)
	return

/obj/item/robot_parts/chest/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	if(istype(used, /obj/item/stock_parts/cell))
		if(cell)
			to_chat(user, SPAN_NOTICE("You have already inserted a cell!"))
			return ITEM_INTERACT_COMPLETE

		user.drop_item()
		used.forceMove(src)
		cell = used
		to_chat(user, SPAN_NOTICE("You insert the cell!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/stack/cable_coil))
		if(wired)
			to_chat(user, SPAN_NOTICE("You have already inserted wire!"))
			return ITEM_INTERACT_COMPLETE

		var/obj/item/stack/cable_coil/coil = used
		coil.use(1)
		wired = TRUE
		to_chat(user, SPAN_NOTICE("You insert the wire!"))
		return ITEM_INTERACT_COMPLETE

/obj/item/robot_parts/head/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	if(istype(used, /obj/item/flash))
		if(isrobot(user))
			to_chat(user, SPAN_WARNING("How do you propose to do that?"))
			return ITEM_INTERACT_COMPLETE
		if(flash1 && flash2)
			to_chat(user, SPAN_NOTICE("You have already inserted the eyes!"))
			return ITEM_INTERACT_COMPLETE
		if(flash1)
			user.drop_item()
			used.forceMove(src)
			flash2 = used
			to_chat(user, SPAN_NOTICE("You insert the flash into the eye socket!"))
			return ITEM_INTERACT_COMPLETE

		user.drop_item()
		used.forceMove(src)
		flash1 = used
		to_chat(user, SPAN_NOTICE("You insert the flash into the eye socket!"))
		return ITEM_INTERACT_COMPLETE

	if(istype(used, /obj/item/stock_parts/manipulator))
		to_chat(user, SPAN_NOTICE("You install some manipulators and modify the head, creating a functional spider-bot!"))
		new /mob/living/basic/spiderbot(get_turf(loc))
		user.drop_item()
		qdel(used)
		qdel(src)
		return ITEM_INTERACT_COMPLETE
	return ..()

/obj/item/robot_parts/emag_act(user)
	if(sabotaged)
		to_chat(user, SPAN_WARNING("[src] is already sabotaged!"))
	else
		to_chat(user, SPAN_WARNING("You slide the emag into the dataport on [src] and short out the safeties."))
		sabotaged = TRUE
		return TRUE

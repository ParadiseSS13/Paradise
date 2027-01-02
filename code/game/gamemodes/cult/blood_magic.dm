/// Blood magic handles the creation of blood spells (formerly talismans)
/datum/action/innate/cult/blood_magic
	name = "Prepare Blood Magic"
	button_icon_state = "carve"
	desc = "Prepare blood magic by carving runes into your flesh. This is easier with an <b>empowering rune</b>."
	default_button_position = DEFAULT_BLOODSPELLS
	var/list/spells = list()
	var/channeling = FALSE
	/// If the magic has been enhanced somehow, likely due to a crimson medallion.
	var/magic_enhanced = FALSE

/datum/action/innate/cult/blood_magic/Remove()
	for(var/X in spells)
		qdel(X)
	..()

/datum/action/innate/cult/blood_magic/Activate()
	var/rune = FALSE
	var/limit = RUNELESS_MAX_BLOODCHARGE
	for(var/obj/effect/rune/empower/R in range(1, owner))
		rune = TRUE
		limit = magic_enhanced ? ENHANCED_BLOODCHARGE : MAX_BLOODCHARGE
		break
	if(length(spells) >= limit)
		if(rune)
			to_chat(owner, SPAN_CULTITALIC("You cannot store more than [MAX_BLOODCHARGE] spell\s. <b>Pick a spell to remove.</b>"))
			remove_spell("You cannot store more than [MAX_BLOODCHARGE] spell\s, pick a spell to remove.")
		else
			to_chat(owner, SPAN_CULTITALIC("You cannot store more than [RUNELESS_MAX_BLOODCHARGE] spell\s without an empowering rune! <b>Pick a spell to remove.</b>"))
			remove_spell("You cannot store more than [RUNELESS_MAX_BLOODCHARGE] spell\s without an empowering rune, pick a spell to remove.")
		return
	var/entered_spell_name
	var/datum/action/innate/cult/blood_spell/BS
	var/list/possible_spells = list()

	for(var/I in subtypesof(/datum/action/innate/cult/blood_spell))
		var/datum/action/innate/cult/blood_spell/J = I
		var/cult_name = initial(J.name)
		possible_spells[cult_name] = J
	if(length(spells))
		possible_spells += "(REMOVE SPELL)"
	entered_spell_name = tgui_input_list(owner, "Pick a blood spell to prepare...", "Spell Choices", possible_spells)
	if(entered_spell_name == "(REMOVE SPELL)")
		remove_spell()
		return
	BS = possible_spells[entered_spell_name]
	if(QDELETED(src) || owner.incapacitated() || !BS || (rune && !(locate(/obj/effect/rune/empower) in range(1, owner))) || (length(spells) >= limit))
		return

	if(!channeling)
		channeling = TRUE
		to_chat(owner, SPAN_CULTITALIC("You begin to carve unnatural symbols into your flesh!"))
	else
		to_chat(owner, SPAN_WARNING("You are already invoking blood magic!"))
		return

	if(do_after(owner, 100 - rune * 60, target = owner))
		if(ishuman(owner))
			var/mob/living/carbon/human/H = owner
			if(H.dna && (NO_BLOOD in H.dna.species.species_traits))
				H.cult_self_harm(3 - rune * 2)
			else
				H.bleed(20 - rune * 12)
		var/datum/action/innate/cult/blood_spell/new_spell = new BS(owner)
		spells += new_spell
		new_spell.Grant(owner, src)
		to_chat(owner, SPAN_CULT("Your wounds glow with power, you have prepared a [new_spell.name] invocation!"))
		SSblackbox.record_feedback("tally", "cult_spells_prepared", 1, "[new_spell.name]")
	channeling = FALSE

/datum/action/innate/cult/blood_magic/proc/remove_spell()
	var/nullify_spell = tgui_input_list(owner, "Pick a spell to remove", "Current Spells", spells)
	if(nullify_spell)
		qdel(nullify_spell)

/// The next generation of talismans, handles storage/creation of blood magic
/datum/action/innate/cult/blood_spell
	name = "Blood Magic"
	button_icon_state = "telerune"
	desc = "Fear the Old Blood."
	default_button_position = SCRN_OBJ_CULT_LIST
	var/charges = 1
	var/magic_path = null
	var/obj/item/melee/blood_magic/hand_magic
	var/datum/action/innate/cult/blood_magic/all_magic
	var/base_desc //To allow for updating tooltips
	var/invocation = "Hoi there something's wrong!"
	var/health_cost = 0
	/// Have we already been positioned into our starting location?
	var/positioned = FALSE
	var/mutable_appearance/button_charge_count

/datum/action/innate/cult/blood_spell/New(target)
	. = ..()
	button_charge_count = image('icons/effects/effects.dmi', icon_state = "nothing")

/datum/action/innate/cult/blood_spell/proc/get_panel_text()
	if(initial(charges) == 1)
		return
	var/available_charges = hand_magic ? "[hand_magic.uses]" : "[charges]"
	return "[available_charges]/[initial(charges)]"

/datum/action/innate/cult/blood_spell/update_button_status(atom/movable/screen/movable/action_button/button, force)
	. = ..()
	if(!button)
		return
	button.overlays -= button_charge_count

	var/text = get_panel_text()
	if(!text || !button)
		return
	button_charge_count.maptext = "<div style=\"font-size:8pt;color:white;font:'Small Fonts';text-align:center;\" valign=\"bottom\">[text]</div>"
	button.overlays |= button_charge_count

/datum/action/innate/cult/blood_spell/Grant(mob/living/owner, datum/action/innate/cult/blood_magic/BM)
	if(health_cost)
		desc += "<br>Deals <u>[health_cost] damage</u> to your arm per use."
	base_desc = desc
	desc += "<br><b><u>Has [charges] use\s remaining</u></b>."
	all_magic = BM
	// todo blood magic guh
	// button.ordered = FALSE
	..()

/datum/action/innate/cult/blood_spell/Remove()
	if(all_magic)
		all_magic.spells -= src
	if(hand_magic)
		qdel(hand_magic)
		hand_magic = null
	..()

/datum/action/innate/cult/blood_spell/IsAvailable(show_message = TRUE)
	if(!IS_CULTIST(owner) || owner.incapacitated() || !charges)
		return FALSE
	return ..()

/datum/action/innate/cult/blood_spell/Activate()
	if(owner.holy_check())
		return
	if(magic_path) // If this spell flows from the hand
		if(!hand_magic) // If you don't already have the spell active
			hand_magic = new magic_path(owner, src)
			if(!owner.put_in_hands(hand_magic))
				qdel(hand_magic)
				hand_magic = null
				to_chat(owner, SPAN_WARNING("You have no empty hand for invoking blood magic!"))
				return
			to_chat(owner, SPAN_CULTITALIC("Your wounds glow as you invoke the [name]."))

		else // If the spell is active, and you clicked on the button for it
			qdel(hand_magic)
			hand_magic = null

//the spell list

/datum/action/innate/cult/blood_spell/stun
	name = "Stun"
	desc = "Will knock down and mute a victim on contact. Strike them with a cult blade to complete the invocation, stunning them and extending the mute."
	button_icon_state = "stun"
	magic_path = /obj/item/melee/blood_magic/stun
	health_cost = 10

/datum/action/innate/cult/blood_spell/teleport
	name = "Teleport"
	desc = "Empowers your hand to teleport yourself or another cultist to a teleport rune on contact."
	button_icon_state = "teleport"
	magic_path = /obj/item/melee/blood_magic/teleport
	health_cost = 7

/datum/action/innate/cult/blood_spell/emp
	name = "Electromagnetic Pulse"
	desc = "Releases an Electromagnetic Pulse, affecting nearby non-cultists. <b>The pulse will still affect you.</b>"
	button_icon_state = "emp"
	health_cost = 10
	invocation = "Ta'gh fara'qha fel d'amar det!"

/datum/action/innate/cult/blood_spell/emp/Grant(mob/living/owner)
	if(ishuman(owner))
		var/mob/living/carbon/human/H = owner
		var/oof = FALSE
		for(var/obj/item/organ/external/E in H.bodyparts)
			if(E.is_robotic())
				oof = TRUE
				break
		if(!oof)
			for(var/obj/item/organ/internal/I in H.internal_organs)
				if(I.is_robotic())
					oof = TRUE
					break
		if(oof)
			to_chat(owner, SPAN_USERDANGER("You get the feeling this is a bad idea."))
	..()

/datum/action/innate/cult/blood_spell/emp/Activate()
	if(owner.holy_check())
		return
	owner.visible_message(SPAN_WARNING("[owner]'s body flashes a bright blue!"), \
						SPAN_CULTITALIC("You speak the cursed words, channeling an electromagnetic pulse from your body."))
	owner.emp_act(EMP_LIGHT)
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(empulse), owner, 2, 5, TRUE, "cult")
	owner.whisper(invocation)
	charges--
	if(charges <= 0)
		qdel(src)

/datum/action/innate/cult/blood_spell/shackles
	name = "Shadow Shackles"
	desc = "Empowers your hand to start handcuffing victim on contact, and mute them if successful."
	button_icon_state = "shackles"
	charges = 4
	magic_path = /obj/item/melee/blood_magic/shackles

/datum/action/innate/cult/blood_spell/construction
	name = "Twisted Construction"
	desc = "Empowers your hand to corrupt certain metalic objects.<br><u>Converts:</u><br>Plasteel into runed metal<br>50 metal into a construct shell<br>Cyborg shells into construct shells<br>Airlocks into brittle runed airlocks after a delay (harm intent)"
	button_icon_state = "transmute"
	magic_path = "/obj/item/melee/blood_magic/construction"
	health_cost = 12

/datum/action/innate/cult/blood_spell/dagger
	name = "Summon Dagger"
	desc = "Summon a ritual dagger, necessary to scribe runes."
	button_icon_state = "cult_dagger"

/datum/action/innate/cult/blood_spell/dagger/New()
	button_icon_state = GET_CULT_DATA(dagger_icon, "cult_dagger")
	..()

/datum/action/innate/cult/blood_spell/dagger/Activate()
	var/turf/T = get_turf(owner)
	owner.visible_message(SPAN_WARNING("[owner]'s hand glows red for a moment."), \
						SPAN_CULTITALIC("Red light begins to shimmer and take form within your hand!"))
	var/obj/item/melee/cultblade/dagger/O = new(T)
	if(owner.put_in_hands(O))
		to_chat(owner, SPAN_WARNING("A [O.name] appears in your hand!"))
	else
		owner.visible_message(SPAN_WARNING("A [O.name] appears at [owner]'s feet!"), \
							SPAN_CULTITALIC("A [O.name] materializes at your feet."))
	playsound(owner, 'sound/magic/cult_spell.ogg', 25, TRUE, SOUND_RANGE_SET(4))
	charges--
	desc = base_desc
	desc += "<br><b><u>Has [charges] use\s remaining</u></b>."
	if(charges <= 0)
		qdel(src)

/datum/action/innate/cult/blood_spell/equipment
	name = "Summon Equipment"
	desc = "Empowers your hand to summon combat gear onto a cultist you touch, including cult armor into open slots, a cult bola, and a cult sword."
	button_icon_state = "equip"
	magic_path = /obj/item/melee/blood_magic/armor

/datum/action/innate/cult/blood_spell/horror
	name = "Hallucinations"
	desc = "Gives hallucinations to a target at range. A silent and invisible spell."
	button_icon_state = "horror"
	var/datum/spell/horror/PH
	charges = 4

/datum/action/innate/cult/blood_spell/horror/New()
	PH = new()
	PH.attached_action = src
	..()

/datum/action/innate/cult/blood_spell/horror/Destroy()
	var/datum/spell/horror/destroy = PH
	. = ..()
	if(!QDELETED(destroy))
		QDEL_NULL(destroy)

/datum/action/innate/cult/blood_spell/horror/Activate()
	PH.toggle(owner) //the important bit
	return TRUE

/datum/spell/horror
	ranged_mousepointer = 'icons/mouse_icons/cult_target.dmi'
	base_cooldown = 1 SECONDS
	var/datum/action/innate/cult/blood_spell/attached_action

/datum/spell/horror/Destroy()
	var/datum/action/innate/cult/blood_spell/AA = attached_action
	. = ..()
	if(!QDELETED(AA))
		QDEL_NULL(AA)

/datum/spell/horror/create_new_targeting()
	var/datum/spell_targeting/click/T = new()
	T.range = 7
	T.click_radius = -1
	return T

/datum/spell/horror/can_cast(mob/user, charge_check, show_message)
	if(!user.mind)
		if(show_message)
			to_chat(user, SPAN_WARNING("You shouldn't have this spell! Something's wrong."))
		return FALSE

	if(!holy_area_cancast && user.holy_check())
		return FALSE

	if(charge_check)
		if(cooldown_handler.is_on_cooldown())
			if(show_message)
				to_chat(user, still_recharging_msg)
			return FALSE

	if(!ghost)
		if(user.stat && !stat_allowed)
			if(show_message)
				to_chat(user, SPAN_NOTICE("You can't cast this spell while incapacitated."))
			return FALSE
		if(ishuman(user) && (invocation_type == "whisper" || invocation_type == "shout") && user.is_muzzled())
			if(show_message)
				to_chat(user, "Mmmf mrrfff!")
			return FALSE

	return TRUE

/datum/spell/horror/proc/toggle(mob/user)
	if(active)
		remove_ranged_ability(user, SPAN_CULT("You dispel the magic..."))
	else
		add_ranged_ability(user, SPAN_CULT("You prepare to horrify a target..."))

/datum/spell/horror/InterceptClickOn(mob/living/user, params, atom/target) //This should not exist
	if(user.ranged_ability != src)
		to_chat(user, SPAN_WARNING("<b>[user.ranged_ability.name]</b> has been disabled."))
		user.ranged_ability.remove_ranged_ability(user)
		return TRUE //TRUE for failed, FALSE for passed.
	user.face_atom(target)
	if(targeting)
		targeting.InterceptClickOn(user, params, target, src)
	if(user.incapacitated() || !IS_CULTIST(user))
		user.ranged_ability.remove_ranged_ability(user)
		return TRUE
	if(user.holy_check())
		return TRUE
	var/turf/T = get_turf(user)
	if(!isturf(T))
		return TRUE
	if(target in view(7, user))
		if(!ishuman(target) || IS_CULTIST(target))
			return TRUE
		var/mob/living/carbon/human/H = target
		H.Hallucinate(120 SECONDS)
		attached_action.charges--
		attached_action.desc = attached_action.base_desc
		attached_action.desc += "<br><b><u>Has [attached_action.charges] use\s remaining</u></b>."
		attached_action.build_all_button_icons()
		to_chat(user, SPAN_CULT("<b>[H] has been cursed with living nightmares!</b>"))
		if(attached_action.charges <= 0)
			to_chat(user, SPAN_CULT("You have exhausted the spell's power!"))
			qdel(src)
		return TRUE

/datum/action/innate/cult/blood_spell/veiling
	name = "Conceal Presence"
	desc = "Alternates between hiding and revealing nearby cult structures, cult airlocks and runes."
	invocation = "Kla'atu barada nikt'o!"
	button_icon_state = "veiling"
	charges = 10
	var/revealing = FALSE //if it reveals or not

/datum/action/innate/cult/blood_spell/veiling/Activate()
	if(owner.holy_check())
		return
	if(!revealing) // Hiding stuff
		owner.visible_message(SPAN_WARNING("Thin grey dust falls from [owner]'s hand!"), \
		SPAN_CULTITALIC("You invoke the veiling spell, hiding nearby runes and cult structures."))
		charges--
		if(!IS_ACOLYTE(owner) && !SSticker.mode.cult_team?.cult_risen || !SSticker.mode.cult_team?.cult_ascendant)
			playsound(owner, 'sound/magic/smoke.ogg', 25, TRUE, SOUND_RANGE_SET(4)) // If Cult is risen/ascendant.
		else
			playsound(owner, 'sound/magic/smoke.ogg', 25, TRUE, SOUND_RANGE_SET(1)) // If Cult is unpowered.
		owner.whisper(invocation)
		for(var/obj/O in range(4, owner))
			O.cult_conceal()
		revealing = TRUE // Switch on use
		name = "Reveal Runes"
		button_icon_state = "revealing"

	else // Unhiding stuff
		owner.visible_message(SPAN_WARNING("A flash of light shines from [owner]'s hand!"), \
		SPAN_CULTITALIC("You invoke the counterspell, revealing nearby runes and cult structures."))
		charges--
		owner.whisper(invocation)
		if(!IS_ACOLYTE(owner) && !SSticker.mode.cult_team?.cult_risen || !SSticker.mode.cult_team?.cult_ascendant)
			playsound(owner, 'sound/misc/enter_blood.ogg', 25, TRUE, SOUND_RANGE_SET(7)) // If Cult is risen/ascendant.
		else
			playsound(owner, 'sound/magic/smoke.ogg', 25, TRUE, SOUND_RANGE_SET(1)) // If Cult is unpowered.
		for(var/obj/O in range(5, owner)) // Slightly higher in case we arent in the exact same spot
			O.cult_reveal()
		revealing = FALSE // Switch on use
		name = "Conceal Runes"
		button_icon_state = "veiling"
	if(charges <= 0)
		qdel(src)
	desc = "[revealing ? "Reveals" : "Conceals"] nearby cult structures, airlocks, and runes."
	desc += "<br><b><u>Has [charges] use\s remaining</u></b>."
	build_all_button_icons()

/datum/action/innate/cult/blood_spell/manipulation
	name = "Blood Rites"
	desc = "Empowers your hand to manipulate blood. Use on blood or a noncultist to absorb blood to be used later, use on yourself or another cultist to heal them using absorbed blood. \
		\nUse the spell in-hand to cast advanced rites, such as summoning a magical blood spear, firing blood projectiles out of your hands, and more!"
	invocation = "Fel'th Dol Ab'orod!"
	button_icon_state = "manip"
	charges = 5
	magic_path = /obj/item/melee/blood_magic/manipulator

/datum/action/innate/cult/blood_spell/manipulation/get_panel_text()
	return hand_magic ? "[hand_magic.uses]" : "[charges]"

// The "magic hand" items
/obj/item/melee/blood_magic
	name = "magical aura"
	desc = "A sinister looking aura that distorts the flow of reality around it."
	icon = 'icons/obj/weapons/magical_weapons.dmi'
	icon_state = "disintegrate"
	inhand_icon_state = "disintegrate"
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	flags = ABSTRACT | DROPDEL
	w_class = WEIGHT_CLASS_HUGE
	throw_range = 0
	throw_speed = 0
	/// Does it have a source, AKA bloody empowerment.
	var/has_source = TRUE
	var/invocation
	var/uses = 1
	var/health_cost = 0 //The amount of health taken from the user when invoking the spell
	var/datum/action/innate/cult/blood_spell/source
	var/antimagic_flags = MAGIC_RESISTANCE_HOLY

/obj/item/melee/blood_magic/Initialize(mapload, spell)
	. = ..()
	if(spell && has_source)
		source = spell
		uses = source.charges
		health_cost = source.health_cost

/obj/item/melee/blood_magic/Destroy()
	if(has_source && !QDELETED(source))
		if(uses <= 0)
			source.hand_magic = null
			qdel(source)
			source = null
		else
			source.hand_magic = null
			source.charges = uses
			source.desc = source.base_desc
			source.desc += "<br><b><u>Has [uses] use\s remaining</u></b>."
			source.build_all_button_icons()
	return ..()

/obj/item/melee/blood_magic/customised_abstract_text(mob/living/carbon/owner)
	return SPAN_WARNING("[owner.p_their(TRUE)] [owner.l_hand == src ? "left hand" : "right hand"] is burning in blood-red fire.")

/obj/item/melee/blood_magic/activate_self(mob/living/user)
	if(..())
		return ITEM_INTERACT_COMPLETE

/obj/item/melee/blood_magic/proc/check_use(mob/living/target, mob/living/carbon/user)
	if(!iscarbon(user) || !IS_CULTIST(user))
		to_chat(user, SPAN_WARNING("The spell fizzles in your hands!"))
		uses = 0
		qdel(src)
		return FALSE
	if(target.can_block_magic(MAGIC_RESISTANCE_HOLY))
		to_chat(user, SPAN_DANGER("[target] absorbs your spell!"))
		uses = 0
		qdel(src)
		return FALSE
	add_attack_logs(user, target, "used a cult spell ([src]) on")
	target.store_last_attacker(user)
	return TRUE

/obj/item/melee/blood_magic/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!ismob(target))
		return NONE
	if(!check_use(target, user))
		return ITEM_INTERACT_COMPLETE
	if(invocation)
		user.whisper(invocation)

/obj/item/melee/blood_magic/proc/update_uses(mob/living/carbon/human/user)
	uses--
	if(health_cost && ishuman(user))
		user.cult_self_harm(health_cost)
	if(uses <= 0)
		qdel(src)
	else if(source)
		source.desc = source.base_desc
		source.desc += "<br><b><u>Has [uses] use\s remaining</u></b>."
		source.build_all_button_icons()

//The spell effects

//stun
/obj/item/melee/blood_magic/stun
	name = "Stunning Aura"
	desc = "Will knock down and mute a victim on contact. Strike them with a cult blade to complete the invocation, stunning them and extending the mute."
	color = RUNE_COLOR_RED
	invocation = "Fuu ma'jin!"

/obj/item/melee/blood_magic/stun/Initialize(mapload, spell)
	. = ..()
	if(source && IS_ACOLYTE(source.owner))
		icon_state = "acolyte-stun"
		color = null

/obj/item/melee/blood_magic/stun/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!isliving(target))
		return NONE
	if(..())
		return ITEM_INTERACT_COMPLETE
	var/mob/living/living_target = target
	if(IS_CULTIST(target))
		to_chat(user, SPAN_WARNING("You wouldn't use that on a fellow cultist!"))
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine interference blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE
	user.visible_message(
		SPAN_WARNING("[user] holds up [user.p_their()] hand, which explodes in a flash of red light!"),
		SPAN_CULTITALIC("You attempt to stun [living_target] with the spell!"),
		SPAN_HEAR("You hear a hollow explosion and feel a flash of heat!")
	)

	user.mob_light(LIGHT_COLOR_BLOOD_MAGIC, 3, _duration = 2)

	var/obj/item/nullrod/N = locate() in target
	if(N)
		target.visible_message(
			SPAN_WARNING("[target]'s holy weapon absorbs the red light!"),
			SPAN_USERDANGER("Your holy weapon absorbs the blinding light!"),
			SPAN_USERDANGER("Your holy weapon absorbs the infernal heat!")
		)
		user.do_attack_animation(target)
		update_uses(user)
		return ITEM_INTERACT_COMPLETE

	if(IS_HERETIC(living_target))
		living_target.Stun(0.5 SECONDS)
		living_target.AdjustConfused(3 SECONDS)
		living_target.AdjustDizzy(3 SECONDS)

		var/old_color = target.color
		target.color = COLOR_HERETIC_GREEN
		animate(target, color = old_color, time = 4 SECONDS, easing = EASE_IN)
		living_target.mob_light(COLOR_HERETIC_GREEN, 1.5, 2.5, 0.5 SECONDS)
		playsound(living_target, 'sound/effects/curse.ogg', 50, TRUE)

		to_chat(user, SPAN_WARNING("An eldritch force intervenes as you touch [target], absorbing most of the effects!"))
		to_chat(target, SPAN_WARNING("As [user] touches you with vile magicks, the Mansus absorbs most of the effects!"))
		to_chat(user, SPAN_CULTITALIC("In a brilliant flash of red, [living_target] falls to the ground!"))
		user.do_attack_animation(target)
		update_uses(user)
		return ITEM_INTERACT_COMPLETE

	if(IS_ACOLYTE(user))
		living_target.apply_status_effect(STATUS_EFFECT_ACOLYTE_STUN)
	else
		living_target.apply_status_effect(STATUS_EFFECT_CULT_STUN)
	living_target.Silence(6 SECONDS)
	if(issilicon(target))
		var/mob/living/silicon/silicon_target = living_target
		silicon_target.emp_act(EMP_HEAVY)
	else if(iscarbon(target))
		var/mob/living/carbon/carbon_target = living_target
		carbon_target.KnockDown(10 SECONDS)
		carbon_target.apply_damage(60, STAMINA)
		carbon_target.flash_eyes(1, TRUE)
		carbon_target.Stuttering(16 SECONDS)
		carbon_target.CultSlur(20 SECONDS)
		carbon_target.Jitter(16 SECONDS)
	to_chat(user, SPAN_BOLDNOTICE("Stun mark applied! Stab them with a dagger, sword or blood spear to stun them fully!"))
	user.do_attack_animation(target)
	update_uses(user)
	return ITEM_INTERACT_COMPLETE

/obj/item/melee/blood_magic/stun/acolyte

//Teleportation
/obj/item/melee/blood_magic/teleport
	name = "Teleporting Aura"
	color = RUNE_COLOR_TELEPORT
	desc = "Will teleport a cultist to a teleport rune on contact."
	invocation = "Sas'so c'arta forbici!"

/obj/item/melee/blood_magic/teleport/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(..())
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine interference blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE
	if(!IS_CULTIST(target))
		to_chat(user, SPAN_WARNING("You can only teleport adjacent cultists with this spell!"))
		return ITEM_INTERACT_COMPLETE

	var/list/potential_runes = list()
	var/list/teleportnames = list()
	var/list/duplicaterunecount = list()
	var/atom/movable/teleportee
	if(user != target) // So that the teleport effect shows on the correct mob
		teleportee = target
	else
		teleportee = user

	for(var/rune in GLOB.teleport_runes)
		var/obj/effect/rune/teleport/tele_rune = rune
		if(IS_ACOLYTE(user) && tele_rune.z != teleportee.z)
			continue
		var/resultkey = tele_rune.listkey
		if(resultkey in teleportnames)
			duplicaterunecount[resultkey]++
			resultkey = "[resultkey] ([duplicaterunecount[resultkey]])"
		else
			teleportnames.Add(resultkey)
			duplicaterunecount[resultkey] = 1
		potential_runes[resultkey] = tele_rune

	if(!length(potential_runes))
		to_chat(user, SPAN_WARNING("There are no valid runes to teleport to!"))
		log_game("Teleport spell failed - no other teleport runes")
		return ITEM_INTERACT_COMPLETE
	if(!is_level_reachable(user.z))
		to_chat(user, SPAN_CULTITALIC("You are too far away from the station to teleport!"))
		log_game("Teleport spell failed - user in away mission")
		return ITEM_INTERACT_COMPLETE

	var/input_rune_key = tgui_input_list(user, "Choose a rune to teleport to", "Rune to Teleport to", potential_runes) //we know what key they picked
	var/obj/effect/rune/teleport/actual_selected_rune = potential_runes[input_rune_key] //what rune does that key correspond to?
	if(QDELETED(src) || !user || !user.is_holding(src) || user.incapacitated() || !actual_selected_rune)
		return ITEM_INTERACT_COMPLETE

	if(HAS_TRAIT(user, TRAIT_FLOORED))
		to_chat(user, SPAN_CULTITALIC("You cannot cast this spell while knocked down!"))
		return ITEM_INTERACT_COMPLETE

	update_uses(user)

	var/turf/origin = get_turf(teleportee)
	var/turf/destination = get_turf(actual_selected_rune)
	if(SEND_SIGNAL(target, COMSIG_MOVABLE_TELEPORTING, destination) & COMPONENT_BLOCK_TELEPORT)
		return ITEM_INTERACT_COMPLETE
	INVOKE_ASYNC(actual_selected_rune, TYPE_PROC_REF(/obj/effect/rune, teleport_effect), teleportee, origin, destination)

	if(is_mining_level(user.z) && !is_mining_level(destination.z)) //No effect if you stay on lavaland
		actual_selected_rune.handle_portal("lava")
	else if(!is_station_level(user.z) || isspacearea(get_area(user)))
		actual_selected_rune.handle_portal("space", origin)

	if(user == target)
		target.visible_message(
			SPAN_WARNING("Dust flows from [user]'s hand, and [user.p_they()] disappear[user.p_s()] in a flash of red light!"),
			SPAN_CULTITALIC("You speak the words and find yourself somewhere else!"),
			SPAN_HEAR("You feel a brief rush of air!")
		)
	else
		target.visible_message(
			SPAN_WARNING("Dust flows from [user]'s hand, and [target] disappears in a flash of red light!"),
			SPAN_CULTITALIC("You suddenly find yourself somewhere else!"),
			SPAN_HEAR("You feel a brief rush of air!")
		)
	destination.visible_message(
		SPAN_WARNING("There is a boom of outrushing air as something appears above the rune!"),
		null,
		SPAN_HEAR("You hear a boom.")
	)
	teleportee.forceMove(destination)
	return ITEM_INTERACT_COMPLETE

//Shackles
/obj/item/melee/blood_magic/shackles
	name = "Shackling Aura"
	desc = "Will start handcuffing a victim on contact, and mute them for a short duration if successful."
	invocation = "In'totum Lig'abis!"
	color = "#000000" // black

/obj/item/melee/blood_magic/shackles/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!iscarbon(target))
		return NONE
	if(..())
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine interference blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE
	var/mob/living/carbon/carbon_target = target
	if(!(carbon_target.has_left_hand() || carbon_target.has_right_hand()))
		to_chat(user, SPAN_CULTITALIC("This victim doesn't have enough arms to complete the restraint!"))
		return ITEM_INTERACT_COMPLETE
	CuffAttack(carbon_target, user)
	return ITEM_INTERACT_COMPLETE

/obj/item/melee/blood_magic/shackles/proc/CuffAttack(mob/living/carbon/target, mob/living/user)
	if(target.handcuffed)
		to_chat(user, SPAN_WARNING("[target] is already bound."))
		return
	playsound(loc, 'sound/weapons/cablecuff.ogg', 30, TRUE, SOUND_RANGE_SET(7))
	target.visible_message(
		SPAN_DANGER("[user] begins restraining [target] with dark magic!"),
		SPAN_USERDANGER("[user] begins shaping dark magic shackles around your wrists!")
	)
	if(!do_mob(user, target, 30))
		to_chat(user, SPAN_WARNING("You fail to shackle [target]."))
		return
	if(target.handcuffed)
		return
	target.handcuffed = new /obj/item/restraints/handcuffs/cult(target)
	target.update_handcuffed()
	target.Silence(12 SECONDS)
	to_chat(user, SPAN_NOTICE("You shackle [target]."))
	add_attack_logs(user, target, "shackled")
	update_uses(user)

/// For the shackling spell
/obj/item/restraints/handcuffs/cult
	name = "shadow shackles"
	desc = "Shackles that bind the wrists with sinister magic."
	icon_state = "cablecuff"
	breakouttime = 45 SECONDS
	origin_tech = "materials=4;magnets=5;abductor=2"
	flags = DROPDEL

/obj/item/restraints/handcuffs/cult/finish_resist_restraints(mob/living/carbon/user, break_cuffs, silent)
	user.visible_message(SPAN_DANGER("[user]'s shackles shatter in a discharge of dark magic!"), SPAN_USERDANGER("Your [name] shatter in a discharge of dark magic!"))
	break_cuffs = TRUE
	silent = TRUE
	. = ..()

//Construction: Converts 50 metal to a construct shell, plasteel to runed metal, or an airlock to brittle runed airlock
/obj/item/melee/blood_magic/construction
	name = "Twisting Aura"
	desc = "Corrupts certain metalic objects on contact."
	invocation = "Ethra p'ni dedol!"
	color = "#000000" // black
	var/channeling = FALSE

/obj/item/melee/blood_magic/construction/examine(mob/user)
	. = ..()
	. += {"<u>A sinister spell used to convert:</u>\n
	Plasteel into runed metal\n
	[METAL_TO_CONSTRUCT_SHELL_CONVERSION] metal into a construct shell\n
	Airlocks into brittle runed airlocks after a delay (harm intent)"}

/obj/item/melee/blood_magic/construction/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(..())
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine interference blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE

	if(channeling)
		to_chat(user, SPAN_CULTITALIC("You are already invoking twisted construction!"))
		return
	var/turf/T = get_turf(target)

	//Metal to construct shell
	if(istype(target, /obj/item/stack/sheet/metal))
		var/obj/item/stack/sheet/candidate = target
		if(!candidate.use(METAL_TO_CONSTRUCT_SHELL_CONVERSION))
			to_chat(user, SPAN_WARNING("You need [METAL_TO_CONSTRUCT_SHELL_CONVERSION] metal to produce a construct shell!"))
			return ITEM_INTERACT_COMPLETE

		update_uses(user)
		to_chat(user, SPAN_WARNING("A dark cloud emanates from your hand and swirls around the metal, twisting it into a construct shell!"))
		new /obj/structure/constructshell(T)
		playsound(user, 'sound/magic/cult_spell.ogg', 25, TRUE, SOUND_RANGE_SET(4))
		return ITEM_INTERACT_COMPLETE

	//Plasteel to runed metal
	if(istype(target, /obj/item/stack/sheet/plasteel))
		var/obj/item/stack/sheet/plasteel/candidate = target
		var/quantity = candidate.amount
		if(!candidate.use(quantity))
			to_chat(user, SPAN_WARNING("You need [quantity] plasteel to produce runed metal!"))
			return ITEM_INTERACT_COMPLETE

		update_uses(user)
		new /obj/item/stack/sheet/runed_metal(T, quantity)
		to_chat(user, SPAN_WARNING("A dark cloud emanates from you hand and swirls around the plasteel, transforming it into runed metal!"))
		playsound(user, 'sound/magic/cult_spell.ogg', 25, TRUE, SOUND_RANGE_SET(4))
		return ITEM_INTERACT_COMPLETE

	//Airlock to cult airlock
	if(istype(target, /obj/machinery/door/airlock) && !istype(target, /obj/machinery/door/airlock/cult))
		channeling = TRUE
		playsound(T, 'sound/machines/airlockforced.ogg', 50, TRUE, SOUND_RANGE_SET(7))
		do_sparks(5, TRUE, target)
		if(!do_after(user, 50, target = target))
			channeling = FALSE
			return ITEM_INTERACT_COMPLETE

		target.narsie_act(TRUE)
		update_uses(user)
		user.visible_message(SPAN_WARNING("Black ribbons suddenly emanate from [user]'s hand and cling to the airlock - twisting and corrupting it!"))
		playsound(user, 'sound/magic/cult_spell.ogg', 25, TRUE, SOUND_RANGE_SET(7))
		channeling = FALSE
		return ITEM_INTERACT_COMPLETE

//Armor: Gives the target a basic cultist combat loadout
/obj/item/melee/blood_magic/armor
	name = "Arming Aura"
	desc = "Will equipt cult combat gear onto a cultist on contact."
	color = "#33cc33" // green

/obj/item/melee/blood_magic/armor/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(..())
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine intervention blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE
	if(!iscarbon(target))
		return NONE

	update_uses(user)
	var/mob/living/carbon/carbon_target = target
	var/armour = carbon_target.equip_to_slot_or_del(new /obj/item/clothing/suit/hooded/cultrobes/alt(user), ITEM_SLOT_OUTER_SUIT)
	carbon_target.equip_to_slot_or_del(new /obj/item/clothing/under/color/black(user), ITEM_SLOT_JUMPSUIT)
	carbon_target.equip_to_slot_or_del(new /obj/item/storage/backpack/cultpack(user), ITEM_SLOT_BACK)
	carbon_target.equip_to_slot_or_del(new /obj/item/clothing/shoes/cult(user), ITEM_SLOT_SHOES)

	if(carbon_target == user)
		qdel(src) //Clears the hands
	carbon_target.put_in_hands(new /obj/item/melee/cultblade(user))
	carbon_target.put_in_hands(new /obj/item/restraints/legcuffs/bola/cult(user))
	carbon_target.visible_message(SPAN_WARNING("Otherworldly [armour ? "armour" : "equipment"] suddenly appears on [carbon_target]!"))
	return ITEM_INTERACT_COMPLETE

//Used by blood rite, to recharge things like viel shifter or the cultest shielded robes
/obj/item/melee/blood_magic/empower
	name = "Blood Recharge"
	desc = "Can be used on some cult items, to restore them to their previous state."
	invocation = "Ditans Gut'ura Inpulsa!"
	color = "#9c0651"
	has_source = FALSE //special, only availible for a blood cost.

/obj/item/melee/blood_magic/empower/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine intervention blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE

	// Shielded suit
	if(istype(target, /obj/item/clothing/suit/hooded/cultrobes/cult_shield))
		var/datum/component/shielded/shield = target.GetComponent(/datum/component/shielded)
		if(shield.current_charges >= 3)
			to_chat(user, SPAN_WARNING("[target] is already at full charge!"))
			return ITEM_INTERACT_COMPLETE
		update_uses(user)
		to_chat(user, SPAN_WARNING("You empower [target] with blood, recharging its shields!"))
		playsound(user, 'sound/magic/cult_spell.ogg', 25, TRUE, SOUND_RANGE_SET(7))
		shield.current_charges = 3
		user.update_appearance(UPDATE_ICON)
		return ITEM_INTERACT_COMPLETE

	// Veil Shifter
	if(istype(target, /obj/item/cult_shift))
		var/obj/item/cult_shift/S = target
		if(S.uses >= 4)
			to_chat(user, SPAN_WARNING("[target] is already at full charge!"))
			return ITEM_INTERACT_COMPLETE
		update_uses(user)
		to_chat(user, SPAN_WARNING("You empower [target] with blood, recharging its ability to shift!"))
		playsound(user, 'sound/magic/cult_spell.ogg', 25, TRUE, SOUND_RANGE_SET(7))
		S.uses = 4
		S.icon_state = "shifter"
		return ITEM_INTERACT_COMPLETE

//Blood Rite: Absorb blood to heal cult members or summon weapons
/obj/item/melee/blood_magic/manipulator
	name = "Blood Rite Aura"
	desc = "Absorbs blood from anything you touch. Touching cultists and constructs can heal them. Use in-hand to cast an advanced rite."
	color = "#7D1717"

/obj/item/melee/blood_magic/manipulator/examine(mob/user)
	. = ..()
	. += "Blood spear and blood barrage cost [BLOOD_SPEAR_COST] and [BLOOD_BARRAGE_COST] charges respectively."
	. += "Blood orb and blood empower cost [BLOOD_ORB_COST] and [BLOOD_RECHARGE_COST] charges respectively."
	. += SPAN_CULTITALIC("You have collected [uses] charge\s of blood.")

/obj/item/melee/blood_magic/manipulator/proc/restore_blood(mob/living/carbon/human/user, mob/living/carbon/human/H)
	if(uses == 0)
		return
	if(!H.dna || (NO_BLOOD in H.dna.species.species_traits) || !isnull(H.dna.species.exotic_blood))
		return
	if(H.blood_volume >= BLOOD_VOLUME_SAFE)
		return
	var/restore_blood = BLOOD_VOLUME_SAFE - H.blood_volume
	if(uses * 2 < restore_blood)
		H.blood_volume += uses * 2
		to_chat(user, SPAN_DANGER("You use the last of your charges to restore what blood you could, and the spell dissipates!"))
		uses = 0
	else
		H.blood_volume = BLOOD_VOLUME_SAFE
		uses -= round(restore_blood / 2)
		to_chat(user, SPAN_CULT("Your blood rites have restored [H == user ? "your" : "[H.p_their()]"] blood to safe levels!"))

/obj/item/melee/blood_magic/manipulator/proc/heal_human_damage(mob/living/carbon/human/user, mob/living/carbon/human/H)
	if(uses == 0)
		return
	var/overall_damage = H.getBruteLoss() + H.getFireLoss() + H.getToxLoss() + H.getOxyLoss()
	if(overall_damage == 0)
		to_chat(user, SPAN_WARNING("[H] doesn't require healing!"))
		return

	var/ratio = uses / overall_damage
	if(H == user)
		to_chat(user, SPAN_WARNING("Your blood healing is far less efficient when used on yourself!"))
		ratio *= 0.35 // Healing is half as effective if you can't perform a full heal
		uses -= round(overall_damage) // Healing is 65% more "expensive" even if you can still perform the full heal
	if(ratio > 1)
		ratio = 1
		uses -= round(overall_damage)
		H.visible_message(SPAN_WARNING("[H] is fully healed by [H == user ? "[H.p_their()]" : "[H]'s"] blood magic!"),
			SPAN_CULTITALIC("You are fully healed by [H == user ? "your" : "[user]'s"] blood magic!"))
	else
		H.visible_message(SPAN_WARNING("[H] is partially healed by [H == user ? "[H.p_their()]" : "[H]'s"] blood magic."),
			SPAN_CULTITALIC("You are partially healed by [H == user ? "your" : "[user]'s"] blood magic."))
		uses = 0
	ratio *= -1
	H.adjustOxyLoss((overall_damage * ratio) * (H.getOxyLoss() / overall_damage), FALSE, null, TRUE)
	H.adjustToxLoss((overall_damage * ratio) * (H.getToxLoss() / overall_damage), FALSE, null, TRUE)
	H.adjustFireLoss((overall_damage * ratio) * (H.getFireLoss() / overall_damage), FALSE, null, TRUE)
	H.adjustBruteLoss((overall_damage * ratio) * (H.getBruteLoss() / overall_damage), FALSE, null, TRUE)
	H.updatehealth()
	playsound(get_turf(H), 'sound/magic/staff_healing.ogg', 25, extrarange = SOUND_RANGE_SET(7))
	new /obj/effect/temp_visual/cult/sparks(get_turf(H))
	user.Beam(H, icon_state="sendbeam", time = 15)

/obj/item/melee/blood_magic/manipulator/proc/heal_cultist(mob/living/carbon/human/user, mob/living/carbon/human/H)
	if(H.stat == DEAD)
		to_chat(user, SPAN_WARNING("Only a revive rune can bring back the dead!"))
		return
	var/charge_loss = uses
	restore_blood(user, H)
	heal_human_damage(user, H)
	charge_loss = charge_loss - uses
	if(!uses)
		to_chat(user, SPAN_DANGER("You use the last of your charges to heal [H == user ? "yourself" : "[H]"], and the spell dissipates!"))
	else
		to_chat(user, SPAN_CULTITALIC("You use [charge_loss] charge\s, and have [uses] remaining."))

/obj/item/melee/blood_magic/manipulator/proc/heal_construct(mob/living/carbon/human/user, mob/living/simple_animal/M)
	if(uses == 0)
		return
	var/missing = M.maxHealth - M.health
	if(!missing)
		to_chat(user, SPAN_WARNING("[M] doesn't require healing!"))
		return
	if(uses > missing)
		M.adjustHealth(-missing)
		M.visible_message(SPAN_WARNING("[M] is fully healed by [user]'s blood magic!"),
			SPAN_CULTITALIC("You are fully healed by [user]'s blood magic!"))
		uses -= missing
	else
		M.adjustHealth(-uses)
		M.visible_message(SPAN_WARNING("[M] is partially healed by [user]'s blood magic!"),
			SPAN_CULTITALIC("You are partially healed by [user]'s blood magic."))
		uses = 0
	playsound(get_turf(M), 'sound/magic/staff_healing.ogg', 25, extrarange = SOUND_RANGE_SET(7))
	user.Beam(M, icon_state = "sendbeam", time = 10)

/obj/item/melee/blood_magic/manipulator/proc/steal_blood(mob/living/carbon/human/user, mob/living/carbon/human/H)
	if(H.stat == DEAD)
		to_chat(user, SPAN_WARNING("[H.p_their(TRUE)] blood has stopped flowing, you'll have to find another way to extract it."))
		return
	if(H.AmountCultSlurring())
		to_chat(user, SPAN_DANGER("[H.p_their(TRUE)] blood has been tainted by an even stronger form of blood magic, it's no use to us like this!"))
		return
	if(!H.dna || (NO_BLOOD in H.dna.species.species_traits) || H.dna.species.exotic_blood != null)
		to_chat(user, SPAN_WARNING("[H] does not have any usable blood!"))
		return
	if(H.blood_volume <= BLOOD_VOLUME_SAFE)
		to_chat(user, SPAN_WARNING("[H] is missing too much blood - you cannot drain [H.p_them()] further!"))
		return
	H.blood_volume -= 100
	uses += 50
	user.Beam(H, icon_state = "drainbeam", time = 10)
	playsound(get_turf(H), 'sound/misc/enter_blood.ogg', 50, extrarange = SOUND_RANGE_SET(7))
	H.visible_message(SPAN_DANGER("[user] has drained some of [H]'s blood!"),
					SPAN_USERDANGER("[user] has drained some of your blood!"))
	to_chat(user, SPAN_CULTITALIC("Your blood rite gains 50 charges from draining [H]'s blood."))
	new /obj/effect/temp_visual/cult/sparks(get_turf(H))

// This should really be split into multiple procs
/obj/item/melee/blood_magic/manipulator/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(..())
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		return ITEM_INTERACT_COMPLETE

	if(ishuman(target))
		if(IS_CULTIST(target))
			heal_cultist(user, target)
			target.clean_blood()
		else
			steal_blood(user, target)
		source.build_all_button_icons()
		return ITEM_INTERACT_COMPLETE

	if(isconstruct(target))
		heal_construct(user, target)
		source.build_all_button_icons()
		return ITEM_INTERACT_COMPLETE

	if(istype(target, /obj/item/blood_orb))
		var/obj/item/blood_orb/candidate = target
		if(candidate.blood)
			uses += candidate.blood
			to_chat(user, SPAN_WARNING("You obtain [candidate.blood] blood from the orb of blood!"))
			playsound(user, 'sound/misc/enter_blood.ogg', 50, extrarange = SOUND_RANGE_SET(7))
			qdel(candidate)
			source.build_all_button_icons()
			return ITEM_INTERACT_COMPLETE
	blood_draw(target, user)
	source.build_all_button_icons()
	return ITEM_INTERACT_COMPLETE

/obj/item/melee/blood_magic/manipulator/proc/blood_draw(atom/target, mob/living/carbon/human/user)
	var/temp = 0
	var/turf/T = get_turf(target)
	if(!T)
		return
	for(var/obj/effect/decal/cleanable/blood/B in range(T, 2))
		if(B.blood_state == BLOOD_STATE_HUMAN && (B.can_bloodcrawl_in()))
			if(B.bloodiness == 100) //Bonus for "pristine" bloodpools, also to prevent cheese with footprint spam
				temp += 30
			else
				temp += max((B.bloodiness ** 2) / 800, 1)
		new /obj/effect/temp_visual/cult/turf/open/floor(get_turf(B))
		qdel(B)
	for(var/obj/effect/decal/cleanable/trail_holder/TH in range(T, 2))
		new /obj/effect/temp_visual/cult/turf/open/floor(get_turf(TH))
		qdel(TH)
	if(temp)
		user.Beam(T, icon_state = "drainbeam", time = 15)
		new /obj/effect/temp_visual/cult/sparks(get_turf(user))
		playsound(T, 'sound/misc/enter_blood.ogg', 50, extrarange = SOUND_RANGE_SET(7))
		temp = round(temp)
		to_chat(user, SPAN_CULTITALIC("Your blood rite has gained [temp] charge\s from blood sources around you!"))
		uses += max(1, temp)

/obj/item/melee/blood_magic/manipulator/activate_self(mob/living/user)
	if(..())
		return ITEM_INTERACT_COMPLETE
	if(user.holy_check())
		to_chat(user, SPAN_WARNING("Foul, divine interference blocks you from using this!"))
		return ITEM_INTERACT_COMPLETE
	var/list/options = list("Blood Orb (50)" = image(icon = 'icons/obj/cult.dmi', icon_state = "summoning_orb"),
							"Blood Recharge (75)" = image(icon = 'icons/mob/actions/actions_cult.dmi', icon_state = "blood_charge"),
							"Blood Spear (150)" = image(icon = 'icons/mob/actions/actions_cult.dmi', icon_state = "bloodspear"),
							"Blood Bolt Barrage (300)" = image(icon = 'icons/mob/actions/actions_cult.dmi', icon_state = "blood_barrage"))
	var/choice = show_radial_menu(user, src, options)

	switch(choice)
		if("Blood Orb (50)")
			if(uses < BLOOD_ORB_COST)
				to_chat(user, SPAN_WARNING("You need [BLOOD_ORB_COST] charges to perform this rite."))
				source.build_all_button_icons()
				return ITEM_INTERACT_COMPLETE

			var/ammount = tgui_input_number(user, "How much blood would you like to transfer? You have [uses] blood.", "How much blood?", 50)
			if(ammount < 50) // No 1 blood orbs, 50 or more.
				to_chat(user, SPAN_WARNING("You need to give up at least 50 blood."))
				return ITEM_INTERACT_COMPLETE
			if(ammount > uses) // No free blood either
				to_chat(user, SPAN_WARNING("You do not have that much blood to give!"))
				return ITEM_INTERACT_COMPLETE
			uses -= ammount
			var/turf/T = get_turf(user)
			qdel(src)
			var/obj/item/blood_orb/rite = new(T)
			rite.blood = ammount
			if(user.put_in_hands(rite))
				to_chat(user, SPAN_CULT("A [rite.name] appears in your hand!"))
			else
				user.visible_message(SPAN_WARNING("A [rite.name] appears at [user]'s feet!"),
				SPAN_CULT("A [rite.name] materializes at your feet."))
			source.build_all_button_icons()
			return ITEM_INTERACT_COMPLETE

		if("Blood Recharge (75)")
			if(uses < BLOOD_RECHARGE_COST)
				to_chat(user, SPAN_CULTITALIC("You need [BLOOD_RECHARGE_COST] charges to perform this rite."))
				source.build_all_button_icons()
				return ITEM_INTERACT_COMPLETE

			var/obj/rite = new /obj/item/melee/blood_magic/empower()
			uses -= BLOOD_RECHARGE_COST
			qdel(src)
			if(user.put_in_hands(rite))
				to_chat(user, SPAN_CULT("Your hand glows with power!"))
			else
				to_chat(user, SPAN_WARNING("You need a free hand for this rite!"))
				uses += BLOOD_RECHARGE_COST // Refund the charges
				qdel(rite)
			source.build_all_button_icons()
			return ITEM_INTERACT_COMPLETE

		if("Blood Spear (150)")
			if(uses < BLOOD_SPEAR_COST)
				to_chat(user, SPAN_WARNING("You need [BLOOD_SPEAR_COST] charges to perform this rite."))
				source.build_all_button_icons()
				return ITEM_INTERACT_COMPLETE

			uses -= BLOOD_SPEAR_COST
			var/turf/T = get_turf(user)
			qdel(src)
			var/datum/action/innate/cult/spear/S = new(user)
			var/obj/item/cult_spear/rite = new(T)
			S.Grant(user, rite)
			rite.spear_act = S
			if(user.put_in_hands(rite))
				to_chat(user, SPAN_CULT("A [rite.name] appears in your hand!"))
			else
				user.visible_message(SPAN_WARNING("A [rite.name] appears at [user]'s feet!"),
				SPAN_CULT("A [rite.name] materializes at your feet."))
			source.build_all_button_icons()
			return ITEM_INTERACT_COMPLETE

		if("Blood Bolt Barrage (300)")
			if(uses < BLOOD_BARRAGE_COST)
				to_chat(user, SPAN_CULTITALIC("You need [BLOOD_BARRAGE_COST] charges to perform this rite."))
				source.build_all_button_icons()
				return ITEM_INTERACT_COMPLETE

			var/obj/rite = new /obj/item/gun/projectile/shotgun/boltaction/enchanted/arcane_barrage/blood()
			uses -= BLOOD_BARRAGE_COST
			qdel(src)
			user.swap_hand()
			user.drop_item()
			if(user.put_in_hands(rite))
				to_chat(user, SPAN_CULT("Both of your hands glow with power!"))
			else
				to_chat(user, SPAN_WARNING("You need a free hand for this rite!"))
				uses += BLOOD_BARRAGE_COST // Refund the charges
				qdel(rite)
			source.build_all_button_icons()
			return ITEM_INTERACT_COMPLETE

#define CRAYON_MESSAGE_MAX_LENGTH 16
#define CARDBORG_HEAD 1
#define CARDBORG_BODY 2

/*
 * Crayons
 */
/obj/item/toy/crayon
	name = "crayon"
	desc = "A colorful crayon. Looks tasty. Mmmm..."
	icon = 'icons/obj/crayons.dmi'
	icon_state = "crayonred"
	w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_BOTH_EARS
	attack_verb = list("attacked", "colored")
	var/crayon_color = COLOR_RED
	var/drawtype = "rune"
	var/list/graffiti = list("body","amyjon","face","matt","revolution","engie","guy","end","dwarf","uboa","up","down","left","right","heart","borgsrogue","voxpox","shitcurity","catbeast","hieroglyphs1","hieroglyphs2","hieroglyphs3","security","syndicate1","syndicate2","nanotrasen","lie","valid","arrowleft","arrowright","arrowup","arrowdown","chicken","hailcrab","brokenheart","peace","scribble","scribble2","scribble3","skrek","squish","tunnelsnake","yip","youaredead")
	var/list/letters = list("a","b","c","d","e","f","g","h","i","j","k","l","m","n","o","p","q","r","s","t","u","v","w","x","y","z")
	var/uses = 30 //0 for unlimited uses
	var/instant = 0
	var/list/list_reagents = null // Note that reagents are transferred PER BITE!
	var/flavor = "Delicious!"
	/// What color will this crayon dye clothes, cables, etc? used for for updateIcon purposes on other objs
	var/dye_color = DYE_RED
	var/dat
	var/busy = FALSE
	var/list/validSurfaces = list(/turf/simulated/floor)
	/// How many times this crayon has been gnawed on
	var/times_eaten = 0
	/// How many times a crayon can be bitten before being depleted. You eated it
	var/max_bites = 4
	/// The stored message in the crayon.
	var/preset_message
	/// The index of the character in the message that will be drawn next.
	var/preset_message_index = 0
	/// Can this crayon be consumed or not
	var/consumable = TRUE

/obj/item/toy/crayon/suicide_act(mob/user)
	user.visible_message(SPAN_SUICIDE("[user] is jamming the [name] up [user.p_their()] nose and into [user.p_their()] brain. It looks like [user.p_theyre()] trying to commit suicide!"))
	return BRUTELOSS|OXYLOSS

/obj/item/toy/crayon/Initialize(mapload)
	. = ..()
	drawtype = pick(pick(graffiti), pick(letters), "rune[rand(1, 8)]")

/obj/item/toy/crayon/activate_self(mob/user)
	if(..())
		return
	update_window(user)

/obj/item/toy/crayon/proc/update_window(mob/living/user as mob)
	var/current_drawtype = drawtype
	if(preset_message_index > 0)
		current_drawtype = copytext(preset_message, 1, preset_message_index)
		current_drawtype += "<u>[preset_message[preset_message_index]]</u>"
		current_drawtype += copytext(preset_message, preset_message_index + 1)
		current_drawtype = uppertext(current_drawtype)
	dat += "<center><h2>Currently selected: [current_drawtype]</h2><br>"
	dat += "<a href='byond://?src=[UID()];type=random_letter'>Random letter</a><a href='byond://?src=[UID()];type=letter'>Pick letter</a><br />"
	dat += "<a href='byond://?src=[UID()];type=message'>Message</a>"
	dat += "<hr>"
	dat += "<h3>Runes:</h3><br>"
	dat += "<a href='byond://?src=[UID()];type=random_rune'>Random rune</a>"
	for(var/i = 1; i <= 8; i++)
		dat += "<a href='byond://?src=[UID()];type=rune[i]'>Rune [i]</a>"
		if(!((i + 1) % 3)) //3 buttons in a row
			dat += "<br>"
	dat += "<hr>"
	dat += "<h3>Graffiti:</h3><br>"
	dat += "<a href='byond://?src=[UID()];type=random_graffiti'>Random graffiti</a>"
	var/c = 1
	for(var/T in graffiti)
		dat += "<a href='byond://?src=[UID()];type=[T]'>[T]</a>"
		if(!((c + 1) % 3)) //3 buttons in a row
			dat += "<br>"
		c++
	dat += "<hr>"
	var/datum/browser/popup = new(user, "crayon", name, 300, 500)
	popup.set_content(dat)
	popup.open()
	dat = ""

/obj/item/toy/crayon/Topic(href, href_list, hsrc)
	var/temp = "a"
	preset_message_index = 0
	switch(href_list["type"])
		if("random_letter")
			temp = pick(letters)
		if("letter")
			temp = tgui_input_list(usr, "Choose the letter.", "Scribbles", letters)
		if("random_rune")
			temp = "rune[rand(1, 8)]"
		if("random_graffiti")
			temp = pick(graffiti)
		if("message")
			var/regex/graffiti_chars = regex("\[^a-zA-Z0-9+\\-!?=%&,.#\\/\]", "g")
			var/new_preset = tgui_input_text(usr, "Set the message. Max length [CRAYON_MESSAGE_MAX_LENGTH] characters.", "Message")
			new_preset = copytext(new_preset, 1, CRAYON_MESSAGE_MAX_LENGTH)
			preset_message = lowertext(graffiti_chars.Replace(new_preset, ""))
			if(preset_message != "")
				log_admin("[key_name(usr)] has set the message of [src] to \"[preset_message]\".")
				preset_message_index = 1
		else
			temp = lesser_html_encode(href_list["type"])
	if((usr.restrained() || usr.stat || !usr.is_in_active_hand(src)))
		return
	drawtype = temp
	update_window(usr)

/obj/item/toy/crayon/after_attack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag)
		return
	if(busy)
		return
	if(is_type_in_list(target,validSurfaces))
		var/temp = "rune"
		if(preset_message_index > 0)
			temp = "letter"
			drawtype = preset_message[preset_message_index]
		else if(letters.Find(drawtype))
			temp = "letter"
		else if(graffiti.Find(drawtype))
			temp = "graffiti"
		to_chat(user, SPAN_NOTICE("You start drawing a [temp] on the [target.name]."))
		busy = TRUE
		if(instant || do_after(user, 50 * toolspeed, target = target))
			var/obj/effect/decal/cleanable/crayon/C = new /obj/effect/decal/cleanable/crayon(target, crayon_color, drawtype, temp)
			C.add_hiddenprint(user)
			to_chat(user, SPAN_NOTICE("You finish drawing [temp]."))

			if(preset_message_index > 0)
				preset_message_index++
				if(preset_message_index > length(preset_message))
					preset_message_index = 1
				update_window(usr)

			if(uses)
				uses--
				if(!uses)
					to_chat(user, SPAN_DANGER("You used up your [name]!"))
					qdel(src)
		busy = FALSE

/obj/item/toy/crayon/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!consumable)
		return ..()
	if(target != user)
		return ..()

	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		if(!human_user.check_has_mouth())
			to_chat(user, SPAN_WARNING("You do not have a mouth!"))
			return ITEM_INTERACT_COMPLETE
	times_eaten++
	playsound(loc, 'sound/items/eatfood.ogg', 50, 0)
	user.adjust_nutrition(5)
	user.reagents.add_reagent_list(list_reagents)
	if(times_eaten < max_bites)
		to_chat(user, SPAN_NOTICE("You take a bite of the [name]. [flavor]"))
	else
		to_chat(user, SPAN_WARNING("There is no more of [name] left!"))
		qdel(src)
	return ITEM_INTERACT_COMPLETE

/obj/item/toy/crayon/examine(mob/user)
	. = ..()
	if(!user.Adjacent(src) || !times_eaten)
		return
	if(times_eaten == 1)
		. += SPAN_NOTICE("[src] was bitten by someone!")
	else
		. += SPAN_NOTICE("[src] was bitten multiple times!")

/obj/item/toy/crayon/red
	name = "red crayon"

/obj/item/toy/crayon/orange
	name = "orange crayon"
	icon_state = "crayonorange"
	crayon_color = COLOR_ORANGE
	dye_color = DYE_ORANGE

/obj/item/toy/crayon/yellow
	name = "yellow crayon"
	icon_state = "crayonyellow"
	crayon_color = COLOR_YELLOW
	dye_color = DYE_YELLOW

/obj/item/toy/crayon/green
	name = "green crayon"
	icon_state = "crayongreen"
	crayon_color = COLOR_GREEN
	dye_color = DYE_GREEN

/obj/item/toy/crayon/blue
	name = "blue crayon"
	icon_state = "crayonblue"
	crayon_color = COLOR_BLUE
	dye_color = DYE_BLUE

/obj/item/toy/crayon/purple
	name = "purple crayon"
	icon_state = "crayonpurple"
	crayon_color = COLOR_PURPLE
	dye_color = DYE_LIGHTPURPLE

/obj/item/toy/crayon/random/Initialize(mapload)
	. = ..()
	icon_state = pick("crayonred", "crayonorange", "crayonyellow", "crayongreen", "crayonblue", "crayonpurple")
	switch(icon_state)
		if("crayonred")
			name = "red crayon"
			crayon_color = COLOR_RED
			dye_color = DYE_RED
		if("crayonorange")
			name = "orange crayon"
			crayon_color = COLOR_ORANGE
			dye_color = DYE_ORANGE
		if("crayonyellow")
			name = "yellow crayon"
			crayon_color = COLOR_YELLOW
			dye_color = DYE_YELLOW
		if("crayongreen")
			name = "green crayon"
			crayon_color = COLOR_GREEN
			dye_color = DYE_GREEN
		if("crayonblue")
			name = "blue crayon"
			crayon_color = COLOR_BLUE
			dye_color = DYE_BLUE
		if("crayonpurple")
			name = "purple crayon"
			crayon_color = COLOR_PURPLE
			dye_color = DYE_PURPLE

/obj/item/toy/crayon/black
	name = "black crayon"
	icon_state = "crayonblack"
	crayon_color = "#000000"
	dye_color = DYE_BLACK

/obj/item/toy/crayon/white
	name = "white crayon"
	icon_state = "crayonwhite"
	crayon_color = "#FFFFFF"
	dye_color = DYE_WHITE

/obj/item/toy/crayon/red/marine
	list_reagents = list("mannitol" = 1)
	flavor = "It tastes like victory!"

/obj/item/toy/crayon/orange/marine
	list_reagents = list("mannitol" = 1)
	flavor = "It tastes like a round fruit, the name of which you can't quite recall..."

/obj/item/toy/crayon/yellow/marine
	list_reagents = list("mannitol" = 1)
	flavor = "Just like a spicy cheese MRE!"

/obj/item/toy/crayon/green/marine
	list_reagents = list("mannitol" = 1)
	flavor = "Mmm..  Minty!"

/obj/item/toy/crayon/blue/marine
	list_reagents = list("mannitol" = 2) // Best tasting color according to community polling.
	flavor = "Tastes like blue!"

/obj/item/toy/crayon/purple/marine
	list_reagents = list("mannitol" = 1)
	flavor = "It's grrrape!"

/obj/item/toy/crayon/black/marine
	list_reagents = list("mannitol" = 1)
	flavor = "Licorice delicious!"

/obj/item/toy/crayon/white/marine
	list_reagents = list("mannitol" = 1)
	flavor = "Its flavor remains a mystery!"

/obj/item/toy/crayon/white/chalk
	name = "detective's chalk"
	desc = "A stick of white chalk for marking crime scenes."
	gender = PLURAL
	toolspeed = 0.25

/obj/item/toy/crayon/mime
	name = "mime crayon"
	desc = "A very sad-looking crayon."
	icon_state = "crayonmime"
	crayon_color = "#FFFFFF"
	dye_color = DYE_MIME
	uses = 0

/obj/item/toy/crayon/mime/update_window(mob/living/user)
	dat += "<center><span style='border:1px solid #161616; background-color: [crayon_color];'>&nbsp;&nbsp;&nbsp;</span><a href='byond://?src=[UID()];color=1'>Change color</a></center>"
	..()

/obj/item/toy/crayon/mime/Topic(href,href_list)
	if(!Adjacent(usr) || usr.incapacitated())
		return
	if(href_list["color"])
		if(crayon_color != COLOR_WHITE)
			crayon_color = COLOR_WHITE
		else
			crayon_color = COLOR_BLACK
		update_window(usr)
	else
		..()

/obj/item/toy/crayon/rainbow
	name = "rainbow crayon"
	icon_state = "crayonrainbow"
	crayon_color = "#FFF000"
	dye_color = DYE_RAINBOW
	uses = 0

/obj/item/toy/crayon/rainbow/update_window(mob/living/user)
	dat += "<center><span style='border:1px solid #161616; background-color: [crayon_color];'>&nbsp;&nbsp;&nbsp;</span><a href='byond://?src=[UID()];color=1'>Change color</a></center>"
	..()

/obj/item/toy/crayon/rainbow/Topic(href,href_list[])
	if(!Adjacent(usr) || usr.incapacitated())
		return
	if(href_list["color"])
		var/temp = tgui_input_color(usr, "Please select crayon color.", "Crayon color")
		if(isnull(temp))
			return
		crayon_color = temp
		update_window(usr)
	else
		..()


//Spraycan stuff

/obj/item/toy/crayon/spraycan
	name = "\improper Nanotrasen-brand Rapid Paint Applicator"
	desc = "A metallic container containing spray paint."
	icon_state = "spraycan_cap"
	slot_flags = ITEM_SLOT_BELT
	var/capped = TRUE
	instant = TRUE
	validSurfaces = list(/turf/simulated/floor,/turf/simulated/wall)
	dye_color = null // not technically a crayon, so we're not gonna have it dye stuff in the laundry machine
	consumable = FALSE // To stop you from eating spraycans. It's TOO SILLY!
	materials = list(MAT_METAL = 100, MAT_GLASS = 100)

/obj/item/toy/crayon/spraycan/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ACTIVATE_SELF, TYPE_PROC_REF(/datum, signal_cancel_activate_self))
	update_icon()

/obj/item/toy/crayon/spraycan/activate_self(mob/user)
	if(..())
		return
	var/choice = tgui_input_list(user, "Do you want to...", "Spraycan Options", list("Toggle Cap","Change Drawing", "Change Color"))
	switch(choice)
		if("Toggle Cap")
			to_chat(user, SPAN_NOTICE("You [capped ? "remove" : "replace"] the cap of [src]."))
			capped = !capped
			update_icon()
		if("Change Drawing")
			update_window(user)
		if("Change Color")
			var/new_crayon_color = tgui_input_color(user, "Please select a paint color.", "Spray Can Color", crayon_color)
			if(!new_crayon_color) // This happens if we press cancel in the color input, or if something breaks horribly somehow.
				return
			crayon_color = new_crayon_color
			update_icon()

/obj/item/toy/crayon/spraycan/after_attack(atom/target, mob/user, proximity_flag, click_parameters)
	if(!proximity_flag)
		return
	if(capped)
		to_chat(user, SPAN_WARNING("You cannot spray [target] while the cap is still on!"))
		return
	. = ..()
	if(istype(target, /obj/item/clothing/head/cardborg) || istype(target, /obj/item/clothing/suit/cardborg))	// Spraypainting your cardborg suit for more fashion options.
		cardborg_recolor(target, user)
		return
	if(!ishuman(target))
		return
	var/mob/living/carbon/human/attackee = target
	if(uses < 10)
		to_chat(user, SPAN_WARNING("Theres not enough paint left to have an effect!"))
		return
	uses -= 10
	user.visible_message(SPAN_DANGER("[user] sprays [src] into the face of [target]!"))
	if(!attackee.is_eyes_covered()) // eyes aren't covered? ARGH IT BURNS.
		attackee.Confused(6 SECONDS)
		attackee.KnockDown(6 SECONDS)
	attackee.EyeBlurry(6 SECONDS)
	attackee.EyeBlind(2 SECONDS)

	attackee.lip_style = "spray_face"
	attackee.lip_color = crayon_color
	attackee.update_body()

	play_spray_sound(user)

/obj/item/toy/crayon/spraycan/proc/play_spray_sound(mob/user)
	playsound(user, 'sound/effects/spray.ogg', 5, TRUE, 5)

/obj/item/toy/crayon/spraycan/update_icon_state()
	icon_state = "spraycan[capped ? "_cap" : ""]"

/obj/item/toy/crayon/spraycan/update_overlays()
	. = ..()
	var/image/I = image('icons/obj/crayons.dmi',icon_state = "[capped ? "spraycan_cap_colors" : "spraycan_colors"]")
	I.color = crayon_color
	. += I

/obj/item/toy/crayon/spraycan/proc/cardborg_recolor(obj/target, mob/user)
	var/is_cardborg_head = CARDBORG_BODY
	if(istype(target, /obj/item/clothing/head/cardborg))    // Differentiating between head and body.
		is_cardborg_head = CARDBORG_HEAD
	var/selected_disguise
	var/static/list/disguise_options = list(
		"Standard" = image('icons/mob/robots.dmi', "Standard"),
		"Security" = image('icons/mob/robots.dmi', "security-radial"),
		"Engineering" = image('icons/mob/robots.dmi', "engi-radial"),
		"Mining" = image('icons/mob/robots.dmi', "mining-radial"),
		"Service" = image('icons/mob/robots.dmi', "serv-radial"),
		"Medical" = image('icons/mob/robots.dmi', "med-radial"),
		"Janitor" = image('icons/mob/robots.dmi', "jan-radial"),
		"Hunter" = image('icons/mob/robots.dmi', "xeno-radial"),
		"Death Bot" = image('icons/mob/robots.dmi', "spidersyndi-preview")
		)
	selected_disguise = show_radial_menu(user, target, disguise_options, require_near = TRUE, radius = 42)

	if(!selected_disguise)
		return
	var/static/list/disguise_spraypaint_items = list(
		"Standard" = list(/obj/item/clothing/head/cardborg, /obj/item/clothing/suit/cardborg),
		"Security" = list(/obj/item/clothing/head/cardborg/security, /obj/item/clothing/suit/cardborg/security),
		"Engineering" = list(/obj/item/clothing/head/cardborg/engineering, /obj/item/clothing/suit/cardborg/engineering),
		"Mining" = list(/obj/item/clothing/head/cardborg/mining, /obj/item/clothing/suit/cardborg/mining),
		"Service" = list(/obj/item/clothing/head/cardborg/service, /obj/item/clothing/suit/cardborg/service),
		"Medical" = list(/obj/item/clothing/head/cardborg/medical, /obj/item/clothing/suit/cardborg/medical),
		"Janitor" = list(/obj/item/clothing/head/cardborg/janitor, /obj/item/clothing/suit/cardborg/janitor),
		"Hunter" = list(/obj/item/clothing/head/cardborg/xeno, /obj/item/clothing/suit/cardborg/xeno),
		"Death Bot" = list(/obj/item/clothing/head/cardborg/deathbot, /obj/item/clothing/suit/cardborg/deathbot)
	)
	selected_disguise = disguise_spraypaint_items[selected_disguise][is_cardborg_head]
	playsound(user, 'sound/effects/spray.ogg', 5, TRUE, 5)
	user.unequip(target)
	user.put_in_hands(new selected_disguise())	// Spawn the desired cardborg item.
	qdel(target)								// Get rid of the old one.

#undef CRAYON_MESSAGE_MAX_LENGTH
#undef CARDBORG_HEAD
#undef CARDBORG_BODY

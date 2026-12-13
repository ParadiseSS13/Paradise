/obj/item/stack/sheet/animalhide
	name = "sheet-hide"
	icon = 'icons/obj/stacks/organic.dmi'
	desc = "Something went wrong."
	origin_tech = "biotech=3"
	dynamic_icon_state = FALSE

/obj/item/stack/sheet/animalhide/human
	name = "human skin"
	desc = "The by-product of human farming."
	icon_state = "sheet-hide"
	inhand_icon_state = "sheet-leather"
	singular_name = "human skin piece"

GLOBAL_LIST_INIT(human_recipes, list(
	new /datum/stack_recipe("bloated human costume", /obj/item/clothing/suit/bloated_human, 5, on_floor = TRUE),
	new /datum/stack_recipe("bloated human costume head", /obj/item/clothing/head/human_head, 5, on_floor = TRUE),
	))

/obj/item/stack/sheet/animalhide/human/Initialize(mapload, new_amount, merge)
	. = ..()
	recipes = GLOB.human_recipes

/obj/item/stack/sheet/animalhide/generic
	name = "generic skin"
	desc = "A piece of generic skin."
	icon_state = "sheet-hide"
	inhand_icon_state = "sheet-leather"
	singular_name = "generic skin piece"

/obj/item/stack/sheet/animalhide/corgi
	name = "corgi hide"
	desc = "The by-product of corgi farming."
	icon_state = "sheet-corgi"
	singular_name = "corgi hide piece"

/obj/item/stack/sheet/animalhide/cat
	name = "cat hide"
	desc = "The by-product of cat farming."
	icon_state = "sheet-cat"
	singular_name = "cat hide piece"

/obj/item/stack/sheet/animalhide/monkey
	name = "monkey hide"
	desc = "The by-product of monkey farming."
	icon_state = "sheet-monkey"
	singular_name = "monkey hide piece"

/obj/item/stack/sheet/animalhide/lizard
	name = "lizard skin"
	desc = "Sssssss..."
	icon_state = "sheet-lizard"
	singular_name = "lizard skin piece"

GLOBAL_LIST_INIT(lizard_recipes, list(
	new /datum/stack_recipe("lizard skin handbag", /obj/item/storage/backpack/satchel_lizard, 5, on_floor = TRUE),
	))

/obj/item/stack/sheet/animalhide/lizard/Initialize(mapload, new_amount, merge = TRUE)
	recipes = GLOB.lizard_recipes
	return ..()

/// basic fur sheets
/obj/item/stack/sheet/fur
	name = "pile of fur"
	desc = "Vulp remains."
	icon = 'icons/obj/stacks/organic.dmi'
	icon_state = "sheet-hide"
	singular_name = "fur piece"
	origin_tech = "materials=2"

/obj/item/stack/sheet/animalhide/xeno
	name = "alien hide"
	desc = "The skin of a terrible creature."
	icon_state = "sheet-xeno"
	singular_name = "alien hide piece"

GLOBAL_LIST_INIT(xeno_recipes, list (
	new /datum/stack_recipe("alien helmet", /obj/item/clothing/head/xenos, 1),
	new /datum/stack_recipe("alien suit", /obj/item/clothing/suit/xenos, 2)))

/obj/item/stack/sheet/animalhide/xeno/Initialize(mapload, new_amount, merge = TRUE)
	recipes = GLOB.xeno_recipes
	return ..()

//don't see anywhere else to put these, maybe together they could be used to make the xenos suit?
/obj/item/stack/sheet/xenochitin
	name = "alien chitin"
	desc = "A piece of the hide of a terrible creature."
	icon = 'icons/mob/alien.dmi'
	icon_state = "chitin"
	singular_name = "alien hide piece"
	origin_tech = ""
	dynamic_icon_state = FALSE

/obj/item/xenos_claw
	name = "alien claw"
	desc = "The claw of a terrible creature."
	icon = 'icons/mob/alien.dmi'
	icon_state = "claw"
	origin_tech = ""

/obj/item/weed_extract
	name = "weed extract"
	desc = "A piece of slimy, purplish weed."
	icon = 'icons/mob/alien.dmi'
	icon_state = "weed_extract"
	origin_tech = ""

/obj/item/stack/sheet/hairlesshide
	name = "hairless hide"
	desc = "This hide was stripped of it's hair, but still needs tanning."
	icon = 'icons/obj/stacks/organic.dmi'
	icon_state = "sheet-hairlesshide"
	inhand_icon_state = "sheet-leather"
	singular_name = "hairless hide piece"
	origin_tech = ""

/obj/item/stack/sheet/wetleather
	name = "wet leather"
	desc = "This leather has been cleaned but still needs to be dried."
	icon = 'icons/obj/stacks/organic.dmi'
	icon_state = "sheet-wetleather"
	inhand_icon_state = "sheet-leather"
	singular_name = "wet leather piece"
	origin_tech = ""
	cares_about_temperature = TRUE
	var/wetness = 30 //Reduced when exposed to high temperautres
	var/drying_threshold_temperature = 500 //Kelvin to start drying

/obj/item/stack/sheet/leather
	name = "leather"
	desc = "The by-product of mob grinding."
	icon = 'icons/obj/stacks/organic.dmi'
	icon_state = "sheet-leather"
	singular_name = "leather piece"
	origin_tech = "materials=2"

GLOBAL_LIST_INIT(leather_recipes, list (
	new /datum/stack_recipe_list("leather storages", list(
		new /datum/stack_recipe("wallet", /obj/item/storage/wallet, 1),
		new /datum/stack_recipe("tanned wallet", /obj/item/storage/wallet/tanned, 1),
		new /datum/stack_recipe("black wallet", /obj/item/storage/wallet/black, 1),
		new /datum/stack_recipe("white wallet", /obj/item/storage/wallet/white, 1),
		new /datum/stack_recipe("pink wallet", /obj/item/storage/wallet/pink, 1),
		new /datum/stack_recipe("tsf wallet", /obj/item/storage/wallet/tsf, 1),
		new /datum/stack_recipe("toolbelt", /obj/item/storage/belt/utility, 4),
		new /datum/stack_recipe("leather satchel", /obj/item/storage/backpack/satchel, 5),
		new /datum/stack_recipe("briefcase", /obj/item/storage/briefcase, 4),
		new /datum/stack_recipe("bandolier", /obj/item/storage/belt/bandolier, 5),
		new /datum/stack_recipe("smith's bag", /obj/item/storage/bag/smith, 5),
		)),
	null,
	new /datum/stack_recipe("card box", /obj/item/deck/holder, 1),
	new /datum/stack_recipe("baseball", /obj/item/beach_ball/baseball, 1),
	new /datum/stack_recipe("muzzle", /obj/item/clothing/mask/muzzle, 2),
	new /datum/stack_recipe("botany gloves", /obj/item/clothing/gloves/botanic_leather, 3),
	new /datum/stack_recipe("leather jacket", /obj/item/clothing/suit/jacket/leather, 7),
	new /datum/stack_recipe("leather shoes", /obj/item/clothing/shoes/leather, 2),
	new /datum/stack_recipe("leather overcoat", /obj/item/clothing/suit/jacket/leather/overcoat, 10),
	new /datum/stack_recipe("hide mantle", /obj/item/clothing/neck/cloak/unathi, 4)))

/obj/item/stack/sheet/leather/Initialize(mapload, new_amount, merge)
	. = ..()
	recipes = GLOB.leather_recipes

/obj/item/stack/sheet/sinew
	name = "watcher sinew"
	icon = 'icons/obj/stacks/organic.dmi'
	desc = "Long stringy filaments which presumably came from a watcher's wings."
	icon_state = "sinew"
	origin_tech = "biotech=4"
	dynamic_icon_state = FALSE

GLOBAL_LIST_INIT(sinew_recipes, list (
	new /datum/stack_recipe("sinew restraints", /obj/item/restraints/handcuffs/sinew, 1, on_floor = 1),
	))

/obj/item/stack/sheet/sinew/Initialize(mapload, new_amount, merge)
	. = ..()
	recipes = GLOB.sinew_recipes

/obj/item/stack/sheet/animalhide/goliath_hide
	name = "goliath hide plates"
	desc = "Pieces of a goliath's rocky hide, these might be able to make your miner equipment such as suits, plasmaman helmets, borgs and Ripley class exosuits a bit more durable to attack from the local fauna."
	icon_state = "goliath_hide"
	singular_name = "hide plate"
	flags = NOBLUDGEON
	layer = MOB_LAYER
	dynamic_icon_state = TRUE
	var/static/list/goliath_platable_armor_typecache = typecacheof(list(
			/obj/item/clothing/suit/hooded/explorer,
			/obj/item/clothing/head/hooded/explorer,
			/obj/item/clothing/head/helmet/space/plasmaman/mining))

/obj/item/stack/sheet/animalhide/goliath_hide/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(is_type_in_typecache(target, goliath_platable_armor_typecache))
		var/obj/item/clothing/C = target
		var/datum/armor/current_armor = C.armor
		if(current_armor.getRating(MELEE) >= 75)
			to_chat(user, SPAN_WARNING("You can't improve [C] any further!"))
			return ITEM_INTERACT_COMPLETE

		if(!use(1))
			to_chat(user, SPAN_WARNING("You dont have enough [src] for this!"))
			return ITEM_INTERACT_COMPLETE

		C.armor = current_armor.setRating(melee_value = min(current_armor.getRating(MELEE) + 15, 75))
		to_chat(user, SPAN_NOTICE("You strengthen [target], improving its resistance against melee attacks."))
		return ITEM_INTERACT_COMPLETE

	if(istype(target, /obj/tgvehicle/sealed/mecha/working/ripley))
		var/obj/tgvehicle/sealed/mecha/working/ripley/D = target
		if(D.hides >= MECHA_MAX_PLATES)
			to_chat(user, SPAN_WARNING("You can't improve [D] any further!"))
			return ITEM_INTERACT_COMPLETE

		if(D.plates || D.drake_hides)
			to_chat(user, SPAN_WARNING("[D] is already protected by a different kind of armor!"))
			return ITEM_INTERACT_COMPLETE

		if(!use(1))
			to_chat(user, SPAN_WARNING("You dont have enough [src] for this!"))
			return ITEM_INTERACT_COMPLETE

		D.hides++
		D.armor = D.armor.setRating(melee_value = min(D.armor.getRating(MELEE) + 10, 70))
		D.armor = D.armor.setRating(bullet_value = min(D.armor.getRating(BULLET) + 7, 60))
		D.armor = D.armor.setRating(laser_value = min(D.armor.getRating(LASER) + 7, 60))
		D.update_appearance(UPDATE_DESC|UPDATE_OVERLAYS)
		to_chat(user, SPAN_NOTICE("You strengthen [target], improving its resistance against attacks."))
		return ITEM_INTERACT_COMPLETE

	if(isrobot(target))
		var/mob/living/silicon/robot/R = target
		if(!istype(R.module, /obj/item/robot_module/miner))
			to_chat(user, SPAN_WARNING("[R]'s armor can not be improved, only mining modules have hardpoints for attaching [src]!"))
			return ITEM_INTERACT_COMPLETE

		var/datum/armor/current_armor = R.armor
		if(current_armor.getRating(MELEE) >= 75)
			to_chat(user, SPAN_WARNING("You can't improve the armor on [R] any further!"))
			return ITEM_INTERACT_COMPLETE

		if(!use(1))
			to_chat(user, SPAN_WARNING("You dont have enough [src] for this!"))
			return ITEM_INTERACT_COMPLETE

		R.armor = current_armor.setRating(melee_value = min(current_armor.getRating(MELEE) + 15, 75))
		to_chat(user, SPAN_NOTICE("You strengthen [target], improving its resistance against melee attacks."))
		return ITEM_INTERACT_COMPLETE

/obj/item/stack/sheet/animalhide/armor_plate
	name = "armor plate"
	desc = "Two connected armor plates designed to absorb a small amount of incoming damage. They can be fastened onto a working class mecha, but cannot be removed afterwards."
	icon = 'icons/mecha/mecha_equipment.dmi'
	icon_state = "armor_plate"
	singular_name = "armor plate"
	flags = NOBLUDGEON
	layer = MOB_LAYER
	materials = list(MAT_METAL = 20000, MAT_TITANIUM = 5000)

/obj/item/stack/sheet/animalhide/armor_plate/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!istype(target, /obj/tgvehicle/sealed/mecha/working/ripley))
		return ..()

	var/obj/tgvehicle/sealed/mecha/working/ripley/D = target
	if(D.plates >= MECHA_MAX_PLATES)
		to_chat(user, SPAN_WARNING("You can't improve [D] any further!"))
		return ITEM_INTERACT_COMPLETE

	if(D.hides || D.drake_hides)
		to_chat(user, SPAN_WARNING("[D] is already protected by a different kind of armor!"))
		return ITEM_INTERACT_COMPLETE

	if(!use(1))
		to_chat(user, SPAN_NOTICE("You dont have enough [src] for this!"))
		return ITEM_INTERACT_COMPLETE

	D.plates++
	D.armor = D.armor.setRating(melee_value = min(D.armor.getRating(MELEE) + 7, 60))
	D.armor = D.armor.setRating(bullet_value = min(D.armor.getRating(BULLET) + 4, 50))
	D.armor = D.armor.setRating(laser_value = min(D.armor.getRating(LASER) + 4, 50))
	D.update_appearance(UPDATE_DESC|UPDATE_OVERLAYS)
	to_chat(user, SPAN_NOTICE("You strengthen [target], improving its resistance against attacks."))

/obj/item/stack/sheet/animalhide/ashdrake
	name = "ash drake hide"
	desc = "The strong, scaled hide of an ash drake. Can be attached to the mech itself, greatly enhancing its protective characteristics. Unfortunately, only working class exosuits have notches for such armor."
	icon_state = "dragon_hide"
	singular_name = "drake plate"
	flags = NOBLUDGEON
	layer = MOB_LAYER
	dynamic_icon_state = TRUE

/obj/item/stack/sheet/animalhide/ashdrake/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(!istype(target, /obj/tgvehicle/sealed/mecha/working/ripley))
		return ..()

	var/obj/tgvehicle/sealed/mecha/working/ripley/D = target
	if(D.drake_hides >= MECHA_MAX_PLATES * 3) // Uses 3 at a time, want the examine to correctly display amount
		to_chat(user, SPAN_WARNING("You can't improve [D] any further!"))
		return ITEM_INTERACT_COMPLETE

	if(D.hides || D.plates)
		to_chat(user, SPAN_WARNING("[D] is already protected by a different kind of armor!"))
		return ITEM_INTERACT_COMPLETE

	if(!use(3))
		to_chat(user, SPAN_NOTICE("You dont have enough [src] for this!"))
		return ITEM_INTERACT_COMPLETE

	D.drake_hides += 3
	D.max_integrity += 50
	D.obj_integrity += 50
	D.armor = D.armor.setRating(melee_value = min(D.armor.getRating(MELEE) + 13, 80))
	D.armor = D.armor.setRating(bullet_value = min(D.armor.getRating(BULLET) + 7, 60))
	D.armor = D.armor.setRating(laser_value = min(D.armor.getRating(LASER) + 7, 60))
	D.update_appearance(UPDATE_DESC|UPDATE_OVERLAYS)
	to_chat(user, SPAN_NOTICE("You strengthen [target], improving its resistance against attacks."))

//Step one - dehairing.
/obj/item/stack/sheet/animalhide/item_interaction(mob/living/user, obj/item/used, list/modifiers)
	if(!used.sharp)
		return ..()

	user.visible_message(
		SPAN_NOTICE("[user] starts cutting hair off [src]."),
		SPAN_NOTICE("You start cutting the hair off [src]..."),
		SPAN_WARNING("You hear the sound of a knife rubbing against flesh!")
	)
	if(!do_after(user, 50 * used.toolspeed, target = src))
		return ITEM_INTERACT_COMPLETE

	to_chat(user, SPAN_NOTICE("You cut the hair from this [src.singular_name]."))
	//Try locating an exisitng stack on the tile and add to there if possible
	for(var/obj/item/stack/sheet/hairlesshide/hide in usr.loc)
		if(hide.amount < 50)
			hide.amount++
			src.use(1)
			return ITEM_INTERACT_COMPLETE

	//If it gets to here it means it did not find a suitable stack on the tile.
	var/obj/item/stack/sheet/hairlesshide/hide = new(usr.loc)
	hide.amount = 1
	src.use(1)
	return ITEM_INTERACT_COMPLETE

//Step two - washing (also handled by water reagent code and washing machine code)
/obj/item/stack/sheet/hairlesshide/water_act(volume, temperature, source, method = REAGENT_TOUCH)
	. = ..()
	if(volume >= 10)
		new /obj/item/stack/sheet/wetleather(get_turf(src), amount)
		qdel(src)

//Step three - drying
/obj/item/stack/sheet/wetleather/temperature_expose(exposed_temperature, exposed_volume)
	..()
	if(exposed_temperature >= drying_threshold_temperature)
		wetness--
		if(wetness == 0)
			//Try locating an exisitng stack on the tile and add to there if possible
			for(var/obj/item/stack/sheet/leather/HS in src.loc)
				if(HS.amount < 50)
					HS.amount++
					src.use(1)
					wetness = initial(wetness)
					return
			//If it gets to here it means it did not find a suitable stack on the tile.
			var/obj/item/stack/sheet/leather/HS = new(src.loc)
			HS.amount = 1
			wetness = initial(wetness)
			src.use(1)

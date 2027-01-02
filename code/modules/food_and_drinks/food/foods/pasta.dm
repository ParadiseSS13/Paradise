
//////////////////////
//	Raw Pasta		//
//////////////////////

/obj/item/food/spaghetti
	name = "spaghetti"
	desc = "A bundle of raw spaghetti."
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "spaghetti"
	filling_color = "#EDDD00"
	list_reagents = list("plantmatter" = 1, "vitamin" = 1)
	tastes = list("raw pasta" = 1)

/obj/item/food/macaroni
	name = "macaroni twists"
	desc = "These are little twists of raw macaroni."
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "macaroni"
	filling_color = "#EDDD00"
	list_reagents = list("plantmatter" = 1, "vitamin" = 1)
	tastes = list("raw pasta" = 1)


//////////////////////
//	Pasta Dishes	//
//////////////////////

/obj/item/food/boiledspaghetti
	name = "boiled spaghetti"
	desc = "A plain dish of noodles. This sucks."
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "spaghettiboiled"
	trash = /obj/item/trash/plate
	filling_color = "#FCEE81"
	list_reagents = list("plantmatter" = 1, "vitamin" = 1)
	tastes = list("pasta" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/pastatomato
	name = "spaghetti"
	desc = "Spaghetti and crushed tomatoes. Just like your abusive father used to make!"
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "pastatomato"
	trash = /obj/item/trash/plate
	filling_color = "#DE4545"
	bitesize = 4
	list_reagents = list("plantmatter" = 6, "tomatojuice" = 10, "vitamin" = 4)
	tastes = list("pasta" = 1, "tomato" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/meatballspaghetti
	name = "spaghetti & meatballs"
	desc = "Now that's a nice'a meatball!"
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "meatballspaghetti"
	trash = /obj/item/trash/plate
	filling_color = "#DE4545"
	list_reagents = list("plantmatter" = 4, "protein" = 4, "synaptizine" = 5, "vitamin" = 4)
	tastes = list("pasta" = 1, "tomato" = 1, "meat" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/spesslaw
	name = "spesslaw"
	desc = "A lawyer's favorite."
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "spesslaw"
	filling_color = "#DE4545"
	list_reagents = list("plantmatter" = 4, "protein" = 6, "synaptizine" = 10, "vitamin" = 6)
	tastes = list("pasta" = 1, "tomato" = 1, "meat" = 2)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/macncheese
	name = "mac 'n' cheese"
	desc = "One of the most comforting foods in the world. Apparently."
	trash = /obj/item/trash/snack_bowl
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "macncheese"
	filling_color = "#ffe45d"
	list_reagents = list("plantmatter" = 5, "cheese" = 4, "vitamin" = 2)
	tastes = list("pasta" = 1, "cheese" = 1, "comfort" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/lasagna
	name = "lasagna"
	desc = "Tajara love to eat this, for some reason."
	icon = 'icons/obj/food/pasta.dmi'
	icon_state = "lasagna"
	filling_color = "#E18712"
	list_reagents = list("plantmatter" = 5, "protein" = 5, "msg" = 3, "vitamin" = 4, "tomatojuice" = 10)
	tastes = list("pasta" = 1, "cheese" = 1, "tomato" = 1, "meat" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

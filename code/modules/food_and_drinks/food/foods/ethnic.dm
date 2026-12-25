
//////////////////////
//		Mexican		//
//////////////////////

/obj/item/food/tortilla
	name = "tortilla"
	desc = "A baked flatbread, perfect for tacos."
	icon = 'icons/obj/food/food_ingredients.dmi'
	icon_state = "tortilla"
	bitesize = 3
	list_reagents = list("bread" = 2)
	tastes = list("wheat")
	goal_difficulty = FOOD_GOAL_EASY

/obj/item/food/taco
	name = "taco"
	desc = "Take a bite!"
	icon_state = "taco"
	bitesize = 3
	list_reagents = list("protein" = 3, "cheese" = 3, "vitamin" = 1)
	tastes = list("taco" = 4, "meat" = 2, "cheese" = 2, "lettuce" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/burrito
	name = "burrito"
	desc = "Meat, beans, cheese, and rice wrapped up as an easy-to-hold meal."
	icon_state = "burrito"
	trash = /obj/item/trash/plate
	filling_color = "#A36A1F"
	list_reagents = list("protein" = 3, "cheese" = 3, "beans" = 2, "rice" = 2, "vitamin" = 1)
	tastes = list("torilla" = 2, "meat" = 3)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/chimichanga
	name = "chimichanga"
	desc = "Time to eat a chimi-f***ing-changa."
	icon_state = "chimichanga"
	trash = /obj/item/trash/plate
	filling_color = "#A36A1F"
	list_reagents = list("omnizine" = 4, "cheese" = 2) // Deadpool reference. Deal with it.
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/enchiladas
	name = "enchiladas"
	desc = "Viva la Mexico!"
	icon_state = "enchiladas"
	trash = /obj/item/trash/tray
	filling_color = "#A36A1F"
	bitesize = 4
	list_reagents = list("plantmatter" = 4, "protein" = 4, "capsaicin" = 6)
	tastes = list("hot peppers" = 1, "meat" = 3, "cheese" = 1, "sour cream" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/cornchips
	name = "corn chips"
	desc = "Goes great with salsa! OLE!"
	icon_state = "chips"
	bitesize = 1
	trash = /obj/item/trash/chips
	filling_color = "#E8C31E"
	list_reagents = list("plantmatter" = 3)
	goal_difficulty = FOOD_GOAL_NORMAL


//////////////////////
//		Chinese		//
//////////////////////

/obj/item/food/chinese/chowmein
	name = "chow mein"
	desc = "Stir-fried noodles, vegetables, and tofu."
	icon_state = "chinese1"
	junkiness = 25
	antable = FALSE
	list_reagents = list("nutriment" = 4, "plantmatter" = 4, "msg" = 4)
	tastes = list("noodle" = 1, "vegetables" = 1)

/obj/item/food/chinese/sweetsourchickenball
	name = "sweet & sour chicken balls"
	desc = "Nuggets of chicken coated with a thin fried batter, served with sweet and sour sauce."
	icon = 'icons/obj/food/meat.dmi'
	icon_state = "chickenball"
	inhand_icon_state = "chinese3"
	junkiness = 25
	list_reagents = list("protein" = 4, "nutriment" = 3, "msg" = 4, "sugar" = 2, "bread" = 1)
	tastes = list("chicken" = 1, "sweetness" = 1)

/obj/item/food/chinese/tao
	name = "Admiral Yamamoto carp"
	desc = "Sweet and spicy deep fried space carp infused with enough MSG to taste like chicken. Served on a bed of sticky white rice."
	icon_state = "chinese2"
	junkiness = 25
	antable = FALSE
	list_reagents = list("protein" = 4, "rice" = 3, "nutriment" = 3, "msg" = 4, "sugar" = 4)
	tastes = list("chicken" = 1)

/obj/item/food/chinese/newdles
	name = "chinese newdles"
	desc = "Noodles drenched in a delicious sauce with small cubes of meat and vegetables throughout."
	icon_state = "chinese3"
	junkiness = 25
	antable = FALSE
	list_reagents = list("plantmatter" = 2, "nutriment" = 2, "protein" = 1, "msg" = 4, "sugar" = 3)
	tastes = list("noodles" = 1)

/obj/item/food/chinese/rice
	name = "fried rice"
	desc = "A timeless classic."
	icon_state = "chinese4"
	inhand_icon_state = "chinese2"
	antable = FALSE
	junkiness = 20
	list_reagents = list("rice" = 5, "nutriment" = 2, "msg" = 4)
	tastes = list("rice" = 1)

//////////////////////
//	Japanese		//
//////////////////////

/obj/item/food/chawanmushi
	name = "chawanmushi"
	desc = "A legendary egg custard that makes friends out of enemies. Probably too hot for a cat to eat."
	icon_state = "chawanmushi"
	trash = /obj/item/trash/snack_bowl
	filling_color = "#F0F2E4"
	list_reagents = list("plantmatter" = 4, "egg" = 2)
	tastes = list("custard" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/yakiimo
	name = "yaki imo"
	desc = "Made with roasted sweet potatoes!"
	icon_state = "yakiimo"
	trash = /obj/item/trash/plate
	list_reagents = list("plantmatter" = 5, "vitamin" = 4)
	filling_color = "#8B1105"
	tastes = list("sweet potato" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


//////////////////////
//	Middle Eastern	//
//////////////////////

/obj/item/food/meat/raw_ash_kebab
	name = "Uncooked Ash Kebab"
	desc = "A kebab of edible fauna and flora from an ashy wasteland, the meat is still raw."
	icon_state = "ash_kebab_raw"
	trash = /obj/item/stack/rods
	list_reagents = list("protein" = 1, "plantmatter" = 1, "vitfro" = 1)

/obj/item/food/meat/raw_ash_kebab/burn()
	visible_message(SPAN_NOTICE("[src] finishes cooking!"))
	new /obj/item/food/meat/ash_kebab(loc)
	qdel(src)

/obj/item/food/meat/raw_ash_kebab/bone
	icon_state = "ash_kebab_raw_bone"
	trash = /obj/item/stack/bone_rods

/obj/item/food/meat/raw_ash_kebab/bone/burn()
	visible_message(SPAN_NOTICE("[src] finishes cooking!"))
	new /obj/item/food/meat/ash_kebab/bone(loc)
	qdel(src)

/obj/item/food/meat/ash_kebab
	name = "Ash Kebab"
	desc = "A kebab of edible fauna and flora from an ashy wasteland."
	resistance_flags = FIRE_PROOF
	icon_state = "ash_kebab"
	trash = /obj/item/stack/rods
	list_reagents = list("protein" = 2, "vitamin" = 2, "plantmatter" = 2, "vitfro" = 2) // Nutritious, and addictive from the leaf shroom ingredient
	tastes = list("meat" = 1, "cactus fruit" = 2, "mushroomy cabbage" = 1, "ash" = 1)

/obj/item/food/meat/ash_kebab/burn()
	visible_message(SPAN_NOTICE("[src] burns, leaving only the Goliath Steak!")) // The steak is lavaproof, the rest is only fireproof
	new /obj/item/food/goliath_steak(loc)
	qdel(src)

/obj/item/food/meat/ash_kebab/bone
	icon_state = "ash_kebab_bone"
	trash = /obj/item/stack/bone_rods

/obj/item/food/meat/ash_kebab/bone/burn()
	visible_message(SPAN_NOTICE("[src] burns, leaving only the Goliath Steak!"))
	new /obj/item/food/goliath_steak(loc)
	qdel(src)

/obj/item/food/meatkebab
	name = "meat-kebab"
	desc = "Delicious meat, on a stick."
	icon_state = "kebab"
	trash = /obj/item/stack/rods
	filling_color = "#A85340"
	list_reagents = list("protein" = 8)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/meatkebab/bone
	icon_state = "kebab_bone"
	trash = /obj/item/stack/bone_rods

/obj/item/food/syntikebab
	name = "synthimeat-kebab"
	desc = "Delicious synthetic meat, on a stick."
	icon_state = "kebab"
	trash = /obj/item/stack/rods
	filling_color = "#A85340"
	list_reagents = list("protein" = 8)

/obj/item/food/syntikebab/bone
	icon_state = "kebab_bone"
	trash = /obj/item/stack/bone_rods

/obj/item/food/human/kebab
	name = "-kebab"
	desc = "Human meat, on a stick."
	icon_state = "kebab"
	trash = /obj/item/stack/rods
	filling_color = "#A85340"
	list_reagents = list("protein" = 8)

/obj/item/food/human/kebab/bone
	icon_state = "kebab_bone"
	trash = /obj/item/stack/bone_rods

/obj/item/food/tofukebab
	name = "tofu-kebab"
	desc = "Vegan meat, on a stick."
	icon_state = "kebab"
	trash = /obj/item/stack/rods
	filling_color = "#FFFEE0"
	list_reagents = list("plantmatter" = 8)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/tofukebab/bone
	icon_state = "kebab_bone"
	trash = /obj/item/stack/bone_rods

/obj/item/food/picoss_kebab
	name = "picoss-kebab"
	desc = "A popular Moghes street food consisting of vinegar-marinated space carp on a skewer with onion and chillis."
	icon_state = "picoss_skewer"
	trash = /obj/item/stack/rods
	list_reagents = list("protein" = 4, "plantmatter" = 4, "vitamin" = 4, "vinegar" = 1, "capsaicin" = 1)
	filling_color = "#A85340"
	tastes = list("fish" = 4, "acid" = 1, "onion" = 1, "heat" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/picoss_kebab/bone
	icon_state = "picoss_skewer_bone"
	trash = /obj/item/stack/bone_rods

////////////////////////
// 		Hispania!		//
////////////////////////

/obj/item/food/sliceable/cheeseannonacake
	name = "cheese annona cake"
	desc = "DANGEROUSLY sugary cheesy."
	icon_state = "cheeseannonacake"
	slice_path = /obj/item/food/sliced/cheeseannonacake
	slices_num = 5
	filling_color = "#FAF7AF"
	bitesize = 3
	list_reagents = list("plantmatter" = 15, "protein" = 5, "vitamin" = 5)
	tastes = list("cake" = 4, "sugary cream cheese" = 3)

/obj/item/food/sliced/cheeseannonacake
	name = "cheese annona cake slice"
	desc = "Slice of pure cheestisfaction."
	icon_state = "cheeseannonacake_slice"
	trash = /obj/item/trash/plate
	filling_color = "#FAF7AF"
	list_reagents = list("plantmatter" = 5, "protein" = 1, "vitamin" = 1)
	tastes = list("cake" = 4, "sugary cream cheese" = 3)

///empanadas by Soulster
/obj/item/food/empanada
	name = "empanada"
	desc = "A turnover pastry containing meat."
	icon_state = "empanada"
	bitesize = 3
	list_reagents = list("bread" = 2, "protein" = 2, "vitamin" = 2)

///VIVA VENEZUELA CARAJO -EvoS
/obj/item/food/arepa
	name = "arepa"
	desc = "A grilled maize dough flatbread."
	icon_state = "arepa"
	bitesize = 4
	list_reagents = list("plantmatter" = 5, "vitamin" = 2)

/obj/item/food/arepa/cheese
	name = "cheese arepa"
	desc = "A grilled maize dough flatbread stuffed with cheese."
	icon_state = "arepa_cheese"
	list_reagents = list("plantmatter" = 5, "cheese" = 3, "vitamin" = 2)

/obj/item/food/arepa/ham
	name = "ham arepa"
	desc = "A grilled maize dough flatbread stuffed with ham."
	icon_state = "ham_arepa"
	list_reagents = list("plantmatter" = 5, "protein" = 3, "vitamin" = 2)

/obj/item/food/arepa/ham_cheese
	name = "ham and cheese arepa"
	desc = "A grilled maize dough flatbread stuffed with ham and cheese."
	icon_state = "arepa_ham_cheese"
	bitesize = 6
	list_reagents = list("plantmatter" = 5, "cheese" = 3, "protein" = 3, "vitamin" = 2)

/obj/item/food/arepa/plasma
	name = "plasma arepa"
	desc = "A grilled maize dough flatbread stuffed with plasma."
	icon_state = "arepa_plasma"
	bitesize = 6
	list_reagents = list("plantmatter" = 5, "plasma_dust" = 10, "vitamin" = 2)

/obj/item/food/arepa/ghost
	name = "ghost arepa"
	desc = "A grilled maize dough flatbread stuffed with ghosts. Spooky!"
	icon_state = "arepa_ghost"
	bitesize = 3
	list_reagents = list("plantmatter" = 5, "ectoplasm" = 5, "vitamin" = 2)

/obj/item/food/arepa/xeno
	name = "xeno arepa"
	desc = "A grilled maize dough flatbread stuffed with alien meat. Viscous, lumpy and smells horrible, but has everything a healthy body needs, even if you feel like throwing up."
	icon_state = "xeno_arepa"
	bitesize = 5
	list_reagents = list("plantmatter" = 5, "protein" = 5, "vitamin" = 5)

/obj/item/food/arepa/spider
	name = "spider arepa"
	desc = "A grilled maize dough flatbread stuffed with spider legs. I think it's still moving... Ok, I swear it moved."
	icon_state = "spider_arepa"
	bitesize = 7
	list_reagents = list("plantmatter" = 5, "protein" = 5, "vitamin" = 2, "toxin" = 2, "charcoal" = 2)

/obj/item/food/arepa/life
	name = "holy arepa"
	desc = "A grilled maize dough flatbread filled with blessed water and strange reagent. It has strange properties."
	icon_state = "arepa_life"
	bitesize = 3
	list_reagents = list("strange_reagent" = 5)

/obj/item/food/arepa/slime
	name = "slime arepa"
	desc = "A grilled maize dough flatbread filled with slime jelly"
	icon_state = "arepa_slime"
	list_reagents = list("plantmatter" = 5, "slimejelly" = 5, "vitamin" = 2)

/obj/item/food/arepa/sweet
	name = "sweet arepa"
	desc = "A grilled maize dough flatbread filled with slime jelly and sugar."
	icon_state = "sweet_arepa"
	bitesize = 5
	list_reagents = list("plantmatter" = 5, "slimejelly" = 10, "sugar" = 10, "vitamin" = 2)

/obj/item/food/arepa/cheesier
	name = "arepa cheese"
	desc = "A cheese wheel stuffed with a grilled maize dough flatbread."
	icon_state = "cheese_arepa"
	bitesize = 10
	list_reagents = list("plantmatter" = 5, "cheese" = 10, "vitamin" = 2)

/obj/item/food/arepa/fruit
	name = "fruit arepa"
	desc = "A grilled maize dough flatbread stuffed with fruit."
	icon_state = "fruit_arepa"
	bitesize = 5
	list_reagents = list("plantmatter" = 10, "banana" = 10, "vitamin" = 3)

/obj/item/food/arepa/salmon
	name = "arepa with salmon"
	desc = "A grilled maize dough flatbread stuffed with salmon."
	icon_state = "arepa_salmon"
	bitesize = 5
	list_reagents = list("plantmatter" = 5, "protein" = 3, "vitamin" = 2)

/obj/item/food/arepa/industrial
	name = "industrial arepa"
	desc = "A grilled maize dough flatbread fused with robotic compontents. It has plenty of iron!"
	icon_state = "arepa_industrial"
	bitesize = 7
	list_reagents = list("plantmatter" = 5, "vitamin" = 2, "oil" = 10, "iron" = 10, "synthanol" = 5)

/obj/item/food/arepa/infernal
	name = "arepa inferno"
	desc = "A grilled maize dough flatbread filled with hot sauce and pyrotechnics. For connoisseurs of the hottest foods."
	icon_state = "arepa_infernal"
	bitesize = 5
	list_reagents = list("plantmatter" = 5, "vitamin" = 2, "capsaicin" = 10, "condensedcapsaicin" = 7)

/obj/item/food/arepa/ice
	name = "iced arepa"
	desc = "A grilled maize dough flatbread suspended inside a block of ice."
	icon_state = "arepa_ice"
	bitesize = 5
	list_reagents = list("plantmatter" = 5, "vitamin" = 2, "ice" = 25, "frostoil" = 10)

/obj/item/food/arepa/plumphelmet
	name = "dwarven arepa"
	desc = "This is a maize dough flatbread. All craftsdwarfship is of the highest quality. It menaces with spikes of plump helmet. \
	On the item is a well designed image of the NSS Cyberiad, the primary research station of Nanotrasen in the Epsilon Eridani system. \
	A clown is riding a clown car full of anguished crew into a supermatter crystal. \
	The artwork relates to an incident where the entire crew of the station was kidnapped by a Syndicate clown and driven into the station's supermatter engine."
	icon_state = "arepa_plumphelmet"
	bitesize = 5
	list_reagents = list("plantmatter" = 10, "vitamin" = 2)

/obj/item/food/arepa/magma
	name = "magma arepa"
	desc = "A grilled maize dough flatbread filled with the aftermath of a satantic recipe."
	icon_state = "arepa_magma"
	bitesize = 6
	list_reagents = list("plantmatter" = 5, "vitamin" = 2, "capsaicin" = 20, "condensedcapsaicin" = 20)  //666,el diablo

// Cuy//
/obj/item/food/cuy
	name = "Cuy"
	desc = "Wood grilled guinea pig served with potatoes and avocado slices"
	icon_state = "cuy"
	bitesize = 5
	list_reagents = list("protein" = 2, "plantmatter" = 2, "vitamin" = 1)
	tastes = list("salty" = 1, "mousey" = 1)

/obj/item/food/ensaladacactus
	name = "Salad of Pickly Pear"
	desc = "A salad of prickly pear... And tomato... And cabbage. There's also some seasoning too."
	icon_state = "cactus_salad"
	filling_color = "#89F834"
	bitesize = 1
	trash = /obj/item/trash/empty_plasticcup
	list_reagents = list("plantmatter" = 8, "vitamin" = 4)
	tastes = list("prickly pear" = 4, "cabbage and tomato" = 3)

/obj/item/food/gigapuddi
	name = "Giga Puddi"
	desc = "A large crème caramel. Otherwise known as caramel jelly pudding."
	icon_state = "gigapuddi"
	trash = /obj/item/trash/plate
	list_reagents = list("sugar" = 2, "vitamin" = 2, "milk" = 2)
	tastes = list("Japan" = 4, "milk" = 3)
	bitesize = 50

/obj/item/food/gigapuddi/happy
	desc = "A large crème caramel, made with extra love."
	icon_state = "happypuddi"
	list_reagents = list("sugar" = 2, "vitamin" = 2, "milk" = 2, "love" = 2)
	tastes = list("japanese" = 4, "milk" = 3, "love" = 2)

/obj/item/food/gigapuddi/anger
	desc = "A large crème caramel, made with extra hate."
	icon_state = "angerpuddi"
	list_reagents = list("sugar" = 2, "vitamin" = 2, "milk" = 2, "hate" = 2)
	tastes = list("japanese" = 4, "milk" = 3, "hate" = 2)

/obj/item/food/caribean_paradise
	name = "Caribean Paradise"
	icon_state = "caribean_paradise"
	bitesize = 3
	desc = "Half coconut stuffed with mango"
	trash = /obj/item/food/sliced/coconut
	filling_color = "#E37F0E"
	list_reagents = list("plantmatter" = 4, "sugar" = 2, "vitamin" = 3)
	tastes = list("mango" = 1)

/obj/item/food/mushrooms_curry
	name = "Mushroom Curry"
	icon_state = "mushrooms_curry"
	bitesize = 5
	desc = "A slight twist to the traditional recipe, rare but delicious"
	list_reagents = list("plantmatter" = 5,  "vitamin" = 4)

/obj/item/food/garlic_snack
	name = "Garlic Dip Dish"
	icon_state = "garlic_snack"
	bitesize = 5
	desc = "A fresh garlic-avocado mix"
	filling_color = "#E6EBD1"
	list_reagents = list("garlic" = 4,  "guacamole" = 4, "plantmatter" = 4, "bread" = 2)

/obj/item/food/avocadosandwich
	name = "Avocado Sandwich"
	desc = "Made of avocado and lots of mayonnaise."
	icon_state = "avocado_sandwich"
	filling_color = "#fff98f"
	list_reagents = list("bread" = 6, "plantmatter" = 6, "mayonnaise" = 5)
	tastes = list("bread" = 1, "avocado" = 2)

/obj/item/food/salmoncreamtoast
	name = "Salmon Cream Cheese Toast"
	desc = "Bite size toast with salmon and thick cream cheese"
	icon_state = "scc_toast"
	filling_color = "#ff8c69"
	bitesize = 3
	list_reagents = list("bread" = 6, "protein" = 6, "cream_cheese" = 5)
	tastes = list("bread" = 1, "avocado" = 2)

/obj/item/food/soup/furamingosoup
	name = "Furamingo Soup" // I have no idea what this is supposed to be.
	desc = "Black, white, pink or blue"
	icon_state = "furamingosoup"
	list_reagents = list("protien" = 4, "vitamin" = 4)

/obj/item/food/salmoncurry
	name = "Salmon Curry"
	desc = "It uses a combination of spices and herbs to create a tasty meal."
	icon_state = "carpcurry"
	trash = /obj/item/trash/snack_bowl
	bitesize = 4
	list_reagents = list("protein" = 3, "plantmatter" = 4, "vitamin" = 2, "blackpepper" = 1, "capsaicin" = 1)
	tastes = list("spicy" = 1, "salmon" = 1, "milk" = 1)

// ---------- END of imports from Hispania!

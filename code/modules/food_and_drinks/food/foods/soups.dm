
//////////////////////
//		Soups		//
//////////////////////

// Base object for soups, should never appear ingame.
/obj/item/food/soup
	name = "impossible soup"
	desc = ABSTRACT_TYPE_DESC
	icon = 'icons/obj/food/soupsalad.dmi'
	icon_state = "beans" // If you don't have a sprite, you get beans.
	consume_sound = 'sound/items/drink.ogg'
	trash = /obj/item/trash/snack_bowl
	bitesize = 5

/obj/item/food/soup/meatballsoup
	name = "meatball soup"
	desc = "You've got balls kid, BALLS!"
	icon_state = "meatballsoup"
	filling_color = "#785210"
	list_reagents = list("plantmatter" = 8, "protein" = 4, "water" = 5, "vitamin" = 2)
	tastes = list("meatball" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/slimesoup
	name = "slime soup"
	desc = "If no water is available, you may substitute tears."
	icon_state = "slimesoup"
	filling_color = "#C4DBA0"
	list_reagents = list("slimejelly" = 5, "water" = 5, "vitamin" = 4)
	tastes = list("slime" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/bloodsoup
	name = "tomato soup"
	desc = "Smells like copper."
	icon_state = "tomatosoup"
	filling_color = "#FF0000"
	list_reagents = list("plantmatter" = 2, "blood" = 10, "water" = 5, "vitamin" = 4)
	tastes = list("iron" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/clownstears
	name = "clown's tears"
	desc = "Not very funny."
	icon_state = "clownstears"
	filling_color = "#C4FBFF"
	list_reagents = list("banana" = 10, "water" = 5, "vitamin" = 8)
	tastes = list("a bad joke" = 1)
	goal_difficulty = FOOD_GOAL_EXCESSIVE

/obj/item/food/soup/vegetablesoup
	name = "vegetable soup"
	desc = "A hearty broth full of vegetable chunks."
	icon_state = "vegetablesoup"
	filling_color = "#AFC4B5"
	list_reagents = list("plantmatter" = 15, "water" = 5, "vitamin" = 2)
	tastes = list("vegetables" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/nettlesoup
	name = "nettle soup"
	desc = "To think, the botanist would've beaten you to death with one of these."
	icon_state = "nettlesoup"
	filling_color = "#AFC4B5"
	list_reagents = list("plantmatter" = 6, "egg" = 2, "water" = 5, "vitamin" = 4)
	tastes = list("nettles" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/mysterysoup
	name = "mystery soup"
	desc = "The mystery is: why aren't you eating it?"
	icon_state = "mysterysoup"
	var/extra_reagent = null
	list_reagents = list("nutriment" = 6, "water" = 5)
	tastes = list("chaos" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/mysterysoup/Initialize(mapload)
	. = ..()
	extra_reagent = pick("capsaicin", "frostoil", "omnizine", "banana", "blood", "slimejelly", "toxin", "banana", "carbon", "oculine")
	reagents.add_reagent("[extra_reagent]", 5)

/obj/item/food/soup/wishsoup
	name = "wish soup"
	desc = "I wish this was soup."
	icon_state = "wishsoup"
	filling_color = "#D1F4FF"
	list_reagents = list("water" = 10)
	tastes = list("wishes" = 1)

/obj/item/food/soup/wishsoup/Initialize(mapload)
	. = ..()
	if(prob(25))
		desc = "A wish come true!" // hue
		reagents.add_reagent("nutriment", 9)
		reagents.add_reagent("vitamin", 1)

/obj/item/food/soup/tomatosoup
	name = "tomato soup"
	desc = "Drinking this feels like being a vampire! A tomato vampire..."
	icon_state = "tomatosoup"
	filling_color = "#D92929"
	list_reagents = list("plantmatter" = 5, "tomatojuice" = 10, "vitamin" = 3)
	tastes = list("tomato" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/misosoup
	name = "miso soup"
	desc = "The universe's best soup! Yum!!!"
	icon_state = "misosoup"
	list_reagents = list("plantmatter" = 7, "water" = 5, "vitamin" = 2)
	tastes = list("miso" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/mushroomsoup
	name = "chantrelle soup"
	desc = "A delicious and hearty mushroom soup."
	icon_state = "mushroomsoup"
	filling_color = "#E386BF"
	list_reagents = list("plantmatter" = 8, "water" = 5, "vitamin" = 4)
	tastes = list("mushroom" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/beetsoup
	name = "beet soup"
	desc = "Wait, how do you spell it again..?"
	icon_state = "beetsoup"
	filling_color = "#FAC9FF"
	list_reagents = list("plantmatter" = 7, "water" = 5, "vitamin" = 2)
	tastes = list("beet" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/beetsoup/Initialize(mapload)
	. = ..()
	name = pick("borsch", "bortsch", "borstch", "borsh", "borshch", "borscht")

/obj/item/food/soup/eyesoup
	name = "eyeball soup"
	desc = "It looks back at you..."
	icon_state = "eyeballsoup"
	filling_color = "#E386BF"
	list_reagents = list("protein" = 7, "water" = 5, "oculine" = 2) // Eyes are good for your eyes!
	tastes = list("squirming" = 2, "tomato" = 2)
	goal_difficulty = FOOD_GOAL_HARD

/obj/item/food/soup/sweetpotatosoup
	name = "sweet potato soup"
	desc = "Delicious sweet potato in soup form."
	icon_state = "sweetpotatosoup"
	list_reagents = list("plantmatter" = 5, "water" = 5)
	tastes = list("sweet potato" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/redbeetsoup
	name = "red beet soup"
	desc = "Quite a delicacy."
	icon_state = "redbeetsoup"
	list_reagents = list("plantmatter" = 5, "water" = 5)
	tastes = list("red beet" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/frenchonionsoup
	name = "french onion soup"
	desc = "Good enough to make a grown mime cry."
	icon_state = "onionsoup"
	list_reagents = list("plantmatter" = 8, "cheese" = 2, "water" = 5)
	tastes = list("caramelized onions" = 3, "cheese" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/zurek
	name = "zurek"
	desc = "A traditional Polish soup composed of vegetables, meat, and an egg. Goes great with bread."
	icon_state = "zurek"
	list_reagents = list("plantmatter" = 8, "protein" = 4, "egg" = 2, "water" = 5)
	tastes = list("creamy vegetables" = 3, "sausage" = 2)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/cullenskink
	name = "cullen skink"
	desc = "A thick Scottish soup made of smoked fish, potatoes and onions."
	icon_state = "cullen_skink"
	list_reagents = list("plantmatter" = 10, "protein" = 5, "milk" = 5, "water" = 5)
	tastes = list("creamy broth" = 2, "fish" = 2, "vegetables" = 2)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/chicken_noodle_soup
	name = "chicken noodle soup"
	desc = "A hearty bowl of chicken noodle soup, perfect for when you're stuck at home and sick."
	icon_state = "chicken_noodle_soup"
	list_reagents = list("chicken_soup" = 10, "plantmatter" = 5)
	tastes = list("broth" = 1, "chicken" = 1, "carrots" = 1, "noodles" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/cornchowder
	name = "corn chowder"
	desc = "A creamy bowl of corn chowder, with bacon bits and mixed vegetables. One bowl is never enough."
	icon_state = "corn_chowder"
	list_reagents = list("plantmatter" = 8, "protein" = 4, "cream" = 2, "water" = 5)
	tastes = list("creamy broth" = 1, "bacon" = 1, "mixed vegetables" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/meatball_noodles
	name = "meatball noodle soup"
	desc = "A hearty noodle soup made from meatballs and pasta in a rich broth. Commonly topped with a handful of chopped nuts."
	icon_state = "meatball_noodles"
	list_reagents = list("protein" = 10, "plantmatter" = 4, "water" = 5)
	tastes = list("bone broth" = 1, "meat" = 1, "gnocchi" = 1, "peanuts" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/seedsoup
	name = "Misklmæsch" // Miskl = seed, mæsch = soup.
	desc = "A seed based soup, made by germinating seeds and then boiling them. \
		Produces a particularly bitter broth which is usually balanced by the addition of vinegar."
	icon_state = "moth_seed_soup"
	list_reagents = list("plantmatter" = 4, "vitamin" = 2, "water" = 5)
	tastes = list("bitterness" = 1, "sourness" = 1, "nature" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/red_porridge
	name = "\improper Eltsløsk ül a priktæolk" // Eltsløsk = red porridge, ül a = with, prikt = sour, æolk = cream.
	desc = "Red porridge with yogurt. The name and vegetable ingredients obscure the sweet nature of the dish, which is commonly served as a dessert aboard the fleet."
	icon_state = "red_porridge"
	filling_color = "#b36e40"
	list_reagents = list("plantmatter" = 6, "vitamin" = 2, "sugar" = 2, "yogurt" = 2)
	tastes = list("sweet beets" = 1, "sugar" = 1, "sweetened yogurt" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


//////////////////////
//		Stews		//
//////////////////////

/obj/item/food/soup/stew
	name = "stew"
	desc = "A nice and warm stew full of vegetables and a small helping of meat. Healthy and strong."
	icon_state = "stew"
	filling_color = "#9E673A"
	bitesize = 7
	list_reagents = list("plantmatter" = 10, "protein" = 2, "oculine" = 5, "tomatojuice" = 5, "vitamin" = 2, "water" = 2)
	tastes = list("tomato" = 1, "carrot" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/stewedsoymeat
	name = "stewed soy meat"
	desc = "Even non-vegetarians will LOVE this!"
	icon = 'icons/obj/food/soupsalad.dmi'
	icon_state = "stewedsoymeat"
	trash = /obj/item/trash/plate
	list_reagents = list("plantmatter" = 8)
	tastes = list("soy" = 1, "vegetables" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/beanstew
	name = "Prickeldröndolhaskl" // Prickeld = spicy, röndol = bean, haskl = stew.
	desc = "A spicy bean stew with lots of veggies, commonly served aboard the fleet as a filling and satisfying meal with rice or bread."
	icon_state = "moth_bean_stew"
	list_reagents = list("plantmatter" = 8, "beans" = 2, "water" = 2)
	tastes = list("beans" = 1, "cabbage" = 1, "spicy sauce" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/oatstew
	name = "Häfmisklhaskl" // Häfmiskl = oat (häf from German hafer meaning oat, miskl meaning seed), haskl = stew.
	desc = "A spicy bean stew with lots of veggies, commonly served aboard the fleet as a filling and satisfying meal with rice or bread."
	icon_state = "moth_oat_stew"
	list_reagents = list("plantmatter" = 10, "water" = 2)
	tastes = list("oats" = 1, "sweet potato" = 1, "carrot" = 1, "pumpkin" = 1, "parsnip" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/hong_kong_borscht
	name = "hong kong borscht"
	desc = "Also known as luo song tang or Russian soup, this dish bears little to no resemblance to Eastern European borscht- indeed, it's a tomato-based soup with no beets in sight."
	icon_state = "hong_kong_borscht"
	list_reagents = list("plantmatter" = 10, "protein" = 2, "water" = 5)
	tastes = list("tomato" = 1, "cabbage" = 1, "meat" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/hong_kong_macaroni
	name = "hong kong macaroni"
	desc = "A favorite from Hong Kong's Cha Chaan Tengs, this macaroni soup came to Mars with Cantonese settlers under Cybersun Industries, and has become as much of a breakfast staple there as it is in its homeland."
	icon_state = "hong_kong_macaroni"
	list_reagents = list("protein" = 8, "plantmatter" = 4, "water" = 5)
	tastes = list("cream" = 1, "chicken" = 1, "pasta" = 1, "ham" =1)
	goal_difficulty = FOOD_GOAL_NORMAL


//////////////////////
//		Chili		//
//////////////////////

/obj/item/food/soup/hotchili
	name = "hot chili"
	desc = "A five alarm Texan Chili!"
	icon_state = "hotchili"
	filling_color = "#FF3C00"
	list_reagents = list("plantmatter" = 3, "protein" = 2, "tomatojuice" = 2, "vitamin" = 2, "capsaicin" = 1, "water" = 5)
	tastes = list("hot peppers" = 1, "tomato" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL


/obj/item/food/soup/coldchili
	name = "cold chili"
	desc = "This slush is barely a liquid!"
	icon_state = "coldchili"
	filling_color = "#2B00FF"
	list_reagents = list("plantmatter" = 3, "protein" = 2, "frostoil" = 1, "tomatojuice" = 2, "vitamin" = 2)
	tastes = list("tomato" = 1, "mint" = 1)
	goal_difficulty = FOOD_GOAL_NORMAL

/obj/item/food/soup/clownchili
	name = "chili con carnival"
	desc = "A delicious stew of meat, chiles, and salty, salty clown tears."
	icon_state = "clownchili"
	filling_color = "#FF3C00"
	list_reagents = list("protein" = 5, "plantmatter", "tomatojuice" = 2, "water" = 5)
	tastes = list("tomato" = 1, "chili" = 1, "meat" = 1, "sad clowns" = 4)
	goal_difficulty = FOOD_GOAL_EXCESSIVE

////////////////////////
// 		Hispania!		//
////////////////////////

/obj/item/food/soup/garlic
	name = "Garlic Soup"
	desc = "A garlic soup with an egg on top."
	icon_state = "garlic_soup"
	bitesize = 4
	list_reagents = list("plantmatter" = 3, "protein" = 2, "egg" = 2, "garlic" = 2, "vitamin" = 2, "water" = 5)

/obj/item/food/soup/elfs_poison
	name = "Elf's poison"
	icon_state = "elfs_poison"
	bitesize = 4
	desc = "Ugh it looks nasty..."
	list_reagents = list("plantmatter" = 6, "amanitin" = 6, "psilocybin" = 3, "water" = 5)

/obj/item/food/soup/fishconsome
	name = "Fish Consome"
	desc = "A warm consome with tasty fish meat."
	icon_state = "carpconsomme"
	bitesize = 4
	list_reagents = list("plantmatter" = 5, "protein" = 2, "vitamin" = 2, "blackpepper" = 1, "water" = 5)
	tastes = list("mexico" = 1, "salmon" = 1, "potato" = 1)

// ---------- END of imports from Hispania!

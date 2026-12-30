//ALCOHOL WOO
/datum/reagent/consumable/ethanol
	name = "Ethanol" //Parent class for all alcoholic reagents.
	id = "ethanol"
	description = "An organic compound widely used both as a solvent and feedstock in many chemical processes. \
	It is also the second most widely-consumed drug in the Orion Arm (behind caffine), being able to affect all known sapient species with broadly similar effects of intoxication. \
	The Skrell are known to be unsually sensitive to ethanol, and will begin to feel its effects in quantities that would have no effect on non-Skrell."
	reagent_state = LIQUID
	nutriment_factor = 0 //So alcohol can fill you up! If they want to.
	color = "#404030" // rgb: 64, 64, 48
	var/dizzy_adj = 6 SECONDS
	var/alcohol_perc = 1 //percentage of ethanol in a beverage 0.0 - 1.0
	taste_description = "liquid fire"
	yuck_description = "the assembly line"
	goal_department = "Bar"

/datum/reagent/consumable/ethanol/on_mob_life(mob/living/M)
	M.AdjustDrunk(alcohol_perc STATUS_EFFECT_CONSTANT)
	M.AdjustDizzy(dizzy_adj, bound_upper = 1.5 MINUTES)
	return ..()

/datum/reagent/consumable/ethanol/reaction_obj(obj/O, volume)
	if(istype(O,/obj/item/paper))
		var/obj/item/paper/paperaffected = O
		paperaffected.clearpaper()
		paperaffected.visible_message(SPAN_NOTICE("The solution melts away the ink on the paper."))
	if(istype(O,/obj/item/book))
		if(volume >= 5)
			var/obj/item/book/affectedbook = O
			for(var/page in affectedbook.pages)
				affectedbook.pages[page] = " " //we're blanking the pages not making em null
			affectedbook.visible_message(SPAN_NOTICE("The solution melts away the ink on the book."))
		else
			O.visible_message(SPAN_WARNING("It wasn't enough..."))

/datum/reagent/consumable/ethanol/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)//Splashing people with ethanol isn't quite as good as fuel.
	if(method == REAGENT_TOUCH)
		M.adjust_fire_stacks(volume / 15)

// MARK: Base alcohols
/datum/reagent/consumable/ethanol/absinthe
	name = "Absinthe"
	id = "absinthe"
	description = "A spirit produced by distilling the liquid from fermenting anise, fennel, and wormwood (and commonly including other herbs for flavor). \
	In old Earth texts it is called \"the green fairy\". While it was once believed to cause hallucinations and delirium due to the presence of thujone in wormwood, \
	scientific analysis showed that one would need to consume enough absinthe to die of alcohol poisoning before enough thujone is present to cause any symptoms. \
	It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#33EE00" // rgb: lots, ??, ??
	overdose_threshold = 30
	dizzy_adj = 10 SECONDS
	alcohol_perc = 0.7
	drink_icon = "absintheglass"
	drink_name = "Glass of Absinthe"
	drink_desc = "The green fairy is going to get you now!"
	taste_description = "bitter"

/datum/reagent/consumable/ethanol/ale
	name = "Ale"
	id = "ale"
	description = "A type of beer produced by fermenting cereal grains at high temperature and maturing the resulting brew in the same conditions. It is not as sweet as lager. \
	It is usually consumed neat, but can also be used as a cocktail component."
	color = "#82291c"
	alcohol_perc = 0.1
	drink_icon = "aleglass"
	drink_name = "Ale glass"
	drink_desc = "A freezing pint of delicious Ale."
	taste_description = "ale"
	yuck_description = "diluted assembly fluid"

/datum/reagent/consumable/ethanol/angostura_bitters
	name = "Angostura Bitters"
	id = "angostura_bitters"
	description = "An alcoholic beverage produced by distilling the liquid from fermenting gentian and flavoring it with other herbs and spices. \
	It is named after the town once known as Angostura (now Ciudad Bolívar), Venezuela on Earth, where sales first began in 1824. \
	It is very rarely consumed neat, and is instead used as a cocktail component."
	color = "#2E0C02"
	alcohol_perc = 0.45
	drink_name = "Glass of Angostura Bitters"
	drink_desc = "A glass of Angostura Bitters. This belongs in a cocktail. Do not drink this neat."
	taste_description = "extreme bitterness"

/datum/reagent/consumable/ethanol/beer
	name = "Beer"
	id = "beer"
	description = "An alcoholic beverage produced by fermenting cereal grains. Beer has been independently invented by every single sapient species in the Orion Arm, with the notable exception of the Skrell. \
	It is usually consumed neat, but can also be used as a cocktail component."
	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#958223"
	alcohol_perc = 0.05
	drink_icon ="beerglass"
	drink_name = "Beer glass"
	drink_desc = "A freezing pint of beer."
	taste_description = "beer"

/datum/reagent/consumable/ethanol/cider
	name = "Cider"
	id = "cider"
	description = "An alcoholic beverage produced by fermenting apple juice. Confusingly, some people use \"cider\" to refer to non-alcoholic whole apple juice. \
	It is usually consumed neat, but can also be used as a cocktail component."
	color = "#174116"
	nutriment_factor = 1 * REAGENTS_METABOLISM
	alcohol_perc = 0.05
	drink_icon = "rewriter"
	drink_name = "Cider"
	drink_desc = "A refreshing glass of traditional cider."
	taste_description = "cider"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/ethanol/cognac
	name = "Cognac"
	id = "cognac"
	description = "A type of brandy produced by double-distilling the liquid from fermented grapes, flavoring it with various botanical ingrediants, and aging it for no less than 2 years in oak barrels. \
	It is named after the commune of Cocnac, France on Earth. It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#a84317"
	dizzy_adj = 8 SECONDS
	alcohol_perc = 0.4
	drink_icon = "cognacglass"
	drink_name = "Glass of cognac"
	drink_desc = "Damn, you feel like some kind of French aristocrat just by holding this."
	taste_description = "cognac"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/ethanol/gin
	name = "Gin"
	id = "gin"
	description = "A clear spirit produced by distilling the liquid from fermented cereal grains, flavored with juniper berries and other botanical ingrediants. \
	It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#7aaac7"
	alcohol_perc = 0.5
	drink_icon = "ginvodkaglass"
	drink_name = "Glass of gin"
	drink_desc = "A crystal clear glass of gin."
	taste_description = "gin"

/datum/reagent/consumable/ethanol/lager
	name = "Lager"
	id = "lager"
	description = "A type of beer produced by fermenting cereal grains at low temperature and maturing the resulting brew in the same conditions. Commonly consumed by football hooligans. \
	It is usually consumed neat, but can also be used as a cocktail component."
	color = "#958223"
	alcohol_perc = 0.05
	drink_icon = "lagerglass"
	drink_name = "Starlink Lager"
	drink_desc = "A pale beer that's the cause of many a football-related fight." // It's called football, I will kill you.
	taste_description = "an own goal"

/datum/reagent/consumable/ethanol/prison_wine
	name = "Prison Wine"
	id = "prison_wine"
	description = "Also known as \"prison hooch\" or \"Pruno\", this is an improvised fermented beverage made from whatever sugar-containing ingrediants that prison inmates have access to. \
	The alcohol content widely ranges from anywhere between 2 and 14 percent depending on the circumstances of production."
	color = "#de5421"
	alcohol_perc = 0.14 // Professionally made!
	drink_name = "Glass of Prison Wine"
	drink_desc = "It's not fancy, in fact it's quite disgusting, but if it's all you have to get drunk, you gotta do what you gotta do."
	taste_description = "a bile-filled wine cooler"

/datum/reagent/consumable/ethanol/kahlua
	name = "Kahlua"
	id = "kahlua"
	description = "A widely known Mexican coffee-flavoured liqueur in production since 1936. It contains rum, sugar, and arabica coffee. \
	It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#31211b"
	alcohol_perc = 0.2
	drink_icon = "kahluaglass"
	drink_name = "Glass of RR coffee Liquor"
	drink_desc = "DAMN, THIS THING LOOKS ROBUST!"
	taste_description = "coffee and alcohol"
	yuck_description = "grit in your tubes"

/datum/reagent/consumable/ethanol/kahlua/on_mob_life(mob/living/M)
	M.AdjustDizzy(-10 SECONDS)
	M.AdjustDrowsy(-6 SECONDS)
	M.AdjustSleeping(-4 SECONDS)
	M.Jitter(10 SECONDS)
	return ..()

/datum/reagent/consumable/ethanol/rum
	name = "Rum"
	id = "rum"
	description = "A liquor produced by distilling the liquid from the fermented juice or molasses of sugarcane. It is often aged in barrels to add color and impart flavor. \
	It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#662800"
	alcohol_perc = 0.4
	dizzy_adj = 10 SECONDS
	drink_icon = "rumglass"
	drink_name = "Glass of Rum"
	drink_desc = "A drink fit for a true sailor."
	taste_description = "rum"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/ethanol/sake
	name = "Sake"
	id = "sake"
	description = "Sake is a Japanese wine produced by the fermentation of polished rice. \"Sake\" technically can refer to any alcohol in Japanese, \
	so \"nihonshu\" can be used when specifcally referring to Japanese rice wines."
	color = "#9aaab9"
	alcohol_perc = 0.2
	drink_icon = "sake"
	drink_name = "Glass of Sake"
	drink_desc = "A glass of Sake."
	taste_description = "sake"

/datum/reagent/consumable/ethanol/tequila
	name = "Tequila"
	id = "tequila"
	description = "A clear spirit produced by distilling the liquid from fermented blue agave. It is named after the town of Santiago de Tequila, Mexico on Earth. \
	It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#8d8e71"
	alcohol_perc = 0.4
	drink_icon = "tequilaglass"
	drink_name = "Glass of Tequila"
	drink_desc = "Now all that's missing is the weird colored shades!"
	yuck_description = "stickiness in your tubes"
	taste_description = "tequila"

/datum/reagent/consumable/ethanol/thirteenloko
	name = "Thirteen Loko"
	id = "thirteenloko"
	description = "A potent mixture of caffeine and alcohol, illegal in many juristicions due to its potent effects."
	color = "#922d01"
	nutriment_factor = 1 * REAGENTS_METABOLISM
	alcohol_perc = 0.3
	heart_rate_increase = 1
	drink_icon = "thirteen_loko_glass"
	drink_name = "Glass of Thirteen Loko"
	drink_desc = "An infamous alcoholic energy drink. While it may not be the strongest offering, all the caffine will keep you wide awake long after you should have passed out."
	taste_description = "THE LOKO"

/datum/reagent/consumable/ethanol/thirteenloko/on_mob_life(mob/living/M)
	M.AdjustDrowsy(-14 SECONDS)
	M.AdjustSleeping(-4 SECONDS)
	if(M.bodytemperature > 310)
		M.bodytemperature = max(310, M.bodytemperature - (5 * TEMPERATURE_DAMAGE_COEFFICIENT))
	M.Jitter(10 SECONDS)
	return ..()

/datum/reagent/consumable/ethanol/triple_sec
	name = "Triple Sec"
	id = "triple_sec"
	description = "A liqueur produced by distilling the liquid from fermenting sugar beets, and steeping unripened orange peels in the resulting distillate. \
	The origin of the name is unclear, and multiple contradictory accounts seek to explain it. It is rarely consumed neat, and is instead used as a cocktail component."
	color = "#FED70E"
	alcohol_perc = 0.4
	drink_name = "Glass of Triple Sec"
	drink_desc = "You wonder why you're even drinking this straight."
	taste_description = "orange"

/datum/reagent/consumable/ethanol/vermouth
	name = "Vermouth"
	id = "vermouth"
	description = "An aromatized, fortified wine, flavored with various botanical components. \
	It was originally used for medicinal purposes, but gained popularity as an apéritif and later as a widely-used cocktail component."
	color = "#64a088"
	alcohol_perc = 0.2
	drink_icon = "vermouthglass"
	drink_name = "Glass of Vermouth"
	drink_desc = "You wonder why you're even drinking this straight."
	taste_description = "fruity wine"

/datum/reagent/consumable/ethanol/vodka
	name = "Vodka"
	id = "vodka"
	description = "A clear spirit traditionally produced by distilling the liquid from fermeted potatoes or cerial grains. \
	It is principally a mixture of water and ~40% ethanol by volume. It is commonly consumed neat, and is also a widely-used cocktail component."
	color = "#7aaac7"
	alcohol_perc = 0.4
	drink_icon = "ginvodkaglass"
	drink_name = "Glass of vodka"
	drink_desc = "The glass contain wodka. Xynta."
	taste_description = "vodka"

/datum/reagent/consumable/ethanol/whiskey
	name = "Whiskey"
	id = "whiskey"
	description = "A liquor produced by distilling the liquid from fermented grain mash. It is typically aged in wooden casks, for years or sometimes decades. \
	Casks previously used to age rum, port, sherry, or other similar spirits are commonly used to impart flavor and color onto the final product. \
	It is commonly drink neat and is also a widely-used cocktail component."
	color = "#671f04"
	dizzy_adj = 8 SECONDS
	alcohol_perc = 0.4
	drink_icon = "whiskeyglass"
	drink_name = "Glass of whiskey"
	drink_desc = "The silky, smokey whiskey goodness inside the glass makes the drink look very classy."
	taste_description = "whiskey"

/datum/reagent/consumable/ethanol/white_wine
	name = "White Wine"
	id = "white_wine"
	description = "An alchoholic beverage produced by fermenting grapes. Unlike red wine, white wine skips the process of maceration. \
	There is great variation in the taste, aroma, and appearance of wine depending on the grapes used to produce it. \
	It is usually consumed neat, but it can also be used as a cocktail component."
	color = "#EEEDC4"
	dizzy_adj = 2 SECONDS
	alcohol_perc = 0.2
	drink_icon = "white_wine_glass"
	drink_name = "Glass of White Wine"
	drink_desc = "A classy glass of white wine."
	taste_description = "white wine"

/datum/reagent/consumable/ethanol/red_wine
	name = "Red Wine"
	id = "wine"
	description = "An alchoholic beverage produced by fermenting grapes. There is great variation in the taste, aroma, and appearance of wine depending on the grapes used to produce it. \
	It is usually consumed neat, but it can also be used as a cocktail component."
	color = "#690732"
	dizzy_adj = 4 SECONDS
	alcohol_perc = 0.2
	drink_icon = "wineglass"
	drink_name = "Glass of Red Wine"
	drink_desc = "A very classy looking drink."
	yuck_description = "stickiness in your tubes"
	taste_description = "red wine"

// MARK: Cocktails
/datum/reagent/consumable/ethanol/bilk
	name = "Bilk"
	id = "bilk"
	description = "This appears to be beer mixed with milk. Disgusting."
	color = "#895C4C" // rgb: 137, 92, 76
	nutriment_factor = 2 * REAGENTS_METABOLISM
	alcohol_perc = 0.2
	drink_icon = "glass_brown"
	drink_name = "Glass of bilk"
	drink_desc = "A brew of milk and beer. For those alcoholics who fear osteoporosis."
	taste_description = "bilk"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/atomicbomb
	name = "Atomic Bomb"
	id = "atomicbomb"
	description = "Nuclear proliferation never tasted so good."
	color = "#601e06"
	alcohol_perc = 0.2
	drink_icon = "atomicbombglass"
	drink_name = "Atomic Bomb"
	drink_desc = "Nanotrasen cannot take legal responsibility for your actions after imbibing."
	taste_description = "a long, fiery burn"
	yuck_description = "ignition fluid"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/threemileisland
	name = "Three Mile Island Iced Tea"
	id = "threemileisland"
	description = "Made for a woman, strong enough for a man."
	color = "#313a3f"
	alcohol_perc = 0.2
	drink_icon = "threemileislandglass"
	drink_name = "Three Mile Island Ice Tea"
	drink_desc = "A glass of this is sure to prevent a meltdown."
	taste_description = "a creeping heat"
	yuck_description = "ignition fluid"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/goldschlager
	name = "Goldschlager"
	id = "goldschlager"
	description = "100 proof cinnamon schnapps, made for alcoholic teen girls on spring break."
	color = "#959595"
	alcohol_perc = 0.4
	drink_icon = "goldschlagerglass"
	drink_name = "Glass of goldschlager"
	drink_desc = "100 proof that teen girls will drink anything with gold in it."
	taste_description = "a deep, spicy warmth"

/datum/reagent/consumable/ethanol/patron
	name = "Patron"
	id = "patron"
	description = "Tequila with silver in it, a favorite of alcoholic women in the club scene."
	color = "#a4af9d"
	alcohol_perc = 0.4
	drink_icon = "patronglass"
	drink_name = "Glass of Patron"
	drink_desc = "Drinking patron in the bar, with all the subpar ladies."
	taste_description = "a gift"

/datum/reagent/consumable/ethanol/gintonic
	name = "Gin and Tonic"
	id = "gintonic"
	description = "An all time classic, mild cocktail."
	color = "#61a6a8"
	alcohol_perc = 0.4
	drink_icon = "gintonicglass"
	drink_name = "Gin and Tonic"
	drink_desc = "A mild but still great cocktail. Drink up, like a true Englishman."
	taste_description = "bitter medicine"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/cuba_libre
	name = "Cuba Libre"
	id = "cubalibre"
	description = "Rum, mixed with cola. Viva la revolution."
	color = "#3E1B00" // rgb: 62, 27, 0
	alcohol_perc = 0.2
	drink_icon = "cubalibreglass"
	drink_name = "Cuba Libre"
	drink_desc = "A classic mix of rum and cola."
	taste_description = "liberation"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/whiskey_cola
	name = "Whiskey Cola"
	id = "whiskeycola"
	description = "Whiskey, mixed with cola. Surprisingly refreshing."
	color = "#3E1B00" // rgb: 62, 27, 0
	alcohol_perc = 0.3
	drink_icon = "whiskeycolaglass"
	drink_name = "Whiskey Cola"
	drink_desc = "An innocent-looking mixture of cola and Whiskey. Delicious."
	taste_description = "whiskey and coke"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/daiquiri
	name = "Daiquiri"
	id = "daiquiri"
	description = "Lime juice and sugar mixed with rum. A sweet and refreshing mix."
	color = "#a4af9d"
	alcohol_perc = 0.4
	drink_icon = "daiquiriglass"
	drink_name = "Daiquiri"
	drink_desc = "When Botany gives you limes, make daiquiris."
	taste_description = "sweetened lime juice and rum"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/strawberry_daiquiri
	name = "Strawberry Daiquiri"
	id = "strawberry_daiquiri"
	description = "Berry juice and sugar mixed with rum. A fruity and refreshing mix."
	color = "#ff8091"
	alcohol_perc = 0.4
	drink_icon = "strawberrydaiquiriglass"
	drink_name = "Strawberry Daiquiri"
	drink_desc = "A sweeter alternative to the standard daiquiri."
	taste_description = "sweetened berry juice and rum"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/miami_vice
	name = "Miami Vice"
	id = "miami_vice"
	description = "A pina colada on top of a strawberry daiquiri. A fruity and tart mix."
	color = "#ffc3cb"
	alcohol_perc = 0.6
	drink_icon = "miamiviceglass"
	drink_name = "Miami Vice"
	drink_desc = "A pina colada on top of a strawberry daiquiri. You're filled with a longing for an ancient city..."
	taste_description = "sweet berries and tangy pineapples"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/martini
	name = "Classic Martini"
	id = "martini"
	description = "Vermouth with Gin. Not quite how 007 enjoyed it, but still delicious."
	color = "#3c582f"
	alcohol_perc = 0.5
	drink_icon = "martiniglass"
	drink_name = "Classic Martini"
	drink_desc = "Damn, the bartender even stirred it, not shook it."
	taste_description = "class"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/vodkamartini
	name = "Vodka Martini"
	id = "vodkamartini"
	description = "Vodka with Gin. Not quite how 007 enjoyed it, but still delicious."
	color = "#3c582f"
	alcohol_perc = 0.4
	drink_icon = "martiniglass"
	drink_name = "Vodka martini"
	drink_desc ="A bastardisation of the classic martini. Still great."
	taste_description = "class and potatoes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/white_russian
	name = "White Russian"
	id = "whiterussian"
	description = "That's just, like, your opinion, man..."
	color = "#b4b483"
	alcohol_perc = 0.3
	drink_icon = "whiterussianglass"
	drink_name = "White Russian"
	drink_desc = "A very nice looking drink. But that's just, like, your opinion, man."
	taste_description = "very creamy alcohol"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/screwdrivercocktail
	name = "Screwdriver"
	id = "screwdrivercocktail"
	description = "Vodka, mixed with plain ol' orange juice. The result is surprisingly delicious."
	color = "#744a02"
	alcohol_perc = 0.3
	drink_icon = "screwdriverglass"
	drink_name = "Screwdriver"
	drink_desc = "A simple, yet superb mixture of Vodka and orange juice. Just the thing for the tired engineer."
	taste_description = "a naughty secret"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/booger
	name = "Booger"
	id = "booger"
	description = "Eww..."
	color = "#447109"
	alcohol_perc = 0.2
	drink_icon = "booger"
	drink_name = "Booger"
	drink_desc = "Eww..."
	taste_description = "a fruity mess"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/bloody_mary
	name = "Bloody Mary"
	id = "bloodymary"
	description = "A strange yet pleasurable mixture made of vodka, tomato and lemon juice. Or at least you THINK the red stuff is tomato juice."
	color = "#7d0707"
	alcohol_perc = 0.13
	drink_icon = "bloodymaryglass"
	drink_name = "Bloody Mary"
	drink_desc = "Tomato juice, mixed with Vodka and a lil' bit of lemon. Tastes like liquid murder."
	taste_description = "tomatoes with booze"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/gargle_blaster
	name = "Pan-Galactic Gargle Blaster"
	id = "gargleblaster"
	description = "Whoah, this stuff looks volatile!"
	color = "#381575"
	alcohol_perc = 0.7 //ouch
	drink_icon = "gargleblasterglass"
	drink_name = "Pan-Galactic Gargle Blaster"
	drink_desc = "Does... does this mean that Arthur and Ford are on the station? Oh joy."
	taste_description = "the number fourty two"
	yuck_description = "premium off-brand assembly fluid"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/flaming_homer
	name = "Flaming Moe"
	id = "flamingmoe"
	description = "This appears to be a mixture of various alcohols blended with prescription medicine. It is lightly toasted..."
	color = "#58447f" //rgb: 88, 66, 127
	alcohol_perc = 0.5
	drink_icon = "flamingmoeglass"
	drink_name = "Flaming Moe"
	drink_desc = "Happiness is just a Flaming Moe away!"
	taste_description = "caramelised booze and sweet, salty medicine"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/brave_bull
	name = "Brave Bull"
	id = "bravebull"
	description = "A strange yet pleasurable mixture made of vodka, tomato and lime juice. Or at least you THINK the red stuff is tomato juice."
	color = "#361308"
	alcohol_perc = 0.3
	drink_icon = "bravebullglass"
	drink_name = "Brave Bull"
	drink_desc = "Tequila and Coffee liquor, brought together in a mouthwatering mixture. Drink up."
	yuck_description = "stickiness in your tubes"
	taste_description = "sweet alcohol"

/datum/reagent/consumable/ethanol/tequila_sunrise
	name = "Tequila Sunrise"
	id = "tequilasunrise"
	description = "Tequila, orange juice, and grenadine. Much like a Screwdriver, only Mexican~"
	color = "#923a07"
	alcohol_perc = 0.3
	drink_icon = "tequilasunriseglass"
	drink_name = "Tequila Sunrise"
	drink_desc = "Oh great, now you feel nostalgic about sunrises back on Earth..."
	taste_description = "fruity alcohol"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/toxins_special
	name = "Toxins Special"
	id = "toxinsspecial"
	description = "This thing is FLAMING!. CALL THE DAMN SHUTTLE!"
	color = "#2e1c4f"
	alcohol_perc = 0.5
	drink_icon = "toxinsspecialglass"
	drink_name = "Toxins Special"
	drink_desc = "Whoah, this thing is on FIRE!"
	taste_description = "FIRE"
	yuck_description = "potent ignition fluid"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/toxins_special/on_mob_life(mob/living/M)
	if(M.bodytemperature < 330)
		M.bodytemperature = min(330, M.bodytemperature + (15 * TEMPERATURE_DAMAGE_COEFFICIENT)) //310 is the normal bodytemp. 310.055
	return ..()

/datum/reagent/consumable/ethanol/beepsky_smash
	name = "Beepsky Smash"
	id = "beepskysmash"
	description = "Deny drinking this and prepare for THE LAW."
	color = "#505000"
	alcohol_perc = 0.5
	drink_icon = "beepskysmashglass"
	drink_name = "Beepsky Smash"
	drink_desc = "Heavy, hot and strong. Just like the Iron fist of THE LAW."
	taste_description = "THE LAW"
	yuck_description = "an affront to THE LAW"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/irish_cream
	name = "Irish Cream"
	id = "irishcream"
	description = "Whiskey-imbued cream, what else would you expect from the Irish."
	color = "#bca880"
	alcohol_perc = 0.3
	drink_icon = "irishcreamglass"
	drink_name = "Irish Cream"
	drink_desc = "It's cream, mixed with whiskey. What else would you expect from the Irish?"
	taste_description = "creamy alcohol"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/ethanol/manly_dorf
	name = "The Manly Dorf"
	id = "manlydorf"
	description = "Beer and Ale, brought together in a delicious mix. Intended for true men only."
	color = "#c57d07"
	alcohol_perc = 0.2
	drink_icon = "manlydorfglass"
	drink_name = "The Manly Dorf"
	drink_desc = "A manly concotion made from Ale and Beer. Intended for true men only."
	taste_description = "manliness"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/longislandicedtea
	name = "Long Island Iced Tea"
	id = "longislandicedtea"
	description = "The liquor cabinet, brought together in a delicious mix. Intended for middle-aged alcoholic women only."
	color = "#b4202a"
	alcohol_perc = 0.22
	drink_icon = "longislandicedteaglass"
	drink_name = "Long Island Iced Tea"
	drink_desc = "The liquor cabinet, brought together in a delicious mix. Intended for middle-aged alcoholic women only."
	taste_description = "fruity alcohol"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/moonshine
	name = "Moonshine"
	id = "moonshine"
	description = "You've really hit rock bottom now... your liver packed its bags and left last night."
	color = "#738280"
	alcohol_perc = 0.8 //yeeehaw
	drink_icon = "glass_clear"
	drink_name = "Moonshine"
	drink_desc = "You've really hit rock bottom now... your liver packed its bags and left last night."
	taste_description = "prohibition"
	yuck_description = "expired assembly fluid scraped from the bottom of the drum"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/b52
	name = "B-52"
	id = "b52"
	description = "Coffee, Irish Cream, and congac. You will get bombed."
	color = "#4c280e"
	alcohol_perc = 0.3
	drink_icon = "b52glass"
	drink_name = "B-52"
	drink_desc = "Kahlua, Irish Cream, and congac. You will get bombed."
	taste_description = "destruction"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/irishcoffee
	name = "Irish Coffee"
	id = "irishcoffee"
	description = "Coffee, and alcohol. More fun than a Mimosa to drink in the morning."
	color = "#a45a41"
	alcohol_perc = 0.2
	drink_icon = "irishcoffeeglass"
	drink_name = "Irish Coffee"
	drink_desc = "Coffee and alcohol. More fun than a Mimosa to drink in the morning."
	taste_description = "coffee and booze"
	yuck_description = "subtle grit in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/margarita
	name = "Margarita"
	id = "margarita"
	description = "On the rocks with salt on the rim. Arriba~!"
	color = "#52c76a"
	alcohol_perc = 0.27
	drink_icon = "margaritaglass"
	drink_name = "Margarita"
	drink_desc = "On the rocks with salt on the rim. Arriba~!"
	taste_description = "daisies"
	yuck_description = "grit in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/black_russian
	name = "Black Russian"
	id = "blackrussian"
	description = "For the lactose-intolerant. Still as classy as a White Russian."
	color = "#3f0415"
	alcohol_perc = 0.33
	drink_icon = "blackrussianglass"
	drink_name = "Black Russian"
	drink_desc = "For the lactose-intolerant. Still as classy as a White Russian."
	taste_description = "sweet alcohol"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/manhattan
	name = "Manhattan"
	id = "manhattan"
	description = "The Detective's undercover drink of choice. He never could stomach gin..."
	color = "#ac0649"
	alcohol_perc = 0.3
	drink_icon = "manhattanglass"
	drink_name = "Manhattan"
	drink_desc = "The Detective's undercover drink of choice. He never could stomach gin..."
	taste_description = "a bustling city"

/datum/reagent/consumable/ethanol/manhattan_proj
	name = "Manhattan Project"
	id = "manhattan_proj"
	description = "A scientist's drink of choice, for pondering ways to blow up the station."
	color = "#ff6633"
	alcohol_perc = 0.4
	drink_icon = "proj_manhattanglass"
	drink_name = "Manhattan Project"
	drink_desc = "A scientist's drink of choice, for thinking how to blow up the station."
	taste_description = "the apocalypse"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/whiskeysoda
	name = "Whiskey Soda"
	id = "whiskeysoda"
	description = "Ultimate refreshment."
	color = "#6a1e06"
	alcohol_perc = 0.3
	drink_icon = "whiskeysodaglass2"
	drink_name = "Whiskey Soda"
	drink_desc = "Ultimate refreshment."
	taste_description = "mediocrity"
	yuck_description = "flattening fizz"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/antifreeze
	name = "Anti-freeze"
	id = "antifreeze"
	description = "Ultimate refreshment."
	color = "#185b81"
	alcohol_perc = 0.2
	drink_icon = "antifreeze"
	drink_name = "Anti-freeze"
	drink_desc = "The ultimate refreshment."
	taste_description = "poor life choices"
	yuck_description = "cold stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/antifreeze/on_mob_life(mob/living/M)
	if(M.bodytemperature < 330)
		M.bodytemperature = min(330, M.bodytemperature + (20 * TEMPERATURE_DAMAGE_COEFFICIENT)) //310 is the normal bodytemp. 310.055
	return ..()

/datum/reagent/consumable/ethanol/adminfreeze
	name = "Admin Freeze"
	id = "adminfreeze"
	description = "Ultimate Punishment."
	color = "#30F0FF" // rgb: 048, 240, 255
	dizzy_adj = 8 SECONDS
	alcohol_perc = 1.5 // oof
	drink_icon = "adminfreeze"
	drink_name = "Admin Freeze"
	drink_desc = "The ultimate punishment."
	taste_description = "a series of bad decisions"
	yuck_description = "laws you didn't know you had"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/adminfreeze/reaction_mob(mob/living/M, method = REAGENT_INGEST, volume)
	..()
	if(method == REAGENT_INGEST)
		M.apply_status_effect(/datum/status_effect/freon/watcher)
		M.adjust_bodytemperature(-110)

/datum/reagent/consumable/ethanol/barefoot
	name = "Barefoot"
	id = "barefoot"
	description = "Barefoot and pregnant"
	color = "#402751"
	alcohol_perc = 0.2
	drink_icon = "b&p"
	drink_name = "Barefoot"
	drink_desc = "Barefoot and pregnant."
	taste_description = "pregnancy"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/snowwhite
	name = "Snow White"
	id = "snowwhite"
	description = "A cold refreshment"
	color = "#f8f8f8"
	alcohol_perc = 0.2
	drink_icon = "snowwhite"
	drink_name = "Snow White"
	drink_desc = "A cold refreshment."
	taste_description = "a poisoned apple"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/demonsblood
	name = "Demons Blood"
	id = "demonsblood"
	description = "AHHHH!!!!"
	color = "#931f29"
	dizzy_adj = 20 SECONDS
	alcohol_perc = 0.4
	drink_icon = "demonsblood"
	drink_name = "Demons Blood"
	drink_desc = "Just looking at this thing makes the hair at the back of your neck stand up."
	taste_description = SPAN_WARNING("evil")
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/vodkatonic
	name = "Vodka and Tonic"
	id = "vodkatonic"
	description = "For when a gin and tonic isn't russian enough."
	color = "#469b85"
	dizzy_adj = 8 SECONDS
	alcohol_perc = 0.3
	drink_icon = "vodkatonicglass"
	drink_name = "Vodka and Tonic"
	drink_desc = "For when a gin and tonic isn't russian enough."
	taste_description = "bitter medicine"
	yuck_description = "off-brand assembly fluid"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/ginfizz
	name = "Gin Fizz"
	id = "ginfizz"
	description = "Refreshingly lemony, deliciously dry."
	color = "#a26d3f"
	dizzy_adj = 8 SECONDS
	alcohol_perc = 0.4
	drink_icon = "ginfizzglass"
	drink_name = "Gin Fizz"
	drink_desc = "Refreshingly lemony, deliciously dry."
	taste_description = "fizzy alcohol"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/bahama_mama
	name = "Bahama mama"
	id = "bahama_mama"
	description = "Tropic cocktail."
	color = "#a33900"
	alcohol_perc = 0.14
	drink_icon = "bahama_mama"
	drink_name = "Bahama Mama"
	drink_desc = "Tropic cocktail."
	taste_description = "HONK"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/singulo
	name = "Singulo"
	id = "singulo"
	description = "The edge of eternity, contained in a glass."
	color = "#690732"
	dizzy_adj = 30 SECONDS
	alcohol_perc = 0.7
	drink_icon = "singulo"
	drink_name = "Singulo"
	drink_desc = "The edge of eternity, contained in a glass."
	taste_description = "infinity"
	yuck_description = "subtle clicking"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/sbiten
	name = "Sbiten"
	id = "sbiten"
	description = "A spicy Wine! Might be a little hot for the little guys!"
	color = "#827f17"
	alcohol_perc = 0.1
	drink_icon = "sbitenglass"
	drink_name = "Sbiten"
	drink_desc = "A spicy mix of Wine and Spice. Very hot."
	taste_description = "comforting warmth"
	yuck_description = "subpar assembly fluid"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/sbiten/on_mob_life(mob/living/M)
	if(M.bodytemperature < 360)
		M.bodytemperature = min(360, M.bodytemperature + (50 * TEMPERATURE_DAMAGE_COEFFICIENT)) //310 is the normal bodytemp. 310.055
	return ..()

/datum/reagent/consumable/ethanol/devilskiss
	name = "Devils Kiss"
	id = "devilskiss"
	description = "Creepy time!"
	color = "#c13f61"
	alcohol_perc = 0.3
	drink_icon = "devilskiss"
	drink_name = "Devils Kiss"
	drink_desc = "Creepy time!"
	taste_description = "naughtiness"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/red_mead
	name = "Red Mead"
	id = "red_mead"
	description = "The true Viking drink! Even though it has a strange red color."
	color = "#ac4644"
	alcohol_perc = 0.2
	drink_icon = "red_meadglass"
	drink_name = "Red Mead"
	drink_desc = "A True Vikings Beverage, though its color is strange."
	taste_description = "blood"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/mead
	name = "Mead"
	id = "mead"
	description = "A Vikings drink, though a cheap one."
	color = "#8d7808"
	nutriment_factor = 1 * REAGENTS_METABOLISM
	alcohol_perc = 0.2
	drink_icon = "meadglass"
	drink_name = "Mead"
	drink_desc = "A Vikings Beverage, though a cheap one."
	taste_description = "honey"
	yuck_description = "stickiness in your tubes"

/datum/reagent/consumable/ethanol/iced_beer
	name = "Iced Beer"
	id = "iced_beer"
	description = "A beer which is so cold the air around it freezes."
	color = "#958223"
	alcohol_perc = 0.2
	drink_icon = "iced_beerglass"
	drink_name = "Iced Beer"
	drink_desc = "A beer so frosty, the air around it freezes."
	taste_description = "cold beer"
	yuck_description = "cold assembly fluid"

/datum/reagent/consumable/ethanol/iced_beer/on_mob_life(mob/living/M)
	if(M.bodytemperature > 270)
		M.bodytemperature = max(270, M.bodytemperature - (20 * TEMPERATURE_DAMAGE_COEFFICIENT)) //310 is the normal bodytemp. 310.055
	return ..()

/datum/reagent/consumable/ethanol/grog
	name = "Grog"
	id = "grog"
	description = "Watered down rum, Nanotrasen approves!"
	color = "#717009"
	alcohol_perc = 0.2
	drink_icon = "grogglass"
	drink_name = "Grog"
	drink_desc = "Rum that has been watered down."
	taste_description = "strongly diluted rum"
	yuck_description = "film on your processors"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/mojito
	name = "Mojito"
	id = "mojito"
	description = "If it's good enough for Spesscuba, it's good enough for you."
	color = "#62956e"
	alcohol_perc = 0.2
	drink_icon = "mojito"
	drink_name = "Glass of Mojito"
	drink_desc = "Fresh from Spesscuba."
	taste_description = "mojito"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/aloe
	name = "Aloe"
	id = "aloe"
	description = "So very, very, very good."
	color = "#696807"
	alcohol_perc = 0.2
	drink_icon = "aloe"
	drink_name = "Aloe"
	drink_desc = "Very, very, very good."
	taste_description = "healthy skin"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/andalusia
	name = "Andalusia"
	id = "andalusia"
	description = "A nice, strange named drink."
	color = "#446a0c"
	alcohol_perc = 0.33
	drink_icon = "andalusia"
	drink_name = "Andalusia"
	drink_desc = "A nice, strange named drink."
	taste_description = "sweet alcohol"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/alliescocktail
	name = "Allies Cocktail"
	id = "alliescocktail"
	description = "A drink made from your allies."
	color = "#0a705c"
	alcohol_perc = 0.5
	drink_icon = "alliescocktail"
	drink_name = "Allies cocktail"
	drink_desc = "A drink made from your allies."
	taste_description = "victory"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/acid_spit
	name = "Acid Spit"
	id = "acidspit"
	description = "A drink by Nanotrasen. Made from live aliens."
	color = "#365000" // rgb: 54, 80, 0
	alcohol_perc = 0.3
	drink_icon = "acidspitglass"
	drink_name = "Acid Spit"
	drink_desc = "A drink from Nanotrasen. Made from live aliens."
	taste_description = "PAIN"
	yuck_description = "disassembly fluid"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/amasec
	name = "Amasec"
	id = "amasec"
	description = "Official drink of the Imperium."
	color = "#717009"
	alcohol_perc = 0.3
	drink_icon = "amasecglass"
	drink_name = "Amasec"
	drink_desc = "Always handy before COMBAT!!!"
	taste_description = "a stunbaton"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/neurotoxin
	name = "Neuro-toxin"
	id = "neurotoxin"
	description = "A strong neurotoxin that puts the subject into a death-like state."
	color = "#185b81"
	dizzy_adj = 12 SECONDS
	alcohol_perc = 0.7
	heart_rate_decrease = 1
	drink_icon = "neurotoxinglass"
	drink_name = "Neurotoxin"
	drink_desc = "A drink that is guaranteed to knock you silly."
	taste_description = "brain damageeeEEeee"
	yuck_description = "aftermarket assembly fluid"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/neurotoxin/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(current_cycle >= 13)
		M.Weaken(6 SECONDS)
	if(current_cycle >= 55)
		M.Druggy(110 SECONDS)
	if(current_cycle >= 200)
		update_flags |= M.adjustToxLoss(2, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/ethanol/hippies_delight
	name = "Hippie's Delight"
	id = "hippiesdelight"
	description = "You just don't get it maaaan."
	color = "#0e8113"
	metabolization_rate = 0.2 * REAGENTS_METABOLISM
	drink_icon = "hippiesdelightglass"
	drink_name = "Hippie's Delight"
	drink_desc = "A drink enjoyed by people during the 1960's."
	taste_description = "colors"
	yuck_description = "film in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/hippies_delight/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.Druggy(100 SECONDS)
	switch(current_cycle)
		if(1 to 5)
			M.Stuttering(2 SECONDS)
			M.Dizzy(20 SECONDS)
			if(prob(10))
				M.emote(pick("twitch","giggle"))
		if(5 to 10)
			M.Stuttering(2 SECONDS)
			M.Jitter(40 SECONDS)
			M.Dizzy(40 SECONDS)
			M.Druggy(90 SECONDS)
			if(prob(20))
				M.emote(pick("twitch","giggle"))
		if(10 to INFINITY)
			M.Stuttering(2 SECONDS)
			M.Jitter(80 SECONDS)
			M.Dizzy(80 SECONDS)
			M.Druggy(120 SECONDS)
			if(prob(30))
				M.emote(pick("twitch","giggle"))
	return ..() | update_flags

/datum/reagent/consumable/ethanol/changelingsting
	name = "Changeling Sting"
	id = "changelingsting"
	description = "A stingy drink."
	color = "#2E6671" // rgb: 46, 102, 113
	alcohol_perc = 0.7
	dizzy_adj = 10 SECONDS
	drink_icon = "changelingsting"
	drink_name = "Changeling Sting"
	drink_desc = "A stingy drink."
	taste_description = "a tiny prick"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/dublindrop
	name = "Dublin Drop"
	id = "dublindrop"
	description = "Mmm, tastes like chocolate cake..."
	color = "#482504"
	alcohol_perc = 0.3
	dizzy_adj = 10 SECONDS
	drink_icon = "dublindrop"
	drink_name = "Dublin Drop"
	drink_desc = "A Dublin drop. Pub legends say one of the ingredients can bring back the dead."
	taste_description = "a belt in the gob"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/syndicatebomb
	name = "Syndicate Bomb"
	id = "syndicatebomb"
	description = "A Syndicate bomb"
	color = "#9c892a"
	alcohol_perc = 0.2
	drink_icon = "syndicatebomb"
	drink_name = "Syndicate Bomb"
	drink_desc = "A syndicate bomb."
	taste_description = "a job offer"
	yuck_description = "empty promises"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/erikasurprise
	name = "Erika Surprise"
	id = "erikasurprise"
	description = "The surprise is, it's green!"
	color = "#1b6f1b"
	alcohol_perc = 0.2
	drink_icon = "erikasurprise"
	drink_name = "Erika Surprise"
	drink_desc = "The surprise is, it's green!"
	taste_description = "disappointment"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/driestmartini
	name = "Driest Martini"
	id = "driestmartini"
	description = "Only for the experienced. You think you see sand floating in the glass."
	nutriment_factor = 1 * REAGENTS_METABOLISM
	color = "#bd994d"
	alcohol_perc = 0.5
	dizzy_adj = 20 SECONDS
	drink_icon = "driestmartiniglass"
	drink_name = "Driest Martini"
	drink_desc = "Only for the experienced. You think you see sand floating in the glass."
	taste_description = "dust and ashes"
	yuck_description = "grit in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/driestmartini/on_mob_life(mob/living/M)
	if(current_cycle >= 55 && current_cycle < 115)
		M.AdjustStuttering(20 SECONDS)
	return ..()

/datum/reagent/ginsonic
	name = "Gin and sonic"
	id = "ginsonic"
	description = "GOTTA GET CRUNK FAST BUT LIQUOR TOO SLOW"
	reagent_state = LIQUID
	color = "#5489dd"
	drink_icon = "ginsonic"
	drink_name = "Gin and Sonic"
	drink_desc = "An extremely high amperage drink. Absolutely not for the true Englishman."
	taste_description = "SPEED"
	yuck_description = "grit in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/ginsonic/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	M.AdjustDrowsy(-10 SECONDS)
	if(prob(25))
		M.AdjustParalysis(-2 SECONDS)
		M.AdjustStunned(-2 SECONDS)
		M.AdjustWeakened(-2 SECONDS)
		M.AdjustKnockDown(-2 SECONDS)
	if(prob(8))
		M.reagents.add_reagent("methamphetamine",1.2)
		var/sonic_message = pick("Gotta go fast!", "Time to speed, keed!", "I feel a need for speed!", "Let's juice.", "Juice time.", "Way Past Cool!")
		if(prob(50))
			M.say("[sonic_message]")
		else
			to_chat(M, SPAN_NOTICE("[sonic_message ]"))
	return ..() | update_flags

/datum/reagent/consumable/ethanol/applejack
	name = "Applejack"
	id = "applejack"
	description = "A highly concentrated alcoholic beverage made by repeatedly freezing cider and removing the ice."
	color = "#a84317"
	alcohol_perc = 0.4
	drink_icon = "cognacglass"
	drink_name = "Glass of applejack"
	drink_desc = "When cider isn't strong enough, you gotta jack it."
	taste_description = "strong cider"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/// otherwise known as "I want to get so smashed my liver gives out and I die from alcohol poisoning".
/datum/reagent/consumable/ethanol/suicider
	name = "Suicider"
	id = "suicider"
	description = "An unbelievably strong and potent variety of Cider."
	color = "#CF3811"
	dizzy_adj = 40 SECONDS
	drink_icon = "suicider"
	drink_name = "Suicider"
	drink_desc = "You've really hit rock bottom now... your liver packed its bags and left last night."
	taste_description = "approaching death"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/hooch
	name = "Hooch"
	id = "hooch"
	description = "Either someone's failure at cocktail making or attempt in alcohol production. In any case, do you really want to drink that?"
	color = "#664300" // rgb: 102, 67, 0
	dizzy_adj = 14 SECONDS
	drink_icon = "glass_brown2"
	drink_name = "Hooch"
	drink_desc = "You've really hit rock bottom now... Your liver packed its bags and left last night."
	taste_description = "pure resignation"
	yuck_description = "off-brand assembly fluid"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/hooch/on_mob_life(mob/living/carbon/M)
	if(M.mind && M.mind.assigned_role == "Assistant")
		M.heal_organ_damage(1, 1)
		. = 1
	return ..() || .

/datum/reagent/consumable/ethanol/jackrose
	name = "Jack Rose"
	id = "jackrose"
	description = "A classic cocktail that had fallen out of fashion, but never out of taste,"
	color = "#a4af9d"
	alcohol_perc = 0.27
	drink_icon = "patronglass"
	drink_name = "Jack Rose"
	drink_desc = "Drinking this makes you feel like you belong in a luxury hotel bar during the 1920s."
	taste_description = "style"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/drunkenblumpkin
	name = "Drunken Blumpkin"
	id = "drunkenblumpkin"
	description = "A weird mix of whiskey and blumpkin juice."
	color = "#0099cc"
	alcohol_perc = 0.5
	drink_icon = "drunkenblumpkin"
	drink_name = "Drunken Blumpkin"
	drink_desc = "A drink for the drunks."
	taste_description = "weirdness"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/eggnog
	name = "Eggnog"
	id = "eggnog"
	description = "For enjoying the most wonderful time of the year."
	color = "#fcfdc6" // rgb: 252, 253, 198
	nutriment_factor = 2 * REAGENTS_METABOLISM
	alcohol_perc = 0.1
	drink_icon = "glass_yellow"
	drink_name = "Eggnog"
	drink_desc = "For enjoying the most wonderful time of the year."
	taste_description = "christmas spirit"
	yuck_description = "slime in your gears"
	goal_difficulty = REAGENT_GOAL_HARD

/// inaccessible to players, but here for admin shennanigans
/datum/reagent/consumable/ethanol/dragons_breath
	name = "Dragon's Breath"
	id = "dragonsbreath"
	description = "Possessing this stuff probably breaks the Geneva convention."
	color = "#DC0000"
	taste_description = SPAN_USERDANGER("LIQUID FUCKING DEATH OH GOD WHAT THE FUCK")
	yuck_description = "concentrated ignition fluid"

/datum/reagent/consumable/ethanol/dragons_breath/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(method == REAGENT_INGEST && prob(20))
		if(M.on_fire)
			M.adjust_fire_stacks(6)

/datum/reagent/consumable/ethanol/dragons_breath/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(M.reagents.has_reagent("milk"))
		to_chat(M, SPAN_NOTICE("The milk stops the burning. Ahhh."))
		M.reagents.del_reagent("milk")
		M.reagents.del_reagent("dragonsbreath")
		return
	if(iswizard(M))
		M.reagents.del_reagent("dragonsbreath") //As funny as it is, let's not have new wizards dust themselfs.
		return
	if(prob(8))
		to_chat(M, SPAN_USERDANGER("Oh god! Oh GODD!!"))
	if(prob(50))
		to_chat(M, SPAN_DANGER("Your throat burns terribly!"))
		M.emote(pick("scream","cry","choke","gasp"))
		M.Stun(2 SECONDS, FALSE)
	if(prob(8))
		to_chat(M, SPAN_DANGER("Why!? WHY!?"))
	if(prob(8))
		to_chat(M, SPAN_DANGER("ARGHHHH!"))
	if(prob(2 * volume))
		to_chat(M, SPAN_USERDANGER("<b>OH GOD OH GOD PLEASE NO!!</b>"))
		if(M.on_fire)
			M.adjust_fire_stacks(20)
		if(prob(50))
			to_chat(M, SPAN_USERDANGER("IT BURNS!!!!"))
			M.visible_message(SPAN_DANGER("[M] is consumed in flames!"))
			M.dust()
			return
	return ..() | update_flags

/datum/reagent/consumable/ethanol/gfs
	name = "GFS"
	id = "gfs"
	description = "Gin, fernet, shrub. Simple, sour, and sweet."
	color = "#7e0243"
	alcohol_perc = 0.25
	drink_icon = "gfs_glass"
	drink_name = "Glass of GFS"
	drink_desc = "Gin, fernet, shrub. Simple, sour, and sweet."
	taste_description = "sweetness tempered by earthy beets"
	yuck_description = "sticky grit in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/shrub_julep
	name = "Shrub Julep"
	id = "shrub_julep"
	description = "A bit spicy. Incredibly refreshing."
	color = "#7e0243"
	alcohol_perc = 0.15
	drink_icon = "shrub_julep_glass"
	drink_name = "Glass of Shrub Julep"
	drink_desc = "A bit spicy. Incredibly refreshing."
	taste_description = "chilly mint and earthy beets"
	yuck_description = "sticky grit in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

// ROBOT ALCOHOL PAST THIS POINT
// WOOO!

/datum/reagent/consumable/ethanol/synthanol
	name = "Synthanol"
	id = "synthanol"
	description = "A runny liquid with conductive capacities. Its effects on synthetics are similar to those of alcohol on organics."
	color = "#1BB1FF"
	process_flags = ORGANIC | SYNTHETIC
	alcohol_perc = 0.5
	drink_icon = "synthanolglass"
	drink_name = "Glass of Synthanol"
	drink_desc = "The equivalent of alcohol for synthetic crewmembers. They'd find it awful if they had tastebuds too."
	taste_description = "dulling processors"
	yuck_description = "motor oil"
	taste_flag = SYNTHETIC

/datum/reagent/consumable/ethanol/synthanol/on_mob_life(mob/living/M)
	metabolization_rate = REAGENTS_METABOLISM
	if(M.dna.species.reagent_tag & PROCESS_SYN)
		return ..()
	metabolization_rate += 3.6 // gets removed from organics very fast
	if(prob(25))
		metabolization_rate += 15
		M.fakevomit()
	return ..()

/datum/reagent/consumable/ethanol/synthanol/reaction_mob(mob/living/M, method=REAGENT_TOUCH, volume)
	if(M.dna.species.reagent_tag & PROCESS_SYN)
		return
	if(method == REAGENT_INGEST)
		to_chat(M, SPAN_DANGER(pick("That was awful!", "Yuck!")))

/datum/reagent/consumable/ethanol/synthanol/robottears
	name = "Robot Tears"
	id = "robottears"
	description = "An oily substance that an IPC could technically consider a 'drink'."
	color = "#363636"
	alcohol_perc = 0.25
	drink_icon = "robottearsglass"
	drink_name = "Glass of Robot Tears"
	drink_desc = "No robots were hurt in the making of this drink."
	taste_description = "existential angst"
	yuck_description = "fizzy motor oil"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/trinary
	name = "Trinary"
	id = "trinary"
	description = "A fruit drink meant only for synthetics, however that works."
	color = "#adb21f"
	alcohol_perc = 0.2
	drink_icon = "trinaryglass"
	drink_name = "Glass of Trinary"
	drink_desc = "Colorful drink made for synthetic crewmembers. It doesn't seem like it would taste well."
	taste_description = "modem static"
	yuck_description = "orange nail polish remover"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/servo
	name = "Servo"
	id = "servo"
	description = "A drink containing some organic ingredients, but meant only for synthetics."
	color = "#220c0c"
	alcohol_perc = 0.25
	drink_icon = "servoglass"
	drink_name = "Glass of Servo"
	drink_desc = "Chocolate - based drink made for IPCs. Not sure if anyone's actually tried out the recipe."
	taste_description = "motor oil and fine grit"
	yuck_description = "chocolate-coated colon failure"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/uplink
	name = "Uplink"
	id = "uplink"
	description = "A potent mix of alcohol and synthanol. Will only work on synthetics."
	color = "#e7ae04"
	alcohol_perc = 0.15
	drink_icon = "uplinkglass"
	drink_name = "Glass of Uplink"
	drink_desc = "An exquisite mix of the finest liquoirs and synthanol. Meant only for synthetics."
	taste_description = "a GUI in visual basic"
	yuck_description = "liquid coolant and regret"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/synthnsoda
	name = "Synth 'n Soda"
	id = "synthnsoda"
	description = "The classic drink adjusted for a robot's tastes."
	color = "#3d2a29"
	alcohol_perc = 0.25
	drink_icon = "synthnsodaglass"
	drink_name = "Glass of Synth 'n Soda"
	drink_desc = "Classic drink altered to fit the tastes of a robot. Bad idea to drink if you're made of carbon."
	taste_description = "a shiver through your stack"
	yuck_description = "fizzy motor oil"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/synthignon
	name = "Synthignon"
	id = "synthignon"
	description = "Someone mixed wine and alcohol for robots. Hope you're proud of yourself."
	color = "#7104a8"
	alcohol_perc = 0.25
	drink_icon = "synthignonglass"
	drink_name = "Glass of Synthignon"
	drink_desc = "Someone mixed good wine and robot booze. Romantic, but atrocious."
	taste_description = "smoothly coated joints"
	yuck_description = "diluted motor oil"

/datum/reagent/consumable/ethanol/synthanol/gear_grinder
	name = "Gear Grinder"
	id = "gear_grinder"
	description = "A gritty mixture that looks even worse for organics than it is for robots."
	color = "#524745"
	alcohol_perc = 0.25
	drink_icon = "gear_grinder_glass"
	drink_name = "Glass of Gear Grinder"
	drink_desc = "A gritty mixture that looks even worse for organics than it is for robots."
	taste_description = "grit halting your gears and clogging your servos"
	yuck_description = "vinegar and regret"
	COOLDOWN_DECLARE(drink_message_cooldown)
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/synthanol/gear_grinder/on_mob_life(mob/living/M)
	if(!(M.dna.species.reagent_tag & PROCESS_SYN))
		return ..()
	M.SetSlowed(8, 2)
	if(COOLDOWN_FINISHED(src, drink_message_cooldown))
		to_chat(M, "Your joints struggle to move.")
		COOLDOWN_START(src, drink_message_cooldown, 10 SECONDS)
	return ..()

/datum/reagent/consumable/ethanol/synthanol/runtime
	name = "Runtime"
	id = "runtime"
	description = "That color doesn't look right..."
	color = "#ac0649"
	alcohol_perc = 0.3
	dizzy_adj = 10 SECONDS
	drink_icon = "runtime_glass"
	drink_name = "Glass of Runtime"
	drink_desc = "Looks like there was some kind of error while mixing this drink."
	taste_description = "something only half-describable"
	yuck_description = "sickly sweetness"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/runtime/on_mob_life(mob/living/M)
	if((M.dna.species.reagent_tag & PROCESS_SYN) && prob(20))
		M.Hallucinate(10 SECONDS)
	return ..()

/datum/reagent/consumable/ethanol/synthanol/stack_trace
	name = "Stack Trace"
	id = "stack_trace"
	description = "A glistering green beverage."
	color = "#2ed92e"
	alcohol_perc = 0.2
	drink_icon = "stack_trace_glass"
	drink_name = "Glass of Stack Trace"
	drink_desc = "A glistering green beverage, best of both its components."
	taste_description = "sweet, sweet progress"
	yuck_description = "sickly sweetness"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/synthanol/csv
	name = "CSV"
	id = "csv"
	description = "Cognac, synthanol, vodka."
	color = "#f5303c"
	alcohol_perc = 0.3
	drink_icon = "csv_glass"
	drink_name = "Glass of CSV"
	drink_desc = "Cognac, synthanol, vodka. Sadly, the comma can't separate the literal fluids."
	taste_description = "late-night spreadsheets"
	yuck_description = "a cocktail scraped off the floor of the finest machine shop"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/hard_reset
	name = "Hard Reset"
	id = "hard_reset"
	description = "This looks like it'll set your systems right."
	color = "#1b1c20"
	dizzy_adj = 2 SECONDS
	drink_icon = "hard_reset_glass"
	drink_name = "Glass of Hard Reset"
	drink_desc = "Have you tried unplugging it and plugging it back in?"
	taste_description = "a full stop"
	yuck_description = "undiluted emetic"
	COOLDOWN_DECLARE(reboot_cooldown)
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/synthanol/hard_reset/on_mob_life(mob/living/M)
	if(!(M.dna.species.reagent_tag & PROCESS_SYN))
		return ..()
	for(var/obj/effect/decal/cleanable/C in M)
		qdel(C)
	M.clean_blood()
	SEND_SIGNAL(src, COMSIG_COMPONENT_CLEAN_ACT)
	var/mob/living/carbon/Mc = M
	if(istype(Mc))
		Mc.wetlevel = 0
	M.germ_level -= min(volume * 30, M.germ_level)
	if(COOLDOWN_FINISHED(src, reboot_cooldown) && prob(10))
		to_chat(M, SPAN_NOTICE("Your systems prepare for a reboot."))
		M.Paralyse(5 SECONDS)
		M.Drowsy(20 SECONDS)
		metabolization_rate += 4.6 // get rid of it faster after rebooting
		COOLDOWN_START(src, reboot_cooldown, 5 MINUTES)
	if(prob(50))
		M.AdjustConfused(-10 SECONDS)
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R == src)
			M.reagents.remove_reagent(R.id, 2, safety = TRUE)
			continue
		if(R.id == "ultralube" || R.id == "lube")
			// Flushes lube and ultra-lube even faster than other chems
			M.reagents.remove_reagent(R.id, 10, safety = TRUE)
		else
			M.reagents.remove_reagent(R.id, 4, safety = TRUE)
	return ..()

/datum/reagent/consumable/ethanol/synthanol/overclock_somewhere
	name = "It's Overclock Somewhere"
	id = "overclock_somewhere"
	description = "A premium mix of premium lubricants for robots."
	color = "#107bd6"
	shock_reduction = 20
	dizzy_adj = 30 SECONDS
	drink_icon = "overclock_somewhere_glass"
	drink_name = "Glass of It's Overclock Somewhere"
	drink_desc = "Break things fast."
	taste_description = "greased lightning"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/synthanol/overclock_somewhere/on_mob_life(mob/living/M)
	if(!(M.dna.species.reagent_tag & PROCESS_SYN))
		return ..()
	M.reagents.add_reagent("ultralube", 0.2)
	M.Confused(2 SECONDS)
	return ..()

/datum/reagent/consumable/ethanol/synthanol/bluescreen
	name = "Bluescreen"
	id = "bluescreen"
	description = "A great way to give any robot synthanol poisoning."
	color = "#0000ff"
	alcohol_perc = 0.7
	dizzy_adj = 20 SECONDS
	drink_icon = "bluescreen_glass"
	drink_name = "Glass of Bluescreen"
	drink_desc = "You can't tell whether the scrolling messages are a good thing or a bad thing."
	taste_description = "segmentation fault"
	COOLDOWN_DECLARE(monitor_change_cooldown)
	COOLDOWN_DECLARE(drink_drowsiness_cooldown)
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/synthanol/bluescreen/on_mob_life(mob/living/M)
	if(!(M.dna.species.reagent_tag & PROCESS_SYN))
		return ..()
	if(prob(20) && COOLDOWN_FINISHED(src, monitor_change_cooldown))
		COOLDOWN_START(src, monitor_change_cooldown, 1 MINUTES)
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/head/head_organ = M.get_organ("head")
		var/datum/robolimb/robohead = GLOB.all_robolimbs[head_organ.model]
		if(head_organ && robohead.is_monitor)
			H.change_hair("Blue IPC Screen", 1)
			var/bluescreen_message = pick("Stack underflow.", "Null pointer exception.", "Syntax error.", "500 Internal Server Error.", "Segmentation fault.", "Runtime exception.", "418 I'm a teapot.", "Could not open [M]: No such file or directory.", "fatal: not a git repository (or any of the parent directories): .git", "Display error: No signal.")
			to_chat(M, SPAN_WARNING("[bluescreen_message]"))
		if(prob(50) && COOLDOWN_FINISHED(src, drink_drowsiness_cooldown))
			M.EyeBlurry(10 SECONDS)
			M.Drowsy(5 SECONDS)
			COOLDOWN_START(src, drink_drowsiness_cooldown, 1 MINUTES)
	return ..()

/datum/reagent/consumable/ethanol/synthanol/burnout
	name = "Burnout"
	id = "burnout"
	description = "A fiery mixture for robots' enjoyment."
	color = "#1bb1ff"
	alcohol_perc = 0.3
	drink_icon = "burnout_glass"
	drink_name = "Glass of Burnout"
	drink_desc = "Perfect, if you want a drink that really burns."
	taste_description = "white-hot metal"
	yuck_description = "a new hole in your stomach"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/synthanol/burnout/on_mob_life(mob/living/M)
	if(!(M.dna.species.reagent_tag & PROCESS_SYN))
		return ..()
	var/update_flags = STATUS_UPDATE_NONE
	M.bodytemperature += 8
	if(prob(5))
		update_flags |= M.adjustFireLoss(5, FALSE)
		var/burn_message = pick("Your wires singe!", "Your fans are working overtime!", "It burns...!")
		to_chat(M, SPAN_USERDANGER("[burn_message]"))
	return ..() | update_flags

/datum/reagent/consumable/ethanol/synthanol/dryer_martini
	name = "Dryer Martini"
	id = "dryer_martini"
	description = "In general, you want the martini to taste dry, not dry up."
	color = "#3c5e8b"
	dizzy_adj = 14 SECONDS
	drink_icon = "dryer_martini_glass"
	drink_name = "Glass of Dryer Martini"
	drink_desc = "No matter how much you fill it, only a short paste remains in the bottom of the glass."
	taste_description = "synthanolic paste"
	yuck_description = "dried thermal paste"
	COOLDOWN_DECLARE(drink_message_cooldown)
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/synthanol/dryer_martini/on_mob_life(mob/living/M)
	if(!(M.dna.species.reagent_tag & PROCESS_SYN))
		return ..()
	if(prob(30))
		var/mob/living/carbon/Mc = M
		if(istype(Mc) && Mc.wetlevel > 0)
			Mc.wetlevel -= 1
			if(COOLDOWN_FINISHED(src, drink_message_cooldown))
				to_chat(M, "The martini dries your peripherals somewhat.")
				COOLDOWN_START(src, drink_message_cooldown, 5 SECONDS)
	return ..()

/datum/reagent/consumable/ethanol/fruit_wine
	name = "Fruit Wine"
	id = "fruit_wine"
	description = "A wine made from grown plants."
	color = "#FFFFFF"
	alcohol_perc = 0.35
	taste_description = "bad coding"
	yuck_description = "stickiness in your tubes"
	var/list/names = list("null fruit" = 1) //Names of the fruits used. Associative list where name is key, value is the percentage of that fruit.
	var/list/tastes = list("bad coding" = 1) //List of tastes. See above.

/datum/reagent/consumable/ethanol/fruit_wine/on_new(list/data)
	names = data["names"]
	tastes = data["tastes"]
	alcohol_perc = data["alcohol_perc"]
	color = data["color"]
	generate_data_info(data)

/datum/reagent/consumable/ethanol/fruit_wine/on_merge(list/data, amount)
	var/diff = (amount/volume)
	if(diff < 1)
		color = BlendRGB(color, data["color"], diff/2) //The percentage difference over two, so that they take average if equal.
	else
		color = BlendRGB(color, data["color"], (1/diff)/2) //Adjust so it's always blending properly.
	var/oldvolume = volume-amount

	var/list/cachednames = data["names"]
	for(var/name in names | cachednames)
		names[name] = ((names[name] * oldvolume) + (cachednames[name] * amount)) / volume

	var/list/cachedtastes = data["tastes"]
	for(var/taste in tastes | cachedtastes)
		tastes[taste] = ((tastes[taste] * oldvolume) + (cachedtastes[taste] * amount)) / volume

	alcohol_perc *= oldvolume
	var/newzepwr = data["alcohol_perc"] * amount
	alcohol_perc += newzepwr
	alcohol_perc /= volume //Blending alcohol percentage to volume.
	generate_data_info(data)

#define MIN_WINE_PERCENT 0.15 //Percentages measured between 0 and 1.

/datum/reagent/consumable/ethanol/fruit_wine/proc/generate_data_info(list/data)
	var/list/primary_tastes = list()
	var/list/secondary_tastes = list()
	drink_name = "glass of [name]"
	drink_desc = description
	for(var/taste in tastes)
		switch(tastes[taste])
			if(MIN_WINE_PERCENT*2 to INFINITY)
				primary_tastes += taste
			if(MIN_WINE_PERCENT to MIN_WINE_PERCENT*2)
				secondary_tastes += taste

	var/minimum_name_percent = 0.35
	name = ""
	var/list/names_in_order = sortTim(names, GLOBAL_PROC_REF(cmp_numeric_dsc), TRUE)
	var/named = FALSE
	for(var/fruit_name in names)
		if(names[fruit_name] >= minimum_name_percent)
			name += "[fruit_name] "
			named = TRUE
	if(named)
		name += "wine"
	else
		name = "mixed [names_in_order[1]] wine"

	var/alcohol_description
	switch(alcohol_perc)
		if(1.2 to INFINITY)
			alcohol_description = "suicidally strong"
		if(0.9 to 1.2)
			alcohol_description = "rather strong"
		if(0.7 to 0.9)
			alcohol_description = "strong"
		if(0.4 to 0.7)
			alcohol_description = "rich"
		if(0.2 to 0.4)
			alcohol_description = "mild"
		if(0 to 0.2)
			alcohol_description = "sweet"
		else
			alcohol_description = "watery" //How the hell did you get negative boozepwr?

	var/list/fruits = list()
	if(length(names_in_order) <= 3)
		fruits = names_in_order
	else
		for(var/i in 1 to 3)
			fruits += names_in_order[i]
		fruits += "other plants"
	var/fruit_list = english_list(fruits)
	description = "A [alcohol_description] wine brewed from [fruit_list]."

	var/flavor = ""
	if(!length(primary_tastes))
		primary_tastes = list("[alcohol_description] alcohol")
	flavor += english_list(primary_tastes)
	if(length(secondary_tastes))
		flavor += ", with a hint of "
		flavor += english_list(secondary_tastes)
	taste_description = flavor
	if(holder.my_atom)
		holder.my_atom.on_reagent_change()

#undef MIN_WINE_PERCENT

/// An EXTREMELY powerful drink. Smashed in seconds, dead in minutes.
/datum/reagent/consumable/ethanol/bacchus_blessing
	name = "Bacchus' Blessing"
	id = "bacchus_blessing"
	description = "ERR://300A%#/: cannot resolve molecular composition. Latent bluespace energies detected."
	color = rgb(51, 19, 3) //Sickly brown
	process_flags = ORGANIC | SYNTHETIC // No one will escape...
	dizzy_adj = 42 SECONDS
	alcohol_perc = 3 // I warned you.
	drink_icon = "bacchusblessing"
	drink_name = "Bacchus' Blessing"
	drink_desc = "You didn't think it was possible for a liquid to be so utterly revolting. Are you sure about this...?"
	taste_description = "a wall of bricks"
	yuck_description = "a wall of bricks"

/datum/reagent/consumable/ethanol/fernet
	name = "Fernet"
	id = "fernet"
	description = "An incredibly bitter herbal liqueur used as a digestif."
	color = "#1B2E24" // rgb: 27, 46, 36
	alcohol_perc = 0.5
	drink_icon = "fernetpuro"
	drink_name = "glass of pure fernet"
	drink_desc = "Why are you drinking this pure?"
	taste_description = "utter bitterness"
	yuck_description = "grit in your tubes"
	var/remove_nutrition = 2

/datum/reagent/consumable/ethanol/fernet/on_mob_life(mob/living/M)
	var/update_flags = STATUS_UPDATE_NONE
	if(!M.nutrition)
		if(prob(66.66))
			to_chat(M, SPAN_WARNING("You feel hungry..."))
		else if(prob(50))
			update_flags |= M.adjustToxLoss(1, FALSE)
			to_chat(M, SPAN_WARNING("Your stomach grumbles painfully!"))
	else
		if(prob(60))
			M.adjust_nutrition(-remove_nutrition)
			M.overeatduration = 0
	return ..() | update_flags

/datum/reagent/consumable/ethanol/fernet/fernet_cola
	name = "Fernet Cola"
	id = "fernet_cola"
	description = "A very popular and bittersweet digestif, ideal after a heavy meal. Best served on a sawed-off cola bottle as per tradition."
	color = "#390600" // rgb: 57, 6, 0
	alcohol_perc = 0.2
	drink_icon = "fernetcola"
	drink_name = "glass of fernet cola"
	drink_desc = "A sawed-off cola bottle filled with Fernet Cola. You can hear cuarteto music coming from the inside."
	taste_description = "low class heaven"
	yuck_description = "sticky grit in your tubes"
	remove_nutrition = 1
	goal_difficulty = REAGENT_GOAL_EXCESSIVE

/datum/reagent/consumable/ethanol/gimlet
	name = "Gimlet"
	id = "gimlet"
	description = "A sharp cocktail dating back to the 19th century. Gin and lime, nothing else."
	color = "#DEF8AB" // rgb (222, 248, 171)
	alcohol_perc = 0.2
	drink_icon = "gimlet"
	drink_name = "Gimlet"
	drink_desc = "There are debates on whether this drink should be half gin and half lime, or three parts gin and one part lime. All you know is, it's alcohol."
	taste_description = "sharpness"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/sidecar
	name = "Sidecar"
	id = "sidecar"
	description = "A citrus cocktail of cognac, lemon and triple sec."
	color = "#D7A61E" // rgb (215, 166, 30)
	alcohol_perc = 0.4
	drink_icon = "sidecar"
	drink_name = "Sidecar"
	drink_desc = "You can smell the citrus from here!"
	taste_description = "smooth cognac and tart citrus"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/whiskey_sour
	name = "Whiskey Sour"
	id = "whiskeysour"
	description = "A tantalizing mixture of whiskey, sugar, lemon juice... and egg whites?"
	color = "#efac14"
	alcohol_perc = 0.6
	drink_icon = "whiskeysour"
	drink_name = "Whiskey Sour"
	drink_desc = "Lemon and whiskey, with a cute foamy head!"
	taste_description = "warm whiskey and sweetness"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/mint_julep
	name = "Mint Julep"
	id = "mintjulep"
	description = "A refreshing, cold mix of whiskey and mint. Perfect for summer!"
	color = "#EAE2C8" // rgb (243, 226, 200)
	alcohol_perc = 0.4
	drink_icon = "mintjulep"
	drink_name = "Mint Julep"
	drink_desc = "A dainty glass of whiskey and mint on the rocks. Perfect for summer!"
	taste_description = "sweet and cooling mint"
	yuck_description = "cold grit in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/pina_colada
	name = "Pina Colada"
	id = "pinacolada"
	description = "Tropical deliciousness."
	color = "#F9D17D" // rgb (249, 209, 125)
	alcohol_perc = 0.4
	drink_icon = "pinacolada"
	drink_name = "Pina Colada"
	drink_desc = "After taking a sip, you feel contractually obligated to start singing a certain song of the same name."
	taste_description = "tart and tropical pineapple"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/bilkshake
	name = "Bilkshake"
	id = "bilkshake"
	description = "An upsetting treat that combines beer and milk."
	color = "#7B5835" // rgb: (123, 88, 53)
	nutriment_factor = 2 * REAGENTS_METABOLISM
	alcohol_perc = 0.1
	drink_icon = "bilkshake"
	drink_name = "Bilkshake"
	drink_desc = "Your mind bubbles and oozes as it tries to comprehend what it's seeing. What the HELL is this?"
	taste_description = "bilk, cream, and cold tears"
	yuck_description = "cold stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/stout
	name = "Stout"
	id = "stout"
	description = "A pitch black beer, high in iron content"
	color = "#111111"
	alcohol_perc = 0.4
	drink_icon = "stoutglass"
	drink_name = "Stout"
	drink_desc = "A pitch black beer from Ireland, high in iron content."
	yuck_description = "magnetic grit in your tubes"
	taste_description = "the luck of the Irish"

/datum/reagent/consumable/ethanol/stout/on_mob_life(mob/living/M) // Replenishes blood, seeing as there's iron in it
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		if(!(NO_BLOOD in H.dna.species.species_traits) && (H.blood_volume < BLOOD_VOLUME_NORMAL))
			H.blood_volume += 0.4
	return ..()

// MARK: Species drinks
/datum/reagent/consumable/ethanol/acid_dreams
	name = "Acid Dreams"
	id = "aciddreams"
	description = "Cooked up in a single night by a bored Grey chemist killing time while waiting for a long synthesis to complete, this drink has become the stuff of legands across Mauna-b."
	color = "#B7FF6A" // rgb: 183, 255, 106
	alcohol_perc = 0.7
	drink_icon = "aciddreams"
	drink_name = "Acid Dreams"
	drink_desc = "Cooked up in a single night by a bored Grey chemist killing time while waiting for a long synthesis to complete, this drink has become the stuff of legands across Mauna-b."
	taste_description = "acid"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/acid_dreams/on_mob_add(mob/living/M)
	if(isgrey(M))
		to_chat(M, SPAN_NOTICE("Your mind expands and your eyes see the world for what it really is."))
		M.Druggy(12 SECONDS)
		ADD_TRAIT(M, TRAIT_NIGHT_VISION, id) // Powerful? Sure. But everyone knows you're there. Also you've got a druggy filter over your eyes.
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, PROC_REF(on_species_change))
	return ..()

/datum/reagent/consumable/ethanol/acid_dreams/on_mob_life(mob/living/M)
	if(!isgrey(M))
		return ..()

	// Your galaxy brain is now so big that you cannot contain all of your toughts, when they leak out people can smell your location!
	// Everyone that smells your powerful thoughts knows exactly who you are, but their thoughts are too dim for you to isolate. You only know that between one and INFINITY people are there.
	M.Druggy(4 SECONDS)
	if(prob(36))
		var/list/mob/living/target_list = list()
		for(var/mob/living/L in orange(14, M))
			if(L.stat == DEAD || !L.client)
				continue
			target_list += L
		if(length(target_list))
			for(var/mob/living/target in target_list)
				to_chat(target, SPAN_WARNING("You feel that [M.name] is somewhere near."))
			to_chat(M, pick(
				SPAN_WARNING("The scent of your brainwaves intermingles with another!"),
				SPAN_WARNING("Your synapses accidentally call out your name!"),
				SPAN_WARNING("Your mind bumps into someone!"),
				SPAN_WARNING("The eyes of other minds are staring at you from across the noosphere!"))
			)
	return ..()

/datum/reagent/consumable/ethanol/acid_dreams/on_mob_delete(mob/living/M)
	if(isgrey(M))
		to_chat(M, SPAN_WARNING("Your mind shrinks down to its usual size and the world hides its secrets from you!"))
		REMOVE_TRAIT(M, TRAIT_NIGHT_VISION, id)
		M.Druggy(0 SECONDS)
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/acid_dreams/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(!isgrey(M))
		REMOVE_TRAIT(M, TRAIT_NIGHT_VISION, id)
		M.Druggy(0 SECONDS)
	else
		to_chat(M, SPAN_NOTICE("Your mind expands and your eyes see the world for what it really is."))
		M.Druggy(12 SECONDS)
		ADD_TRAIT(M, TRAIT_NIGHT_VISION, id)

/datum/reagent/consumable/ethanol/ahdomai_eclipse
	name = "Ahdomai's Eclipse"
	id = "ahdomaieclipse"
	description = "You see a fierce blizzard endlessly blowing inside this drink."
	color = "#DAE0E6" // rgb: 218, 224, 230
	alcohol_perc = 0.1
	drink_icon = "ahdomaieclipse"
	drink_name = "Ahdomai's Eclipse"
	drink_desc = "A blizzard in a glass, however that works. Even the most distant of Tajaran will feel a strong connection to their homeworld through this drink."
	taste_description = "ice"
	yuck_description = "falling CPU temperature"
	var/min_achievable_temp = 250
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/ahdomai_eclipse/on_mob_add(mob/living/M)
	if(istajaran(M))
		ADD_TRAIT(M, TRAIT_RESISTCOLD, id)
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, PROC_REF(on_species_change))
	return ..()

/datum/reagent/consumable/ethanol/ahdomai_eclipse/on_mob_life(mob/living/M)
	if(!istajaran(M))
		return ..()

	if(M.bodytemperature > min_achievable_temp)
		M.bodytemperature = max(min_achievable_temp, M.bodytemperature - (80 * TEMPERATURE_DAMAGE_COEFFICIENT))
	// Don't spam the chat too much.
	if(prob(36) && M.getFireLoss())
		to_chat(M, SPAN_NOTICE("The icy energies within you soothe your burns."))
	var/update_flags = STATUS_UPDATE_NONE
	var/mob/living/carbon/human/H = M
	update_flags |= H.adjustFireLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/ethanol/ahdomai_eclipse/on_mob_delete(mob/living/M)
	if(istajaran(M))
		REMOVE_TRAIT(M, TRAIT_RESISTCOLD, id)
		to_chat(M, SPAN_WARNING("The raging blizzard within you subsides."))
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/ahdomai_eclipse/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(!istajaran(M))
		REMOVE_TRAIT(M, TRAIT_RESISTCOLD, id)
	else
		ADD_TRAIT(M, TRAIT_RESISTCOLD, id)

/datum/reagent/consumable/ethanol/beach_feast
	name = "Feast by the Beach"
	id = "beachfeast"
	description = "A classic Unathi drink. You can spot sand sediment at the bottom of the glass. The drink is hot as hell and more."
	color = "#E8E800" // rgb: 232, 232, 0
	alcohol_perc = 0.2
	drink_icon = "beachfeast"
	drink_name = "Feast by the Beach"
	drink_desc = "A classic Unathi drink. You can spot sand sediment at the bottom of the glass. The drink is hot as hell and more."
	taste_description = "sand"
	yuck_description = "sticky grit in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL
	var/max_achievable_temp = 360
	var/burn_modifier = 0.1 // 10 %.

/datum/reagent/consumable/ethanol/beach_feast/on_mob_add(mob/living/M)
	if(isunathi(M))
		ADD_TRAIT(M, TRAIT_RESISTHEAT, id)
		var/mob/living/carbon/human/H = M
		H.dna.species.burn_mod -= burn_modifier
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, PROC_REF(on_species_change))
	return ..()

/datum/reagent/consumable/ethanol/beach_feast/on_mob_life(mob/living/M)
	if(!isunathi(M))
		return ..()

	if(M.bodytemperature < max_achievable_temp)
		M.bodytemperature = min(max_achievable_temp, M.bodytemperature + (80 * TEMPERATURE_DAMAGE_COEFFICIENT))
	return ..()

/datum/reagent/consumable/ethanol/beach_feast/on_mob_delete(mob/living/M)
	if(isunathi(M))
		REMOVE_TRAIT(M, TRAIT_RESISTHEAT, id)
		var/mob/living/carbon/human/H = M
		H.dna.species.burn_mod += burn_modifier
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/beach_feast/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(!isunathi(M))
		// No need to change the burn modifier, it gets reset when species changes.
		REMOVE_TRAIT(M, TRAIT_RESISTHEAT, id)
	else
		ADD_TRAIT(M, TRAIT_RESISTHEAT, id)
		var/mob/living/carbon/human/H = M
		H.dna.species.burn_mod -= burn_modifier

/datum/reagent/consumable/ethanol/die_seife
	name = "Die Seife"
	id = "dieseife"
	description = "There is a piece of soap at the bottom of the glass and it is slowly melting."
	color = "#b3660d"
	overdose_threshold = 20
	allowed_overdose_process = TRUE
	alcohol_perc = 0.2
	drink_icon = "dieseife"
	drink_name = "Die Seife"
	drink_desc = "There is a piece of soap at the bottom of the glass and it is slowly melting."
	taste_description = "soap"
	yuck_description = "slime in your gears"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/die_seife/on_mob_life(mob/living/M)
	if(!isdrask(M))
		return ..()

	if(prob(50))
		M.visible_message(
			SPAN_NOTICE("A soapy liqid flows out of [M]'s pores, cleaning [M.p_them()]."),
			SPAN_NOTICE("Your skin emits a soapy liquid from its pores, cleaning you in the process."),
			SPAN_WARNING("A sickening oozing sound fills the air.")
		)
		M.clean_blood()
	return ..()

/datum/reagent/consumable/ethanol/die_seife/overdose_process(mob/living/M, severity)
	if(!isdrask(M))
		return ..()

	if(prob(5))
		M.visible_message(
			SPAN_WARNING("A huge surge of soapy liqid gushes out of [M]'s pores and pools on the floor!"),
			SPAN_NOTICE("Your skin emits a surge of soapy liquid from its pores, cleaning you and the surrounding floor in the process."),
			SPAN_WARNING("A vile gushing sound fills the air followed by the splattering of a thick liquid on the floor!")
		)
		new /obj/effect/particle_effect/foam(M.loc)
	return list(0)

/datum/reagent/consumable/ethanol/diona_smash
	name = "Diona Smash"
	id = "dionasmash"
	description = "Fake Diona is floating carelessly in the middle of this drink."
	color = "#00531D" // rgb: 0, 83, 29
	alcohol_perc = 0.7
	drink_icon = "dionasmash"
	drink_name = "Diona Smash"
	drink_desc = "Fake Diona is floating carelessly in the middle of this drink."
	taste_description = "the crunch"
	yuck_description = "denting in your tubes"
	nutriment_factor = 2 * REAGENTS_METABOLISM
	goal_difficulty = REAGENT_GOAL_NORMAL
	var/damage_mod = 4

/datum/reagent/consumable/ethanol/diona_smash/on_mob_add(mob/living/M)
	if(iskidan(M))
		to_chat(M, SPAN_NOTICE("Delicious! You feel a surge of energy in your muscles, you feel like you can smash anything!"))
		var/mob/living/carbon/human/H = M
		H.physiology.melee_bonus += damage_mod
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, PROC_REF(on_species_change))
	return ..()

/datum/reagent/consumable/ethanol/diona_smash/on_mob_delete(mob/living/M)
	if(iskidan(M))
		to_chat(M, SPAN_WARNING("You no longer have the energy to smash!"))
		var/mob/living/carbon/human/H = M
		H.physiology.melee_bonus -= damage_mod
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/diona_smash/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(iskidan(M))
		var/mob/living/carbon/human/H = M
		H.physiology.melee_bonus += damage_mod
		to_chat(M, SPAN_NOTICE("You feel a surge of energy in your muscles, you feel like you can smash anything!"))
	// No need to change the damage modifier when turning into a non-Kidan, it gets reset when species changes.

/datum/reagent/consumable/ethanol/durkehiet
	name = "Durkehiet"
	id = "durkehiet"
	description = "A traditional sweet spirit from Kelune dating back to the Vulpkanin's pre-spaceflight era. Even though it was originally concocted as a traditional medicine, it was (and still is) enjoyed recreationally as well."
	color = "#9c0b0c"
	alcohol_perc = 0.2
	drink_icon = "durkehiet"
	drink_name = "durkehiet"
	drink_desc = "A traditional sweet spirit from Kelune dating back to the Vulpkanin's pre-spaceflight era. Even though it was originally concocted as a traditional medicine, it was (and still is) enjoyed recreationally as well."
	taste_description = "citrusy sweetness, with faint numbing bitter notes"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/durkehiet/reaction_mob(mob/living/M, method = REAGENT_INGEST, volume)
	if(isvulpkanin(M))
		to_chat(M, SPAN_NOTICE("You feel healthy and invigorated."))
	return ..()

/datum/reagent/consumable/ethanol/durkehiet/on_mob_life(mob/living/M)
	if(!isvulpkanin(M))
		return ..()

	var/mob/living/carbon/human/H = M
	var/update_flags = STATUS_UPDATE_NONE
	M.reagents.add_reagent("spaceacillin", 0.4)
	update_flags |= H.adjustToxLoss(-3 * REAGENTS_EFFECT_MULTIPLIER)
	return ..() | update_flags

/datum/reagent/consumable/ethanol/islay_whiskey
	name = "Islay Whiskey"
	id = "islaywhiskey"
	description = "Named in honor of one of the most gritty and earth smelling types of Whiskey of Earth, this drink is a treat for any Diona."
	color = "#461300" // rgb: 70, 19, 0
	alcohol_perc = 0.2
	drink_icon = "islaywhiskey"
	drink_name = "Islay Whiskey"
	drink_desc = "Named in honor of one of the most gritty and earth smelling types of Whiskey of Earth, this drink is a treat for any Diona."
	taste_description = "soil"
	yuck_description = "grit in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/islay_whiskey/on_mob_life(mob/living/M)
	if(!isdiona(M))
		return ..()

	var/mob/living/carbon/human/H = M
	var/turf/T = get_turf(H)
	var/light_amount = min(1, T.get_lumcount()) - 0.5
	if(light_amount > 0.2 && !H.suiciding)
		H.adjustBruteLoss(-1 * REAGENTS_EFFECT_MULTIPLIER)
		H.adjustToxLoss(-1 * REAGENTS_EFFECT_MULTIPLIER)
		H.adjustOxyLoss(-1 * REAGENTS_EFFECT_MULTIPLIER)
	return ..()

/datum/reagent/consumable/ethanol/jungle_vox
	name = "Jungle Vox"
	id = "junglevox"
	description = "Classy drink in a glass vox head with a bit of liquid nitrogen added on. Perfect for purging dust from a Vox's system."
	color = "#1ED1CE" // rgb: 30, 209, 206
	alcohol_perc = 0.2
	drink_icon = "junglevox"
	drink_name = "Jungle Vox"
	drink_desc = "Classy drink in a glass vox head with a bit of liquid nitrogen added on. Perfect for purging dust from a Vox's system."
	taste_description = "bubbles"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/jungle_vox/on_mob_add(mob/living/M)
	if(isvox(M))
		to_chat(M, SPAN_NOTICE("As the dust is filtered out of your lungs, it becomes much easier to breathe."))
		ADD_TRAIT(M, TRAIT_NOBREATH, id)
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, PROC_REF(on_species_change))
	return ..()

/datum/reagent/consumable/ethanol/jungle_vox/on_mob_life(mob/living/M)
	if(!isvox(M))
		return ..()

	var/update_flags = STATUS_UPDATE_NONE
	var/mob/living/carbon/human/H = M
	update_flags |= H.adjustToxLoss(-1 * REAGENTS_EFFECT_MULTIPLIER, FALSE) // Dust.
	update_flags |= H.adjustOxyLoss(-2 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	update_flags |= H.AdjustLoseBreath(-2 SECONDS * REAGENTS_EFFECT_MULTIPLIER, FALSE)
	return ..() | update_flags

/datum/reagent/consumable/ethanol/jungle_vox/on_mob_delete(mob/living/M)
	if(isvox(M))
		to_chat(M, SPAN_WARNING("Your lungs begin to feel dusty again..."))
		REMOVE_TRAIT(M, TRAIT_NOBREATH, id)
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/jungle_vox/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(!isvox(M))
		REMOVE_TRAIT(M, TRAIT_NOBREATH, id)
	else
		ADD_TRAIT(M, TRAIT_NOBREATH, id)
		to_chat(M, SPAN_NOTICE("As the dust is filtered out of your lungs, it becomes much easier to breathe."))

/datum/reagent/consumable/ethanol/slime_mold
	name = "Slime Mold"
	id = "slimemold"
	description = "You can swear that this jelly looks alive."
	color = "#C20458" // rgb: 194, 4, 88
	alcohol_perc = 0.2
	drink_icon = "slimemold"
	drink_name = "Slime Mold"
	drink_desc = "You can swear that this jelly looks alive."
	taste_description = "jelly"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/slime_mold/on_mob_life(mob/living/M)
	if(!isslimeperson(M))
		return ..()

	var/mob/living/carbon/human/H = M
	if(!(NO_BLOOD in H.dna.species.species_traits))
		if(H.blood_volume < BLOOD_VOLUME_NORMAL)
			if(prob(36))
				to_chat(M, SPAN_NOTICE("You feel a surge of invigoration flow through your veins!"))
			H.blood_volume += REAGENTS_METABOLISM
	return ..()

/datum/reagent/consumable/ethanol/sontse
	name = "Sontse"
	id = "sontse"
	description = "The Sun, in a glass! The radiant energies of this drink will empower any Nian that consumes it."
	color = "#DDB520" // rgb: 221, 181, 32
	overdose_threshold = 20
	allowed_overdose_process = TRUE
	alcohol_perc = 0.4
	drink_icon = "sontse"
	drink_name = "Sontse"
	drink_desc = "The Sun, in a glass! The radiant energies of this drink will empower any Nian that consumes it."
	taste_description = "warmth and brightness"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_HARD
	/// Exists purely because of changelings. I hate them.
	var/activated = FALSE

/datum/reagent/consumable/ethanol/sontse/on_mob_add(mob/living/M)
	if(ismoth(M))
		M.set_light(3, 4)
		M.visible_message(
			SPAN_NOTICE("[M] suddenly starts radiating a brillant light!"),
			SPAN_NOTICE("The Sun was within you all this time!")
		)
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, TYPE_PROC_REF(/datum/reagent/consumable/ethanol/sontse, on_species_change))

/datum/reagent/consumable/ethanol/sontse/on_mob_life(mob/living/M)
	if(!ismoth(M))
		return ..()

	if(prob(10))
		M.reagents.add_reagent("oculine", 1)
	return ..()

/datum/reagent/consumable/ethanol/sontse/on_mob_delete(mob/living/M)
	if(ismoth(M))
		M.set_light(0, null)
		M.visible_message(
			SPAN_WARNING("The radiant light of [M] fades away."),
			SPAN_WARNING("The Sun within you subsides.")
		)
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/sontse/overdose_process(mob/living/M, severity)
	if(!ismoth(M))
		return ..()

	var/update_flags = STATUS_UPDATE_NONE
	// The moth flew too close to the sun...
	if(prob(30))
		var/turf/T = M.loc
		playsound(T, 'sound/weapons/sear.ogg', 100, TRUE)
		new /obj/effect/dummy/lighting_obj(T, M.light_color, M.light_range + 3, M.light_power + 4, 2.6 DECISECONDS)
		bang(T, holder.my_atom, 5, TRUE, FALSE)
		update_flags |= M.adjustFireLoss(10 * REAGENTS_EFFECT_MULTIPLIER, FALSE)
		M.bodytemperature += rand(15, 30)
		M.visible_message(
			SPAN_DANGER("The radiant aura of [M] suddenly flares into a blinding flash!"),
			SPAN_USERDANGER("THE SUN BURNS YOU!"),
			SPAN_WARNING("You briefly feel a wave of warmth wash over you.")
		)
		if(M.mind)
			for(var/obj/structure/blob/B in hear(6, T))
				var/damage = round(30 / (get_dist(B, T) + 1))
				B.take_damage(damage, BURN, MELEE, FALSE)

	return list(0, update_flags)

/datum/reagent/consumable/ethanol/sontse/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(!ismoth(M))
		M.set_light(0, null)
	else
		M.set_light(3, 4)
		M.visible_message(
			SPAN_NOTICE("[M] suddenly starts radiating a brillant light!"),
			SPAN_NOTICE("The Sun was within you all this time!")
		)

/datum/reagent/consumable/ethanol/ultramatter
	name = "Ultramatter"
	id = "ultramatter"
	description = "In the triangle of fire, this is the apex of fuel. A sacred drink from Boron 5, it is used in cultural and religious events, and is regularly consumed by leadership of the Plasmamen as a show of status."
	color = "#38004B" // rgb: 56, 0, 75
	alcohol_perc = 0.7
	drink_icon = "ultramatter"
	drink_name = "Ultramatter"
	drink_desc = "In the triangle of fire, this is the apex of fuel. A sacred drink from Boron 5, it is used in cultural and religious events, and is regularly consumed by leadership of the Plasmamen as a show of status."
	taste_description = "fire"
	yuck_description = "subtle clicking"
	goal_difficulty = REAGENT_GOAL_HARD
	var/inflamed = FALSE

/datum/reagent/consumable/ethanol/ultramatter/on_mob_add(mob/living/M)
	if(isplasmaman(M))
		ADD_TRAIT(M, TRAIT_RESISTHEAT, id)
	RegisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE, PROC_REF(on_species_change))
	return ..()

/datum/reagent/consumable/ethanol/ultramatter/on_mob_life(mob/living/M)
	if(current_cycle <= 5)
		return ..()

	// Non plasmamen can be set on fire too. As a treat. :)
	M.adjust_fire_stacks(3)
	M.IgniteMob()
	if(!isplasmaman(M))
		return ..()

	var/mob/living/carbon/human/H = M
	var/obj/item/clothing/under/plasmaman/suit = H.w_uniform
	if(suit)
		suit.next_extinguish = world.time + 10 SECONDS
	if(!inflamed)
		M.visible_message(
			SPAN_DANGER("[M] expels a flaming substance and suddenly erupts into an inferno!"),
			SPAN_USERDANGER("You expell flaming substance and become bathed in fire!"),
			SPAN_DANGER("You hear spraying and fire igniting!")
		)
		inflamed = TRUE
	return ..()

/datum/reagent/consumable/ethanol/ultramatter/on_mob_delete(mob/living/M)
	if(isplasmaman(M))
		REMOVE_TRAIT(M, TRAIT_RESISTHEAT, id)
	M.ExtinguishMob()
	to_chat(M, SPAN_WARNING("The fires surrounding you are quenched!"))
	UnregisterSignal(M, COMSIG_AFTER_SPECIES_CHANGE)
	return ..()

/datum/reagent/consumable/ethanol/ultramatter/proc/on_species_change(mob/living/M)
	SIGNAL_HANDLER // COMSIG_AFTER_SPECIES_CHANGE
	if(!isplasmaman(M))
		REMOVE_TRAIT(M, TRAIT_RESISTHEAT, id)
	else
		ADD_TRAIT(M, TRAIT_RESISTHEAT, id)

// ----------- drinks from Hispania!

/datum/reagent/consumable/ethanol/mezcal /// By mazapan
	name = "Mezcal"
	id = "mezcal"
	description = "Tequila's older, more worldly cousin."
	color = "#bcdbcf"
	dizzy_adj = 3
	alcohol_perc = 0.6
	drink_icon = "mezcal_glass"
	drink_name = "Glass of Mezcal"
	drink_desc = "A crystal clear glass of 400 Conejos with a little worm inside."
	taste_description = "tasty worm"

/datum/reagent/consumable/ethanol/michelada
	name= "Michelada"
	id = "michelada"
	description = "Chili beer with lime."
	color = "#b47b31"
	alcohol_perc = 0.2
	drink_icon = "michelada"
	drink_name = "Glass of Michelada"
	drink_desc = "Spicy beer served in a salt-rimmed glass."
	taste_description = "hot pepper and lime"
	yuck_description = "acidic assembly fluid"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/vampiro
	name= "Vampiro"
	id = "vampiro"
	description = "Tequila prepared with tomato juice for a blood-red look."
	color = "#E6502F"
	alcohol_perc = 0.2
	drink_icon = "vampiro"
	drink_name = "Glass of Vampiro"
	drink_desc = "Tequila prepared with tomato juice for a blood-red look."
	taste_description ="old Mexican spices"
	yuck_description = "acidic assembly fluid"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/acapulco_de_noche
	name= "Acapulco de Noche"
	id = "acapulco_de_noche"
	description = "A flamboyant cocktail perfect for the beach."
	color = "#F4D65E"
	alcohol_perc = 0.3
	drink_icon = "acapulco_de_noche"
	drink_name = "Glass of Acapulco de Noche"
	drink_desc = "A flamboyant cocktail that smells like medicine."
	taste_description ="a citric dance"
	yuck_description = "acidic stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_EASY

/datum/reagent/consumable/ethanol/matadora_beer
	name= "Matadora beer"
	id = "matadora_beer"
	description = "A mix of beer and everything that was in the fridge."
	color = "#db002b"
	nutriment_factor = 3 * REAGENTS_METABOLISM
	alcohol_perc = 0.3
	drink_icon = "matadora_beer"
	drink_name = "Glass of Matadora Beer"
	drink_desc = "It smells strangely good despite its hodge-podge appearance."
	taste_description ="lemonade with strawberry soda and medicinal alcohol"
	yuck_description = "acidic gritty clumps in your gears"
	goal_difficulty = REAGENT_GOAL_HARD

/datum/reagent/consumable/ethanol/hanky_panky
	name= "Hanky Panky"
	id = "hanky_panky"
	description = "A cocktail ideal for after work."
	color = "#ab4003"
	alcohol_perc = 0.4
	drink_icon = "hanky_panky"
	drink_name = "Glass of Hanky Panky"
	drink_desc = "By Jove! That is the real hanky-panky!"
	taste_description = "alcohol both strong and light at the same time"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/bellini
	name= "Bellini"
	id = "bellini"
	description = "A mimosa made with peach purée."
	color = "#ff7970"
	alcohol_perc = 0.4
	drink_icon = "peach_bellini"
	drink_name = "Glass of Bellini"
	drink_desc = "A mimosa made with peach purée. Oh la la fancy man."
	taste_description = "fresh peaches"
	yuck_description = "stickiness in your tubes"
	goal_difficulty = REAGENT_GOAL_NORMAL

/datum/reagent/consumable/ethanol/vampire_bf
	name= "Vampire's Best Friend"
	id = "vampire_bf"
	description = "A creamy beverage with chunks of garlic inside."
	color = "#E0C875"
	alcohol_perc = 0.7
	drink_icon = "vampire_bf_glass"
	drink_name = "Glass of Vampire's Best Friend"
	drink_desc = "A creamy beverage with chunks of garlic inside. Did you steal the chaplain's flask, son?"
	taste_description ="garlic"
	yuck_description = "clumps in your gears"

// ----------- END of imports from Hispania!

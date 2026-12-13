/obj/tgvehicle/sealed/mecha/combat
	force = 30
	var/maxsize = 2
	maint_access = 0
	armor = list(MELEE = 30, BULLET = 30, LASER = 15, ENERGY = 20, BOMB = 20, RAD = 0, FIRE = 100)
	destruction_sleep_duration = 4 SECONDS

/obj/tgvehicle/sealed/mecha/combat/after_add_occupant(mob/M)
	. = ..()
	M.add_mousepointer(MP_MECHA_PRIORITY, 'icons/mouse_icons/mecha_mouse.dmi')

/obj/tgvehicle/sealed/mecha/combat/after_remove_occupant(mob/M)
	. = ..()
	M.remove_mousepointer(MP_MECHA_PRIORITY)

// MARK: Gygax
/obj/tgvehicle/sealed/mecha/combat/gygax
	name = "Gygax"
	desc = "A lightweight security exosuit. Popular among private and corporate security."
	icon_state = "gygax"
	step_delay = 3
	max_integrity = 250
	deflect_chance = 5
	armor = list(MELEE = 25, BULLET = 20, LASER = 30, ENERGY = 15, BOMB = 0, RAD = 0, FIRE = 100, ACID = 75)
	wreckage = /obj/structure/mecha_wreckage/gygax
	internal_damage_threshold = 35
	step_energy_drain = 3
	infra_luminosity = 6
	var/overloaded = FALSE
	var/step_damage = 1

/obj/tgvehicle/sealed/mecha/combat/gygax/examine_more(mob/user)
	. = ..()
	. += "<i>A light, fast and cheap combat mech designed and produced by Shellguard Munitions. \
	Originally developed as a mobile flanker for open combat scenarios, a substantial flaw in the mech's Leg Overdrive systems caused poor sales. \
	When using this system, the legs of the Gygax are prone to overheating and damaging the rest of the machine, leading overzealous pilots to harm themselves more than the enemy.</i>"
	. += ""
	. += "<i>Despite this flaw, Shellguard was able to reconsider the use of the mech and instead marketed it as a civil defence and policing mech. \
	Popularity soared, especially among corporations like Nanotrasen, who were seeking a light, fast, cheap design to use to equip their security teams. \
	As with all station-side mechs, Nanotrasen has purchased the license to produce the Gygax in their facilities.</i>"

/obj/tgvehicle/sealed/mecha/combat/gygax/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/energy/disabler,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/flashbang,
	)

/obj/tgvehicle/sealed/mecha/combat/gygax/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/leg_overload, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/combat/gygax/after_move()
	. = ..()
	if(overloaded)
		take_damage(step_damage, BRUTE, FALSE, FALSE)

// MARK: Dark Gygax
/obj/tgvehicle/sealed/mecha/combat/gygax/dark
	name = "Dark Gygax"
	desc = "A lightweight exosuit, painted in a dark scheme. This model appears to have some modifications."
	icon_state = "darkgygax"
	max_integrity = 300
	deflect_chance = 20
	armor = list(MELEE = 40, BULLET = 40, LASER = 50, ENERGY = 35, BOMB = 20, RAD =20, FIRE = 100, ACID = 100)
	max_temperature = 35000
	req_access = list(ACCESS_SYNDICATE)
	wreckage = /obj/structure/mecha_wreckage/gygax/dark
	default_cell = /obj/item/stock_parts/cell/bluespace
	max_equip = 5
	default_voice_kit = /obj/item/mecha_modkit/voice/syndicate
	destruction_sleep_duration = 2 SECONDS

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/examine_more(mob/user)
	..()
	. = list()
	. += "<i>A light, fast and cheap combat mech designed and produced by Shellguard Munitions, though this one appears to be modified. \
	With minor alterations to the loadout, armor, and a slick black paint job, this variant strikes a menacing silhouette, its owner clearly being someone you should not mess with.</i>"
	. += ""
	. += "<i>Despite the flaws of the base model, this modified Gygax has no trouble being a speedy, dangerous killing machine. \
	Alterations such as this are common amongst fringe users and outlaw groups, and the upgrades are most certainly illegal. Don't cut yourself.</i>"

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/scattershot/syndie,
		/obj/item/mecha_parts/mecha_equipment/anticcw_armor_booster,
		/obj/item/mecha_parts/mecha_equipment/antiproj_armor_booster,
		/obj/item/mecha_parts/mecha_equipment/tesla_energy_relay,
		/obj/item/mecha_parts/mecha_equipment/thrusters,
	)

/obj/tgvehicle/sealed/mecha/combat/gygax/dark/trader
	req_access = list() //Jailbroken mech

// MARK: Durand
/obj/tgvehicle/sealed/mecha/combat/durand
	name = "Durand Mk. II"
	desc = "A heavily armored exosuit designed for front-line combat."
	icon_state = "durand"
	step_delay = 4
	max_integrity = 400
	deflect_chance = 20
	armor = list(MELEE = 40, BULLET = 35, LASER = 15, ENERGY = 10, BOMB = 20, RAD = 50, FIRE = 100, ACID = 75)
	max_temperature = 30000
	infra_luminosity = 8
	force = 40
	wreckage = /obj/structure/mecha_wreckage/durand
	/// Is defence mode active?
	var/fortified = FALSE

/obj/tgvehicle/sealed/mecha/combat/durand/examine_more(mob/user)
	. = ..()
	. += "<i>A durable heavyweight combat mech designed and produced by Defiance Arms. \
	The Durand is an outdated design among Defiance's line of battlemechs and was initially created to fulfill the role of a combat spearhead, breaking into enemy combat formations. \
	Supplanted by newer, more advanced models, these old machines found themselves on the open market and are popular among corporations, private security firms, and planetary militia.</i>"
	. += ""
	. += "<i>Able to bear a wide array of heavy weapons and defensive tools, Nanotrasen found a use for the Durand as a machine to counter biohazards and hostile alien lifeforms, using it to secure new research installations or to fend off hostile fauna and bioforms. \
	As with all station-side mechs, Nanotrasen has purchased the license to produce the Durand in their facilities.</i>"

/obj/tgvehicle/sealed/mecha/combat/durand/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/defence_mode, VEHICLE_CONTROL_DRIVE)

/obj/tgvehicle/sealed/mecha/combat/durand/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser/heavy,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack
	)

// MARK: Old Durand
/obj/tgvehicle/sealed/mecha/combat/durand/old
	name = "Old Durand"
	desc = "A retired, third-generation combat exosuit designed by Defiance Arms. Originally developed to combat hostile alien lifeforms"
	icon_state = "old_durand"
	armor = list(MELEE = 50, BULLET = 35, LASER = 15, ENERGY = 15, BOMB = 20, RAD = 50, FIRE = 100, ACID = 100)
	wreckage = /obj/structure/mecha_wreckage/durand/old

/obj/tgvehicle/sealed/mecha/combat/durand/old/examine_more(mob/user)
	..()
	. = list()
	. += "<i>A relic of a mech, once produced by Defiance Arms in the decade of 2470. \
	It is now sought after by collectors and museums alike and has found its way into the hands of many a black market over the decades since its later versions replaced it.</i>"
	. += ""
	. += "<i>Built initially to break into and destroy Xenomorph infestations, bigger and better war machines exist. \
	But many still uphold this version of the Durand as an unstoppable classic, and finding one intact and functional has become increasingly rare.</i>"

// MARK: Phazon
/obj/tgvehicle/sealed/mecha/combat/phazon
	name = "Phazon"
	desc = "An experimental, phase-shifting exosuit developed by Nanotrasen's research division."
	icon_state = "phazon"
	step_delay = 2
	step_energy_drain = 3
	max_integrity = 200
	deflect_chance = 30
	armor = list(MELEE = 30, BULLET = 30, LASER = 30, ENERGY = 30, BOMB = 30, RAD = 50, FIRE = 100, ACID = 75)
	infra_luminosity = 3
	wreckage = /obj/structure/mecha_wreckage/phazon
	internal_damage_threshold = 25
	force = 15

/obj/tgvehicle/sealed/mecha/combat/phazon/examine_more(mob/user)
	. = ..()
	. += "<i>The Phazon is an experimental Nanotrasen combat design, using a Bluespace Anomaly Core as its heart. \
	This odd crystal allows the mech to phase part way out of reality, letting it pass through walls, floors, and other structures as if they never existed in the first place. \
	Designed by an NT research team, the design has recently been distributed to their science stations for testing and preliminary production.</i>"
	. += ""
	. += "<i>Due to the nature of finding Anomaly Cores, Phazons are exceedingly rare. \
	It seems to hum with stored energy, the edges of its chassis blurry in the eyes of others, even at rest. \
	Early test pilots report strange hallucinations and “visions” after extensive use of the phasing ability.</i>"

/obj/tgvehicle/sealed/mecha/combat/phazon/update_icon_state()
	if(..() && phasing)
		icon_state += "-phase"

/obj/tgvehicle/sealed/mecha/combat/phazon/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/sealed/mecha/phase, VEHICLE_CONTROL_DRIVE)

// MARK: HONK
/obj/tgvehicle/sealed/mecha/combat/honker
	name = "H.O.N.K"
	desc = "Produced by \"Tyranny of Honk, INC\", this exosuit is designed as heavy clown-support. Used to spread the fun and joy of life. HONK!"
	icon_state = "honker"
	step_delay = 3
	max_integrity = 140
	deflect_chance = 60
	internal_damage_threshold = 60
	armor = list(MELEE = -20, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, RAD = 0, FIRE = 100, ACID = 100)
	infra_luminosity = 5
	req_access = list(ACCESS_CLOWN)
	wreckage = /obj/structure/mecha_wreckage/honker
	default_voice_kit = /obj/item/mecha_modkit/voice/honk

/obj/tgvehicle/sealed/mecha/combat/honker/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak, list('sound/effects/clownstep1.ogg' = 1, 'sound/effects/clownstep2.ogg' = 1), 50, falloff_exponent = 20, squeak_on_move = TRUE) //die off quick please

/obj/tgvehicle/sealed/mecha/examine_more(mob/user)
	. = ..()
	. += "<i>A cheerful, colorful modification of a Durand chassis, the Honk mech is designed as heavy laughterfield support for producing mass honking casualties. \
	Built and perfected by some of the most skilled Clowns ever known to the galaxy, with materials and labor provided by Donk Co, the Honk has somehow managed to have its design smuggled aboard almost ever Nanotrasen station, to the imminent laughter (screams) and joy (despair) of it's crew!</i>"
	. += ""
	. += "<i>Equipped with a massive HoNkER BlAsT 5000 horn and long range mortars capable of firing both slippery banana peels and dangerous mousetraps, the Honk is well equipped to provide a Clown with everything they need to 'entertain' a station's crew, and to draw the ire of any nearby Security. \
	Honk!</i>"

/obj/tgvehicle/sealed/mecha/combat/honker/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/honker,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/banana_mortar,
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack/mousetrap_mortar
	)

// MARK: Reticence
/obj/tgvehicle/sealed/mecha/combat/reticence
	name = "\improper Reticence"
	desc = "A silent, fast, and nigh-invisible miming exosuit. Popular among mimes and mime assassins."
	icon_state = "mime"
	step_delay = 2
	max_integrity = 150
	deflect_chance = 30
	armor = list(MELEE = 25, BULLET = 20, LASER = 30, ENERGY = 15, BOMB = 0, RAD = 0, FIRE = 100, ACID = 75)
	max_temperature = 15000
	wreckage = /obj/structure/mecha_wreckage/reticence
	req_access = list(ACCESS_MIME)
	internal_damage_threshold = 60
	step_energy_drain = 3
	stepsound = null
	turnsound = null
	default_voice_kit = /obj/item/mecha_modkit/voice/silent

/obj/tgvehicle/sealed/mecha/combat/reticence/examine_more(mob/user)
	. = ..()
	. += "<i>A dour, colorless modification of a Gygax chassis, the Reticence is a sight to behold…or not behold. \
	It utilizes a mysterious dampening field, added by a cabal of nearly unheard-of mimes, to be entirely silent as it moves over any terrain, making it a favored weapon of this supposed conspiracy and the assassins they may, or may not, employ.</i>"
	. += ""
	. += "<i>Armed with an S.H.H. “Quietus” Carbine, an utterly silent weapon that can drain the stamina of targets unfortunate enough to be shot by it, it can ensure swift getaways. \
	As a secondary tool, it comes equipped with a mime R.C.D., a device capable of replicating a mime's mysterious ability to create impenetrable, invisible walls. \
	Strangely, the design for the Reticence seems to be present aboard every Nanotrasen station, though to what ends, no one knows.</i>"

/obj/tgvehicle/sealed/mecha/combat/reticence/loaded
	default_equipment = list(
		/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/carbine/silenced,
		/obj/item/mecha_parts/mecha_equipment/mimercd
	)

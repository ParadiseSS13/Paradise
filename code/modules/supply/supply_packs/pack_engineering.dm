/datum/supply_packs/engineering
	name = "HEADER"
	group = SUPPLY_ENGINEER
	announce_beacons = list("Engineering" = list("Engineering", "Chief Engineer's Desk"))
	containertype = /obj/structure/closet/crate/engineering
	department_restrictions = list(DEPARTMENT_ENGINEERING)

// MARK: Misc
/datum/supply_packs/engineering/fueltank
	name = "Fuel Tank Crate"
	contains = list(/obj/structure/reagent_dispensers/fueltank)
	cost = 100
	containertype = /obj/structure/largecrate
	containername = "fuel tank crate"

/// The most robust crate...
/datum/supply_packs/engineering/tools
	name = "Toolbox Crate"
	contains = list(/obj/item/storage/toolbox/electrical,
					/obj/item/storage/toolbox/electrical,
					/obj/item/storage/toolbox/electrical,
					/obj/item/storage/toolbox/mechanical,
					/obj/item/storage/toolbox/mechanical,
					/obj/item/storage/toolbox/mechanical,
					/obj/item/storage/toolbox/emergency,
					/obj/item/storage/toolbox/emergency,
					/obj/item/storage/toolbox/emergency)
	cost = 100
	containername = "toolbox crate"

/datum/supply_packs/vending/engivend
	name = "Engineering Vendor Supply Crate"
	contains = list(/obj/item/vending_refill/engivend,
					/obj/item/vending_refill/youtool)
	containername = "engineering supply crate"
	containertype = /obj/structure/closet/crate/engineering

/datum/supply_packs/engineering/vending/clothingvendor
	name = "Engineering Clothing Vendors Crate"
	cost = 50
	contains = list(/obj/item/vending_refill/engidrobe,
					/obj/item/vending_refill/atmosdrobe)
	containername = "engineering clothing vendor crate"

/datum/supply_packs/engineering/inflatable
	name = "Inflatable Barriers Crate"
	contains = list(/obj/item/storage/briefcase/inflatable,
					/obj/item/storage/briefcase/inflatable,
					/obj/item/storage/briefcase/inflatable)
	cost = 20
	containername = "inflatable barrier crate"

// MARK: PPE & clothes
/datum/supply_packs/engineering/powergamermitts
	name = "Insulated Gloves Crate"
	contains = list(/obj/item/clothing/gloves/color/yellow,
					/obj/item/clothing/gloves/color/yellow,
					/obj/item/clothing/gloves/color/yellow)
	cost = 500	//Made of pure-grade bullshittinium
	containername = "insulated gloves crate"
	containertype = /obj/structure/closet/crate/engineering/electrical

/datum/supply_packs/engineering/power_cells
	name = "Power Cell Crate"
	contains = list(/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high,
					/obj/item/stock_parts/cell/high)
	cost = 20
	containername = "power cell super pack crate"
	containertype = /obj/structure/closet/crate/engineering/electrical

/datum/supply_packs/engineering/engiequipment
	name = "Engineering Gear Crate"
	contains = list(/obj/item/storage/belt/utility,
					/obj/item/storage/belt/utility,
					/obj/item/storage/belt/utility,
					/obj/item/clothing/suit/storage/hazardvest/staff,
					/obj/item/clothing/suit/storage/hazardvest/staff,
					/obj/item/clothing/suit/storage/hazardvest/staff,
					/obj/item/clothing/head/welding,
					/obj/item/clothing/head/welding,
					/obj/item/clothing/head/welding,
					/obj/item/clothing/head/hardhat,
					/obj/item/clothing/head/hardhat,
					/obj/item/clothing/head/hardhat,
					/obj/item/clothing/glasses/meson/engine,
					/obj/item/clothing/glasses/meson/engine)
	cost = 100
	containername = "engineering gear crate"

/datum/supply_packs/engineering/radiation
	name = "Radiation Protection Crate"
	cost = 150
	contains = list(/obj/item/clothing/head/radiation,
					/obj/item/clothing/head/radiation,
					/obj/item/clothing/suit/radiation,
					/obj/item/clothing/suit/radiation,
					/obj/item/geiger_counter,
					/obj/item/geiger_counter)
	containername = "radiation protection crate"
	containertype = /obj/structure/closet/crate/radiation
	department_restrictions = list(DEPARTMENT_ENGINEERING, DEPARTMENT_MEDICAL)

/datum/supply_packs/engineering/engine/spacesuit
	name = "Space Suit Crate"
	contains = list(/obj/item/clothing/suit/space,
					/obj/item/clothing/suit/space,
					/obj/item/clothing/head/helmet/space,
					/obj/item/clothing/head/helmet/space,
					/obj/item/clothing/mask/breath,
					/obj/item/clothing/mask/breath)
	cost = 300
	containertype = /obj/structure/closet/crate/secure
	containername = "space suit crate"
	access = ACCESS_EVA

// MARK: Other Power
/datum/supply_packs/engineering/solar
	name = "Solar Pack Crate"
	contains  = list(/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly,
					/obj/item/solar_assembly, // 21 Solar Assemblies. 1 Extra for the controller
					/obj/item/circuitboard/solar_control,
					/obj/item/tracker_electronics,
					/obj/item/paper/solar)
	cost = 100
	containername = "solar pack crate"
	containertype = /obj/structure/closet/crate/engineering/electrical

/datum/supply_packs/engineering/transmission_laser
	name = "Power Transmission Laser Circuitboard"
	cost = 1500
	contains = list(/obj/item/circuitboard/machine/transmission_laser)
	containername = "power transmission laser circuitboard crate"
	containertype = /obj/structure/closet/crate/engineering/electrical

// MARK: Engine crates
/datum/supply_packs/engineering/engine
	name = "Emitter Crate"
	contains = list(/obj/machinery/power/emitter,
					/obj/machinery/power/emitter)
	cost = 100
	containername = "emitter crate"
	access = ACCESS_CE
	containertype = /obj/structure/closet/crate/secure/engineering

/datum/supply_packs/engineering/engine/field_gen
	name = "Field Generator Crate"
	contains = list(/obj/machinery/field/generator,
					/obj/machinery/field/generator)
	containername = "field generator crate"

/datum/supply_packs/engineering/engine/coil
	name = "Tesla Coil Crate"
	contains = list(/obj/machinery/power/tesla_coil,
					/obj/machinery/power/tesla_coil,
					/obj/machinery/power/tesla_coil)
	containername = "tesla coil crate"
	containertype = /obj/structure/closet/crate/secure/electrical

/datum/supply_packs/engineering/engine/grounding
	name = "Grounding Rod Crate"
	contains = list(/obj/machinery/power/grounding_rod,
					/obj/machinery/power/grounding_rod)
	containername = "grounding rod crate"
	containertype = /obj/structure/closet/crate/secure/electrical

/datum/supply_packs/engineering/engine/collector
	name = "Collector Crate"
	contains = list(/obj/machinery/power/rad_collector,
					/obj/machinery/power/rad_collector,
					/obj/machinery/power/rad_collector)
	containername = "collector crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/particle_accelerator
	name = "Particle Accelerator Crate"
	contains = list(/obj/structure/particle_accelerator/fuel_chamber,
					/obj/machinery/particle_accelerator/control_box,
					/obj/structure/particle_accelerator/particle_emitter/center,
					/obj/structure/particle_accelerator/particle_emitter/left,
					/obj/structure/particle_accelerator/particle_emitter/right,
					/obj/structure/particle_accelerator/power_box,
					/obj/structure/particle_accelerator/end_cap)
	cost = 250
	containername = "particle accelerator crate"

/datum/supply_packs/engineering/engine/sing_gen
	name = "Singularity Generator And Console Circuitboard Crate"
	contains = list(/obj/machinery/the_singularitygen, /obj/item/circuitboard/singulo_monitor)
	cost = 350
	containername = "singularity generator crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/tesla
	name = "Energy Ball Generator Crate"
	contains = list(/obj/machinery/the_singularitygen/tesla)
	cost = 350
	containername = "energy ball generator crate"
	containertype = /obj/structure/closet/crate/secure/electrical

/datum/supply_packs/engineering/engine/supermatter_shard
	name = "Supermatter Shard Crate"
	contains = list(/obj/machinery/atmospherics/supermatter_crystal/shard)
	cost = 750 //So cargo thinks twice before killing themselves with it
	containername = "supermatter shard crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/reactor
	name = "Nuclear Fission Reactor Crate"
	contains = list(
		/obj/machinery/atmospherics/fission_reactor/mobile,
		/obj/item/circuitboard/machine/reactor_gas_node,
		/obj/item/circuitboard/machine/reactor_gas_node,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/nuclear_centrifuge,
		/obj/item/circuitboard/nuclear_rod_fabricator,
		/obj/item/circuitboard/reactor_monitor,
		)
	cost = 750 // So cargo thinks twice before killing themselves with it.
	containername = "nuclear fission reactor Crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/nuclear_supermatter_rod
	name = "Nuclear Supermatter Rod Crate"
	contains = list(
	/obj/item/nuclear_rod/fuel/supermatter,
	/obj/item/nuclear_rod/fuel/supermatter,
	)
	cost = 300
	containername = "nuclear supermatter rod crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/nuclear_supermatter_kit
	name = "Nuclear Supermatter Rods Starter Crate"
	contains = list(
	/obj/item/nuclear_rod/fuel/supermatter,
	/obj/item/nuclear_rod/fuel/supermatter,
	/obj/item/nuclear_rod/coolant/steam_hammerjet,
	/obj/item/nuclear_rod/coolant/steam_hammerjet,
	/obj/item/nuclear_rod/moderator/plasma_agitator,
	/obj/item/nuclear_rod/moderator/plasma_agitator
	)
	cost = 500
	containername = "nuclear supermatter starter crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/nuclear_moderator_rods
	name = "Forged Nuclear Moderator crate"
	contains = list(
		/obj/item/nuclear_rod/moderator/plasma_agitator,
		/obj/item/nuclear_rod/moderator/plasma_agitator,
		/obj/item/nuclear_rod/moderator/aluminum_reflector,
		/obj/item/nuclear_rod/moderator/aluminum_reflector
	)
	cost = 300
	containername = "Forged Nuclear Moderator crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/nuclear_coolant_rods
	name = "Forged Nuclear Coolant crate"
	contains = list(
		/obj/item/nuclear_rod/coolant/steam_hammerjet,
		/obj/item/nuclear_rod/coolant/steam_hammerjet,
		/obj/item/nuclear_rod/coolant/molten_salt,
		/obj/item/nuclear_rod/coolant/molten_salt
	)
	cost = 300
	containername = "Forged Nuclear Coolant crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/nuclear_premium_rods
	name = "Forged Premium Nuclear Rods crate"
	contains = list(
		/obj/item/nuclear_rod/moderator/platinum_plating,
		/obj/item/nuclear_rod/moderator/platinum_plating,
		/obj/item/nuclear_rod/moderator/platinum_plating,
		/obj/item/nuclear_rod/moderator/platinum_plating,
		/obj/item/nuclear_rod/coolant/iridium_conductor,
		/obj/item/nuclear_rod/coolant/iridium_conductor,
		/obj/item/nuclear_rod/coolant/iridium_conductor,
		/obj/item/nuclear_rod/coolant/iridium_conductor,
	)
	cost = 500
	containername = "Forged Premium Nuclear Rods crate"
	containertype = /obj/structure/closet/crate/secure/radiation

/datum/supply_packs/engineering/engine/nuclear_rod_chambers
	name = "NGCR Reactor Rod Housing 4-pack"
	contains = list(
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
		/obj/item/circuitboard/machine/reactor_chamber,
	)
	cost = 150
	containername = "rod housing pack crate"
	access = ACCESS_CE
	containertype = /obj/structure/closet/crate/secure/engineering

/* Commented out as the TEG is fully problematic. If the syndie base is changed to be dependant on another powersource, we can look at a rework.
/datum/supply_packs/engineering/engine/teg
	name = "Thermo-Electric Generator Crate"
	contains = list(
		/obj/machinery/power/teg,
		/obj/item/pipe/circulator,
		/obj/item/pipe/circulator)
	cost = 250
	containername = "thermo-electric generator crate"
*/

// MARK: Atmospherics
/datum/supply_packs/engineering/canister/nitrogen
	name = "Nitrogen canister"
	contains = list(/obj/machinery/atmospherics/portable/canister/nitrogen)
	cost = 50
	containertype = /obj/structure/largecrate
	containername = "nitrogen canister crate"

/datum/supply_packs/engineering/canister/oxygen
	name = "Oxygen canister"
	contains = list(/obj/machinery/atmospherics/portable/canister/oxygen)
	cost = 50
	containertype = /obj/structure/largecrate
	containername = "oxygen canister crate"

/datum/supply_packs/engineering/canister/air
	name = "Air canister"
	contains = list(/obj/machinery/atmospherics/portable/canister/air)
	cost = 50
	containertype = /obj/structure/largecrate
	containername = "Air canister crate"

/datum/supply_packs/engineering/canister/sleeping_agent
	name = "Nitrous oxide canister"
	contains = list(/obj/machinery/atmospherics/portable/canister/sleeping_agent)
	cost = 250
	containertype = /obj/structure/largecrate
	containername = "Nitrous oxide canister crate"

/datum/supply_packs/engineering/canister/carbon_dioxide
	name = "Carbon dioxide canister"
	contains = list(/obj/machinery/atmospherics/portable/canister/carbon_dioxide)
	cost = 250
	containertype = /obj/structure/largecrate
	containername = "Carbon dioxide canister crate"

/datum/supply_packs/engineering/canister/toxins
	name = "Plasma canister"
	contains = list(/obj/machinery/atmospherics/portable/canister/toxins)
	cost = 250
	containertype = /obj/structure/largecrate
	containername = "Plasma canister crate"

/datum/supply_packs/engineering/canister/large_air_pump
	name = "Large Air Pump"
	contains = list(/obj/machinery/atmospherics/portable/pump/big)
	cost = 400
	containertype = /obj/structure/largecrate
	containername = "Large Air Pump Crate"

// MARK: Station goals
/datum/supply_packs/engineering/goal
	containertype = /obj/structure/closet/crate/secure/nanotrasen
	access = ACCESS_ENGINEERING_GENERAL

/datum/supply_packs/engineering/goal/bsa
	name = "Bluespace Artillery Parts"
	cost = 2250
	contains = list(/obj/item/circuitboard/machine/bsa/front,
					/obj/item/circuitboard/machine/bsa/middle,
					/obj/item/circuitboard/machine/bsa/back,
					/obj/item/circuitboard/computer/bsa_control
					)
	containername = "bluespace artillery parts crate"

/datum/supply_packs/engineering/goal/bluespace_tap
	name = "Bluespace Harvester Parts"
	cost = 1750
	contains = list(
					/obj/item/circuitboard/machine/bluespace_tap,
					/obj/item/paper/bluespace_tap
					)
	containername = "bluespace harvester parts crate"

/datum/supply_packs/engineering/goal/dna_vault
	name = "DNA Vault Parts"
	cost = 1500
	contains = list(
					/obj/item/circuitboard/machine/dna_vault
					)
	containername = "dna vault parts crate"

/datum/supply_packs/engineering/goal/dna_probes
	name = "DNA Vault Samplers"
	cost = 350
	contains = list(/obj/item/dna_probe,
					/obj/item/dna_probe,
					/obj/item/dna_probe,
					/obj/item/dna_probe,
					/obj/item/dna_probe
					)
	containername = "dna samplers crate"
	access = null
	containertype = /obj/structure/closet/crate/nanotrasen // Crew can grab these to help.

/datum/supply_packs/engineering/goal/shield_sat
	name = "Shield Generator Satellites"
	cost = 150
	contains = list(
					/obj/machinery/satellite/meteor_shield,
					/obj/machinery/satellite/meteor_shield,
					/obj/machinery/satellite/meteor_shield,
					/obj/machinery/satellite/meteor_shield
					)
	containername = "shield sat crate"

/datum/supply_packs/engineering/goal/shield_sat_control
	name = "Shield System Control Board"
	cost = 1000
	contains = list(
					/obj/item/circuitboard/computer/sat_control
					)
	containername = "shield control board crate"

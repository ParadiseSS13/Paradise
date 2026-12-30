/// Fails when a station's supermatter crystal isn't the main engine, which hides the sliver and ninja objectives.
/datum/game_test/main_supermatter_engine

/datum/game_test/main_supermatter_engine/Run()
	for(var/obj/machinery/atmospherics/supermatter_crystal/crystal in GLOB.poi_list)
		if(istype(crystal, /obj/machinery/atmospherics/supermatter_crystal/shard) || !is_station_level(crystal.z))
			continue
		if(crystal != GLOB.main_supermatter_engine)
			TEST_FAIL("Supermatter crystal at ([crystal.x], [crystal.y], [crystal.z]) is not the main engine: map it as /obj/machinery/atmospherics/supermatter_crystal/engine")

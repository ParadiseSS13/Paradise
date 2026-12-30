/*
 * ViewMods Client module
 * This should be used by anything that wants to change a client's view range.
 * Also includes
 */

/client/proc/AddViewMod(id, size)
	var/datum/viewmod/V = new /datum/viewmod(id, size)
	ViewMods[V.id] = V
	UpdateView()

/client/proc/CheckViewMod(id)
	. = 0
	if(ViewMods[id])
		. = 1

/client/proc/RemoveViewMod(id)
	if(CheckViewMod(id))
		qdel(ViewMods[id])
		ViewMods.Remove(id)
	UpdateView()

/client/proc/UpdateView()
	if(!ViewModsActive)
		ViewPreferedIconSize = winget(src, "paramapwindow.map", "icon-size")

	var/highest_range = 0
	for(var/mod_id in ViewMods)
		var/datum/viewmod/V = ViewMods[mod_id]
		highest_range = max(highest_range, V.size)

	SetView(highest_range ? highest_range : prefs.viewrange)
	ViewModsActive = (highest_range > 0)

/client/proc/SetView(view_range)
	if(view_range == prefs.viewrange)
		winset(src, "paramapwindow.map", "icon-size=[ViewPreferedIconSize]")
	else
		winset(src, "paramapwindow.map", "icon-size=0")

	set_map_view(view_range)

	var/view_range_calc = maxview()

	if(mob?.hud_used)
		// If view range is less than world.view, assume the HUD will not fit under normal mode and turn it to reduced
		if(view_range_calc < world.view)
			// If it's really tiny, turn their hud off completely
			if(view_range_calc <= ARBITRARY_VIEWRANGE_NOHUD)
				mob.hud_used.show_hud(HUD_STYLE_NOHUD)
			else
				mob.hud_used.show_hud(HUD_STYLE_REDUCED)
		else
			mob.hud_used.show_hud(HUD_STYLE_STANDARD)

/client/proc/set_map_view(new_view, fit_now = FALSE)
	if(view != new_view)
		view = new_view
		var/list/size = getviewsize(view)
		void?.UpdateGreed(size[1], size[2])
		debug_text_overlay?.update_view(src)
		mob?.hud_used?.screentip_text?.update_view()
		mob?.reload_fullscreen()
		for(var/atom/movable/screen/parallax_layer/layer as anything in parallax_layers)
			layer.update_o(view)
	queue_viewport_fit(fit_now)

/// Ends ghost zoom and puts the map's icon size back.
/client/proc/end_ghost_zoom()
	if(!ghost_zoom_view)
		return
	winset(src, null, "paramapwindow.map.icon-size=[ViewPreferedIconSize];mainwindow.zoom_icon_size.text=")
	if(view == ghost_zoom_view)
		set_map_view(prefs.viewrange)
	ghost_zoom_view = null

/* Viewmod datums */
/datum/viewmod
	var/id = ""
	var/size = -1

/datum/viewmod/New(new_id, new_size = world.view)
	. = ..()
	id = new_id
	size = new_size

/* Client verbs */
/proc/viewNum_to_text(view)
	return "[(view * 2) + 1]x[(view * 2) + 1]"

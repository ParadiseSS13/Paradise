GLOBAL_LIST_EMPTY(preference_toggles)

/// List of all the preference toogle categories.
GLOBAL_LIST_INIT(preference_toggle_groups, list(
	"General Preferences" = PREFTOGGLE_CATEGORY_GENERAL,
	"In-Round Preferences" = PREFTOGGLE_CATEGORY_LIVING,
	"Ghost Preferences" = PREFTOGGLE_CATEGORY_GHOST,
	"Admin Preferences" = PREFTOGGLE_CATEGORY_ADMIN,
))

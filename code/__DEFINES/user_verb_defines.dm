/// Use this to mark your verb as not having a description. Should ONLY be used if you are also hiding the verb!
#define VERB_NO_DESCRIPTION ""

#define VERB_VISIBILITY_FLAG_LOCALHOST "Localhost"
#define VERB_VISIBILITY_FLAG_MOREDEBUG "Moredebug"

/client/CanProcCall(procname)
	if(findtext(procname, "__avd_") == 1)
		message_admins("[key_name_admin(usr)] attempted to directly call admin verb '[procname]'.")
		log_admin("[key_name(usr)] attempted to directly call admin verb '[procname]'.")
		return FALSE
	return ..()

/**
 * This is the only macro you should use to define admin verbs.
 * It will define the verb and the verb holder for you.
 * Using it is very simple:
 *  USER_VERB(verb_path, R_PERM, "Name", "Description", "Admin.Category", args...)
 * This sets up all of the above and also acts as syntatic sugar as a verb delcaration for the verb itself.
 * Note that the verb args have an injected `client/user` argument that is the user that called the verb.
 * Do not use usr in your verb; technically you can but I'll kill you.
 *
 * `show_in_context_menu` and `verb_unassignable` must be literal TRUE/FALSE: they are used directly in `set` statements,
 * which only accept constants.
 */
#define _USER_VERB(verb_path_name, verb_permissions, verb_name, verb_desc, verb_category, show_in_context_menu, verb_unassignable, verb_args...) \
/datum/user_verb/##verb_path_name \
{ \
	name = ##verb_name; \
	description = ##verb_desc; \
	category = ##verb_category; \
	permissions = ##verb_permissions; \
	unassignable = ##verb_unassignable; \
	verb_path = /client/proc/__avd_##verb_path_name; \
}; \
/client/proc/__avd_##verb_path_name(##verb_args) \
{ \
	set name = ##verb_name; \
	set desc = ##verb_desc; \
	set hidden = ##verb_unassignable; /* must be explicit for assignable verbs, as the proc begins with an underscore */ \
	set popup_menu = ##show_in_context_menu; \
	set category = ##verb_category; \
	var/list/_verb_args = list(usr, /datum/user_verb/##verb_path_name); \
	_verb_args += args; \
	SSuser_verbs.invoke_verb(arglist(_verb_args)); \
}; \
/datum/user_verb/##verb_path_name/__avd_do_verb(client/client, ##verb_args)

#define USER_VERB(verb_path_name, verb_permissions, verb_name, verb_desc, verb_category, verb_args...) \
_USER_VERB(verb_path_name, verb_permissions, verb_name, verb_desc, verb_category, FALSE, FALSE, ##verb_args)

#define USER_CONTEXT_MENU(verb_path_name, verb_permissions, verb_name, verb_args...) \
_USER_VERB(verb_path_name, verb_permissions, verb_name, VERB_NO_DESCRIPTION, VERB_CATEGORY_HIDDEN, TRUE, FALSE, ##verb_args)

#define USER_VERB_AND_CONTEXT_MENU(verb_path_name, verb_permissions, verb_name, verb_desc, verb_category, verb_args...) \
_USER_VERB(verb_path_name, verb_permissions, verb_name, verb_desc, verb_category, TRUE, FALSE, ##verb_args)

/// A verb used in admin topic UIs. Doesn't get assigned to a statpanel, and can't be invoked in the command bar.
#define USER_TOPIC_VERB(verb_path_name, verb_permissions, verb_name, verb_args...) \
_USER_VERB(verb_path_name, verb_permissions, verb_name, VERB_NO_DESCRIPTION, VERB_CATEGORY_HIDDEN, FALSE, TRUE, ##verb_args)

/// Used to define a special check to determine if the admin verb should exist at all. Useful for verbs such as play sound which require configuration.
#define USER_VERB_CUSTOM_EXIST_CHECK(verb_path_name) \
/datum/user_verb/##verb_path_name/__avd_check_should_exist()

/// Used to define the visibility flag of the verb. If the admin does not have this flag enabled they will not see the verb.
#define USER_VERB_VISIBILITY(verb_path_name, verb_visibility) /datum/user_verb/##verb_path_name/visibility_flag = ##verb_visibility

// These are put here to prevent the "procedure override precedes definition" error.
/datum/user_verb/proc/__avd_get_verb_path()
	CRASH("__avd_get_verb_path not defined. use the macro")
/datum/user_verb/proc/__avd_do_verb(...)
	CRASH("__avd_do_verb not defined. use the macro")
/datum/user_verb/proc/__avd_check_should_exist()
	return TRUE

/// Used for verbs you do not want to show up in the master verb panel.
#define VERB_CATEGORY_HIDDEN null
#define VERB_CATEGORY_EVENT "Event"
#define VERB_CATEGORY_ADMIN "Admin"
#define VERB_CATEGORY_DEBUG "Debug"
#define VERB_CATEGORY_SERVER "Server"
#define VERB_CATEGORY_MAPPING "Mapping"
#define VERB_CATEGORY_OOC "OOC"

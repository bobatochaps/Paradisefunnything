// First physical Protean dependency: one real steel sheet for one reserve unit.
// No production species, cargo entry, MOD core binding, or metabolic drain yet.
/obj/item/organ/internal/gs13_stomach/protean
	name = "refactory"
	desc = "An electronic factory for recycling metal into a Protean's nanite reserve."
	icon = 'modular_gs/icons/upstream/protean.dmi'
	icon_state = "refactory"
	status = ORGAN_ROBOT
	gs13_organ_traits = list(TRAIT_NOHUNGER)
	var/metal_reserve = 10
	var/refactory_attachment_version = 0

/obj/item/organ/internal/gs13_stomach/protean/Initialize(mapload, mob/living/carbon/holder)
	. = ..()
	metal_reserve = rand(5, 10)

/obj/item/organ/internal/gs13_stomach/protean/remove(mob/living/carbon/previous_owner, special = 0)
	if(owner)
		refactory_attachment_version++
	return ..()

/obj/item/stack/sheet/metal
	var/gs13_refactory_feeding = FALSE

/obj/item/stack/sheet/metal/interact_with_atom(atom/target, mob/living/user, list/modifiers)
	if(user.a_intent == INTENT_HARM || !ishuman(target) || is_cyborg || merge_type != /obj/item/stack/sheet/metal)
		return ..()
	var/mob/living/carbon/human/subject = target
	var/obj/item/organ/internal/gs13_stomach/protean/refactory = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	if(!istype(refactory))
		return ..()

	if(gs13_refactory_feeding || !can_feed_gs13_refactory(subject, user, refactory))
		return ITEM_INTERACT_COMPLETE
	if(subject == user && refactory.metal_reserve > 9.7)
		to_chat(user, SPAN_NOTICE("Your metal storage is full."))
		return ITEM_INTERACT_COMPLETE

	user.changeNext_move(CLICK_CD_MELEE)
	var/attachment_version = refactory.refactory_attachment_version
	if(subject != user)
		gs13_refactory_feeding = TRUE
		user.visible_message(SPAN_NOTICE("[user] offers [subject] a sheet of [name]."))
		var/finished = do_after(user, 3 SECONDS, TRUE, subject)
		if(QDELETED(src))
			return ITEM_INTERACT_COMPLETE
		gs13_refactory_feeding = FALSE
		if(!finished)
			return ITEM_INTERACT_COMPLETE

	if(!can_feed_gs13_refactory(subject, user, refactory) || refactory.refactory_attachment_version != attachment_version)
		return ITEM_INTERACT_COMPLETE
	// Steel is physically spent once. Do not inject fictitious metal reagents
	// or depend on a food callback that could be redirected to another owner.
	var/steel_name = name
	if(!use(1) || QDELETED(refactory))
		return ITEM_INTERACT_COMPLETE
	refactory.metal_reserve = min(refactory.metal_reserve + 1, 10)
	if(QDELETED(subject) || refactory.owner != subject)
		return ITEM_INTERACT_COMPLETE
	if(subject != user)
		subject.adjustBruteLoss(-20, robotic = TRUE)
		add_attack_logs(user, subject, "Fed a steel sheet into their refactory")
		subject.visible_message(SPAN_NOTICE("[user] feeds [subject] a sheet of [steel_name]."))
	else
		to_chat(subject, SPAN_NOTICE("You bite off and recycle a sheet of [steel_name]."))
	return ITEM_INTERACT_COMPLETE

/obj/item/stack/sheet/metal/proc/can_feed_gs13_refactory(mob/living/carbon/human/subject, mob/living/user, obj/item/organ/internal/gs13_stomach/protean/refactory)
	return !QDELETED(src) && amount >= 1 && !is_cyborg && !QDELETED(subject) && !QDELETED(user) && !QDELETED(refactory) && user.a_intent != INTENT_HARM && !user.incapacitated() && !HAS_TRAIT(user, TRAIT_HANDS_BLOCKED) && user.get_active_hand() == src && user.Adjacent(subject) && subject.stat != DEAD && subject.check_has_mouth() && !subject.is_mouth_covered() && subject.get_gs13_food_recipient() == subject && refactory.owner == subject && subject.get_organ_slot(GS13_ORGAN_STOMACH) == refactory && !(refactory.status & ORGAN_DEAD)

/datum/game_test/room_test/gs13_native_strong_stomach_quirk/Run()
	TEST_ASSERT_EQUAL(GLOB.quirk_paths["Strong Stomach"], /datum/quirk/gs13_strong_stomach, "The source trait is normally selectable through the native character quirk registry")
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	var/obj/item/organ/internal/gs13_stomach/stomach = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	var/obj/item/coin/silver/coin = allocate(/obj/item/coin/silver)
	TEST_ASSERT_EQUAL(stomach.get_gs13_item_acid_power(coin), 0, "Ordinary anatomy begins without the source trait's acid consumer")
	var/datum/quirk/gs13_strong_stomach/quirk = new
	quirk.apply_quirk_effects(subject)
	LAZYADD(allocated, quirk)
	TEST_ASSERT_EQUAL(quirk.cost, 2, "The source positive quirk uses the existing native positive-point scale")
	TEST_ASSERT(HAS_TRAIT(subject, TRAIT_GS13_STRONG_STOMACH), "Actual native quirk application grants the body-owned digestive trait")
	TEST_ASSERT_EQUAL(stomach.get_gs13_item_acid_power(coin), 10, "The actual organ uses the source strong-stomach acid power")
	ADD_TRAIT(subject, TRAIT_GS13_STRONG_STOMACH, "gs13_test_independent_stomach")
	qdel(quirk)
	TEST_ASSERT(HAS_TRAIT(subject, TRAIT_GS13_STRONG_STOMACH), "Deleting the native quirk preserves an independent trait source")
	REMOVE_TRAIT(subject, TRAIT_GS13_STRONG_STOMACH, "gs13_test_independent_stomach")
	TEST_ASSERT_EQUAL(stomach.get_gs13_item_acid_power(coin), 0, "Actual native quirk cleanup releases the original digestive modifier")

/obj/item/coin/silver/gs13_low_force_sharp
	force = 1
	sharp = TRUE

/datum/game_test/room_test/gs13_native_retained_sharp_item/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	subject.notransform = TRUE
	subject.nutrition = 100
	var/obj/item/organ/internal/gs13_stomach/stomach = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	var/obj/item/food/sliceable/meal = allocate(/obj/item/food/sliceable, get_turf(subject))
	meal.reagents.add_reagent("gs13_ingestion_probe", 1)
	var/obj/item/coin/silver/gs13_low_force_sharp/sharp_item = allocate(/obj/item/coin/silver/gs13_low_force_sharp)
	subject.put_in_active_hand(sharp_item)
	meal.AltClick(subject)
	subject.put_in_active_hand(meal)
	meal.interact_with_atom(subject, subject, list())
	TEST_ASSERT(sharp_item in stomach.gs13_stomach_contents, "Actual native hidden-food intake can retain a source tiny low-force sharp item")
	stomach.gs13_item_acid_elapsed = 4
	stomach.process_gs13_stomach_items(2)
	TEST_ASSERT_EQUAL(stomach.damage, 1, "A real source-cadence scan applies native organ trauma from the retained sharp object")
	var/datum/quirk/gs13_strong_stomach/quirk = new
	quirk.apply_quirk_effects(subject)
	LAZYADD(allocated, quirk)
	stomach.gs13_item_acid_elapsed = 4
	stomach.process_gs13_stomach_items(2)
	TEST_ASSERT_EQUAL(stomach.damage, 1, "Actual native Strong Stomach prevents retained-object trauma")
	TEST_ASSERT_EQUAL(sharp_item.acid_level, 100, "The same real source trait scan uses native object-acid processing")
	qdel(quirk)
	stomach.receive_damage(98, TRUE)
	stomach.gs13_item_acid_elapsed = 4
	stomach.process_gs13_stomach_items(2)
	TEST_ASSERT(stomach.status & ORGAN_DEAD, "Retained sharp trauma can reach actual native organ failure")
	TEST_ASSERT_EQUAL(stomach.gs13_cut_open_damage, 50, "The source failure transition opens a tracked half-health incision")

/datum/game_test/room_test/gs13_native_stomach_cavity_migration/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	subject.notransform = TRUE
	var/obj/item/organ/internal/gs13_stomach/stomach = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	stomach.receive_damage(40, TRUE)
	stomach.gs13_cut_open_damage = 30
	var/obj/item/coin/silver/coin = allocate(/obj/item/coin/silver)
	stomach.consume_gs13_item(coin)
	stomach.gs13_item_acid_elapsed = 4
	stomach.process_gs13_stomach_items(2)
	var/obj/item/organ/external/chest = subject.get_organ(BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(chest.hidden, coin, "A source-sized object passes through an open stomach into the actual native chest cavity")
	TEST_ASSERT_NOT(coin in stomach.gs13_stomach_contents, "Cavity migration releases stomach movement/deletion tracking")
	var/mob/living/carbon/human/surgeon = allocate(/mob/living/carbon/human, get_turf(subject))
	var/datum/surgery_step/cavity/remove_item/recovery = allocate(/datum/surgery_step/cavity/remove_item)
	TEST_ASSERT_EQUAL(recovery.end_step(surgeon, subject, BODY_ZONE_CHEST, null, null), SURGERY_STEP_CONTINUE, "The actual native cavity-surgery step retrieves the migrated object")
	TEST_ASSERT_NULL(chest.hidden, "Native cavity surgery clears its own physical object reference")
	TEST_ASSERT(surgeon.is_holding(coin), "Native surgical recovery returns the same real item to the surgeon")
	var/obj/item/storage/backpack/large_item = allocate(/obj/item/storage/backpack)
	stomach.consume_gs13_item(large_item)
	var/before = subject.getBruteLoss()
	stomach.gs13_item_acid_elapsed = 4
	stomach.process_gs13_stomach_items(2)
	TEST_ASSERT(large_item in stomach.gs13_stomach_contents, "A source-oversized object cannot enter an empty native chest cavity")
	TEST_ASSERT_EQUAL(subject.getBruteLoss() - before, large_item.w_class, "An oversized retained object in an open stomach causes actual source-weighted native chest trauma")

/datum/game_test/room_test/gs13_native_hidden_shard_embedding/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	subject.notransform = TRUE
	subject.nutrition = 100
	ADD_TRAIT(subject, TRAIT_GS13_STRONG_STOMACH, "gs13_test_bite")
	var/obj/item/organ/internal/gs13_stomach/stomach = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	var/obj/item/food/sliceable/meal = allocate(/obj/item/food/sliceable, get_turf(subject))
	meal.reagents.add_reagent("gs13_ingestion_probe", 1)
	var/obj/item/shard/shard = allocate(/obj/item/shard)
	subject.put_in_active_hand(shard)
	meal.AltClick(subject)
	subject.put_in_active_hand(meal)
	meal.interact_with_atom(subject, subject, list())
	var/obj/item/organ/external/head = subject.get_organ(BODY_ZONE_HEAD)
	var/obj/item/organ/external/chest = subject.get_organ(BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(head.brute_dam, 15, "The actual native final bite applies source minimum mouth injury even with Strong Stomach")
	TEST_ASSERT_EQUAL(chest.brute_dam, 25, "Actual forced chest embedding applies the separate source minimum injury")
	TEST_ASSERT(shard in chest.embedded_objects, "The same real native shard enters the actual chest embedding list")
	TEST_ASSERT_EQUAL(shard.loc, subject, "Food deletion cannot delete the embedded physical item")
	TEST_ASSERT_NOT(shard in stomach.gs13_stomach_contents, "A forceful sharp bite cannot acquire swallowed-item ownership")
	TEST_ASSERT_EQUAL(subject.AmountLoseBreath(), 16 SECONDS, "Source two-plus-six breath cycles use native timed breath loss")
	var/datum/surgery_step/remove_object/recovery = allocate(/datum/surgery_step/remove_object)
	recovery.L = chest
	TEST_ASSERT_EQUAL(recovery.end_step(subject, subject, BODY_ZONE_CHEST, null, null), SURGERY_STEP_CONTINUE, "The actual native embedded-object recovery step handles source food injuries")
	TEST_ASSERT_NOT(shard in chest.embedded_objects, "Native surgery releases actual embedded-item tracking")
	TEST_ASSERT_EQUAL(shard.loc, get_turf(subject), "Actual surgical recovery preserves the original shard on the floor")
	REMOVE_TRAIT(subject, TRAIT_GS13_STRONG_STOMACH, "gs13_test_bite")

/datum/game_test/room_test/gs13_native_hidden_object_discovery/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	subject.notransform = TRUE
	subject.nutrition = 100
	ADD_TRAIT(subject, TRAIT_PIERCEIMMUNE, "gs13_test_bite")
	var/obj/item/food/sliceable/meal = allocate(/obj/item/food/sliceable, get_turf(subject))
	meal.reagents.add_reagent("gs13_ingestion_probe", 1)
	var/obj/item/shard/shard = allocate(/obj/item/shard)
	var/obj/item/coin/silver/large_object = allocate(/obj/item/coin/silver)
	large_object.w_class = WEIGHT_CLASS_SMALL
	subject.put_in_active_hand(shard)
	meal.AltClick(subject)
	TEST_ASSERT_EQUAL(shard.loc, meal, "The real shard fits in the native insertion capacity")
	subject.put_in_active_hand(meal)
	meal.interact_with_atom(subject, subject, list())
	var/obj/item/organ/external/chest = subject.get_organ(BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(length(chest.embedded_objects), 0, "Native piercing immunity prevents forced embedding from food")
	TEST_ASSERT_EQUAL(chest.brute_dam, 0, "A rejected embed cannot apply the conditional chest injury")
	TEST_ASSERT_EQUAL(shard.loc, get_turf(subject), "A discovered sharp item survives deletion of the finished food")
	var/obj/item/food/sliceable/second_meal = allocate(/obj/item/food/sliceable, get_turf(subject))
	second_meal.reagents.add_reagent("gs13_ingestion_probe", 1)
	subject.put_in_active_hand(large_object)
	second_meal.AltClick(subject)
	TEST_ASSERT_EQUAL(large_object.loc, second_meal, "The separately inserted small object fits the real native food capacity")
	subject.put_in_active_hand(second_meal)
	second_meal.interact_with_atom(subject, subject, list())
	TEST_ASSERT_EQUAL(large_object.loc, get_turf(subject), "An ordinary object too large to swallow is discovered intact")
	TEST_ASSERT_EQUAL(subject.AmountLoseBreath(), 4 SECONDS, "A rejected embed applies only source initial bite breath loss")
	REMOVE_TRAIT(subject, TRAIT_PIERCEIMMUNE, "gs13_test_bite")

// Remove only random native contraction resistance; retain real disease copying.
/mob/living/carbon/human/gs13_oral_infection_test/can_contract_disease(datum/disease/disease, spread_method = SPREAD_CONTACT_GENERAL)
	return TRUE

/datum/game_test/room_test/gs13_native_strong_stomach_contamination/Run()
	var/datum/disease/cold/seed = allocate(/datum/disease/cold)
	seed.spread_flags = SPREAD_BLOOD
	var/mob/living/carbon/human/gs13_oral_infection_test/eater = allocate(/mob/living/carbon/human/gs13_oral_infection_test)
	eater.nutrition = 100
	var/datum/quirk/gs13_strong_stomach/quirk = new
	quirk.apply_quirk_effects(eater)
	LAZYADD(allocated, quirk)
	var/obj/item/food/sliceable/meal = allocate(/obj/item/food/sliceable, get_turf(eater))
	meal.bitesize = 1
	meal.reagents.add_reagent("gs13_ingestion_probe", 3)
	meal.AddComponent(/datum/component/viral_contamination, list(seed))
	eater.put_in_active_hand(meal)
	meal.interact_with_atom(eater, eater, list())
	TEST_ASSERT_EQUAL(length(eater.viruses), 0, "Actual native quirk blocks infection from a real contaminated food bite")
	qdel(quirk)
	meal.interact_with_atom(eater, eater, list())
	TEST_ASSERT_EQUAL(length(eater.viruses), 1, "The same native food/component retains actual disease transmission after quirk removal")
	var/mob/living/carbon/human/gs13_oral_infection_test/drinker = allocate(/mob/living/carbon/human/gs13_oral_infection_test)
	ADD_TRAIT(drinker, TRAIT_GS13_STRONG_STOMACH, "gs13_test_oral_infection")
	var/obj/item/reagent_containers/glass/beaker/drink = allocate(/obj/item/reagent_containers/glass/beaker, get_turf(drinker))
	drink.reagents.add_reagent("gs13_ingestion_probe", 10)
	drink.AddComponent(/datum/component/viral_contamination, list(seed))
	drinker.put_in_active_hand(drink)
	drink.mob_act(drinker, drinker)
	TEST_ASSERT_EQUAL(length(drinker.viruses), 0, "An actual native contaminated drinking interaction honors the source oral immunity")
	var/obj/item/reagent_containers/syringe/contact = allocate(/obj/item/reagent_containers/syringe)
	contact.AddComponent(/datum/component/viral_contamination, list(seed))
	SEND_SIGNAL(contact, COMSIG_MOB_REAGENT_EXCHANGE, drinker)
	TEST_ASSERT_EQUAL(length(drinker.viruses), 1, "The native contamination callback still infects through a nonoral container despite Strong Stomach")
	REMOVE_TRAIT(drinker, TRAIT_GS13_STRONG_STOMACH, "gs13_test_oral_infection")

/datum/game_test/room_test/gs13_native_strong_stomach_vomit_cost/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	subject.notransform = TRUE
	subject.nutrition = 300
	var/datum/quirk/gs13_strong_stomach/quirk = new
	quirk.apply_quirk_effects(subject)
	LAZYADD(allocated, quirk)
	subject.vomit(lost_nutrition = 24, should_confuse = FALSE, message = FALSE)
	TEST_ASSERT_EQUAL(subject.nutrition, 288, "Actual native ordinary vomiting halves nutrition cost with the real source quirk")
	subject.vomit(lost_nutrition = 24, should_confuse = FALSE, message = FALSE, gs13_force_contents = TRUE)
	TEST_ASSERT_EQUAL(subject.nutrition, 264, "Forced native vomiting preserves the source exception to the nutrition discount")
	var/before_blood = subject.blood_volume
	subject.vomit(lost_nutrition = 24, blood = TRUE, should_confuse = FALSE, message = FALSE)
	TEST_ASSERT_EQUAL(before_blood - subject.blood_volume, 24, "The nutrition consumer cannot alter native bloody-vomit loss")
	TEST_ASSERT_EQUAL(subject.nutrition, 264, "Bloody vomiting retains its native separate nutrition behavior")
	qdel(quirk)
	subject.vomit(lost_nutrition = 24, should_confuse = FALSE, message = FALSE)
	TEST_ASSERT_EQUAL(subject.nutrition, 240, "Actual native quirk removal restores the original ordinary nutrition cost")
	subject.nutrition = 50
	subject.vomit(lost_nutrition = 24, should_confuse = FALSE, message = FALSE)
	TEST_ASSERT_EQUAL(subject.nutrition, 50, "Native dry heaves remain unable to spend nutrition")
	subject.death()
	TEST_ASSERT_NOT(subject.vomit(lost_nutrition = 24, should_confuse = FALSE, message = FALSE), "Native death guard still rejects vomiting")

/datum/game_test/room_test/gs13_native_critical_stomach_spill/Run()
	var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human)
	subject.notransform = TRUE
	var/obj/item/organ/internal/gs13_stomach/stomach = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	var/obj/item/organ/external/chest/chest = subject.get_organ(BODY_ZONE_CHEST)
	var/obj/item/coin/silver/first_item = allocate(/obj/item/coin/silver)
	var/obj/item/coin/silver/second_item = allocate(/obj/item/coin/silver)
	stomach.consume_gs13_item(first_item)
	chest.open = ORGAN_ORGANIC_VIOLENT_OPEN
	chest.brute_dam = 100
	stomach.process_gs13_stomach_items(6)
	TEST_ASSERT(first_item in stomach.gs13_stomach_contents, "A violent chest wound cannot release items through an intact stomach")

	stomach.gs13_cut_open_damage = 30
	chest.brute_dam = 0
	stomach.process_gs13_stomach_items(6)
	TEST_ASSERT(first_item in stomach.gs13_stomach_contents, "A failed spill roll skips cavity migration for that scan")

	chest.open = ORGAN_ORGANIC_ENCASED_OPEN
	stomach.process_gs13_stomach_items(6)
	TEST_ASSERT_EQUAL(chest.hidden, first_item, "Ordinary surgical opening retains normal cavity routing")

	stomach.consume_gs13_item(second_item)
	var/obj/item/coin/silver/third_item = allocate(/obj/item/coin/silver)
	stomach.consume_gs13_item(third_item)
	chest.open = ORGAN_ORGANIC_VIOLENT_OPEN
	chest.brute_dam = 100
	stomach.process_gs13_stomach_items(4)
	TEST_ASSERT(second_item in stomach.gs13_stomach_contents, "A violent wound cannot spill between item scans")
	stomach.process_gs13_stomach_items(2)
	TEST_ASSERT_EQUAL(second_item.loc, get_turf(subject), "The critical spill drops the real retained item")
	TEST_ASSERT_EQUAL(third_item.loc, get_turf(subject), "The same spill drops all retained items")
	TEST_ASSERT_EQUAL(length(stomach.gs13_stomach_contents), 0, "Dropped objects release stomach movement ownership")
	TEST_ASSERT_EQUAL(chest.hidden, first_item, "Critical spilling never removes the distinct chest-cavity item")

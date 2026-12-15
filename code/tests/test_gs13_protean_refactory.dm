/datum/game_test/room_test/gs13_refactory_native_steel_bite/Run()
	var/datum/test_puppeteer/player = new(src)
	var/mob/living/carbon/human/subject = player.puppet
	subject.notransform = TRUE
	player.set_intent(INTENT_HELP)
	var/obj/item/stack/sheet/metal/steel = player.spawn_obj_in_hand(/obj/item/stack/sheet/metal/five)
	player.click_on(player)
	TEST_ASSERT_EQUAL(steel.amount, 5, "An ordinary human's real steel click is not a bite")
	subject.transfer_item_to(steel, get_turf(subject))

	var/obj/item/organ/internal/gs13_stomach/original = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	var/obj/item/organ/internal/gs13_stomach/protean/refactory = player.spawn_obj_in_hand(/obj/item/organ/internal/gs13_stomach/protean)
	var/datum/surgery_step/internal/manipulate_organs/implant/implant = allocate(/datum/surgery_step/internal/manipulate_organs/implant)
	TEST_ASSERT_EQUAL(implant.end_step(subject, subject, BODY_ZONE_CHEST, refactory, null), SURGERY_STEP_CONTINUE, "The real native implantation completion accepts the physical refactory")
	TEST_ASSERT_EQUAL(subject.get_organ_slot(GS13_ORGAN_STOMACH), refactory, "Implantation updates the actual stomach slot")
	LAZYADD(allocated, original)
	TEST_ASSERT(refactory.icon_state in icon_states(refactory.icon), "The real refactory uses its source sprite")
	refactory.metal_reserve = 8.8
	subject.gs13_preferences["master_wg_pref"] = TRUE
	subject.gs13_preferences["weight_gain_food"] = TRUE
	subject.weight_gain_rate = 1
	var/before_weight = subject.fatness_real
	var/before_nutrition = subject.nutrition
	subject.put_in_active_hand(steel)
	player.click_on(player)
	TEST_ASSERT_EQUAL(steel.amount, 4, "A native held-stack click consumes exactly one full steel sheet")
	TEST_ASSERT(abs(refactory.metal_reserve - 9.8) < 0.001, "An accepted bite fills the same physical refactory")
	TEST_ASSERT_EQUAL(subject.fatness_real, before_weight, "Steel does not run the source’s shadowed flat weight bonus, even with food weight enabled")
	TEST_ASSERT_EQUAL(subject.nutrition, before_nutrition, "Metal reserve is not ordinary nutrition")
	player.click_on(player)
	TEST_ASSERT_EQUAL(steel.amount, 4, "A self-feeding click above the source 9.7 cap does not spend steel")

	refactory.metal_reserve = 6
	var/obj/item/clothing/mask/muzzle/muzzle = allocate(/obj/item/clothing/mask/muzzle)
	subject.equip_to_slot(muzzle, ITEM_SLOT_MASK)
	player.click_on(player)
	TEST_ASSERT_EQUAL(steel.amount, 4, "Native mouth coverage rejects the real click")
	subject.transfer_item_to(muzzle, get_turf(subject))
	subject.transfer_item_to(steel, get_turf(subject))

	var/datum/surgery_step/internal/manipulate_organs/extract/extract = allocate(/datum/surgery_step/internal/manipulate_organs/extract)
	extract.extracting = refactory
	var/obj/item/hemostat/tool = allocate(/obj/item/hemostat)
	TEST_ASSERT_EQUAL(extract.end_step(subject, subject, BODY_ZONE_CHEST, tool, null), SURGERY_STEP_CONTINUE, "Native surgery recovers the same physical refactory")
	TEST_ASSERT_NULL(refactory.owner, "The recovered refactory no longer authorizes a bite")
	TEST_ASSERT_EQUAL(refactory.metal_reserve, 6, "Extraction preserves the physical organ's reserve")
	TEST_ASSERT_NOT(HAS_TRAIT(subject, TRAIT_NOHUNGER), "Extraction releases the organ-owned hunger trait")
	subject.transfer_item_to(refactory, get_turf(subject))
	original.insert(subject)
	subject.put_in_active_hand(steel)
	player.click_on(player)
	TEST_ASSERT_EQUAL(steel.amount, 4, "Steel is no longer edible after actual refactory extraction")

/datum/game_test/room_test/gs13_refactory_native_external_feed/Run()
	var/datum/test_puppeteer/feeder = new(src)
	var/datum/test_puppeteer/patient = feeder.spawn_puppet_nearby()
	var/mob/living/carbon/human/subject = patient.puppet
	var/mob/living/carbon/human/user = feeder.puppet
	subject.notransform = TRUE
	user.notransform = TRUE
	feeder.set_intent(INTENT_HELP)
	var/obj/item/organ/internal/gs13_stomach/original = subject.get_organ_slot(GS13_ORGAN_STOMACH)
	var/obj/item/organ/internal/gs13_stomach/protean/refactory = allocate(/obj/item/organ/internal/gs13_stomach/protean)
	refactory.insert(subject)
	LAZYADD(allocated, original)
	refactory.metal_reserve = 10
	subject.adjustBruteLoss(40)
	var/before_brute = subject.getBruteLoss()
	var/obj/item/stack/sheet/metal/steel = feeder.spawn_obj_in_hand(/obj/item/stack/sheet/metal/five)

	feeder.click_on(patient)
	TEST_ASSERT_EQUAL(steel.amount, 4, "An external native player feed at cap still spends one real sheet")
	TEST_ASSERT_EQUAL(refactory.metal_reserve, 10, "External feeding cannot create overflow metal")
	TEST_ASSERT(abs(subject.getBruteLoss() - (before_brute - 20)) < 0.05, "Only external feeding grants the native twenty-point brute repair")

	addtimer(CALLBACK(src, PROC_REF(reinsert_refactory), refactory, subject), 1 SECONDS)
	feeder.click_on(patient)
	TEST_ASSERT_EQUAL(subject.get_organ_slot(GS13_ORGAN_STOMACH), refactory, "The same refactory was restored before the action finished")
	TEST_ASSERT_EQUAL(steel.amount, 4, "Extraction and reinsertion invalidate a pending native feed even when the same organ returns")
	TEST_ASSERT_NOT(steel.gs13_refactory_feeding, "An invalidated timed feed releases its action guard")

/datum/game_test/room_test/gs13_refactory_native_external_feed/proc/reinsert_refactory(obj/item/organ/internal/gs13_stomach/protean/refactory, mob/living/carbon/human/subject)
	refactory.remove(subject)
	refactory.insert(subject)

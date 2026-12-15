// Test the actual native control process without animation/timer side effects.
/obj/item/mod/control/gs13_power_policy_test
	var/power_off_count = 0

/obj/item/mod/control/gs13_power_policy_test/power_off()
	power_off_count++
	active = FALSE

// This synthetic fixture models the different units of the future refactory,
// not a usable Protean core or a gameplay grant.
/obj/item/mod/core/gs13_reserve_policy_test
	var/reserve = 1

/obj/item/mod/core/gs13_reserve_policy_test/charge_amount()
	return reserve

/obj/item/mod/core/gs13_reserve_policy_test/max_charge_amount()
	return 10

/obj/item/mod/core/gs13_reserve_policy_test/can_sustain_activation()
	return reserve > 0.5

/datum/game_test/room_test/gs13_mod_core_sustain_activation_policy/Run()
	var/obj/item/mod/control/gs13_power_policy_test/suit = allocate(/obj/item/mod/control/gs13_power_policy_test)
	var/obj/item/mod/core/plasma/plasma = allocate(/obj/item/mod/core/plasma)
	plasma.install(suit)
	plasma.charge = 11
	suit.active = TRUE
	suit.process()
	TEST_ASSERT_EQUAL(suit.power_off_count, 0, "The ordinary native core can begin a processing tick above ten charge")
	plasma.charge = 10
	suit.process()
	TEST_ASSERT_EQUAL(suit.power_off_count, 1, "The standard ten-unit cutoff still powers off the suit")
	plasma.uninstall()

	var/obj/item/mod/core/gs13_reserve_policy_test/reserve_core = allocate(/obj/item/mod/core/gs13_reserve_policy_test)
	reserve_core.install(suit)
	suit.active = TRUE
	suit.process()
	TEST_ASSERT_EQUAL(suit.power_off_count, 1, "The actual control accepts an alternate reserve scale below ten")
	reserve_core.reserve = 0.5
	suit.process()
	TEST_ASSERT_EQUAL(suit.power_off_count, 2, "The control powers off at the alternate core's true limit")
	reserve_core.uninstall()

	suit.active = TRUE
	suit.process()
	TEST_ASSERT_EQUAL(suit.power_off_count, 3, "The control still powers off when no core is installed")

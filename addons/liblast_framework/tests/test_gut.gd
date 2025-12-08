extends GutTest
## Testing if GUT works0

func before_all():
	gut.p("before_all called")


func before_each():
	gut.p("before_each called")


func after_each():
	gut.p("after_each called")


func after_all():
	gut.p("after_all called - GUT works!")


func test_assert_eq_stings():
	assert_eq('liblast', r"liblast", "Should pass")


func test_assert_ne_bools():
	assert_ne(true, false, "Should fail. true is not false!")

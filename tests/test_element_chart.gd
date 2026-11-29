extends GutTest

var chart: ElementChart


func before_each() -> void:
	chart = load("res://data/element_chart.tres")


func test_cycle() -> void:
	assert_true(Element.oppresses(Element.Type.MORTE, Element.Type.SANGUE))
	assert_true(Element.oppresses(Element.Type.SANGUE, Element.Type.CONHECIMENTO))
	assert_true(Element.oppresses(Element.Type.CONHECIMENTO, Element.Type.ENERGIA))
	assert_true(Element.oppresses(Element.Type.ENERGIA, Element.Type.MORTE))
	assert_false(Element.oppresses(Element.Type.SANGUE, Element.Type.MORTE))
	assert_false(Element.oppresses(Element.Type.MEDO, Element.Type.SANGUE))


func test_multipliers() -> void:
	assert_eq(chart.multiplier(Element.Type.MORTE, Element.Type.SANGUE), 1.5)
	assert_eq(chart.multiplier(Element.Type.SANGUE, Element.Type.MORTE), 0.75)
	assert_eq(chart.multiplier(Element.Type.NONE, Element.Type.SANGUE), 1.0)
	assert_eq(chart.multiplier(Element.Type.MORTE, Element.Type.MORTE), 1.0)


func test_damage_combines_base_bonus_and_element() -> void:
	assert_almost_eq(chart.damage(10.0, 1.2, Element.Type.MORTE, Element.Type.SANGUE), 18.0, 0.001)
	assert_almost_eq(chart.damage(10.0, 1.0, Element.Type.NONE, Element.Type.SANGUE), 10.0, 0.001)

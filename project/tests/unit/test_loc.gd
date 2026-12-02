extends GutTest
## Loc (LOC-01..06): the English PO loaded at boot, named placeholders, the @joke overlay, the
## debug missing-key marker and the package-English fallback.

const KEY: StringName = &"TEST__LOC__GREETING"

var _translation: Translation = null
var _joke_before: bool = false


func before_each() -> void:
	_joke_before = Loc.joke


func after_each() -> void:
	Loc.joke = _joke_before
	if _translation != null:
		TranslationServer.remove_translation(_translation)
		_translation = null


func test_boot_loads_english_once_and_is_idempotent() -> void:
	assert_true(Loc.booted(), "Game._ready boots Loc")
	Loc.boot("en")
	Loc.boot("en")
	assert_eq(Loc.active_locale(), "en")
	assert_eq(Loc.t(&"MENU__BACK"), "Back")


func test_unknown_locale_falls_back_to_english() -> void:
	Loc.boot("xx")
	assert_eq(Loc.active_locale(), "en")
	assert_eq(Loc.t(&"MENU__BACK"), "Back")


func test_named_placeholders_fill() -> void:
	_add({KEY: "Hello {name}, wave {n}"})
	assert_eq(Loc.t(KEY, {"name": "Rivet", "n": 3}), "Hello Rivet, wave 3")
	assert_eq(Loc.t(KEY), "Hello {name}, wave {n}")


func test_missing_key_shows_the_debug_marker() -> void:
	assert_true(OS.is_debug_build())
	assert_eq(Loc.t(&"TEST__LOC__NOPE"), "!!TEST__LOC__NOPE!!")
	assert_eq(Loc.lookup(&"TEST__LOC__NOPE"), "")


func test_resolve_falls_back_to_source() -> void:
	assert_eq(Loc.resolve(&"TEST__LOC__NOPE", "source"), "source")
	_add({KEY: "neutral"})
	assert_eq(Loc.resolve(KEY, "source"), "neutral")


func test_joke_overlay_needs_the_pref_and_the_variant() -> void:
	_add({KEY: "neutral", StringName(String(KEY) + Loc.JOKE_SUFFIX): "salty"})
	assert_eq(Loc.t(KEY), "neutral")
	Loc.joke = true
	assert_eq(Loc.t(KEY), "salty")
	assert_eq(Loc.resolve(KEY, "src", false), "neutral")


func test_joke_without_variant_keeps_the_base() -> void:
	_add({KEY: "neutral"})
	Loc.joke = true
	assert_eq(Loc.t(KEY), "neutral")


func test_quest_text_delegates() -> void:
	_add({KEY: "neutral", StringName(String(KEY) + Loc.JOKE_SUFFIX): "salty"})
	assert_eq(QuestText.new(false).resolve(KEY, "src"), "neutral")
	assert_eq(QuestText.new(true).resolve(KEY, "src"), "salty")


func _add(messages: Dictionary[StringName, String]) -> void:
	_translation = Translation.new()
	_translation.locale = TranslationServer.get_locale()
	for key: StringName in messages:
		_translation.add_message(key, messages[key])
	TranslationServer.add_translation(_translation)

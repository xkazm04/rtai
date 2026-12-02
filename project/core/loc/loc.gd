class_name Loc
extends RefCounted
## The one string front door (LOC-01..06, GDS-08). `boot()` loads our own reviewed PO for the
## active locale plus `en` as the fallback, once, from the PCK only (LOC-02/03: never user://).
## `t(key, args)` is tr() with named `{placeholders}` (LOC-04); a key with no translation shows
## `!!KEY!!` in debug builds (LOC-02) and the bare key in release. `resolve(key, source)` keeps
## the package-English fallback quest lines use until the narrative extractor lands. The joke
## overlay (LOC-06): with `joke` on, `KEY@joke` wins when it is translated.

const FALLBACK_LOCALE: String = "en"
const PO_PATH: String = "res://data/loc/%s.po"
const JOKE_SUFFIX: String = "@joke"

static var joke: bool = false
static var _loaded: Array[Translation] = []
static var _locale: String = ""


## Loads `res://data/loc/<locale>.po` (and `en`); `active_locale()` then names the one in use.
## Idempotent.
static func boot(want: String = "") -> void:
	if want == "":
		want = OS.get_locale_language()
	if not _add(FALLBACK_LOCALE):
		push_error("loc: %s is missing" % (PO_PATH % FALLBACK_LOCALE))  # no Log: -s scripts load Loc
	var used: String = want if want != FALLBACK_LOCALE and _add(want) else FALLBACK_LOCALE
	if used != _locale:
		_locale = used
		TranslationServer.set_locale(used)


static func booted() -> bool:
	return _locale != ""


static func active_locale() -> String:
	return _locale


## The translated text of `key` with `{name}` placeholders filled from `args`.
static func t(key: StringName, args: Dictionary = {}) -> String:
	var text: String = lookup(key)
	if text == "":
		text = missing(key)
	return text.format(args) if not args.is_empty() else text


## Like t() but with `source` (the package's English) when nothing is translated.
static func resolve(key: StringName, source: String, with_joke: bool = joke) -> String:
	var text: String = lookup(key, with_joke)
	return text if text != "" else source


## The translation of `key` (the @joke variant first when wanted), or "" when there is none.
static func lookup(key: StringName, with_joke: bool = joke) -> String:
	if with_joke:
		var joke_key: String = String(key) + JOKE_SUFFIX
		var variant: String = String(TranslationServer.translate(joke_key))
		if variant != joke_key:
			return variant
	var text: String = String(TranslationServer.translate(key))
	return text if text != String(key) else ""


static func missing(key: StringName) -> String:
	return "!!%s!!" % key if OS.is_debug_build() else String(key)


static func _add(code: String) -> bool:
	var path: String = PO_PATH % code
	for have: Translation in _loaded:
		if have.resource_path == path:
			return true
	if not ResourceLoader.exists(path):
		return false
	var po: Translation = load(path) as Translation
	if po == null:
		return false
	TranslationServer.add_translation(po)
	_loaded.append(po)
	return true

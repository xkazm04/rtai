class_name RivetFit
extends RefCounted
## n39 rivet round 4 (`--rivet-feel`, also on under `--n39`): one size for Rivet in the boss pitch.
## His p55 walk, run, strike and knock grids draw a chunkier build than every p55 one-row strip
## (standing, armed, reload, the guard and beat sheets, the move cells): the helmet 1.17 times
## wider and the silhouette 1.20 times larger at nearly one height (159 against 165 sheet px).
## The grids match the street pitch within 5 %, where every sheet agrees with every other, and
## they are what a duel shows most: they are his size. Every p55 one-row card is drawn x1.15
## about its soles (helmet within 2 % of the grids'; the strips' longer legs stand about 10 %
## taller). A draw scale on the card, not a texel density (RivetRes.of also maps the muzzle,
## foot-pad and recoil tables in sheet pixels; card-local points ride the card's scale).
## Render only. tools/art: measured by the n39 round-4 sheet census (REPORT.md, Round 4).

const K: Dictionary[String, float] = {"p55": 1.15}


## The draw factor for a one-row Rivet card in pitch `art`: K under the flag, else 1.
static func of(art: String) -> float:
	return K.get(art, 1.0) if RivetBeats.on() else 1.0


## The draw factor for `card` (a grid of RivetWalk.ROWS rows keeps its own size).
static func of_card(card: Sprite2D) -> float:
	if card == null:
		return 1.0
	var plain: float = 1.0 if RivetWalk.is_grid(card) else of(ViewMode.shared().art)
	return RivetSameSize.fit(RivetSameSize.path_of(card), plain, card.frame)  # n45: its own size


## Screen px per texel of `card` at figure scale 1 (RivetWalk.res_of with the fit).
static func texel(card: Sprite2D) -> float:
	return of_card(card) / RivetWalk.res_of(card)

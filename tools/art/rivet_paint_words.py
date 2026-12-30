"""n45 neck-stand: what the painter is told for a picture of rivet_paint_poses.py. Only what is there."""

STYLE = (
    "Exactly the hand-inked sprite style of Ref 1: thick black brush-ink outline, flat muted fills, light hatching, riso "
    "grain, the same rusty red-brown metal. Background is flat pure chroma green #00B140 everywhere outside the figures. "
    "No text, no ground shadow, no effects. The picture has exactly the size and framing of Ref 1 (1536 x 1024)."
)
PAINT = {
    False: "The paint is SHORT: it covers just the neck close under the helmet and the upper slope of the shoulders beside "
    "it, and ends there. Each stripe is cut short at its lower end: ragged, chipped and flaked, at slightly differing "
    "heights. Below the paint comes the bare chest: rusty brown metal in the colour and light hatching of the riveted chest "
    "plates, running on into them as one bare metal surface, with two or three tiny flakes of orange left on it.",
    True: "The paint is worn: it runs from the helmet down over the neck and the slope of the shoulders to the top of the "
    "chest, and every stripe ends at a different height, ragged, flaked and chipped like old paint on an excavator arm. "
    "Between the ragged end of the paint and the riveted plates there is a strip of bare rusty brown metal, the same metal "
    "with the same light hatching as the chest, with a few loose flakes of orange and black on it.",
}
DOES = {
    "run": "running, eight steps of one run", "walk": "walking, eight steps of one walk", "strikes": "striking with his claw arm",
    "guards": "raising his arms to guard, being hit, falling back", "katana": "cutting with a long sword",
    "roll": "rolling over the ground, head over heels, sometimes upside down", "falls": "knocked down, lying, or grappling",
}


def job(name: str, spots: list, cols: int, longer: bool) -> dict:
    first = [p["n"] for p in spots if not p["sheet"]]
    lines = 1 + max(p["n"] for p in spots) // cols
    where = "The first drawing of every row is finished" if all(n % cols == 0 for n in first) else (
        f"{len(first)} of the drawings are finished: the ones that already have orange and black stripes, "
        "each at the beginning of a group of drawings that look the same way")
    prompt = (
        f"EDIT Ref 1: a sheet of {len(spots)} small drawings of the same rusty robot, {lines} rows of up to {cols}, on flat "
        f"chroma green. {where}: he stands still, and under his helmet bright orange and black hazard stripes are painted "
        f"straight onto the bare steel of his neck. In all the other drawings he is {DOES[name.split('_')[0]]}, and his neck "
        "is still missing: there is an empty flat green hole between his helmet and his chest. Change ONE thing: fill every one "
        "of these green holes with his neck, painted exactly as in the finished drawing before it, seen from the same side "
        "and turned and tilted the way his body leans in that drawing. The neck is as wide as in the finished drawing: "
        "it joins the lower edge of the helmet above, the slope of the shoulders at both sides and the riveted chest plates "
        "below, in one piece, with the same thick black outline where it stands against the green. Where the hole reaches "
        "out past his shoulders, the flat green background stays. The hazard stripes are slanted, as wide, as many and at "
        f"the same slant as in the finished drawing. {PAINT[longer]} That bare metal has the very colour of the chest plates and "
        "thighs under it in the same drawing, and it is no wider than the chest under it. The orange is pure, strong, bright vermilion orange "
        "(240, 100, 10), full and even in colour, nearly free of dark speckles; the black stripes are deep black. Where an "
        "arm, a hose, a claw or a blade passes in front of the hole it stays in front of the painted neck. Where a black ribbed "
        "hose or an arm ends at the green hole, draw it on, as thick as it is, until it joins his shoulder. No green is left "
        "between helmet, shoulders and chest. Everything else stays exactly as it is in Ref 1, at the same place, the same size and the "
        "same colours: the finished drawings, helmets, blocks on top, ear discs, visors with the yellow eyes, arms, claws, "
        f"hoses, riveted chest plates, legs, outlines. {len(spots)} robots, in the same {len(spots)} places."
    )
    return {"name": name, "track": f"n45 neck-stand: his painted neck, {name}", "refs": [f"{name}.png"], "prompt": prompt}

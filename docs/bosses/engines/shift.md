# Party RPG · Shift Change

## The decision to prototype

A witness can do more than unlock a cheaper way out. What changes if the
witness knows exactly what a public statement will cost? Keep the paperwork,
crew conversations and verdicts replaceable until a quest has an owner.

[Lis Moberly and Kate Dollarhyde on companion relationships, slides 31–36](https://media.gdcvault.com/gdc2025/Slides/Moberly%26Dollarhyde_Lis%26Kate_DesigningRelationshipsHow.pdf)
distinguish an ally having a stake in a decision from their immediate reaction
and its consequences. [Obsidian’s account of designing choices](https://news.xbox.com/en-us/2025/01/24/avowed-choose-your-own-adventure-incredible-freedom/)
also describes signalling consequences before committing a decision.
In this scene, the person who volunteered to sign is the one who warns Rivet
about the foreman's collar. A pilot that always selects the first reply misses it.

## Reuse the loop

- `project/dev/field/shift/quay.gd` converts direct movement, click destinations
  and companion orders into visits on one navigable surface. One visit has a
  stable site, party member and action. Rebuild the walkable regions if the set changes.
- In `case.gd`, a specialist earns trust by doing their own job. `trial.gd` resolves
  timing, release or tracking input. Let the player take over at a narrower tolerance,
  retry, or walk away. Releasing a dialogue choice cannot accidentally operate a machine.
- `project/dev/field/evidence.gd` records each distinct source once. Two out of
  three logs support testimony. The public route also requires every source,
  an actual signer and that signer's continued willingness. A signature alone
  can buy a staff exit at the cost of the companion's trust. Two lies lose the pass.
- `lines.gd` identifies the speaker for the portrait, text and world animation.
  `verdict.gd` makes the decision. `trip.gd` stages the fallout from one tick
  counter. The same choice controls the head, disconnected lead, visor outage,
  secondary bounce, scattered hardware, oil pool and crew recoil. The camera
  follows the arc only with motion enabled.
- Preserve the cause in the adapter's report. A campaign caller may care about
  the witness, debt or broadcast even when all three routes return a win.
  These experiments never write a consequence to a save.

## Try to break it

Pick one expert, get their signature, then spend it. Next get any two records
without a witness. Finally collect all three, recruit either witness and play
the signature at the desk. Choose the deal, go back or broadcast. Check every
path with a pad and a pointer. Confirm the warned lie still fails. Automated
coverage lives in `test_studio_evidence.gd`, `test_field_harbour.gd` and
`test_field_routes.gd`. The timing, humour and willingness of a real person
to risk a friend still need a blind playtest.

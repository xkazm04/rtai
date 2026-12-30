# n45 scene-doctor: journal

- 02:47 What I saw: Athena's `city.mp4` (toner_room, no flags) shows two pairs of dark sedans with a
  second sedan standing in them, for the whole take. The hunt (`tools/fuzz`) reads the simulation
  only, without a city; the play watch reads the arena only. Nobody asks what the *picture* holds.
- The worst thing: the city draws cars from three books (sim traffic, `VehicleService.cars`, the kerb cars of
  `VehicleParked`) and nobody compares them; each book is clean by itself.
- What will be different: one command plays a scene, puts everything drawn in one list a tick and asks
  the rules of that list. One can tell by it naming that pair by itself.

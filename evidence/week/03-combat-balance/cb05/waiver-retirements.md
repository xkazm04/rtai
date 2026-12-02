# wk03 CB-05: hit_react waiver retirements for the director's register sync

Evidence: 3 fresh blind judges scored the 14 n36 weak cells on the merged tree with `--execution-open=off`
(the shipped default), each judge on its own shuffle (`judge-key.json`, `judge-scores.json`, `README.md`).
`scores_cb05.json` is an overlay on `evidence/n36/register/scores_n36.json`: the 11 blade cells with `reaction`
set to the judges' median (hit and death kept from n36). Median reaction 2 in all 11 cells (the routes2 W3
reframing lifted them after n36-react scored them at 1).

After the overlay the weak cells left are the three electro-baton locks (robot_thug, robot_gunner,
rocket_trooper, median reaction 1). Waivers this retires (`tools/enemy/waivers.json`, not edited here):

| waiver | cells that held it | after |
|---|---|---|
| patrol_cop/hit_react | katana, plasma_sword | retire |
| contractor/hit_react | katana, plasma_sword | retire |
| swat/hit_react | katana, plasma_sword | retire |
| riot_cop/hit_react | plasma_sword | retire |
| appliance_warden/hit_react | katana, plasma_sword | retire |
| rocket_trooper/hit_react | katana, plasma_sword, electro_baton | keep (the baton lock) |
| robot_thug/hit_react | electro_baton | keep |
| robot_gunner/hit_react | electro_baton | keep |

Sync: overlay `scores_cb05.json`, then `node tools/enemy/register.mjs --sync` and `--update`: 22 -> 17 waivers.

# Waves 1-4 damage rail (base e4927ff3c, average bot, 20 seeds)

Source: per seed `runs/average-<n>.result.json`, field `waves[i].damage_taken` for i = 0..3 (waves 1-4), Rivet HP lost in that wave (max HP 100). Seeds 1-3 live tree at a0942f1c3 (code = e4927ff3c); seeds 4-20 via `--rev=e4927ff3c`. Every seed reached wave 5 or later, so all 20 have all four waves.

| seed | w1 | w2 | w3 | w4 | sum | reached | death |
|---|---|---|---|---|---|---|---|
| 1 | 13.2 | 2.4 | 35.4 | 21.2 | 72.2 | 9 | shield_robot@9 |
| 2 | 7.2 | 3.6 | 11.4 | 7.2 | 29.4 | 5 | stomp@5 |
| 3 | 7.2 | 8.4 | 8.4 | 2.4 | 26.4 | 9 | shield_robot@9 |
| 4 | 4.8 | 19.2 | 21.7 | 17.7 | 63.4 | 5 | stomp@5 |
| 5 | 14.4 | 26.4 | 20.0 | 40.2 | 100.9 | 10 | stomp@10 |
| 6 | 16.8 | 10.8 | 14.6 | 27.0 | 69.2 | 5 | rocket@5 |
| 7 | 7.2 | 14.4 | 22.8 | 18.0 | 62.4 | 8 | sentry_turret@8 |
| 8 | 18.0 | 9.6 | 19.7 | 29.6 | 76.9 | 5 | stomp@5 |
| 9 | 20.4 | 6.0 | 18.9 | 38.4 | 83.7 | 10 | - |
| 10 | 9.6 | 4.8 | 2.4 | 15.6 | 32.4 | 5 | stomp@5 |
| 11 | 13.2 | 10.8 | 22.8 | 2.4 | 49.2 | 7 | sentry_turret@7 |
| 12 | 24.0 | 4.8 | 20.4 | 3.3 | 52.5 | 10 | stomp@10 |
| 13 | 9.6 | 10.8 | 6.0 | 32.1 | 58.5 | 10 | - |
| 14 | 12.0 | 9.6 | 26.4 | 47.6 | 95.7 | 6 | sentry_turret@6 |
| 15 | 8.4 | 24.0 | 13.2 | 3.6 | 49.2 | 5 | stomp@5 |
| 16 | 7.2 | 12.0 | 3.6 | 7.2 | 30.0 | 5 | stomp@5 |
| 17 | 1.2 | 15.6 | 45.1 | 26.6 | 88.5 | 5 | stomp@5 |
| 18 | 6.0 | 16.8 | 22.8 | 20.3 | 65.9 | 10 | - |
| 19 | 15.6 | 9.6 | 55.6 | 8.4 | 89.2 | 5 | stomp@5 |
| 20 | 15.6 | 9.6 | 7.8 | 9.4 | 42.4 | 9 | rocket@9 |

Sum of waves 1-4: mean 61.89, sd 22.94 (sample, n-1), n = 20.
Rail = mean x 1.15 = 71.18.

# n35 combined reaction-matrix scores

`scores_n35.json` = `evidence/n35/coverage/matrix/scores_merged.json` (n34 scores + Mulroney and the warden, lane coverage), overlaid by
`evidence/n35/react2/scores_call2.json` (the five human rows after react2 call 2, flinch on) and `evidence/n35-deaths/matrix/scores_after64.json`
(the five robot rows after lane deaths, robot deaths on). Keys `weapon/kind`, values `{hit, reaction, death}` scored 0-3. Built by the director at
integration (2026-12-01) so the register reads one file; later rows win. Overlaid at the end by `evidence/n35/splits/scores.json` (sword deaths on Mulroney and the warden, lane splits).

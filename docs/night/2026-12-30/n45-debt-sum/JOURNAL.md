# n45 debt-sum: journal

**Saw:** `debt-ratchet` red after a clean merge (e.g. ead30df40, `project/dev/scene_doctor` 1416, highest signed line 1415).
**Worst thing:** every such red costs a run, a signature and a commit, although each piece had signed what it added.
**Different:** on `int-*` the rises merged branches signed count as a sum. One can tell by replaying ead30df40 and 8963080f4: red before, ok after.
**Two ways:** (1) from the ledger lines alone, sum `to - from` per branch: lost, `from` is the baseline, so a branch cut after A counts A twice
(real lines: scene_doctor has nine branches at about 1100-1440 from 0), and shrinks are invisible. A new field `start` would fix the first, not the second.
(2) walk the integration branch's history: kept. No new field, old lines read as they are.

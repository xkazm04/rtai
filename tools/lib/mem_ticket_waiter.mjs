// One waiting run, as a process of its own, for mem_ticket.test.mjs: waits at the gate, says when it
// waits and when it passed, then stays alive like a run whose engine is working.
//   node mem_ticket_waiter.mjs <gate module url> [launches]
// The gate reads its knobs from the environment (GTAI_CAP_STATUS, GTAI_GATE_*).
const [moduleUrl, launches = '1'] = process.argv.slice(2);
const { waitForBudget } = await import(moduleUrl);
const say = (event) => process.stdout.write(`${event} ${Date.now()}\n`);

setTimeout(() => process.exit(3), 120_000); // never outlive a broken test
for (let i = 0; i < Number(launches); i++) {
  await waitForBudget({ estMB: 1200, pollMs: 100, log: () => say('waiting') });
  say('passed');
}
setInterval(() => {}, 1000);

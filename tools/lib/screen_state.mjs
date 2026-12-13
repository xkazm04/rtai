// What the screens were doing when a windowed run started, from Windows' own log: the System log's
// Kernel-Power 566 events (a "session" transition: type 0 = screens on, 1 = screens off, MonitorReason 12 = the
// idle timeout) are readable without admin. A smoke prints it under a windowed pass so a throttled presentation
// (n39 round 4: one frame in three waited ~245 ms in `present`) names the screen state it ran in, instead of a
// guess. n40 measured: screens off for idle did NOT throttle three windowed runs (2026-12-14 00:39-00:44).
//   screenState() -> {state: 'on'|'off'|null, since: ISO|null, reason: number|null, line: string}
import { execFileSync } from 'node:child_process';

const PS = `$e = Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-Power'; Id=566} -MaxEvents 1 -ErrorAction Stop
$x = [xml]$e.ToXml(); $d = @{}; foreach ($n in $x.Event.EventData.Data) { $d[$n.Name] = $n.'#text' }
'{0}|{1}|{2}' -f $e.TimeCreated.ToUniversalTime().ToString('o'), $d['NextSessionType'], $d['MonitorReason']`;

/** The pure half: one `<iso>|<type>|<reason>` line as the state. Exported for the test. */
export function parseState(text) {
  const [since, type, reason] = String(text ?? '').trim().split('|');
  if (!since || !['0', '1'].includes(type)) return { state: null, since: null, reason: null, line: 'the screens: unknown (no Kernel-Power 566 event read)' };
  const state = type === '0' ? 'on' : 'off';
  const why = Number(reason) === 12 ? ' for idle' : '';
  return { state, since, reason: Number(reason), line: `the screens: ${state}${why} since ${since.slice(0, 19).replace('T', ' ')} UTC (Windows' Kernel-Power 566)` };
}

export function screenState({ run = execFileSync } = {}) {
  if (process.platform !== 'win32') return parseState('');
  try {
    return parseState(run('powershell', ['-NoProfile', '-NonInteractive', '-Command', PS], { encoding: 'utf8', windowsHide: true, timeout: 20000, stdio: ['ignore', 'pipe', 'ignore'] }));
  } catch { return parseState(''); }
}

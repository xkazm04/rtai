// What the screens were doing when a windowed run started, from Windows' own log: the System log's
// Kernel-Power 566 events (a "session" transition: type 0 = screens on, 1 = screens off, MonitorReason 12 = the
// idle timeout) are readable without admin. A smoke prints it under a windowed pass so a throttled presentation
// (n39 round 4: one frame in three waited ~245 ms in `present`) names the screen state it ran in, instead of a
// guess. n40 measured: screens off for idle did NOT throttle three windowed runs (2026-12-14 00:39-00:44).
//   screenState() -> {state: 'on'|'off'|null, since: ISO|null, reason: number|null, line: string}
import { execFileSync } from 'node:child_process';

const PS = `$e = Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-Power'; Id=566} -MaxEvents 1 -ErrorAction Stop
$x = [xml]$e.ToXml(); $d = @{}; foreach ($n in $x.Event.EventData.Data) { $d[$n.Name] = $n.'#text' }
Add-Type -AssemblyName System.Windows.Forms
$b = [System.Windows.Forms.Screen]::AllScreens | ForEach-Object { '{0},{1},{2}x{3}' -f $_.Bounds.X, $_.Bounds.Y, $_.Bounds.Width, $_.Bounds.Height }
'{0}|{1}|{2}|{3}' -f $e.TimeCreated.ToUniversalTime().ToString('o'), $d['NextSessionType'], $d['MonitorReason'], ($b -join ';')`;

/** Is the second screen (where windowed runs go, `--position 0,1440`) still there: a screen whose bounds hold that
 *  point. A screen that sleeps long enough can drop off the desktop, and a window there lands on none. */
const holds = (screens, x, y) => screens.some(([sx, sy, w, h]) => x >= sx && y >= sy && x < sx + w && y < sy + h);

/** The pure half: one `<iso>|<type>|<reason>|<x,y,wxh;...>` line as the state. Exported for the test. */
export function parseState(text) {
  const [since, type, reason, bounds = ''] = String(text ?? '').trim().split('|');
  const screens = bounds.split(';').filter(Boolean).map((b) => b.split(/[,x]/).map(Number));
  const second = screens.length ? holds(screens, 0, 1440) : null;
  const where = second === null ? '' : `; ${screens.length} screen(s) on the desktop, ${second ? 'the second one (0,1440) among them' : 'NONE at 0,1440: a windowed run lands off every screen'}`;
  if (!since || !['0', '1'].includes(type)) return { state: null, since: null, reason: null, second, line: `the screens: unknown (no Kernel-Power 566 event read)${where}` };
  const state = type === '0' ? 'on' : 'off';
  const why = Number(reason) === 12 ? ' for idle' : '';
  return { state, since, reason: Number(reason), second, line: `the screens: ${state}${why} since ${since.slice(0, 19).replace('T', ' ')} UTC (Windows' Kernel-Power 566)${where}` };
}

export function screenState({ run = execFileSync } = {}) {
  if (process.platform !== 'win32') return parseState('');
  try {
    return parseState(run('powershell', ['-NoProfile', '-NonInteractive', '-Command', PS], { encoding: 'utf8', windowsHide: true, timeout: 20000, stdio: ['ignore', 'pipe', 'ignore'] }));
  } catch { return parseState(''); }
}

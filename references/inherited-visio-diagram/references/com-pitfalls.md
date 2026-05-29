# Visio COM on Windows PowerShell 5.1 — pitfalls and the fixes baked into the script

These are the failures hit while building this skill. `make_visio.ps1` already
avoids all of them. Read this only when extending the script or debugging.

## 1. Hang #1 — invisible app retry-spins forever (the worst trap)
**Symptom:** script reaches the first `DrawRectangle`/`Export`, then one
PowerShell process pins ~100% CPU indefinitely while Visio sits idle and
"Responding". Output stops at one log line; no error.
**Cause:** with `$visio.Visible = $false`, the out-of-process Visio does not pump
its COM message queue. Calls return `RPC_E_CALL_REJECTED` / `SERVERCALL_RETRYLATER`
and COM's default behavior retries in a tight loop.
**Fix (in script):** `$visio.Visible = $true`. Do not set it false.

## 2. Hang #2 — `| Out-Null` enumerates COM objects
**Symptom:** a drawing call piped to `Out-Null` hangs.
**Cause:** PS 5.1 `Out-Null` tries to enumerate the piped object; a COM Shape
can stall this.
**Fix (in script):** primitives assign COM handles to locals and return nothing;
no `| Out-Null` on COM-returning calls. If you must discard, use `$x = ...` not
`| Out-Null`.

## 3. Hang #3 — `Page.Export()` to PNG blocks/spins
**Symptom:** everything draws and `SaveAs` succeeds, then `Export` never returns.
**Cause:** same RPC rejection during heavy render; and an invisible reopened doc
blocks on a hidden "open" dialog.
**Fix (in script):** never call COM `Export`. The preview PNG is rasterized from
the `docProps/thumbnail.emf` already embedded in the saved .vsdx, using
System.Drawing — no COM, never hangs. (Thumbnail is layout-resolution only;
open the .vsdx in Visio for crisp text.)

## 4. Mojibake — Chinese in a .ps1 read as the system codepage
**Symptom:** parser errors full of garbled characters ("閸╄桨绨...").
**Cause:** PS 5.1 reads a BOM-less UTF-8 .ps1 as GBK.
**Fix (in script):** `make_visio.ps1` is ASCII-only. All Unicode text lives in the
JSON spec, read via `[System.IO.File]::ReadAllText($path, UTF8Encoding)`, which
decodes UTF-8 correctly with or without a BOM. **Never put Chinese in the .ps1.**
If you ever must, save it UTF-8 **with BOM**.

## 5. Fonts — collection only supports Item(index)
**Symptom:** `Fonts.ItemU("name")` throws on this build.
**Fix (in script):** `FontId` loops `Fonts.Item($i)` 1..Count matching `.Name`,
returns 0 (Visio default) if not found.

## 6. ShapeSheet cells — units and names
- Geometry / sizes: write `.ResultIU` with a number in **internal inches**
  (PageWidth, margins, LineWeight, Char.Size). pt → inch is `value/72`.
- Colors / patterns / font id / arrow ends: write `.FormulaU` with a string
  (`"RGB(0,0,0)"`, `"2"`, `"4"`, `"$fontId"`).
- Text margins are `LeftMargin/RightMargin/TopMargin/BottomMargin` (NOT `TxtMargin*`).
- Mixing these up throws "Unexpected token"/formula errors, not hangs.

## 7. Leftover invisible Visio processes
A crashed run can leave a windowless `VISIO.EXE`. It can lock the output file.
Before re-running, kill stray instances — but match on the **script path**, and
exclude the current PID, or the kill command matches its own command line and
self-terminates:
```powershell
$me=$PID
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like '*make_visio.ps1*' -and $_.ProcessId -ne $me } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```
Do NOT blanket-kill `VISIO.EXE` if the user may have Visio open with other work.

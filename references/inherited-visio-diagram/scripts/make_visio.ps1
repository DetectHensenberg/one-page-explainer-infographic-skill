# make_visio.ps1 - Build a native, editable Visio .vsdx from a JSON spec.
# ASCII-ONLY BY DESIGN: never put non-ASCII text in this file. All Chinese /
# Unicode content lives in the JSON spec, which is read as UTF-8 below. This is
# what keeps Windows PowerShell 5.1 from mojibake-ing the script.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File make_visio.ps1 -Spec spec.json -Out diagram.vsdx
param(
    [Parameter(Mandatory=$true)][string]$Spec,
    [Parameter(Mandatory=$true)][string]$Out
)
$ErrorActionPreference = "Stop"
function L($m){ Write-Host "[visio] $m" }

if(-not (Test-Path $Spec)){ throw "Spec file not found: $Spec" }

# Read the spec as UTF-8 explicitly. [System.IO.File]::ReadAllText with a UTF8
# encoder decodes raw UTF-8 bytes correctly whether or not a BOM is present, so
# specs written by any editor/agent work without an encoding step.
$json = [System.IO.File]::ReadAllText($Spec, (New-Object System.Text.UTF8Encoding($false)))
$cfg  = $json | ConvertFrom-Json

$pageW = 13.333; $pageH = 7.5
if($cfg.page){
    if($cfg.page.width){  $pageW = [double]$cfg.page.width }
    if($cfg.page.height){ $pageH = [double]$cfg.page.height }
}

L "launch Visio"
$visio = New-Object -ComObject Visio.Application
# CRITICAL: keep the app visible. An out-of-process Visio that is NOT visible
# does not pump its COM message queue, so calls that get RPC_E_CALL_REJECTED
# retry-spin the PowerShell thread forever (100% CPU, never returns).
$visio.Visible = $true
try { $visio.AlertResponse = 7 } catch {}

$doc  = $visio.Documents.Add("")
$page = $visio.ActivePage
$page.PageSheet.CellsU("PageWidth").ResultIU  = $pageW
$page.PageSheet.CellsU("PageHeight").ResultIU = $pageH
L ("page {0} x {1} in" -f $pageW, $pageH)

# Visio font collection in this build only supports Item(index); resolve by name.
function FontId([string]$name){
    if([string]::IsNullOrEmpty($name)){ return 0 }
    for($i=1; $i -le $doc.Fonts.Count; $i++){
        if($doc.Fonts.Item($i).Name -eq $name){ return $doc.Fonts.Item($i).ID }
    }
    return 0
}
$ftTitle = 0; $ftNormal = 0; $ftNote = 0
if($cfg.fonts){
    if($cfg.fonts.title){  $ftTitle  = FontId $cfg.fonts.title }
    if($cfg.fonts.normal){ $ftNormal = FontId $cfg.fonts.normal }
    if($cfg.fonts.note){   $ftNote   = FontId $cfg.fonts.note }
}
L ("fonts title={0} normal={1} note={2}" -f $ftTitle, $ftNormal, $ftNote)

# --- primitives (direct cell writes; never wrap COM calls or pipe them) -------
# Use ResultIU for geometric / size values (internal inches), FormulaU for
# colors, patterns, font id and arrow ends. pt -> inch is value/72.
function DrawText($x,$y,$w,$h,$t,$fid,$pt,$bold,$align){
    $s = $page.DrawRectangle($x, $y, $x+$w, $y+$h)
    $s.Text = [string]$t
    $s.CellsU("LinePattern").FormulaU  = "0"
    $s.CellsU("FillPattern").FormulaU  = "0"
    $s.CellsU("Char.Font").FormulaU    = "$fid"
    $s.CellsU("Char.Size").ResultIU    = $pt/72
    $s.CellsU("Char.Color").FormulaU   = "RGB(0,0,0)"
    $s.CellsU("Char.Style").FormulaU   = "$bold"      # 0 = normal, 1 = bold
    $s.CellsU("Para.HorzAlign").FormulaU = "$align"   # 0 left, 1 center, 2 right
    $s.CellsU("VerticalAlign").FormulaU  = "1"
    $s.CellsU("LeftMargin").ResultIU   = 0.03
    $s.CellsU("RightMargin").ResultIU  = 0.03
    $s.CellsU("TopMargin").ResultIU    = 0.02
    $s.CellsU("BottomMargin").ResultIU = 0.02
}

function DrawBox($b){
    $x=[double]$b.x; $y=[double]$b.y; $w=[double]$b.w; $h=[double]$b.h
    $r = $page.DrawRectangle($x, $y, $x+$w, $y+$h)
    $r.Text = ""
    $fill = "RGB(248,248,248)"; if($b.fill){ $fill = [string]$b.fill }
    $r.CellsU("FillForegnd").FormulaU = $fill
    $r.CellsU("LineColor").FormulaU   = "RGB(0,0,0)"
    $r.CellsU("LineWeight").ResultIU  = 1.5/72
    $r.CellsU("Rounding").ResultIU    = 0.07
    $ts = 10.5; if($b.titleSize){ $ts = [double]$b.titleSize }
    $bs = 8.4;  if($b.bodySize){  $bs = [double]$b.bodySize }
    $ba = 1;    if($b.bodyAlign -ne $null){ $ba = [int]$b.bodyAlign }
    if($b.title){ DrawText ($x+0.10) ($y+$h-0.42) ($w-0.20) 0.30 $b.title $ftNormal $ts 1 1 }
    $body = ""
    if($b.lines){ $body = ((@($b.lines)) -join "`n") }
    if($body -ne ""){ DrawText ($x+0.12) ($y+0.13) ($w-0.24) ($h-0.55) $body $ftNormal $bs 0 $ba }
}

function DrawArrow($a){
    $l = $page.DrawLine([double]$a.x1, [double]$a.y1, [double]$a.x2, [double]$a.y2)
    $l.CellsU("LineColor").FormulaU = "RGB(0,0,0)"
    $lw = 1.2; if($a.weight){ $lw = [double]$a.weight }
    $l.CellsU("LineWeight").ResultIU = $lw/72
    $arrow = "4"; if($a.endArrow){ $arrow = [string]$a.endArrow }
    $l.CellsU("EndArrow").FormulaU = $arrow
    if($a.dashed){ $l.CellsU("LinePattern").FormulaU = "2" }
}

# --- render -------------------------------------------------------------------
if($cfg.title){
    DrawText 0.3 ($pageH-0.42) ($pageW-0.6) 0.32 $cfg.title $ftTitle 18 1 1
}
if($cfg.subtitle){
    DrawText (($pageW-4.6)/2) ($pageH-0.70) 4.6 0.22 $cfg.subtitle $ftNote 8.5 0 1
}
L ("boxes={0}" -f @($cfg.boxes).Count)
foreach($b in @($cfg.boxes)){ if($b){ DrawBox $b } }
L ("arrows={0}" -f @($cfg.arrows).Count)
foreach($a in @($cfg.arrows)){ if($a){ DrawArrow $a } }
foreach($t in @($cfg.texts)){
    if($t){
        $fid = $ftNormal
        if($t.font -eq "title"){ $fid = $ftTitle } elseif($t.font -eq "note"){ $fid = $ftNote }
        $sz = 9.0; if($t.size){ $sz = [double]$t.size }
        $bd = 0;   if($t.bold){ $bd = 1 }
        $al = 1;   if($t.align -ne $null){ $al = [int]$t.align }
        DrawText ([double]$t.x) ([double]$t.y) ([double]$t.w) ([double]$t.h) $t.text $fid $sz $bd $al
    }
}
if($cfg.footer){
    DrawText (($pageW-7.0)/2) 0.34 7.0 0.22 $cfg.footer $ftNote 7.2 0 1
}

# --- save (vsdx is the deliverable; written before any risky step) ------------
$full = [System.IO.Path]::GetFullPath($Out)
$dir  = Split-Path $full
if($dir -and -not (Test-Path $dir)){ New-Item -ItemType Directory -Force -Path $dir | Out-Null }
if(Test-Path $full){ Remove-Item -Force $full }
[void]($doc.SaveAs($full))
[void]($doc.Close())
[void]($visio.Quit())
L "saved $full"

# --- auto preview from the thumbnail Visio embeds (NO COM -> never hangs) ------
# COM Export() to PNG can retry-spin/block, so QA preview is rasterized from the
# docProps/thumbnail.emf inside the saved package instead. Layout-level only;
# open the .vsdx in Visio for crisp text.
$png = [System.IO.Path]::ChangeExtension($full, ".preview.png")
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem | Out-Null
    Add-Type -AssemblyName System.Drawing | Out-Null
    $zip = [System.IO.Compression.ZipFile]::OpenRead($full)
    $e = $zip.Entries | Where-Object { $_.FullName -eq 'docProps/thumbnail.emf' }
    if($e){
        $emf = [System.IO.Path]::ChangeExtension($full, ".thumb.emf")
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($e, $emf, $true)
        $zip.Dispose()
        $img = [System.Drawing.Image]::FromFile($emf)
        $W = 1600; $H = [int]($W * $pageH / $pageW)
        $bmp = New-Object System.Drawing.Bitmap($W, $H)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.Clear([System.Drawing.Color]::White)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($img, (New-Object System.Drawing.Rectangle(0,0,$W,$H)))
        $g.Dispose(); $img.Dispose()
        $bmp.Save($png, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
        Remove-Item -Force $emf
        L "preview $png"
    } else {
        $zip.Dispose()
        L "preview skipped: no embedded thumbnail"
    }
} catch {
    L ("preview skipped: " + $_.Exception.Message)
}

Write-Host ("RESULT_VSDX=" + $full)
Write-Host ("RESULT_PNG="  + $png)
L "DONE"

$ErrorActionPreference='Stop'
Write-Host 'TalerCheker | Minecraft Fast 1.7' -Fore Cyan
Write-Host 'Minecraft Java, Baritone, mods, versions, logs, config, агенты JVM и DLL.'
Write-Host 'Отчёт с путями остаётся на ПК. Ctrl+C для остановки.'
if((Read-Host 'Введите YES для согласия') -ne 'YES'){return}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$cl=@{'meteordevelopment/meteorclient'='Meteor Client';'net/ccbluex/liquidbounce'='LiquidBounce';'net/wurstclient'='Wurst';'keystrokesmod'='KeystrokesMod (возможен Raven)';'ravenweave'='RavenWeave';'org/bleachhack'='BleachHack';'com/mrzak34/thunderhack'='ThunderHack';'baritone'='Baritone'}
$re='(?i)(?<![a-z])(vape(?:lite|v?4)?|raven[-_. ]?(?:b\+{1,2}|b3|bplus|bplusplus|weave|xd|bs)|drip[-_. ]?lite|dreamclient|entropyclient|whiteoutclient|slinky|liquidbounce|meteor[-_. ]?client|wurst(?:client)?|aristois|impactclient|futureclient|riseclient|novoline|sigma5|thunderhack|bleachhack|inertiaClient|baritone|doomsday|impact|huzuni|skillclient|inertia|ares|sigma|meteor|nurik|nursultan|celestial|celka|expensive|neverhook|excellent|vexside|wexside|wildclient|minced|deadcode|akrien|akr|jigsaw|future|jessica|dreampool|norules|konas|richclient|rusherhack|moonhack|nightmare|ricardo|extazyy|troxill|antileak|arbuz|fuzeclient|wisefolder|flauncher|Feather|delta|venus|ForgeHax|clientcommands|DiamondSim|Haruka|Blade|Hackclient|Fluger|Exloader|spambot|CleanCut|KAMI|Phobos|SalHack|Seppuku|TrollHack|SystemDLS|nightware|extazy|troxil)(?![a-z])'
$cs='(?i)(?:^|/)(meteordevelopment/meteorclient|net/ccbluex/liquidbounce|net/wurstclient|keystrokesmod|ravenweave|org/bleachhack|com/mrzak34/thunderhack|baritone)/'
$ft='(?i)(?:^|/)(KillAura|AimAssist|AutoClicker|TriggerBot|HitBoxes|VelocityHack|AutoCrystal|ReachHack|ChestStealer|ScaffoldWalk)(?:\$[^/]*)?\.class$'
$out=Join-Path $env:TEMP ('Taler-Fast-'+[guid]::NewGuid().ToString('N')+'.txt')
$ht=0
$sk=0
$n=0
$jar=0
function Hit($key,$place){
$script:ht++
$row=('[СОВПАДЕНИЕ] '+$key+' | '+$place) -replace '[\p{Cc}\p{Cf}]','?'
Write-Host $row -ForegroundColor Yellow
Add-Content -LiteralPath $out -Value $row -Encoding UTF8
}
$rs=@((Join-Path $env:APPDATA '.minecraft'));$tm=[Diagnostics.Stopwatch]::StartNew();$gm=0
$cmds=@{}
try{
foreach($x in Get-CimInstance Win32_Process -Filter 'Name=''java.exe'' OR Name=''javaw.exe'' OR Name=''javaws.exe''' -Property ProcessId,CommandLine){$cmds[[string]$x.ProcessId]=$x.CommandLine}
}catch{Write-Host 'CIM недоступен. Поиск по окнам.'}
$ss=(Get-Process -Id $PID).SessionId
$java=@(Get-Process -Name java,javaw,javaws -ErrorAction SilentlyContinue | Where-Object {$_.SessionId -eq $ss})
$game=@($java | Where-Object {$cmds[[string]$_.Id] -match 'net\.minecraft\.client\.main\.Main|KnotClient|--gameDir|--launchTarget\s+\S*client|net\.minecraft\.launchwrapper\.Launch|org\.(multimc|prismlauncher)\.EntryPoint' -or ($_.MainWindowTitle -match 'Minecraft|Lunar Client|Badlion Client|LabyMod' -and $_.MainWindowTitle -notmatch 'Launcher')})
if(!$game.Count -and $java.Count){
foreach($p in $java){Write-Host ($p.Id.ToString()+' '+$p.ProcessName+' '+$p.MainWindowTitle)}
$id=Read-Host 'PID игры из списка или Enter для пропуска'
$game=@($java | Where-Object {[string]$_.Id -eq $id.Trim()})
}
if(!$game.Count){$sk++;Write-Host 'Игра не распознана. Java и DLL не проверены.'}
foreach($p in $game){
$gm++
$tag='Minecraft PID '+$p.Id
$cmd=$cmds[[string]$p.Id]
if([string]$cmd -match '--gameDir(?:=|\s+)(?:\x22([^\x22]+)\x22|(\S+))'){
$path=$Matches[1]
if(!$path){$path=$Matches[2]}
if($path -match '^[a-z]:[\\/]'){$rs+=$path.TrimEnd([char]92,[char]47)}
}
if(!$cmd){$sk++;Write-Host ($tag+' параметры недоступны')}
foreach($m in [regex]::Matches([string]$cmd,'(?i)(?:^|[\s\x22])-(javaagent|agentpath|agentlib):')){Hit ('Агент JVM: '+$m.Groups[1].Value) $tag}
try{
$mods=$p.Modules
if(!$mods.Count){throw 'empty'}
Write-Host ($tag+' модулей: '+$mods.Count)
foreach($mod in $mods){
if($mod.ModuleName -match $re){Hit ('Имя: '+$Matches[1]) ($tag+' DLL '+$mod.ModuleName)}elseif($mod.FileName -match '\\(Temp|Downloads)\\'){Hit ('Проверить DLL из '+$Matches[1]) ($tag+' '+$mod.ModuleName)}
}
}catch{$sk++;Write-Host ($tag+' модули недоступны')}
}
$rx=[regex]::new($re,8);$ok=0
foreach($root in ($rs | Sort-Object -Unique)){
if(!(Test-Path -LiteralPath $root -PathType Container)){continue}
$ok++
Write-Host ('Minecraft: '+$root)
foreach($hi in 'baritone','config\baritone','config\baritone.json','libraries\baritone','libraries\cabaletta\baritone'){
if(Test-Path -LiteralPath (Join-Path $root $hi) -ErrorAction SilentlyContinue){Hit 'Baritone: след установки' (Join-Path $root $hi)}
}
$ds=[Collections.Generic.Stack[string]]::new()
foreach($sub in 'mods','versions','logs','config','baritone'){$n=0;$pr=$sk
$dir=Join-Path $root $sub
if(Test-Path -LiteralPath $dir){$ds.Push($dir)}
while($ds.Count){
$dir=$ds.Pop()
try{
$d=[IO.DirectoryInfo]::new($dir)
if($d.Attributes -band 0x401400){$sk++;continue}
$it=$d.GetFileSystemInfos()
}catch{$sk++;continue}
foreach($f in $it){
if($f.Attributes -band 0x401400){$sk++;continue}
if($f -is [IO.DirectoryInfo]){$ds.Push($f.FullName);continue}
if($sub -eq 'baritone'){$n++;if($f.Name -eq 'settings.txt'){Hit 'Baritone settings' $f.FullName};continue}
if($sub -in 'logs','config'){
if($sub -eq 'logs' -and $f.Name -notmatch '\.log(\.gz)?$'){continue}
if($sub -eq 'config' -and $f.Extension -notin '.json','.json5','.cfg','.toml','.txt','.yml','.yaml','.properties','.ini','.conf','.xml','.hocon'){continue}
if($f.Name -match $re){Hit $Matches[1] $f.FullName}
try{
$x=$f.Open([IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::ReadWrite)
try{
if($f.Extension -eq '.gz'){$x=[IO.Compression.GZipStream]::new($x,[IO.Compression.CompressionMode]::Decompress)}
$t=[IO.StreamReader]::new($x)
$sn=@{}
$len=0
while(!$t.EndOfStream){
$l=$t.ReadLine()
$len+=$l.Length+1
if($len -gt 16MB){$sk++;break}
if($l -match '\[CHAT\]'){continue}
foreach($m in $rx.Matches($l)){$sn[$m.Value]=1}
}
foreach($k in $sn.Keys){Hit ('Текст: '+$k) $f.FullName}
$n++
}finally{$x.Dispose()}
}catch{$sk++}
continue
}


if($f.Extension -notin '.jar','.zip','.dll','.exe'){continue}
if($f.Name -match $re){Hit ('Имя: '+$Matches[1]) $f.FullName}
if($f.Extension -in '.dll','.exe'){$n++;Hit 'Проверить файл игры' $f.FullName;continue}
if($f.Length -gt 256MB){$sk++;continue}
try{
$z=[IO.Compression.ZipFile]::OpenRead($f.FullName)
try{
$ks=@{}
foreach($e in $z.Entries){
$name=$e.FullName
if($name -match '(?:^|/)baritone[^/]*\.jar$'){$ks['Baritone JAR']=$name}
if(!$name.EndsWith('.class',[StringComparison]::OrdinalIgnoreCase)){continue}
if($name -match $cs){$ks[$cl[$Matches[1]]]=$Matches[1]}
if($e.Name -match $ft){$ks[$Matches[1]]=$e.Name}
}
$jar++;$n++
}finally{$z.Dispose()}
}catch{$sk++;continue}
foreach($k in $ks.Keys){Hit ($k+' | '+$ks[$k]) $f.FullName}
}
}
Write-Host ('[SCAN] '+$sub+' | файлов: '+$n+' | пропусков: '+($sk-$pr))
}}
if(!$ok){Write-Host 'Папка игры не найдена';$sk++}
$sum='Игр: '+$gm+' | JAR/ZIP: '+$jar+' | совпадений: '+$ht+' | пропусков: '+$sk+' | мс: '+$tm.ElapsedMilliseconds
Write-Host $sum -Fore Cyan
if($ht){Add-Content -LiteralPath $out -Value $sum -Encoding UTF8;Write-Host ('Совпадения не доказывают использование. Отчёт: '+$out)}

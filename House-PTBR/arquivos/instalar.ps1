param([switch]$Desinstalar)
# Tradução PT-BR para House (Bark Bark Games) - instalador
# Não distribui o jogo: aplica só as diferenças em cima do House.exe original (versão 1.5.1 da Steam).

$ErrorActionPreference = 'Stop'
$ORIG = '3A3AC4C7CD40CA5B513268CD613045E3BC8618287D4A2C84197FC21502F25B51'
$NOVO = '7BBE5317CCA67088C9F20734670200ABCB1AC70B7449F620FA1DAF09E7642974'
$aqui = Split-Path -Parent $MyInvocation.MyCommand.Path
$pacote = Split-Path -Parent $aqui

function Hash($p) { (Get-FileHash -Algorithm SHA256 -LiteralPath $p).Hash }
function Ok($m)   { Write-Host $m -ForegroundColor Green }
function Aviso($m){ Write-Host $m -ForegroundColor Yellow }
function Erro($m) { Write-Host $m -ForegroundColor Red }

function Achar-Jogo {
    $cands = @($pacote, (Split-Path -Parent $pacote))
    $steam = $null
    try { $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath } catch {}
    if ($steam) {
        $libs = @($steam)
        $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            foreach ($m in (Select-String -LiteralPath $vdf -Pattern '"path"\s+"([^"]+)"')) {
                $libs += ($m.Matches[0].Groups[1].Value -replace '\\\\', '\')
            }
        }
        foreach ($l in $libs) { $cands += (Join-Path $l 'steamapps\common\House') }
    }
    foreach ($c in $cands) {
        if ($c -and (Test-Path -LiteralPath (Join-Path $c 'House.exe'))) { return $c }
    }
    Aviso 'Não achei a pasta do House automaticamente.'
    Write-Host 'Na Steam: botão direito no House > Gerenciar > Ver arquivos locais, e copie o endereço da pasta.'
    $r = (Read-Host 'Cole aqui o caminho da pasta do jogo').Trim('"', ' ')
    if ($r -and (Test-Path -LiteralPath (Join-Path $r 'House.exe'))) { return $r }
    throw 'House.exe não encontrado nessa pasta.'
}

# arquivos de imagem/fonte que a tradução substitui (caminho relativo à pasta do jogo)
$assets = Get-ChildItem -LiteralPath (Join-Path $aqui 'assets') -Recurse -File |
          ForEach-Object { $_.FullName.Substring($aqui.Length + 1) }

try {
    $jogo = Achar-Jogo
    Write-Host "Pasta do jogo: $jogo"
    $exe = Join-Path $jogo 'House.exe'
    $bak = Join-Path $jogo '_backup_traducao'

    if ($Desinstalar) {
        if (-not (Test-Path -LiteralPath $bak)) {
            Aviso 'Não achei o backup da tradução (_backup_traducao).'
            Write-Host 'Use na Steam: botão direito no House > Propriedades > Arquivos instalados > Verificar integridade dos arquivos.'
            exit 1
        }
        Get-ChildItem -LiteralPath $bak -Recurse -File | ForEach-Object {
            $rel = $_.FullName.Substring($bak.Length + 1)
            Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $jogo $rel) -Force
        }
        if ((Hash $exe) -eq $ORIG) {
            Remove-Item -LiteralPath $bak -Recurse -Force
            Ok 'Tradução removida. O jogo voltou ao original (inglês).'
        } else {
            Aviso 'Arquivos restaurados, mas o House.exe não bate com o original. Se der problema, verifique a integridade dos arquivos na Steam.'
        }
        exit 0
    }

    $h = Hash $exe
    if ($h -eq $NOVO) { Ok 'A tradução já está instalada neste jogo.'; exit 0 }
    if ($h -ne $ORIG) {
        Erro 'Este House.exe não é a versão esperada (1.5.1 da Steam).'
        Write-Host 'Se o jogo foi atualizado, esta versão da tradução ainda não é compatível.'
        Write-Host 'Se você já tinha mexido no exe, verifique a integridade dos arquivos na Steam e rode de novo.'
        exit 1
    }

    # backup dos originais (só na primeira vez)
    New-Item -ItemType Directory -Force -Path $bak | Out-Null
    foreach ($rel in @('House.exe') + $assets) {
        $src = Join-Path $jogo $rel; $dst = Join-Path $bak $rel
        if ((Test-Path -LiteralPath $src) -and -not (Test-Path -LiteralPath $dst)) {
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
            Copy-Item -LiteralPath $src -Destination $dst
        }
    }

    # aplica o patch: [HPTBR1\0\0][tam. original u64][tam. novo u64][n u32] n*([offset u32][len u32][bytes]) + resto
    $o = [IO.File]::ReadAllBytes($exe)
    $p = [IO.File]::ReadAllBytes((Join-Path $aqui 'House.exe.ptbr-patch'))
    if ([Text.Encoding]::ASCII.GetString($p, 0, 6) -ne 'HPTBR1') { throw 'Arquivo de patch inválido.' }
    $origLen = [BitConverter]::ToUInt64($p, 8)
    $newLen  = [BitConverter]::ToUInt64($p, 16)
    $n       = [BitConverter]::ToUInt32($p, 24)
    if ([uint64]$o.Length -ne $origLen) { throw 'Tamanho do House.exe inesperado.' }
    $out = New-Object byte[] ([int]$newLen)
    [Array]::Copy($o, 0, $out, 0, $o.Length)
    $pos = 28
    for ($i = 0; $i -lt $n; $i++) {
        $off = [int][BitConverter]::ToUInt32($p, $pos)
        $len = [int][BitConverter]::ToUInt32($p, $pos + 4)
        $pos += 8
        [Array]::Copy($p, $pos, $out, $off, $len)
        $pos += $len
    }
    [Array]::Copy($p, $pos, $out, $o.Length, $p.Length - $pos)

    $tmp = "$exe.novo"
    [IO.File]::WriteAllBytes($tmp, $out)
    if ((Hash $tmp) -ne $NOVO) { Remove-Item -LiteralPath $tmp -Force; throw 'O resultado não conferiu. Nada foi alterado.' }
    Move-Item -LiteralPath $tmp -Destination $exe -Force

    foreach ($rel in $assets) {
        $dst = Join-Path $jogo $rel
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dst) | Out-Null
        Copy-Item -LiteralPath (Join-Path $aqui $rel) -Destination $dst -Force
    }
    Ok 'Tradução instalada! Pode abrir o House pela Steam.'
    Write-Host 'Para remover, use o DESINSTALAR.bat.'
}
catch {
    Erro ("Erro: " + $_.Exception.Message)
    exit 1
}

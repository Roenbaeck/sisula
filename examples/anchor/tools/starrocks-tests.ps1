<#
    Runs the StarRocks tests from here on a StarRocks server in a GitHub codespace on this repository, through the gh CLI:
    the golden SQL of the starrocks-* models and the folder starrocks-tests are copied into the codespace, and
    starrocks-tests/run.sh is run there. It runs the suites of the PostgreSQL and Snowflake tests, with the same rows and
    the same expectations: what the perspectives show (perspectives-uni, -bi, -crt), what the natural keys give (keys-uni,
    -bi, -crt), what the integrity checks find (integrity-bi, -crt, decisive-crt), and whether every model deploys (deploy;
    the models with the original naming are KNOWN to fail, as on every database). Each suite empties the server first. It
    prints the result of every check and exits 1 if a check failed.

    The server is made by starrocks-tests/server.sh (one frontend and two backends of StarRocks 4.1.8). It is in the
    codespace's /tmp, which a stop of the codespace empties: -Server makes it first. A codespace is made with
      gh codespace create -R Roenbaeck/sisula -b master -m standardLinux32gb
    The SQL that is run is the golden output, so regenerate it first when Anchor's templates have changed
    (regenerate-golden.ps1 -Variant starrocks-distinct,starrocks-distinct-bi,...).

    Usage:
      starrocks-tests.ps1 -Codespace <name> [-Suite perspectives-uni,...,deploy] [-Server]
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)] [string] $Codespace,
    [string[]] $Suite,
    [switch] $Server
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$Suite = @($Suite | ForEach-Object { $_ -split ',' } | Where-Object { $_ })
$work = Join-Path ([IO.Path]::GetTempPath()) ('starrocks-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    # the golden SQL of the StarRocks models and the tests, as a tar that tar.exe (in Windows since 10) makes
    $tar = Join-Path $work 'starrocks-tests.tar'
    $items = @(Get-ChildItem (Join-Path $root 'golden') -Directory -Filter 'starrocks-*' | ForEach-Object { "golden/$($_.Name)/_full.sql" }) + @('starrocks-tests')
    & tar.exe -cf $tar -C $root @items
    if ($LASTEXITCODE -ne 0) { throw 'tar could not pack the tests' }
    Push-Location $work
    try {
        # -e: without it gh quotes the remote path, and the scp of Windows takes the quotes to be part of the name
        & gh codespace cp -e -c $Codespace 'starrocks-tests.tar' 'remote:/tmp/starrocks-tests.tar'
        if ($LASTEXITCODE -ne 0) { throw "the tests could not be copied into the codespace $Codespace" }
    } finally { Pop-Location }
    # the scripts are run by bash, which a carriage return at the end of a line breaks
    $remote = 'rm -rf /tmp/starrocks-tests && mkdir -p /tmp/starrocks-tests && cd /tmp/starrocks-tests && tar xf /tmp/starrocks-tests.tar && sed -i ''s/\r$//'' starrocks-tests/*.sh'
    if ($Server) { $remote += ' && bash starrocks-tests/server.sh' }
    $remote += ' && bash starrocks-tests/run.sh ' + ($Suite -join ' ')
    & gh codespace ssh -c $Codespace -- $remote
    $exit = $LASTEXITCODE
} finally {
    Remove-Item -Recurse -Force $work
}
exit $exit

[CmdletBinding()]
param(
    [string]$Python = 'python',
    [Parameter(Mandatory=$true)][string]$MakeAppx,
    [string]$IdentityFile
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$storeRoot = Join-Path $root 'release-store'
$workRoot = Join-Path $root 'packaging\build-store'
$payloadDir = Join-Path $storeRoot 'MyLittlePetPlus'
# PyInstaller may replace its own output. Its destinations are fixed inside this repository.
foreach ($destination in @($storeRoot, $workRoot, $payloadDir)) {
    if (-not ([IO.Path]::GetFullPath($destination).StartsWith($root + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase))) {
        throw 'Build destination escaped repository'
    }
}
$packer = (Resolve-Path -LiteralPath $MakeAppx).Path
if ((Split-Path -Leaf $packer) -ine 'makeappx.exe') {
    throw 'MakeAppx path must point to makeappx.exe from the Windows SDK.'
}
$signature = Get-AuthenticodeSignature -LiteralPath $packer
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notmatch 'O=Microsoft Corporation') {
    throw 'Use the valid Microsoft-signed MakeAppx.exe from the Windows SDK.'
}
if ($IdentityFile) {
    if (-not (Test-Path -LiteralPath $IdentityFile -PathType Leaf)) {
        throw "Identity file not found: $IdentityFile"
    }
    $IdentityFile = (Resolve-Path -LiteralPath $IdentityFile).Path
}
Push-Location $root
try {
    if (Test-Path -LiteralPath $payloadDir) {
        Remove-Item -LiteralPath $payloadDir -Recurse -Force
    }
    & $Python -m PyInstaller --clean --noconfirm --distpath $storeRoot --workpath $workRoot (Join-Path $PSScriptRoot 'MyLittlePetPlusStore.spec')
    if ($LASTEXITCODE -ne 0) { throw 'PyInstaller build failed' }
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
    $stage = Join-Path $storeRoot ('stage-' + $stamp)
    $prepareArgs = @((Join-Path $PSScriptRoot 'prepare_store.py'), '--payload', $payloadDir, '--stage', $stage)
    if ($IdentityFile) {
        $prepareArgs += @('--identity', $IdentityFile)
        $package = Join-Path $storeRoot ('UNSIGNED-STORE-CANDIDATE-' + $stamp + '.msix')
    } else {
        $prepareArgs += '--preview'
        $package = Join-Path $storeRoot ('NOT-FOR-SUBMISSION-Plus-Preview-' + $stamp + '.msix')
    }
    & $Python @prepareArgs
    if ($LASTEXITCODE -ne 0) { throw 'MSIX staging failed' }
    & $packer pack /d $stage /p $package /o
    if ($LASTEXITCODE -ne 0) { throw 'MakeAppx schema/packaging validation failed' }
    & $Python (Join-Path $PSScriptRoot 'verify_store_package.py') $package ($stage + '-inventory.json')
    if ($LASTEXITCODE -ne 0) { throw 'Packaged file verification failed' }
    Write-Output "Prepared only: $package"
    Write-Output 'Not signed, installed, submitted or published. Store certification and installed testing remain.'
} finally {
    Pop-Location
}

param(
    [Parameter(Mandatory)][string]$Key,
    [Parameter(Mandatory)][string[]]$Tools,
    [string]$SourceDir = '.',
    [string]$BuildDir = 'build'
)
$ErrorActionPreference = 'Stop'
$identity = @('cmake') + $Tools | ForEach-Object {
    $exe = (Get-Command $_.Trim() -ErrorAction Stop).Source
    "$exe|$((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash)"
}
$identity += @($Key, $PSVersionTable.Platform, [Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString(),
    (Resolve-Path $SourceDir).Path, [IO.Path]::GetFullPath($BuildDir))
if (Test-Path /etc/os-release) { $identity += Get-Content /etc/os-release -Raw }
$identity += 'ImageOS','ImageVersion','CPATH','CPLUS_INCLUDE_PATH','C_INCLUDE_PATH','LIBRARY_PATH','SDKROOT','INCLUDE','LIB','LIBPATH','CC','CXX','CFLAGS','CXXFLAGS','CPPFLAGS','LDFLAGS','CL','_CL_' |
    ForEach-Object { "$_=$([Environment]::GetEnvironmentVariable($_))" }
$hash = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes(($identity | ConvertTo-Json -Compress))))
[pscustomobject]@{ Key = "cmake-$hash"; Paths = @("$BuildDir/CMakeCache.txt", "$BuildDir/CMakeFiles/[0-9]*") }

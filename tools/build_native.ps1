param(
	[string]$Config = 'Release',
	[string]$Generator = 'Visual Studio 18 2026'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'third_party\joltc'
$build = Join-Path $source 'build'
$out = Join-Path $root 'lib\joltc3.c3l\windows-x64'

$cmake = Get-Command cmake -ErrorAction SilentlyContinue
if ($cmake) {
	$cmakeExe = $cmake.Source
} else {
	$vsCmake = 'C:\Program Files\Microsoft Visual Studio\18\Professional\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
	if (-not (Test-Path $vsCmake)) {
		throw 'cmake was not found. Install CMake or run this script from a Visual Studio developer shell.'
	}
	$cmakeExe = $vsCmake
}

& $cmakeExe -S $source -B $build `
	-G $Generator -A x64 `
	-DCMAKE_BUILD_TYPE=Distribution `
	-DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL `
	-DUSE_STATIC_MSVC_RUNTIME_LIBRARY=OFF `
	-DINTERPROCEDURAL_OPTIMIZATION=OFF `
	-DJPH_BUILD_SHARED=OFF `
	-DJPH_SAMPLES=OFF `
	-DJPH_TESTS=OFF `
	-DJPH_INSTALL=OFF
if ($LASTEXITCODE -ne 0) {
	throw "CMake configure failed with exit code $LASTEXITCODE"
}

& $cmakeExe --build $build --config $Config
if ($LASTEXITCODE -ne 0) {
	throw "CMake build failed with exit code $LASTEXITCODE"
}

New-Item -ItemType Directory -Force -Path $out | Out-Null
foreach ($lib in @('joltc.lib', 'Jolt.lib')) {
	$src = Join-Path $build "lib\$Config\$lib"
	if (-not (Test-Path $src)) {
		throw "Expected library not found: $src"
	}
	Copy-Item -Force $src (Join-Path $out $lib)
}

Write-Host "Copied joltc.lib and Jolt.lib to $out"

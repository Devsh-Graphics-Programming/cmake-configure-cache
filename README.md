<div align="center">
  <img src="https://github.com/Devsh-Graphics-Programming/Nabla/raw/master/nabla-glow.svg" alt="Nabla" width="200" height="200" />
</div>

<p align="center">
  <a href="https://github.com/Devsh-Graphics-Programming/cmake-configure-cache/actions/workflows/ci.yml"><img src="https://github.com/Devsh-Graphics-Programming/cmake-configure-cache/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Apache--2.0-blue" alt="License: Apache 2.0" /></a>
  <a href="https://discord.gg/krsBcABm7u"><img src="https://img.shields.io/badge/discord-join-7289DA?logo=discord&amp;logoColor=white" alt="Join our Discord" /></a>
</p>

<p align="center">
  <a href="https://github.com/Devsh-Graphics-Programming/cmake-configure-cache/actions/workflows/ci.yml"><img src="https://img.shields.io/badge/Windows-x64-0078D6" alt="Windows x64" /></a>
  <a href="https://github.com/Devsh-Graphics-Programming/cmake-configure-cache/actions/workflows/ci.yml"><img src="https://img.shields.io/badge/Linux-x64-FCC624?logo=linux&amp;logoColor=black" alt="Linux x64" /></a>
</p>

# CMake Configure Cache for GitHub Actions

Cache CMake compiler detection and ABI checks across GitHub Actions runs on
Windows and Linux. Includes a standalone PowerShell script for other CI systems.

Supported platforms: **Windows x64 and Linux x64**, with **PowerShell 7**.
Other platforms are not currently supported.

## Why

Fresh runners repeat compiler detection on every build. This can take
[minutes with MSVC](https://github.com/actions/runner-images/issues/87), with
[slow first compilations](https://github.com/actions/runner-images/issues/14096)
still being reported. We've seen the project itself configure in
**milliseconds** once the toolchain is ready.

CMake lets you supply check results and override internal compiler state, but
keeping those values correct is fragile. A simpler approach is to **save the
metadata after a successful configure** and restore it when the toolchain and
configuration match.

We built this for Windows CI and tested it on Linux too. The metadata was
around **80–210 KB** in our checks. The [CI matrix](.github/workflows/ci.yml)
compares both systems with and without caching.

## Is it worth it?

Our best results so far, from cold configure to cache hit.
Full job times include cache overhead:

| Platform | Configure | Speedup | Full job |
| --- | --- | --- | --- |
| Windows ([cold](https://github.com/Devsh-Graphics-Programming/GpuZen5/actions/runs/47544080715/job/145750742207), [hit](https://github.com/Devsh-Graphics-Programming/GpuZen5/actions/runs/47544080715/job/145751094711)) | 10.5 → 0.5 s | **21×** | 51 → 34 s |
| Linux ([cold](https://github.com/Devsh-Graphics-Programming/cmake-configure-cache/actions/runs/47543863398/job/145747962472), [hit](https://github.com/Devsh-Graphics-Programming/cmake-configure-cache/actions/runs/47543863398/job/145747962510)) | 4.353 → 0.035 s | **124×** | 26 → 9 s |

The **Visual Studio generator** benefits especially when cold compiler probes
through MSBuild are slow. In our [GPU Zen CI](https://github.com/Devsh-Graphics-Programming/GpuZen5/actions/runs/47554331279),
configure times across all four VS 2026 variants went from **9–16.6 s cold**
to **0.5–0.6 s cached**, a **15–33× speedup**.

Across ten CI comparisons in this repo using **Ninja Multi-Config**, median
configure time dropped from
**8.25 to 0.51 s on Windows** and **1.49 to 0.19 s on Linux**.
Cache hits were faster in every comparison on both platforms.

Even a few seconds saved per job can be worthwhile, especially across a build
matrix or frequent CI runs. We've also seen cold MSVC setup take
around **40 s** on a runner. Reusing the detection results avoids repeating
those probes when compiler startup is slow.

## GitHub Actions

Set up the compiler, then add:

```yaml
- uses: Devsh-Graphics-Programming/cmake-configure-cache@v1
  with:
    key: ninja-multi-${{ hashFiles('CMakeLists.txt', 'cmake/**') }}
    tools: |
      ninja
      cl
      link
- run: cmake -S . -B build -G "Ninja Multi-Config"
- run: cmake --build build --config Release
```

The action caches `CMakeCache.txt` and versioned compiler metadata.
Its key already covers tool binaries, paths and the compiler environment.
Add your configure options, dependency versions and toolchain files to `key`.
List the actual compiler, linker and build tool in `tools`. Only exact matches
are restored.

## Other CI

```powershell
$cache = ./configure-cache.ps1 -Key 'my-config' -Tools ninja,cl,link
```

Use the returned `Key` and `Paths` with your CI's cache restore/save steps.
Source and build directories default to `.` and `build`, with overrides
available in both the action and script.

Licensed under [Apache 2.0](LICENSE).

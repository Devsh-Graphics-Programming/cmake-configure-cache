# CMake Configure Cache

Cache CMake's compiler detection results across CI runs.

## Why

Even a tiny project can take **40 seconds** to configure on a fresh Windows
runner. Reports include [minutes configuring MSVC](https://github.com/actions/runner-images/issues/87)
and [slow first compilations](https://github.com/actions/runner-images/issues/14096).
We've seen the project itself configure in **milliseconds** once toolchain
initialization is out of the way.

CMake allows pre-seeding checks and overriding internal compiler state, but
that means supplying and maintaining the right results yourself. Instead,
**cache the metadata from a successful configure** and let CMake reuse its
own results when the toolchain and configuration match.

The main motivation is Windows, with Linux supported too. Metadata was around
**80–210 KB** in our checks. The [CI matrix](.github/workflows/ci.yml) compares
configure times with and without caching on both systems and reports cache hits.

## GitHub Actions

After compiler setup:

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

Caches only `CMakeCache.txt` and versioned compiler metadata.
Tool binaries, paths and compiler environment are fingerprinted automatically.
Include configure options, dependency identities and toolchain files in `key`,
and list real executables in `tools`. Only exact cache matches are restored.

## Other CI

```powershell
$cache = ./configure-cache.ps1 -Key 'my-config' -Tools ninja,cl,link
```

The script returns `Key` and `Paths` for the CI's cache restore/save mechanism.
Requires PowerShell 7. Source/build directories default to `.`/`build`,
with overrides available through action inputs or script parameters.

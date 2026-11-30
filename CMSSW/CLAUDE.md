# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is the **CMSSW/** directory of the **cms.bits** repository - a virtual package provider for the bits build system that generates CMSSW Integration Build (IB) recipes on-demand. Instead of committing a static recipe file per IB, recipes are generated dynamically at build time from command-line arguments and a layered configuration.

Two virtual packages are produced:
- `cmssw_<queue>_<suffix>` - CMSSW IBs (e.g., `cmssw_14_2_x`), discovered from argv
- `cmssw-tools` - shared tool configuration (~130+ dependencies), always registered

## Build Commands

Commands below assume the current directory is `CMSSW/`. `PYTHONPATH` must point at the `bits` checkout so `bits_helpers` and `config_loader` import. Local machine path: `/home/akbehera/Desktop/bitsorg/bits`.

### Test recipe generation without building
```bash
# CMSSW IB — args: cmssw <ib_name> <release_queue> <suffix> <date_time> <branch>
PYTHONPATH=/home/akbehera/Desktop/bitsorg/bits \
  python3 package.py cmssw CMSSW_14_2_X 14_2 _X 2026-06-19-2300 CMSSW_14_2_X

# cmssw-tools — args: cmssw-tools <release_queue>
PYTHONPATH=/home/akbehera/Desktop/bitsorg/bits \
  python3 package.py cmssw-tools 14_2
```
The generator prints the final YAML header, a `---` separator, then the bash body to stdout. Inspect the merged `variables:` block to confirm the layered config resolved as expected.

### Build packages with bits
```bash
bitsBuild build \
  --architecture el9_amd64_gcc14 \
  --force-unknown-architecture \
  --jobs 16 \
  --work-dir sw \
  -c /path/to/cms.bits \
  --docker --docker-image cmssw/el9:x86_64 \
  CMSSW_14_2_X
```

## Architecture

### Virtual Package Call Chain

```
bits build CMSSW_14_2_X
    ↓
packages.py:getPackages()
  - Scans sys.argv for ^CMSSW_(\d+_\d+)(_[A-Za-z]...)$  (case-insensitive)
  - Reads the OS token from $ARCHITECTURE (leading {os} of {os}_{arch}[_{compiler}])
  - Registers cmssw_<queue>_<suffix>
  - Always registers cmssw-tools (not argv-driven — must resolve as a dependency)
    ↓
package.py (generator, one invocation per package)
  - Builds a ConfigLoader(pkg_dir)
  - loader.load_config(queue) → merged+resolved variables
  - Loads cmssw.yaml / cmssw-tools.yaml static spec
  - Reads build body (scram-project-build.file or tool-conf-src.file from parent dir)
  - Applies cmssw.file and <release_queue>.file overrides to CMSSW IBs
  - Prints YAML header + "---" + bash body to stdout
    ↓
bits parses recipe, builds: cmssw-tools → CMSSW_14_2_X
```

### Layered Configuration (config_loader.py) — the core mechanism

Variables are assembled by merging YAML layers in this order (**later wins**):

```
defaults-cmssw.sh → queue/{queue}/ → CMSSW IB overrides
```

The generators read the base variables from `defaults-cmssw.sh`. Optional queue layers live at `CMSSW/queue/{queue}/vars.yaml`. CORAL reads the same base and applies its overrides from `coral.yaml`.

> **Vectorization:** `--defaults release::vectorization` enables vectorized packages and SCRAM targets. Both generators use the resolved settings from `defaults-vectorization.sh`. CMSSW enables those SCRAM targets with `scram_target_default: auto`; cmssw-tools adds per-target external dependencies and generates vectorized tool XML and compiler flags. Layers can set `package_vectorization: ""` to disable this setup. The baseline `default_microarch_name` comes from defaults-release.sh.

**Merge semantics (`_deep_merge`), important and non-obvious:**
- Dicts merge recursively; **lists are replaced, not concatenated**
- A key prefixed `remove_` **deletes** the target key (`remove_foo:` drops `foo`)
- A `null`/`None` value **deletes** the key
- `%(varname)s` placeholders are resolved after merging, in up to 10 passes, so variables may reference other variables

A layer file with bare key-value pairs (no `variables:`, `requires:`, `sources:`, etc.) is auto-wrapped as `{variables: ...}`.

### Key Files

| File | Purpose |
|------|---------|
| `packages.py` | Registration — discovers IBs from argv |
| `package.py` | Generator — assembles and prints the recipe to stdout |
| `config_loader.py` | `ConfigLoader`: layered YAML merge + variable resolution |
| `cmssw.yaml` | Static spec (requires/sources/build_requires) for CMSSW IBs |
| `cmssw-tools.yaml` | Static spec for cmssw-tools (~130 deps + tools-repo source/tag) |
| `../defaults-cmssw.sh` | Shared SCRAM defaults |
| `../scram-project-build.file` | Build body template for CMSSW IBs (parent dir) |
| `../tool-conf-src.file` | Build body template for cmssw-tools (parent dir) |

`package.py` reads `../scram-project-build.file` for the CMSSW body and prefixes it with `source $WORK_DIR/cmsset_default.sh`.

### Override Files

For CMSSW IBs, `cmssw.file` and `<release_queue>.file` override variables and/or prepend to the build body. Format:
```yaml
variables:
  configtag: V10-00-01
  gpu_types: cuda
---
# Optional bash prepended to the default body
export MY_EXTRA_VAR=1
```
Override `variables:` **merge** with (not replace) the layered variables; other spec keys replace. Applied in `package.py` via `apply_override` for CMSSW IBs. `cmssw-tools` reads its source from `cmssw-tools.yaml`. A `<queue>.file` (e.g. `14_2.file`) is applied last for CMSSW IBs, after all layers and `cmssw.file`.

## Conventions

**DO:**
- Put shared SCRAM defaults in `defaults-cmssw.sh`. Put release queue overrides in the corresponding `queue/` layer.
- Edit `cmssw.yaml` / `cmssw-tools.yaml` for requires/sources changes
- Create `CMSSW/<release_queue>.file` for queue-specific overrides
- Edit `../scram-project-build.file` / `../tool-conf-src.file` for build-script changes
- Verify changes by running the generator and inspecting the merged `variables:` block

**DO NOT:**
- Add static `CMSSW_*.sh` files — recipes are generated dynamically
- Change `PY_` variable prefixes to `PY3_` — breaks tool XML generation
- Hard-code release queues — they are discovered from argv

**KEY INVARIANT:** Virtual package keys must be LOWERCASE — bits lowercases all package names before lookup (`packages.py` registers `pkg_key = ib_name.lower()`).

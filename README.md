# Dash gem5 timing models

gem5 timing models used in the Dash performance evaluation. All models share one gem5 source tree (`gem5/`), and each
model is a patch on top of it (`models/`). The models run in syscall emulation mode and simulate an x86 out-of-order core.

| Model | Patch | Used for |
|---|---|---|
| `native` | `models/native.patch` | native, unprotected execution (baseline) |
| `se` | `models/se.patch` | data confidentiality alone (optimized Sequestered Encryption), and the compiler-overhead step |
| `dash-no-hash` | `models/dash-no-hash.patch` | Dash's extended data layout and encryption, without the hash |
| `dash` | `models/dash.patch` | Dash (the paper's main configuration) |
| `dash-ae` | `models/dash-ae.patch` | Dash with authenticated encryption |
| `dash-ideal` | `models/dash-ideal.patch` | Dash with SE's compiler and memory behavior (idealized model) |
| `dash-sweep` | `models/dash-sweep.patch` | Dash with hash and block-cipher latencies set by `DASH_HASH_LATENCY` and `DASH_ENC_LATENCY` |
| `dash-hash-engines` | `models/dash-hash-engines.patch` | Dash with `DASH_HASH_ENGINES` shared hash engines, each busy `DASH_HASH_OCCUPANCY` cycles per hash |

## Building a model

Requirements (Ubuntu 18.04): GCC 5, Python 2.7, SCons, and the usual gem5 dependencies (see the `dash-artifacts`
README for the exact commands).

```bash
./setup-model.sh --list            # list the models
./setup-model.sh dash --build      # create trees/dash/ (gem5/ + models/dash.patch) and build trees/dash/build/X86/gem5.opt
./setup-model.sh dash --build 32   # same, with 32 parallel build jobs
```

Each model gets its own tree under `trees/`, so several models can be built and run side by side. The experiment
scripts in `dash-artifacts` call `setup-model.sh` themselves. Clone this repository next to `dash-artifacts`
(for example `~/dash-gem5-models` and `~/dash-artifacts`), or set `DASH_GEM5` to its path.

## How the trees were produced

The models were developed as branches of one gem5 repository. `gem5/` is the common base, and each patch is
`git diff --binary` from that base to the model's branch. The `native` model comes from a separate copy of gem5 and
is expressed the same way. Every tree that `setup-model.sh` creates is byte-identical to the branch the paper's
results were produced with.

## Licence

gem5 is under its own licence (`gem5/LICENSE`, `gem5/COPYING`). The Dash changes in `models/*.patch` and
`setup-model.sh` are under the MIT License; see `LICENSE`.

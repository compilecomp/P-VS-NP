/- CEP:FILE: formal/lakefile.lean
CEP:WHAT: Lake package configuration of the P versus NP campaign's Lean formalization: a single library PrnCore with no external dependencies, holding the Complexity tree moved byte-identical from the PRN repository's wave 1 revision (commit 091cb51) plus this repository's campaign additions.
CEP:WHY: Declares the default library target so lake build compiles the whole formalization through the root module; zero dependencies keep the proof reproducible with only the pinned toolchain; the library name PrnCore is preserved from the moved tree so the ten moved modules and their imports stay byte-identical to the audited wave 1 revision, exactly as the campaign owner's wave 2 relocation directive (2026-12-18) demands (the move is proven by the recorded sha256 match of every module against the source revision).
CEP:CLASS: CEP-2 (build tooling, like the CI workflow; the FV-0 class and its chapter 54 fields bind the proof modules the build checks, not the build configuration itself)
CEP:STATUS: complete
CEP:FAILURE: A failed build is a hard error; there is no silent partial build.
CEP:ASSUMES: Toolchain pinned in lean-toolchain (leanprover/lean4:v4.37.0), the same pin as the PRN repository's formal project; Lean 4 core only, no Mathlib.
CEP:COST: compile-time only.
CEP:EVIDENCE: lake build in CI (formal/).
CEP:SECURITY: no untrusted input.
-/

import Lake
open Lake DSL

package PrnCore where
  version := v!"0.2.0"

lean_lib PrnCore

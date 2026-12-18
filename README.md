# P-VS-NP: The Campaign Lean Repository

This repository holds the Lean 4 formalization of the P versus NP research campaign, the governing campaign plan, and the model's goal declaration. It is one campaign with the [PRN repository](https://github.com/compilecomp/PRN): the Lean proof lives here, and the campaign record, the experiments, and the trained model weights live there.

- `plan.md` — the governing campaign plan (revision 1.1).
- `goal.md` — the model's goal declaration GOAL-001 (revision 1.1): resolve P versus NP impartially, with the equality branch deliverable held to the campaign owner's solution requirement (a best case of O(1) and a worst case of O(N^2)).
- `standard.md` — the CEP&CC engineering standard that binds every Lean artifact.
- `doc standard.md` — the documentation standard.
- `formal/` — the Lean project: the Complexity tree (ten modules moved byte-identical from the PRN repository's wave 1 revision 091cb51, verified by the recorded sha256 match) plus `Requirement.lean`, the equality branch solution requirement, all zero unproven obligations.

## Layout of `formal/`

| Module | Layer |
|---|---|
| `PrnCore/Complexity/Word.lean` | Binary words, length laws, the all-words enumeration. |
| `PrnCore/Complexity/Poly.lean` | The c times (n plus one) to the k polynomial bound convention and its closure laws. |
| `PrnCore/Complexity/Machine.lean` | The multi-tape deterministic and nondeterministic machine model. |
| `PrnCore/Complexity/Verdict.lean` | The fueled deterministic verdict and the existential nondeterministic acceptance. |
| `PrnCore/Complexity/Run.lean` | The deterministic execution micro-laws. |
| `PrnCore/Complexity/Time.lean` | DTIME, NTIME, P, NP, and the P equals NP problem statement. |
| `PrnCore/Complexity/SAT.lean` | The Boolean formula, CNF, and 3-CNF layer. |
| `PrnCore/Complexity/Encoding.lean` | The unambiguous pair encoding with its injectivity theorem. |
| `PrnCore/Complexity/NTIME.lean` | The nondeterministic acceptance bridge. |
| `PrnCore/Complexity/PEqualsNP.lean` | The P subset NP inclusion and the P differs NP problem statement. |
| `PrnCore/Complexity/Requirement.lean` | The equality branch solution requirement (best case O(1), worst case O(N^2)) and its laws. |

## Build and gates

The toolchain is pinned to `leanprover/lean4:v4.37.0` (Lean 4 core only, no Mathlib):

```
cd formal
lake build PrnCore
! grep -rn "sorry" PrnCore PrnCore.lean --include="*.lean" | grep -vE ":[0-9]+:(--|/-|#|CEP:)" || exit 1
! grep -rn "native_decide" PrnCore PrnCore.lean --include="*.lean" | grep -vE ":[0-9]+:(--|/-|#|CEP:)" || exit 1
! grep -rn "^axiom " PrnCore PrnCore.lean --include="*.lean" || exit 1
```

CI runs the same build and the same three zero-unproven-obligation gates on every push (`.github/workflows/ci.yml` on branch `main`; the commands above are CI's, including its `|| exit 1` failure plumbing).

## Wave history

| Version | Description |
|---|---|
| 0.2.0 | Wave 2: the Complexity tree relocated byte-identical from the PRN repository (owner directive), the equality branch solution requirement module added (goal.md revision 1.1), and this repository's CI. |
| 0.1.0 | Wave 1: the plan, the standards, and the goal declaration GOAL-001. |

# P-VS-NP: The Campaign Lean Repository

This repository holds the Lean 4 formalization of the P versus NP research campaign, the governing campaign plan, and the model's goal declaration. It is one campaign with the [PRN repository](https://github.com/compilecomp/PRN): the Lean proof lives here, and the campaign record, the experiments, and the trained model weights live there.

- `plan.md` — the governing campaign plan (revision 1.2, with the wave 4 model conformance amendment of section 3.5: the explicit-control machines are the canonical model, the live classes are `cmpInEP` and `cmpInENP`, and the live questions are `cmpEPEqualsNP` and `cmpEPDiffersNP`).
- `goal.md` — the model's goal declaration GOAL-001 (revision 1.2): resolve P versus NP impartially, with the equality branch deliverable held to the campaign owner's solution requirement (a best case of O(1) and a worst case of O(N^2)) in its explicit-machine form `cmpEqualityESolutionRequirement` (the binding form from plan revision 1.2 on).
- `standard.md` — the CEP&CC engineering standard that binds every Lean artifact.
- `doc standard.md` — the documentation standard.
- `formal/` — the Lean project: the Complexity tree (ten modules moved byte-identical from the PRN repository's wave 1 revision 091cb51, verified by the recorded sha256 match) plus `Requirement.lean` (the equality branch solution requirement, with the wave 4 explicit twin), `BruteForce.lean` (the brute force model), `Explicit.lean` (the wave 4 explicit-control machine model, the campaign's live classes and questions), and `Verifier.lean` (the wave 4 verifier semantics), all zero unproven obligations.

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
| `PrnCore/Complexity/Requirement.lean` | The equality branch solution requirement (best case O(1), worst case O(N^2)) and its laws, with the wave 4 explicit twin `cmpEqualityESolutionRequirement` (the binding deliverable form from plan revision 1.2 on). |
| `PrnCore/Complexity/BruteForce.lean` | The brute force model: the exhaustive search SAT decider with its total correctness, the evaluation count work measure, the exact best case (one evaluation) and worst case (the full enumeration), and the kernel checked verdict that the model fails the owner's O(N^2) worst case bound in the declared evaluation count work measure, in the variable count and formula size readings. |
| `PrnCore/Complexity/Explicit.lean` | The wave 4 model conformance repair: the explicit-control machines (finite transition tables with the first-match lookups and the missing-entry halt), the wrappers into the committed records, the live classes `cmpInEP` and `cmpInENP`, the live campaign questions `cmpEPEqualsNP` and `cmpEPDiffersNP`, the embedding subset laws into the function-record classes, and the explicit P subset NP inclusion. |
| `PrnCore/Complexity/Verifier.lean` | The wave 4 verifier semantics: the acceptance predicate on the encoded pair, the verifier class `cmpHasEVerifier` (totality, soundness for every witness word, bounded completeness at an explicit polynomial witness-length bound), the unbounded-witness law, the rejection law, and the constant weakening law; the equivalence with the explicit NP class is the next wave's obligation. |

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
| 0.4.0 | Wave 4 (the model conformance repair and the verifier semantics opened): `Explicit.lean` added — the explicit-control machines (finite transition tables, first-match lookups, missing-entry halt), the wrappers into the committed records, the live classes `cmpInEP` and `cmpInENP`, the live campaign questions `cmpEPEqualsNP` and `cmpEPDiffersNP`, the embedding subset laws, and the explicit P subset NP inclusion (the repair forced by the wave 4 finding recorded in plan.md revision 1.2 section 3.7: the function-record transition reading leaves the fuel unable to measure computational work); `Verifier.lean` added — the verifier acceptance predicate on the encoded pair, the verifier class with the disclosed soundness strengthening, the unbounded-witness law, the rejection law, and the constant weakening law (the equivalence with the explicit NP class is the next wave's obligation); `Requirement.lean` amended — the explicit twin `cmpEqualityESolutionRequirement` (the binding form of the owner's deliverable requirement from plan revision 1.2 on); and the plan revision 1.2 and goal revision 1.2 amendments. |
| 0.3.0 | Wave 3 (the brute force model): `BruteForce.lean` added — the exhaustive search decider with soundness, completeness, and the decider iff satisfiability; the evaluation count work measure with its bound, full count, and constant count laws; the best case family (one evaluation on a satisfiable member of every variable count) and the unsat family (the exact full enumeration count two to the v); and the exponential comparison laws that kernel check the model's failure of the owner's O(N^2) worst case bound in both the variable count and the formula size readings. |
| 0.2.0 | Wave 2: the Complexity tree relocated byte-identical from the PRN repository (owner directive), the equality branch solution requirement module added (goal.md revision 1.1), and this repository's CI. |
| 0.1.0 | Wave 1: the plan, the standards, and the goal declaration GOAL-001. |

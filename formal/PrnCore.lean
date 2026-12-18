/- CEP:FILE: formal/PrnCore.lean
CEP:WHAT: Root module of the P versus NP campaign's Lean formalization in the campaign Lean repository (the P versus NP repository), importing the complete Complexity tree: the ten modules moved byte-identical from the PRN repository's wave 1 revision (Word, Poly, Machine, Verdict, Run, Time, SAT, Encoding, NTIME, PEqualsNP), this repository's wave 2 addition (the equality branch solution requirement module, Requirement.lean), this repository's wave 3 addition (the brute force model module, BruteForce.lean), and this repository's wave 4 additions (the explicit-control machine model module, Explicit.lean, and the verifier semantics module, Verifier.lean), and this repository's wave 5 additions (the input-conformance finding module, Degeneracy.lean, and the marked-placement repair module, Marked.lean, which carries the campaign's live classes cmpInMP and cmpInMNP and the live questions cmpMPEqualsNP and cmpMPDiffersNP from plan revision 1.3 on).
CEP:WHY: Lake builds the package through this root module; importing every module here is the single build entry point that CI uses to enforce complete, kernel-checked proofs with zero unproven obligations across the whole tree. The campaign owner's wave 2 relocation directive (2026-12-18) moves the campaign's formal development from the PRN repository into this repository so the Lean proof of the campaign question lives with the campaign's plan and goal; the moved modules are byte-identical to the audited PRN revision 091cb51 (verified by the recorded sha256 match of all ten files), and this root module is new, holding only the campaign tree's registration, so the PRN repository's root module keeps its own tree and the two builds never share a file.
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: A missing or failing import is a build failure; there is no partial build.
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); the module set below is the complete Complexity tree of the campaign, ten moved modules plus the requirement module plus the brute force model module plus the explicit model and verifier semantics modules of wave 4 plus the degeneracy finding and marked placement repair modules of wave 5 (the marked classes are the campaign's live classes from plan.md revision 1.3 on, the explicit twin of the requirement remains the binding deliverable form until the marked restatement lands, and the wave 5 finding and repair are recorded in plan.md revision 1.3 section 3.8).
CEP:COST: compile-time only.
CEP:EVIDENCE: lake build PrnCore in CI; zero unproven obligations.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the tree's proofs inherit only Lean's own logical foundation through core lemmas.
CEP:FV-REFINEMENT: none; the Lean development is the artifact itself, with no extracted or hand written executable counterpart to refine.
-/

import PrnCore.Complexity.Word
import PrnCore.Complexity.Poly
import PrnCore.Complexity.Machine
import PrnCore.Complexity.Verdict
import PrnCore.Complexity.Run
import PrnCore.Complexity.Time
import PrnCore.Complexity.SAT
import PrnCore.Complexity.Encoding
import PrnCore.Complexity.NTIME
import PrnCore.Complexity.PEqualsNP
import PrnCore.Complexity.Explicit
import PrnCore.Complexity.Requirement
import PrnCore.Complexity.Verifier
import PrnCore.Complexity.BruteForce
import PrnCore.Complexity.Degeneracy
import PrnCore.Complexity.Marked

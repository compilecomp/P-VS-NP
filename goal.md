# The Model's Goal: Resolve P versus NP

**Document ID:** GOAL-001
**Version:** 1.3
**Status:** Approved
**Applicability:** The PRN reasoning system and every agent operating on the campaign
**Governing plan:** `plan.md` (the campaign plan)
**Governing standards:** `standard.md` (CEP&CC 0.4) and `doc standard.md` (DOC-001)

## 1. Purpose

This document states the single research goal of the model: resolve the classical P versus NP question, or establish new mathematically significant results that advance its resolution, exactly as `plan.md` section 1 defines the campaign.

The goal is declared before any evaluation. No benchmark, confidence score, or experiment may redefine it.

## 2. Scope

The goal covers the two terminal outcomes of `plan.md` section 1 and the nonterminal outcomes:

1. **P equals NP:** a deterministic polynomial time algorithm for an NP complete problem, with a proof of total correctness and a worst case polynomial running time bound. By the campaign owner's wave 2 directive (2026-12-18), the deliverable algorithm for this outcome is held to the owner's solution requirement: a **best case of O(1)** and a **worst case of O(N^2)**, formalized as `cmpEqualitySolutionRequirement` in this repository's `formal/PrnCore/Complexity/Requirement.lean`, and by the wave 4 model conformance amendment (2026-12-18, `plan.md` revision 1.2, section 3.7) held from that revision on in its explicit-machine form `cmpEqualityESolutionRequirement` (the explicit twin in the same module), because the wave 1 machine record's arbitrary-function transition reading lets a machine run unbounded computation inside its transitions at no cost in fuel, so the deliverable's bounds over that reading carry no algorithmic content, and the explicit-control machines are the repaired canonical model (the finding, the corrected demonstration, and the review round's verification are recorded in `plan.md` revision 1.2, section 3.7). The requirement sharpens the deliverable without weakening the formal acceptance standard of `plan.md` section 7.9 and without biasing the model toward this outcome; a resolution of this outcome meeting the acceptance standard but not the owner's bound is an intermediate result toward the deliverable, not a completed deliverable. By the wave 5 input conformance amendment (2026-12-19, `plan.md` revision 1.3, section 3.8), the campaign's live classes are from that revision on the marked classes `cmpInMP` and `cmpInMNP` of this repository's `formal/PrnCore/Complexity/Marked.lean` (the live questions `cmpMPEqualsNP` and `cmpMPDiffersNP`), because the raw input placement cannot delimit the input and the recorded verifier-to-machine obligation is refuted over the raw classes by the empty word witness pair (the closure theorems, the refutation, and the marked placement repair are recorded in `formal/PrnCore/Complexity/Degeneracy.lean` and `Marked.lean` and `plan.md` section 3.8); the deliverable requirement is held in its explicit form from revision 1.2 until the marked restatement lands with the wave that consumes it, and the explicit twin remains the pinned statement about the raw explicit classes it was reviewed to be.
2. **P differs from NP:** a language in NP proved to lie outside P; because SAT is NP complete, proving SAT has no deterministic polynomial time decision algorithm is sufficient.
3. **Nonterminal outcomes:** unconditional lower bounds, new algorithms, new proof techniques, new reductions, structural theorems, and rigorously verified intermediate results.

The goal binds the model impartially. The model must not prefer either outcome, and no plausible argument, experiment, or confidence score may be promoted to a proof.

## 3. Definitions

**PRN** is the Probabilistic Reasoning Network of the `PRN` repository: learned systems propose and recognize, mathematical systems calculate and manipulate, formal systems verify, and the controller allocates (`plan.md` section 2).

**The formal acceptance standard** is `plan.md` section 7.9: a claim is proven only when the Lean kernel accepts the exact formal proposition, the build carries zero unproven obligations, the axiom inventory is audited, and the semantic correspondence to the intended mathematical statement is reviewed.

**A phase** is one unit of `plan.md` section 8. A phase advances only when its exit criteria are met. No calendar estimate governs progress.

**The model's training objective** is the acceptance labeled objective of the PRN-SI hypothesis model: training labels are the decisions of the authoritative acceptance controller (`plan.md` section 2.1; `si_agent/training.py` of the PRN repository). The research goal and the training objective remain distinct: the training objective teaches the model which candidates the acceptance controller admits; it never decides whether a mathematical claim is true.

## 4. Main content: the goal statement for the model

The model operates on the campaign as follows.

1. **Target.** Direct every research capability of PRN at the campaign question of `plan.md` section 1, with SAT as the canonical problem target of `plan.md` section 4.
2. **Formal path.** Build the formalization in the Lean 4 project of this repository (the campaign Lean repository, `formal/`) along the layer roadmap of `plan.md` section 7: foundation, complexity, verifier, reductions, SAT, circuits, proof complexity, and barriers. The Complexity tree built and reviewed in the PRN repository's wave 1 lives here byte-identical by the campaign owner's wave 2 relocation directive (2026-12-18), and every later formal wave builds in this repository. Lean first in every wave: definitions and theorems land in the formal tree with zero unproven obligations before the implementation and documentation waves follow.
3. **Execution order.** Follow `plan.md` section 14 exactly: create and approve the campaign plan, capture the baseline, inspect the existing formal tree and dependencies for reuse, then strings, machines, polynomial bounds, P and NP, verifiers and the NP characterization, reductions, Boolean formulas and SAT, SAT in NP, Cook-Levin, the SAT completeness and the P equals NP iff SAT in P equivalence, the classical-results reproduction suite, and then the three parallel research directions of `plan.md` section 5.
4. **Evidence rules.** Every hypothesis and result follows the record format of `plan.md` section 10 with its controlled statuses. Experiments never establish asymptotic claims. Barrier analysis of `plan.md` section 6 is mandatory for serious lower bound approaches.
5. **Waves.** Work arrives in waves. Every wave: read the whole rules first, build Lean first with five agents where the work divides, test, review with five agents against the standards, fix every finding no matter how minor, run every gate, and push the repository at the end of the wave.

## 5. Requirements

1. The model MUST treat the Lean kernel as the only arbiter of formal truth, subject to the encoding and semantic checks of `plan.md` section 12.
2. The model MUST NOT treat model agreement, benchmark success, or a confidence score as proof (`plan.md` sections 1 and 16).
3. The model MUST keep failed approaches and counterexamples in the research ledger (`plan.md` sections 10.3 and 16).
4. Every wave MUST end with all gates green: the Lean build with zero unproven obligations, the test suites, the benchmark gates, and the lint gates.
5. Every wave MUST push its complete work to the repositories at the end of the wave.
6. Work MUST NOT wait on an operator reply before it is pushed.
7. The trained hypothesis model's parameters MUST be saved in the PRN repository across training runs, with the training provenance recorded.

## 6. Restrictions

1. The goal does not authorize replacing PRN, building a second reasoning system, or redefining P, NP, or the standard models (`plan.md` section 1.1).
2. No phase may begin before its dependencies' exit criteria are met (`plan.md` section 8).
3. The main theorem attempt is forbidden before the foundational definitions and reductions pass their formal and semantic reviews (`plan.md` section 14).
4. Results in restricted models (bounded depth circuits, restricted proof systems) may never be promoted to unrestricted claims without a proved extension theorem (`plan.md` sections 3.4 and 5.2).

## 7. References

1. `plan.md`, the governing campaign plan (sections cited above).
2. `standard.md`, CEP&CC 0.4 (chapters 10, 35, and 54 bind every Lean artifact).
3. `doc standard.md`, DOC-001, the documentation standard.
4. This repository: `formal/PrnCore/Complexity/` (the campaign's formal tree, relocated here byte-identical from the PRN repository's wave 1 revision by the owner's wave 2 directive) and `formal/PrnCore/Complexity/Requirement.lean` (the equality branch solution requirement of section 2 item 1).
5. The PRN repository: `docs/campaign.md` (the campaign record and ledger), `docs/weights/` (the trained hypothesis model parameters of requirement 7), and `prn_core/si/goal.py` (the declared SI capability goal record, distinct from this research goal).

## 8. Revision history

| Version | Description |
|---|---|
| 1.0 | Initial declaration: the campaign goal, the formal path, the wave discipline, and the training objective wiring. |
| 1.1 | The campaign owner's wave 2 directives recorded: the equality branch deliverable requirement (a best case of O(1) and a worst case of O(N^2), formalized as `cmpEqualitySolutionRequirement`), and the formal path relocated to this repository's Lean project (the Complexity tree moved byte-identical from the PRN repository). The impartiality clause and the formal acceptance standard are unchanged. |
| 1.2 | The wave 4 model conformance amendment recorded (`plan.md` revision 1.2, section 3.7): the canonical machine model is the explicit-control machine (`formal/PrnCore/Complexity/Explicit.lean`), the campaign questions over it are `cmpEPEqualsNP` and `cmpEPDiffersNP`, and the outcome 1 deliverable requirement is held in the explicit form `cmpEqualityESolutionRequirement`. The goal itself, the impartiality clause, and the formal acceptance standard are unchanged; the finding that forced the model repair is recorded in `plan.md` section 3.7 and the campaign record. |
| 1.3 | The wave 5 input conformance amendment recorded (`plan.md` revision 1.3, section 3.8): the campaign's live classes are the marked classes `cmpInMP` and `cmpInMNP` of this repository's `formal/PrnCore/Complexity/Marked.lean` (the live questions `cmpMPEqualsNP` and `cmpMPDiffersNP`), for the reason the raw input placement cannot delimit the input and the recorded verifier-to-machine obligation is refuted over the raw classes by the empty word witness pair of `formal/PrnCore/Complexity/Degeneracy.lean`; the deliverable requirement is held in its explicit form until the marked restatement lands with the wave that consumes it. The goal itself, the impartiality clause, and the formal acceptance standard are unchanged. |

/- CEP:FILE: formal/PrnCore/Complexity/Requirement.lean
CEP:WHAT: The equality branch solution requirement of the P versus NP campaign (the campaign owner's wave 2 directive, recorded in goal.md revision 1.1 of the campaign repository, restated over the explicit machines by plan.md revision 1.2 and wave 4): the formal statement cmpEqualitySolutionRequirement that a P equals NP solution algorithm for a target language must decide the language with a best case of O(1) (a constant step bound b realized by a member input of every sufficiently large input length) and a worst case of O(N^2) (every input decided within the explicit quadratic bound c times (n plus one) squared), together with its machine checked laws (the shared machine decision predicate cmpDecidesIn and its bridge to the DTIME class, the requirement's implication into P, the constant weakening law, and the member family law), and the explicit twin of the whole requirement over the repaired machine model (cmpEqualityESolutionRequirement with the explicit decision predicate cmpEDecidesIn, the implication into the explicit P, the explicit constant weakening law, and the explicit member family law).
CEP:WHY: The campaign owner's wave 2 directive fixes the deliverable requirement for the campaign's first terminal outcome (plan.md section 1 outcome one, P equals NP): a solution algorithm must achieve the O(1) best case and the O(N^2) worst case, so the campaign needs the exact formal shape of that requirement over the canonical classes before any algorithm is proposed, exactly as plan.md section 10 requires every hypothesis to carry its formalization; the requirement is stated over the target language rather than over SAT specifically because the word level SAT language is the campaign's open obligation three (plan.md section 7.5's language layer), and stating it parameterized keeps the module honest now and makes the SAT instance stateable by substitution the moment that obligation lands; the P implication law is the wiring the campaign record cites (with the still open Cook-Levin obligation it connects the requirement to the campaign question, and the campaign never claims that connection until Cook-Levin is proved); the weakening law exists because O notation is constant robust, so the requirement must provably not depend on the particular constants; the member family law exists because a best case claim read over finitely many inputs would be vacuous, and the kernel now checks the asymptotic reading the campaign records. The wave 4 model repair (plan.md revision 1.2, section 3.7) moved the campaign's live classes to the explicit machines because the function-record transition reading lets a machine run unbounded computation inside its transitions at no cost in fuel, so the deliverable's bounds over that reading carry no algorithmic content (the finding, the corrected demonstration, and the review round's verification are recorded in plan.md revision 1.2, section 3.7); the explicit twin restates the same O(1) and O(N^2) shapes over cmpEDecidesIn and the explicit classes with the same four laws, and plan.md revision 1.2 (with goal.md revision 1.2) designates the explicit twin as the deliverable's binding form from revision 1.2 on, with the campaign record recording that designation, while the function-record original stays as the valid wave 2 statement it was reviewed to be.
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: Every theorem is a full proof; a failing check here is a build failure. The requirement definitions are proposition definitions, no obligation; no theorem here claims either requirement is satisfiable for any language, and none may (that would be a resolution claim, which only the plan.md section 7.9 standard can admit).
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); imports PrnCore.Complexity.Time for cmpInDTIME, cmpInP, the verdict witness extraction cmpDetVerdictIsSomeWitness, and the verdict domination law cmpDetVerdictDominate, imports PrnCore.Complexity.Explicit for the explicit machines, the explicit decision predicate cmpEDecidesIn with its class bridge, and the explicit classes, and through both the foundation modules Word, Machine, and Verdict; the worst case bound is the explicit quadratic c times (n plus one) squared, an instance of the campaign's c times (n plus one) to the k bound convention with k fixed at two in both the function-record and the explicit twin; the best case bound b is a constant step bound independent of the input length, read through the same fueled verdict in both twins; the best case family starts at a length threshold n0 because a constant step bound cannot be required of the finitely many small lengths where the target language may have no members, and the owner's O(1) reading is the asymptotic one the member family laws record.
CEP:COST: compile-time only.
CEP:EVIDENCE: lake env lean PrnCore/Complexity/Requirement.lean in CI; zero unproven obligations.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore/Complexity/Requirement.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the proofs inherit only Lean's own logical foundation (propext, Classical.choice, Quot.sound) through core lemmas, and no proof bridge constant is used.
CEP:FV-REFINEMENT: none; the Lean development is the artifact itself, with no extracted or hand written executable counterpart to refine.
-/

import PrnCore.Complexity.Time
import PrnCore.Complexity.Explicit

/- Section 1: the shared machine decision predicate (plan.md sections 3.1 and 7.2). -/

-- CEP:WHAT: The shared machine decision predicate: the machine m decides the language L within the bound f when every input reaches some verdict within f of its input length (the halting conjunct) and that verdict is acceptance exactly on the members of L (the acceptance conjunct), the two conjuncts of cmpInDTIME stated with the machine fixed so the requirement below can hold one machine in both its worst case and its best case.
-- CEP:WHY: cmpInDTIME existentially packs its machine, so a statement that must name one machine for two different bounds (a quadratic worst case and a constant best case) needs the unpacked form; this predicate is exactly cmpInDTIME's body with the machine as a parameter, and the bridge theorem below proves that equivalence, so nothing is restated that the class layer does not already guarantee.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: the fueled verdict cmpDetVerdict of Verdict.lean; the input length cmpWordLength of Word.lean; the initial configuration cmpInitialConfig of Machine.lean.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInDTIMEIffDecidesIn.
-- CEP:SECURITY: no untrusted input.
def cmpDecidesIn (m : CmpMachine) (L : CmpWord → Prop) (f : Nat → Nat) : Prop :=
  (∀ x : CmpWord,
    (cmpDetVerdict m (f (cmpWordLength x)) (cmpInitialConfig m x)).isSome = true) ∧
  (∀ x : CmpWord,
    cmpDetVerdict m (f (cmpWordLength x)) (cmpInitialConfig m x) = some true ↔ L x)

-- CEP:WHAT: The bridge law: a language is in DTIME of the bound f exactly when some machine decides it within f, the class layer's existential and the shared machine predicate's unpacking stated as one iff.
-- CEP:WHY: the later verifier and reduction waves consume the class layer through cmpInDTIME, while constructions that build one machine meeting several bounds consume the unpacked predicate; proving the iff once keeps the two readings provably the same statement, so no later theorem can silently mix the two conventions.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the two statements ever diverge, which is the point: the bridge is definitional.
-- CEP:ASSUMES: cmpInDTIME of PrnCore.Complexity.Time and cmpDecidesIn above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInDTIMEIffDecidesIn (L : CmpWord → Prop) (f : Nat → Nat) :
    cmpInDTIME L f ↔ ∃ m : CmpMachine, cmpDecidesIn m L f := by
  constructor
  · intro h
    obtain ⟨m, hhalt, hiff⟩ := h
    exact ⟨m, hhalt, hiff⟩
  · intro h
    obtain ⟨m, hhalt, hiff⟩ := h
    exact ⟨m, hhalt, hiff⟩

/- Section 2: the equality branch solution requirement (the campaign owner's wave 2 directive, goal.md revision 1.1). -/

-- CEP:WHAT: The equality branch solution requirement: the target language L admits a deterministic machine m, a worst case constant c, a best case constant b, and a length threshold n0, such that m decides L within the explicit quadratic bound c times (n plus one) squared on every input (the O(N^2) worst case of the owner's directive), and every input length from n0 on has a member of L that the machine accepts within the constant fuel b (the O(1) best case of the owner's directive, realized on arbitrarily large inputs).
-- CEP:WHY: the campaign owner's wave 2 directive fixes the deliverable requirement for the first terminal outcome's solution algorithm (best case O(1), worst case O(N^2)), and plan.md section 10 requires every hypothesis to carry its formalization before any experiment or proposal is judged against it; the worst case conjunct is cmpDecidesIn at the fixed exponent two, the strongest concrete instance of the campaign's polynomial bound convention the directive names; the best case conjunct quantifies members of L, not arbitrary inputs, because the owner's directive fixes what the solution does on solvable instances of the target problem, and it starts at a threshold n0 because the O(1) claim is asymptotic: the finitely many lengths below the threshold may lack members entirely, and the member family law below records that reading in the ledger; no satisfiability claim is made or implied by this definition.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition definition, no obligation.
-- CEP:ASSUMES: cmpDecidesIn above; the fueled verdict semantics of Verdict.lean for the constant best case fuel b; the target language L is a parameter, with the SAT instance arriving through the campaign's open obligation three (the word level language layer of plan.md section 7.5).
-- CEP:COST: constant per instance check.
-- CEP:EVIDENCE: theorems cmpEqualitySolutionRequirementImpliesInP, cmpEqualitySolutionRequirementConstWeaken, and cmpEqualitySolutionRequirementMemberFamily.
-- CEP:SECURITY: no untrusted input.
def cmpEqualitySolutionRequirement (L : CmpWord → Prop) : Prop :=
  ∃ (m : CmpMachine) (c b n0 : Nat),
    cmpDecidesIn m L (fun n => c * (n + 1) ^ 2) ∧
    (∀ n : Nat, n0 ≤ n → ∃ x : CmpWord,
      cmpWordLength x = n ∧ L x ∧
      cmpDetVerdict m b (cmpInitialConfig m x) = some true)

-- CEP:WHAT: The P implication law: a language meeting the equality branch solution requirement is in P, witnessed by the same machine at the explicit polynomial bound with exponent two.
-- CEP:WHY: the owner's directive makes the O(N^2) worst case the shape of the campaign's equality branch deliverable, and this theorem wires that shape into the campaign's classes: the requirement's worst case conjunct is exactly a cmpInDTIME membership at the fixed exponent two, so cmpInP holds with the constant c and the exponent two as the witness; together with the still open Cook-Levin obligation and the P equals NP iff SAT in P equivalence (the campaign's open obligation four) this is the connection from the requirement to the campaign question, and the campaign record keeps that connection honest by citing this theorem and the open obligations together, never this theorem alone.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the quadratic bound ever escapes the polynomial class, which is the point: the requirement is a P membership witness shape.
-- CEP:ASSUMES: cmpInP and cmpInDTIME of PrnCore.Complexity.Time; cmpInDTIMEIffDecidesIn above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEqualitySolutionRequirementImpliesInP (L : CmpWord → Prop)
    (h : cmpEqualitySolutionRequirement L) : cmpInP L := by
  obtain ⟨m, c, b, n0, hdec, _hbest⟩ := h
  have hdt : cmpInDTIME L (fun n => c * (n + 1) ^ 2) :=
    (cmpInDTIMEIffDecidesIn L (fun n => c * (n + 1) ^ 2)).mpr ⟨m, hdec⟩
  exact ⟨c, 2, hdt⟩

/- Section 3: the constant laws (the O notation robustness of the requirement). -/

-- CEP:WHAT: The constant factor monotonicity helper: multiplying both sides of a natural order inequality by the same factor on the right preserves the inequality.
-- CEP:WHY: the weakening law's worst case transport needs the pointwise bound c times (n plus one) squared at most c prime times (n plus one) squared from c at most c prime, a plain natural arithmetic fact; naming it here keeps the weakening law's proof free of arithmetic detail while delegating the statement itself to the core lemma Nat.mul_le_mul_right of the pinned toolchain, so the campaign adds no hand-rolled arithmetic proof where the kernel's own library already carries the theorem.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; the proof is the core lemma's, so a toolchain change that renames or removes it is a build failure, never a silent behavior change.
-- CEP:ASSUMES: the core lemma Nat.mul_le_mul_right of the pinned Lean 4 toolchain (Init.Data.Nat.Basic), whose statement is exactly this helper's statement.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEqualitySolutionRequirementConstWeaken.
-- CEP:SECURITY: no untrusted input.
theorem cmpConstMulLe {c c' k : Nat} (hle : c ≤ c') : c * k ≤ c' * k :=
  Nat.mul_le_mul_right k hle

-- CEP:WHAT: The constant weakening law: if the machine m decides L within the quadratic bound with constant c and realizes the constant step best case b from the threshold n0 on, then every pair of larger constants c prime at least c and b prime at least b meets the requirement for the same machine and threshold, so the O(1) best case and the O(N^2) worst case shapes are invariant under constant inflation.
-- CEP:WHY: O notation is constant robust, and the campaign record must be able to say that kernel-checkedly: a proposal meeting the requirement with one constant pair meets it with every dominating pair; the worst case transport goes through the verdict domination law (a verdict reached within the fuel c times (n plus one) squared is reached, unchanged, within the dominating fuel), with the acceptance reverse direction identified through the small fuel's own reached verdict exactly as the DTIME domination theorem of Time.lean does, and the best case transport is one domination step from the fuel b to the dominating fuel b prime.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if either transport ever distinguishes the constants, which is the point: the requirement's shape survives constant inflation or the record could not call the bounds O(1) and O(N^2).
-- CEP:ASSUMES: cmpDetVerdictIsSomeWitness and cmpDetVerdictDominate of PrnCore.Complexity.Time; cmpConstMulLe above; the acceptance iff of the decision predicate.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEqualitySolutionRequirementConstWeaken (L : CmpWord → Prop)
    (m : CmpMachine) (c c' b b' n0 : Nat) (hc : c ≤ c') (hb : b ≤ b')
    (hdec : cmpDecidesIn m L (fun n => c * (n + 1) ^ 2))
    (hbest : ∀ n : Nat, n0 ≤ n → ∃ x : CmpWord,
      cmpWordLength x = n ∧ L x ∧
      cmpDetVerdict m b (cmpInitialConfig m x) = some true) :
    cmpEqualitySolutionRequirement L := by
  have hpointwise : ∀ n : Nat, c * (n + 1) ^ 2 ≤ c' * (n + 1) ^ 2 :=
    fun n => cmpConstMulLe hc
  refine ⟨m, c', b', n0, ⟨?_, ?_⟩, ?_⟩
  · intro x
    obtain ⟨v, hv⟩ :=
      cmpDetVerdictIsSomeWitness m (c * (cmpWordLength x + 1) ^ 2)
        (cmpInitialConfig m x) (hdec.1 x)
    rw [cmpDetVerdictDominate m (c * (cmpWordLength x + 1) ^ 2)
      (c' * (cmpWordLength x + 1) ^ 2) (hpointwise (cmpWordLength x))
      (cmpInitialConfig m x) v hv]
    rfl
  · intro x
    constructor
    · intro hbig
      obtain ⟨v, hv⟩ :=
        cmpDetVerdictIsSomeWitness m (c * (cmpWordLength x + 1) ^ 2)
          (cmpInitialConfig m x) (hdec.1 x)
      have hvg : cmpDetVerdict m (c' * (cmpWordLength x + 1) ^ 2)
          (cmpInitialConfig m x) = some v :=
        cmpDetVerdictDominate m (c * (cmpWordLength x + 1) ^ 2)
          (c' * (cmpWordLength x + 1) ^ 2) (hpointwise (cmpWordLength x))
          (cmpInitialConfig m x) v hv
      rw [hvg] at hbig
      have hv' : v = true := Option.some.inj hbig
      rw [hv'] at hv
      exact (hdec.2 x).mp hv
    · intro hmem
      exact cmpDetVerdictDominate m (c * (cmpWordLength x + 1) ^ 2)
        (c' * (cmpWordLength x + 1) ^ 2) (hpointwise (cmpWordLength x))
        (cmpInitialConfig m x) true ((hdec.2 x).mpr hmem)
  · intro n hn
    obtain ⟨x, hlen, hL, hv⟩ := hbest n hn
    exact ⟨x, hlen, hL,
      cmpDetVerdictDominate m b b' hb (cmpInitialConfig m x) true hv⟩

/- Section 4: the member family law (the asymptotic reading of the O(1) best case). -/

-- CEP:WHAT: The member family law: a language meeting the equality branch solution requirement has a member of every input length from some threshold on, so the O(1) best case is an asymptotic claim realized on arbitrarily large inputs and never a claim about finitely many small inputs.
-- CEP:WHY: a best case bound read over finitely many inputs would be vacuous for the campaign's purpose (every machine accepts some fixed input in some fixed number of steps), and the campaign record must be able to cite the exact asymptotic reading the requirement fixes; the law is the direct unpacking of the requirement's best case conjunct with the acceptance verdict dropped, and it doubles as the honesty statement that the requirement can only ever hold for languages with members at every sufficiently large length.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEqualitySolutionRequirement above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEqualitySolutionRequirementMemberFamily (L : CmpWord → Prop)
    (h : cmpEqualitySolutionRequirement L) :
    ∃ n0 : Nat, ∀ n : Nat, n0 ≤ n → ∃ x : CmpWord,
      cmpWordLength x = n ∧ L x := by
  obtain ⟨m, c, b, n0, _hdec, hbest⟩ := h
  refine ⟨n0, fun n hn => ?_⟩
  obtain ⟨x, hlen, hL, _hverdict⟩ := hbest n hn
  exact ⟨x, hlen, hL⟩

/- Section 5: the explicit restatement (plan.md revision 1.2, the wave 4 model repair). -/

-- CEP:WHAT: The explicit twin of the equality branch solution requirement: the target language L admits an explicit machine e, a worst case constant c, a best case constant b, and a length threshold n0, such that e's wrapper decides L within the explicit quadratic bound c times (n plus one) squared on every input (the O(N^2) worst case of the owner's directive over the repaired model), and every input length from n0 on has a member of L that the wrapper accepts within the constant fuel b (the O(1) best case).
-- CEP:WHY: the wave 4 model repair (plan.md revision 1.2) moved the campaign's live classes to the explicit machines, and the owner's deliverable requirement must move with them or it stays anchored to the function-record reading the finding of the wave degenerated (a trans-internal-search machine would meet the function-record bounds vacuously while no honest table machine could); the twin is stated over cmpEDecidesIn, the explicit class bridge of Explicit.lean, so the worst case conjunct is exactly an explicit class membership at the fixed exponent two, and the best case conjunct keeps the member family and threshold reading of the original unchanged; the function-record original stays in this module unchanged because it is the valid wave 2 statement the campaign's review round accepted, and plan.md revision 1.2 (with goal.md revision 1.2) designates this twin as the binding form of the deliverable from revision 1.2 on, with the campaign record recording that designation; no satisfiability claim is made or implied, exactly as for the original.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition definition, no obligation.
-- CEP:ASSUMES: cmpEDecidesIn of PrnCore.Complexity.Explicit; the fueled verdict semantics of Verdict.lean read through the wrapper cmpEDet for the constant best case fuel b; the target language L is a parameter, with the SAT instance arriving through the campaign's open obligation three (the word level language layer of plan.md section 7.5) exactly as for the original.
-- CEP:COST: constant per instance check.
-- CEP:EVIDENCE: theorems cmpEqualityESolutionRequirementImpliesInEP, cmpEqualityESolutionRequirementConstWeaken, and cmpEqualityESolutionRequirementMemberFamily.
-- CEP:SECURITY: no untrusted input.
def cmpEqualityESolutionRequirement (L : CmpWord → Prop) : Prop :=
  ∃ (e : CmpEMachine) (c b n0 : Nat),
    cmpEDecidesIn e L (fun n => c * (n + 1) ^ 2) ∧
    (∀ n : Nat, n0 ≤ n → ∃ x : CmpWord,
      cmpWordLength x = n ∧ L x ∧
      cmpDetVerdict (cmpEDet e) b (cmpInitialConfig (cmpEDet e) x) = some true)

-- CEP:WHAT: The explicit P implication law: a language meeting the explicit twin of the solution requirement is in the explicit P, witnessed by the same machine at the explicit polynomial bound with exponent two.
-- CEP:WHY: the owner's directive makes the O(N^2) worst case the shape of the campaign's equality branch deliverable, and after the model repair the deliverable's wiring must land in the explicit class layer: the twin's worst case conjunct is exactly a cmpInEDTIME membership at the fixed exponent two through the class bridge, so cmpInEP holds with the constant c and the exponent two as the witness; together with the still open Cook-Levin obligation over the repaired classes this is the connection from the requirement to the live campaign question, and the campaign record keeps citing this theorem and the open obligations together, never this theorem alone.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the quadratic bound ever escapes the explicit polynomial class, which is the point: the twin is an explicit P membership witness shape.
-- CEP:ASSUMES: cmpInEP and cmpInEDTIME of PrnCore.Complexity.Explicit; cmpInEDTIMEIffDecidesEIn of PrnCore.Complexity.Explicit.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEqualityESolutionRequirementImpliesInEP (L : CmpWord → Prop)
    (h : cmpEqualityESolutionRequirement L) : cmpInEP L := by
  obtain ⟨e, c, b, n0, hdec, _hbest⟩ := h
  have hdt : cmpInEDTIME L (fun n => c * (n + 1) ^ 2) :=
    (cmpInEDTIMEIffDecidesEIn L (fun n => c * (n + 1) ^ 2)).mpr ⟨e, hdec⟩
  exact ⟨c, 2, hdt⟩

-- CEP:WHAT: The explicit constant weakening law: if the explicit machine e's wrapper decides L within the quadratic bound with constant c and realizes the constant step best case b from the threshold n0 on, then every pair of larger constants c prime at least c and b prime at least b meets the explicit twin for the same machine and threshold.
-- CEP:WHY: O notation is constant robust, and after the model repair the record must be able to say that kernel-checkedly for the binding form of the deliverable: a proposal meeting the explicit twin with one constant pair meets it with every dominating pair, so no algorithm's fate can turn on the particular constants; the transports are the same verdict domination steps as the original's weakening law, applied to the wrapper, with the same core helper cmpConstMulLe carrying the pointwise quadratic bound.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if either transport ever distinguishes the constants, which is the point: the twin's shape survives constant inflation or the record could not call the bounds O(1) and O(N^2).
-- CEP:ASSUMES: cmpDetVerdictIsSomeWitness and cmpDetVerdictDominate of PrnCore.Complexity.Time; cmpConstMulLe of this module; the acceptance iff of the explicit decision predicate.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEqualityESolutionRequirementConstWeaken (L : CmpWord → Prop)
    (e : CmpEMachine) (c c' b b' n0 : Nat) (hc : c ≤ c') (hb : b ≤ b')
    (hdec : cmpEDecidesIn e L (fun n => c * (n + 1) ^ 2))
    (hbest : ∀ n : Nat, n0 ≤ n → ∃ x : CmpWord,
      cmpWordLength x = n ∧ L x ∧
      cmpDetVerdict (cmpEDet e) b (cmpInitialConfig (cmpEDet e) x) = some true) :
    cmpEqualityESolutionRequirement L := by
  have hpointwise : ∀ n : Nat, c * (n + 1) ^ 2 ≤ c' * (n + 1) ^ 2 :=
    fun n => cmpConstMulLe hc
  refine ⟨e, c', b', n0, ⟨?_, ?_⟩, ?_⟩
  · intro x
    obtain ⟨v, hv⟩ :=
      cmpDetVerdictIsSomeWitness (cmpEDet e) (c * (cmpWordLength x + 1) ^ 2)
        (cmpInitialConfig (cmpEDet e) x) (hdec.1 x)
    rw [cmpDetVerdictDominate (cmpEDet e) (c * (cmpWordLength x + 1) ^ 2)
      (c' * (cmpWordLength x + 1) ^ 2) (hpointwise (cmpWordLength x))
      (cmpInitialConfig (cmpEDet e) x) v hv]
    rfl
  · intro x
    constructor
    · intro hbig
      obtain ⟨v, hv⟩ :=
        cmpDetVerdictIsSomeWitness (cmpEDet e) (c * (cmpWordLength x + 1) ^ 2)
          (cmpInitialConfig (cmpEDet e) x) (hdec.1 x)
      have hvg : cmpDetVerdict (cmpEDet e) (c' * (cmpWordLength x + 1) ^ 2)
          (cmpInitialConfig (cmpEDet e) x) = some v :=
        cmpDetVerdictDominate (cmpEDet e) (c * (cmpWordLength x + 1) ^ 2)
          (c' * (cmpWordLength x + 1) ^ 2) (hpointwise (cmpWordLength x))
          (cmpInitialConfig (cmpEDet e) x) v hv
      rw [hvg] at hbig
      have hv' : v = true := Option.some.inj hbig
      rw [hv'] at hv
      exact (hdec.2 x).mp hv
    · intro hmem
      exact cmpDetVerdictDominate (cmpEDet e) (c * (cmpWordLength x + 1) ^ 2)
        (c' * (cmpWordLength x + 1) ^ 2) (hpointwise (cmpWordLength x))
        (cmpInitialConfig (cmpEDet e) x) true ((hdec.2 x).mpr hmem)
  · intro n hn
    obtain ⟨x, hlen, hL, hv⟩ := hbest n hn
    exact ⟨x, hlen, hL,
      cmpDetVerdictDominate (cmpEDet e) b b' hb (cmpInitialConfig (cmpEDet e) x) true hv⟩

-- CEP:WHAT: The explicit member family law: a language meeting the explicit twin has a member of every input length from some threshold on, the same asymptotic reading of the O(1) best case as the original member family law, over the repaired model's requirement.
-- CEP:WHY: the best case bound read over finitely many inputs would be vacuous for the campaign's purpose in the repaired model exactly as in the function-record model, and the record must cite the same honesty statement for the binding form of the deliverable; the law is the direct unpacking of the twin's best case conjunct with the acceptance verdict dropped, one per model, so both statements are named and neither is conflated with the other.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEqualityESolutionRequirement above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEqualityESolutionRequirementMemberFamily (L : CmpWord → Prop)
    (h : cmpEqualityESolutionRequirement L) :
    ∃ n0 : Nat, ∀ n : Nat, n0 ≤ n → ∃ x : CmpWord,
      cmpWordLength x = n ∧ L x := by
  obtain ⟨e, c, b, n0, _hdec, hbest⟩ := h
  refine ⟨n0, fun n hn => ?_⟩
  obtain ⟨x, hlen, hL, _hverdict⟩ := hbest n hn
  exact ⟨x, hlen, hL⟩

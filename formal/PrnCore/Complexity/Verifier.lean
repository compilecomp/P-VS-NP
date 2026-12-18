/- CEP:FILE: formal/PrnCore/Complexity/Verifier.lean
CEP:WHAT: The certificate-verifier characterization semantics of the P versus NP campaign over the explicit machines (plan.md section 3.3, opened by wave 4 after the model repair): the acceptance predicate cmpEVerifierAccepts (the verifier's wrapper accepts the encoded pair of the input and the witness within the declared explicit polynomial bound over the encoded pair's length), the verifier class cmpHasEVerifier (an explicit verifier machine, an explicit polynomial running time bound over every input, soundness for every witness word, and bounded completeness with an explicit polynomial witness-length bound), the definitional class bridge, the unbounded-witness law (soundness and completeness compose into the acceptance iff over unbounded witness words), the rejection law, the polynomial fuel monotonicity helper, and the constant weakening law (the class is invariant under constant and exponent inflation in both the running time bound and the witness-length bound, the O notation robustness statement).
CEP:WHY: plan.md section 3.3 demands the certificate-verifier characterization of NP with a specified pairing and encoding convention, and the wave's model repair first made that demand stateable honestly: the verifier runs over the explicit machines of the wave's repair, so its transition reading cannot hide computation in a function body and its running time bound counts honest table-driven transitions. The class is stated with soundness over every witness word (not only the bounded ones) and completeness over the bounded ones; that reading is a strengthening of the plan's displayed formula and is the one the equivalence theorem of the next wave needs: a verifier that accepted an over-long witness for a non-member would break the machine construction's soundness, so the class demands the sound side up front and the record discloses the strengthening beside the plan citation. The running time bound is over the encoded pair (the plan's convention: the verifier is deterministic and runs in polynomial time in the encoded pair), stated through the same explicit polynomial bounds the classes use, so the wave 5 constructions can compose the verifier's bound with the pair length bound of Encoding.lean without a convention change; the witness-length bound is the explicit polynomial bound over the input length, so bounded completeness is checkable per input; the weakening law exists because O notation is constant robust and the record must be able to say so kernel-checkedly, exactly as the owner's solution requirement carries its own weakening law; the unbounded-witness law exists because the machine construction of the next wave guesses witness words without a length meter, and the law is the piece of the class that construction consumes. No equivalence between this class and the explicit NP class is claimed in this module: both directions are the declared obligation of the next wave, and the campaign record keeps them open.
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: Every theorem is a full proof; a failing check here is a build failure. The class definition is a proposition definition, no obligation; no theorem here claims the class is inhabited for any language, and none may (that would be a resolution claim, which only the plan.md section 7.9 standard can admit).
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); imports PrnCore.Complexity.Explicit (and through it the whole committed machine semantics and class machinery), PrnCore.Complexity.Encoding for the pair encoding cmpEncodePair and its length law, and PrnCore.Complexity.Poly for the exponent monotonicity law cmpPowMono. The verifier is an explicit machine whose wrapper's verdict is read through the committed fueled semantics; the running time bound is the explicit polynomial c times (n plus one) to the k over the encoded pair length, the campaign's bound convention; the witness-length bound is the explicit polynomial c' times (n plus one) to the k' over the input length; the acceptance predicate names the verdict equation so the class and its laws state one reading everywhere; the soundness conjunct quantifies every witness word, the completeness conjunct every input, and neither mixes the other's quantifier.
CEP:COST: compile-time only.
CEP:EVIDENCE: lake env lean PrnCore/Complexity/Verifier.lean in CI; zero unproven obligations.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore/Complexity/Verifier.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the proofs inherit only Lean's own logical foundation (propext, Classical.choice, Quot.sound) through core lemmas, and no proof bridge constant is used.
CEP:FV-REFINEMENT: none; the Lean development is the artifact itself, with no extracted or hand written executable counterpart to refine.
-/

import PrnCore.Complexity.Explicit
import PrnCore.Complexity.Encoding
import PrnCore.Complexity.Poly

/- Section 1: the verifier acceptance predicate (plan.md section 3.3). -/

-- CEP:WHAT: The verifier acceptance predicate: the explicit verifier V, at the declared running time constants c and k, accepts the input x with the witness word w when V's wrapper reaches the acceptance verdict on the encoded pair of x and w within c times (the encoded pair's length plus one) to the k transitions.
-- CEP:WHY: plan.md section 3.3 states the verifier's check as V(x,w) = 1 with the running time measured in the encoded pair, and the campaign's honest reading of that is the committed fueled verdict on the pair encoding: naming it once keeps the class definition and every law below stating the same reading, the same convention the encoding's injectivity theorem and length law were built for; the predicate carries the constants explicitly because the class's soundness and completeness are both quantified at the same declared bound and the weakening law inflates exactly those constants.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: the fueled verdict cmpDetVerdict of Verdict.lean read through the explicit wrapper cmpEDet of Explicit.lean; the pair encoding cmpEncodePair of Encoding.lean; the input length cmpWordLength of Word.lean.
-- CEP:COST: constant per statement.
-- CEP:EVIDENCE: theorems cmpHasEVerifierWitnessIff and cmpHasEVerifierConstWeaken.
-- CEP:SECURITY: no untrusted input.
def cmpEVerifierAccepts (V : CmpEMachine) (c k : Nat) (x w : CmpWord) : Prop :=
  cmpDetVerdict (cmpEDet V) (c * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k)
    (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) = some true

/- Section 2: the verifier class (plan.md section 3.3 over the explicit machines). -/

-- CEP:WHAT: The explicit verifier class: the language L has a polynomial time verifier when some explicit verifier machine V, running time constants c and k, and witness-length constants c' and k' exist such that V's wrapper reaches some verdict within the explicit polynomial bound on every input (the totality conjunct, the deterministic verifier's total worst case running time), V's acceptance of an encoded pair implies the input is a member of L for every witness word (the soundness conjunct, over unbounded witnesses), and every member has a witness word within the explicit polynomial length bound that V accepts (the bounded completeness conjunct).
-- CEP:WHY: this is the campaign's formal statement of plan.md section 3.3's characterization, over the explicit machines the model repair fixed: the totality conjunct is the deterministic verifier's polynomial running time stated with the same two-conjunct discipline as cmpInDTIME (a bounded verdict on every input, never a partially halted simulation), the soundness conjunct is deliberately stronger than the plan's displayed backward direction (the plan's formula restricts the backward quantifier to bounded witnesses; a verifier admitting an over-long witness for a non-member would satisfy the displayed formula while breaking the verifier-to-machine construction of the next wave, so the class demands soundness for every witness word and the record discloses the strengthening beside the plan citation), and the completeness conjunct is the plan's forward direction with the witness-length bound as an explicit polynomial so the length convention is checkable per input exactly as the running time convention is; the two polynomial bound pairs are independent existentials because the verifier's running time and the witness length are different resources and the constructions of the next wave set them separately.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition definition, no obligation; the definition claims nothing about its own satisfiability for any language.
-- CEP:ASSUMES: cmpEVerifierAccepts above; the explicit polynomial bound convention of the campaign (c times (n plus one) to the k) for both resource bounds; the soundness conjunct over every witness word, the strengthening this module's header and the campaign record disclose.
-- CEP:COST: constant per class membership check.
-- CEP:EVIDENCE: theorems cmpHasEVerifierIffUnpacked, cmpHasEVerifierWitnessIff, cmpEVerifierReject, and cmpHasEVerifierConstWeaken.
-- CEP:SECURITY: no untrusted input.
def cmpHasEVerifier (L : CmpWord → Prop) : Prop :=
  ∃ (V : CmpEMachine) (c k c' k' : Nat),
    (∀ z : CmpWord,
      (cmpDetVerdict (cmpEDet V) (c * ((cmpWordLength z) + 1) ^ k)
        (cmpInitialConfig (cmpEDet V) z)).isSome = true) ∧
    (∀ x w : CmpWord, cmpEVerifierAccepts V c k x w → L x) ∧
    (∀ x : CmpWord, L x → ∃ w : CmpWord,
      cmpWordLength w ≤ c' * ((cmpWordLength x) + 1) ^ k' ∧
        cmpEVerifierAccepts V c k x w)

/- Section 3: the laws of the verifier semantics. -/

-- CEP:WHAT: The definitional class bridge: the class membership is exactly the unpacked existential over the verifier machine and the four constants with the three conjuncts.
-- CEP:WHY: the constructions of the next wave consume the class through the unpacked form while the record and the plan cite the packed name; proving the bridge once (it is definitional, no proof content) keeps the two readings provably the same statement, the same discipline as the class bridges of Time.lean, Requirement.lean, and Explicit.lean.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the two statements ever diverge, which is the point: the bridge is definitional.
-- CEP:ASSUMES: cmpHasEVerifier as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpHasEVerifierIffUnpacked (L : CmpWord → Prop) :
    cmpHasEVerifier L ↔
    ∃ (V : CmpEMachine) (c k c' k' : Nat),
      (∀ z : CmpWord,
        (cmpDetVerdict (cmpEDet V) (c * ((cmpWordLength z) + 1) ^ k)
          (cmpInitialConfig (cmpEDet V) z)).isSome = true) ∧
      (∀ x w : CmpWord, cmpEVerifierAccepts V c k x w → L x) ∧
      (∀ x : CmpWord, L x → ∃ w : CmpWord,
        cmpWordLength w ≤ c' * ((cmpWordLength x) + 1) ^ k' ∧
          cmpEVerifierAccepts V c k x w) := by
  constructor
  · intro h
    exact h
  · intro h
    exact h

-- CEP:WHAT: The unbounded-witness law: a language with a verifier in the class has a verifier machine and a declared running time bound such that, at every input, membership is exactly acceptance over unbounded witness words: the input is a member exactly when some witness word makes that verifier accept the encoded pair.
-- CEP:WHY: the verifier-to-machine construction of the next wave nondeterministically guesses witness words without a length meter, so the piece of the class it consumes is this unbounded iff at the class's own verifier machine and declared bound (a foreign verifier's acceptance proves nothing about the language, so the law binds the verifier the class itself fixed); the forward direction is the bounded completeness conjunct with the length bound dropped, and the backward direction is the soundness conjunct, so the law composes the two conjuncts of the class into the one statement the construction needs, and the record cites this name (never an informal paraphrase) when it explains what the construction implements.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the class's soundness and completeness conjuncts at one verifier machine and one declared bound.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpHasEVerifierWitnessIff (L : CmpWord → Prop) (h : cmpHasEVerifier L) :
    ∃ (V : CmpEMachine) (c k : Nat),
      ∀ x : CmpWord, (L x ↔ ∃ w : CmpWord, cmpEVerifierAccepts V c k x w) := by
  obtain ⟨V, c, k, c', k', _hhalt, hsound, hcomp⟩ := h
  refine ⟨V, c, k, fun x => ⟨?_, ?_⟩⟩
  · intro hmem
    obtain ⟨w, _hwle, hacc⟩ := hcomp x hmem
    exact ⟨w, hacc⟩
  · intro hacc
    obtain ⟨w, hw⟩ := hacc
    exact hsound x w hw

-- CEP:WHAT: The rejection law: a verifier's acceptance of any encoded pair witnesses membership, so a non-member input has no accepting witness word at the declared bound.
-- CEP:WHY: the contrapositive reading of the soundness conjunct, stated over the unpacked soundness hypothesis so both directions of the next wave's soundness arguments can cite one name; the proof is the hypothesis's own contraposition, no new content, and the campaign's style names it so the record's soundness citations stay one line.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the class's soundness conjunct at one verifier machine and one declared bound.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEVerifierReject (V : CmpEMachine) (c k : Nat) (L : CmpWord → Prop) (x w : CmpWord)
    (hsound : ∀ x w : CmpWord, cmpEVerifierAccepts V c k x w → L x) (hx : ¬ L x) :
    ¬ cmpEVerifierAccepts V c k x w :=
  fun hacc => hx (hsound x w hacc)

-- CEP:WHAT: The polynomial fuel monotonicity helper: the explicit polynomial bound c times (n plus one) to the k is pointwise dominated by c2 times (n plus one) to the k2 whenever c is at most c2 and k is at most k2.
-- CEP:WHY: the weakening law transports verdicts between dominating fuels and witness bounds between dominating polynomials, and the domination step needs the two-monotonicity fact (constants and exponents inflate the explicit bound form); the exponent half is the core exponent law the campaign already proved in Poly.lean (cmpPowMono) and the constant half is the core product monotonicity, so the helper delegates to both and adds no hand-rolled arithmetic, the same delegation discipline the wave 2 review round enforced on Requirement.lean's helper.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpPowMono of PrnCore.Complexity.Poly (with the base at least one, here from the successor form); Nat.mul_le_mul of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpHasEVerifierConstWeaken.
-- CEP:SECURITY: no untrusted input.
theorem cmpEPolyFuelMono (c c2 k k2 : Nat) (hc : c ≤ c2) (hk : k ≤ k2) (n : Nat) :
    c * (n + 1) ^ k ≤ c2 * (n + 1) ^ k2 := by
  have hpow : (n + 1) ^ k ≤ (n + 1) ^ k2 :=
    cmpPowMono (n + 1) k k2 (by omega) hk
  exact Nat.mul_le_mul hc hpow

-- CEP:WHAT: The constant weakening law: if the explicit verifier V decides within the running time constants c and k, is sound at that declared bound, and is boundedly complete with the witness constants c' and k', then the class holds with every dominating pair of constants: the machine is unchanged and the four constants inflate.
-- CEP:WHY: O notation is constant robust, and the campaign record must be able to say that kernel-checkedly for the verifier class exactly as the owner's solution requirement says it for the O(1) and O(N^2) shapes: a verifier meeting the class with one constant quadruple meets it with every dominating quadruple; the totality transport is one verdict domination step; the soundness transport is the load-bearing one: the verifier is total at the small bound, so a verdict reached within the dominating fuel is the small bound's own verdict (domination down through totality), hence acceptance at the dominating fuel is acceptance at the declared bound and the soundness conjunct applies, which is exactly why the class demands totality separately from soundness; the completeness transport dominates the witness's acceptance fuel up and the witness's length bound through the helper's monotonicity.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if either transport ever distinguishes the constant pairs, which is the point: the class's shape survives constant inflation or the record could not call the bounds polynomial.
-- CEP:ASSUMES: cmpDetVerdictIsSomeWitness and cmpDetVerdictDominate of PrnCore.Complexity.Time; cmpEPolyFuelMono of this module; Nat.le_trans of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpHasEVerifierConstWeaken (L : CmpWord → Prop) (V : CmpEMachine) (c k c' k' : Nat)
    (hhalt : ∀ z : CmpWord,
      (cmpDetVerdict (cmpEDet V) (c * ((cmpWordLength z) + 1) ^ k)
        (cmpInitialConfig (cmpEDet V) z)).isSome = true)
    (hsound : ∀ x w : CmpWord, cmpEVerifierAccepts V c k x w → L x)
    (hcomp : ∀ x : CmpWord, L x → ∃ w : CmpWord,
      cmpWordLength w ≤ c' * ((cmpWordLength x) + 1) ^ k' ∧
        cmpEVerifierAccepts V c k x w)
    (c2 k2 c2' k2' : Nat) (hc : c ≤ c2) (hk : k ≤ k2) (hc' : c' ≤ c2') (hk' : k' ≤ k2') :
    cmpHasEVerifier L := by
  refine ⟨V, c2, k2, c2', k2', ?_, ?_, ?_⟩
  · intro z
    obtain ⟨v, hv⟩ :=
      cmpDetVerdictIsSomeWitness (cmpEDet V) (c * ((cmpWordLength z) + 1) ^ k)
        (cmpInitialConfig (cmpEDet V) z) (hhalt z)
    rw [cmpDetVerdictDominate (cmpEDet V) (c * ((cmpWordLength z) + 1) ^ k)
      (c2 * ((cmpWordLength z) + 1) ^ k2)
      (cmpEPolyFuelMono c c2 k k2 hc hk (cmpWordLength z))
      (cmpInitialConfig (cmpEDet V) z) v hv]
    rfl
  · intro x w hacc2
    have hpair := hhalt (cmpEncodePair x w)
    obtain ⟨v, hv⟩ :=
      cmpDetVerdictIsSomeWitness (cmpEDet V)
        (c * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k)
        (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) hpair
    have hbig : cmpDetVerdict (cmpEDet V)
        (c2 * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k2)
        (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) = some v :=
      cmpDetVerdictDominate (cmpEDet V)
        (c * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k)
        (c2 * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k2)
        (cmpEPolyFuelMono c c2 k k2 hc hk (cmpWordLength (cmpEncodePair x w)))
        (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) v hv
    have hacc2' : cmpDetVerdict (cmpEDet V)
        (c2 * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k2)
        (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) = some true := hacc2
    rw [hbig] at hacc2'
    have hv' : v = true := Option.some.inj hacc2'
    rw [hv'] at hv
    exact hsound x w hv
  · intro x hL
    obtain ⟨w, hwle, hacc⟩ := hcomp x hL
    refine ⟨w, ?_, ?_⟩
    · exact Nat.le_trans hwle
        (cmpEPolyFuelMono c' c2' k' k2' hc' hk' (cmpWordLength x))
    · show cmpDetVerdict (cmpEDet V)
          (c2 * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k2)
          (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) = some true
      exact cmpDetVerdictDominate (cmpEDet V)
        (c * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k)
        (c2 * ((cmpWordLength (cmpEncodePair x w)) + 1) ^ k2)
        (cmpEPolyFuelMono c c2 k k2 hc hk (cmpWordLength (cmpEncodePair x w)))
        (cmpInitialConfig (cmpEDet V) (cmpEncodePair x w)) true hacc

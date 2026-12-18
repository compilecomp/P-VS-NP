/- CEP:FILE: formal/PrnCore/Complexity/BruteForce.lean
CEP:WHAT: The brute force model of the P versus NP campaign (the campaign owner's wave 3 directive): the exhaustive search SAT model over the campaign's formula layer, stated as the decider cmpBruteForceSat (the any fold of the evaluator over every binary word of the formula's variable length, decoding each word into an assignment), its correctness laws (soundness, completeness, and the decider iff satisfiability), the evaluation count work measure cmpBruteForceEvalCount (the exact number of formula evaluations the search performs, with early exit) and its laws (the length bound, the all false full count law, and the head satisfied constant count law), the two requirement witness families (the negated conjunction family whose every member is decided in one evaluation, the O(1) best case shape of the owner's requirement, and the unsat conjunction family whose every member costs the full enumeration, the exact worst case), and the exponential comparison laws that kernel check the model's verdict: the count on the unsat family is exactly two to the variable count, two to the n eventually exceeds every constant times (n plus one) squared, and therefore the brute force model fails the owner's O(N^2) worst case bound in both the variable count and the formula size readings while meeting the O(1) best case shape on a member of every size.
CEP:WHY: the campaign owner's wave 3 directive starts the brute force model and makes the deterministic exhaustive search the first algorithm candidate the campaign characterizes, with plan.md section 5.1's decisive requirement and the owner's wave 2 requirement (the O(1) best case and the O(N^2) worst case, formalized in Requirement.lean) as the yardsticks the characterization is judged against; the module is also the SAT layer's algorithm groundwork (the open obligations' verifier and SAT in NP layers build on its formula level witness and span machinery), so its total correctness (the decider iff) and its exact work behavior (the evaluation count laws) are kernel checked before the Python engine of the PRN repository mirrors them on the experiment corpus; the comparison laws exist because the owner's wave 2 requirement (a best case of O(1) and a worst case of O(N^2), formalized as cmpEqualitySolutionRequirement in Requirement.lean) is the yardstick every proposed solution is judged against, and the campaign record must be able to cite the brute force model's failure kernel checkedly rather than as folklore: the count theorem shows the model realizes the O(1) best case shape on the negated conjunction family (a satisfiable member of every variable count, each decided in one evaluation) while its worst case is the full enumeration, and the comparison theorems show that full enumeration exceeds every quadratic bound in the declared work measure, so the model is an honest baseline that does not meet the owner's worst case bound and the campaign's algorithm search must go beyond it; no claim about P versus NP, about the requirement's satisfiability for any language, or about the model's machine level running time is made or implied here, and the Cook-Levin connection remains guarded by the open obligation exactly as the campaign record states.
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: Every theorem is a full proof; a failing check here is a build failure. The decider and the count function are total structural recursions with no failure path. The comparison theorems must fail if the exponential bound ever fails to dominate the quadratic family, which is the point: the verdict is machine checked, never asserted.
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); imports PrnCore.Complexity.Word for the all words enumeration and its completeness and soundness laws and PrnCore.Complexity.SAT for the formula syntax, the evaluator, and satisfiability; no machine, verifier, reduction, or Cook-Levin definition appears here by design. The declared work measure is the evaluation count of plan.md section 3.6's work component: one unit is one full formula evaluation under one decoded assignment, the measure the count function computes exactly, and the module's bounds and the owner requirement comparisons are stated in this measure over the variable count and the formula size, never as machine level DTIME fuel: the translation of the enumeration into machine transitions (and with it the model's DTIME membership at the exponential bound) is future work of the encoding and Cook-Levin waves, and this module claims nothing there. The enumeration order is the campaign's existing order (the false extension precedes the true extension at every position), so the all false word is the first entry and the all true word the last, which the best case and worst case families consume. Assignments decode by reading the bit at the variable's index (word position p is variable p), with the out of range default false.
CEP:COST: compile-time only; the enumeration is a proof level object only, never executed at the sizes where its length matters.
CEP:EVIDENCE: lake env lean PrnCore/Complexity/BruteForce.lean in CI; zero unproven obligations; the exact family predictions consumed by the PRN repository's experiment engine tests.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore/Complexity/BruteForce.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the proofs inherit only Lean's own logical foundation (propext, Classical.choice, Quot.sound) through core lemmas, and no proof bridge constant is used; kernel decide on the two closed arithmetic goals of the comparison laws is the house-style witness evidence and adds no axiom.
CEP:FV-REFINEMENT: none for the Lean artifact itself; the PRN repository's experiment engine (scripts/run_brute_force_model.py) mirrors the decider and the evaluation count for the campaign's empirical program (plan.md section 9.4), and the mirror relation is tested there by the exact family predictions of this module (the one evaluation best case and the full enumeration worst case), but the engine is an experiment harness, never an extracted or refined verified artifact, and no correctness claim of the campaign rests on it.
-/

import PrnCore.Complexity.Word
import PrnCore.Complexity.SAT

/- Section 1: the assignment views (plan.md sections 4 and 7.5). -/

-- CEP:WHAT: The word to assignment decoder: the assignment that reads the variable's value at the variable's own position in the word, with false for every position at or beyond the word's length.
-- CEP:WHY: the brute force search enumerates binary words (the campaign's existing all words enumeration of Word.lean, plan.md section 3.1's input space), while the SAT layer's evaluator consumes assignments (total functions from variable indices to Bool), so the model needs one fixed bridge between the two representations; reading position p as variable p keeps the enumeration order and the variable indices aligned, and the out of range default false makes the decoder total for every variable index, as the SAT layer's assignment convention requires.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total function.
-- CEP:ASSUMES: List.getD of Lean 4 core with the false default; every word is finite, so indices beyond it read false.
-- CEP:COST: constant per variable read.
-- CEP:EVIDENCE: theorems cmpWordAssignmentAssignmentWord and cmpWordAssignmentWitnessWord.
-- CEP:SECURITY: no untrusted input.
def cmpWordAssignment (x : CmpWord) : Nat → Bool :=
  fun i => x.getD i false

-- CEP:WHAT: The assignment to word encoder: the word whose position p is the assignment's value at variable p, of exactly the requested length, built by appending one bit per variable position.
-- CEP:WHY: the completeness direction of the decider must show that every satisfying assignment is found inside a finite enumeration, so the model encodes the assignment's first n values into one word of length n and lets the word enumeration's completeness theorem find it; appending at the tail keeps position p equal to variable p, the inverse of the decoder above, so the round trip law below holds at every variable position.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total structural recursion.
-- CEP:ASSUMES: List.append of Lean 4 core; the recursion is structural in the length.
-- CEP:COST: quadratic in the requested length (one list append per position, each copying the prefix); a proof level object only, never executed at the sizes where that matters.
-- CEP:EVIDENCE: theorems cmpAssignmentWordLength and cmpWordAssignmentAssignmentWord.
-- CEP:SECURITY: no untrusted input.
def cmpAssignmentWord (a : Nat → Bool) : Nat → CmpWord
  | 0 => []
  | n + 1 => cmpAssignmentWord a n ++ [a n]

-- CEP:WHAT: The boundary helper for the appended bit: reading the appended element's own position in a word suffixed with one bit yields that bit.
-- CEP:WHY: the round trip law reads the appended bit at the position equal to the prefix's length, and the decoder routes by the index against the word structure, so the one position case is stated once here by structural induction over the prefix instead of repeating the index arithmetic at every use.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.getD's cons equations of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpWordAssignmentAssignmentWord.
-- CEP:SECURITY: no untrusted input.
theorem cmpWordAssignmentAppendBitEq (l : CmpWord) (x : CmpSymm) :
    (l ++ [x]).getD l.length false = x := by
  induction l with
  | nil => simp [List.getD]
  | cons y ys _ih => simp [List.getD]

-- CEP:WHAT: The boundary helper for the prefix: reading below the prefix's length in a word suffixed with one bit reads the prefix.
-- CEP:WHY: the round trip law reads the earlier positions from the prefix, and the decoder routes by the index against the word structure, so the below length case is stated once here by structural induction over the prefix, the exact counterpart of the appended bit case above.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.getD's cons equations of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpWordAssignmentAssignmentWord.
-- CEP:SECURITY: no untrusted input.
theorem cmpWordAssignmentAppendBitLt (l : CmpWord) (x : CmpSymm) (i : Nat)
    (h : i < l.length) : (l ++ [x]).getD i false = l.getD i false := by
  induction l generalizing i with
  | nil => exact absurd h (by simp)
  | cons y ys ih =>
      have hlen : ys.length + 1 = (y :: ys).length := by
        simp only [List.length_cons]
      cases i with
      | zero => simp [List.getD]
      | succ j =>
          simp only [List.getD, List.cons_append]
          exact ih j (by omega)

-- CEP:WHAT: The encoder length law: the encoded word has exactly the requested length.
-- CEP:WHY: the word enumeration's completeness theorem admits only words of the exact requested length, so the round trip through the encoder must carry its length law before the decider's completeness direction can invoke the enumeration.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.length_append and List.length_cons of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceSatComplete.
-- CEP:SECURITY: no untrusted input.
theorem cmpAssignmentWordLength (a : Nat → Bool) (n : Nat) :
    cmpWordLength (cmpAssignmentWord a n) = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
      simp only [cmpWordLength] at ih ⊢
      show (cmpAssignmentWord a (n + 1)).length = n + 1
      rw [cmpAssignmentWord]
      simp only [List.length_append, List.length_cons, List.length_nil]
      omega

-- CEP:WHAT: The round trip law: decoding the encoded word recovers the assignment's value at every variable position strictly below the encoded length.
-- CEP:WHY: the decider's completeness direction must evaluate the enumerated copy of a satisfying assignment, and the copy is honest only if the decode encode round trip is the identity on exactly the variable positions the formula reads, which is this law; the two boundary helpers carry the appended bit and the prefix cases, and the structural induction consumes one position per step.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpWordAssignment and cmpAssignmentWord as defined above; the two boundary helpers above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceSatComplete.
-- CEP:SECURITY: no untrusted input.
theorem cmpWordAssignmentAssignmentWord (a : Nat → Bool) (n i : Nat)
    (h : i < n) : cmpWordAssignment (cmpAssignmentWord a n) i = a i := by
  induction n generalizing i with
  | zero => exact absurd h (by omega)
  | succ n ih =>
      have hlen : (cmpAssignmentWord a n).length = n := by
        have hn := cmpAssignmentWordLength a n
        simp only [cmpWordLength] at hn
        exact hn
      by_cases hpos : i < n
      · rw [cmpAssignmentWord, cmpWordAssignment]
        rw [cmpWordAssignmentAppendBitLt _ _ _ (by omega)]
        exact ih i hpos
      · have hi : i = n := by omega
        rw [hi]
        rw [cmpAssignmentWord, cmpWordAssignment]
        have hidx : ((cmpAssignmentWord a n) ++ [a n]).getD n false =
            ((cmpAssignmentWord a n) ++ [a n]).getD
              (cmpAssignmentWord a n).length false := by rw [hlen]
        rw [hidx, cmpWordAssignmentAppendBitEq]

-- CEP:WHAT: The witness word decodes to the all false assignment: the campaign's witness word of any length reads false at every variable index.
-- CEP:WHY: the best case family's one evaluation theorem evaluates the first entry of the enumeration, which is the all false word, so the decoder's value on that word must be fixed once as the everywhere false assignment rather than recomputed per use.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpWordOfLength of Word.lean (the replicate of false); the within range and out of range reads both give false, so no length side condition is needed.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpWordAssignmentWitnessWord (n i : Nat) :
    cmpWordAssignment (cmpWordOfLength n) i = false := by
  induction n generalizing i with
  | zero => simp [cmpWordOfLength, cmpWordAssignment, List.getD]
  | succ n ih =>
      simp only [cmpWordOfLength, List.replicate_succ, cmpWordAssignment,
        List.getD]
      cases i with
      | zero => rfl
      | succ j => exact ih j

-- CEP:WHAT: The greatest variable index plus one: the formula's variable span, the length of the assignment prefix the evaluator can be sensitive to.
-- CEP:WHY: the brute force enumeration must cover exactly the variable positions the formula reads, no more and no fewer: the span is the natural number of distinct variable positions any evaluation can consult (every variable index of the formula is strictly below it), so enumerating all words of the span covers every valuation that matters and the work bounds can be stated in the span; the agreement lemma below makes the coverage argument precise.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total structural recursion.
-- CEP:ASSUMES: the variable indices are natural numbers; the span counts positions (index plus one), so a formula of variables zero through v has span v plus one, and a variable free formula has span zero.
-- CEP:COST: linear in the formula size.
-- CEP:EVIDENCE: theorem cmpEvalFormulaSpanAgree.
-- CEP:SECURITY: no untrusted input.
def cmpFormulaSpan : CmpFormula → Nat
  | CmpFormula.var i => i + 1
  | CmpFormula.neg φ => cmpFormulaSpan φ
  | CmpFormula.and φ ψ =>
      Nat.max (cmpFormulaSpan φ) (cmpFormulaSpan ψ)
  | CmpFormula.or φ ψ =>
      Nat.max (cmpFormulaSpan φ) (cmpFormulaSpan ψ)
  | CmpFormula.const _ => 0

-- CEP:WHAT: The agreement lemma: two assignments that agree on every variable position strictly below the formula's span evaluate the formula identically.
-- CEP:WHY: the brute force search evaluates decoded words rather than the original satisfying assignment, and the copy is faithful exactly when evaluation depends only on the positions below the span; the structural induction reduces the claim to the variable case, where the span's own definition guarantees the read position is in the agreement domain, so the evaluator's insensitivity to positions at or beyond the span is kernel checked once and the completeness direction consumes it as one lemma.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpan as defined above; Nat.max's left and right laws of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceSatComplete.
-- CEP:SECURITY: no untrusted input.
theorem cmpEvalFormulaSpanAgree (φ : CmpFormula) (a a' : Nat → Bool)
    (h : ∀ i, i < cmpFormulaSpan φ → a i = a' i) :
    cmpEvalFormula a φ = cmpEvalFormula a' φ := by
  induction φ generalizing a a' with
  | var i =>
      have hi : i < cmpFormulaSpan (CmpFormula.var i) := by
        simp only [cmpFormulaSpan]
        omega
      rw [cmpEvalFormulaVar, cmpEvalFormulaVar, h i hi]
  | neg φ ih =>
      rw [cmpEvalFormulaNeg, cmpEvalFormulaNeg, ih a a' h]
  | and φ ψ ihφ ihψ =>
      have hφ : ∀ i, i < cmpFormulaSpan φ → a i = a' i := by
        intro i hi
        exact h i (Nat.lt_of_lt_of_le hi (Nat.le_max_left _ _))
      have hψ : ∀ i, i < cmpFormulaSpan ψ → a i = a' i := by
        intro i hi
        exact h i (Nat.lt_of_lt_of_le hi (Nat.le_max_right _ _))
      rw [cmpEvalFormulaAnd, cmpEvalFormulaAnd, ihφ a a' hφ, ihψ a a' hψ]
  | or φ ψ ihφ ihψ =>
      have hφ : ∀ i, i < cmpFormulaSpan φ → a i = a' i := by
        intro i hi
        exact h i (Nat.lt_of_lt_of_le hi (Nat.le_max_left _ _))
      have hψ : ∀ i, i < cmpFormulaSpan ψ → a i = a' i := by
        intro i hi
        exact h i (Nat.lt_of_lt_of_le hi (Nat.le_max_right _ _))
      rw [cmpEvalFormulaOr, cmpEvalFormulaOr, ihφ a a' hφ, ihψ a a' hψ]
  | const b => rfl

/- Section 2: the brute force decider and its correctness laws (plan.md sections 4, 5.1, and 7.5). -/

-- CEP:WHAT: The brute force SAT decider: the any fold of the evaluator over every binary word of the formula's variable span, each word decoded into an assignment; the fold stops at the first word whose decoded assignment satisfies the formula.
-- CEP:WHY: the campaign owner's wave 3 directive starts the brute force model, and the exhaustive assignment search is that model: every candidate valuation is visited in the campaign's enumeration order until one satisfies; the decider is stated over the existing all words enumeration of Word.lean (reusing the campaign's input space construction rather than duplicating an enumerator) and the decoder of this module, so one evaluator and one enumeration serve the whole module, and the early exit of the any fold is what the evaluation count below measures honestly.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total fold over a finite list.
-- CEP:ASSUMES: cmpFormulaSpan fixes the enumeration length; List.any of Lean 4 core with the short circuit semantics; the enumeration order is false extension first, so the all false word is visited first.
-- CEP:COST: the evaluation count measured by cmpBruteForceEvalCount below, at most the enumeration length two to the span; proof level object only, never executed at the sizes where that matters.
-- CEP:EVIDENCE: theorems cmpBruteForceSatSound, cmpBruteForceSatComplete, and cmpBruteForceSatIffSat.
-- CEP:SECURITY: no untrusted input.
def cmpBruteForceSat (φ : CmpFormula) : Bool :=
  (cmpAllWords (cmpFormulaSpan φ)).any
    (fun x => cmpEvalFormula (cmpWordAssignment x) φ)

-- CEP:WHAT: The soundness law: if the brute force decider answers true, the formula is satisfiable, witnessed by the decoded assignment of the found word.
-- CEP:WHY: the model's yes answers must never be false positives, the first half of the total correctness the campaign requires of any proposed algorithm (plan.md section 12.4's acceptance and rejection conjuncts at the formula level); the proof unpacks the any fold's witness word and exhibits its decoded assignment as the satisfying assignment, so the found word is itself the certificate.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.any_eq_true of Lean 4 core; cmpSat's existential is over assignments, and the decoder produces one.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceSatSound (φ : CmpFormula)
    (h : cmpBruteForceSat φ = true) : cmpSat φ := by
  unfold cmpBruteForceSat at h
  rw [List.any_eq_true] at h
  obtain ⟨x, _hxmem, hx⟩ := h
  exact ⟨cmpWordAssignment x, hx⟩

-- CEP:WHAT: The completeness law: every satisfiable formula is answered true by the brute force decider, because the satisfying assignment's encoded word is an entry of the enumerated span and its decoded copy evaluates the formula identically.
-- CEP:WHY: the model's no answers must never be false negatives, the second half of the total correctness (plan.md section 12.4); the proof encodes the satisfying assignment's span many values into a word (the encoder), finds the word in the enumeration by Word.lean's completeness (the encoded length is exactly the span), and transfers the satisfying evaluation to the decoded copy through the round trip law and the agreement lemma, so the any fold's witness exists and the fold must answer true.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpAllWordsLengthComplete of Word.lean; the round trip law and the agreement lemma of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceSatComplete (φ : CmpFormula)
    (h : cmpSat φ) : cmpBruteForceSat φ = true := by
  obtain ⟨a, ha⟩ := h
  refine (List.any_eq_true).mpr
    ⟨cmpAssignmentWord a (cmpFormulaSpan φ), ?_, ?_⟩
  · exact cmpAllWordsLengthComplete _ _
      (cmpAssignmentWordLength a (cmpFormulaSpan φ))
  · rw [cmpEvalFormulaSpanAgree φ (cmpWordAssignment
        (cmpAssignmentWord a (cmpFormulaSpan φ))) a
        (fun i hi => cmpWordAssignmentAssignmentWord a _ i hi)]
    exact ha

-- CEP:WHAT: The decider iff: the brute force decider answers true exactly on the satisfiable formulas, the formula level total correctness of the brute force model.
-- CEP:WHY: plan.md section 12.4 requires a proposed algorithm to accept exactly the satisfiable instances and reject exactly the unsatisfiable ones, and the campaign's ledger entry for the model cites this theorem as the correctness claim; stating the two directions as one iff keeps the ledger's citation single and complete, the soundness and completeness halves above.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the soundness and completeness laws above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceSatIffSat (φ : CmpFormula) :
    cmpBruteForceSat φ = true ↔ cmpSat φ :=
  ⟨cmpBruteForceSatSound φ, cmpBruteForceSatComplete φ⟩

/- Section 3: the enumeration length and the evaluation count work measure (plan.md sections 3.6 and 9.4). -/

-- CEP:WHAT: The pair extension length law: extending every word of a list with both a false and a true bit doubles the entry count.
-- CEP:WHY: the all words enumeration grows by exactly this pair extension recursion, and the enumeration's exact length (two to the n) is the backbone of the work bounds below (the evaluation count is at most the enumeration length) and of the exact worst case theorem (the count on the unsat family equals the full enumeration), so the doubling law is isolated once here as a plain structural induction over the list being extended.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.flatMap, List.length_append, and List.length_cons of Lean 4 core; each pair contributes exactly two entries.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpAllWordsLength.
-- CEP:SECURITY: no untrusted input.
theorem cmpAllWordsPairLength (l : List CmpWord) :
    (l.flatMap (fun x => [false :: x, true :: x])).length = 2 * l.length := by
  induction l with
  | nil => simp [List.flatMap]
  | cons y ys ih =>
      simp only [List.flatMap_cons, List.length_append, List.length_cons,
        List.length_nil]
      omega

-- CEP:WHAT: The enumeration length law: the all words enumeration of length n has exactly two to the n entries, the full input space of plan.md section 3.1.
-- CEP:WHY: the brute force model's work bounds are stated in the enumeration length (the evaluation count never exceeds it) and the worst case theorem certifies the full enumeration as the count on the unsat family, so the exact count two to the n must be kernel checked rather than assumed; the induction is one application of the pair extension length law per input length.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpAllWords of Word.lean; Nat.pow_succ of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpBruteForceDeciderCountBound and cmpBruteForceEvalCountUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpAllWordsLength (n : Nat) : (cmpAllWords n).length = 2 ^ n := by
  induction n with
  | zero => simp [cmpAllWords, List.length_cons, List.length_nil]
  | succ n ih =>
      rw [cmpAllWords, cmpAllWordsPairLength, ih, Nat.pow_succ]
      omega

-- CEP:WHAT: The evaluation count work measure: the exact number of full formula evaluations the brute force search performs over a word list, counting one unit per word visited and stopping at the first satisfying word.
-- CEP:WHY: plan.md section 3.6 requires an explicitly defined computational operation count as the work component of the resource vector, and the campaign owner's requirement comparison needs a measure the model's behavior is stated in: this function counts the evaluations of the any fold honestly (one per visited word, the early exit after the first satisfying word), so the best case (one), the worst case (the full enumeration), and the bound (the enumeration length) are all exact statements about one declared measure rather than prose; the measure is this module's declared work measure, never a machine level fuel claim.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total structural recursion.
-- CEP:ASSUMES: the count mirrors cmpBruteForceSat's any fold exactly: the same evaluator, the same decoder, and the same stop condition, so the count is the search's own work.
-- CEP:COST: linear in the visited word count; proof level object only.
-- CEP:EVIDENCE: theorems cmpBruteForceEvalCountLe, cmpBruteForceEvalCountAllFalse, and cmpBruteForceEvalCountHeadSat.
-- CEP:SECURITY: no untrusted input.
def cmpBruteForceEvalCount (φ : CmpFormula) : List CmpWord → Nat
  | [] => 0
  | x :: rest =>
      if cmpEvalFormula (cmpWordAssignment x) φ then 1
      else 1 + cmpBruteForceEvalCount φ rest

-- CEP:WHAT: The decider count: the evaluation count of the brute force decider itself, over the decider's own enumeration (every word of the formula's variable span).
-- CEP:WHY: the work measure of an instance is the count on the decider's enumeration, not on an arbitrary list, so the named composition fixes the instance work measure the bounds and the family theorems below quantify over; keeping it a named definition keeps every later statement free of the list plumbing.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definition.
-- CEP:ASSUMES: cmpBruteForceSat enumerates exactly cmpAllWords of the span, so this is the decider's work.
-- CEP:COST: the evaluation count itself; proof level object only.
-- CEP:EVIDENCE: theorems cmpBruteForceDeciderCountBound, cmpBruteForceEvalCountNegConjFamily, and cmpBruteForceEvalCountUnsatFamily.
-- CEP:SECURITY: no untrusted input.
def cmpBruteForceDeciderCount (φ : CmpFormula) : Nat :=
  cmpBruteForceEvalCount φ (cmpAllWords (cmpFormulaSpan φ))

-- CEP:WHAT: The count bound law: the evaluation count over any word list never exceeds the list's length, so the decider count never exceeds the enumeration length.
-- CEP:WHY: the brute force model's work must be bounded by the search space it visits (the first half of the work certificate), and the corollary below instantiates the bound on the enumeration to give the exponential ceiling two to the span; the induction accounts the one unit per visited word in both the early exit and the full visit branches.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpBruteForceEvalCount as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceDeciderCountBound.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceEvalCountLe (φ : CmpFormula) (l : List CmpWord) :
    cmpBruteForceEvalCount φ l ≤ l.length := by
  induction l with
  | nil => simp [cmpBruteForceEvalCount]
  | cons y ys ih =>
      simp only [cmpBruteForceEvalCount, List.length_cons]
      split
      · omega
      · omega

-- CEP:WHAT: The decider count bound: the brute force decider's evaluation count on any formula never exceeds two to the formula's variable span, the exponential ceiling of the work measure.
-- CEP:WHY: the work certificate's first half: the model visits at most the whole assignment space of the span, so the exponential ceiling holds for every formula, and the record cites this bound together with the exact worst case theorem below; the bound is in the declared evaluation count measure, never a machine level time claim.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpAllWordsLength above; cmpBruteForceEvalCountLe above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceDeciderCountBound (φ : CmpFormula) :
    cmpBruteForceDeciderCount φ ≤ 2 ^ (cmpFormulaSpan φ) := by
  unfold cmpBruteForceDeciderCount
  have hle := cmpBruteForceEvalCountLe φ (cmpAllWords (cmpFormulaSpan φ))
  rw [cmpAllWordsLength] at hle
  exact hle

-- CEP:WHAT: The all false full count law: if every word of the list evaluates the formula false, the evaluation count is the whole list length, the early exit never firing.
-- CEP:WHY: the unsat family's exact worst case theorem needs the case where no visited word satisfies, and the honest reading is that the count then equals the full space (every word is evaluated, none twice); the induction consumes the list head's false evaluation to take the full visit branch and the membership law to inherit the hypothesis for the tail.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpBruteForceEvalCount as defined above; List.mem_cons of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceEvalCountAllFalse (φ : CmpFormula) (l : List CmpWord)
    (h : ∀ x ∈ l, cmpEvalFormula (cmpWordAssignment x) φ = false) :
    cmpBruteForceEvalCount φ l = l.length := by
  induction l with
  | nil => simp [cmpBruteForceEvalCount]
  | cons y ys ih =>
      have hhead : cmpEvalFormula (cmpWordAssignment y) φ = false :=
        h y (List.mem_cons_self ..)
      have htail :
          ∀ x ∈ ys, cmpEvalFormula (cmpWordAssignment x) φ = false :=
        fun x hx => h x (List.mem_cons_of_mem _ hx)
      have hcount := ih htail
      simp only [cmpBruteForceEvalCount, List.length_cons]
      split
      · next htrue => rw [hhead] at htrue; exact absurd htrue (by simp)
      · next _hfalse => omega

-- CEP:WHAT: The enumeration head law: the first entry of the all words enumeration of any length is the campaign's witness word of that length, the all false word.
-- CEP:WHY: the best case theorem evaluates the first visited word, and the campaign's enumeration order (the false extension first at every position) makes that word the all false word of exactly the requested length; fixing the head once here by induction lets the best case theorem cite it without rederiving the flatMap order, and the proof consumes the nonempty head argument per position.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpAllWords of Word.lean with the false extension preceding the true extension; List.head?_cons and List.cons_append of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpAllWordsHeadIsWitness (n : Nat) :
    (cmpAllWords n).head? = some (cmpWordOfLength n) := by
  induction n with
  | zero => rfl
  | succ n ih =>
      rw [cmpAllWords]
      match hw : cmpAllWords n with
      | [] => rw [hw] at ih; simp at ih
      | y :: rest =>
          have hy : y = cmpWordOfLength n := by
            rw [hw] at ih
            exact Option.some.inj ih
          simp only [List.flatMap_cons, List.cons_append, List.head?_cons,
            hy, cmpWordOfLength, List.replicate_succ]

-- CEP:WHAT: The head satisfied count law: if the first entry of a word list satisfies the formula, the evaluation count over the list is one, the search stopping at the first visit.
-- CEP:WHY: the best case theorem instantiates this law on the enumeration's head with the best case family, and the law makes the early exit's work effect exact: a first visit that satisfies costs one evaluation and nothing more; the proof is the count definition's true branch once the head is identified.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpBruteForceEvalCount as defined above; List.head?_cons of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceEvalCountHeadSat (φ : CmpFormula)
    (l : List CmpWord) (x : CmpWord)
    (hl : l.head? = some x)
    (hx : cmpEvalFormula (cmpWordAssignment x) φ = true) :
    cmpBruteForceEvalCount φ l = 1 := by
  cases l with
  | nil => simp at hl
  | cons z rest =>
      have hz : z = x := Option.some.inj hl
      rw [hz, cmpBruteForceEvalCount, hx]
      rfl

/- Section 4: the requirement witness families (the owner's O(1) best case and the exact worst case). -/

-- CEP:WHAT: The conjunction range family: the conjunction of the variables lo through lo plus k minus one, built bottom up so the lowest index is the outermost conjunction; the zero case is the true constant.
-- CEP:WHY: the unsat family below conjoins this range with a contradiction on the first variable, and the family must grow one variable at a time so its variable span and its formula size are exactly the family parameter, which the span and size laws below kernel check; the range's own evaluation law (true exactly under the assignments setting every covered variable true) is the piece the unsat family's evaluation law consumes.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total structural recursion.
-- CEP:ASSUMES: the variable indices are consecutive natural numbers from the base; the zero case covers no variables.
-- CEP:COST: linear in k.
-- CEP:EVIDENCE: theorems cmpEvalConjRangeIff, cmpFormulaSpanConjRange, and cmpFormulaSizeConjRange.
-- CEP:SECURITY: no untrusted input.
def cmpConjRange (lo : Nat) : Nat → CmpFormula
  | 0 => CmpFormula.const true
  | k + 1 =>
      CmpFormula.and (CmpFormula.var lo) (cmpConjRange (lo + 1) k)

-- CEP:WHAT: The negated conjunction family: the conjunction of the negations of the variables lo through lo plus k minus one, the mirror of the conjunction range above; the zero case is the true constant.
-- CEP:WHY: the owner's requirement demands the O(1) best case be realized on a member of every sufficiently large size, and this family witnesses the shape at every parameter (the requirement's own member family law fixes the asymptotic threshold reading): it is satisfiable at every parameter (the all false assignment satisfies every negation), its first enumerated word is exactly that assignment, and it grows one variable per parameter, so the search decides every member in one evaluation; the family and its evaluation law are the campaign's kernel checked best case shape witness in the declared work measure.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total structural recursion.
-- CEP:ASSUMES: the same consecutive variable indices as the conjunction range; the zero case covers no variables.
-- CEP:COST: linear in k.
-- CEP:EVIDENCE: theorems cmpEvalNegConjRangeIff and cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
def cmpNegConjRange (lo : Nat) : Nat → CmpFormula
  | 0 => CmpFormula.const true
  | k + 1 =>
      CmpFormula.and (CmpFormula.neg (CmpFormula.var lo))
        (cmpNegConjRange (lo + 1) k)

-- CEP:WHAT: The best case family at parameter v: the negated conjunction over the variables zero through v minus one, the family of the owner's O(1) best case shape.
-- CEP:WHY: fixing the base at zero names the family the count theorem quantifies over; every member is satisfiable and decided in one evaluation, so the family witnesses the best case shape at every variable count from one on.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definition.
-- CEP:ASSUMES: the parameter is the variable count.
-- CEP:COST: constant.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
def cmpNegConjFamily (v : Nat) : CmpFormula := cmpNegConjRange 0 v

-- CEP:WHAT: The unsat family at parameter v: the conjunction of the variables zero through v minus one with the negation of the first variable, unsatisfiable for every parameter from one on, the family of the exact worst case.
-- CEP:WHY: the brute force model's worst case must be certified on a family where the early exit can never fire, and this family is unsatisfiable at every parameter from one on (setting the first variable true falsifies the negation, setting it false falsifies the conjunction), so the search evaluates the whole enumeration; the family grows one variable per parameter, which the span and size laws below kernel check, so the full enumeration cost two to the v is the exact worst case cost in the declared work measure.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definition.
-- CEP:ASSUMES: the parameter is the variable count; the family is stated for parameters from one on in the theorems below.
-- CEP:COST: constant.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountUnsatFamily.
-- CEP:SECURITY: no untrusted input.
def cmpUnsatFamily (v : Nat) : CmpFormula :=
  CmpFormula.and (cmpConjRange 0 v) (CmpFormula.neg (CmpFormula.var 0))

-- CEP:WHAT: The conjunction range evaluation law: the range over k variables evaluates true exactly under the assignments setting every covered variable true.
-- CEP:WHY: the unsat family's evaluation law needs the conjunction side's requirement, and the law is the structural reading of a conjunction of variables; the induction splits the outermost variable off and shifts the base, with the index arithmetic (the successor case reads the same variable under the shifted base) carried by the base shift.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEvalFormulaAnd, cmpEvalFormulaVar, and Bool.and_eq_true of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpUnsatFamilyEvalFalse.
-- CEP:SECURITY: no untrusted input.
theorem cmpEvalConjRangeIff (a : Nat → Bool) (lo k : Nat) :
    cmpEvalFormula a (cmpConjRange lo k) = true ↔
      ∀ i, i < k → a (lo + i) = true := by
  induction k generalizing lo with
  | zero =>
      refine ⟨fun _ i hi => ?_, fun _ => rfl⟩
      exact absurd hi (by omega)
  | succ k ih =>
      simp only [cmpConjRange, cmpEvalFormulaAnd, cmpEvalFormulaVar,
        Bool.and_eq_true]
      refine ⟨fun hpair i hi => ?_, fun hall => ⟨hall 0 (by omega), ?_⟩⟩
      · obtain ⟨hlo, hrest⟩ := hpair
        cases i with
        | zero => exact hlo
        | succ j =>
            have hnext := (ih (lo + 1)).mp hrest j (by omega)
            rw [show lo + 1 + j = lo + (j + 1) from by omega] at hnext
            exact hnext
      · refine (ih (lo + 1)).mpr (fun j hj => ?_)
        have hnext := hall (j + 1) (by omega)
        rw [show lo + (j + 1) = lo + 1 + j from by omega] at hnext
        exact hnext

-- CEP:WHAT: The negated conjunction evaluation law: the negated range over k variables evaluates true exactly under the assignments setting every covered variable false.
-- CEP:WHY: the best case family's witness evaluation needs the law's all false direction, and the law is the mirror of the conjunction range's law; the negation case analysis on the first variable is isolated in the hypothesis rewrite so the induction carries only the base shift.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEvalFormulaNeg, cmpEvalFormulaVar, and Bool.and_eq_true of Lean 4 core; the negation bridge (!(a lo) = true reads a lo = false).
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpNegConjFamilyWitnessEval.
-- CEP:SECURITY: no untrusted input.
theorem cmpEvalNegConjRangeIff (a : Nat → Bool) (lo k : Nat) :
    cmpEvalFormula a (cmpNegConjRange lo k) = true ↔
      ∀ i, i < k → a (lo + i) = false := by
  induction k generalizing lo with
  | zero =>
      refine ⟨fun _ i hi => ?_, fun _ => rfl⟩
      exact absurd hi (by omega)
  | succ k ih =>
      have hneg : (!(a lo)) = true ↔ a lo = false := by simp
      simp only [cmpNegConjRange, cmpEvalFormulaAnd, cmpEvalFormulaNeg,
        cmpEvalFormulaVar, Bool.and_eq_true]
      rw [hneg]
      refine ⟨fun hpair i hi => ?_, fun hall => ⟨hall 0 (by omega), ?_⟩⟩
      · obtain ⟨hlo, hrest⟩ := hpair
        cases i with
        | zero => exact hlo
        | succ j =>
            have hnext := (ih (lo + 1)).mp hrest j (by omega)
            rw [show lo + 1 + j = lo + (j + 1) from by omega] at hnext
            exact hnext
      · refine (ih (lo + 1)).mpr (fun j hj => ?_)
        have hnext := hall (j + 1) (by omega)
        rw [show lo + (j + 1) = lo + 1 + j from by omega] at hnext
        exact hnext

/- Section 4b: the size measure, the structural constructor laws of the span and the size measures, and the family span laws (the laws the family evaluation, satisfiability, and count theorems below rewrite through). -/

-- CEP:WHAT: The formula size: the constructor count of a formula, the size measure of the model's size scoped verdict.
-- CEP:WHY: the owner's requirement is stated over the input length, and the campaign's word level encoding of formulas is not yet built (the language layer remains the open obligation), so the module states the size scoped verdict over the one honest size proxy available, the constructor count of the formula layer itself; the size function is that count, and the unsat family's size law below fixes the family's size at twice the parameter plus four.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total structural recursion.
-- CEP:ASSUMES: one unit per constructor; the campaign's formula syntax of SAT.lean.
-- CEP:COST: linear in the formula.
-- CEP:EVIDENCE: theorem cmpFormulaSizeUnsatFamily.
-- CEP:SECURITY: no untrusted input.
def cmpFormulaSize : CmpFormula → Nat
  | CmpFormula.var _ => 1
  | CmpFormula.neg φ => 1 + cmpFormulaSize φ
  | CmpFormula.and φ ψ => 1 + cmpFormulaSize φ + cmpFormulaSize ψ
  | CmpFormula.or φ ψ => 1 + cmpFormulaSize φ + cmpFormulaSize ψ
  | CmpFormula.const _ => 1

-- CEP:WHAT: The span constructor law of the conjunction: the span of a conjunction is the maximum of the two subspans.
-- CEP:WHY: the family span laws below rewrite through the span's conjunction case without unfolding the whole span function (a simp only over the span definition would also unfold the inner family recursion and break the induction), so the one constructor equation is stated as a named rfl law exactly as the house style does for the evaluator.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; definitional.
-- CEP:ASSUMES: cmpFormulaSpan as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpFormulaSpanConjRange and cmpFormulaSpanUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanAnd (φ ψ : CmpFormula) :
    cmpFormulaSpan (CmpFormula.and φ ψ) =
      Nat.max (cmpFormulaSpan φ) (cmpFormulaSpan ψ) := rfl

-- CEP:WHAT: The span constructor law of the negation: the span of a negation is the span of the subformula.
-- CEP:WHY: the family span laws rewrite through the negation case for the same reason as the conjunction law above; the constructor equation is definitional.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; definitional.
-- CEP:ASSUMES: cmpFormulaSpan as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSpanUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanNeg (φ : CmpFormula) :
    cmpFormulaSpan (CmpFormula.neg φ) = cmpFormulaSpan φ := rfl

-- CEP:WHAT: The span constructor law of the variable: the span of a variable is the index plus one.
-- CEP:WHY: the family span laws rewrite the variable case to the explicit index arithmetic; the constructor equation is definitional.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; definitional.
-- CEP:ASSUMES: cmpFormulaSpan as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSpanUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanVar (i : Nat) :
    cmpFormulaSpan (CmpFormula.var i) = i + 1 := rfl

-- CEP:WHAT: The size constructor law of the conjunction: the size of a conjunction is one plus the two subsizes.
-- CEP:WHY: the family size laws below rewrite through the size's conjunction case without unfolding the whole size function (the same over unfolding hazard the span laws avoid); the constructor equation is definitional.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; definitional.
-- CEP:ASSUMES: cmpFormulaSize as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSizeUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSizeAnd (φ ψ : CmpFormula) :
    cmpFormulaSize (CmpFormula.and φ ψ) =
      1 + cmpFormulaSize φ + cmpFormulaSize ψ := rfl

-- CEP:WHAT: The size constructor law of the negation: the size of a negation is one plus the subformula's size.
-- CEP:WHY: the family size laws rewrite through the negation case for the same reason as the conjunction law above; the constructor equation is definitional.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; definitional.
-- CEP:ASSUMES: cmpFormulaSize as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSizeUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSizeNeg (φ : CmpFormula) :
    cmpFormulaSize (CmpFormula.neg φ) = 1 + cmpFormulaSize φ := rfl

-- CEP:WHAT: The size constructor law of the variable: the size of a variable is one.
-- CEP:WHY: the family size laws rewrite the variable case to the explicit count; the constructor equation is definitional.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; definitional.
-- CEP:ASSUMES: cmpFormulaSize as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSizeConjRange.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSizeVar (i : Nat) :
    cmpFormulaSize (CmpFormula.var i) = 1 := rfl

-- CEP:WHAT: The conjunction range span law: the range over k variables from the base has exactly the span base plus k, for every k from one on.
-- CEP:WHY: the unsat family's span must equal the family parameter so the decider's enumeration is exactly the assignment space of the covered variables, and the law is the structural induction over the outermost conjunction with the maximum resolved by the base shift; the k from one on side condition is the law's own honest scope, since the zero case is the constant with span zero.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpan as defined above; Nat.max_zero and Nat.max_eq_right of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSpanUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanConjRange (j lo : Nat) :
    cmpFormulaSpan (cmpConjRange lo (j + 1)) = lo + (j + 1) := by
  induction j generalizing lo with
  | zero =>
      show Nat.max (lo + 1) 0 = lo + (0 + 1)
      have hmax : Nat.max (lo + 1) 0 = lo + 1 :=
        Nat.max_eq_left (Nat.zero_le (lo + 1))
      rw [hmax]
  | succ j ih =>
      show cmpFormulaSpan (CmpFormula.and (CmpFormula.var lo)
          (cmpConjRange (lo + 1) (j + 1))) = lo + (j + 1 + 1)
      rw [cmpFormulaSpanAnd, cmpFormulaSpanVar, ih (lo + 1)]
      have hmax : Nat.max (lo + 1) (lo + 1 + (j + 1)) = lo + 1 + (j + 1) :=
        Nat.max_eq_right (by omega)
      rw [hmax]
      omega

-- CEP:WHAT: The negated conjunction span law: the negated range over k variables from the base has exactly the span base plus k, for every k from one on.
-- CEP:WHY: the best case family's span must equal the family parameter so the decider's enumeration is exactly the assignment space of the covered variables; the negation constructor does not change the span, so the induction is the conjunction range's with the negated variable in the maximum.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpan as defined above; Nat.max_zero and Nat.max_eq_right of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanNegConjRange (j lo : Nat) :
    cmpFormulaSpan (cmpNegConjRange lo (j + 1)) = lo + (j + 1) := by
  induction j generalizing lo with
  | zero =>
      show Nat.max (lo + 1) 0 = lo + (0 + 1)
      have hmax : Nat.max (lo + 1) 0 = lo + 1 :=
        Nat.max_eq_left (Nat.zero_le (lo + 1))
      rw [hmax]
  | succ j ih =>
      show cmpFormulaSpan (CmpFormula.and (CmpFormula.neg (CmpFormula.var lo))
          (cmpNegConjRange (lo + 1) (j + 1))) = lo + (j + 1 + 1)
      rw [cmpFormulaSpanAnd, cmpFormulaSpanNeg, cmpFormulaSpanVar, ih (lo + 1)]
      have hmax : Nat.max (lo + 1) (lo + 1 + (j + 1)) = lo + 1 + (j + 1) :=
        Nat.max_eq_right (by omega)
      rw [hmax]
      omega

-- CEP:WHAT: The best case family span law: the negated conjunction family at parameter v from one on has exactly the span v.
-- CEP:WHY: the decider count of the family must enumerate exactly the v covered variables, which the span law fixes before the count theorem can rewrite the enumeration length.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpanNegConjRange above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanNegConjFamily (v : Nat) (hv : 1 ≤ v) :
    cmpFormulaSpan (cmpNegConjFamily v) = v := by
  obtain ⟨j, hj⟩ : ∃ j, v = j + 1 := ⟨v - 1, by omega⟩
  unfold cmpNegConjFamily
  rw [hj, cmpFormulaSpanNegConjRange j 0, Nat.zero_add]

-- CEP:WHAT: The unsat family span law: the unsat family at parameter v from one on has exactly the span v.
-- CEP:WHY: the decider count of the family must enumerate exactly the v covered variables, which the span law fixes before the count theorem can rewrite the enumeration length; the maximum resolves to the range's span because the negated first variable contributes the span one.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpanConjRange above; Nat.max_eq_left of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSpanUnsatFamily (v : Nat) (hv : 1 ≤ v) :
    cmpFormulaSpan (cmpUnsatFamily v) = v := by
  obtain ⟨j, hj⟩ : ∃ j, v = j + 1 := ⟨v - 1, by omega⟩
  unfold cmpUnsatFamily
  rw [hj, cmpFormulaSpanAnd, cmpFormulaSpanNeg, cmpFormulaSpanVar,
    cmpFormulaSpanConjRange j 0]
  have hmax : Nat.max (0 + (j + 1)) (0 + 1) = 0 + (j + 1) :=
    Nat.max_eq_left (by omega)
  rw [hmax]
  omega

-- CEP:WHAT: The unsat family evaluation law: every assignment evaluates the unsat family false, for every parameter from one on.
-- CEP:WHY: the exact worst case theorem needs that no visited word can satisfy the family, and the law is the family's own unsatisfiability stated at the assignment level; the proof is the case analysis the construction bakes in (the first variable true falsifies the negation, the first variable false falsifies the conjunction, since the conjunction covers the first variable), so the law is exactly the two cases with no enumeration structure needed.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEvalFormulaAnd, cmpEvalFormulaNeg, and cmpEvalFormulaVar of Lean 4 core; cmpEvalConjRangeIff above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpUnsatFamilyEvalFalse (v : Nat) (hv : 1 ≤ v) (a : Nat → Bool) :
    cmpEvalFormula a (cmpUnsatFamily v) = false := by
  unfold cmpUnsatFamily
  rw [cmpEvalFormulaAnd]
  cases h0 : a 0 with
  | true =>
      rw [cmpEvalFormulaNeg, cmpEvalFormulaVar, h0]
      simp
  | false =>
      have hA : cmpEvalFormula a (cmpConjRange 0 v) = false := by
        cases hA : cmpEvalFormula a (cmpConjRange 0 v) with
        | true =>
            have hbad : a 0 = true := (cmpEvalConjRangeIff a 0 v).mp hA 0 hv
            exact absurd (hbad.symm.trans h0) (by simp)
        | false => rfl
      rw [hA]
      simp

-- CEP:WHAT: The best case family witness evaluation: the all false assignment (the decoded witness word) satisfies the best case family at every parameter, with no lower bound on the parameter.
-- CEP:WHY: the one evaluation count theorem evaluates the enumeration's first word, and this law is that evaluation; the negated conjunction law's all false direction and the witness word's decode law carry the whole proof.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEvalNegConjRangeIff and cmpWordAssignmentWitnessWord above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceEvalCountNegConjFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpNegConjFamilyWitnessEval (v : Nat) :
    cmpEvalFormula (cmpWordAssignment (cmpWordOfLength v)) (cmpNegConjFamily v)
      = true := by
  refine (cmpEvalNegConjRangeIff _ 0 v).mpr (fun i _hi => ?_)
  exact cmpWordAssignmentWitnessWord v (0 + i)

-- CEP:WHAT: The best case family satisfiability: the family is satisfiable at every parameter, with no lower bound on the parameter.
-- CEP:WHY: the owner's requirement reads the best case over members of the target language, so the family witnessing the O(1) best case shape must be satisfiable at every parameter; the witness is the decoded witness word's assignment.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpNegConjFamilyWitnessEval above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpNegConjFamilySat (v : Nat) : cmpSat (cmpNegConjFamily v) :=
  ⟨cmpWordAssignment (cmpWordOfLength v), cmpNegConjFamilyWitnessEval v⟩

-- CEP:WHAT: The best case count law: the brute force decider decides every member of the best case family in exactly one evaluation, at every parameter from one on, the O(1) best case shape of the owner's requirement realized on a satisfiable member of every variable count from one on.
-- CEP:WHY: the campaign owner's wave 2 requirement fixes the O(1) best case shape, and this theorem is the brute force model's kernel checked standing against it: the family's span makes the enumeration exactly the covered variables, the enumeration's head is the all false witness word, and the head satisfied count law turns the witness evaluation into the one evaluation cost, so the model meets the best case shape on this family at every size; the record reads this together with the worst case verdicts below, never alone.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpanNegConjFamily, cmpAllWordsHeadIsWitness, cmpNegConjFamilyWitnessEval, and cmpBruteForceEvalCountHeadSat above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceEvalCountNegConjFamily (v : Nat) (hv : 1 ≤ v) :
    cmpBruteForceDeciderCount (cmpNegConjFamily v) = 1 := by
  have hspan : cmpFormulaSpan (cmpNegConjFamily v) = v :=
    cmpFormulaSpanNegConjFamily v hv
  unfold cmpBruteForceDeciderCount
  rw [hspan]
  exact cmpBruteForceEvalCountHeadSat _ _ _
    (cmpAllWordsHeadIsWitness v) (cmpNegConjFamilyWitnessEval v)

-- CEP:WHAT: The exact worst case count law: the brute force decider spends exactly two to the v evaluations on every member of the unsat family, at every parameter from one on, the full enumeration with no early exit.
-- CEP:WHY: the model's worst case must be certified exactly, not only bounded: the family's span makes the enumeration exactly the covered variables, the evaluation law makes every visited word evaluate false, so the all false full count law fixes the count at the enumeration length and the enumeration length law fixes it at two to the v; this is the exponential certificate the comparison theorems below consume, and the record cites it as the model's exact worst case in the declared work measure.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSpanUnsatFamily, cmpUnsatFamilyEvalFalse, cmpBruteForceEvalCountAllFalse, and cmpAllWordsLength above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpBruteForceWorstCaseExceedsEveryQuadratic and cmpBruteForceWorstCaseExceedsEveryQuadraticBySize.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceEvalCountUnsatFamily (v : Nat) (hv : 1 ≤ v) :
    cmpBruteForceDeciderCount (cmpUnsatFamily v) = 2 ^ v := by
  have hspan : cmpFormulaSpan (cmpUnsatFamily v) = v :=
    cmpFormulaSpanUnsatFamily v hv
  unfold cmpBruteForceDeciderCount
  rw [hspan]
  have hfull := cmpBruteForceEvalCountAllFalse (cmpUnsatFamily v)
    (cmpAllWords v)
    (fun x _hx => cmpUnsatFamilyEvalFalse v hv (cmpWordAssignment x))
  rw [hfull, cmpAllWordsLength]

/- Section 5: the exponential comparison and the requirement verdicts (the owner's wave 2 bound). -/

-- CEP:WHAT: The square equation: the squaring of a natural number is the number times itself.
-- CEP:WHY: the comparison theorems transport inequalities through squaring, and the exponential identity below needs squares as products; the equation is one step of the power law stated once so every later proof rewrites through it without unfolding the power notation.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: Nat.pow_succ of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpSqMono.
-- CEP:SECURITY: no untrusted input.
theorem cmpSqEq (n : Nat) : n ^ 2 = n * n := by
  simp [Nat.pow_succ]

-- CEP:WHAT: The squaring monotonicity law: the square function preserves the natural order.
-- CEP:WHY: the comparison theorems bound a square by the square of a dominating term (the size to variable count bridge and the doubled successor step), and the law is the multiplication monotonicity applied twice through the square equation; stating it once keeps those proofs one line.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: Nat.mul_le_mul of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpQuadLeFourPow and cmpBruteForceExceedsQuadratic.
-- CEP:SECURITY: no untrusted input.
theorem cmpSqMono (a b : Nat) (h : a ≤ b) : a ^ 2 ≤ b ^ 2 := by
  rw [cmpSqEq, cmpSqEq]
  exact Nat.mul_le_mul h h

-- CEP:WHAT: The constant square identity: squaring a scaled term scales the square by the constant's square, for the literal constants of the comparison proofs.
-- CEP:WHY: the comparison proofs bound squares of scaled terms (four times a successor and five times a successor) and need the scaled square as the constant times the plain square; the identity is the commutativity reassociation of the four factors, closed by the ordered rewriting of the core multiplication laws.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: Nat.mul_comm and Nat.mul_left_comm of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpQuadLeFourPow and cmpBruteForceExceedsQuadratic.
-- CEP:SECURITY: no untrusted input.
theorem cmpMulMulConst (n m : Nat) :
    (n * m) * (n * m) = (n * n) * (m * m) := by
  simp [Nat.mul_comm, Nat.mul_left_comm]

-- CEP:WHAT: The quadratic under four power law: the square of k plus one is at most four to the k, for every k from one on.
-- CEP:WHY: the comparison theorem splits the exponent into quarter lengths and bounds the square of the half size by the power of the quarter size, which is exactly this law; the proof is the induction whose step doubles the bound while the square grows by the successor, with the doubled successor square compared through the two times scaling identity so no polynomial expansion is ever needed.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpSqMono and cmpMulMulConst above; Nat.pow_succ, Nat.max lemmas, and omega of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceExceedsQuadratic.
-- CEP:SECURITY: no untrusted input.
theorem cmpQuadLeFourPow (j : Nat) : (j + 2) ^ 2 ≤ 4 ^ (j + 1) := by
  induction j with
  | zero => decide
  | succ j ih =>
      have hpow : 4 ^ (j + 1 + 1) = 4 ^ (j + 1) * 4 := Nat.pow_succ 4 (j + 1)
      have hle : j + 3 ≤ 2 * (j + 2) := by omega
      have hs : (j + 3) ^ 2 ≤ (2 * (j + 2)) ^ 2 := cmpSqMono _ _ hle
      have hident : (2 * (j + 2)) ^ 2 = 4 * ((j + 2) ^ 2) := by
        rw [cmpSqEq, cmpSqEq, cmpMulMulConst]
      have hfinal : 4 ^ (j + 1) * 4 = 4 ^ (j + 1 + 1) := hpow.symm
      show (j + 3) ^ 2 ≤ 4 ^ (j + 1 + 1)
      rw [← hfinal]
      calc (j + 3) ^ 2 ≤ (2 * (j + 2)) ^ 2 := hs
        _ = 4 * ((j + 2) ^ 2) := hident
        _ ≤ 4 ^ (j + 1) * 4 := by omega

-- CEP:WHAT: The quadratic under four power law at the natural parameter: the square of k plus one is at most four to the k, for every k from one on, in the parameter form the comparison theorem consumes.
-- CEP:WHY: the comparison theorem applies the law at the quarter length k, and the j form above is the induction friendly shape; this is the one step reparameterization.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpQuadLeFourPow above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpExceedsQuadraticAt.
-- CEP:SECURITY: no untrusted input.
theorem cmpQuadLeFourPowAt (k : Nat) (hk : 1 ≤ k) : (k + 1) ^ 2 ≤ 4 ^ k := by
  obtain ⟨j, hj⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  rw [hj]
  exact cmpQuadLeFourPow j

-- CEP:WHAT: The two to the four k identity: two to the four k is the square of four to the k.
-- CEP:WHY: the comparison theorem bounds the quarter length power (four to the k squared, from the quadratic law applied twice) against the input length power (two to the four k), and the identity is the one step reassociation of the powers the core laws carry.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: Nat.pow_mul, Nat.pow_add, and Nat.two_mul of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpExceedsQuadraticAt.
-- CEP:SECURITY: no untrusted input.
theorem cmpTwoPowFourK (k : Nat) : 2 ^ (4 * k) = 4 ^ k * 4 ^ k := by
  have h1 : 2 ^ (4 * k) = (2 ^ 4) ^ k := Nat.pow_mul 2 4 k
  have h2 : (2 : Nat) ^ 4 = 16 := rfl
  have h3 : (16 : Nat) = 4 ^ 2 := rfl
  have h4 : 2 * k = k + k := Nat.two_mul k
  rw [h1, h2, h3, ← Nat.pow_mul, h4, Nat.pow_add]

-- CEP:WHAT: The two power positivity law: two to any exponent is at least one.
-- CEP:WHY: the comparison theorem drops the remainder factor of the input length (two to the remainder, at least one here) when comparing the quarter length power against the full length power, so the positivity law is the dropped factor's certificate.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: Nat.pow_succ of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpExceedsQuadraticAt.
-- CEP:SECURITY: no untrusted input.
theorem cmpTwoPowPos (n : Nat) : 1 ≤ 2 ^ n := by
  induction n with
  | zero => decide
  | succ n ih =>
      have hp : 2 ^ (n + 1) = 2 ^ n * 2 := Nat.pow_succ 2 n
      rw [hp]
      omega

-- CEP:WHAT: The core comparison at a quarter length: for every constant c, every quarter length k from sixteen c plus one on, and every remainder below four, two to the four k plus the remainder strictly exceeds c times the square of four k plus the remainder plus one.
-- CEP:WHY: this is the arithmetic heart of the model's verdict: the input length n splits as four k plus a remainder below four, the square of n plus one is at most the square of four times k plus one (the scaled square identity), which is sixteen times the square of k plus one; the constant c is dominated because k plus one squared exceeds sixteen c (the quarter length threshold), so c times the input square falls strictly below the square of k plus one squared; the quadratic under four power law bounds that square by four to the k squared, the identity makes it two to the four k, and the remainder factor is dropped by the positivity law; every step is a core lemma or an omega step over the declared atoms, so no polynomial expansion is ever written.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpSqMono, cmpMulMulConst, cmpQuadLeFourPowAt, cmpTwoPowFourK, and cmpTwoPowPos above; Nat.mul_le_mul_right, Nat.mul_lt_mul_right, and omega of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceExceedsQuadratic.
-- CEP:SECURITY: no untrusted input.
theorem cmpExceedsQuadraticAt (c k r : Nat) (hk : 16 * c + 1 ≤ k)
    (hr : r < 4) :
    c * (4 * k + r + 1) ^ 2 < 2 ^ (4 * k + r) := by
  have hle1 : 4 * k + r + 1 ≤ 4 * (k + 1) := by omega
  have hs2 : (4 * k + r + 1) ^ 2 ≤ (4 * (k + 1)) ^ 2 :=
    cmpSqMono _ _ hle1
  have hident : (4 * (k + 1)) ^ 2 = 16 * ((k + 1) * (k + 1)) := by
    rw [cmpSqEq, cmpMulMulConst]
  have hkp : 1 ≤ k + 1 := by omega
  have hXpos : 1 ≤ (k + 1) * (k + 1) := Nat.mul_le_mul hkp hkp
  have hlt5 : 16 * c < (k + 1) * (k + 1) := by
    have h6 : (16 * c + 1) * 1 ≤ (k + 1) * (k + 1) :=
      Nat.mul_le_mul (by omega : 16 * c + 1 ≤ k + 1) hkp
    omega
  have hstep4 : c * (4 * k + r + 1) ^ 2 ≤ 16 * c * ((k + 1) * (k + 1)) := by
    calc c * (4 * k + r + 1) ^ 2 ≤ c * (4 * (k + 1)) ^ 2 :=
          Nat.mul_le_mul_left c hs2
      _ = c * (16 * ((k + 1) * (k + 1))) := by rw [hident]
      _ = 16 * c * ((k + 1) * (k + 1)) := by
          rw [Nat.mul_left_comm, Nat.mul_assoc]
  have hlt6 : 16 * c * ((k + 1) * (k + 1)) <
      ((k + 1) * (k + 1)) * ((k + 1) * (k + 1)) :=
    (Nat.mul_lt_mul_right (by omega)).mpr hlt5
  have hQ : (k + 1) ^ 2 ≤ 4 ^ k := cmpQuadLeFourPowAt k (by omega)
  rw [cmpSqEq (k + 1)] at hQ
  have hstep7 : ((k + 1) * (k + 1)) * ((k + 1) * (k + 1)) ≤ 4 ^ k * 4 ^ k :=
    Nat.mul_le_mul hQ hQ
  have h8 : 4 ^ k * 4 ^ k ≤ 2 ^ (4 * k + r) := by
    rw [← cmpTwoPowFourK k, Nat.pow_add 2 (4 * k) r]
    have hmul : 2 ^ (4 * k) * 1 ≤ 2 ^ (4 * k) * 2 ^ r :=
      Nat.mul_le_mul_left _ (cmpTwoPowPos r)
    rw [Nat.mul_one] at hmul
    exact hmul
  exact Nat.lt_of_le_of_lt hstep4
    (Nat.lt_of_lt_of_le hlt6 (Nat.le_trans hstep7 h8))

-- CEP:WHAT: The eventual domination law: for every constant c there is a length threshold n0 such that c times the square of n plus one is strictly below two to the n for every length from the threshold on.
-- CEP:WHY: this is the exact negation shape the requirement verdict needs: a quadratic bound with constant c cannot hold against the exponential beyond the threshold, and the theorem is the honest statement that two to the n eventually dominates every constant times (n plus one) squared; the proof splits the length into quarter and remainder and applies the core comparison at the quarter length, with the threshold sixty four c plus seven keeping the quarter length above sixteen c plus one.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpExceedsQuadraticAt above; omega's division and remainder reasoning over numeral moduli.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpBruteForceWorstCaseExceedsEveryQuadratic and cmpBruteForceWorstCaseExceedsEveryQuadraticBySize.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceExceedsQuadratic (c : Nat) :
    ∃ n0 : Nat, ∀ n : Nat, n0 ≤ n → c * (n + 1) ^ 2 < 2 ^ n := by
  refine ⟨64 * c + 7, fun n _hn => ?_⟩
  have hr : n % 4 < 4 := by omega
  have hmain := cmpExceedsQuadraticAt c (n / 4) (n % 4) (by omega) hr
  have hkey : 4 * (n / 4) + n % 4 = n := by omega
  rw [hkey] at hmain
  exact hmain

-- CEP:WHAT: The conjunction range size law: the range over j plus one variables has exactly twice j plus one plus one constructors.
-- CEP:WHY: the unsat family's size law needs the range's exact size, and the count is the structural induction: one and constructor and one var constructor per variable plus the one constant.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSize as defined above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpFormulaSizeUnsatFamily.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSizeConjRange (j lo : Nat) :
    cmpFormulaSize (cmpConjRange lo (j + 1)) = 2 * (j + 1) + 1 := by
  induction j generalizing lo with
  | zero => rfl
  | succ j ih =>
      show cmpFormulaSize (CmpFormula.and (CmpFormula.var lo)
          (cmpConjRange (lo + 1) (j + 1))) = 2 * (j + 1 + 1) + 1
      rw [cmpFormulaSizeAnd, cmpFormulaSizeVar, ih (lo + 1)]
      omega

-- CEP:WHAT: The unsat family size law: the family at parameter v has exactly twice v plus four constructors.
-- CEP:WHY: the size scoped verdict needs the family's exact size so the threshold over the size can be read back to the parameter; the count is the range's size plus the conjoining and, the negation, and the first variable.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpFormulaSizeConjRange above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceWorstCaseExceedsEveryQuadraticBySize.
-- CEP:SECURITY: no untrusted input.
theorem cmpFormulaSizeUnsatFamily (v : Nat) :
    cmpFormulaSize (cmpUnsatFamily v) = 2 * v + 4 := by
  cases v with
  | zero => rfl
  | succ j =>
      show cmpFormulaSize (CmpFormula.and (cmpConjRange 0 (j + 1))
          (CmpFormula.neg (CmpFormula.var 0))) = 2 * (j + 1) + 4
      rw [cmpFormulaSizeAnd, cmpFormulaSizeNeg, cmpFormulaSizeVar,
        cmpFormulaSizeConjRange j 0]
      omega

-- CEP:WHAT: The size scoped domination law: for every constant c there is a size threshold s0 such that c times the square of the unsat family's size plus one is strictly below two to the parameter, for every parameter from one on whose family size reaches the threshold.
-- CEP:WHY: the owner's requirement bounds the input length, and the module's honest size proxy is the constructor count; the family's size is twice the parameter plus four, so the size plus one square is at most twenty five times the parameter's square (the scaled square identity at five), and the eventual domination law at the inflated constant twenty five c carries the comparison; the threshold is read back through the exact size law, so the statement is the eventual domination shape in the size measure the campaign can honestly state before the encoding layer lands.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpBruteForceExceedsQuadratic, cmpSqMono, cmpMulMulConst, and cmpSqEq above; the family's exact size law.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpBruteForceWorstCaseExceedsEveryQuadraticBySize.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceExceedsQuadraticBySize (c : Nat) :
    ∃ s0 : Nat, ∀ v : Nat, 1 ≤ v → s0 ≤ 2 * v + 4 →
      c * (2 * v + 5) ^ 2 < 2 ^ v := by
  obtain ⟨n0, hn0⟩ := cmpBruteForceExceedsQuadratic (25 * c)
  refine ⟨2 * n0 + 4, fun v _hv hs => ?_⟩
  have hbound : (2 * v + 5) ^ 2 ≤ (5 * (v + 1)) ^ 2 :=
    cmpSqMono _ _ (by omega)
  have hident : (5 * (v + 1)) ^ 2 = 25 * ((v + 1) * (v + 1)) := by
    rw [cmpSqEq, cmpMulMulConst]
  have h25 : 25 * c * ((v + 1) * (v + 1)) < 2 ^ v := by
    have hmain := hn0 v (by omega)
    rw [cmpSqEq (v + 1)] at hmain
    exact hmain
  calc c * (2 * v + 5) ^ 2 ≤ c * (5 * (v + 1)) ^ 2 :=
        Nat.mul_le_mul_left c hbound
    _ = 25 * c * ((v + 1) * (v + 1)) := by
        rw [hident, Nat.mul_left_comm, Nat.mul_assoc]
    _ < 2 ^ v := h25

-- CEP:WHAT: The variable count verdict: for every constant c there is a parameter from one on at which the brute force decider's exact evaluation count on the unsat family strictly exceeds c times the square of the parameter plus one, so the model's worst case exceeds every quadratic bound in the variable count reading of the declared work measure.
-- CEP:WHY: the campaign owner's wave 2 requirement demands a worst case of O(N^2), and the campaign must be able to cite the brute force model's failure kernel checkedly: the exact worst case count is two to the parameter, and the eventual domination law provides the parameter at which that exponential strictly exceeds the quadratic bound at any constant; the record reads this together with the best case law (the model meets the O(1) best case shape) and states the honest verdict: the model fails the requirement's worst case bound, and the campaign's algorithm search must go beyond brute force.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpBruteForceExceedsQuadratic and cmpBruteForceEvalCountUnsatFamily above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceWorstCaseExceedsEveryQuadratic (c : Nat) :
    ∃ v : Nat, 1 ≤ v ∧ c * (v + 1) ^ 2 <
      cmpBruteForceDeciderCount (cmpUnsatFamily v) := by
  obtain ⟨n0, hn0⟩ := cmpBruteForceExceedsQuadratic c
  refine ⟨n0 + 1, by omega, ?_⟩
  rw [cmpBruteForceEvalCountUnsatFamily _ (by omega)]
  exact hn0 _ (by omega)

-- CEP:WHAT: The size scoped verdict: for every constant c there is a parameter from one on at which the brute force decider's exact evaluation count on the unsat family strictly exceeds c times the square of the family's formula size plus one, so the model's worst case exceeds every quadratic bound in the formula size reading of the declared work measure.
-- CEP:WHY: the owner's requirement is stated over the input length, and the campaign's word level formula encoding is not yet built, so the module states the verdict in the two honest readings available: the variable count verdict above and this size scoped verdict, whose threshold rides the exact family size law and the size scoped domination law; the record cites both, never this one alone, and keeps the input length reading of the requirement guarded by the open encoding obligation exactly as before.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpBruteForceExceedsQuadraticBySize, cmpFormulaSizeUnsatFamily, and cmpBruteForceEvalCountUnsatFamily above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpBruteForceWorstCaseExceedsEveryQuadraticBySize (c : Nat) :
    ∃ v : Nat, 1 ≤ v ∧
      c * (cmpFormulaSize (cmpUnsatFamily v) + 1) ^ 2 <
        cmpBruteForceDeciderCount (cmpUnsatFamily v) := by
  obtain ⟨s0, hs0⟩ := cmpBruteForceExceedsQuadraticBySize c
  refine ⟨s0 + 1, by omega, ?_⟩
  rw [cmpFormulaSizeUnsatFamily, cmpBruteForceEvalCountUnsatFamily _
    (by omega)]
  exact hs0 _ (by omega) (by omega)

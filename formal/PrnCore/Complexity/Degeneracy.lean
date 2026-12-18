/- CEP:FILE: formal/PrnCore/Complexity/Degeneracy.lean
CEP:WHAT: The input-conformance finding of the P versus NP campaign (wave 5): the right zero extension closure of the committed machine semantics made kernel checked (the tape extension relation, its preservation by the tape step and the action application, the deterministic and nondeterministic step transports, the fueled verdict and acceptance equalities at equal fuels, the initial configuration law, the helper laws of the transport (the any fold congruence cmpListAnyMapCongr over one branch list mapped two ways, the fuel step domination cmpFuelRightStep, the append arithmetic cmpWordAppendFalseReplicate, and the replicate law cmpTapesReplicateRightExtends), and the class level theorems: every language of the explicit classes cmpInEP and cmpInENP and of the function record classes cmpInP and cmpInNP is closed under right zero extension in the one directional sense), and the refutation that closes the recorded verifier to machine direction over these classes: the empty word language (fun x => x = cmpWordEmpty) has an explicit verifier (the one symbol reading machine whose acceptance is exactly the empty first component, because the pair encoding of the empty word starts with the true separator while every nonempty first component starts with a false block start) while it is in no cmpInENP witness at any constants (the nondeterministic initial configuration on the empty word is the initial configuration on the word [false] by the definitional equality of the two initial tapes, so the fuel monotonicity forces the two memberships to agree and the language separates them), so the recorded obligation's forward direction is false as stated, and the corollary cmpVerifierImpliesENPRefuted records that with the two witness theorems cited by name.
CEP:WHY: the wave 5 design work, before writing any construction, examined what the committed model admits for the recorded verifier equivalence obligation, exactly the discipline of the wave 4 finding: the wave 4 record argued that with the blank symbol false no machine run can distinguish a word from its right extension by falses (the honest bound on the wave 4 exploit), and this module makes that argument a kernel checked theorem at the class level for all four classes the campaign carries, because the wave 5 constructions (the verifier to machine direction demands the machine write the pair encoding of the input and the witness, and the pair encoding contains the input, whose end is exactly what no machine can detect) must consume the closed shape of the classes as a theorem, never as prose. The module's class level theorems are one directional closures (L x implies L of the word followed by blanks), and the record keeps them distinct from the wave 4 record's invariance prose: the biconditional reading is kernel checked only at the configuration level (the equal fuel equalities of this module), and at the class level it fails for the two nondeterministic classes (a fuel wasting machine accepts exactly on the long words, so the length threshold language is in cmpInENP without the biconditional), which is why the class level theorems are named as closures and never as invariants. The refutation then exhibits the consequence concretely: the verifier class reads the input through the pair encoding, whose true separator marks the first component's end, so the verifier sees a boundary the machine semantics cannot represent, and the empty word language is the smallest witness of the mismatch: its verifier is a two entry table reading one symbol, its non membership is one definitional equality plus the fuel monotonicity, and the campaign records the pair as the kernel checked reason the recorded obligation cannot stand over these classes. The module makes no P versus NP claim in either direction and no claim about the reverse direction of the equivalence (the machine to verifier direction): the reverse direction remains open mathematics, and the repair of the refuted forward direction is the marked placement classes of Marked.lean, whose record cites this module's theorems as the justification.
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: Every theorem is a full proof; a failing check here is a build failure. The extension relation and the closure theorems are stated for both machine models and both class families exactly because the finding's record must cover every class the campaign currently carries; no theorem here claims any resolution of the campaign question, and none may (that is the plan.md section 7.9 standard's exclusive right); the one class membership the module proves is the finding's explicit witness cmpEmptyWordHasVerifier (the verifier class membership of the empty word language), which is the refutation's own subject and never a resolution claim.
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); imports PrnCore.Complexity.Time (the function record classes and their machines), PrnCore.Complexity.NTIME (the nondeterministic acceptance monotonicity), PrnCore.Complexity.Encoding (the pair encoding and its separator convention), and PrnCore.Complexity.Verifier (the verifier class over the explicit machines, and through it the explicit classes and the whole machine semantics). The extension relation quantifies the appended blank count existentially because the bisimulation consumes it per step (the head crossing the right boundary of the shorter run decrements the count by one), the fuel equalities are stated at equal fuels on purpose (the class level theorems then compose them with the fuel monotonicity laws, and that composition is the honest place where the input length difference enters), and the empty word witness machine uses the constants c equal one and k equal zero for the running time bound and c' equal one and k' equal zero for the witness length bound, so its acceptance is read at fuel exactly one.
CEP:COST: compile-time only.
CEP:EVIDENCE: lake env lean PrnCore/Complexity/Degeneracy.lean in CI; zero unproven obligations.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore/Complexity/Degeneracy.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the proofs inherit only Lean's own logical foundation (propext, Classical.choice, Quot.sound) through core lemmas, and no proof bridge constant is used.
CEP:FV-REFINEMENT: none; the Lean development is the artifact itself, with no extracted or hand written executable counterpart to refine.
-/

import PrnCore.Complexity.Time
import PrnCore.Complexity.NTIME
import PrnCore.Complexity.Encoding
import PrnCore.Complexity.Verifier

/- Section 1: the right extension relation of the tapes and configurations (the bisimulation's invariant). -/

-- CEP:WHAT: The tape right extension relation: the tape u right extends the tape t when the two left regions are equal, the two head symbols are equal, and u's right region is t's right region followed by finitely many blank symbols.
-- CEP:WHY: this is the invariant of the wave 4 honest bound made a first class relation: with the blank symbol false, a run that never reads past the right end of the shorter tape cannot see any difference between the two tapes, and the three components are exactly what one tape step reads and writes (the left region and the head through the transition, the right region through the move); the appended blank count is existentially quantified because the head crossing the shorter right boundary consumes one appended blank per crossing, so the count changes along the run, and the relation's per step preservation (the theorem below) keeps it nonnegative without any global bookkeeping.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a relation.
-- CEP:ASSUMES: the three list tape of Machine.lean with the blank symbol false of Word.lean; cmpWordOfLength as the all blank word of Word.lean.
-- CEP:COST: linear in the tape length to check.
-- CEP:EVIDENCE: theorem cmpTapeStepRightExtends.
-- CEP:SECURITY: no untrusted input.
def cmpTapeRightExtends (u t : CmpTape) : Prop :=
  u.left = t.left ∧ u.head = t.head ∧
    ∃ k : Nat, u.right = cmpWordAppend t.right (cmpWordOfLength k)

-- CEP:WHAT: The tape list right extension relation: the pointwise lifting of the tape relation to two tape lists of the same shape.
-- CEP:WHY: the configuration carries a list of tapes and the bisimulation is tape by tape; the inductive form (never a positional index) is the campaign's established shape for list relations over the machine semantics, and the catch all case makes the relation false whenever the two lists have different shapes, which is what keeps the equal length and equal heads facts provable by structural induction.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a relation.
-- CEP:ASSUMES: cmpTapeRightExtends above.
-- CEP:COST: linear in the tape count to check.
-- CEP:EVIDENCE: theorems cmpTapesRightExtendsLength and cmpTapesRightExtendsHeads.
-- CEP:SECURITY: no untrusted input.
def cmpTapesRightExtends : List CmpTape → List CmpTape → Prop
  | [], [] => True
  | u :: us, t :: ts => cmpTapeRightExtends u t ∧ cmpTapesRightExtends us ts
  | _, _ => False

-- CEP:WHAT: The configuration right extension relation: the two control states are equal and the two tape lists are pointwise right extended.
-- CEP:WHY: the deterministic and nondeterministic steps both read the state and the head symbols and write the tapes, so the bisimulation's configuration invariant is exactly the state equality plus the tape list relation; naming it once lets every transport law below state one invariant.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a relation.
-- CEP:ASSUMES: cmpTapesRightExtends above.
-- CEP:COST: linear in the tape count to check.
-- CEP:EVIDENCE: theorems cmpStepRightExtendsSome, cmpStepRightExtendsNone, and cmpNStepRightExtendsCorrespond.
-- CEP:SECURITY: no untrusted input.
def cmpConfigRightExtends (u t : CmpConfig) : Prop :=
  u.state = t.state ∧ cmpTapesRightExtends u.tapes t.tapes

/- Section 2: the structural preservation laws of the relation. -/

-- CEP:WHAT: The length law of the tape list relation: two right extended tape lists have equal lengths.
-- CEP:WHY: the step functions' length guards compare the action length against the tape count, so the bisimulation must know the two configurations' tape counts agree before it can transport the guard decisions; the structural induction is the catch all case's False discharged by the relation's own shape.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpTapesRightExtends as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpStepRightExtendsSome and cmpNStepRightExtendsCorrespond.
-- CEP:SECURITY: no untrusted input.
theorem cmpTapesRightExtendsLength : ∀ (us ts : List CmpTape),
    cmpTapesRightExtends us ts → us.length = ts.length := by
  intro us
  induction us with
  | nil =>
      intro ts h
      cases ts with
      | nil => rfl
      | cons t ts => exact h.elim
  | cons u us ih =>
      intro ts h
      cases ts with
      | nil => exact h.elim
      | cons t ts =>
          obtain ⟨_, hrest⟩ := h
          simp only [List.length_cons]
          exact congrArg _ (ih ts hrest)

-- CEP:WHAT: The head symbols law of the tape list relation: two right extended tape lists have equal head symbol lists.
-- CEP:WHY: the transition functions receive the head symbol list, so the bisimulation must transport the transition lookup from one configuration to the other; the equal heads make the two lookups the same lookup, which is the entire reason the branch lists of the nondeterministic step correspond.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpTapesRightExtends as defined; List.map congruence of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpNStepRightExtendsCorrespond.
-- CEP:SECURITY: no untrusted input.
theorem cmpTapesRightExtendsHeads : ∀ (us ts : List CmpTape),
    cmpTapesRightExtends us ts →
    us.map (fun x => x.head) = ts.map (fun x => x.head) := by
  intro us
  induction us with
  | nil =>
      intro ts h
      cases ts with
      | nil => rfl
      | cons t ts => exact h.elim
  | cons u us ih =>
      intro ts h
      cases ts with
      | nil => exact h.elim
      | cons t ts =>
          obtain ⟨hu, hrest⟩ := h
          simp only [List.map_cons]
          rw [hu.2.1]
          exact congrArg _ (ih ts hrest)

-- CEP:WHAT: The tape step preservation law: the write and move step of one tape preserves the right extension relation.
-- CEP:WHY: this is the bisimulation's one step content: the write sets both heads to the written symbol, the stay and the left move keep the right regions in the relation with the same appended blank count (the left region is shared, so the left boundary behavior is shared and the fresh blank it exposes on both sides is the same fresh blank), and the right move is the only case that consumes the relation's slack: at a present right cell both regions step in place with the same count, and at the shorter tape's right boundary the extended tape's next cell is one of the appended blanks, so the extended run sees a fresh blank exactly as the shorter run's boundary move creates one, and the appended count drops by one (and when the appended count is already zero both tapes are at their own right boundaries, both moves expose the same fresh blank, and the count stays zero, the case the proof's zero branch settles); the proof is the direction case analysis through the tape step laws of Run.lean, each boundary subcase closed by the relation's own components and never by a side calculation.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if any move ever lets the extended tape expose a nonblank beyond the shorter tape's right boundary, which is the point: the blank is false and the appended symbols are the blanks, so no step can.
-- CEP:ASSUMES: cmpTapeStepLeftEmpty, cmpTapeStepLeftNonempty, cmpTapeStepRightEmpty, and cmpTapeStepRightNonempty of Run.lean; cmpWordAppend and cmpWordOfLength of Word.lean; List.replicate_succ and List.cons_append of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpApplyActsRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpTapeStepRightExtends (w : CmpSymm) (d : CmpDir) (u t : CmpTape)
    (h : cmpTapeRightExtends u t) :
    cmpTapeRightExtends (cmpTapeStep w d u) (cmpTapeStep w d t) := by
  obtain ⟨hleft, hhead, k, hright⟩ := h
  cases d with
  | stay => exact ⟨hleft, rfl, k, hright⟩
  | left =>
      cases ht : t.left with
      | nil =>
          rw [ht] at hleft
          rw [cmpTapeStepLeftEmpty w t ht, cmpTapeStepLeftEmpty w u hleft]
          exact ⟨rfl, rfl, k, by
            show w :: u.right = w :: cmpWordAppend t.right (cmpWordOfLength k)
            rw [hright]⟩
      | cons a rest =>
          rw [ht] at hleft
          rw [cmpTapeStepLeftNonempty w a rest t ht,
              cmpTapeStepLeftNonempty w a rest u hleft]
          exact ⟨rfl, rfl, k, by
            show w :: u.right = w :: cmpWordAppend t.right (cmpWordOfLength k)
            rw [hright]⟩
  | right =>
      cases ht : t.right with
      | nil =>
          rw [ht] at hright
          cases k with
          | zero =>
              have hur : u.right = [] := by rw [hright]; rfl
              rw [cmpTapeStepRightEmpty w t ht, cmpTapeStepRightEmpty w u hur]
              exact ⟨by rw [hleft], rfl, 0, rfl⟩
          | succ m =>
              have hur : u.right = false :: cmpWordOfLength m := by rw [hright]; rfl
              rw [cmpTapeStepRightNonempty w false (cmpWordOfLength m) u hur,
                  cmpTapeStepRightEmpty w t ht]
              exact ⟨by rw [hleft], rfl, m, rfl⟩
      | cons a rest =>
          rw [ht] at hright
          have hur : u.right = a :: cmpWordAppend rest (cmpWordOfLength k) := by
            rw [hright]; rfl
          rw [cmpTapeStepRightNonempty w a rest t ht,
              cmpTapeStepRightNonempty w a (cmpWordAppend rest (cmpWordOfLength k)) u hur]
          exact ⟨by rw [hleft], rfl, k, rfl⟩

-- CEP:WHAT: The action application preservation law: applying the same action list to two right extended tape lists of the action length preserves the relation.
-- CEP:WHY: the step functions apply the per tape actions to the whole tape list, so the bisimulation must lift the single tape preservation to the lists; the equal length hypotheses are the step functions' own guards (the deterministic guard and the nondeterministic filter), and the structural pairing induction mirrors cmpApplyActsLength of Run.lean with the relation in place of the length.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpApplyActs of Machine.lean pairs the two lists by position; cmpTapeStepRightExtends above; the length mismatch corners are excluded by the hypotheses exactly as the step guards exclude them.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpStepRightExtendsSome and cmpNStepRightExtendsCorrespond.
-- CEP:SECURITY: no untrusted input.
theorem cmpApplyActsRightExtends (acts : List (CmpSymm × CmpDir))
    (us ts : List CmpTape)
    (hus : us.length = acts.length) (hts : ts.length = acts.length)
    (h : cmpTapesRightExtends us ts) :
    cmpTapesRightExtends (cmpApplyActs acts us) (cmpApplyActs acts ts) := by
  induction acts generalizing us ts with
  | nil =>
      cases us with
      | nil =>
          cases ts with
          | nil => exact True.intro
          | cons t ts => exact h.elim
      | cons u us => exact absurd hus (by simp)
  | cons a acts ih =>
      obtain ⟨w, d⟩ := a
      cases us with
      | nil =>
          cases ts with
          | nil => exact absurd hus (by simp)
          | cons t ts => exact h.elim
      | cons u us =>
          cases ts with
          | nil => exact h.elim
          | cons t ts =>
              obtain ⟨hu, hrest⟩ := h
              simp only [cmpApplyActs]
              refine ⟨cmpTapeStepRightExtends w d u t hu,
                ih us ts ?_ ?_ hrest⟩
              · simp only [List.length_cons] at hus
                omega
              · simp only [List.length_cons] at hts
                omega

-- CEP:WHAT: The deterministic step transport, stepping case: whenever the base configuration steps to a successor, the right extended configuration steps too, to a right extended successor.
-- CEP:WHY: the deterministic fueled verdict is defined by the step recursion, so the verdict equality below needs the stepping half of the transport; the two guards of cmpStep decide identically on the two configurations (the states are equal and the tape counts are equal by the relation), and the transition lookup is identical because the head symbols are equal, so the two steps are the same action application to related tape lists.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpStep of Machine.lean with its halted guard and length guard; cmpTapesRightExtendsLength, cmpTapesRightExtendsHeads, and cmpApplyActsRightExtends of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpDetVerdictRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpStepRightExtendsSome (m : CmpMachine) (u t t' : CmpConfig)
    (h : cmpConfigRightExtends u t) (ht : cmpStep m t = some t') :
    ∃ u', cmpStep m u = some u' ∧ cmpConfigRightExtends u' t' := by
  obtain ⟨hstate, htapes⟩ := h
  have hlen : u.tapes.length = t.tapes.length :=
    cmpTapesRightExtendsLength u.tapes t.tapes htapes
  have hheads : u.tapes.map (fun x => x.head) = t.tapes.map (fun x => x.head) :=
    cmpTapesRightExtendsHeads u.tapes t.tapes htapes
  simp only [cmpStep] at ht ⊢
  rw [hstate, hheads, hlen]
  by_cases hguard : t.state = m.acceptState ∨ t.state = m.rejectState
  · rw [ite_eq_left hguard] at ht
    exact absurd ht (by simp)
  · rw [ite_eq_right hguard] at ht ⊢
    split at ht
    · next hlen2 =>
        rw [ite_eq_left hlen2]
        have ht' : { state := (m.trans t.state (t.tapes.map (fun x => x.head))).fst,
                     tapes := cmpApplyActs (m.trans t.state (t.tapes.map (fun x => x.head))).snd t.tapes } = t' :=
          Option.some.inj ht
        rw [← ht']
        refine ⟨_, rfl, ⟨rfl, cmpApplyActsRightExtends
          (m.trans t.state (t.tapes.map (fun x => x.head))).snd
          u.tapes t.tapes (by rw [hlen]; exact hlen2.symm) hlen2.symm htapes⟩⟩
    · exact absurd ht (by simp)

-- CEP:WHAT: The deterministic step transport, halting case: whenever the base configuration has no step, the right extended configuration has no step either.
-- CEP:WHY: the verdict equality's none half: the two guards decide identically (the states and the tape counts are equal), so whichever guard halted the base run halts the extended run, and the proof never distinguishes which guard it was.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpStep of Machine.lean; the same relation facts as the stepping case.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpDetVerdictRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpStepRightExtendsNone (m : CmpMachine) (u t : CmpConfig)
    (h : cmpConfigRightExtends u t) (ht : cmpStep m t = none) :
    cmpStep m u = none := by
  obtain ⟨hstate, htapes⟩ := h
  have hlen : u.tapes.length = t.tapes.length :=
    cmpTapesRightExtendsLength u.tapes t.tapes htapes
  have hheads : u.tapes.map (fun x => x.head) = t.tapes.map (fun x => x.head) :=
    cmpTapesRightExtendsHeads u.tapes t.tapes htapes
  simp only [cmpStep] at ht ⊢
  rw [hstate, hheads, hlen]
  by_cases hguard : t.state = m.acceptState ∨ t.state = m.rejectState
  · rw [ite_eq_left hguard]
  · rw [ite_eq_right hguard] at ht ⊢
    split at ht
    · exact absurd ht (by simp)
    · next hlen2 => rw [ite_eq_right hlen2]

/- Section 3: the fuel transports (the verdict and acceptance equalities at equal fuels). -/

-- CEP:WHAT: The any fold congruence over one branch list: two configuration making functions that give the any fold predicate equal values on every branch give the two mapped branch lists equal any folds.
-- CEP:WHY: the nondeterministic acceptance equality needs the two mapped branch lists (the same branch data applied to the two tape lists) to fold the same way, and the pointwise hypothesis is exactly the induction hypothesis of the fuel transport applied per branch; the structural induction is the campaign's established any fold shape (the member congruence helper of Explicit.lean), restated over two maps because the branch lists here are the same list mapped two ways.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.any_cons, List.mem_cons_self, and List.mem_cons_of_mem of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpNAcceptsFromRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpListAnyMapCongr {α : Type} (brs : List α) (fu ft : α → CmpConfig)
    (p : CmpConfig → Bool) (h : ∀ b ∈ brs, p (fu b) = p (ft b)) :
    (brs.map fu).any p = (brs.map ft).any p := by
  induction brs with
  | nil => rfl
  | cons b rest ih =>
      simp only [List.map_cons, List.any_cons]
      rw [h b (by simp), ih (fun x hx => h x (by simp [hx]))]

-- CEP:WHAT: The nondeterministic step correspondence: from a right extended configuration pair, the two step lists are the maps of one shared branch data list over the two tape lists, and every shared branch's action list has the shared length.
-- CEP:WHY: the acceptance equality below must relate the two branch searches, and the honest relation is the shared branch data: the two halted guards decide identically (the states are equal), the two transition lookups are identical (the head symbols are equal), and the two length filters keep the same branches (the tape counts are equal), so the only difference between the two step lists is which tape list the actions apply to, and the per branch length facts are the filter's own decisions carried in the package for the per branch induction.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpNStep of Machine.lean; the relation facts of this module; decide_eq_true_eq of Lean 4 core for reading the filter's decisions; List.map_nil of Lean 4 core for the halted branch lists.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpNAcceptsFromRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpNStepRightExtendsCorrespond (m : CmpNMachine) (u t : CmpConfig)
    (h : cmpConfigRightExtends u t) :
    ∃ brs : List (Nat × List (CmpSymm × CmpDir)),
      (∀ b ∈ brs, b.2.length = u.tapes.length ∧ b.2.length = t.tapes.length) ∧
      cmpNStep m u = brs.map (fun b => { state := b.1, tapes := cmpApplyActs b.2 u.tapes }) ∧
      cmpNStep m t = brs.map (fun b => { state := b.1, tapes := cmpApplyActs b.2 t.tapes }) := by
  obtain ⟨hstate, htapes⟩ := h
  have hlen : u.tapes.length = t.tapes.length :=
    cmpTapesRightExtendsLength u.tapes t.tapes htapes
  have hheads : u.tapes.map (fun x => x.head) = t.tapes.map (fun x => x.head) :=
    cmpTapesRightExtendsHeads u.tapes t.tapes htapes
  simp only [cmpNStep]
  rw [hstate, hheads, hlen]
  by_cases hguard : t.state = m.acceptState ∨ t.state = m.rejectState
  · refine ⟨[], ?_, by rw [ite_eq_left hguard, List.map_nil],
      by rw [ite_eq_left hguard, List.map_nil]⟩
    intro b hb
    exact absurd hb (by simp)
  · refine ⟨(m.trans t.state (t.tapes.map (fun x => x.head))).filter
      (fun b => b.2.length = t.tapes.length), ?_,
      by rw [ite_eq_right hguard], by rw [ite_eq_right hguard]⟩
    intro b hb
    have hmem := (List.mem_filter.mp hb).2
    simp only [decide_eq_true_eq] at hmem
    exact ⟨hmem, hmem⟩

-- CEP:WHAT: The nondeterministic acceptance equality: from a right extended configuration pair, the two fueled existential acceptances are equal at every fuel.
-- CEP:WHY: this is the bisimulation's nondeterministic half: the two halted guards decide identically at the accept and reject states, and in the stepping case the shared branch correspondence reduces the two any folds to the per branch induction hypothesis through the any fold congruence, so existential acceptance over the valid branches cannot separate the two runs at any fuel; the induction is on the fuel with the configurations generalized, exactly the shape of the committed monotonicity proofs.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpNAcceptsFrom of Verdict.lean; cmpNStepRightExtendsCorrespond, cmpListAnyMapCongr, and cmpApplyActsRightExtends of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpInENPRightStep and cmpInNPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpNAcceptsFromRightExtends (m : CmpNMachine) (u t : CmpConfig)
    (h : cmpConfigRightExtends u t) : ∀ f : Nat,
    cmpNAcceptsFrom m f u = cmpNAcceptsFrom m f t := by
  intro f
  induction f generalizing u t with
  | zero =>
      simp only [cmpNAcceptsFrom]
      rw [h.1]
  | succ f ih =>
      simp only [cmpNAcceptsFrom]
      rw [h.1]
      by_cases hacc : t.state = m.acceptState
      · simp only [ite_eq_left hacc]
      · simp only [ite_eq_right hacc]
        by_cases hrej : t.state = m.rejectState
        · simp only [ite_eq_left hrej]
        · simp only [ite_eq_right hrej]
          obtain ⟨brs, hbrlens, hu, ht⟩ := cmpNStepRightExtendsCorrespond m u t h
          rw [hu, ht]
          refine cmpListAnyMapCongr brs _ _ (cmpNAcceptsFrom m f) ?_
          intro b hb
          have hbl := hbrlens b hb
          exact ih { state := b.1, tapes := cmpApplyActs b.2 u.tapes }
            { state := b.1, tapes := cmpApplyActs b.2 t.tapes }
            ⟨rfl, cmpApplyActsRightExtends b.2 u.tapes t.tapes
              (by rw [hbl.1]) (by rw [hbl.2]) h.2⟩

-- CEP:WHAT: The deterministic verdict equality: from a right extended configuration pair, the two fueled verdicts are equal at every fuel.
-- CEP:WHY: the deterministic half of the bisimulation: the halted guards decide identically, the stepping case consumes the two step transports, and the none case keeps both verdicts absent, so the verdict read at any fuel cannot separate the two runs; the induction shape mirrors cmpDetVerdictMono of Verdict.lean with the step transports in place of the monotonicity step.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpDetVerdict of Verdict.lean; cmpStepRightExtendsSome and cmpStepRightExtendsNone of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpInEPRightStep and cmpInPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpDetVerdictRightExtends (m : CmpMachine) (u t : CmpConfig)
    (h : cmpConfigRightExtends u t) : ∀ f : Nat,
    cmpDetVerdict m f u = cmpDetVerdict m f t := by
  intro f
  induction f generalizing u t with
  | zero =>
      simp only [cmpDetVerdict]
      rw [h.1]
  | succ f ih =>
      simp only [cmpDetVerdict]
      rw [h.1]
      by_cases hacc : t.state = m.acceptState
      · simp only [ite_eq_left hacc]
      · simp only [ite_eq_right hacc]
        by_cases hrej : t.state = m.rejectState
        · simp only [ite_eq_left hrej]
        · simp only [ite_eq_right hrej]
          cases ht : cmpStep m t with
          | none =>
              rw [cmpStepRightExtendsNone m u t h ht]
          | some t' =>
              obtain ⟨u', hu', hrel⟩ := cmpStepRightExtendsSome m u t t' h ht
              rw [hu']
              exact ih u' t' hrel

/- Section 4: the initial configuration law (the relation holds at the initial configurations). -/

-- CEP:WHAT: The initial tape law: the initial tape of the word followed by finitely many blanks right extends the initial tape of the word.
-- CEP:WHY: the bisimulation must start at the two initial configurations, and the initial placement puts the word's first symbol under the head with the rest to the right, so the extended word's initial tape is exactly the base tape with the appended blanks beyond the word's end; the empty word corner is where the relation's existentially quantified count is consumed (the extended run's first read is one of the appended blanks, so the count drops to the remainder) and the nonempty case keeps the count unchanged.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInitialTape of Machine.lean with its empty and nonempty placement; cmpBlankTape of Machine.lean; cmpWordOfLength of Word.lean; List.replicate_succ of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpInitialConfigRightExtends and cmpNInitialConfigRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpInitialTapeRightExtends (x : CmpWord) (k : Nat) :
    cmpTapeRightExtends (cmpInitialTape (cmpWordAppend x (cmpWordOfLength k)))
      (cmpInitialTape x) := by
  cases x with
  | nil =>
      cases k with
      | zero =>
          refine ⟨rfl, rfl, 0, ?_⟩
          show cmpBlankTape.right = cmpWordAppend cmpBlankTape.right (cmpWordOfLength 0)
          rfl
      | succ m =>
          refine ⟨rfl, rfl, m, ?_⟩
          show cmpWordOfLength m = cmpWordAppend cmpBlankTape.right (cmpWordOfLength m)
          rfl
  | cons b rest =>
      refine ⟨rfl, rfl, k, ?_⟩
      show cmpWordAppend rest (cmpWordOfLength k) =
        cmpWordAppend rest (cmpWordOfLength k)
      rfl

-- CEP:WHAT: The replicated blank tapes law: two identical replicated tape lists are pointwise right extended.
-- CEP:WHY: the initial configurations place one blank tape per remaining slot on both runs, so the tape list relation's tail is between two identical replicates; the per tape witness is the zero appended count on the equal right regions (the right identity of the append), and the induction is over the replicate length.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.replicate of Lean 4 core; cmpTapeRightExtends above; cmpWordAppendEmptyRight of Word.lean.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpInitialConfigRightExtends and cmpNInitialConfigRightExtends.
-- CEP:SECURITY: no untrusted input.
theorem cmpTapesReplicateRightExtends (n : Nat) (t : CmpTape) :
    cmpTapesRightExtends (List.replicate n t) (List.replicate n t) := by
  induction n with
  | zero => exact True.intro
  | succ n ih =>
      show cmpTapeRightExtends t t ∧ cmpTapesRightExtends (List.replicate n t) (List.replicate n t)
      exact ⟨⟨rfl, rfl, 0, (cmpWordAppendEmptyRight t.right).symm⟩, ih⟩

-- CEP:WHAT: The deterministic initial configuration law: the initial configuration on the word followed by finitely many blanks right extends the initial configuration on the word, for every deterministic machine.
-- CEP:WHY: the closure theorem below starts the bisimulation at the initial configurations, and this law is the start: the two states are the machine's start state on both sides and the two tape lists are the extended and base input tapes followed by identical blank replicates; the law is stated for every machine record because both class families (the function record and the explicit wrapper) quantify over machines.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInitialConfig of Machine.lean; cmpInitialTapeRightExtends and cmpTapesReplicateRightExtends of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpInEPRightStep and cmpInPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpInitialConfigRightExtends (m : CmpMachine) (x : CmpWord) (k : Nat) :
    cmpConfigRightExtends (cmpInitialConfig m (cmpWordAppend x (cmpWordOfLength k)))
      (cmpInitialConfig m x) := by
  refine ⟨rfl, ?_⟩
  show cmpTapesRightExtends
    (cmpInitialTape (cmpWordAppend x (cmpWordOfLength k)) ::
      List.replicate (m.tapeCount - 1) cmpBlankTape)
    (cmpInitialTape x :: List.replicate (m.tapeCount - 1) cmpBlankTape)
  exact ⟨cmpInitialTapeRightExtends x k,
    cmpTapesReplicateRightExtends (m.tapeCount - 1) cmpBlankTape⟩

-- CEP:WHAT: The nondeterministic initial configuration law: the same statement for the nondeterministic placement.
-- CEP:WHY: the nondeterministic closure theorem starts at the nondeterministic initial configuration, whose placement rule is the same as the deterministic one (the same input tape and the same blank replicates), so the proof is the same shape with the nondeterministic record.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpNInitialConfig of Machine.lean; the same two lemmas as the deterministic law.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpInENPRightStep and cmpInNPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpNInitialConfigRightExtends (m : CmpNMachine) (x : CmpWord) (k : Nat) :
    cmpConfigRightExtends (cmpNInitialConfig m (cmpWordAppend x (cmpWordOfLength k)))
      (cmpNInitialConfig m x) := by
  refine ⟨rfl, ?_⟩
  show cmpTapesRightExtends
    (cmpInitialTape (cmpWordAppend x (cmpWordOfLength k)) ::
      List.replicate (m.tapeCount - 1) cmpBlankTape)
    (cmpInitialTape x :: List.replicate (m.tapeCount - 1) cmpBlankTape)
  exact ⟨cmpInitialTapeRightExtends x k,
    cmpTapesReplicateRightExtends (m.tapeCount - 1) cmpBlankTape⟩

/- Section 5: the class level closure theorems (the finding's backbone). -/

-- CEP:WHAT: The explicit bound domination at the successor input length: c times (n plus one) to the k is at most c times (n plus two) to the k.
-- CEP:WHY: the closure theorems' only arithmetic content is that the fuel of the extended input dominates the fuel of the input, and stating it once through the two monotonicity facts of core (the power monotonicity at the base, the constant product monotonicity) keeps the closure proofs free of arithmetic detail; the explicit polynomial bound convention is preserved on both sides, so the domination is between two declared bounds of the campaign's own form.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: Nat.pow_le_pow_left and Nat.mul_le_mul of Lean 4 core; the explicit polynomial bound convention of the campaign.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpInEPRightStep and cmpInENPRightStep.
-- CEP:SECURITY: no untrusted input.
theorem cmpFuelRightStep (c k n : Nat) : c * (n + 1) ^ k ≤ c * (n + 2) ^ k := by
  have hp : (n + 1) ^ k ≤ (n + 2) ^ k := Nat.pow_le_pow_left (by omega) k
  exact Nat.mul_le_mul (Nat.le_refl c) hp

-- CEP:WHAT: The explicit NP closure, one step: a language in the explicit NP that contains a word contains the word followed by one blank.
-- CEP:WHY: the closure argument composes the three pieces this module provides: the class membership turns the input's membership into an accepting branch search at the input's own fuel, the acceptance equality transports that acceptance to the extended input's initial configuration at the same fuel (the initial configuration law starts the relation), and the fuel monotonicity lifts it to the extended input's own declared fuel, where the class membership turns it back into membership; the composition is the honest place where the input length difference enters (exactly one blank), and the same composition is the iterated closure theorem's induction step.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInENP and cmpInENTIME of Explicit.lean; cmpNInitialConfigRightExtends, cmpNAcceptsFromRightExtends, and cmpFuelRightStep of this module; cmpNAcceptsMono of NTIME.lean; Nat.add_sub_cancel' of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpInENPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpInENPRightStep (L : CmpWord → Prop) (hmem : cmpInENP L) (x : CmpWord)
    (hx : L x) : L (cmpWordAppend x [false]) := by
  obtain ⟨c, k, e, hiff⟩ := hmem
  simp only [] at hiff
  have h0 : cmpNAcceptsFrom (cmpENDet e) (c * (cmpWordLength x + 1) ^ k)
      (cmpNInitialConfig (cmpENDet e) x) = true := (hiff x).mpr hx
  have hrel := cmpNInitialConfigRightExtends (cmpENDet e) x 1
  have h1 : cmpNAcceptsFrom (cmpENDet e) (c * (cmpWordLength x + 1) ^ k)
      (cmpNInitialConfig (cmpENDet e) (cmpWordAppend x [false])) = true :=
    (cmpNAcceptsFromRightExtends (cmpENDet e) _ _ hrel
      (c * (cmpWordLength x + 1) ^ k)).trans h0
  have hlen : cmpWordLength (cmpWordAppend x [false]) = cmpWordLength x + 1 := by
    simp [cmpWordAppend, cmpWordLength]
  have hbig : c * (cmpWordLength x + 1) ^ k ≤
      c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k := by
    rw [hlen]
    exact cmpFuelRightStep c k (cmpWordLength x)
  have hmono : cmpNAcceptsFrom (cmpENDet e)
      (c * (cmpWordLength x + 1) ^ k +
        (c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k -
          c * (cmpWordLength x + 1) ^ k))
      (cmpNInitialConfig (cmpENDet e) (cmpWordAppend x [false])) = true :=
    cmpNAcceptsMono (cmpENDet e) (c * (cmpWordLength x + 1) ^ k) _ _ h1
  rw [Nat.add_sub_cancel' hbig] at hmono
  exact (hiff (cmpWordAppend x [false])).mp hmono

-- CEP:WHAT: The explicit P closure, one step: the deterministic twin of the explicit NP closure.
-- CEP:WHY: the same composition with the deterministic verdict in place of the branch search: the class membership turns membership into an accepting verdict at the input's fuel, the verdict equality transports it to the extended input's initial configuration at the same fuel, and the verdict monotonicity lifts it to the extended input's own declared fuel; the deterministic fuel monotonicity is cmpDetVerdictMono of Verdict.lean.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInEP and cmpInEDTIME of Explicit.lean; cmpInitialConfigRightExtends, cmpDetVerdictRightExtends, and cmpFuelRightStep of this module; cmpDetVerdictMono of Verdict.lean; Nat.add_sub_cancel' of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpInEPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEPRightStep (L : CmpWord → Prop) (hmem : cmpInEP L) (x : CmpWord)
    (hx : L x) : L (cmpWordAppend x [false]) := by
  obtain ⟨c, k, e, _, hiff⟩ := hmem
  simp only [] at hiff
  have h0 : cmpDetVerdict (cmpEDet e) (c * (cmpWordLength x + 1) ^ k)
      (cmpInitialConfig (cmpEDet e) x) = some true := (hiff x).mpr hx
  have hrel := cmpInitialConfigRightExtends (cmpEDet e) x 1
  have h1 : cmpDetVerdict (cmpEDet e) (c * (cmpWordLength x + 1) ^ k)
      (cmpInitialConfig (cmpEDet e) (cmpWordAppend x [false])) = some true :=
    (cmpDetVerdictRightExtends (cmpEDet e) _ _ hrel
      (c * (cmpWordLength x + 1) ^ k)).trans h0
  have hlen : cmpWordLength (cmpWordAppend x [false]) = cmpWordLength x + 1 := by
    simp [cmpWordAppend, cmpWordLength]
  have hbig : c * (cmpWordLength x + 1) ^ k ≤
      c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k := by
    rw [hlen]
    exact cmpFuelRightStep c k (cmpWordLength x)
  have hmono : cmpDetVerdict (cmpEDet e)
      (c * (cmpWordLength x + 1) ^ k +
        (c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k -
          c * (cmpWordLength x + 1) ^ k))
      (cmpInitialConfig (cmpEDet e) (cmpWordAppend x [false])) = some true :=
    cmpDetVerdictMono (cmpEDet e) (c * (cmpWordLength x + 1) ^ k) _ _ true h1
  rw [Nat.add_sub_cancel' hbig] at hmono
  exact (hiff (cmpWordAppend x [false])).mp hmono

-- CEP:WHAT: The append arithmetic law: appending one blank and then n blanks is appending n plus one blanks.
-- CEP:WHY: the iterated closure theorems consume exactly this reshaping of the appended blank count, and proving it once keeps both iterations one rewrite long; the proof is the core append arithmetic (the associativity and the replicate successor law) with no campaign content.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.append_assoc, List.cons_append, and List.replicate_succ of Lean 4 core; cmpWordAppend and cmpWordOfLength of Word.lean.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpInEPRightZeroClosed and cmpInENPRightZeroClosed.
-- CEP:SECURITY: no untrusted input.
theorem cmpWordAppendFalseReplicate (x : CmpWord) (n : Nat) :
    cmpWordAppend (cmpWordAppend x [false]) (cmpWordOfLength n) =
    cmpWordAppend x (cmpWordOfLength (n + 1)) := by
  simp [cmpWordAppend, cmpWordOfLength, List.append_assoc, List.replicate_succ,
    List.cons_append]

-- CEP:WHAT: The explicit NP closure, iterated: a language in the explicit NP that contains a word contains the word followed by any number of blanks.
-- CEP:WHY: the one step closure composed with the append arithmetic: appending m plus one blanks is appending one blank and then m blanks, so the induction on the appended count lifts the one step law to the full right zero extension closure; this is the kernel checked form of the wave 4 record's honest bound, stated for the campaign's live class.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInENPRightStep and cmpWordAppendFalseReplicate of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's finding entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpInENPRightZeroClosed (L : CmpWord → Prop) (hmem : cmpInENP L) :
    ∀ (x : CmpWord) (n : Nat), L x → L (cmpWordAppend x (cmpWordOfLength n)) := by
  intro x n hx
  induction n generalizing x with
  | zero =>
      rw [show cmpWordAppend x (cmpWordOfLength 0) = x from by
        simp [cmpWordAppend, cmpWordOfLength]]
      exact hx
  | succ n ih =>
      have h1 : L (cmpWordAppend x [false]) := cmpInENPRightStep L hmem x hx
      have h2 : L (cmpWordAppend (cmpWordAppend x [false]) (cmpWordOfLength n)) :=
        ih (cmpWordAppend x [false]) h1
      rw [← cmpWordAppendFalseReplicate x n]
      exact h2

-- CEP:WHAT: The explicit P closure, iterated: the deterministic twin of the iterated explicit NP closure.
-- CEP:WHY: the same induction over the appended count with the deterministic one step law, so the live class P carries the same closure and the record cites the two iterated theorems together as the finding's statement over the explicit classes.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInEPRightStep and cmpWordAppendFalseReplicate of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's finding entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEPRightZeroClosed (L : CmpWord → Prop) (hmem : cmpInEP L) :
    ∀ (x : CmpWord) (n : Nat), L x → L (cmpWordAppend x (cmpWordOfLength n)) := by
  intro x n hx
  induction n generalizing x with
  | zero =>
      rw [show cmpWordAppend x (cmpWordOfLength 0) = x from by
        simp [cmpWordAppend, cmpWordOfLength]]
      exact hx
  | succ n ih =>
      have h1 : L (cmpWordAppend x [false]) := cmpInEPRightStep L hmem x hx
      have h2 : L (cmpWordAppend (cmpWordAppend x [false]) (cmpWordOfLength n)) :=
        ih (cmpWordAppend x [false]) h1
      rw [← cmpWordAppendFalseReplicate x n]
      exact h2

-- CEP:WHAT: The function record NP closure: the same iterated closure for the function record class cmpInNP of Time.lean.
-- CEP:WHY: the wave 1 through 3 results are stated over the function record classes and the record keeps them meaningful through the embeddings, so the finding must cover those classes as well: the bisimulation machinery is stated over the machine records themselves (not over any class), and the closure proof is the same composition over the raw machines, so the function record twin is the same theorem at the other class; no inhabitedness is claimed for any class.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInNP and cmpInNTIME of Time.lean; cmpNInitialConfigRightExtends, cmpNAcceptsFromRightExtends, cmpFuelRightStep, and cmpWordAppendFalseReplicate of this module; cmpNAcceptsMono of NTIME.lean.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's finding entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpInNPRightZeroClosed (L : CmpWord → Prop) (hmem : cmpInNP L) :
    ∀ (x : CmpWord) (n : Nat), L x → L (cmpWordAppend x (cmpWordOfLength n)) := by
  intro x n hx
  induction n generalizing x with
  | zero =>
      rw [show cmpWordAppend x (cmpWordOfLength 0) = x from by
        simp [cmpWordAppend, cmpWordOfLength]]
      exact hx
  | succ n ih =>
      obtain ⟨c, k, m, hiff⟩ := hmem
      simp only [] at hiff
      have h0 : cmpNAcceptsFrom m (c * (cmpWordLength x + 1) ^ k)
          (cmpNInitialConfig m x) = true := (hiff x).mpr hx
      have hrel := cmpNInitialConfigRightExtends m x 1
      have h1 : cmpNAcceptsFrom m (c * (cmpWordLength x + 1) ^ k)
          (cmpNInitialConfig m (cmpWordAppend x [false])) = true :=
        (cmpNAcceptsFromRightExtends m _ _ hrel
          (c * (cmpWordLength x + 1) ^ k)).trans h0
      have hlen : cmpWordLength (cmpWordAppend x [false]) = cmpWordLength x + 1 := by
        simp [cmpWordAppend, cmpWordLength]
      have hbig : c * (cmpWordLength x + 1) ^ k ≤
          c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k := by
        rw [hlen]
        exact cmpFuelRightStep c k (cmpWordLength x)
      have hmono : cmpNAcceptsFrom m
          (c * (cmpWordLength x + 1) ^ k +
            (c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k -
              c * (cmpWordLength x + 1) ^ k))
          (cmpNInitialConfig m (cmpWordAppend x [false])) = true :=
        cmpNAcceptsMono m (c * (cmpWordLength x + 1) ^ k) _ _ h1
      rw [Nat.add_sub_cancel' hbig] at hmono
      have hstep : L (cmpWordAppend x [false]) :=
        (hiff (cmpWordAppend x [false])).mp hmono
      have h2 : L (cmpWordAppend (cmpWordAppend x [false]) (cmpWordOfLength n)) :=
        ih (cmpWordAppend x [false]) hstep
      rw [← cmpWordAppendFalseReplicate x n]
      exact h2

-- CEP:WHAT: The function record P closure: the deterministic twin of the function record NP closure.
-- CEP:WHY: the same composition over the raw deterministic machines for the function record class cmpInP of Time.lean, so all four classes the campaign carries have their closure kernel checked in this one module and the record cites the four iterated theorems together.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInP and cmpInDTIME of Time.lean; cmpInitialConfigRightExtends, cmpDetVerdictRightExtends, cmpFuelRightStep, and cmpWordAppendFalseReplicate of this module; cmpDetVerdictMono of Verdict.lean.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's finding entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpInPRightZeroClosed (L : CmpWord → Prop) (hmem : cmpInP L) :
    ∀ (x : CmpWord) (n : Nat), L x → L (cmpWordAppend x (cmpWordOfLength n)) := by
  intro x n hx
  induction n generalizing x with
  | zero =>
      rw [show cmpWordAppend x (cmpWordOfLength 0) = x from by
        simp [cmpWordAppend, cmpWordOfLength]]
      exact hx
  | succ n ih =>
      obtain ⟨c, k, m, _, hiff⟩ := hmem
      simp only [] at hiff
      have h0 : cmpDetVerdict m (c * (cmpWordLength x + 1) ^ k)
          (cmpInitialConfig m x) = some true := (hiff x).mpr hx
      have hrel := cmpInitialConfigRightExtends m x 1
      have h1 : cmpDetVerdict m (c * (cmpWordLength x + 1) ^ k)
          (cmpInitialConfig m (cmpWordAppend x [false])) = some true :=
        (cmpDetVerdictRightExtends m _ _ hrel
          (c * (cmpWordLength x + 1) ^ k)).trans h0
      have hlen : cmpWordLength (cmpWordAppend x [false]) = cmpWordLength x + 1 := by
        simp [cmpWordAppend, cmpWordLength]
      have hbig : c * (cmpWordLength x + 1) ^ k ≤
          c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k := by
        rw [hlen]
        exact cmpFuelRightStep c k (cmpWordLength x)
      have hmono : cmpDetVerdict m
          (c * (cmpWordLength x + 1) ^ k +
            (c * (cmpWordLength (cmpWordAppend x [false]) + 1) ^ k -
              c * (cmpWordLength x + 1) ^ k))
          (cmpInitialConfig m (cmpWordAppend x [false])) = some true :=
        cmpDetVerdictMono m (c * (cmpWordLength x + 1) ^ k) _ _ true h1
      rw [Nat.add_sub_cancel' hbig] at hmono
      have hstep : L (cmpWordAppend x [false]) :=
        (hiff (cmpWordAppend x [false])).mp hmono
      have h2 : L (cmpWordAppend (cmpWordAppend x [false]) (cmpWordOfLength n)) :=
        ih (cmpWordAppend x [false]) hstep
      rw [← cmpWordAppendFalseReplicate x n]
      exact h2

/- Section 6: the empty input witness machine and the verifier class membership. -/

-- CEP:WHAT: The empty input verifier: the explicit machine with one tape, the start state zero, the accept state one, and the reject state two, whose two entry table reads the first symbol under the head and steps to the accept state on true and to the reject state on false, writing the true symbol under the head and moving nowhere (the write is behaviorally irrelevant, since the machine halts at the next step, and the record states the committed table's actions exactly).
-- CEP:WHY: the recorded verifier to machine obligation demands a verifier for every language the class admits, and the smallest witness of the mismatch between the verifier's view and the machine's view is the empty word language: the pair encoding of the empty first component starts with the true separator (the encoding of the empty word is the empty word, so the pair encoding is the separator followed by the second component's blocks), while every nonempty first component starts with a false block start, so the one symbol reading decides the language on every pair; the table's stay actions with the written symbol true are the total, always well formed transition (the action length one matches the tape count one), and the machine is explicit, so the class's existential over explicit machines is witnessed.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a structure instance.
-- CEP:ASSUMES: the explicit machine record of Explicit.lean; the two entry table covers both head symbols at the start state, so the missing entry halt never fires from the initial configuration.
-- CEP:COST: constant per run step.
-- CEP:EVIDENCE: theorem cmpEmptyWordHasVerifier.
-- CEP:SECURITY: no untrusted input.
def cmpEmptyVerifier : CmpEMachine where
  startState := 0
  acceptState := 1
  rejectState := 2
  tapeCount := 1
  table := [((0, [true]), (1, [(true, CmpDir.stay)])),
            ((0, [false]), (2, [(true, CmpDir.stay)]))]

-- CEP:WHAT: The empty input verifier's verdict law on true headed words: at fuel one the wrapper's verdict on the initial configuration of a true headed word is acceptance.
-- CEP:WHY: the definitional computation of the witness machine's behavior on the accepting head symbol, stated alone so each law carries its own record, the campaign's one block per declaration discipline; the single step takes the table's true entry to the accept state and the zero fuel verdict of a named state is the state's verdict by the fueled verdict's own definition.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definitional computation.
-- CEP:ASSUMES: cmpDetVerdict and cmpInitialConfig of the committed semantics; the table lookup and the length guard reduce on the two entry literal table.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEmptyWordHasVerifier.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyVerifierVerdictTrue (r : CmpWord) :
    cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
      (cmpInitialConfig (cmpEDet cmpEmptyVerifier) (true :: r)) = some true := rfl

-- CEP:WHAT: The empty input verifier's verdict law on false headed words: at fuel one the wrapper's verdict on the initial configuration of a false headed word is rejection.
-- CEP:WHY: the same definitional computation on the rejecting head symbol, the companion law of the true headed law above.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definitional computation.
-- CEP:ASSUMES: the same table reduction as the true headed law.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEmptyWordHasVerifier.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyVerifierVerdictFalse (r : CmpWord) :
    cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
      (cmpInitialConfig (cmpEDet cmpEmptyVerifier) (false :: r)) = some false := rfl

-- CEP:WHAT: The empty input verifier's verdict law on the empty word: at fuel one the wrapper's verdict on the initial configuration of the empty word is rejection.
-- CEP:WHY: the empty word's initial tape is the blank tape, so the head symbol is the blank false and the machine takes the rejecting entry; the law is the totality conjunct's empty word corner and is stated for that record keeping role.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definitional computation.
-- CEP:ASSUMES: cmpInitialTape's empty placement convention (the blank head).
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEmptyWordHasVerifier.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyVerifierVerdictEmpty :
    cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
      (cmpInitialConfig (cmpEDet cmpEmptyVerifier) ([] : CmpWord)) = some false := rfl

-- CEP:WHAT: The empty word language has an explicit verifier: the class membership cmpHasEVerifier (fun x => x = cmpWordEmpty) is witnessed by the empty input verifier at the running time constants c equal one and k equal zero and the witness length constants c' equal one and k' equal zero.
-- CEP:WHY: the three conjuncts of the class are the three one step readings of the witness machine: the totality conjunct holds because the machine reaches a verdict within one step on every word (the three verdict laws cover the empty word, the true headed words, and the false headed words, and at the declared constants the running time fuel is exactly one for every pair, the k equal zero collapse), the soundness conjunct holds because the machine's acceptance on a pair means the pair encoding starts with the true separator, which happens exactly when the first component is the empty word (the bit doubling of a nonempty word starts with the false block start, and the pair encoding of the empty word starts with the separator), so the accepted input is the empty word, and the bounded completeness conjunct holds because the empty word's witness is the empty word itself, whose length zero is within the declared bound one and whose pair is the one symbol separator word the machine accepts; the record discloses that this two entry table is the smallest verifier shape this module exhibits, and no minimality claim among all possible verifiers is made.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpHasEVerifier and cmpEVerifierAccepts of Verifier.lean; the three verdict laws above; the pair encoding's head structure (the encoding of the empty word is the empty word and the separator is the one symbol true word).
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpVerifierImpliesENPRefuted.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyWordHasVerifier : cmpHasEVerifier (fun x : CmpWord => x = cmpWordEmpty) := by
  refine ⟨cmpEmptyVerifier, 1, 0, 1, 0, ?_, ?_, ?_⟩
  · intro z
    cases z with
    | nil =>
        show (cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
          (cmpInitialConfig (cmpEDet cmpEmptyVerifier) ([] : CmpWord))).isSome = true
        rw [cmpEmptyVerifierVerdictEmpty]
        rfl
    | cons b r =>
        cases b with
        | true =>
            show (cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
              (cmpInitialConfig (cmpEDet cmpEmptyVerifier) (true :: r))).isSome = true
            rw [cmpEmptyVerifierVerdictTrue]
            rfl
        | false =>
            show (cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
              (cmpInitialConfig (cmpEDet cmpEmptyVerifier) (false :: r))).isSome = true
            rw [cmpEmptyVerifierVerdictFalse]
            rfl
  · intro x w hacc
    cases x with
    | nil => rfl
    | cons b rest =>
        rw [show cmpEVerifierAccepts cmpEmptyVerifier 1 0 (b :: rest) w =
            (cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
              (cmpInitialConfig (cmpEDet cmpEmptyVerifier)
                (cmpEncodePair (b :: rest) w)) = some true) from rfl] at hacc
        cases b with
        | false =>
            rw [show cmpEncodePair (false :: rest) w =
                false :: (cmpWordAppend [false] (cmpWordAppend (cmpEncodeWord rest)
                  (cmpWordAppend [true] (cmpEncodeWord w)))) from rfl] at hacc
            rw [cmpEmptyVerifierVerdictFalse _] at hacc
            exact absurd hacc (by simp)
        | true =>
            rw [show cmpEncodePair (true :: rest) w =
                false :: (cmpWordAppend [true] (cmpWordAppend (cmpEncodeWord rest)
                  (cmpWordAppend [true] (cmpEncodeWord w)))) from rfl] at hacc
            rw [cmpEmptyVerifierVerdictFalse _] at hacc
            exact absurd hacc (by simp)
  · intro x hx
    cases hx
    refine ⟨cmpWordEmpty, ?_, ?_⟩
    · show cmpWordLength cmpWordEmpty ≤ 1 * ((cmpWordLength cmpWordEmpty) + 1) ^ 0
      rw [cmpWordLengthEmpty, Nat.pow_zero, Nat.mul_one]
      omega
    · rw [show cmpEVerifierAccepts cmpEmptyVerifier 1 0 cmpWordEmpty cmpWordEmpty =
          (cmpDetVerdict (cmpEDet cmpEmptyVerifier) 1
            (cmpInitialConfig (cmpEDet cmpEmptyVerifier)
              (true :: ([] : CmpWord))) = some true) from rfl]
      exact cmpEmptyVerifierVerdictTrue ([] : CmpWord)

/- Section 7: the refutation of the recorded forward direction. -/

-- CEP:WHAT: The empty word language is not in the explicit NP: no explicit nondeterministic machine at any declared constants decides it.
-- CEP:WHY: the initial configuration placement cannot distinguish the empty word from the word of one blank: the initial tape of the empty word is the blank tape (the empty placement convention of Machine.lean) and the initial tape of the one blank word has the blank symbol under the head and no cells to the right, so the two initial tapes are the same three list structure and the two initial configurations are definitionally equal; a deciding machine's acceptance on the empty word at its own fuel then transports to the one blank word's configuration at the same fuel, the acceptance monotonicity lifts it to the one blank word's own (larger) declared fuel, and the decision iff would force the one blank word to be the empty word; the proof uses only the one definitional equality, the fuel monotonicity, and the class's own iff, so the non membership is as small as the witness language itself.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInENP and cmpInENTIME of Explicit.lean; cmpNAcceptsMono of NTIME.lean; cmpFuelRightStep of this module; the definitional equality of the two initial tapes (cmpInitialTape of Machine.lean on the empty word and on the one blank word); the two length facts (zero and one).
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpVerifierImpliesENPRefuted.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyWordNotInENP : ¬ cmpInENP (fun x : CmpWord => x = cmpWordEmpty) := by
  intro hmem
  obtain ⟨c, k, e, hiff⟩ := hmem
  simp only [] at hiff
  have hne : ¬ (([false] : CmpWord) = cmpWordEmpty) := by simp [cmpWordEmpty]
  have haccE : cmpNAcceptsFrom (cmpENDet e) (c * ((cmpWordLength cmpWordEmpty) + 1) ^ k)
      (cmpNInitialConfig (cmpENDet e) cmpWordEmpty) = true :=
    (hiff cmpWordEmpty).mpr rfl
  have hcfg : cmpNInitialConfig (cmpENDet e) [false] =
      cmpNInitialConfig (cmpENDet e) cmpWordEmpty := rfl
  have haccF : cmpNAcceptsFrom (cmpENDet e) (c * ((cmpWordLength [false]) + 1) ^ k)
      (cmpNInitialConfig (cmpENDet e) [false]) = false := by
    cases h : cmpNAcceptsFrom (cmpENDet e) (c * ((cmpWordLength [false]) + 1) ^ k)
        (cmpNInitialConfig (cmpENDet e) [false]) with
    | true => exact absurd ((hiff [false]).mp h) hne
    | false => rfl
  rw [hcfg] at haccF
  have hbig : c * ((cmpWordLength cmpWordEmpty) + 1) ^ k ≤
      c * ((cmpWordLength [false]) + 1) ^ k :=
    cmpFuelRightStep c k (cmpWordLength cmpWordEmpty)
  have hmono : cmpNAcceptsFrom (cmpENDet e)
      (c * ((cmpWordLength cmpWordEmpty) + 1) ^ k +
        (c * ((cmpWordLength [false]) + 1) ^ k -
          c * ((cmpWordLength cmpWordEmpty) + 1) ^ k))
      (cmpNInitialConfig (cmpENDet e) cmpWordEmpty) = true :=
    cmpNAcceptsMono (cmpENDet e) (c * ((cmpWordLength cmpWordEmpty) + 1) ^ k) _ _ haccE
  rw [Nat.add_sub_cancel' hbig] at hmono
  rw [hmono] at haccF
  exact absurd haccF (by simp)

-- CEP:WHAT: The refutation of the recorded forward direction: it is not the case that every language with an explicit verifier is in the explicit NP.
-- CEP:WHY: the open obligations record inherited the verifier equivalence obligation in the form "both directions of the equivalence between cmpHasEVerifier and cmpInENP", and this theorem closes its forward direction over the committed classes in the negative: the empty word language is a verifier class member (cmpEmptyWordHasVerifier) and an explicit NP non member (cmpEmptyWordNotInENP), so the universal implication is false; the campaign records this as a finding of the same standing as the wave 4 model conformance finding (a recorded obligation that the committed model cannot carry), never as a resolution claim, and the repair is the marked placement classes of Marked.lean with the obligation restated there; the reverse direction of the equivalence is not addressed by this theorem and remains open.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEmptyWordHasVerifier and cmpEmptyWordNotInENP of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's finding entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpVerifierImpliesENPRefuted :
    ¬ (∀ L : CmpWord → Prop, cmpHasEVerifier L → cmpInENP L) := by
  intro h
  exact cmpEmptyWordNotInENP (h (fun x : CmpWord => x = cmpWordEmpty) cmpEmptyWordHasVerifier)

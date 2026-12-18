/- CEP:FILE: formal/PrnCore/Complexity/Explicit.lean
CEP:WHAT: The explicit-control machine model of the P versus NP campaign (plan.md revision 1.2, the model conformance repair of wave 4): the deterministic and nondeterministic explicit machines as finite transition tables (a state, a head-symbol pattern, and for the deterministic machine one output state with the per-tape write-and-move actions, for the nondeterministic machine the full output branch list), the first-match lookups over the table with the missing-entry halt convention for configurations with at least one tape (the deterministic wrapper yields the empty action list so the length guard of Machine.lean's malformed-machine convention halts, the nondeterministic wrapper yields the empty branch list, and the nondeterministic reading takes the branch group of the first matching entry so a duplicate table key is dead configuration space on both readings), the wrappers cmpEDet and cmpENDet into the committed machine records (so the whole fueled semantics, its stability and monotonicity laws, and the class machinery of Time.lean apply to explicit machines unchanged), the deterministic-to-nondeterministic conversion cmpEOfDet with its singleton table, the step-sequence equality cmpEOfDetAcceptsEq between the converted machine and the committed conversion applied to the wrapper (proved through the singleton lookup law, the missing-entry filter law, and the branch tape-count helper), the acceptance bridge cmpEOfDetVerdictIff (the step-sequence equality composed with NTIME.lean's own cmpOfDetVerdictIff, no duplicated induction), the explicit time classes cmpInEDTIME and cmpInENTIME and their polynomial unions cmpInEP and cmpInENP, the campaign questions over the explicit classes (cmpEPEqualsNP and cmpEPDiffersNP), the unpacked explicit decision predicate cmpEDecidesIn with its class bridge, the embedding subset laws into the function-record classes, the explicit domination and successor-bound laws, and the explicit P subset NP inclusion cmpEPSubsetENP.
CEP:WHY: The wave 4 verifier-layer design work found that the committed machine records do not make the fuel a measure of computational work: the transition field is an arbitrary Lean function of the state and the head symbols, the fuel counts one transition application, the state control is an unbounded natural number, and nothing constrains the computation inside that function, so a machine may fold every read bit into its state control at one transition per cell and, at any step, run an unbounded computation on the accumulated prefix inside the transition function itself at no cost in fuel; the wave's first recorded sketch (a linear time decider through end-of-encoding detection on the committed pair encoding) was refuted by the wave 4 review round (the pair encoding's blocks are [false, b], so a false bit encodes as two consecutive false symbols, and the blank symbol is false, so an encoding's end is not locally detectable at all), and the corrected demonstration recorded in plan.md revision 1.2 section 3.7 uses a length-prefixed language convention (the machine reads the declared length, scans exactly the declared body, and decides satisfiability of the accumulated body in one further transition by the exhaustive search inside the transition function), witnessing a linear time membership that no honest transition accounting could support; the review round also verified the honest bound on the exploit (with the blank false no machine run can distinguish a word from its right extension by falses, a bisimulation on both machine models, so every class-decidable language is right-zero-extension invariant). plan.md section 3.1 demands explicit machine descriptions with transition functions, and a finite table is the explicit description that demand names; this module supplies that model, states the classes and the campaign questions over it, and reuses the committed records, their whole semantics, and their conversion bridge through the wrappers, so no pinned module changes and the wave 1 through 3 results keep their statements over the function records while the campaign's live question moves to the explicit classes (the record and the plan amendment of revision 1.2 disclose the finding and the move together).
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: Every theorem is a full proof; a failing check here is a build failure. The lookups are total: a table without a matching entry yields the documented halt on both readings (the empty action list and the empty branch list), never a partial function and never an implicit branch.
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); imports PrnCore.Complexity.Time (and through it Word, Machine, Verdict, and Run), PrnCore.Complexity.NTIME, and PrnCore.Complexity.Run. The table entries pair a key (the control state and the full head-symbol pattern, one symbol per tape) with the transition output; the deterministic lookup returns the first matching entry's output; the nondeterministic lookup returns the first matching entry's whole branch group; a state and head pattern that no entry matches is the missing-entry halt for every configuration with at least one tape (the deterministic wrapper's empty action list fails the length guard of Machine.lean, the nondeterministic wrapper's empty branch list halts every branch), the same totality convention Machine.lean documents for malformed machines, stated here for the table reading so an explicit machine is total on all such configurations exactly as the committed records require; on a zero-tape configuration a table miss self-steps the deterministic wrapper without a verdict, a corner no real run reaches because every initial configuration places the input tape (cmpInitialConfigTapesNonempty) and every fired step preserves the tape count (cmpStepTapeCount, cmpNStepBranchTapes), so the step-sequence equality and the bridge below carry the nonempty-tape side condition explicitly; the branch lists of a nondeterministic entry are filtered by the same length guard of Machine.lean's step, so a wrong-length branch contributes no branch.
CEP:COST: compile-time only; the lookups are linear in the table length, a constant of the machine description, never of the input.
CEP:EVIDENCE: lake env lean PrnCore/Complexity/Explicit.lean in CI; zero unproven obligations.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore/Complexity/Explicit.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the proofs inherit only Lean's own logical foundation (propext, Classical.choice, Quot.sound) through core lemmas, and no proof bridge constant is used.
CEP:FV-REFINEMENT: none; the Lean development is the artifact itself, with no extracted or hand written executable counterpart to refine.
-/

import PrnCore.Complexity.Time
import PrnCore.Complexity.NTIME
import PrnCore.Complexity.Run

/- Section 1: the explicit machine records and the table lookups (plan.md section 3.1, revision 1.2). -/

-- CEP:WHAT: The table key of an explicit machine entry: the control state paired with the full head-symbol pattern, one symbol per tape in order, exactly the arguments the committed transition functions of Machine.lean receive.
-- CEP:WHY: plan.md section 3.1 fixes the transition functions as functions of the state and the head symbols, and an explicit table entry must key on exactly those arguments so the wrapper's transition function is the table lookup; the pair form keeps the key first class so the first-match lookup below compares whole keys with the core decidable equality of the product, the list, and the alphabet.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; an abbreviation.
-- CEP:ASSUMES: the state space and the head patterns of Machine.lean, inherited unchanged.
-- CEP:COST: constant per comparison.
-- CEP:EVIDENCE: cmpELookupFirst below.
-- CEP:SECURITY: no untrusted input.
abbrev CmpEKey := Nat × List CmpSymm

-- CEP:WHAT: The transition output of a deterministic explicit table entry: the next state and the per-tape write-and-move actions, the exact codomain of the committed deterministic transition function.
-- CEP:WHY: the wrapper must produce values of the committed record's transition type so the fueled semantics applies unchanged; abbreviating the type keeps every entry a pair of the committed shapes with no new machine content.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; an abbreviation.
-- CEP:ASSUMES: the codomain of CmpMachine.trans of Machine.lean.
-- CEP:COST: constant.
-- CEP:EVIDENCE: cmpEDet below.
-- CEP:SECURITY: no untrusted input.
abbrev CmpETrans := Nat × List (CmpSymm × CmpDir)

-- CEP:WHAT: The deterministic explicit table entry: a key paired with one transition output.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; an abbreviation.
-- CEP:WHY: the deterministic machine reads exactly one output per key, so the entry is the key and the output; the pair form makes the table a plain finite list whose every element is a complete explicit transition description, the plan.md section 3.1 demand this module exists to satisfy.
-- CEP:ASSUMES: the key and output types above.
-- CEP:COST: constant.
-- CEP:EVIDENCE: cmpELookupFirst below.
-- CEP:SECURITY: no untrusted input.
abbrev CmpEEntry := CmpEKey × CmpETrans

-- CEP:WHAT: The nondeterministic explicit table entry: a key paired with the full branch list of that configuration, the exact codomain shape of the committed nondeterministic transition function.
-- CEP:WHY: plan.md section 3.2 requires the branch lists explicit and finite; the entry holds the whole group so the wrapper's transition is the lookup and nothing else, and the finiteness of the table makes every branch list of an explicit machine as finite as the machine description, which is what keeps the existential acceptance of Verdict.lean a search over a bounded list on this model.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; an abbreviation.
-- CEP:ASSUMES: the codomain of CmpNMachine.trans of Machine.lean.
-- CEP:COST: constant.
-- CEP:EVIDENCE: cmpELookupFirstGroup below.
-- CEP:SECURITY: no untrusted input.
abbrev CmpENEntry := CmpEKey × List CmpETrans

-- CEP:WHAT: The deterministic explicit machine record: the same named states and tape count as the committed record, with the transition function replaced by the finite table.
-- CEP:WHY: plan.md section 3.1 requires explicit machine descriptions; holding the transition as a finite list of complete entries makes the machine's control a fixed finite object whose every transition is an explicit row, which is exactly the honesty demand that forces the model repair (an arbitrary function closure is not an explicit description, and the record of the wave 4 finding explains why allowing one leaves the fuel unable to measure computational work); the named states and the tape count keep the wrappers field-by-field copies so the initial configurations and the halting guards coincide with the committed records by construction.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a structure.
-- CEP:ASSUMES: the state, head pattern, and action conventions of Machine.lean; the table is the machine's whole control, so a configuration with at least one tape whose key matches no entry halts (the documented missing-entry halt, every reachable configuration carrying at least the input tape), never an implicit or default transition.
-- CEP:COST: constant per record; the lookup is linear in the table length.
-- CEP:EVIDENCE: cmpEDet below.
-- CEP:SECURITY: no untrusted input.
structure CmpEMachine where
  startState : Nat
  acceptState : Nat
  rejectState : Nat
  tapeCount : Nat
  table : List CmpEEntry

-- CEP:WHAT: The nondeterministic explicit machine record: the same named states and tape count, with the finite table of whole branch groups.
-- CEP:WHY: plan.md section 3.2 requires nondeterministic machines with explicit branch lists; the finite table gives every configuration an explicit, bounded branch group, and the named states keep the wrapper's guards the committed record's own, so the existential acceptance of Verdict.lean applies to explicit machines without any new semantics.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a structure.
-- CEP:ASSUMES: the branch group conventions of CmpENEntry; the missing-entry halt of the group lookup below.
-- CEP:COST: constant per record; the lookup is linear in the table length.
-- CEP:EVIDENCE: cmpENDet below.
-- CEP:SECURITY: no untrusted input.
structure CmpENMachine where
  startState : Nat
  acceptState : Nat
  rejectState : Nat
  tapeCount : Nat
  table : List CmpENEntry

-- CEP:WHAT: The deterministic table lookup: the first entry whose key equals the query key, as an optional output.
-- CEP:WHY: the deterministic machine reads one output per configuration, and the first-match reading is the total, deterministic choice over an explicit list (later duplicate keys are dead configuration space, the documented reading that keeps a duplicated table harmless and deterministic); none is the missing-entry case the wrapper turns into the empty action list, the malformed-machine halt of Machine.lean, so the lookup is total and the wrapper's step is total exactly as the committed records require.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; total on all tables and keys.
-- CEP:ASSUMES: the core decidable equality of the key type (the product of the natural numbers and the binary symbol lists).
-- CEP:COST: linear in the table length, a constant of the machine.
-- CEP:EVIDENCE: theorem cmpELookupFirstGroupSingletonMap.
-- CEP:SECURITY: no untrusted input.
def cmpELookupFirst : List CmpEEntry → CmpEKey → Option CmpETrans
  | [], _ => none
  | (k, out) :: rest, q =>
      if k = q then some out else cmpELookupFirst rest q

-- CEP:WHAT: The nondeterministic table lookup: the whole branch group of the first entry whose key equals the query key, with the empty list on no match.
-- CEP:WHY: plan.md section 3.2 requires existential acceptance over the valid computation branches of the configuration, and the group of the first matching entry is exactly the explicit branch set of that configuration under the first-match table reading (the same dead-duplicate convention as the deterministic lookup, so the two readings of one table agree on which entry a configuration selects, which is what the conversion's step-sequence equality consumes); the empty list on no match is the missing-entry halt: no branch, so no acceptance, the convention Machine.lean documents for the empty step list.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; total on all tables and keys.
-- CEP:ASSUMES: the same first-match reading as cmpELookupFirst.
-- CEP:COST: linear in the table length, a constant of the machine.
-- CEP:EVIDENCE: theorem cmpELookupFirstGroupSingletonMap.
-- CEP:SECURITY: no untrusted input.
def cmpELookupFirstGroup : List CmpENEntry → CmpEKey → List CmpETrans
  | [], _ => []
  | (k, outs) :: rest, q =>
      if k = q then outs else cmpELookupFirstGroup rest q

/- Section 2: the wrappers into the committed machine records (the model repair's reuse of the whole semantics). -/

-- CEP:WHAT: The deterministic wrapper: the explicit machine read as a committed machine record, with the transition function the table lookup and the missing-entry case the empty action list on the same state.
-- CEP:WHY: the campaign's whole fueled semantics, its stability and monotonicity laws, and its class machinery are stated over the committed records; wrapping the explicit machine instead of restating the semantics keeps one semantics for both models, so nothing is re-proved and no pinned module changes; the missing-entry case returns the pair of the same state and the empty action list, which fails the action-length guard of Machine.lean's step on every real configuration (a run's configurations carry at least the input tape, so the tape list is never empty), meaning the missing entry is the malformed halt exactly as Machine.lean documents, never a self loop and never a silent default transition.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; total on all machines and configurations.
-- CEP:ASSUMES: the committed step's length guard of Machine.lean as the missing-entry halt; the named states and the tape count copy the explicit record's fields, so the wrapper's initial configuration and halting guards are the explicit machine's own by construction.
-- CEP:COST: one table lookup per step, linear in the table length, a constant of the machine.
-- CEP:EVIDENCE: theorems cmpEDetTrans and cmpEOfDetStepEq.
-- CEP:SECURITY: no untrusted input.
def cmpEDet (e : CmpEMachine) : CmpMachine where
  startState := e.startState
  acceptState := e.acceptState
  rejectState := e.rejectState
  tapeCount := e.tapeCount
  trans := fun s hs =>
    match cmpELookupFirst e.table (s, hs) with
    | some out => out
    | none => (s, [])

-- CEP:WHAT: The nondeterministic wrapper: the explicit nondeterministic machine read as a committed nondeterministic machine record, with the transition function the group lookup.
-- CEP:WHY: the committed nondeterministic semantics of Verdict.lean and NTIME.lean applies to the wrapped machine unchanged, exactly as the deterministic side, so the existential acceptance, the fuel monotonicity, and the bridge machinery all hold for explicit machines through one wrapping; the missing-entry case is the empty branch list, the no-branch halt.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; total on all machines and configurations.
-- CEP:ASSUMES: the committed step's length filter of Machine.lean over the group's branches.
-- CEP:COST: one table lookup per step.
-- CEP:EVIDENCE: theorems cmpENDetTrans and cmpEOfDetStepEq.
-- CEP:SECURITY: no untrusted input.
def cmpENDet (e : CmpENMachine) : CmpNMachine where
  startState := e.startState
  acceptState := e.acceptState
  rejectState := e.rejectState
  tapeCount := e.tapeCount
  trans := fun s hs => cmpELookupFirstGroup e.table (s, hs)

-- CEP:WHAT: The deterministic wrapper's transition law: the wrapped transition is the table lookup with the missing-entry pair.
-- CEP:WHY: the conversion's step-sequence equality consumes the wrapper through the committed records, and this law is the one rewriting that exposes the table reading to that proof; it is definitional, so no proof content is hidden.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpELookupFirst above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetStepEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpEDetTrans (e : CmpEMachine) (s : Nat) (hs : List CmpSymm) :
    (cmpEDet e).trans s hs =
    (match cmpELookupFirst e.table (s, hs) with
     | some out => out
     | none => (s, [])) := rfl

-- CEP:WHAT: The nondeterministic wrapper's transition law: the wrapped transition is the group lookup.
-- CEP:WHY: the same one-rewriting role for the nondeterministic side; definitional, no hidden content.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpELookupFirstGroup above.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetStepEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpENDetTrans (e : CmpENMachine) (s : Nat) (hs : List CmpSymm) :
    (cmpENDet e).trans s hs = cmpELookupFirstGroup e.table (s, hs) := rfl

-- CEP:WHAT: The initial configuration's tape list is never empty: every run, of a wrapped machine or of a committed record, starts with at least the input tape placed.
-- CEP:WHY: the step-sequence equality and the acceptance bridge are stated over configurations with at least one tape, and this lemma is what lets them consume every initial configuration; the placement rule of Machine.lean puts the input tape as the head of the tape list whatever the declared tape count, so the corner the side condition excludes is unreachable from every start, and the record keeps that explicit.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInitialConfig of Machine.lean and the input tape placement.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetAcceptsEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpInitialConfigTapesNonempty (m : CmpMachine) (x : CmpWord) :
    1 ≤ (cmpInitialConfig m x).tapes.length := by
  simp only [cmpInitialConfig, List.length_cons]
  omega

/- Section 3: the deterministic-to-nondeterministic conversion and the acceptance bridge (plan.md section 3.2 over the explicit machines). -/

-- CEP:WHAT: The explicit deterministic-to-nondeterministic conversion: the same machine with every table entry's single output wrapped as a one-branch group.
-- CEP:WHY: the explicit twin of Machine.lean's cmpOfDet: the converted machine's group lookup returns the singleton branch of the same first-matching entry, so the two wrappers read the same table through the same first-match discipline and the step-sequence equality below holds with no duplicate-key gap; the explicit world needs this its own conversion because the committed cmpOfDet wraps a function record, not a table record.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; total on all machines.
-- CEP:ASSUMES: the field copies make the two wrappers' named states and tape counts equal by construction.
-- CEP:COST: linear in the table length, once per conversion.
-- CEP:EVIDENCE: theorems cmpEOfDetStepEq and cmpEOfDetVerdictIff.
-- CEP:SECURITY: no untrusted input.
def cmpEOfDet (e : CmpEMachine) : CmpENMachine where
  startState := e.startState
  acceptState := e.acceptState
  rejectState := e.rejectState
  tapeCount := e.tapeCount
  table := e.table.map (fun entry => (entry.1, [entry.2]))

-- CEP:WHAT: The singleton-map lookup law: the group lookup over the converted table returns the singleton of the first matching output, or the empty list on no match.
-- CEP:WHY: the step-sequence equality's two sides must reduce to the same table reading, and this law is the reduction: the group lookup walks the mapped table with the same first-match discipline the output lookup walks the original table, so the two walks select the same entry and the group is that entry's singleton; the induction is structural over the table with the two matching cases settled by the selected entry and the two mismatching cases by the recursion.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the first-match discipline shared by both lookups.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetStepEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpELookupFirstGroupSingletonMap (t : List CmpEEntry) (q : CmpEKey) :
    cmpELookupFirstGroup (t.map (fun entry => (entry.1, [entry.2]))) q =
    (match cmpELookupFirst t q with
     | some out => [out]
     | none => []) := by
  induction t with
  | nil => rfl
  | cons entry rest ih =>
      obtain ⟨k, out⟩ := entry
      simp only [List.map_cons, cmpELookupFirstGroup, cmpELookupFirst]
      by_cases hk : k = q
      · rw [ite_eq_left hk, ite_eq_left hk]
      · rw [ite_eq_right hk, ite_eq_right hk]
        exact ih

-- CEP:WHAT: The conversion's transition law: the converted machine's wrapped transition is the singleton of the first matching output, or the empty list on no match.
-- CEP:WHY: the step-sequence equality needs the converted machine's transition exposed as the same table reading the deterministic wrapper uses, and this law composes the wrapper's transition law with the singleton-map lookup law; it is the one place the two lookups' agreement is stated, so every later consumer cites this name and never re-derives the walk.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpENDetTrans, the converted table's definitional form, and cmpELookupFirstGroupSingletonMap.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetStepEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpEOfDetTransEq (e : CmpEMachine) (s : Nat) (hs : List CmpSymm) :
    (cmpENDet (cmpEOfDet e)).trans s hs =
    (match cmpELookupFirst e.table (s, hs) with
     | some out => [out]
     | none => []) := by
  rw [cmpENDetTrans,
      show (cmpEOfDet e).table = e.table.map (fun entry => (entry.1, [entry.2])) from rfl,
      cmpELookupFirstGroupSingletonMap]

-- CEP:WHAT: The branch tape-count helper of the committed nondeterministic step: every branch configuration of a nonempty-tape configuration keeps at least one tape.
-- CEP:WHY: the acceptance induction below applies its hypothesis at every branch of the reached configuration, so the nonempty-tape side condition must be transported into the branches; the committed step's length filter admits only branches whose action list matches the tape count, and cmpApplyActsLength of Run.lean preserves that count, so the helper is one filter-membership and one tape-count transport; it is stated for every committed nondeterministic machine because the induction runs on the committed conversion's steps, not on any explicit-machine-specific notion.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpNStep of Machine.lean; List.mem_filter and List.mem_map of Lean 4 core; cmpApplyActsLength of PrnCore.Complexity.Run.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetAcceptsEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpNStepBranchTapes (m : CmpNMachine) (c c' : CmpConfig) (hne : 1 ≤ c.tapes.length)
    (hmem : c' ∈ cmpNStep m c) : 1 ≤ c'.tapes.length := by
  simp only [cmpNStep] at hmem
  split at hmem
  · exact absurd hmem (by simp)
  · rw [List.mem_map] at hmem
    obtain ⟨b, hbmem, hbeq⟩ := hmem
    rw [List.mem_filter] at hbmem
    have hlen : b.2.length = c.tapes.length := by
      simpa using hbmem.2
    subst hbeq
    have hcount : (cmpApplyActs b.2 c.tapes).length = c.tapes.length :=
      cmpApplyActsLength b.2 c.tapes hlen
    show 1 ≤ (cmpApplyActs b.2 c.tapes).length
    omega

-- CEP:WHAT: The step-sequence equality: over every configuration with at least one tape, the converted explicit machine's step list equals the committed conversion applied to the deterministic wrapper.
-- CEP:WHY: the acceptance bridge below is this equality composed with NTIME.lean's own cmpOfDetVerdictIff, so the explicit model pays no duplicated induction: at a table hit both machines branch on the same first-matching output (the singleton lookup law), and at a table miss the converted machine's empty branch list matches the committed conversion's default pair filtered out by the length guard (the empty action list against the nonempty tape list), which is exactly where the nonempty-tape side condition earns its place; the equality is stated per configuration and consumed by the fuel induction of the acceptance equality, never as an unguarded step law.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEOfDetTransEq and cmpEDetTrans of this module; the committed cmpNStep's guard and length filter of Machine.lean; cmpOfDet's singleton transition of Machine.lean.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetAcceptsEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpEOfDetStepEq (e : CmpEMachine) (c : CmpConfig) (hne : 1 ≤ c.tapes.length) :
    cmpNStep (cmpENDet (cmpEOfDet e)) c = cmpNStep (cmpOfDet (cmpEDet e)) c := by
  simp only [cmpNStep]
  rw [show (cmpENDet (cmpEOfDet e)).acceptState = e.acceptState from rfl,
      show (cmpENDet (cmpEOfDet e)).rejectState = e.rejectState from rfl,
      show (cmpOfDet (cmpEDet e)).acceptState = e.acceptState from rfl,
      show (cmpOfDet (cmpEDet e)).rejectState = e.rejectState from rfl]
  by_cases hguard : c.state = e.acceptState ∨ c.state = e.rejectState
  · rw [ite_eq_left hguard, ite_eq_left hguard]
  · rw [ite_eq_right hguard, ite_eq_right hguard]
    have htransN := cmpEOfDetTransEq e c.state (c.tapes.map (fun t => t.head))
    have htransD2 := cmpEDetTrans e c.state (c.tapes.map (fun t => t.head))
    cases hlook : cmpELookupFirst e.table (c.state, c.tapes.map (fun t => t.head)) with
    | none =>
        simp only [hlook] at htransN htransD2
        rw [htransN,
            show (cmpOfDet (cmpEDet e)).trans c.state (c.tapes.map (fun t => t.head)) =
              [(cmpEDet e).trans c.state (c.tapes.map (fun t => t.head))] from rfl,
            htransD2]
        have h0 : ¬ ((c.state, ([] : List (CmpSymm × CmpDir))).2.length = c.tapes.length) := by
          simp only [List.length_nil]
          omega
        simp only [List.filter, decide_eq_false h0, List.map]
    | some out =>
        simp only [hlook] at htransN htransD2
        rw [htransN,
            show (cmpOfDet (cmpEDet e)).trans c.state (c.tapes.map (fun t => t.head)) =
              [(cmpEDet e).trans c.state (c.tapes.map (fun t => t.head))] from rfl,
            htransD2]

-- CEP:WHAT: The membership-based any congruence helper: two Boolean predicates that agree on every member of a list give the same any fold over that list.
-- CEP:WHY: the acceptance equality's induction applies its hypothesis only at the branches of the reached configuration (the nonempty-tape side condition holds there, not everywhere), so the pointwise congruence must be membership-based rather than the core's unbounded List.any_congr; the helper is the structural induction over the list with one member-transport per cons, and it is stated for an arbitrary type and predicates because it is pure list algebra with no machine content.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.any_cons, List.mem_cons_self, and List.mem_cons_of_mem of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetAcceptsEq.
-- CEP:SECURITY: no untrusted input.
theorem cmpListAnyMemberCongr {α : Type} (l : List α) (p q : α → Bool) :
    (∀ x ∈ l, p x = q x) → l.any p = l.any q := by
  induction l with
  | nil => intro _; rfl
  | cons a rest ih =>
      intro h
      simp only [List.any_cons]
      rw [h a (by simp),
          ih (fun x hx => h x (by simp [hx]))]

-- CEP:WHAT: The acceptance equality: over every configuration with at least one tape, the converted explicit machine's fueled acceptance equals the committed conversion's fueled acceptance of the deterministic wrapper, at every fuel.
-- CEP:WHY: the fuel induction transports the per-configuration step-sequence equality through the whole run: the named-state guards agree because both machines copy the explicit record's states, the stepping case rewrites the two step lists into one through cmpEOfDetStepEq, and every branch of that shared list keeps the nonempty-tape side condition through cmpNStepBranchTapes, so the induction hypothesis applies at every branch; the zero-fuel case reads the two accept states, which are the explicit record's own on both machines by construction, so the case is reflexivity.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEOfDetStepEq, cmpNStepBranchTapes, and cmpListAnyMemberCongr of this module; the named-state guard order shared by the committed semantics.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEOfDetVerdictIff.
-- CEP:SECURITY: no untrusted input.
theorem cmpEOfDetAcceptsEq (e : CmpEMachine) (t : Nat) (c : CmpConfig)
    (hne : 1 ≤ c.tapes.length) :
    cmpNAcceptsFrom (cmpENDet (cmpEOfDet e)) t c =
    cmpNAcceptsFrom (cmpOfDet (cmpEDet e)) t c := by
  induction t generalizing c with
  | zero => rfl
  | succ t ih =>
      simp only [cmpNAcceptsFrom]
      rw [show (cmpENDet (cmpEOfDet e)).acceptState = e.acceptState from rfl,
          show (cmpOfDet (cmpEDet e)).acceptState = e.acceptState from rfl,
          show (cmpENDet (cmpEOfDet e)).rejectState = e.rejectState from rfl,
          show (cmpOfDet (cmpEDet e)).rejectState = e.rejectState from rfl]
      by_cases hacc : c.state = e.acceptState
      · rw [ite_eq_left hacc, ite_eq_left hacc]
      · by_cases hrej : c.state = e.rejectState
        · rw [ite_eq_right hacc, ite_eq_right hacc, ite_eq_left hrej, ite_eq_left hrej]
        · rw [ite_eq_right hacc, ite_eq_right hacc, ite_eq_right hrej, ite_eq_right hrej,
              cmpEOfDetStepEq e c hne]
          exact cmpListAnyMemberCongr _ _ _
            (fun c' hc'mem =>
              ih c' (cmpNStepBranchTapes (cmpOfDet (cmpEDet e)) c c' hne hc'mem))

-- CEP:WHAT: The conversion's initial-configuration identity: the converted machine's initial configuration on an input word is the deterministic wrapper's own.
-- CEP:WHY: the inclusion proof transports the bridge to the machines' initial configurations, and the conversion copies every field, so the two placement rules of Machine.lean produce the same configuration by construction; stating the identity as a theorem keeps the transport one rewrite, exactly as NTIME.lean's own identity does for the committed records.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the two initial-configuration definitions of PrnCore.Complexity.Machine.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEPSubsetENP.
-- CEP:SECURITY: no untrusted input.
theorem cmpEOfDetInitialConfig (e : CmpEMachine) (x : CmpWord) :
    cmpNInitialConfig (cmpENDet (cmpEOfDet e)) x = cmpInitialConfig (cmpEDet e) x := rfl

-- CEP:WHAT: The conversion's acceptance bridge: over every configuration with at least one tape, the converted explicit machine accepts within a fuel exactly when the deterministic wrapper's fueled verdict from that configuration is acceptance.
-- CEP:WHY: the explicit twin of NTIME.lean's cmpOfDetVerdictIff and the inclusion's whole content: the acceptance equality transports the converted machine's acceptance to the committed conversion's, and NTIME.lean's own bridge transports that to the deterministic wrapper's verdict, so the explicit bridge is the composition of the two committed-proved laws with no duplicated induction and no hidden simulation argument; the nonempty-tape side condition is the honest price of the missing-entry halt convention, and every initial configuration satisfies it by cmpInitialConfigTapesNonempty.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEOfDetAcceptsEq of this module; cmpOfDetVerdictIff of PrnCore.Complexity.NTIME.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEPSubsetENP.
-- CEP:SECURITY: no untrusted input.
theorem cmpEOfDetVerdictIff (e : CmpEMachine) (t : Nat) (c : CmpConfig)
    (hne : 1 ≤ c.tapes.length) :
    cmpNAcceptsFrom (cmpENDet (cmpEOfDet e)) t c = true ↔
    cmpDetVerdict (cmpEDet e) t c = some true := by
  rw [cmpEOfDetAcceptsEq e t c hne,
      cmpOfDetVerdictIff (cmpEDet e) t c]

/- Section 4: the explicit time classes, the campaign questions, and the embedding (plan.md sections 3.1 and 3.2, revision 1.2). -/

-- CEP:WHAT: The explicit deterministic time class: the language L is in the explicit DTIME of the bound f when some explicit machine's wrapper reaches a verdict within f of the input length on every input and accepts exactly the members of L.
-- CEP:WHY: the campaign's classes move to the explicit machines by the model repair, and the wrapper form is what reuses the whole committed machinery: this is cmpInDTIME of Time.lean with the machine existential ranging over the wrappers, so the halting conjunct keeps its total worst-case reading, the acceptance conjunct keeps its iff form, and every Time.lean law about verdicts applies to the witnesses unchanged.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: the fueled verdict of Verdict.lean read through the wrapper; the input length of Word.lean.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorems cmpInEDTIMEDomination and cmpInEDTIMESubsetDTIME.
-- CEP:SECURITY: no untrusted input.
def cmpInEDTIME (L : CmpWord → Prop) (f : Nat → Nat) : Prop :=
  ∃ e : CmpEMachine,
    (∀ x : CmpWord,
      (cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x)).isSome = true) ∧
    (∀ x : CmpWord,
      cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x) = some true ↔ L x)

-- CEP:WHAT: The explicit nondeterministic time class: the language L is in the explicit NTIME of the bound f when some explicit nondeterministic machine's wrapper accepts within f of the input length exactly on the members of L.
-- CEP:WHY: the nondeterministic twin of the class, over the wrapper's existential acceptance, so the plan.md section 3.2 requirement of existential acceptance over valid computation branches is inherited from the committed semantics and the finiteness of the explicit branch groups keeps the acceptance search bounded per configuration.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: cmpNAcceptsFrom of Verdict.lean read through the wrapper.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInENTIMESubsetNTIME.
-- CEP:SECURITY: no untrusted input.
def cmpInENTIME (L : CmpWord → Prop) (f : Nat → Nat) : Prop :=
  ∃ e : CmpENMachine, ∀ x : CmpWord,
    cmpNAcceptsFrom (cmpENDet e) (f (cmpWordLength x)) (cmpNInitialConfig (cmpENDet e) x) = true ↔ L x

-- CEP:WHAT: The explicit class P: the union over the explicit polynomial bounds of the c times (n plus one) to the k form.
-- CEP:WHY: plan.md section 3.1 defines P as the union of the deterministic time classes over the polynomial bounds; after the model repair this union over the explicit machines is the campaign's live P, with the explicit bound convention of the function-record class kept (a single uniform polynomial every input consumes, the wave 1 review finding's discipline).
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: cmpInEDTIME above; the explicit bound convention shared with the function-record class.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInEPWitness.
-- CEP:SECURITY: no untrusted input.
def cmpInEP (L : CmpWord → Prop) : Prop :=
  ∃ c k : Nat, cmpInEDTIME L (fun n => c * (n + 1) ^ k)

-- CEP:WHAT: The explicit class NP: the union over the explicit polynomial bounds, the nondeterministic twin.
-- CEP:WHY: plan.md section 3.2 defines NP as the union of the nondeterministic time classes over the polynomial bounds; the explicit union is the campaign's live NP, with the same explicit bound form so the two classes of the live question differ only in the machine model, never in the bound convention.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: cmpInENTIME above.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInENPWitness.
-- CEP:SECURITY: no untrusted input.
def cmpInENP (L : CmpWord → Prop) : Prop :=
  ∃ c k : Nat, cmpInENTIME L (fun n => c * (n + 1) ^ k)

-- CEP:WHAT: The campaign question over the explicit classes: P equals NP when every language in the explicit NP is in the explicit P.
-- CEP:WHY: plan.md section 1 fixes the P versus NP question as the campaign's terminal objective, and the model repair moves the live formal carrier of that question to the explicit classes, where the transition reading cannot hide computation in a function body and the question means what plan.md section 1 says; naming the explicit proposition keeps the eventual resolution (or a separation witness) anchored to the repaired definitions and to no other model, and the record and the plan amendment cite this name as the live question from revision 1.2 on.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition.
-- CEP:ASSUMES: cmpInENP and cmpInEP of this module.
-- CEP:COST: constant.
-- CEP:EVIDENCE: lake env lean on this module in CI; zero unproven obligations.
-- CEP:SECURITY: no untrusted input.
def cmpEPEqualsNP : Prop :=
  ∀ L : CmpWord → Prop, cmpInENP L → cmpInEP L

-- CEP:WHAT: The separation proposition over the explicit classes: there is a language in the explicit NP outside the explicit P.
-- CEP:WHY: plan.md section 1 fixes the second terminal outcome, and the explicit twin of PEqualsNP.lean's cmpPDiffersNP states it over the repaired classes so both terminal shapes of the live question are carried by explicit definitions; the explicit inclusion below keeps the statement's nonemptiness conditions honest exactly as the function-record twin does.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition.
-- CEP:ASSUMES: cmpInENP and cmpInEP of this module; cmpEPSubsetENP below.
-- CEP:COST: constant.
-- CEP:EVIDENCE: theorem cmpEPSubsetENP.
-- CEP:SECURITY: no untrusted input.
def cmpEPDiffersNP : Prop :=
  ∃ L : CmpWord → Prop, cmpInENP L ∧ ¬ cmpInEP L

-- CEP:WHAT: The explicit P witness theorem: a language in the explicit P has an explicit polynomial deterministic time bound, with the constant and the exponent.
-- CEP:WHY: the class membership hides the witness behind the existential; the unpacking gives the later constructions direct access to the explicit bound and the machine without unfolding the class definition at every use, the explicit twin of Time.lean's cmpInPWitness.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInEP as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEPWitness (L : CmpWord → Prop) (hmem : cmpInEP L) :
    ∃ c k : Nat, cmpInEDTIME L (fun n => c * (n + 1) ^ k) := hmem

-- CEP:WHAT: The explicit NP witness theorem: a language in the explicit NP has an explicit polynomial nondeterministic time bound, with the constant and the exponent.
-- CEP:WHY: the nondeterministic counterpart of the P witness theorem, one definitional unpacking for the verifier and SAT constructions of the later waves.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInENP as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInENPWitness (L : CmpWord → Prop) (hmem : cmpInENP L) :
    ∃ c k : Nat, cmpInENTIME L (fun n => c * (n + 1) ^ k) := hmem

-- CEP:WHAT: The explicit DTIME bound domination theorem: a language in the explicit DTIME of a bound f is in the explicit DTIME of every bound g that pointwise dominates f.
-- CEP:WHY: plan.md section 7.2 requires the time bound monotonicity results; the same explicit machine witnesses the dominating bound in both conjuncts, and the proof transports the wrapper's reached verdicts through Time.lean's own witness extraction and domination law, so the class-level law of the repaired model is exactly the committed law applied to the wrapper, re-proved once here so the explicit class carries its own named domination theorem for the later bound adjustments.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; the theorem is a full proof.
-- CEP:ASSUMES: cmpDetVerdictIsSomeWitness and cmpDetVerdictDominate of PrnCore.Complexity.Time; the acceptance iff of the membership witness.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEDTIMEDomination (L : CmpWord → Prop) (f g : Nat → Nat)
    (hmem : cmpInEDTIME L f) (hle : ∀ n, f n ≤ g n) : cmpInEDTIME L g := by
  obtain ⟨e, hhalt, hiff⟩ := hmem
  refine ⟨e, ?_, ?_⟩
  · intro x
    obtain ⟨v, hv⟩ :=
      cmpDetVerdictIsSomeWitness (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x)
        (hhalt x)
    rw [cmpDetVerdictDominate (cmpEDet e) (f (cmpWordLength x)) (g (cmpWordLength x))
      (hle (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x) v hv]
    rfl
  · intro x
    constructor
    · intro h
      obtain ⟨v, hv⟩ :=
        cmpDetVerdictIsSomeWitness (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x)
          (hhalt x)
      have hvg : cmpDetVerdict (cmpEDet e) (g (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x)
          = some v :=
        cmpDetVerdictDominate (cmpEDet e) (f (cmpWordLength x)) (g (cmpWordLength x))
          (hle (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x) v hv
      rw [hvg] at h
      have hv' : v = true := Option.some.inj h
      rw [hv'] at hv
      exact (hiff x).mp hv
    · intro h
      exact cmpDetVerdictDominate (cmpEDet e) (f (cmpWordLength x)) (g (cmpWordLength x))
        (hle (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x) true ((hiff x).mpr h)

-- CEP:WHAT: The explicit successor bound corollary: a language in the explicit DTIME of a bound f is in the explicit DTIME of the bound that adds one to f.
-- CEP:WHY: the one-line bookkeeping consequence the later encoding constructions consume, named for the explicit class exactly as Time.lean names it for the committed class.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInEDTIMEDomination of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEDTIMESuccBound (L : CmpWord → Prop) (f : Nat → Nat) (hmem : cmpInEDTIME L f) :
    cmpInEDTIME L (fun n => f n + 1) :=
  cmpInEDTIMEDomination L f (fun n => f n + 1) hmem (fun n => by omega)

-- CEP:WHAT: The unpacked explicit decision predicate: the explicit machine e's wrapper decides the language L within the bound f, the two conjuncts of cmpInEDTIME with the machine fixed.
-- CEP:WHY: the owner's solution requirement is stated over one machine meeting two bounds (a quadratic worst case and a constant best case), so the explicit restatement of the requirement in Requirement.lean needs the unpacked form exactly as the function-record requirement needed cmpDecidesIn; the class bridge below proves the two readings the same statement, so nothing is restated that the class layer does not guarantee.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: the fueled verdict of Verdict.lean through the wrapper; the input length of Word.lean.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInEDTIMEIffDecidesEIn.
-- CEP:SECURITY: no untrusted input.
def cmpEDecidesIn (e : CmpEMachine) (L : CmpWord → Prop) (f : Nat → Nat) : Prop :=
  (∀ x : CmpWord,
    (cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x)).isSome = true) ∧
  (∀ x : CmpWord,
    cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x) = some true ↔ L x)

-- CEP:WHAT: The class bridge law: a language is in the explicit DTIME of the bound f exactly when some explicit machine's wrapper decides it within f.
-- CEP:WHY: the explicit twin of Requirement.lean's cmpInDTIMEIffDecidesIn: the class layer's existential and the unpacked predicate's form are provably the same statement, so the requirement and the class layer can never silently mix two conventions.
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the two statements ever diverge, which is the point: the bridge is definitional.
-- CEP:ASSUMES: cmpInEDTIME and cmpEDecidesIn of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEDTIMEIffDecidesEIn (L : CmpWord → Prop) (f : Nat → Nat) :
    cmpInEDTIME L f ↔ ∃ e : CmpEMachine, cmpEDecidesIn e L f := by
  constructor
  · intro h
    obtain ⟨e, hhalt, hiff⟩ := h
    exact ⟨e, hhalt, hiff⟩
  · intro h
    obtain ⟨e, hhalt, hiff⟩ := h
    exact ⟨e, hhalt, hiff⟩

-- CEP:WHAT: The explicit member acceptance theorem: if L is in the explicit DTIME of the bound f and x is a member, then some explicit machine's wrapper accepts x within f of the input length.
-- CEP:WHY: the consumption interface between the explicit class layer and the concrete constructions of the later waves, the explicit twin of Time.lean's cmpInDTIMEAcceptsMember.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the acceptance iff of the explicit membership witness.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEDTIMEAcceptsMember (L : CmpWord → Prop) (f : Nat → Nat)
    (hmem : cmpInEDTIME L f) (x : CmpWord) (hx : L x) :
    ∃ e : CmpEMachine,
      cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpInitialConfig (cmpEDet e) x) = some true := by
  obtain ⟨e, _, hiff⟩ := hmem
  exact ⟨e, (hiff x).mpr hx⟩

-- CEP:WHAT: The explicit nondeterministic member acceptance theorem: if L is in the explicit NTIME of the bound f and x is a member, then some explicit nondeterministic machine's wrapper accepts x within f of the input length.
-- CEP:WHY: the nondeterministic counterpart, the interface the verifier constructions of the next wave consume on the completeness side.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the acceptance iff of the explicit NTIME membership witness.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInENTIMEAcceptsMember (L : CmpWord → Prop) (f : Nat → Nat)
    (hmem : cmpInENTIME L f) (x : CmpWord) (hx : L x) :
    ∃ e : CmpENMachine,
      cmpNAcceptsFrom (cmpENDet e) (f (cmpWordLength x)) (cmpNInitialConfig (cmpENDet e) x) = true := by
  obtain ⟨e, hiff⟩ := hmem
  exact ⟨e, (hiff x).mpr hx⟩

/- Section 5: the embedding of the explicit classes into the function-record classes. -/

-- CEP:WHAT: The deterministic embedding: every explicit deterministic time membership is a function-record deterministic time membership, witnessed by the wrapper itself.
-- CEP:WHY: the wrapper is a committed machine record, so the explicit class is contained in the committed class by the identity of the witnessing machine; the containment keeps the function-record results of waves 1 through 3 meaningful (they apply to every explicit machine through the wrapper) while the finding of the wave explains why the reverse containment is the degenerate direction the campaign no longer trusts to carry the question.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the wrapper cmpEDet is a committed machine record by construction.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEDTIMESubsetDTIME (L : CmpWord → Prop) (f : Nat → Nat)
    (hmem : cmpInEDTIME L f) : cmpInDTIME L f := by
  obtain ⟨e, hhalt, hiff⟩ := hmem
  exact ⟨cmpEDet e, hhalt, hiff⟩

-- CEP:WHAT: The nondeterministic embedding: every explicit nondeterministic time membership is a function-record nondeterministic time membership, witnessed by the wrapper itself.
-- CEP:WHY: the nondeterministic twin of the deterministic embedding, same wrapper identity.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: the wrapper cmpENDet is a committed nondeterministic machine record by construction.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInENTIMESubsetNTIME (L : CmpWord → Prop) (f : Nat → Nat)
    (hmem : cmpInENTIME L f) : cmpInNTIME L f := by
  obtain ⟨e, hiff⟩ := hmem
  exact ⟨cmpENDet e, hiff⟩

-- CEP:WHAT: The class P embedding: every explicit P membership is a function-record P membership.
-- CEP:WHY: the same bound and machine transport through the deterministic embedding, so the class-level containment holds with the same constants and exponent.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInEDTIMESubsetDTIME of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInEPSubsetP (L : CmpWord → Prop) (hmem : cmpInEP L) : cmpInP L := by
  obtain ⟨c, k, hmem'⟩ := hmem
  exact ⟨c, k, cmpInEDTIMESubsetDTIME L (fun n => c * (n + 1) ^ k) hmem'⟩

-- CEP:WHAT: The class NP embedding: every explicit NP membership is a function-record NP membership.
-- CEP:WHY: the nondeterministic class-level twin of the P embedding.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInENTIMESubsetNTIME of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInENPSubsetNP (L : CmpWord → Prop) (hmem : cmpInENP L) : cmpInNP L := by
  obtain ⟨c, k, hmem'⟩ := hmem
  exact ⟨c, k, cmpInENTIMESubsetNTIME L (fun n => c * (n + 1) ^ k) hmem'⟩

/- Section 6: the explicit P subset NP inclusion (plan.md section 14 step 7 over the explicit classes). -/

-- CEP:WHAT: The explicit P subset NP inclusion: every language in the explicit P is in the explicit NP, witnessed by the deterministic explicit machine's singleton-group conversion.
-- CEP:WHY: the first class relation of the live question over the repaired classes: the single-group reading of a deterministic explicit machine preserves acceptance exactly, by the conversion's acceptance bridge over the nonempty-tape configurations every run lives in, so the inclusion is the explicit twin of PEqualsNP.lean's cmpPSubsetNP with no hidden simulation argument; stating and proving it here also guards the model repair (an explicit-model restatement that could not reproduce the classical inclusion would itself be a defect of the repair, and the kernel now checks it cannot).
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the bridge ever distinguishes the single-group machine from the deterministic machine, which is the point: the inclusion is exactly the bridge.
-- CEP:ASSUMES: cmpEOfDetVerdictIff, cmpEOfDetInitialConfig, and cmpInitialConfigTapesNonempty of this module; the classes of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpEPSubsetENP (L : CmpWord → Prop) (h : cmpInEP L) : cmpInENP L := by
  obtain ⟨c, k, htime⟩ := h
  obtain ⟨e, _hhalts, hiff⟩ := htime
  refine ⟨c, k, cmpEOfDet e, fun x => ?_⟩
  have hne : 1 ≤ (cmpInitialConfig (cmpEDet e) x).tapes.length :=
    cmpInitialConfigTapesNonempty (cmpEDet e) x
  have hbridge : cmpNAcceptsFrom (cmpENDet (cmpEOfDet e)) (c * (cmpWordLength x + 1) ^ k)
      (cmpInitialConfig (cmpEDet e) x) = true ↔
      cmpDetVerdict (cmpEDet e) (c * (cmpWordLength x + 1) ^ k)
        (cmpInitialConfig (cmpEDet e) x) = some true :=
    cmpEOfDetVerdictIff e (c * (cmpWordLength x + 1) ^ k) (cmpInitialConfig (cmpEDet e) x) hne
  rw [cmpEOfDetInitialConfig e x]
  constructor
  · intro hacc
    exact (hiff x).mp (hbridge.mp hacc)
  · intro hmem
    exact hbridge.mpr ((hiff x).mpr hmem)

/- CEP:FILE: formal/PrnCore/Complexity/Marked.lean
CEP:WHAT: The marked placement repair of the P versus NP campaign (wave 5, the input conformance amendment of plan revision 1.3): the self delimiting marked word form cmpMark (each input bit carried as one true marker symbol followed by the bit itself, so the marked form of a word is a sequence of two symbol blocks whose starts are true and whose end is the first even position blank; the module kernel checks the form's length law, its block invariant, and the unmark decode with its round trip law, and the constant patience end detection is the invariant's informal reading, to be kernel checked by the constructions of the restated obligation that consumes it), the marked initial configuration placements for both machine records (the input tape carries the marked form of the input word, the blank tape count convention unchanged), the marked time classes cmpInMDTIME and cmpInMNTIME with their polynomial unions cmpInMP and cmpInMNP, the live campaign questions over the marked classes cmpMPEqualsNP and cmpMPDiffersNP, the marked witness unpackings, the marked P subset NP inclusion cmpMPSubsetMNP (the wave 4 conversion machinery rerun over the marked placements), the unmark decode cmpUnmark with its round trip law cmpUnmarkMark, and the repair demonstration: the empty word language, refuted as an explicit NP member by Degeneracy.lean's cmpEmptyWordNotInENP (the raw placement cannot distinguish the empty word from the word of one blank), is decided by a one symbol marked machine at constant fuel (the marked form of the empty word is the empty word, whose blank first cell is exactly the end marker, while every nonempty word's marked form starts with the true marker), and the composite witness cmpEmptyWordRepairWitness carries both facts as one kernel checked statement (the marked membership and the raw non membership), whose reading is that the marked placement decides a language the raw placement provably cannot, at the empty word witness.
CEP:WHY: the wave 5 finding (Degeneracy.lean, recorded as the ledger entry PVNP-M-002 of the PRN repository's campaign record docs/campaign.md) closed the recorded verifier to machine direction over the raw classes with a kernel checked refutation, and the campaign's own acceptance standard (plan.md section 7.9, the wave 4 precedent) forbids riding a degeneracy: the honest move is the repair, and the repair must make the input's boundary available to the machine semantics, because the refuted construction needed exactly that (the pair encoding contains the input, whose end is content undetectable when the input is placed raw). The marked placement is the smallest repair that does so without touching the committed tape semantics, the machine records, or the fueled verdicts: the placement function cmpInitialTape is reused unchanged, only the placed word becomes the marked form; the marked form is a fixed linear encoding of the input (exactly two cells per input bit), so every resource bound stated over the raw input length (the class definitions keep cmpWordLength x as the bound parameter) composes with the linear growth through the constant and exponent inflation the polynomial classes already permit, and the campaign's fuel convention never changes. The self delimiting shape is what the SAT language layer (the open obligation the record restates over the marked classes) was already required to declare by the wave 4 record's honest bound, so the repair pulls that convention to the model level where every language of the campaign can consume it, and the record's restated verifier equivalence obligation (both directions, over the marked classes and the pinned verifier class) is declared mechanizable, and the record's construction sketch carries the discipline that makes it so: never write left of the input's start on the input tape, write every self authored work region in the parity aligned marked form (a true marker at each even offset) or on the remaining tapes, track the block parity in the finite state, and rewind by the even position scan whose boundary shapes are content distinguishable under the discipline; the raw placed machine provably cannot delimit its input (the finding's closure theorems), so the capability separates the placements in the record, while the constructions themselves remain the next waves' declared obligation, never a landed fact. The module makes no P versus NP claim in either direction: both marked questions stay open mathematics, and no marked class is claimed inhabited beyond the languages the module itself constructs witnesses for (the empty word language).
CEP:CLASS: FV-0
CEP:STATUS: complete
CEP:FAILURE: Every theorem is a full proof; a failing check here is a build failure. The class definitions are proposition definitions, no obligations; the empty word witness is a machine construction with its laws, and the inclusion is a full proof over the wave 4 bridge. No theorem here claims any resolution of the campaign question, and none may (that is the plan.md section 7.9 standard's exclusive right).
CEP:ASSUMES: Lean 4 core only (toolchain pinned in lean-toolchain); imports PrnCore.Complexity.Explicit (the explicit machines, the conversion machinery, and the wave 4 acceptance bridge), PrnCore.Complexity.Degeneracy (the refuted direction's witness theorem, for the composite repair statement), PrnCore.Complexity.Time (the class shape convention the marked classes mirror), PrnCore.Complexity.Verdict (the fueled semantics the marked placements feed), and through these the whole committed machine semantics. The marked form's growth is exactly two cells per input bit (the cmpMarkLength law), the marked placement reuses cmpInitialTape unchanged, the class bounds keep the raw input length as their parameter (cmpWordLength x, never the marked length), the empty word marker machine uses the constants c equal one and k equal zero so its fuel is constant one, and the composite repair witness cites Degeneracy.lean's non membership theorem by name.
CEP:COST: compile-time only.
CEP:EVIDENCE: lake env lean PrnCore/Complexity/Marked.lean in CI; zero unproven obligations.
CEP:SECURITY: no untrusted input; pure mathematics.
CEP:FV-CLASS: FV-0
CEP:FV-PROVER: Lean 4 (leanprover/lean4:v4.37.0, pinned)
CEP:FV-SCRIPT: formal/PrnCore/Complexity/Marked.lean
CEP:FV-SORRY-COUNT: 0
CEP:FV-AXIOMS: none declared; the proofs inherit only Lean's own logical foundation (propext, Classical.choice, Quot.sound) through core lemmas, and no proof bridge constant is used.
CEP:FV-REFINEMENT: none; the Lean development is the artifact itself, with no extracted or hand written executable counterpart to refine.
-/

import PrnCore.Complexity.Explicit
import PrnCore.Complexity.Degeneracy
import PrnCore.Complexity.Time
import PrnCore.Complexity.Verdict

/- Section 1: the marked word form (the self delimiting input convention). -/

-- CEP:WHAT: The marked bit block: the true marker symbol followed by the bit itself, the two cell block that carries one input bit in the marked form.
-- CEP:WHY: the input conformance amendment needs a self delimiting input convention whose end is content detectable with constant patience, and the true start of every block is the convention: inside a marked word every even position is true, so the first even position blank is the end of the input (a two cell patience), and the convention is one of the cheapest in the two symbol alphabet for separating an inner blank from the tape blank; the block is a plain word so the placement function consumes it unchanged.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total function on the binary symbol type.
-- CEP:ASSUMES: the binary symbol type CmpSymm of Word.lean.
-- CEP:COST: constant; two list cells per symbol.
-- CEP:EVIDENCE: theorem cmpMarkLength.
-- CEP:SECURITY: no untrusted input.
def cmpMarkBit (b : CmpSymm) : CmpWord :=
  [true, b]

-- CEP:WHAT: The marked word form: the concatenation of the marked blocks of the input's symbols, the self delimiting encoding the marked placements place on the input tape.
-- CEP:WHY: the placement repair places this form instead of the raw word: the form is a fixed linear encoding of the input (the length law below is exactly two per bit), it is unambiguous (the unmark decode recovers the input, the round trip law below), and its self delimiting shape (the block invariant below) is the reading the restated constructions and the SAT language layer will consume, with the end detection laws kernel checked by the wave that lands them; the definition is the campaign's established flatMap block shape (the Encoding.lean precedent).
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a total function.
-- CEP:ASSUMES: List.flatMap of Lean 4 core; the two symbol alphabet.
-- CEP:COST: linear in the word length.
-- CEP:EVIDENCE: theorems cmpMarkLength, cmpUnmarkMark, and cmpMarkInvariant.
-- CEP:SECURITY: no untrusted input.
def cmpMark (x : CmpWord) : CmpWord :=
  x.flatMap cmpMarkBit

-- CEP:WHAT: The empty word's marked form is the empty word.
-- CEP:WHY: the flatMap of the empty word is the empty word, and the corner matters twice below: the marked initial configuration of the empty word places the blank tape (the empty placement convention of Machine.lean), so the machine's first read is the blank false, which is exactly the end marker the empty input's marked form presents; the definitional equality keeps the repair demonstration's computation one glance.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definitional equality.
-- CEP:ASSUMES: cmpMark as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI (the empty word marker's verdict law reduces on this corner definitionally).
-- CEP:SECURITY: no untrusted input.
theorem cmpMarkEmpty : cmpMark cmpWordEmpty = cmpWordEmpty := rfl

-- CEP:WHAT: The cons law of the marked form: marking b :: x appends the block of b to the marking of x.
-- CEP:WHY: every induction over a marked word peels one block at a time, and stating the flatMap cons equation once through the campaign append (the Encoding.lean precedent) keeps those proofs one rewrite long.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: List.flatMap_cons of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorems cmpMarkLength and cmpUnmarkMark.
-- CEP:SECURITY: no untrusted input.
theorem cmpMarkCons (b : CmpSymm) (x : CmpWord) :
    cmpMark (b :: x) = cmpWordAppend (cmpMarkBit b) (cmpMark x) :=
  List.flatMap_cons

-- CEP:WHAT: The length law of the marked form: the marked word has exactly twice the length of the input.
-- CEP:WHY: the marked placement spends two tape cells per input bit, and the resource accounting of the marked classes composes this exact law with the polynomial bounds (the bounds keep the raw input length as their parameter, so the linear growth is absorbed by the constant and exponent inflation the polynomial form permits); the proof is the block induction with the two block shapes closed by linear arithmetic, mirroring cmpEncodeWordLength of Encoding.lean.
-- CEP:STATUS: complete
-- CEP:FAILURE: a failing proof is a build failure.
-- CEP:ASSUMES: cmpMarkCons and cmpWordLengthAppend; omega of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's repair entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpMarkLength (x : CmpWord) :
    cmpWordLength (cmpMark x) = 2 * cmpWordLength x := by
  induction x with
  | nil => rfl
  | cons b x ih =>
      rw [cmpMarkCons, cmpWordLengthAppend, ih]
      cases b with
      | false =>
          show 2 + 2 * cmpWordLength x = 2 * (cmpWordLength x + 1)
          omega
      | true =>
          show 2 + 2 * cmpWordLength x = 2 * (cmpWordLength x + 1)
          omega

-- CEP:WHAT: The structural block invariant of a marked word: the empty word satisfies it, a word headed by true with a second symbol extends it to the tail after those two symbols, and every other shape (a false head, or a lone dangling true) violates it.
-- CEP:WHY: the inductive form of the two facts that a marked word is a sequence of true started two symbol blocks, the marked twin of the block invariant of Encoding.lean; it is the record's machine checked statement of the marked convention's shape, and the end detectability claim the header makes (the first even position blank is the end) is the reading of this invariant a constant patience scan implements.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: none.
-- CEP:COST: linear in the word length.
-- CEP:EVIDENCE: theorem cmpMarkInvariant.
-- CEP:SECURITY: no untrusted input.
def cmpMarkedInvariant : CmpWord → Prop
  | [] => True
  | true :: _ :: rest => cmpMarkedInvariant rest
  | _ => False

-- CEP:WHAT: Marked words satisfy the structural block invariant.
-- CEP:WHY: the machine checked record of the marked convention's block structure, the companion of Encoding.lean's block theorem; the later SAT language layer's well formedness readings cite this name, exactly as the pair encoding's record cites cmpEncodeWordBlockInvariant.
-- CEP:STATUS: complete
-- CEP:FAILURE: a failing proof is a build failure.
-- CEP:ASSUMES: cmpMarkCons.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's repair entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpMarkInvariant (x : CmpWord) : cmpMarkedInvariant (cmpMark x) := by
  induction x with
  | nil => exact trivial
  | cons b x ih =>
      rw [cmpMarkCons]
      cases b with
      | false =>
          show cmpMarkedInvariant (cmpWordAppend (cmpMarkBit false) (cmpMark x))
          exact ih
      | true =>
          show cmpMarkedInvariant (cmpWordAppend (cmpMarkBit true) (cmpMark x))
          exact ih

-- CEP:WHAT: The unmark decode: reading a two symbol block as its second symbol and stopping at any other shape, the left inverse of the marked form.
-- CEP:WHY: the marked placement is a faithful encoding of the input only if the input is recoverable, and the round trip law below is the machine checked unambiguity statement the record needs to call the marked classes a placement of the campaign's input space; the decode is the structural twin of Encoding.lean's decoder with the block shape transposed to the true start convention.
-- CEP:STATUS: complete
-- CEP:FAILURE: Returns the empty word on any shape outside the block sequence (a false head or a dangling true); the total reading is the documented convention, and the round trip law never reads those shapes.
-- CEP:ASSUMES: structural recursion on the list.
-- CEP:COST: linear in the word length.
-- CEP:EVIDENCE: theorem cmpUnmarkMark.
-- CEP:SECURITY: no untrusted input.
def cmpUnmark : CmpWord → CmpWord
  | true :: b :: rest => b :: cmpUnmark rest
  | _ => []

-- CEP:WHAT: The round trip law: unmarking the marked form of a word returns the word.
-- CEP:WHY: the marked placement's faithfulness: the input is recoverable from what the machine semantics sees, so the marked classes still range over the campaign's input space (the raw words) and never over a new one; the induction peels one marked block per step, the block shape reduction one case per bit.
-- CEP:STATUS: complete
-- CEP:FAILURE: a failing proof is a build failure.
-- CEP:ASSUMES: cmpMarkCons.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's repair entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpUnmarkMark (x : CmpWord) : cmpUnmark (cmpMark x) = x := by
  induction x with
  | nil => rfl
  | cons b x ih =>
      rw [cmpMarkCons]
      cases b with
      | false =>
          show cmpUnmark (cmpWordAppend (cmpMarkBit false) (cmpMark x)) = false :: x
          rw [show cmpWordAppend (cmpMarkBit false) (cmpMark x) =
              true :: false :: cmpMark x from rfl]
          exact congrArg (fun r => false :: r) ih
      | true =>
          show cmpUnmark (cmpWordAppend (cmpMarkBit true) (cmpMark x)) = true :: x
          rw [show cmpWordAppend (cmpMarkBit true) (cmpMark x) =
              true :: true :: cmpMark x from rfl]
          exact congrArg (fun r => true :: r) ih

/- Section 2: the marked initial configurations (the placement repair). -/

-- CEP:WHAT: The marked initial configuration of a deterministic machine: the start state, the marked form of the input placed on the first tape by the unchanged placement function, and one blank tape per remaining slot.
-- CEP:WHY: the input conformance amendment in its smallest form: the committed placement function cmpInitialTape is reused unchanged (the empty word corner, the head position, the tape count convention all inherited), only the placed word is the marked form of the input, so the whole fueled semantics, its laws, and the wave 4 bridge machinery apply to the marked placements without any new semantics; the machine that reads the marked form sees the input's boundary as content (the first even position blank), which is exactly the capability the refuted construction needed and the raw placement withholds.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a structure instance.
-- CEP:ASSUMES: cmpInitialTape and cmpBlankTape of Machine.lean; cmpMark above; the state and tape count fields are the machine's own, so the wrappers of Explicit.lean carry the marked placement unchanged.
-- CEP:COST: linear in the input length (the marked form).
-- CEP:EVIDENCE: theorem cmpMInitialConfigTapesNonempty.
-- CEP:SECURITY: no untrusted input.
def cmpMInitialConfig (m : CmpMachine) (x : CmpWord) : CmpConfig :=
  { state := m.startState,
    tapes := cmpInitialTape (cmpMark x) :: List.replicate (m.tapeCount - 1) cmpBlankTape }

-- CEP:WHAT: The marked initial configuration of a nondeterministic machine: the same placement shape with the nondeterministic record.
-- CEP:WHY: the nondeterministic marked class needs its own placement definition because the two initial configuration definitions of Machine.lean are per record type; the shapes coincide with the deterministic one, which is what the conversion identity below states for the wrappers.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a structure instance.
-- CEP:ASSUMES: cmpNInitialConfig's placement convention; cmpMark above.
-- CEP:COST: linear in the input length (the marked form).
-- CEP:EVIDENCE: theorem cmpMNInitialConfigTapesNonempty.
-- CEP:SECURITY: no untrusted input.
def cmpMNInitialConfig (m : CmpNMachine) (x : CmpWord) : CmpConfig :=
  { state := m.startState,
    tapes := cmpInitialTape (cmpMark x) :: List.replicate (m.tapeCount - 1) cmpBlankTape }

-- CEP:WHAT: The deterministic marked placement's tape count law: the marked initial configuration always carries at least one tape.
-- CEP:WHY: the wave 4 acceptance bridge (cmpEOfDetVerdictIff) demands the nonempty tape side condition, and the marked placements must satisfy it exactly as the raw placements do (Explicit.lean's cmpInitialConfigTapesNonempty); the proof is the same cons and replicate shape.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpMInitialConfig as defined; List.length_cons of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpMPSubsetMNP.
-- CEP:SECURITY: no untrusted input.
theorem cmpMInitialConfigTapesNonempty (m : CmpMachine) (x : CmpWord) :
    1 ≤ (cmpMInitialConfig m x).tapes.length := by
  simp only [cmpMInitialConfig, List.length_cons]
  omega

-- CEP:WHAT: The nondeterministic marked placement's tape count law: the same statement for the nondeterministic placement.
-- CEP:WHY: the restated verifier equivalence's nondeterministic constructions (the marked machine side of the next waves' obligation) will need the bridge's side condition at the nondeterministic marked placement, so the twin is recorded now with its consumer named as the open obligation rather than as any theorem of this module (the marked inclusion discharges its side condition at the deterministic marked placement through cmpMInitialConfigTapesNonempty, and this module's proofs do not consume the twin).
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpMNInitialConfig as defined; List.length_cons of Lean 4 core.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the restated verifier equivalence obligation of the campaign record (the declared consumer); lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpMNInitialConfigTapesNonempty (m : CmpNMachine) (x : CmpWord) :
    1 ≤ (cmpMNInitialConfig m x).tapes.length := by
  simp only [cmpMNInitialConfig, List.length_cons]
  omega

-- CEP:WHAT: The conversion's marked initial configuration identity: the singleton group conversion of an explicit deterministic machine, wrapped nondeterministically, places the same marked initial configuration as the deterministic wrapper.
-- CEP:WHY: the marked inclusion transports the wave 4 machinery: the acceptance bridge is configuration relative, so the inclusion needs only the two placements to agree, and they agree by the field copies (the conversion and the wrapper share the named states and the tape count), the same definitional identity Explicit.lean states for the raw placements.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEOfDet and cmpEDet of Explicit.lean copy the fields, so the placements agree by construction.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpMPSubsetMNP.
-- CEP:SECURITY: no untrusted input.
theorem cmpMEOfDetInitialConfig (e : CmpEMachine) (x : CmpWord) :
    cmpMNInitialConfig (cmpENDet (cmpEOfDet e)) x = cmpMInitialConfig (cmpEDet e) x := rfl

/- Section 3: the marked time classes and the live campaign questions (plan revision 1.3). -/

-- CEP:WHAT: The marked deterministic time class: the language L is in the marked DTIME of the bound f when some explicit machine's wrapper reaches a verdict within f of the raw input length on every input from the marked placement, and its verdict is acceptance exactly on the members of L.
-- CEP:WHY: the marked twin of cmpInEDTIME of Explicit.lean: the two conjuncts keep the total worst case running time and the decided language separately auditable, the bound parameter stays the raw input length (cmpWordLength x, so the linear growth of the marked form is absorbed by the constant and exponent inflation the polynomial unions permit, never by changing the class convention), and the machine existential ranges over the explicit machines so the model conformance amendment of wave 4 is inherited unchanged.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: the fueled verdict read through the wrapper from the marked placement; the raw input length as the bound parameter.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpMPSubsetMNP.
-- CEP:SECURITY: no untrusted input.
def cmpInMDTIME (L : CmpWord → Prop) (f : Nat → Nat) : Prop :=
  ∃ e : CmpEMachine,
    (∀ x : CmpWord,
      (cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpMInitialConfig (cmpEDet e) x)).isSome = true) ∧
    (∀ x : CmpWord,
      cmpDetVerdict (cmpEDet e) (f (cmpWordLength x)) (cmpMInitialConfig (cmpEDet e) x) = some true ↔ L x)

-- CEP:WHAT: The marked nondeterministic time class: the language L is in the marked NTIME of the bound f when some explicit nondeterministic machine's wrapper accepts within f of the raw input length exactly on the members of L, from the marked placement.
-- CEP:WHY: the marked twin of cmpInENTIME of Explicit.lean: the existential acceptance over the finite branch lists is inherited from the committed semantics, the single iff states the acceptance law once, and the halting freedom of the nondeterministic model is kept explicit exactly as the raw class does.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: cmpNAcceptsFrom read through the wrapper from the marked placement; the raw input length as the bound parameter.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpMPSubsetMNP.
-- CEP:SECURITY: no untrusted input.
def cmpInMNTIME (L : CmpWord → Prop) (f : Nat → Nat) : Prop :=
  ∃ e : CmpENMachine, ∀ x : CmpWord,
    cmpNAcceptsFrom (cmpENDet e) (f (cmpWordLength x)) (cmpMNInitialConfig (cmpENDet e) x) = true ↔ L x

-- CEP:WHAT: The marked class P: the union over the explicit polynomial bounds of the marked deterministic time classes.
-- CEP:WHY: the live P of the campaign from plan revision 1.3 on: the union over the c times (n plus one) to the k bounds keeps the explicit polynomial convention (the wave 1 review finding's discipline, restated for the marked classes), and the raw input length stays the bound parameter so the class ranges over the campaign's original input space.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: cmpInMDTIME above; the explicit bound convention shared with every class of the campaign.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInMPWitness.
-- CEP:SECURITY: no untrusted input.
def cmpInMP (L : CmpWord → Prop) : Prop :=
  ∃ c k : Nat, cmpInMDTIME L (fun n => c * (n + 1) ^ k)

-- CEP:WHAT: The marked class NP: the union over the explicit polynomial bounds of the marked nondeterministic time classes.
-- CEP:WHY: the live NP of the campaign from plan revision 1.3 on: the nondeterministic twin of the marked P, with the same explicit bound form so the two classes of the live question differ only in the machine model, never in the bound convention.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a predicate.
-- CEP:ASSUMES: cmpInMNTIME above.
-- CEP:COST: constant per membership check.
-- CEP:EVIDENCE: theorem cmpInMNPWitness.
-- CEP:SECURITY: no untrusted input.
def cmpInMNP (L : CmpWord → Prop) : Prop :=
  ∃ c k : Nat, cmpInMNTIME L (fun n => c * (n + 1) ^ k)

-- CEP:WHAT: The live campaign question over the marked classes: P equals NP when every language in the marked NP is in the marked P.
-- CEP:WHY: plan.md section 1 fixes the P versus NP question as the campaign's terminal objective, and the input conformance amendment moves the live formal carrier of that question to the marked classes, where the machine semantics can see the input's boundary and the question means what the plan's semantic layer demands (the wave 4 amendment's own criterion, applied twice); naming the marked proposition keeps the eventual resolution anchored to the repaired definitions and to no other model, exactly as the explicit amendment did for the raw classes.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition.
-- CEP:ASSUMES: cmpInMNP and cmpInMP of this module.
-- CEP:COST: constant.
-- CEP:EVIDENCE: lake env lean on this module in CI; zero unproven obligations.
-- CEP:SECURITY: no untrusted input.
def cmpMPEqualsNP : Prop :=
  ∀ L : CmpWord → Prop, cmpInMNP L → cmpInMP L

-- CEP:WHAT: The separation proposition over the marked classes: there is a language in the marked NP outside the marked P.
-- CEP:WHY: the second terminal outcome's marked twin: both terminal shapes of the live question are carried by the repaired classes' own definitions, and the inclusion below keeps the statement's nonemptiness conditions honest exactly as its raw twin does.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a proposition.
-- CEP:ASSUMES: cmpInMNP and cmpInMP of this module; cmpMPSubsetMNP below.
-- CEP:COST: constant.
-- CEP:EVIDENCE: theorem cmpMPSubsetMNP.
-- CEP:SECURITY: no untrusted input.
def cmpMPDiffersNP : Prop :=
  ∃ L : CmpWord → Prop, cmpInMNP L ∧ ¬ cmpInMP L

-- CEP:WHAT: The marked P witness theorem: a language in the marked P has an explicit polynomial deterministic time bound, with the constant and the exponent.
-- CEP:WHY: the unpacking interface for the later marked constructions (the verifier equivalence and the SAT layer's membership obligations): the class membership hides the witness behind the existential, and the unpacking gives direct access without unfolding the class definition at every use, the marked twin of Explicit.lean's cmpInEPWitness.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInMP as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInMPWitness (L : CmpWord → Prop) (hmem : cmpInMP L) :
    ∃ c k : Nat, cmpInMDTIME L (fun n => c * (n + 1) ^ k) := hmem

-- CEP:WHAT: The marked NP witness theorem: the nondeterministic twin of the marked P witness theorem.
-- CEP:WHY: the nondeterministic counterpart, one definitional unpacking for the restated verifier constructions of the later waves.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInMNP as defined.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpInMNPWitness (L : CmpWord → Prop) (hmem : cmpInMNP L) :
    ∃ c k : Nat, cmpInMNTIME L (fun n => c * (n + 1) ^ k) := hmem

/- Section 4: the marked P subset NP inclusion (the wave 4 machinery over the marked placements). -/

-- CEP:WHAT: The marked P subset NP inclusion: every language in the marked P is in the marked NP, witnessed by the deterministic explicit machine's singleton group conversion.
-- CEP:WHY: the first class relation of the live question over the repaired classes: the wave 4 acceptance bridge is configuration relative, so it transports to the marked placements unchanged, and the inclusion is the conversion identity plus the bridge plus the class iffs, the same single bridge application as cmpEPSubsetENP with the marked placements in place of the raw ones; proving it here also guards the repair (a placement that could not reproduce the classical inclusion would itself be a defect of the repair, and the kernel now checks it cannot).
-- CEP:STATUS: complete
-- CEP:FAILURE: the proof fails if the bridge ever distinguishes the single group machine from the deterministic machine at a marked placement, which is the point: the inclusion is exactly the bridge.
-- CEP:ASSUMES: cmpEOfDetVerdictIff of Explicit.lean; cmpMInitialConfigTapesNonempty and cmpMEOfDetInitialConfig of this module (the side condition is discharged at the deterministic marked placement after the placement identity rewrite; the nondeterministic tape count twin is recorded for the open obligation and is not consumed here); the classes of this module.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: lake env lean on this module in CI.
-- CEP:SECURITY: no untrusted input.
theorem cmpMPSubsetMNP (L : CmpWord → Prop) (h : cmpInMP L) : cmpInMNP L := by
  obtain ⟨c, k, e, _, hiff⟩ := h
  refine ⟨c, k, cmpEOfDet e, fun x => ?_⟩
  have hne : 1 ≤ (cmpMInitialConfig (cmpEDet e) x).tapes.length :=
    cmpMInitialConfigTapesNonempty (cmpEDet e) x
  have hbridge : cmpNAcceptsFrom (cmpENDet (cmpEOfDet e)) (c * (cmpWordLength x + 1) ^ k)
      (cmpMInitialConfig (cmpEDet e) x) = true ↔
      cmpDetVerdict (cmpEDet e) (c * (cmpWordLength x + 1) ^ k)
        (cmpMInitialConfig (cmpEDet e) x) = some true :=
    cmpEOfDetVerdictIff e (c * (cmpWordLength x + 1) ^ k)
      (cmpMInitialConfig (cmpEDet e) x) hne
  rw [cmpMEOfDetInitialConfig e x]
  constructor
  · intro hacc
    exact (hiff x).mp (hbridge.mp hacc)
  · intro hmem
    exact hbridge.mpr ((hiff x).mpr hmem)

/- Section 5: the repair demonstration (the empty word witness). -/

-- CEP:WHAT: The empty word marker: the explicit machine with one tape, the start state zero, the accept state one, and the reject state two, whose two entry table reads the first cell under the head and steps to the accept state on the blank false and to the reject state on the marker true, writing nothing and moving nowhere.
-- CEP:WHY: the repair demonstration's machine: from the marked placement, the empty word's first cell is the blank (the marked form of the empty word is the empty word, so the placement's blank head is exactly the end marker), and every nonempty word's first cell is the true marker, so the one symbol reading decides the empty word language at constant fuel; the table is the marked twin of Degeneracy.lean's witness machine with the roles of the two head symbols swapped (the marker is true, the separator's true role moves to the input convention itself), and the two entry table covers both head symbols at the start state so the missing entry halt never fires from the marked placement.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a structure instance.
-- CEP:ASSUMES: the explicit machine record of Explicit.lean; the marked placement of the empty word is the blank tape.
-- CEP:COST: constant per run step.
-- CEP:EVIDENCE: theorem cmpEmptyWordInMP.
-- CEP:SECURITY: no untrusted input.
def cmpEmptyMarker : CmpEMachine where
  startState := 0
  acceptState := 1
  rejectState := 2
  tapeCount := 1
  table := [((0, [false]), (1, [(true, CmpDir.stay)])),
            ((0, [true]), (2, [(true, CmpDir.stay)]))]

-- CEP:WHAT: The empty word marker's verdict law on the empty word: at fuel one the wrapper's verdict on the marked placement of the empty word is acceptance.
-- CEP:WHY: the definitional computation of the repair demonstration's accepting case, stated alone so each law carries its own record, the campaign's one block per declaration discipline: the marked form of the empty word is the empty word, the placement's blank head is the end marker, and the table's false entry steps to the accept state.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definitional computation.
-- CEP:ASSUMES: cmpDetVerdict over the marked placement; the two entry table reduces on both head symbols.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEmptyWordInMP.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyMarkerVerdictEmpty :
    cmpDetVerdict (cmpEDet cmpEmptyMarker) 1
      (cmpMInitialConfig (cmpEDet cmpEmptyMarker) ([] : CmpWord)) = some true := rfl

-- CEP:WHAT: The empty word marker's verdict law on nonempty words: at fuel one the wrapper's verdict on the marked placement of every nonempty word is rejection.
-- CEP:WHY: the rejecting case of the same computation: every nonempty word's marked form starts with the true marker, and the table's true entry steps to the reject state.
-- CEP:STATUS: complete
-- CEP:FAILURE: none; a definitional computation.
-- CEP:ASSUMES: cmpMark's cons law (the marked form of a nonempty word starts with true).
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEmptyWordInMP.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyMarkerVerdictCons (b : CmpSymm) (r : CmpWord) :
    cmpDetVerdict (cmpEDet cmpEmptyMarker) 1
      (cmpMInitialConfig (cmpEDet cmpEmptyMarker) (b :: r)) = some false := rfl

-- CEP:WHAT: The empty word language is in the marked P: the class membership cmpInMP (fun x => x = cmpWordEmpty) is witnessed by the empty word marker at the constants c equal one and k equal zero, whose fuel is the constant one.
-- CEP:WHY: the repair demonstration: this is the language whose raw placement membership Degeneracy.lean refuted (the raw placement cannot distinguish the empty word from the word of one blank, so no raw machine decides it at any constants), and the marked placement decides it in one step, because the marked convention makes the input's end content detectable and the empty input's end is its start; the totality conjunct holds by the two verdict laws (the empty word and the nonempty words cover every input, and at the declared constants the fuel is the constant one), the acceptance iff holds by the same two laws read as the iff's two directions, and the bounded completeness side needs no witness material at all (the deterministic class carries no witness existential); the record cites this theorem and Degeneracy.lean's non membership together as the kernel checked content of the repair.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpInMP and cmpInMDTIME of this module; the two verdict laws above; the k equal zero collapse of the running time fuel to the constant one.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: theorem cmpEmptyWordRepairWitness.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyWordInMP : cmpInMP (fun x : CmpWord => x = cmpWordEmpty) := by
  refine ⟨1, 0, cmpEmptyMarker, ?_, ?_⟩
  · intro x
    cases x with
    | nil =>
        show (cmpDetVerdict (cmpEDet cmpEmptyMarker) 1
          (cmpMInitialConfig (cmpEDet cmpEmptyMarker) ([] : CmpWord))).isSome = true
        rw [cmpEmptyMarkerVerdictEmpty]
        rfl
    | cons b r =>
        show (cmpDetVerdict (cmpEDet cmpEmptyMarker) 1
          (cmpMInitialConfig (cmpEDet cmpEmptyMarker) (b :: r))).isSome = true
        rw [cmpEmptyMarkerVerdictCons]
        rfl
  · intro x
    cases x with
    | nil =>
        constructor
        · intro _
          rfl
        · intro _
          exact cmpEmptyMarkerVerdictEmpty
    | cons b r =>
        constructor
        · intro hacc
          have hacc' : cmpDetVerdict (cmpEDet cmpEmptyMarker) 1
              (cmpMInitialConfig (cmpEDet cmpEmptyMarker) (b :: r)) = some true := hacc
          rw [cmpEmptyMarkerVerdictCons] at hacc'
          exact absurd hacc' (by simp)
        · intro hmem
          have hne : ¬ ((b :: r) = cmpWordEmpty) := by cases b <;> simp [cmpWordEmpty]
          exact absurd hmem hne

-- CEP:WHAT: The composite repair witness: the empty word language is in the marked P and not in the explicit NP.
-- CEP:WHY: the finding and the repair in one kernel checked statement: the first conjunct is this module's cmpEmptyWordInMP (the marked placement decides the language in one step), the second is Degeneracy.lean's cmpEmptyWordNotInENP (the raw placement cannot decide it at any constants), and the conjunction is the record's content in miniature: a placement convention is part of what a complexity class means, the campaign's raw classes could not carry the recorded verifier equivalence because their placement withholds the input's boundary, and the marked classes restore the boundary without touching any committed semantics below the placement; the statement makes no claim beyond the witness language, and both live questions over the marked classes stay open mathematics.
-- CEP:STATUS: complete
-- CEP:FAILURE: none.
-- CEP:ASSUMES: cmpEmptyWordInMP of this module; cmpEmptyWordNotInENP of Degeneracy.lean.
-- CEP:COST: compile-time only.
-- CEP:EVIDENCE: the wave 5 record's repair entry cites this theorem by name.
-- CEP:SECURITY: no untrusted input.
theorem cmpEmptyWordRepairWitness :
    cmpInMP (fun x : CmpWord => x = cmpWordEmpty) ∧
      ¬ cmpInENP (fun x : CmpWord => x = cmpWordEmpty) :=
  ⟨cmpEmptyWordInMP, cmpEmptyWordNotInENP⟩

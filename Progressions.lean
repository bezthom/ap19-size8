import Std

namespace AP19

def residues : List Nat := List.range 19

def ways (a : List Nat) (x : Nat) : Nat :=
  (List.range 9).countP fun d =>
    a.contains ((x + 18 - d) % 19) && a.contains ((x + d + 1) % 19)

def score (a : List Nat) : Nat := (a.map (ways a)).sum

def witness : List Nat := [0,1,2,3,4,5,6,12]

theorem witnessChecked : witness.Sublist residues ∧ witness.length = 8 ∧ score witness = 13 := by
  decide

def verify : Nat → List Nat → List Nat → Bool
  | 0, _, a => score a ≤ 13
  | _+1, [], _ => true
  | k+1, x::xs, a =>
      if k < (x::xs).length then
        verify k xs (a ++ [x]) && verify (k+1) xs a
      else true

theorem verifySound {ys xs : List Nat} (h : ys.Sublist xs)
    (a : List Nat) (hv : verify ys.length xs a = true) : score (a ++ ys) ≤ 13 := by
  induction h generalizing a with
  | slnil => simpa [verify] using hv
  | @cons l₁ l₂ x h ih =>
    cases l₁ with
    | nil => simpa [verify] using hv
    | cons y ys =>
      have hlen := h.length_le
      simp only [List.length_cons, verify] at hv hlen
      rw [if_pos (by omega)] at hv
      simp only [Bool.and_eq_true] at hv
      exact ih a hv.2
  | cons₂ x h ih =>
    have hlen := h.length_le
    simp only [List.length_cons, verify] at hv
    rw [if_pos (by omega)] at hv
    simp only [Bool.and_eq_true] at hv
    simpa [List.append_assoc] using ih (a ++ [x]) hv.1

theorem verifyJoin (k x : Nat) (xs a : List Nat)
    (takeOK : verify k xs (a ++ [x]) = true)
    (skipOK : verify (k+1) xs a = true) :
    verify (k+1) (x::xs) a = true := by
  rw [verify]
  split <;> simp [takeOK, skipOK]

theorem upperBoundIfChecked (a : List Nat) (ha : a.Sublist residues) (hl : a.length = 8) :
    verify 8 residues [] = true → score a ≤ 13 := by
  intro checkedSearch
  simpa using verifySound ha [] (by simpa [hl] using checkedSearch)

#print axioms witnessChecked
#print axioms verifySound
#print axioms verifyJoin
#print axioms upperBoundIfChecked

#eval verify 8 residues []

end AP19

# Eight marks on a 19-position circle

Thomas Bezabeh initiated this project. ChatGPT checked the source statement and related literature, wrote and ran both enumerations, classified the maximizing sets, developed the Lean proof, and wrote this note. The work has no independent human review.

[TheoremDB P3554](https://theoremdb.org/statements/P3554/) asks how many three-term arithmetic progressions can lie among eight marked positions on a circle numbered 0 through 18. A progression has a marked center and two marked endpoints that are the same distance clockwise and counterclockwise from it. Count the two endpoint orders once by taking the step from 1 through 9. For instance, 18, 0, 1 is a progression with center 0 and step 1.

The maximum is **13**, achieved by the set `{0,1,2,3,4,5,6,12}`. Eight consecutive positions, 0 through 7, give 12. The exhaustive computation also finds **2,736 maximizing sets in eight affine classes**, each containing 342 sets. Affine images are obtained by replacing every label x by (ax+b) modulo 19 with a nonzero modulo 19. These operations preserve the defining midpoint equation and the number of marked positions. The eight representative sets are printed by the checker.

## Computation

`check.py` first visits each of the 75,582 eight-element subsets and counts by center and step, exactly as defined in the question. A separate enumeration counts by unordered endpoint pair, taking its unique midpoint modulo 19. This version only tries the 12,376 subsets containing 0 and 1, since any two distinct residues can be mapped to 0 and 1 by an affine transformation. It expands the affine images of its maximizers and compares the resulting sets with the full enumeration. It also checks each reconstructed maximizer by the endpoint formula. Both methods agree on 13 and on every maximizing set.

## Relation to the literature

Green and Sisask's [paper on maximal progression counts](https://doi.org/10.1112/blms/bdn074) studies the same objective and classifies extremizers when the set is small relative to the prime. Their convention includes trivial progressions and counts both orientations. Here their count would be 8 + 2×13 = 34. This is a fixed small, comparatively dense case. We did not find an earlier published enumeration or affine classification for this instance. The database shows an attached formalization with signed verification pending, but its public summary does not show the theorem or proof, so potential overlap remains.

## Reproduce

Run the following from the repository root with Python 3 and the pinned Lean 4.28.0 toolchain. The Lean proof uses only bundled Std.

```sh
python3 check.py
lean --version
lean -o Progressions.olean Progressions.lean
```

## What Lean checked

Each subset is listed in increasing order, so its Lean representation is a sublist of `[0, …, 18]`. In `score`, the outer sum runs over the selected centers and the inner count runs over the nine allowed steps. Lean verified that the explicit witness has eight entries and scores 13. It also checked the completeness argument for the Boolean search: if the search returns true, all size-eight subsets score at most 13. This argument handles both possibilities for each residue, include or skip.

The compiled Lean evaluator returned true on the full search. The attempt to replay that entire calculation in the kernel exceeded the available resources. Therefore the exact upper bound is supported by the compiled run and two Python enumerations. The histogram and affine classification are Python results. The audited Lean theorems use only standard Lean axioms, as recorded by `#print axioms`.

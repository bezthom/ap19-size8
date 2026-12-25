"""Reproduce the exact size-eight computation by two enumerations."""

from collections import Counter
from itertools import combinations
from math import comb

P = 19
K = 8
BOARD = range(P)


def centered_score(points):
    a = set(points)
    return sum((x - d) % P in a and (x + d) % P in a
               for x in points for d in range(1, (P + 1) // 2))


def midpoint_score(points):
    a = set(points)
    inverse_two = (P + 1) // 2
    return sum(((u + v) * inverse_two) % P in a
               for u, v in combinations(points, 2))


def orbit(points):
    return {tuple(sorted((scale * x + shift) % P for x in points))
            for scale in range(1, P) for shift in BOARD}


def direct():
    histogram = Counter()
    best = -1
    maximizers = set()
    for a in combinations(BOARD, K):
        score = centered_score(a)
        histogram[score] += 1
        if score > best:
            best, maximizers = score, {a}
        elif score == best:
            maximizers.add(a)
    return histogram, best, maximizers


def normalized():
    # An affine transformation sends any two different entries to 0 and 1.
    # Reversal of a progression is immaterial, so the score is affine-invariant.
    best = -1
    maximizers = set()
    for tail in combinations(range(2, P), K - 2):
        a = (0, 1, *tail)
        score = midpoint_score(a)
        if score > best:
            best, maximizers = score, {a}
        elif score == best:
            maximizers.add(a)
    return best, maximizers


def main():
    histogram, best, maximizers = direct()
    if sum(histogram.values()) != comb(P, K):
        raise RuntimeError("The direct enumeration is incomplete")
    other_best, normalized_maximizers = normalized()
    if best != other_best:
        raise RuntimeError("The two methods disagree on the optimum")
    classes = {}
    for a in sorted(normalized_maximizers):
        images = orbit(a)
        classes.setdefault(min(images), images)
    reconstructed = set().union(*classes.values())
    if reconstructed != maximizers or len(reconstructed) != sum(map(len, classes.values())):
        raise RuntimeError("The two methods disagree on the maximizing sets or orbit partition")
    if any(midpoint_score(a) != best for a in reconstructed):
        raise RuntimeError("An affine image failed the independent score test")
    print("Histogram:", sorted(histogram.items()))
    print(f"Maximum: {best}. Maximizers: {len(maximizers)}. Affine classes: {len(classes)}.")
    for representative, images in sorted(classes.items()):
        print(representative, len(images))


if __name__ == "__main__":
    main()

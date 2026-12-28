"""Benchmark long division and its inverse in base 10."""

from functools import partial
from timeit import Timer

from justbases import NatDivision


def _benchmark(name, operation):
    """Report the best time per call with an automatically chosen loop count."""
    timer = Timer(operation)
    (number, _) = timer.autorange()
    best = min(timer.repeat(repeat=5, number=number))
    print(f"{name}: {best * 1_000_000 / number:.2f} us per call")


def main():
    """Time each operation separately, preparing its inputs outside the timer."""
    for name, divisor, dividend, precision in (
        ("terminating 12345/8", [8], [1, 2, 3, 4, 5], None),
        ("repeating 1/983", [9, 8, 3], [1], None),
        ("1/983 to 32 places", [9, 8, 3], [1], 32),
    ):
        divide = partial(NatDivision.division, divisor, dividend, 10, precision)
        _benchmark(f"division ({name})", divide)

        (integer, non_repeating, repeating, _) = divide()
        undivide = partial(
            NatDivision.undivision, integer, non_repeating, repeating, 10
        )
        _benchmark(f"undivision ({name})", undivide)


if __name__ == "__main__":
    main()

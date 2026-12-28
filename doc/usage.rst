Usage
=====

The library can be used in several ways.

NatDivision: Precise Division of Natural Numbers in any Base
------------------------------------------------------------
The method NatDivision.division() takes a divisor, a dividend, and a base.
The divisor and dividend are numbers in the given base, represented as lists
of ints. The result is a tuple consisting of the integer portion of the
value, the non-repeating part after the radix, the repeating part
after the radix and a flag indicating whether the value represented is
greater than, less than, or equal to the actual result.

All parts of the value are in the given base and represented as lists
of ints. ::

    >>> from justbases import NatDivision, RoundingMethods
    >>> NatDivision.division([1, 0], [1, 0, 0], 2)
    ([1, 0], [], [], 0)

The method NatDivision.undivision() does the inverse operation.
Note that these can only be considered as exact inverses if the arguments
to the division() method are mutually prime. ::

    >>> NatDivision.undivision([1, 0], [], [], 2)
    ([1], [1, 0])

It is allowed to specify a precision and a rounding method to the division()
method, for efficiency. If the precision is greater than the number of
digits in the non-repeating and repeating parts, the effect is the same
as if no precision were specified. If the precision is less than the length
of these two parts combined, then the part of the result that represents
the repeating part is guaranteed to be empty. ::

    >>> NatDivision.division([3], [1], 10)
    ([], [], [3], 0)

    >>> NatDivision.division([3], [1], 10, 1)
    ([], [], [3], 0)

    >>> NatDivision.division([3], [1], 10, 0)
    ([], [], [], -1)

The default rounding method is round down, but other rounding methods
may be specified. ::

    >>> NatDivision.division([3], [1], 10, 0, RoundingMethods.ROUND_UP)
    ([1], [], [], 1)

The last element is 1 if the computed value is greater than the exact
value, -1 if it is less, and 0 if the values are equal.

Nats: Conversion of Natural Numbers between Arbitrary Bases
-----------------------------------------------------------
The method Nats.convert() takes a value as a list of ints in a given
base and returns a value as a list of ints in the target base. ::

    >>> from justbases import Nats
    >>> Nats.convert([3, 2], 10, 2)
    [1, 0, 0, 0, 0, 0]

The methods convert_to_int() and convert_from_int() convert between
Python's internal integer representation and a representation of a
natural number in any base. ::

    >>> Nats.convert_from_int(32, 2)
    [1, 0, 0, 0, 0, 0]

    >>> Nats.convert_to_int([3, 2], 10)
    32

Note that this is conversion of natural numbers, so all int values are
non-negative. Invoking convert_from_int() on a negative integer raises an
exception.

It is also possible to perform an add operation of a single digit to
a number in any base. ::

    >>> Nats.carry_in([1, 1], 1, 2)
    (1, [0, 0])

The result has two parts: the carry-out digit and the value. The result
value has the same number of digits as the parameter value.


Radix: Non-fractional Representation of a Rational Number
---------------------------------------------------------
A Radix represents a rational number using five arguments.

  * a sign (-1, 0, or 1)
  * an integer part
  * a non-repeating part
  * a repeating part
  * a base

::

    >>> from justbases import Radix
    >>> Radix(-1, [1], [2], [1], 10)
    Radix(-1,[1],[2],[1],10)
    >>> Radix(1, [12, 13], [4], [], 16)
    Radix(1,[12, 13],[4],[],16)

For example, the second value has hexadecimal digits 12 and 13 to
the left of the radix point and 4 to the right. ::

    >>> print(Radix(1, [12, 13], [4], [], 16))
    cd.4_16

The Radix constructor validates and canonicalizes the Radix.
Validation ensures that the digits are within the appropriate range
for the given base. Canonicalization ensures a canonical
representation for equivalent Radix values. For example, it reduces
the repeating part to the smallest possible. ::

    >>> Radix(1, [], [], [1, 0, 1, 0], 2)
    Radix(1,[],[],[1, 0],2)

Canonicalization and validation are expensive, and may be omitted when
unnecessary, for example, when an algorithm is known to yield a canonical
value or when operations, such as ==, which require canonicalization for
their correctness, are not anticipated. ::

    >>> Radix(1, [], [], [1, 0, 1, 0], 2, canonicalize=False)
    Radix(1,[],[],[1, 0, 1, 0],2)

Although canonicalized Radix objects may be compared for
equality, they can not be ordered. To compare the values of two Radix
objects convert each to a Rational and compare the resulting values.


Conversion of Rational Numbers between Arbitrary Bases
------------------------------------------------------
Radices.from_rational() returns a Radix and a flag comparing the
result with the exact value. For example, one third has repeating
digits 0 and 1 in base 2. Radix.as_rational() recovers the fraction. ::

    >>> from fractions import Fraction
    >>> from justbases import Radices
    >>> third, relation = Radices.from_rational(Fraction(1, 3), 2)
    >>> third, relation
    (Radix(1,[],[],[0, 1],2), 0)
    >>> third.as_rational()
    Fraction(1, 3)
    >>> Radices.from_rational(Fraction(60, 1), 60)
    (Radix(1,[1, 0],[],[],60), 0)

Radix.in_base() converts the same value to another base. The
representation of one third terminates in base 3. ::

    >>> third.in_base(3)
    Radix(1,[],[1],[],3)

Rounding: Rounding Rationals
----------------------------

Rationals.round_to_int() returns the rounded integer and its relation
to the exact value. ::

    >>> from justbases import Rationals
    >>> Rationals.round_to_int(Fraction(7, 3), RoundingMethods.ROUND_DOWN)
    (2, -1)

Rounding: Rounding Radix Values
-------------------------------
A radix can be rounded to any number of digits after the point.
The second element of the pair indicates the direction of rounding. ::

    >>> third.rounded(5, RoundingMethods.ROUND_UP)
    (Radix(1,[],[0, 1, 0, 1, 1],[],2), 1)
    >>> third.rounded(5, RoundingMethods.ROUND_DOWN)
    (Radix(1,[],[0, 1, 0, 1, 0],[],2), -1)

To round during conversion, pass the precision and rounding method
to Radices.from_rational(). ::

    >>> Radices.from_rational(Fraction(1, 3), 2, 1, RoundingMethods.ROUND_UP)
    (Radix(1,[],[1],[],2), 1)


Display
-------
Radix.getString() returns a string representing a Radix object. The form of
this string can be modified using the config parameter. The justbases-gui
library is useful for experimenting with the different configuration options,
which control such things as the choice of representation for digits larger
than 9, whether or not to strip trailing zeros, and so forth. Consult the
justbases-gui documentation for its usage.


Concrete Example: Geographic Coordinates
----------------------------------------
Latitude and longitude are frequently expressed in degrees, minutes, and
seconds, using the base 60. Below is a simple exercise to translate
a given latitude into alternative formats. ::

    >>> degrees, minutes, seconds = 42, 38, 0
    >>> latitude = Fraction((degrees * 60 + minutes) * 60 + seconds, 60**2)
    >>> latitude
    Fraction(1279, 30)
    >>> radix, _ = Radices.from_rational(latitude, 10)
    >>> radix
    Radix(1,[4, 2],[6],[3],10)
    >>> radix.rounded(2, RoundingMethods.ROUND_TO_ZERO)
    (Radix(1,[4, 2],[6, 3],[],10), -1)

For bases larger than 36, use decimal digits with a separator.
The first fractional digit below counts minutes in base 60 and
seconds in base 3600. ::

    >>> from justbases import DigitsConfig, DisplayConfig
    >>> config = DisplayConfig(digits_config=DigitsConfig(use_letters=False))
    >>> radix.in_base(60).getString(config)
    '42.38_60'
    >>> radix.in_base(3600).getString(config)
    '42.2280_3600'

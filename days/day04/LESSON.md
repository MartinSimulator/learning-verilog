# Day 4: Signed arithmetic and useful verification


**Goal:** multiply unsigned pixels by negative coefficients without silent overflow.

### Learn (45–60 min)

#### What to read, and why

Read this section first, then the matching part of [REFERENCE.md](../../docs/REFERENCE.md).
There is no heading called "signedness" there.
The part you want is the three paragraphs just above **Simulation discipline**, starting at "`a[7:0]` is a vector" and ending with "extending after truncation cannot recover lost bits."
There is no Icarus reading today.

#### Where this fits in the project

An image filter computes each output pixel by multiplying nearby pixels by small numbers called **coefficients** and adding up the results.
The full set of coefficients is called a **kernel**, and for this project it is a 3×3 grid of nine numbers.
Today's module, `pixel_product`, does one of those multiplications.
On Day 7 you will use the same arithmetic nine times and add the products together.

The two inputs have different types:

- A pixel is **unsigned** 8-bit, from 0 to 255, because brightness is never negative.
- A coefficient is **signed** 8-bit, from -128 to 127, because filters such as edge detectors subtract some pixels from others.

#### Problem 1: mixing signed and unsigned

Your Day 2 notes say that one unsigned operand makes a whole comparison unsigned.
Multiplication follows the same rule.
In `pixel * coeff`, `pixel` is unsigned, so Verilog treats `coeff` as unsigned too.
The bits of -1 are `1111_1111`, which read as 255 when unsigned.
So 200 × (-1) comes out as 200 × 255 = 51000 instead of -200.

Both operands must be signed, which means the pixel has to be converted.

#### Problem 2: converting the pixel safely

`$signed(...)` does not change any bits.
It only tells Verilog to read the same bits as a two's complement number, where the top bit means "negative."
That goes wrong for any pixel of 128 or more, because its top bit is already 1:

| Expression for a pixel of 200 | Bits | Value |
|---|---|---|
| `pixel` | `1100_1000` | 200 |
| `$signed(pixel)` | `1100_1000` | -56 |
| `$signed({1'b0,pixel})` | `0_1100_1000` | 200 |

The fix is to put a 0 on the front first, using the concatenation you practiced on Day 1.
The result is 9 bits wide with a top bit of 0, so it always reads as a nonnegative number.

#### How wide the product needs to be

Multiplying an N-bit number by an M-bit number needs at most N+M bits.
The signed pixel is 9 bits and the coefficient is 8 bits, so a signed 17-bit product is always wide enough.

The real extremes are 255 × (-128) = -32640 and 255 × 127 = 32385.
Those would fit in 16 signed bits, because a pixel only uses 0 to 255 of the 9-bit range.
We use 17 because the N+M rule is easy to apply and always safe.

Use a separate named signal for each step: a signed 9-bit pixel, the signed 8-bit coefficient, and a signed 17-bit product.
Then you can check the width and sign of every value, both in the code and in a waveform.

#### Why the output is 20 bits

The lab's `product` output is 20 bits because Day 7 adds nine products in a register called an **accumulator**, which holds a running total.
The accumulator has to fit the worst possible total:

| Quantity | Minimum | Maximum |
|---|---|---|
| Nine products added together | 9 × (-32640) = -293760 | 9 × 32385 = 291465 |
| Signed 16-bit range | -32768 | 32767 |
| Signed 20-bit range | -524288 | 524287 |

16 bits is far too small, and 20 bits fits with room to spare.

Going from 17 bits to 20 without changing the value is called **sign extension**: the new upper bits are copies of the sign bit.
Verilog does this automatically when you assign a signed value to a wider signal.
REFERENCE.md also shows how to write it by hand, as in `{{12{x[7]}},x}`, which makes 12 copies of the top bit of `x` and puts them in front.
Today's **Replication operator** drill practices that syntax.

Widen before you calculate, not after.
If a result is stored in too few bits, the upper bits are gone, and extending it later only copies the wrong sign bit.

#### How the lab checks this

`days/day04/tb.sv` tries all 65,536 pixel and coefficient pairs.
It computes the expected answer with `integer` variables, which are signed and 32 bits wide, so the expected value cannot have the bugs described above.
There is no clock today, so the bench uses the same "set inputs, wait `#1`, check" pattern as Days 1 and 2.

### Quick practice (25 min)

HDLBits: **Replication operator**, **Signed addition overflow**. On paper calculate 255×(-1), 255×(-128), and nine copies of the latter. Then explain why a Python model must enforce ranges even though Python itself cannot overflow here.

### Local lab (60 min)

Implement combinational `pixel_product`: expose the sign-extended product as signed 20-bit `product`. Run `python3 scripts/run.py 4`. The bench exhausts all 256×256 pixel/coefficient pairs using a wider integer expected value.

Read the bench: declarations, DUT instance, loops, `#1`, `!==`, `$fatal`. Deliberately use `$signed(pixel)` and verify the test fails, then restore the fix. This is a test-quality exercise, not just a syntax exercise.

### Exit check

Can you explain the value and signedness at every arithmetic intermediate? Why is extending an already truncated product too late? Optional: represent a coefficient of 0.5 as integer 64 with seven fractional bits; explain the final shift and rounding choice.

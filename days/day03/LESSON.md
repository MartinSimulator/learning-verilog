# Day 3: Clocked state and testbench timing


**Goal:** reason about registers before and after a clock edge, including stalls and reset.

### Learn (45–60 min)

#### What to read, and why

Read this section first, then use the two sources below to reinforce it.

- **[REFERENCE.md](../../docs/REFERENCE.md):** read the `always @(posedge clk)` example (the last part of the code block near the top), then the section titled **Simulation discipline**.
  Stop before **Modern SystemVerilog bridge**.
- **[Icarus simulation](https://steveicarus.github.io/iverilog/usage/simulation.html):** read the introduction and **Compilation and Elaboration**.
  Then skim the `sqrt32` example under **Input Data at Runtime** to see a clocked module and its testbench.
  Skip the parts about libraries and command files, because `scripts/run.py` already runs `iverilog` and `vvp` for you.

One warning about `sqrt32`: it uses an asynchronous reset and an `initial` block to set its registers.
Our labs do neither, for the reasons explained below.

#### From combinational logic to registers

Days 1 and 2 were combinational: the outputs depended only on the current inputs, and nothing was remembered.
Today you add memory.
A register stores a value and can only change it at one moment, the rising edge of the clock (when `clk` goes from 0 to 1).
Between edges it holds its value, no matter what its input does.

This is the same register you used in CS61C, both as the Logisim component and between the stages of your pipelined CPU.
In Verilog you describe it with a clocked `always` block:

```verilog
always @(posedge clk) begin
    if (rst) q <= 8'd0;
    else if (enable) q <= next_value;
end
```

Read it as: "at each rising edge, clear `q` if reset is on; otherwise load `next_value` if enable is on; otherwise do nothing."
"Do nothing" means `q` keeps its old value.
On Day 2 a missing assignment was a bug, because combinational logic has no memory and the tool had to add a latch.
Here it is what you want, because a register is supposed to remember.
Holding a value this way is called a **stall**, and `en=0` causes one in the lab.

#### Why clocked blocks use `<=`

`=` is a **blocking** assignment: it takes effect immediately, so the next line sees the new value.
`<=` is a **nonblocking** assignment: every right-hand side is read first, using the values from just before the edge, and then all the registers update together.
Real registers behave the second way, because they all capture their inputs on the same edge.

Suppose `in=30`, `a=20`, and `b=10` just before a rising edge:

| Code in the clocked block | `a` after the edge | `b` after the edge |
|---|---|---|
| `a <= in; b <= a;` | 30 | 20 (the old `a`) |
| `a = in; b = a;` | 30 | 30 (the new `a`) |

With `<=`, each value moves one register per clock.
With `=` in this order, the new input passes through both registers in one edge and the 20 is lost.
The lab module, `shift3`, is this same idea with three registers.

#### Reset

When simulation starts, a register that has never been assigned holds `X`, which means "unknown."
A real chip has the same problem: its registers power up with unpredictable values.
Reset is the signal that puts them into a known state.

Our reset is **synchronous**, meaning it is only checked at a rising edge.
Setting `rst=1` between edges changes nothing until the next rising edge arrives.
An **asynchronous** reset takes effect as soon as it is asserted, without waiting for the clock.
You will write both kinds in today's HDLBits drills, but the local labs only use synchronous reset.

"Reset wins over enable" means that if `rst` and `en` are both 1 at an edge, the registers clear and do not load.
Checking `if (rst)` first gives you that priority.

You may see code that sets starting values with `initial q = 0;`.
That works in simulation, but on an ASIC (a custom-manufactured chip, the long-term direction of this project) nothing runs an `initial` block at power-up.
Use reset instead.

#### How the testbench handles time

Open `days/day03/tb.sv` while you read this part.

- `always #5 clk=~clk;` flips the clock every 5 ns, so one full clock period is 10 ns.
- A `task` is a reusable block of testbench code, similar to a function with no return value.
  Each call to `step(r,e,p)` runs one clock cycle with those values for `rst`, `en`, and `pixel`.
- `@(negedge clk)` waits for the falling edge, and then the bench changes the inputs.
- `@(posedge clk); #1;` waits for the rising edge plus 1 ns, and then the bench checks the outputs.

The inputs change on the falling edge so that they are steady well before the rising edge, when `shift3` reads them.
If they changed exactly on the rising edge, the simulator could run the bench or your module first, and the result would depend on that order.
This is called a **race**.
The `#1` gives the `<=` updates time to finish before the check.

`#5` and `#1` are simulation delays only.
They do not create hardware, so do not use them in `starter.v`.

### Quick practice (25–30 min)

HDLBits: **Always blocks (clocked)**, **DFF with reset**, **DFF with asynchronous reset**. Compare the two reset styles, but use synchronous reset locally.

### Local lab (60 min)

Implement `shift3`. On reset set all outputs to zero. On each rising edge with `en=1`: `q0` captures `pixel`, `q1` captures old `q0`, `q2` captures old `q1`. With `en=0`, hold all three. Run `python3 scripts/run.py 3`.

Predict the state after accepted inputs 10,20,(stall with 99),30: `(q0,q1,q2)=(30,20,10)`. Open the waveform and locate the stall. Then assert reset while `en=1`: reset must win.

### Exit check

Why would blocking assignments in the order q0,q1,q2 break the shift register? Why does the testbench drive on falling edges and check after rising edges? A three-sample horizontal window is not yet a 3×3 image window: what storage is missing?

# Day 7: Integrate the nine-tap filter core


**Goal:** combine signed arithmetic, registers and a transfer controller into a reusable filter engine.

### Learn/review (45 min)

#### What to read, and why

Read this section first, then these two sources:

- **[PROJECT.md](../../docs/PROJECT.md):** read **First specification** and **Week 2: prove images work end to end**, and stop at **Week 3**.
  This shows what today's module is for and how it will be used on real images.
- **[Yosys synthesis starter](https://yosyshq.readthedocs.io/projects/yosys/en/latest/getting_started/example_synth.html):** skim this one, and save it for just before the synthesis part of today's lab if you like.
  Read **Loading the design** and **Elaboration**, then jump to the `stat` output under **Final steps**.
  The middle of the page is about one specific FPGA (the iCE40), which this project does not target.

There is no new REFERENCE.md reading today, but it is worth having open while you code.

#### What you are building

The lab module, `mac9`, computes one output pixel of a 3×3 image filter.
**MAC** stands for "multiply-accumulate": multiply two numbers, then add the product to a running total.

To filter one spot in an image, you take the 3×3 block of pixels around it, called a **window**, and multiply each pixel by the kernel coefficient in the same position.
The sum of those nine products is the result.

`mac9` receives one pixel and its matching coefficient per transfer, so it takes nine transfers to produce one result.
Something outside the module chooses the pixels and sends them in order.
Today that is the testbench, and PROJECT.md calls this outside part the **host**.
The pairs arrive in **row-major order**: the top row from left to right, then the middle row, then the bottom row.

#### How it differs from your CS61C CPU

Your RV32I CPU fetched instructions that told the datapath what to do on each cycle.
`mac9` has no instructions and no program.
A small FSM and a counter always run the same sequence: collect nine pairs, present the result, repeat.
Hardware built to do one fixed job like this is called an **accelerator**.

There is only one multiplier and one adder, and they are reused for all nine pairs.
That keeps the circuit small, but it means each result needs at least nine input transfers.

#### How the earlier days fit together

| Piece of `mac9` | Where you learned it |
|---|---|
| COLLECT and HOLD states, the input counter, both handshakes | Day 6 (`burst9`) |
| Signed pixel × coefficient, widened to 20 bits | Day 4 (`pixel_product`) |
| Registers, `<=`, synchronous reset | Day 3 (`shift3`) |
| Keeping results matched to the right inputs | Day 5 (`pipe_madd`) |

Start from your Day 6 controller and add the Day 4 arithmetic.
The new part is the accumulator, a signed 20-bit register that holds the running total.
It adds a product only when an input transfer happens, just like the counter.

`scripts/run.py 7` compiles only the Day 7 files, so `mac9` cannot instantiate a module that lives in another day's folder.
Copy the logic you need into `days/day07/starter.v`.

Watch the ninth transfer closely.
As you saw on Day 3, `<=` reads the values from before the edge, so at that moment the accumulator still holds only the first eight products.
The **Quick practice** section below asks you to work out what that means for `result`.

#### Simulation and synthesis are different checks

So far you have only used **simulation**: Icarus runs your code as a program, and the testbench checks the outputs.
**Synthesis** is a separate step, where a tool such as Yosys translates your Verilog into an actual circuit made of gates and registers.
The Verilog you write to describe hardware at this level is called **RTL**, short for "register-transfer level."

`make synth` runs Yosys on your Day 7 code.
These are its main steps, which match the parts of the Yosys page you are skimming:

| Yosys command | What it does |
|---|---|
| `read_verilog` | Loads your code |
| `hierarchy -check -top mac9` | Sets `mac9` as the top module and checks that every module it uses exists |
| `proc` | Turns `always` blocks into multiplexers and registers |
| `opt` | Simplifies the circuit |
| `check -assert` | Stops with an error if it finds obvious problems |
| `synth` | Converts the design into generic gates |
| `stat` | Prints how many of each kind of cell the circuit uses |

Passing simulation is necessary, but it only shows that the design behaves correctly for the cases you tested.
It does not show that signals can get through the logic within one clock period.
Meeting that requirement everywhere in the finished layout is called **timing closure**, and it needs a real cell library and physical design tools.
It also does not mean the design is ready to be manufactured, which involves many more steps.

### Quick practice (20 min)

On paper evaluate pixels `[1,2,3,4,5,6,7,8,9]` with kernel `[-1,0,1,-2,0,2,-1,0,1]`: result 8. What does the ninth clocked update need to use? `result <= acc` omits the ninth product; use the full next sum.

### Local lab (90–120 min)

Implement `mac9`. Reset discards partial/pending work. In COLLECT, accept only on `in_valid && in_ready`; sum nine widened products. On the ninth acceptance publish the full signed sum and enter HOLD. Keep `result` and `out_valid` stable while the output is stalled; accept no new input in HOLD. On output transfer clear accumulator and count, then collect the next window. There is no separate start or last signal: every nine accepted pairs define a window.

Run `python3 scripts/run.py 7`. The bench checks edge-filter image windows, random pairs, all-positive/all-negative extremes, input gaps, output stalls, and reset during work. Inspect one failed transaction in the waveform. Add one test of your own.

### Synthesis and design review (30–45 min)

If Yosys is installed, run `make synth`. Otherwise read the script and defer execution to the project setup day. Identify the multiplier, adder, count/state and result registers. Confirm there are no inferred latches. Generic synthesis gives no reliable silicon area or clock target.

### Exit check

Can you predict every transfer and explain why results survive backpressure? Can you justify the 20-bit accumulator? Can you explain why this engine needs at least nine input beats per output, while a sufficiently parallel streaming design might eventually deliver a pixel per cycle? Complete the readiness checklist in PROJECT.md before adding line buffers.

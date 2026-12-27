# Seven days of Verilog

Check out my progress [here](PROGRESS.md)!

For a programmer comfortable with C/Java/Python and the RV32I datapath.
Budget **3–4 focused hours/day**, about 24 hours total.

## Start here

1. Read [setup](docs/SETUP.md) and run the supplied smoke test.
2. Follow the days below in order.
   Each folder has a short lesson, a `starter.v`, and a self-checking `tb.sv`.
3. Edit only the starter initially.
   Run `python3 scripts/run.py 1` (replace 1 with the day).
4. Add one test of your own before looking at [solutions](solutions/README.md).
5. Record your explanations in [progress](PROGRESS.md).
   Passing tests alone is not mastery.

| Day | Focus | Local exercise |
|---|---|---|
| [1](days/day01/LESSON.md) | Hardware semantics, ports, vectors, hierarchy | Pixel mux + full-width sum |
| [2](days/day02/LESSON.md) | Combinational procedures, widths, latches | Signed-to-pixel clamp |
| [3](days/day03/LESSON.md) | Registers, reset, enables, simulation time | Three-sample shift register |
| [4](days/day04/LESSON.md) | Signed multiplication, widening, verification | Pixel × coefficient |
| [5](days/day05/LESSON.md) | Pipelining, valid bits, latency/throughput | Two-stage multiply-add |
| [6](days/day06/LESSON.md) | FSMs, counters, ready/valid | Nine-beat transaction controller |
| [7](days/day07/LESSON.md) | Integration, randomized testing, synthesis | Nine-tap MAC |

Daily rhythm: **15 min recall → 45–60 min lesson/resources → 30 min short drills → 60–90 min local exercise/debugging → 15 min explain your circuit**.
Day 1 includes 30–45 min setup; Day 7 may take 4–5 hours.
If short on time, omit stretch exercises, not verification.

## Scope and conventions

- Design files use a portable **Verilog-2001 RTL subset**: `wire`, `reg`, `always @*`, `always @(posedge clk)`.
  Testbenches use `.sv` for `$fatal`; the runner enables SystemVerilog parsing.
  Modern equivalents (`logic`, `always_comb`, `always_ff`) are explained in the reference sheet.
- One rising-edge clock; active-high **synchronous reset** `rst`.
  Reset wins over enable/transfer.
- Grayscale pixels: unsigned 8 bits.
  Coefficients: signed 8 bits.
  Full results: signed 20 bits.
  Integer kernels first.
- No FPGA, paid tools, board purchase, or fabrication is needed to learn or simulate these labs.
- Materials are original lessons and exercises, with links to external readings rather than copied course content.

Useful commands: `python3 scripts/run.py all`, `python3 scripts/run.py all --solution`, `make synth`.
Starter failures are intentional until you implement the TODOs.
Solutions never overwrite your work.

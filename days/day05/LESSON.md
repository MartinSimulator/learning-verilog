# Day 5: Pipelines and valid-data alignment


**Goal:** pipeline arithmetic while preserving which metadata belongs to each sample.

### Learn (45 min)

#### What to read, and why

There is no new outside reading today, so this section is the lesson.
It builds on two things you already have:

- **Day 3:** clocked blocks and `<=`.
  If that feels shaky, reread the last paragraph of **Simulation discipline** in [REFERENCE.md](../../docs/REFERENCE.md), because a pipeline depends on every register reading the old values.
- **Day 4:** the signed multiplication, which you will reuse here.

#### What you are building

The lab module, `pipe_madd`, calculates `pixel * coeff + bias`.
The name is short for "pipelined multiply-add."
A **bias** is just a signed number added to the product.

You could do the multiply and the add in one combinational step.
The trouble is that the clock period has to be long enough for a signal to get through all the logic between two registers.
Putting a register between the multiplier and the adder splits one long path into two shorter ones, so the clock can potentially run faster.
That is **pipelining**, and it is the same reason your CS61C CPU was split into stages.

```text
              stage 1 registers        stage 2 registers
pixel, coeff --> [ product ] --+
                               +--> add --> [ result ]
bias ----------> [ bias    ] --+
in_valid ------> [ valid   ] -------------> [ out_valid ]
```

- **Stage 1** stores the product, along with the bias and valid bit that arrived with it.
- **Stage 2** adds the stored product and the stored bias, saves the sum in `result`, and passes the valid bit along to `out_valid`.

#### What the valid bit is for

The wires always carry some bits, even when there is no real input.
`in_valid=1` means "these inputs are real," and `in_valid=0` means "ignore them."
A cycle with no real input is called a **bubble**, like the bubbles in your RV32I pipeline.

The valid bit moves through the registers next to its data, so `out_valid` tells the receiver whether `result` means anything on this cycle.
When `out_valid=0`, `result` can be any value.

#### Why the bias needs its own register

Extra information that travels with the data, like the bias and valid bit here, is called **metadata**.
Your CPU pipeline did the same thing when it carried control signals and the destination register number along with each instruction.

Here are two samples sent one right after the other:

| Sample | pixel | coeff | bias | Correct result |
|---|---|---|---|---|
| X | 10 | 2 | 5 | 25 |
| Y | 3 | 4 | 7 | 19 |

When stage 2 is ready to add X's bias, the `bias` input already holds Y's value.
If stage 2 reads the input directly, X becomes 20 + 7 = 27, which is wrong.
Storing X's bias in stage 1 keeps it with X's product.

#### Counting time by clock edges

Call the rising edge that captures X "edge E."
The next rising edge is E+1, and so on.
This table shows what the registers hold just after each edge:

| Just after edge | Stage 1 holds | `result` | `out_valid` |
|---|---|---|---|
| E | X: product 20, bias 5 | nothing valid yet | 0 |
| E+1 | Y: product 12, bias 7 | 25 (X) | 1 |
| E+2 | whatever came after Y | 19 (Y) | 1 |

Two terms describe this behavior:

- **Latency** is how long one sample takes.
  X is captured at E and its result appears just after E+1, which is one full clock period later.
- **Throughput** is how often a new sample can start.
  This pipeline accepts one on every edge, which is also described as an **initiation interval** of 1.

People might call this design "two-cycle" because it has two register stages, or "one-cycle" because one period passes between E and E+1.
To avoid that confusion, describe latency using edges: "captured at E, visible just after E+1."

#### How the lab checks this

In `days/day05/tb.sv`, each `step` call runs one clock cycle, as on Day 3.
The bench saves the expected answer for the current input in `pending_value` and `pending_valid`, then compares it with your output on the next step.
That one-step delay matches the E to E+1 latency above.
It only checks `result` when a valid output is expected.

### Quick practice (20–30 min)

Draw a timing table for inputs A, B, bubble, C. Show `valid1`, `out_valid`, and the matching bias at each edge. Explain why using the live input bias in stage 2 corrupts back-to-back samples.

### Local lab (60–75 min)

Implement `pipe_madd`: inputs are unsigned 8-bit pixel, signed 8-bit coefficient and signed 8-bit bias; output is signed 20-bit `result`. No ready signal: the consumer always accepts valid outputs. Advance valid bits every edge, including bubbles. On reset clear both valid bits and data registers. Output data on invalid cycles is unspecified to the consumer.

Run `python3 scripts/run.py 5`. Add a reset while data is in flight and confirm stale outputs are discarded (the supplied test also covers this). Inspect a waveform for three consecutive inputs with distinct biases.

### Exit check

Explain throughput versus latency, why bias needs a register, and why a bubble must advance rather than freezing a valid bit. Timing must ultimately include clock-to-Q, combinational delay, setup and clock uncertainty; functional simulation alone cannot establish maximum frequency.

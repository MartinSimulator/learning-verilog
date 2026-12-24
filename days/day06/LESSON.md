# Day 6: Control logic and ready/valid transfers


**Goal:** count accepted input transfers and retain a completed transaction under backpressure.

### Learn (45–60 min)

#### What to read, and why

Read this section first, then LaForest's [handshake rules](https://fpgacpu.ca/fpga/handshake.html).
You only need three parts of that page: **Interfaces**, **Handshake Procedure** (stop at "Delayed Handshakes"), and **Avoiding Deadlocks and Livelocks**.
It is written for experienced designers, so do not worry about its mentions of AXI, skid buffers, or arbiters.

LaForest says "source" and "destination" where this lesson says "producer" and "consumer."
They mean the same thing: the side sending data and the side receiving it.

There is no new REFERENCE.md reading today.
The clocked `always` block from Day 3 is the Verilog you need.

#### The problem: either side may need to wait

On Day 5, the receiver always accepted every valid output.
Real modules are not always ready, because the receiver may be busy or the sender may have nothing to send.
A **ready/valid handshake** lets both sides agree on exactly when a piece of data moves:

- `valid` is driven by the producer and means "I have real data for you."
- `ready` is driven by the consumer and means "I can take data now."

A **transfer** happens only at a rising clock edge where both are 1.
If either is 0 at that edge, nothing moves.

| `valid` | `ready` | At the rising edge |
|---|---|---|
| 0 | 0 | Nothing happens |
| 0 | 1 | The consumer is waiting for data |
| 1 | 0 | The producer is waiting and must keep its data steady |
| 1 | 1 | Transfer |

When a consumer lowers `ready` to make the producer wait, that is called **backpressure**.

#### Rules that keep the handshake working

1. Once the producer raises `valid`, it keeps `valid` high and its data unchanged until the transfer happens.
   Otherwise the two signals could keep missing each other, so that no transfer ever completes.
   This is a **livelock**.
2. The producer must not wait for `ready` before raising `valid`.
   The consumer is allowed to wait for `valid`, so if both sides waited, neither would ever go first.
   This is a **deadlock**.
3. The consumer may raise or lower `ready` whenever it needs to.

#### What you are building

The lab module, `burst9`, accepts nine inputs and then reports that the group is complete.
It has no data ports, because today is only about the control logic.
On Day 7 you will attach the arithmetic to this same controller, where the nine inputs are the nine multiplications of a 3×3 filter.

`burst9` has two separate handshakes, and it plays a different role in each:

| Handshake | Signals | Role of `burst9` | What `burst9` drives |
|---|---|---|---|
| Input side | `in_valid`, `in_ready` | Consumer | `in_ready` |
| Output side | `out_valid`, `out_ready` | Producer | `out_valid` |

#### The two states

A **finite state machine** (FSM) is a circuit that remembers which mode it is in and changes mode when certain conditions are met.
You built them in Logisim from a state register plus combinational logic, and it is the same here.
This one has two states:

| State | Meaning | `in_ready` | `out_valid` | Leaves when |
|---|---|---|---|---|
| COLLECT | Gathering inputs | 1 | 0 | The ninth input is accepted |
| HOLD | Group is complete, waiting for the receiver | 0 | 1 | A rising edge with `out_ready=1` |

You also need a counter for the inputs accepted so far.
It starts at 0 and goes up only on an input transfer, meaning `in_valid` and `in_ready` are both 1 at a rising edge.
A clock cycle with `in_valid=0` does not count.

The count is 0 before the first input and 8 after the eighth.
So if a transfer happens while the count is already 8, that is the ninth input, and the controller moves to HOLD.

In HOLD, `out_valid` stays 1 for as long as the receiver needs.
At the rising edge where `out_ready=1`, the output is consumed, the state returns to COLLECT, and the count goes back to 0.

#### No input is accepted on the edge that leaves HOLD

`in_ready` is 0 throughout HOLD, including at the edge where the output is consumed.
If `in_valid=1` at that same edge, the input is not taken, and the producer has to keep offering it.
The next input can be accepted one edge later at the earliest.

A faster design could finish one group and start the next on the same edge.
We give up that one cycle on purpose, because it keeps the two states completely separate and easier to get right.

#### How the lab checks this

`days/day06/tb.sv` checks `in_ready` and `out_valid` twice per cycle: once before the rising edge, after the inputs change, and again just after it.
It sends inputs with gaps between them, stalls the output, and tries to send an input at the exact edge that leaves HOLD.
It also expects both outputs to be 0 whenever `rst=1`, even before the clock edge, which is why the lab tells you to gate them with reset.

### Quick practice (25 min)

HDLBits: choose one introductory **Simple FSM** exercise from the FSM section. Draw your COLLECT/HOLD transition diagram and write a cycle table containing input gaps and three stalled output cycles.

### Local lab (60–75 min)

Implement `burst9` with the supplied ports. `count` means number of accepted inputs in the current collection (0–8), not elapsed cycles. During HOLD it may remain 8; reset it when leaving HOLD. Gate ready and valid low while reset is high, and clear sequential state on the next rising edge. Run `python3 scripts/run.py 6`.

### Exit check

Why is counting clocks wrong when `in_valid=0`? Why is a one-cycle done pulse insufficient if the receiver can stall? What prevents a tenth input from overwriting the completed transaction? One register holding a pending result will be enough for the Day 7 design.

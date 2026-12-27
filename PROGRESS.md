# Progress and design journal

- [x] Day 1: lesson, drills, local test, one added test, verbal explanation
- [x] Day 2: lesson, drills, local test, one added test, verbal explanation
- [x] Day 3: lesson, drills, local test, one added test, verbal explanation
- [x] Day 4: lesson, drills, local test, one added test, verbal explanation
- [x] Day 5: lesson, drills, local test, one added test, verbal explanation
- [x] Day 6: lesson, drills, local test, one added test, verbal explanation
- [x] Day 7: lesson, drills, local test, one added test, verbal explanation

For each day record: circuit inferred; bug encountered; failing test; fix; one remaining question.

## Day 1 Notes

### Lesson (iverilog getting started)

- Common file suffixes are `.v`, `.vl`, `.ver`, or `.vlg` (all work)
- To compile a program (e.g., hello.v) use `iverilog -o hello hello.v`
- Results of compilation are placed in a file called "hello" -> execute using `vvp hello`
- More complex designs gain hierarchy in form of modules that are instantiated within others (organize using multiple files)
- A common convention is to write a moderate sized module per file (or group related, small modules in a single file) and combine the files together during compilation
- To compile multi-file designs, you can run `iverilog -o my_design counter_tb.v counter.v` -> execute using `vvp my_design`
- You can also place multiple files in a `.txt` file and then run `iverilog -o my_design -c file_list.txt`
- Typically, you'll have a root file that instantiates other modules but isn't itself instantiated (you can designate a root with `-s` -> `iverilog -s main -o hello hello.v`)

### Lesson (REFERENCE doc)

- `assign` doesn't run just once; it is a constantly connected wire so changing values on the right of the statement immediately change the value on the left
- `pixel_mux dut(...)` in the testbench builds one copy of the circuit and then leaves it there (not a method call with a return value)
- `a` is exactly 8 bits -> `8'd255 + 8'd1` wraps to 0 if the result is stored in 8 bits
- `assign y = sel ? b : a` -> sel true selects b, otherwise a
- `always @*` and `always @(posedge clk)` are combinational logic and a register

### HDLBits

#### Simple Wire

- This module was very simple, just one line declaring a wire `assign out = in;`

#### Vector Part Select

- This module demonstrated how to assign specific bits of an input to an output (kind of like using splitters in Logisim)
- you can "index" bits from the input (e.g., `in[7:0]`) and send them to specific bits of the output (e.g., `out[15:8]`)

#### Vector Concatenate Operator

- This module demonstrated how to concatenate wires
- you can assign bits of one wire to bits of multiple other wires
- e.g., `assign y[7:0] = {x[3:0], y[10:9], 2'b11}`

#### Connecting Ports By Name

- This module taught me how to instantiate a module within a top module and map specific ports in the submodule to ones in the top module
- You can't use 'Instance' as the instance name since that's a keyword
- you use the format `mod_name inst_name(.mod_port(top_port), ...);`

### Lab (Pixel Mux)

- PREDICTION: with a=255 and b=0, I think sum will evaluate to 256. It won't become 0 because sum is a 9-bit value
- Changing the order of the two assigns (y and sum) does not change behavior since they are independent of each other
- `sum` needs nine bits because when we do unsigned addition, values past 255 wrap back around to 0. By adding a bit, we can add any two values from 0 to 255 and still have `sum` evaluate to the correct value
- a module instance is not like calling a Java method because modules are persistent and continuously run rather than being called and then having their functions/data fields accessed
- manually added one case to the testbench to test that the mux works properly and the sum computes the 9 bit unsigned value properly without wrapping

![pixel mux circuit](circuit_sketches/1_pixel_mux.png)

## Day 2 Notes

### Lesson (Lesson Doc and Reference Doc)

- `always @*` reruns when the signals it reads change
  - inside, only use combinational logic `=` 
  - the left side of an assign should be a wire while the left side in an always block should be a reg
- Latch (D latch): level-sensitive memory element holding a 1b value
  - when you write combinational logic (`always @*`) you are describing pure gates with no memory
  - if you write an if or case statement and forget to assign a value in one of the branches, then the path must keep its previous value, but combinational gates cannot remember a previous value
  - this means the synthesis tool must insert a latch (out must stay whatever it was before)
- in Verilog, if even one operand in a comparison is unsigned, the entire comparison becomes unsigned

### HDLBits

#### Always blocks (combinational)

- This is a pretty simple exercise that shows there are two ways to perform combinational logic
  - The first is using an `assign` (e.g., `assign out = a & b;`)
  - The second is using an always block (e.g., inside the block: `if (a & b) out = 1;`)

#### If statement latches

- This is also a pretty simple exercise that simply emphasizes the fact that outputs must be assigned a value so if statements cannot lack an else statement
- syntax is `if (...)` and the body can be inline or below and indented
- multi-line bodies (if and case) must be wrapped with `begin` and `end`

#### Case statement

- case statements work similarly to C switch statements
- you wrap the cases with `case (input e.g., sel)` and `endcase`
- inside you put the possible values of the input (e.g., `2'b01` when sel is 2b wide and has value 1)
- similar to if statements, we avoid latches by having a `default` case at the end

#### Avoiding latches

- more practice with a case statement
- you can avoid a latch by adding default assignments above the case block

### Lab (Pixel Clamp)

- Why is taking value[7:0] wrong for -1 and 256? --> both values rely on bits above the 7th bit so truncating them makes us take a completely different value. Additionally, the pixel output is unsigned and the 2's complement for negative numbers inverts the bit values 
- This lab just involved a simple if/else if/else tree of comparison
- Manually added 3 test cases: negative (-10), high (300), and valid (200) inputs and check that they are properly clamped

![pixel clamp circuit](circuit_sketches/2_pixel_clamp.png)

## Day 3 Notes

### Lesson (Icarus Simulation)

- Simulation: process of creating models that mimic behavior of device you're designing + creating models to exercise the device (test benches)
- The simulator simply models behavior so it can be used for a wide variety of technologies (a synthesizer does need to know the target technology)
- you can use test benches on the device as it is transformed from simulation to synthesizeable description
- Icarus compilation: macro preprocessing -> compilation -> elaboration -> optional optimizations -> code generation
- Libraries: you can list source files on the command line or in a command file so the compiler knows how to find the files of the program 
- You can use the Macro Preprocessor to include library files into a main file; the preprocessor inserts the entire contents of the included file in place of the include directive 
  - you can add directories to the search locations using `iverilog -I/directory/to/search example.v`
- use `-y` flags to tell iverilog compiler to look in the specified directory in order until an appropriate library file is found to resolve the module
- using command files (which contain all source files), you can simplify compilation to `iverilog -c example.cf`
- sometimes we might want to run a simulation with various inputs (e.g., micro-controller with different ROM images)
  - arguments can be entered on the command line and larger amounts of data can be read from files 
  - e.g., `iverilog -osqrt_plusargs.vvp sqrt_plusargs.v sqrt.v`
    - `vvp sqrt_plusargs.vvp +x=81`
  - you can also read them from a file ( like `sqrt.hex`)

### Lesson (Reference Doc)

- for clocked stuff, you wrap it with `always @(posedge clk) begin ... end`
- use `<=` for register updates: right hand side is value before edge, left sstores it after edge
- no `else`: when if/else if are not taken, hold its old value (intentional)
- simulation signals are not just 0 or 1, they can be X (unknown) or Z (undriven/high-Z)
- all clocked values update on the edge so all inputs (right side) are old values

### HDLBits

#### Always blocks (clocked)

- this is a pretty simple exercise where you perform an xor (`^`) operation three different ways
- The first two are both combinational (using `assign` and `always @*`)
- the third way is clocked using `always @(posedge clk)`

#### DFF with reset

- in this exercise I got practice with using reset as a control signal
- when reset is 1 we make the output 0, but if not then it's d

#### DFF with asynchronous reset

- this exercise is very similar to the previous one (DFF with reset)
- the main difference is our reset doesn't have to wait for the rising clk edge
- we implement this with: `always @(posedge clk or posedge areset)` so the everything inside the block reruns immediately if areset changes

### Lab (Shift3)

- PREDICTION: the state after inputs 10, 20, stall 99, 30 should have q0=30, q1=20, q2=10
- blocking assignments would break the shift registers because they occur immediately so if we were to change q0, then q1 would not get the old q0, but the new one
- this lab was fairly simple
- All I really did was add an else if statement to the always block where when rst isn't 1, we check if en is 1 and if it is we use clocked updates to the three output regs
- why does the testbench drive on falling edges and check on rising edges? 
  - I think it drives on falling edges because register changes occur after the rising edge so when we want to update registers we must change the input before the next rising edge (the previous falling edge is the earliest we can change them). We then check on the rising edge and then #1 so that it reads q0, q1, q2 after the <= updates have finished.
- what storage does 3x3 window need? --> we'd need registers for the two sets of 3 registers for the above rows

## Day 4 Notes

### Lesson (Lesson Doc and Reference Doc)

- An image filter computers output pixels by multiplying nearby pixels by coefficiencts and summing the results
- Kernel: the full set of coefficients
- With images, a pixel is an unsigned 8b value since brightness is never negative, but coefficients can be negative
- For this to work, we have to make the pixel value signed, but values over 128 have a 1 at the front which read negative --> add a 0 to the front to make it 9b wide
- multiplying an Nb number by an Mb number needs at most N+M bits -> 8+9 = 17 bit product (signed)
  - in this week's lab we use 20 bits for the output since we'll eventually be adding 9 products in an accumulator which can be as small as `9 * (-32640) = -293760` and as big as `9 * 32385 = 291465` --> if the value is smaller than 20 bits we sign extend

### HDLBits

#### Replication Operator

- this is a very simple exercise that emphasizes that you can replicate a value multiple times using `{num{input}}` 
- this is really useful for sign extending where you can do something like `assign out = {{24{in[7]}}, in};` to sign extend an 8 bit value to 32 bits

#### Signed addition overflow

- this exercise was mainly about how we can check if our sum is outside the range of the 8 bit 2s complement numbers
- all you have to do is check the sign bit (bit 7) and if a and b match but a and b don't match s, then we know we flipped around to the other side

#### The rest of Quick practice

- 255*(-1) = -255
- 255*(-128) = -32640
- 9 * -32640 = -293760
- Python has to enforce ranges because the numbers calculated are pretty small for Python, but the hardware we're working with don't have the range to support these numbers

### Lab (pixel_product)

- this lab combined the things we learned from the HDLBits exercises
- first, we make sure both of our values are signed by taking our unsigned pixel and 0 extending it by 1 bit 
- then, we compute the signed product of coeff and extended pixel, placing this in an intermediate wire 
- finally, we sign extend the intermediate wire so our 20 bit output value contains the correct signed value

## Day 5 Notes

### Lesson (Lesson Doc)

- This lesson is about pipelining
- In the lab, I'll be building a circuit that does a multiplication and addition operation
  - both of these could be completed in one go, but the combinational logic would be slow --> we can put a register between these operations to make our clock speed faster
- wires always carry some bits, so we need in_valid bit to tell us if the inputs are real (if not then we have a bubble)
- each instruction goes through a multiplication stage and an addition stage so we can call it 2 cycles

### Quick Practice

- Pretty simple, just modeling how instructions move through the stages
- We can't use the live input bias in stage 2 because that would be the value to add for the instruction after it giving us the wrong value

![pipelined instructions example](circuit_sketches/5_pipeline.png)

### Lab (pipe_madd)

- I think I learned a lot from this lab
- The main thing I learned was how to use both clocked and combinational logic in the same module
- The first thing is you have to create all your wires and registers that you'll need and you define your combinational logic using wires which runs constantly
- inside your clocked always block, you just put values into registers or move them from register to register
- on resets, you must set ALL existing registers to 0

### Exit Check

- Latency is how long a single instruction takes to go from start to finish while throughput is how many instructions are finished per cycle
- Bias needs a register because addition occurs in the second stage of the pipeline so if we just use the input bias, it's the value for the next operation, not the one in the pipeline

## Day 6 Notes

### Lesson (Lesson Doc & LaForest's Handshake Rules)

- in previous labs, we simply assign a valid bit to data before sending it, but the receiver is not always ready (may be busy)
- we need a ready/valid handshake that lets both sides agree on when data moves (valid is from the sender, ready is from the receiver)
  - a transfer happens at a rising clk edge when both are 1
- once the sender raises valid, it keeps valid high and data unchanged until transfer happens (if two signals keep changing then they keep missing each other which is called `livelock`)
- the sender must not wait for ready before raising valid, but the receiver can wait for valid (avoid `deadlock`)
- receiver can raise/lower ready whenever it needs to
- FSM (finite state machine): circuit that remembers which mode it is in and changes mode when certain conditions are met
  - for this lab, we have COLLECT (getering inputs, in_ready=1, out_valid=0, transitions when 9th input is accepted) and HOLD (group is complete and waiting for receiver, in_ready=0, out_valid=1, transitions when rising edge with out_ready=1)

### Quick Practice

- for this exercise, I learned that you need to keep your clocked and combinational logic completely separate
- transition logic goes in the combinational block, while clocked register assignment goes in clocked block

![HDLBits FSM](circuit_sketches/6_fsm.png)

### Lab (burst9)

- this lab exercised both clocked and combinational logic to check if data is ready to be transferred in and out of the circuit
- we increment count on a rising edge when in_ready and in_valid are both 1; after the 9th accepted input, we enter holding phase with out_valid=1 until out_ready=1. then we clear count and start collecting the next group

### Exit Check

- counting clocks is wrong when in_valid=0 since the sending circuit doesn't have data for our burst9 circuit yet
- a one-cycle done pulse is insufficient because the receiver may not be ready to receive data yet
- a 10th input can't overwrite the completed transaction because once we have all 9 inputs, we don't accept new ones until we've sent our current data out

## Day 7 Notes

### Lesson (Lesson Doc)

- The lab module for day 7 is mac9 which computes one output pixel of a 3x3 image filter
- to filter, you take the 3x3 block of pixels around it (the window) and multiply each pixel by the kernel coefficient in the same position --> sum those 9 products to get the result
- pairs arrive in row-major order (top row left to right to bottom row)
- so far we've only used simulation (Icarus to run code as a program)
- synthesis (we'll use Yosys) translate Verilog (RTL or register-transfer level) into a circuit of gates and registers

### Quick Practice

- [1, 2, 3, 4, 5, 6, 7, 8, 9] with kernel [-1, 0, 1, -2, 0, 2, -1, 0 ,1]
- -1 + 0 + 3 - 8 + 0 + 12 - 7 + 0 + 9 = 8
- the 9th clocked update must add the 9th product (9th coeff and pixel)

### Lab (mac9)

- in this lab, I implemented a multiply and accumulate circuit which uses a valid/ready handshake for 9 input pixels/coeffs
- we use the valid/ready handshake to accept values for pixel and coeff which we multiply and add to result, incrementing count for each new product
- once we hit count=9, we set out_valid=1 and reset count
- in this lab, I implemented stuff from multiple previous days like zero/sign extension, combinational/clocked logic, synchronous reset, and signed arithmetic
- lastly, I built the circut using yosys

![yosys circuit render](circuit_sketches/7_yosys.png)

### Exit Check

- a transfer will occur when transfer_in or transfer_out is 1 (only one will be 1 at a time) --> transfer_in means we accept new values into mac9, and transfer_out means we have a finished result to send out
- we survive backpressure (out_valid=1, out_ready=0) because we keep count=9 and transfer_in=0 so result stays the same until the receiving circuit is ready
- we need at least 9 cycles per output because we only take one pixel/coeff at a time so in order to build a full result, we must wait for 9 cycles
  - in the future, we may be able to build a circuit that can take all 9 coeffs/pixels at a time which would speed up our result
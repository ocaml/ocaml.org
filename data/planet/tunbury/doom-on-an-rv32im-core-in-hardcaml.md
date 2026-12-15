---
title: Doom on an RV32IM core in Hardcaml
description: After ZINC, the Nexys A7 was still on my desk, so I tried something frivolous.
  The ZINC core runs at 50 MHz, roughly a 486-class clock, and Doom was playable on
  a 486. Could a RISC-V core written in Hardcaml run Doom?
url: https://www.tunbury.org/2026/12/10/hardcaml-rv32im/
date: 2026-12-10T18:00:00-00:00
preview_image: https://www.tunbury.org/images/rv32im-doom-board.jpg
authors:
- Mark Elvers
source:
ignore:
keywords:
- core
- ddr2
- doom
- fps
- hardcaml
- instruction
- mhz
- qemu
- vivado
- zinc
---

<p>After <a href="https://www.tunbury.org/2026/12/02/zinc-fpga/">ZINC</a>, the Nexys A7 was still on my desk, so I tried something frivolous. The ZINC core runs at 50 MHz, roughly a 486-class clock, and Doom was playable on a 486. Could a RISC-V core written in Hardcaml run Doom?</p>

<p>Doom on FPGA soft cores is well-trodden ground, so the interest was in doing it in Hardcaml and reusing what ZINC had built: the caches, the DDR2 controller and bridge, and the UART loader. id released Doom’s source under the GPL, and <a href="https://github.com/ozkl/doomgeneric">ozkl/doomgeneric</a> is a portable fork that only needs a port to provide a handful of functions: draw a frame, read a key, sleep and read the clock.</p>

<p><a href="https://github.com/mtelvers/hardcaml-rv32im">mtelvers/hardcaml-rv32im</a> runs shareware Doom at 33 frames per second, and the core passes all 107 of the official RISC-V architecture tests.</p>

<p><img src="https://www.tunbury.org/images/rv32im-doom-board.jpg" alt="Doom running on the Nexys A7"></p>

<p><em>Doom on the Nexys A7, with a USB keyboard on the board’s host port and the VGA output on a monitor</em></p>

<h1>A core that agrees with QEMU</h1>

<p>ZINC was checked instruction by instruction against <code class="language-plaintext highlighter-rouge">ocamlrund</code>, and the same approach works for RISC-V with QEMU as the reference. Run with one instruction per translation block, <code class="language-plaintext highlighter-rouge">qemu-system-riscv32</code> logs the complete register state before every instruction:</p>

<div class="language-plaintext highlighter-rouge"><div class="highlight"><pre class="highlight"><code>qemu-system-riscv32 -M virt -bios none -kernel prog.elf -nographic \
  -accel tcg,one-insn-per-tb=on -d cpu,nochain -D trace.log
</code></pre></div></div>

<p>The simulated system copies QEMU’s <code class="language-plaintext highlighter-rouge">virt</code> machine: RAM at 0x80000000, a 16550 UART at 0x10000000 and the test device at 0x100000, which ends the program. That way, the same ELF runs on both. The lockstep harness loads the ELF into the simulated RAMs, starts from QEMU’s registers, and compares the pc and all 32 registers before every instruction. QEMU has a couple of quirks: it sometimes logs an instruction twice after touching a device, and it keeps running the program’s final <code class="language-plaintext highlighter-rouge">j .</code> for a few steps after the exit; therefore, the harness allows for both.</p>

<p>The first core followed a simple decode-then-execute cycle. Most instructions take two cycles and loads three. Multiply is a 33x33 signed product covering all four variants, and divide is a 32-step shift-and-subtract on magnitudes, which naturally gives RISC-V’s answers for division by zero and <code class="language-plaintext highlighter-rouge">min_int / -1</code>. The test programs, the official riscv-tests (rv32ui and rv32um, 50 of 50) and a picolibc program exercising printf, malloc, qsort and setjmp all matched QEMU at every instruction.</p>

<h1>The board</h1>

<p>Each device was simulated end to end before testing on the actual hardware:</p>

<ul>
  <li>a program UART with ZINC’s loader protocol, which becomes the program’s terminal once it is running;</li>
  <li>a 320x200 framebuffer with a 256-colour palette, in mode 13h’s 640x400 at 70 Hz timing on the VGA port;</li>
  <li>a PS/2 keyboard, using the board’s USB-to-PS/2 bridge with a USB keyboard on the host port;</li>
  <li>and later, sound: an 11025 Hz sample FIFO driving 10-bit PWM on the audio jack.</li>
</ul>

<p>Vivado decided the register file was a “true dual-port RAM” by borrowing the instruction memory’s output register as its address register. That left three of the four byte lanes of main memory with an asynchronous read, so it built them out of 73,000 LUT RAMs! Forcing the register file into distributed RAM fixed that, and splitting memory into 32K-word banks fixed the DRC failure which followed.</p>

<p>doomgeneric ran in QEMU first. Doom wants several megabytes for its zone memory plus the 4 MB WAD, so on the board it needed the 128 MiB of DDR2. I wrote a new cache, shared by the instruction and data ports so there is no coherence problem, and brought over ZINC’s DDR2 bridge and bring-up code. All 55 lockstep programs pass through a tiny 16-line cache with random memory latency. On the hardware, I played Doom E1M1 to the end of the level with a USB keyboard on the board, and it played just like the original!</p>

<h1>Making it quicker</h1>

<p>Doom’s <code class="language-plaintext highlighter-rouge">-timedemo demo1</code> gave a number to chase. The multi-cycle core at 50 MHz managed 10.3 fps. A four-stage pipeline (fetch, decode, execute, memory) with forwarding took that to 18.3 fps, and every lockstep test passed unchanged. Moving to 75 MHz, LiteDRAM’s own user clock, needed a load-use bubble instead of forwarding load data, and the UART had to stop stalling the core when its FIFO was full. That gave 24.5 fps.</p>

<p><img src="https://www.tunbury.org/images/rv32im-doom-fps.png" alt="Doom frames per second at each stage"></p>

<p><em>Doom’s timedemo at each stage of the core and memory system</em></p>

<p>Adding performance counters showed where the time was going: 35% of all cycles were waiting for memory, at about 57 cycles per miss. Widening the cache’s data RAMs so that a whole line moves in or out in one cycle, and growing the cache to 128 KiB halved the misses and gave 31.9 fps. Doing the fill before the write-back, and putting the whole board on LiteDRAM’s 75 MHz clock so the bridge needs no synchronisers, gave 33.1 fps. By then, the game is close to its own 35 fps cap. At that point, the core averaged 1.38 cycles per instruction over Doom’s 8.29 billion instructions, and the whole design used 6.3K LUTs.</p>

<p>Sound effects came next: eight channels mixed in software from the WAD, which costs about 2% of the instructions. There’s no music, as I always play with music off anyway.</p>

<h1>More than a Doom machine</h1>

<p>At that point it seemed worth treating this as an RV32IM core in Hardcaml with Doom as the demonstration, rather than just a Doom machine. That meant machine mode: the CSRs, traps, MRET and the timer interrupt. The riscv-tests now run in their standard environment, and the official <a href="https://github.com/riscv-non-isa/riscv-arch-test">riscv-non-isa/riscv-arch-test</a> suite, generated for this core’s configuration with the Sail model as the reference, passes 94 of 107 on the first run. Access faults, a couple of CSRs which shouldn’t exist without supervisor mode, the CLINT and the timer interrupt accounted for the rest. These were addressed and the board now passes all 107 tests.</p>

<h1>Open-source tools</h1>

<p>ZINC’s DDR2 never worked with openXC7, so I tried again. Every read came back as 0xffffffff. Project X-Ray has no SSTL18, DDR2’s I/O standard, and nextpnr silently configured the pins as LVCMOS outputs with no input buffer at all. It also ignores <code class="language-plaintext highlighter-rouge">INTERNAL_VREF</code>. Using SSTL15 for those pins, whose inputs use the same comparator against the reference voltage, plus a small script that adds the bank’s 0.9 V reference to the bitstream directly, got read leveling working. That is what defeated ZINC.</p>

<p>Timing was the next problem. nextpnr only reached 61 MHz, as the critical path ran from the cache’s tag RAM through the hit comparison to a global stall signal enabling about 5,000 flip-flops. Vivado copes by replicating that net, and nextpnr doesn’t. It was a design inherited from ZINC’s multi-cycle core, so I redesigned the pipeline so that nothing holds or cancels it except registers. A fetch that misses becomes a bubble, and a load or store that misses is replayed, with everything younger cancelled, once its line is in.</p>

<p>With those changes, openXC7 matches Vivado: 75 MHz on a single clock and Doom at 32.7 fps against Vivado’s 32.8.</p>

<h1>What’s left</h1>

<p>Taken branches cost a cycle each, which is 8% of Doom’s cycles, and the branch target path is now the timing limit in both toolchains. A branch predictor would recover most of that, but it’s worth at most a couple of frames per second, and Doom is already close to its limit.</p>

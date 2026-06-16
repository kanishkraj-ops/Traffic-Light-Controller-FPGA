# Fully Parameterized Traffic Light Controller FSM

A robust, synthesizable RTL implementation of a dual-intersection Traffic Light Controller designed in Verilog. This hardware architecture uses a Finite State Machine (FSM) to regulate traffic balance between a primary highway (`hw`) and a secondary country road (`cntry`), complete with integrated counter-based state delays, dynamic sensor inputs (`X`), and full packaging as a Xilinx Vivado IP block.

---

## 📌 Architectural Overview

The core controller manages intersections seamlessly by mapping structural conditions via a sequence of custom timing delays and dynamic state routing.

### Key Hardware Features
* **Moore Automaton Architecture:** Outputs are decoupled from instant input noise, protecting physical system transitions.
* **Integrated Step Counter:** Implements an internal `count_reg[3:0]` logic system to accurately track state durations natively in hardware, minimizing complex behavioral loops.
* **Vivado IP Integration Ready:** Packaged cleanly with customizable external parameters for effortless plug-and-play Block Design development.

---

## 🗺️ RTL Schematic Design

The synthesized netlist shows exactly how Vivado targets and optimizes this sequential controller logic:

![RTL Schematic Design](docs/Screenshot%202026-06-16%20141027.png)  
*Figure 1: Elaborated RTL Schematic layout mapping register paths, combinational multiplexers, and state decoding logic.*

### Circuit Components Explained:
* **`PS_reg[2:0]` & `count_reg[3:0]`:** Dual synchronized register blocks (`RTL_REG_SYNC`) handling the 3-bit state variable definitions alongside a 4-bit interval cycle timer.
* **Transition Logic ROMs (`NS_i`)**: Distributed ROM matrices (`RTL_ROM`) evaluating next-state conditions to optimize look-up tables (LUTs) during implementation mapping.
* **Output Decoders (`hw_i` & `cntry_i`)**: Explicit combinational drivers mapping internal state structures directly onto target output ports.

---

## 📈 Functional Verification & Waveform Analysis

The behavioral simulation traces showcase the active synchronization of signal buses over explicit system cycles:

![Behavioral Simulation Waveform](docs/Screenshot%202026-06-16%20140602.png)  
*Figure 2: Active simulation waveform validating safe state routing transitions under variable conditions.*

### State Decoding Map:
The controller maps its outputs cleanly to 2-bit standard driving values (`00` = Red, `01` = Yellow, `10` = Green):

| Present State | Bus Description String | Highway Output (`hw[1:0]`) | Country Output (`cntry[1:0]`) |
| :--- | :--- | :---: | :---: |
| **`S0` (`000`)** | Highway Green / Country Red | **`2` (`10` / Green)** | **`0` (`00` / Red)** |
| **`S1` (`001`)** | Highway Yellow / Country Red | **`1` (`01` / Yellow)** | **`0` (`00` / Red)** |
| **`S2` (`010`)** | Highway Red / Country Green | **`0` (`00` / Red)** | **`2` (`10` / Green)** |
| **`S3` (`011`)** | Highway Red / Country Yellow | **`0` (`00` / Red)** | **`1` (`01` / Yellow)** |
| **`S4` (`100`)** | Dual-Red Clearance Safety Cycle | **`0` (`00` / Red)** | **`0` (`00` / Red)** |

---

## 📦 Vivado IP Core Customization GUI

The core has been fully packaged into a reusable Xilinx IP module (`controller_v1_0`), exposing parameter initializations directly to Vivado's IP Integrator Block Design GUI.

![Vivado IP Core GUI](docs/Screenshot%202026-06-16%20142506.png)  
*Figure 3: Graphical user interface displaying customizable parameter fields for bus bit-masks and state assignments.*

### Modular Port Definitions
* **`clk`**: Master System Clock input.
* **`rst`**: Synchronous active-high system master reset.
* **`X`**: Vehicle presence proximity sensor input for adaptive country-road switching.
* **`hw[1:0]`**: 2-bit driving vector mapped to the primary highway signal lanes.
* **`cntry[1:0]`**: 2-bit driving vector mapped to the secondary country road signal lanes.

---

workspace:
   ```bash
   git clone [https://github.com/your-username/Traffic-Light-Controller-FPGA.git](https://github.com/your-username/Traffic-Light-Controller-FPGA.git)

# Digital Clock System (Stopwatch & Timer)

**Author:** Gyan Prakash  

---

## 1. Overview
This project presents the design and implementation of a **multi-functional digital clock system** on an FPGA. The system supports both **Stopwatch** and **Timer** modes, with user interaction via push buttons and output displayed on a multiplexed **7-segment display** along with LED indicators.

The design is implemented in Verilog HDL and deployed on the Artix-7 CSG324-100T FPGA using :contentReference[oaicite:1]{index=1}.

---

## 2. Objectives
- Design a dual-mode timing device (Stopwatch and Timer)
- Implement accurate 1-second timing from a 100 MHz clock
- Provide user interaction through push buttons
- Display time using 7-segment multiplexing
- Implement lap functionality with LED indication
- Ensure reliable hardware operation using debounce logic

---

## 3. Features

### 3.1 Stopwatch Mode
- Counts from **00:00 to 99:59**
- Supports start, pause, and lap capture
- Lap indication via sequential LEDs

### 3.2 Timer Mode
- User-defined minutes and seconds
- Counts down to **00:00**
- Automatic stop at completion
- LED blinking indication on completion

### 3.3 Set Mode
- Configurable timer values
- Cycles through:
  - Set seconds
  - Set minutes
  - Exit and store values

### 3.4 Lap Functionality
- Each lap press:
  - Captures current time
  - Activates next LED (up to 6)
- Reset behavior:
  - Lap press while paused clears all laps and resets time

### 3.5 Display System
- 8-digit multiplexed 7-segment display
- Displays:
  - Time (MM:SS)
  - Mode indicator (S for Stopwatch, t for Timer)
  - Set mode indicator ("SEt")

---

## 4. System Architecture

### 4.1 High-Level Architecture
                      +----------------------+
                      |    Push Buttons      |
                      | (Mode, Start, etc.) |
                      +----------+-----------+
                                 |
                                 v
                      +----------------------+
                      |   Debounce Module    |
                      +----------+-----------+
                                 |
                                 v
                      +----------------------+
                      |     Control Unit     |
                      | (Mode, State, Lap)  |
                      +----------+-----------+
                                 |
               +-----------------+-----------------+
               |                                   |
               v                                   v
   +----------------------+           +----------------------+
   |    Clock Divider     |           |     Time Counter     |
   |   (100 MHz → 1 Hz)   |           |   (Min/Sec Logic)    |
   +----------+-----------+           +----------+-----------+
               |                                   |
               +---------------+-------------------+
                               |
                               v
                      +----------------------+
                      |    Display Logic     |
                      | (BCD + Multiplexing)|
                      +----------+-----------+
                                 |
                                 v
                      +----------------------+
                      | 7-Segment Display    |
                      +----------------------+

                                 |
                                 v
                      +----------------------+
                      |    LED Controller    |
                      | (Lap + Blink Logic) |
                      +----------------------+

---

### 4.2 Module Description

#### Main Module (`digital_watch`)
- Integrates all subsystems
- Handles input/output interfacing
- Controls system states and signals

#### Clock Divider
- Generates a **1-second tick** from a 100 MHz clock
- Uses a counter-based approach

#### Control Unit
- Manages:
  - Mode switching
  - Running state (start/pause)
  - Set mode transitions
  - Lap operations

#### Time Counter
- Implements:
  - Stopwatch (count-up)
  - Timer (count-down)
- Handles:
  - Rollover (59 → 00)
  - Auto-stop at completion

#### Debounce Module
- Eliminates mechanical button noise
- Includes:
  - Synchronization stage
  - Stability counter (~20 ms)
  - Edge detection

#### Display Logic
- Converts binary values to BCD
- Uses multiplexing (~760 Hz refresh rate)
- Drives 7-segment display

#### LED Controller
- Manages:
  - Lap LEDs (sequential activation)
  - Blink pattern on timer completion

---

## 5. Input Controls

| Input Button | Function |
|-------------|----------|
| Mode        | Toggle between Stopwatch and Timer |
| Start       | Start / Resume / Increment (Set Mode) |
| Pause       | Pause counting |
| Lap         | Capture lap or reset (if paused) |
| Set         | Enter and cycle through set mode |
| Reset       | System reset |

---

## 6. Hardware Requirements
- FPGA Board: Artix-7 CSG324-100T
- Push Buttons: 6
- 7-Segment Display (8-digit, common anode)
- LEDs for lap indication

---

## 7. Software Requirements
- Verilog HDL
- Xilinx Vivado Design Suite

---

## 8. Implementation Flow

1. Create project in Vivado  
2. Add Verilog source files:
   - `digital_watch.v`
   - `debounce.v`
3. Add constraints file (`.xdc`)
4. Run:
   - Synthesis
   - Implementation
   - Bitstream generation
5. Program FPGA board
6. Verify functionality using push buttons

---

## 9. Project Structure
Digital_Clock_Project/
│
├── digital_watch.v # Main module
├── debounce.v # Debounce logic
├── constraints.xdc # Pin mapping
└── README.md # Documentation

---

## 10. Key Design Considerations
- Accurate time generation using high-frequency clock division
- Robust input handling through debounce logic
- Efficient display using multiplexing
- Modular and scalable design approach
- Clear separation of control and data paths

---

## 11. Future Enhancements
- Add hour format (HH:MM:SS)
- Store and display lap history
- UART/Bluetooth interface for external logging
- Integration with embedded or IoT systems
- Power optimization techniques

---

## 12. Conclusion
The project demonstrates a complete FPGA-based digital timing system integrating control logic, timekeeping, display driving, and user interaction. It highlights practical implementation of synchronous design principles and modular Verilog architecture suitable for real-world embedded applications.

---

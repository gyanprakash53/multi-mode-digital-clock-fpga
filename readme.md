# ⏱️ Digital Clock System | FPGA-Based Stopwatch & Timer

\<p align="center">   \<img src="[https://img.shields.io/badge/HDL-Verilog-blue?style=for-the-badge](https://img.shields.io/badge/HDL-Verilog-blue?style=for-the-badge)" />   \<img src="[https://img.shields.io/badge/FPGA-Artix--7-orange?style=for-the-badge](https://img.shields.io/badge/FPGA-Artix--7-orange?style=for-the-badge)" />   \<img src="[https://img.shields.io/badge/Device-XC7A100T-red?style=for-the-badge](https://img.shields.io/badge/Device-XC7A100T-red?style=for-the-badge)" />   \<img src="[https://img.shields.io/badge/Tool-Vivado-success?style=for-the-badge](https://img.shields.io/badge/Tool-Vivado-success?style=for-the-badge)" /> \</p>

\<p align="center">   \<b>A multifunctional FPGA-based digital timing system featuring Stopwatch, Countdown Timer, Lap Tracking, and an interactive 7-segment display.\</b> \</p>

---

## 📌 Project Overview

The **Digital Clock System** is a multifunctional digital timing device developed using Verilog HDL and implemented on the **Digilent Nexys A7-100T development board**, featuring the AMD/Xilinx Artix-7 XC7A100T FPGA.

The system integrates two primary operating modes:

- **Stopwatch Mode:** Counts elapsed time from 00:00 to 99:59 with start, pause, resume, and lap functionality.
- **Timer Mode:** Allows users to configure minutes and seconds and performs a countdown with automatic stopping and LED completion indication.

Operating with a 100 MHz onboard clock, the system generates a one-second timing pulse and displays the current time through an eight-digit multiplexed seven-segment display.

A dedicated debounce mechanism ensures reliable push-button interaction, while six individual LEDs provide sequential lap indication.

## 🖥️ Hardware Implementation

\<p align="center">
&#x20; \<img src="images/artix7_hardware.jpg" width="85%" alt="Digital Clock System implemented on Digilent Nexys A7-100T Artix-7 FPGA"/>
\</p>

\<p align="center">
&#x20; \<b>Hardware Platform: Digilent Nexys A7-100T\</b>\<br/>
&#x20; AMD/Xilinx Artix-7 XC7A100T FPGA | CSG324 Package
\</p>

### Hardware Specifications

| Component         | Specification                  |
| ----------------- | ------------------------------ |
| Development Board | Digilent Nexys A7-100T         |
| FPGA Family       | AMD/Xilinx Artix-7             |
| FPGA Device       | XC7A100T                       |
| Package           | CSG324                         |
| Speed Grade       | -1                             |
| System Clock      | 100 MHz                        |
| Display           | 8-digit common-anode 7-segment |
| User Interface    | Push Buttons and Switches      |
| Output Indicators | 7 LEDs                         |

## ✨ Key Features

| Feature              | Description                                             |
| -------------------- | ------------------------------------------------------- |
| Dual Operating Modes | Stopwatch and Countdown Timer                           |
| Stopwatch            | Counts from 00:00 to 99:59                              |
| Countdown Timer      | User-configurable minutes and seconds                   |
| Start / Pause        | Start, resume and pause timing                          |
| Lap Tracking         | Captures lap time and activates six LEDs sequentially   |
| Timer Completion     | Automatic stop at 00:00                                 |
| LED Notification     | All seven LEDs blink on timer completion                |
| Time Configuration   | Independently configure seconds and minutes             |
| Display              | 8-digit multiplexed seven-segment display               |
| Button Debouncing    | Synchronization, stability filtering and edge detection |
| Clock Generation     | 100 MHz to 1 Hz timing pulse                            |

## 🏗️ System Architecture

The design follows a modular synchronous digital architecture.

```mermaid
flowchart TD
    A["100 MHz FPGA Clock"] --> B["Clock & Timing Logic"]
    C["Push Button Inputs"] --> D["Debounce Modules"]
    D --> E["Control Logic"]
    B --> F["Timekeeping Unit"]
    E --> F
    F --> G["Stopwatch / Timer Counters"]
    G --> H["BCD Conversion"]
    H --> I["Display Multiplexer"]
    I --> J["8-Digit 7-Segment Display"]
    E --> K["Lap Controller"]
    F --> K
    K --> L["Six Lap LEDs"]
    F --> M["Timer Completion Logic"]
    M --> N["LED Blinking Controller"]
```

### Functional Modules

| Module          | Function                                                |
| --------------- | ------------------------------------------------------- |
| `digital_watch` | Main system integration and control                     |
| Clock Divider   | Generates a one-second timing pulse                     |
| Debounce        | Filters mechanical push-button noise                    |
| Control Logic   | Manages modes, start, pause, set and lap operations     |
| Time Counter    | Implements stopwatch and countdown operations           |
| Display Logic   | BCD conversion, digit selection and segment decoding    |
| LED Controller  | Sequential lap indication and timer completion blinking |

## ⚙️ Operating Modes

### 1. Stopwatch Mode

- Starts counting from 00:00.
- Supports start, pause and resume operations.
- Counts seconds and minutes up to 99:59.
- Captures lap time when the lap button is pressed during operation.
- Activates up to six lap LEDs sequentially.
- Pressing lap while paused resets the displayed time and lap indicators.

### 2. Countdown Timer Mode

- Allows the user to configure the desired countdown duration.
- Supports minutes from 00–99 and seconds from 00–59.
- Counts down automatically at one-second intervals.
- Stops automatically when the countdown reaches 00:00.
- Activates a four-cycle LED blinking sequence when the timer completes.

### 3. Timer Configuration Mode

The SET button cycles through three states:

1. **Set Seconds:** Increment seconds using the START button.
2. **Set Minutes:** Increment minutes using the START button.
3. **Save & Exit:** Store the configured timer values.

The display shows the setting indicator along with the configured MM\:SS values.

## 🎮 User Interface & Controls

| Push Button | Function                                 |
| ----------- | ---------------------------------------- |
| MODE        | Switch between Stopwatch and Timer       |
| START       | Start / Resume / Increment setting value |
| PAUSE       | Pause the current operation              |
| LAP         | Capture lap or reset when paused         |
| SET         | Enter and navigate timer configuration   |
| RESET       | Reset system to initial state            |

### LED Indicators

| LED       | Function                    |
| --------- | --------------------------- |
| LED0      | Timer completion indication |
| LED1–LED6 | Sequential lap indicators   |

## 🖥️ Display Implementation

The system uses an eight-digit common-anode seven-segment display.

**Display characteristics:**

- Active-low anode selection.
- Active-low segment control.
- Eight-digit time-multiplexed architecture.
- Binary-to-BCD conversion for minutes and seconds.
- Approximate 760 Hz digit refresh frequency.

**Display representations:**

| Operating State | Display    |
| --------------- | ---------- |
| Stopwatch       | S MM\:SS   |
| Timer           | t MM\:SS   |
| Set Mode        | SEt MM\:SS |

## 🔧 Hardware & Software Requirements

### Hardware

- Digilent Nexys A7-100T development board
- AMD/Xilinx Artix-7 XC7A100T FPGA
- 100 MHz onboard clock
- Eight-digit seven-segment display
- Push buttons and onboard LEDs

### Software

- Verilog HDL
- Xilinx Vivado Design Suite
- Xilinx Design Constraints (XDC)

## 🔬 Implementation Workflow

The design follows a standard FPGA development process.

```mermaid
flowchart TD
    A["Design Specification"] --> B["RTL Development"]
    B --> C["Module Integration"]
    C --> D["Button Debounce Implementation"]
    D --> E["XDC Pin Assignment"]
    E --> F["RTL Synthesis"]
    F --> G["Implementation"]
    G --> H["Bitstream Generation"]
    H --> I["FPGA Programming"]
    I --> J["Hardware Verification"]
```

### Development Steps

1. Develop the main digital watch module using Verilog HDL.
2. Implement independent debounce circuits for all push buttons.
3. Design the one-second clock enable using the 100 MHz system clock.
4. Implement stopwatch and countdown timer logic.
5. Develop timer configuration and lap functionality.
6. Implement BCD conversion and seven-segment multiplexing.
7. Assign FPGA pins through the XDC constraints file.
8. Execute synthesis, implementation and bitstream generation in Vivado.
9. Program the FPGA and validate the system using physical push buttons and display outputs.

## 📂 Repository Structure

```text
Digital-Clock-System/
│
├── digital_watch.v
│
├── constraints.xdc
│
├── images/
│   └── artix7_hardware.jpg
│
├── docs/
│   └── problem_statement.pdf
│
└── README.md
```

## 📊 Design Specifications

| Parameter       | Value                |
| --------------- | -------------------- |
| FPGA Device     | XC7A100T             |
| Package         | CSG324               |
| Speed Grade     | -1                   |
| Input Clock     | 100 MHz              |
| Clock Period    | 10 ns                |
| Timing Interval | 1 second             |
| Stopwatch Range | 00:00–99:59          |
| Timer Range     | 00:00–99:59          |
| Display Digits  | 8                    |
| Lap Indicators  | 6                    |
| Button Debounce | 20 ms                |
| Display Refresh | Approximately 760 Hz |
| LED Blink Delay | 200 ms per state     |

## 🚀 Future Enhancements

- Extend the display to HH\:MM\:SS.
- Implement lap-time storage and retrieval.
- Introduce UART-based monitoring and external logging.
- Integrate Bluetooth or IoT connectivity.
- Explore power and resource optimization.

## 🎯 Engineering Concepts Demonstrated

- RTL Design using Verilog HDL
- Synchronous Digital Design
- Clock Division and Clock Enable Generation
- Finite State Machine Design
- Counter Architecture
- Push-Button Synchronization and Debouncing
- Binary-to-BCD Conversion
- Seven-Segment Display Multiplexing
- FPGA Pin Planning and XDC Constraints
- FPGA Synthesis, Implementation and Hardware Deployment

## 👨‍💻 Author

**Gyan Prakash**

VLSI Design | FPGA Development | RTL Design | Digital Electronics

Interested in FPGA Architecture, Digital Design, ASIC Physical Design and Hardware Innovation.

---

\<p align="center">
&#x20; \<b>Designed with Verilog HDL. Implemented on Artix-7 FPGA.\</b>
&#x20; \<br/>
&#x20; \<i>From RTL design to real hardware implementation.\</i>
\</p>

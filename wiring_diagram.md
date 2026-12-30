# Pool Ball Server — Wiring Diagram & Pinout Guide

This guide matches the pin assignments in [code.py](file:///p:/3D-Printing/Kent_Models/PoolBallServer/PoolBallServer/code.py) for the **Seeed Studio XIAO ESP32-C6**, **ULN2003 Stepper Driver**, **5V 28BYJ-48 Stepper Motor**, **three active-LOW tactile switches**, and the **illuminated Trigger Switch status LED**.

---

## 1. System Schematic

![Pool Ball Server Wiring Diagram](./wiring_diagram.svg)

<details>
<summary>Mermaid Source (for viewers with Mermaid enabled)</summary>

```mermaid
flowchart LR
    subgraph PWR["Power Source"]
        USB["USB-C Battery Pack\n(5V Output)"]
    end

    subgraph MCU["Seeed Studio XIAO ESP32-C6"]
        USBC["USB-C Port"]
        VBUS["5V (VBUS) Pin"]
        GND_MCU["GND Pin"]
        D0["D0 (GPIO0)"]
        D1["D1 (GPIO1)"]
        D2["D2 (GPIO2)"]
        D3["D3 (GPIO21)"]
        D4["D4 (GPIO22) - Pull-Up"]
        D5["D5 (GPIO23) - Pull-Up"]
        D6["D6 (GPIO16) - Pull-Up"]
        D7["D7 (GPIO17) - LED Out"]
    end

    subgraph DRV["ULN2003 Driver Board"]
        IN1["IN1"]
        IN2["IN2"]
        IN3["IN3"]
        IN4["IN4"]
        VCC_DRV["+ (5V Power)"]
        GND_DRV["- (GND)"]
        J_MOT["5-Pin JST-XH Header"]
    end

    subgraph MOT["Stepper Motor"]
        M28["5V 28BYJ-48\nStepper Motor"]
    end

    subgraph SW["Tactile Switches (Active-LOW) & Status LED"]
        SW_TRIG["Trigger Switch (90° Serve)"]
        LED_TRIG["Trigger Built-in LED\n(Adafruit #3433 - Internal 1KΩ)"]
        SW_FWD["Nudge Forward"]
        SW_REV["Nudge Backward"]
        GND_BUS(("Common GND Bus"))
    end

    USB ==>|"USB-C Cable"| USBC
    VBUS ==>|"+5V (Red)"| VCC_DRV
    GND_MCU ==>|"GND (Black)"| GND_DRV
    GND_MCU --- GND_BUS

    D0 -->|"Signal"| IN1
    D1 -->|"Signal"| IN2
    D2 -->|"Signal"| IN3
    D3 -->|"Signal"| IN4

    J_MOT <==>|"Keyed 5-Wire Plug"| M28

    D4 --- SW_TRIG
    SW_TRIG --- GND_BUS

    D7 -->|"Anode (+)"| LED_TRIG
    LED_TRIG ---|"Cathode (-)"| GND_BUS

    D5 --- SW_FWD
    SW_FWD --- GND_BUS

    D6 --- SW_REV
    SW_REV --- GND_BUS
```

</details>

---

## 2. Physical Board Pinout Layout (Top View)

Looking down at the **Seeed Studio XIAO ESP32-C6** with the **USB-C port at the top**:

```text
                  [ USB-C Port ]
              +--------------------+
   ULN2003 IN1 <-- | D0          5V  | --> ULN2003 (+) 5V
   ULN2003 IN2 <-- | D1          GND | --> Common GND (ULN2003 (-), Switches, LED (-))
   ULN2003 IN3 <-- | D2          3V3 |     (Unused)
   ULN2003 IN4 <-- | D3          D10 |     (Unused)
Trigger Switch <-- | D4           D9 |     (Unused)
 Nudge Forward <-- | D5           D8 |     (Unused)
Nudge Backward <-- | D6           D7 | --> Trigger Switch LED (+) [Direct - Built-in 1KΩ]
              +--------------------+
```

---

## 3. Pin-by-Pin Connection Table

| From (XIAO ESP32-C6) | GPIO | To Component | Target Pin / Terminal | Wire Function |
| :--- | :--- | :--- | :--- | :--- |
| **`5V`** (Right row, pin 1) | — | ULN2003 Board | **`+` (5V)** | 5V Motor Power (from USB-C VBUS) |
| **`GND`** (Right row, pin 2) | — | ULN2003, Switches, LED | **`-` (GND)**, Switch Commons, LED `-` | Common Ground Bus |
| **`D0`** (Left row, pin 1) | `GPIO0` | ULN2003 Board | **`IN1`** | Stepper Phase A |
| **`D1`** (Left row, pin 2) | `GPIO1` | ULN2003 Board | **`IN2`** | Stepper Phase B |
| **`D2`** (Left row, pin 3) | `GPIO2` | ULN2003 Board | **`IN3`** | Stepper Phase C |
| **`D3`** (Left row, pin 4) | `GPIO21` | ULN2003 Board | **`IN4`** | Stepper Phase D |
| **`D4`** (Left row, pin 5) | `GPIO22` | Trigger Switch | **Switch Terminal A** (Term B → `GND`) | Active-LOW 90° Release |
| **`D5`** (Left row, pin 6) | `GPIO23` | Nudge Fwd Switch | **Switch Terminal A** (Term B → `GND`) | Active-LOW Nudge Forward |
| **`D6`** (Left row, pin 7) | `GPIO16` | Nudge Rev Switch | **Switch Terminal A** (Term B → `GND`) | Active-LOW Nudge Backward |
| **`D7`** (Right row, pin 7) | `GPIO17` | Trigger Switch LED | **LED Anode `+` Direct** (Cathode `-` → `GND`) | Status LED (`Steady` / `Fast` / `Slow`) |

---

## 4. Trigger Switch LED Behavior & Hardware Note (Adafruit #3433)

| System State | Trigger LED State | Blink Rate (`code.py`) |
| :--- | :--- | :--- |
| **Standby (Idle)** | **Steady ON** | Continuous `HIGH` (`3.3V`) |
| **Trigger Pressed (90° Rotation)** | **Fast Blink** | Toggles every `70 ms` (~7 Hz flash) during rotation |
| **Nudge Forward / Backward Held** | **Slow Blink** | Toggles every `250 ms` (~2 Hz flash) while button held |

> [!NOTE]
> **No External Resistor Needed (Adafruit #3433 Mini Illuminated Pushbutton):**
> The Adafruit #3433 switch includes a **built-in `1 KΩ` current-limiting resistor** inside the switch body. Wire **`D7` directly to the `+` (Anode) lug** and the **`-` (Cathode) lug directly to `GND`** (you can bridge the switch's `-` LED lug straight to its `GND` switch lug right at the button so only 3 wires run back to the XIAO: `D4`, `D7`, and `GND`).

---

## 5. Hardware & Assembly Notes

> [!IMPORTANT]
> **ULN2003 Power Jumper (`ON/OFF` Jumper Cap):**
> Ensure the plastic jumper cap next to the `+ / -` power pins on the ULN2003 board is **installed** (bridging the two pins). If that jumper is removed, the LEDs will still blink when you press a button, but no 5V power will reach the motor coils.

> [!TIP]
> **USB-C Power Pack Auto-Shutoff:**
> Because [code.py](file:///p:/3D-Printing/Kent_Models/PoolBallServer/PoolBallServer/code.py) immediately de-energizes the stepper coils after each move (`deenergize_coils()`), the idle current draw is low (~30–45 mA including the steady Trigger LED). If your USB power bank turns off after 30–60 seconds of idle time, enable its "Low-Current / Trickle-Charge Mode" or use a power pack without auto-shutoff. I have added a routine to pulse the keep-alive every 10 seconds for 200ms to keep the power bank from sleeping. The timeout is set to 15 minutes.                   

### Quick Bench Verification Checklist
1. **Standby Check:** Plug in USB-C power. The **Trigger Switch LED (`D7`) should glow steady ON**, and all four ULN2003 phase LEDs (`A, B, C, D`) should be **OFF**.
2. **Test Nudge Forward (`D5`) & Backward (`D6`):** Hold either Nudge button—the **Trigger Switch LED should blink slowly** while the shaft rotates, then return to **steady ON** (and ULN2003 LEDs turn **OFF**) immediately when released.
3. **Test Trigger (`D4`):** Press the Trigger button—the **Trigger Switch LED should blink rapidly** while the star wheel turns 90°, then return to **steady ON** once the serve completes.

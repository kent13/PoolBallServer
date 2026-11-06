# Pool Ball Server — Wiring Diagram & Pinout Guide

This guide matches the pin assignments in [code.py](file:///p:/3D-Printing/Kent_Models/PoolBallServer/PoolBallServer/code.py) for the **Seeed Studio XIAO ESP32-C6**, **ULN2003 Stepper Driver**, **5V 28BYJ-48 Stepper Motor**, and **three active-LOW tactile switches**.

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

    subgraph SW["Tactile Switches (Active-LOW)"]
        SW_TRIG["Trigger (90° Serve)"]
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
   ULN2003 IN2 <-- | D1          GND | --> Common GND (ULN2003 (-) & All 3 Switches)
   ULN2003 IN3 <-- | D2          3V3 |     (Unused)
   ULN2003 IN4 <-- | D3          D10 |     (Unused)
Trigger Switch <-- | D4           D9 |     (Unused)
 Nudge Forward <-- | D5           D8 |     (Unused)
Nudge Backward <-- | D6           D7 |     (Unused)
              +--------------------+
```

---

## 3. Pin-by-Pin Connection Table

| From (XIAO ESP32-C6) | GPIO | To Component | Target Pin / Terminal | Wire Function |
| :--- | :--- | :--- | :--- | :--- |
| **`5V`** (Right row, pin 1) | — | ULN2003 Board | **`+` (5V)** | 5V Motor Power (from USB-C VBUS) |
| **`GND`** (Right row, pin 2) | — | ULN2003 & Switches | **`-` (GND)** & Switch Commons | Common Ground Bus |
| **`D0`** (Left row, pin 1) | `GPIO0` | ULN2003 Board | **`IN1`** | Stepper Phase A |
| **`D1`** (Left row, pin 2) | `GPIO1` | ULN2003 Board | **`IN2`** | Stepper Phase B |
| **`D2`** (Left row, pin 3) | `GPIO2` | ULN2003 Board | **`IN3`** | Stepper Phase C |
| **`D3`** (Left row, pin 4) | `GPIO21` | ULN2003 Board | **`IN4`** | Stepper Phase D |
| **`D4`** (Left row, pin 5) | `GPIO22` | Trigger Switch | **Terminal A** (Terminal B → `GND`) | Active-LOW 90° Release |
| **`D5`** (Left row, pin 6) | `GPIO23` | Nudge Fwd Switch | **Terminal A** (Terminal B → `GND`) | Active-LOW Nudge Forward |
| **`D6`** (Left row, pin 7) | `GPIO16` | Nudge Rev Switch | **Terminal A** (Terminal B → `GND`) | Active-LOW Nudge Backward |

---

## 4. Hardware & Assembly Notes

> [!IMPORTANT]
> **ULN2003 Power Jumper (`ON/OFF` Jumper Cap):**
> Ensure the plastic jumper cap next to the `+ / -` power pins on the ULN2003 board is **installed** (bridging the two pins). If that jumper is removed, the LEDs will still blink when you press a button, but no 5V power will reach the motor coils.

> [!TIP]
> **USB-C Power Pack Auto-Shutoff:**
> Because [code.py](file:///p:/3D-Printing/Kent_Models/PoolBallServer/PoolBallServer/code.py) immediately de-energizes the stepper coils after each move (`deenergize_coils()`), the idle current draw is only ~25–40 mA (just the XIAO ESP32-C6). Some consumer USB power banks turn off their 5V output after 30–60 seconds if current stays below ~60 mA.
> - **If your power bank shuts off while idle:** Use a power bank with "Low-Current / Trickle-Charge Mode" (often activated by double-pressing or holding the power bank button), or a simple USB battery holder without auto-shutoff.

### Quick Bench Verification Checklist
1. **Before mounting the star wheel:** Plug in the USB-C cable and verify all four LEDs (`A, B, C, D`) on the ULN2003 board are **OFF** when idle.
2. **Test Nudge Forward (`D5`):** Hold the Nudge Forward button—all four LEDs should glow/flicker and the shaft should turn smoothly; release the button and verify all four LEDs turn **completely OFF**.
3. **Test Nudge Backward (`D6`):** Hold Nudge Backward and verify the shaft reverses direction and LEDs turn off on release.
4. **Test Trigger (`D4`):** Tap and hold the Trigger button—the motor should rotate exactly **90° (quarter turn)**, turn off all LEDs, and wait until you release and press again before serving the next ball.


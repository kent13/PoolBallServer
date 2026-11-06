# Pool Ball Server - Controller Firmware (CircuitPython)
# Target MCU: Seeed Studio XIAO ESP32-C6
# Motor: 5V 28BYJ-48 Stepper Motor + ULN2003 Driver Board
# Controls: 3 Active-LOW Tactile Switches (Trigger 90°, Nudge Forward, Nudge Backward)

import time
import board
import digitalio

# ==========================================
# 1. PIN DEFINITIONS (Seeed XIAO ESP32-C6)
# ==========================================
# ULN2003 Driver Inputs (IN1, IN2, IN3, IN4)
COIL_PINS = (board.D0, board.D1, board.D2, board.D3)

# Active-LOW Pushbuttons (Connect switch between Pin and GND)
PIN_TRIGGER = board.D4        # Single press -> 90-degree star wheel rotation (1 ball release)
PIN_NUDGE_FWD = board.D5      # Hold/press -> fine alignment forward
PIN_NUDGE_REV = board.D6      # Hold/press -> fine alignment backward

# ==========================================
# 2. STEPPER CONFIGURATION (28BYJ-48)
# ==========================================
# Standard 28BYJ-48 has ~4096 half-steps per 360° output shaft revolution
# (64 steps/rev rotor * 64:1 gear reduction = 4096 half-steps/rev)
STEPS_PER_REV = 4096
STEPS_90_DEG = STEPS_PER_REV // 4   # 1024 half-steps per 90-degree release
NUDGE_CHUNK_STEPS = 8               # Steps per loop iteration while holding nudge button

# Step delay in seconds (0.0012s = 1.2ms per half-step -> ~1.2 seconds per 90° release)
# Increase slightly (e.g., 0.0015 - 0.002) if more torque is needed to push a heavy ball
STEP_DELAY = 0.0012
NUDGE_DELAY = 0.0020
DEBOUNCE_DELAY = 0.05               # 50ms switch debounce

# 8-step half-stepping sequence for smooth torque and accuracy on 28BYJ-48
HALF_STEP_SEQ = (
    (1, 0, 0, 0),
    (1, 1, 0, 0),
    (0, 1, 0, 0),
    (0, 1, 1, 0),
    (0, 0, 1, 0),
    (0, 0, 1, 1),
    (0, 0, 0, 1),
    (1, 0, 0, 1),
)

# If the motor spins the wrong direction for your gate orientation, flip this to -1
DIRECTION_SIGN = 1

# ==========================================
# 3. HARDWARE INITIALIZATION
# ==========================================
coils = []
for pin in COIL_PINS:
    c = digitalio.DigitalInOut(pin)
    c.direction = digitalio.Direction.OUTPUT
    c.value = False  # Start de-energized
    coils.append(c)


def make_button(pin):
    btn = digitalio.DigitalInOut(pin)
    btn.direction = digitalio.Direction.INPUT
    btn.pull = digitalio.Pull.UP  # Active-LOW: True when released, False when pressed
    return btn


btn_trigger = make_button(PIN_TRIGGER)
btn_nudge_fwd = make_button(PIN_NUDGE_FWD)
btn_nudge_rev = make_button(PIN_NUDGE_REV)

# Track current phase index (0..7) so consecutive moves don't jump phases
current_step_index = 0


# ==========================================
# 4. MOTOR CONTROL FUNCTIONS
# ==========================================
def deenergize_coils():
    """Immediately cut power to all stepper coils to prevent battery drain and motor heating."""
    for coil in coils:
        coil.value = False


def step_motor(steps, direction=1, delay=STEP_DELAY):
    """
    Move the stepper motor by `steps` half-steps in `direction` (+1 or -1).
    Does NOT automatically de-energize inside the loop so continuous nudging stays smooth;
    callers must call deenergize_coils() inside a try/finally block.
    """
    global current_step_index
    step_dir = direction * DIRECTION_SIGN
    seq_len = len(HALF_STEP_SEQ)

    for _ in range(steps):
        current_step_index = (current_step_index + step_dir) % seq_len
        pattern = HALF_STEP_SEQ[current_step_index]
        for i in range(4):
            coils[i].value = bool(pattern[i])
        time.sleep(delay)


def serve_one_ball():
    """Rotate star wheel 90 degrees to serve one pool ball, then immediately de-energize."""
    print("Serving ball (90 deg)...")
    try:
        step_motor(STEPS_90_DEG, direction=1, delay=STEP_DELAY)
    finally:
        deenergize_coils()
    print("Serve complete. Coils de-energized.")


# ==========================================
# 5. MAIN EVENT LOOP
# ==========================================
deenergize_coils()
print("Pool Ball Server Ready.")
print("  D4: Trigger (90-deg release)")
print("  D5: Nudge Forward")
print("  D6: Nudge Backward")

while True:
    # 1. Trigger Button (Active-LOW: False = Pressed)
    if not btn_trigger.value:
        time.sleep(DEBOUNCE_DELAY)
        if not btn_trigger.value:
            serve_one_ball()
            # Wait for trigger button release so holding it doesn't dump all 12 balls
            while not btn_trigger.value:
                time.sleep(0.02)
            time.sleep(DEBOUNCE_DELAY)

    # 2. Nudge Forward Button (Continuous while held, immediate de-energize on release)
    elif not btn_nudge_fwd.value:
        try:
            while not btn_nudge_fwd.value:
                step_motor(NUDGE_CHUNK_STEPS, direction=1, delay=NUDGE_DELAY)
        finally:
            deenergize_coils()
        time.sleep(DEBOUNCE_DELAY)

    # 3. Nudge Backward Button (Continuous while held, immediate de-energize on release)
    elif not btn_nudge_rev.value:
        try:
            while not btn_nudge_rev.value:
                step_motor(NUDGE_CHUNK_STEPS, direction=-1, delay=NUDGE_DELAY)
        finally:
            deenergize_coils()
        time.sleep(DEBOUNCE_DELAY)

    else:
        # Idle poll delay
        time.sleep(0.01)


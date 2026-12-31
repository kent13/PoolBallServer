# Pool Ball Server - Controller Firmware (CircuitPython)
# Target MCU: Seeed Studio XIAO ESP32-C6
# Motor: 5V 28BYJ-48 Stepper Motor + ULN2003 Driver Board
# Controls: 3 Active-LOW Tactile Switches (Trigger 90°, Nudge Forward, Nudge Backward)
# Status LED: Trigger Switch LED (Steady in Standby, Fast Blink on 90° Serve, Slow Blink on Nudge)

import time
import alarm
import board
import digitalio

# ==========================================
# 1. PIN DEFINITIONS (Seeed XIAO ESP32-C6)
# ==========================================
# ULN2003 Driver Inputs (IN1, IN2, IN3, IN4)
COIL_PINS = (board.D0, board.D1, board.D2, board.D3)

# Active-LOW Pushbuttons (Connect switch contacts between Pin and GND)
PIN_TRIGGER = board.D4        # Single press -> 90-degree star wheel rotation (1 ball release)
PIN_NUDGE_FWD = board.D5      # Hold/press -> fine alignment forward
PIN_NUDGE_REV = board.D6      # Hold/press -> fine alignment backward

# Trigger Switch Built-in LED (Adafruit #3433 has a built-in 1K resistor: connect D7 directly to LED+, LED- to GND)
PIN_TRIGGER_LED = board.D7    # Bottom-right pin on XIAO ESP32-C6 (right opposite D6)

# ==========================================
# 2. STEPPER & LED CONFIGURATION (28BYJ-48)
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

# Trigger LED Blink Half-Periods (seconds per toggle)
LED_FAST_BLINK_INTERVAL = 0.07      # Fast blink during 90° rotation (~7 Hz flash)
LED_SLOW_BLINK_INTERVAL = 0.25      # Slow blink while nudge buttons are pressed (~2 Hz flash)

# ==========================================
# 2B. USB POWER BANK KEEP-ALIVE CONFIGURATION
# ==========================================
# Pulses opposing stepper coils briefly while idle so USB-C battery packs don't auto-shutoff.
# Opposing coils cancel magnetically -> zero motor movement, zero drift, ~6.7% duty cycle (~0.08W avg -> stays cool).
# Note: Many power bank ICs (e.g., IP5306, ~32s timeout) filter out short 200ms pulses and need ~1s at >250mA.
KEEPALIVE_ENABLED = True
KEEPALIVE_INTERVAL = 15.0           # Seconds between pulses (well inside ~30s shutoff window)
KEEPALIVE_PULSE_DURATION = 1.0      # Pulse duration in seconds (1.0s beats 1s averaging filters; still interruptible in <10ms)
KEEPALIVE_TIMEOUT = 15 * 60         # Stop keep-alive after 15 minutes (900s) with no button presses so pack can sleep
DEEP_SLEEP_ON_TIMEOUT = True        # Enter ESP32-C6 deep sleep (<0.05mA) on timeout so USB power pack shuts down cleanly
STATUS_PRINT_INTERVAL = 10.0        # Print keep-alive timeout status to REPL every 10 seconds
# Opposing-coil pattern (both cancel magnetic torque cleanly):
#   (1, 0, 1, 0) -> ~150-180mA load pulse (light)
#   (1, 1, 1, 1) -> ~300-340mA load pulse (cancels both Phase A & B — clears stubborn power bank thresholds)
KEEPALIVE_COIL_PATTERN = (1, 1, 1, 1)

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

trigger_led = digitalio.DigitalInOut(PIN_TRIGGER_LED)
trigger_led.direction = digitalio.Direction.OUTPUT
trigger_led.value = True  # Steady ON in standby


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
last_led_toggle_time = time.monotonic()
last_keepalive_time = time.monotonic()
last_button_time = time.monotonic()
last_status_print_time = time.monotonic()
keepalive_timed_out = False


# ==========================================
# 4. MOTOR & LED CONTROL FUNCTIONS
# ==========================================
def set_led_standby():
    """Restore the trigger switch LED to steady ON for standby mode."""
    trigger_led.value = True


def update_led_blink(interval):
    """Non-blocking LED toggle based on `time.monotonic()` so stepping stays smooth."""
    global last_led_toggle_time
    now = time.monotonic()
    if (now - last_led_toggle_time) >= interval:
        trigger_led.value = not trigger_led.value
        last_led_toggle_time = now


def deenergize_coils():
    """Immediately cut power to all stepper coils to prevent battery drain and motor heating."""
    for coil in coils:
        coil.value = False


def enter_deep_sleep():
    """
    Shut down stepper coils, turn off the Trigger LED, and put the XIAO ESP32-C6 into
    indefinite deep sleep (<0.05mA) so the USB battery pack auto-shuts off cleanly.
    Wake by pressing the battery pack power button, replugging USB-C, or pressing XIAO Reset.
    """
    deenergize_coils()
    trigger_led.value = False
    print("Inactivity timeout ({} min) reached. Entering deep sleep so power pack can shut down...".format(
        int(KEEPALIVE_TIMEOUT // 60)
    ))
    time.sleep(0.2)  # Allow serial message to flush if REPL is attached
    alarm.exit_and_deep_sleep_until_alarms()


def format_mm_ss(seconds):
    """Format a duration in seconds as MM:SS for readable REPL status logs."""
    total = max(0, int(seconds))
    return "{:02d}:{:02d}".format(total // 60, total % 60)


def print_keepalive_status(now):
    """Print current KEEPALIVE_TIMEOUT status to the serial REPL."""
    idle = now - last_button_time
    if not KEEPALIVE_ENABLED:
        print("Keep-alive status: DISABLED | Idle: {}".format(format_mm_ss(idle)))
    elif keepalive_timed_out:
        print("Keep-alive status: TIMED OUT | Idle: {} / {} (waiting for power pack sleep)".format(
            format_mm_ss(idle), format_mm_ss(KEEPALIVE_TIMEOUT)
        ))
    else:
        remaining = max(0.0, KEEPALIVE_TIMEOUT - idle)
        print("Keep-alive status: ACTIVE | Idle: {} | Remaining: {} / {}".format(
            format_mm_ss(idle), format_mm_ss(remaining), format_mm_ss(KEEPALIVE_TIMEOUT)
        ))


def pulse_keepalive():
    """
    Briefly energize magnetically opposing coils to draw a short load spike (~160-200mA)
    that resets a USB power bank's auto-shutoff timer without moving the stepper motor.
    Exits immediately if any button is pressed so input latency stays < 10ms.
    """
    global last_keepalive_time
    start = time.monotonic()
    try:
        for i in range(4):
            coils[i].value = bool(KEEPALIVE_COIL_PATTERN[i])
        while (time.monotonic() - start) < KEEPALIVE_PULSE_DURATION:
            if (not btn_trigger.value) or (not btn_nudge_fwd.value) or (not btn_nudge_rev.value):
                break
            time.sleep(0.01)
    finally:
        deenergize_coils()
    last_keepalive_time = time.monotonic()


def step_motor(steps, direction=1, delay=STEP_DELAY, blink_interval=None):
    """
    Move the stepper motor by `steps` half-steps in `direction` (+1 or -1).
    If `blink_interval` is provided, toggles the trigger LED at that interval while moving.
    Callers must call deenergize_coils() inside a try/finally block.
    """
    global current_step_index
    step_dir = direction * DIRECTION_SIGN
    seq_len = len(HALF_STEP_SEQ)

    for _ in range(steps):
        if blink_interval is not None:
            update_led_blink(blink_interval)
        current_step_index = (current_step_index + step_dir) % seq_len
        pattern = HALF_STEP_SEQ[current_step_index]
        for i in range(4):
            coils[i].value = bool(pattern[i])
        time.sleep(delay)


def serve_one_ball():
    """Rotate star wheel 90 degrees with fast LED blink, then de-energize & restore steady LED."""
    global last_led_toggle_time
    print("Serving ball (90 deg)...")
    last_led_toggle_time = time.monotonic()
    trigger_led.value = False  # Immediate visual feedback on button press
    try:
        step_motor(
            STEPS_90_DEG,
            direction=1,
            delay=STEP_DELAY,
            blink_interval=LED_FAST_BLINK_INTERVAL,
        )
    finally:
        deenergize_coils()
        set_led_standby()
    print("Serve complete. Coils de-energized, LED steady.")


# ==========================================
# 5. MAIN EVENT LOOP
# ==========================================
deenergize_coils()
set_led_standby()
last_keepalive_time = time.monotonic()
last_button_time = time.monotonic()
last_status_print_time = time.monotonic()
keepalive_timed_out = False
print("Pool Ball Server Ready.")
print("  D4: Trigger (90-deg release)")
print("  D5: Nudge Forward")
print("  D6: Nudge Backward")
print("  D7: Trigger Switch LED (Steady=Standby, Fast=Serve, Slow=Nudge)")
if KEEPALIVE_ENABLED:
    print("  Power Bank Keep-Alive: ON (every {}s, {}ms pulse, {} min timeout -> {})".format(
        KEEPALIVE_INTERVAL,
        int(KEEPALIVE_PULSE_DURATION * 1000),
        int(KEEPALIVE_TIMEOUT // 60),
        "Deep Sleep" if DEEP_SLEEP_ON_TIMEOUT else "Stop Pulses Only",
    ))

while True:
    # 1. Trigger Button (Active-LOW: False = Pressed)
    if not btn_trigger.value:
        time.sleep(DEBOUNCE_DELAY)
        if not btn_trigger.value:
            keepalive_timed_out = False
            serve_one_ball()
            now = time.monotonic()
            last_button_time = now
            last_keepalive_time = now
            # Wait for trigger button release so holding it doesn't dump all 12 balls
            while not btn_trigger.value:
                time.sleep(0.02)
            time.sleep(DEBOUNCE_DELAY)

    # 2. Nudge Forward Button (Slow blink while held, immediate de-energize & steady LED on release)
    elif not btn_nudge_fwd.value:
        keepalive_timed_out = False
        last_led_toggle_time = time.monotonic()
        trigger_led.value = False
        try:
            while not btn_nudge_fwd.value:
                step_motor(
                    NUDGE_CHUNK_STEPS,
                    direction=1,
                    delay=NUDGE_DELAY,
                    blink_interval=LED_SLOW_BLINK_INTERVAL,
                )
        finally:
            deenergize_coils()
            set_led_standby()
            now = time.monotonic()
            last_button_time = now
            last_keepalive_time = now
        time.sleep(DEBOUNCE_DELAY)

    # 3. Nudge Backward Button (Slow blink while held, immediate de-energize & steady LED on release)
    elif not btn_nudge_rev.value:
        keepalive_timed_out = False
        last_led_toggle_time = time.monotonic()
        trigger_led.value = False
        try:
            while not btn_nudge_rev.value:
                step_motor(
                    NUDGE_CHUNK_STEPS,
                    direction=-1,
                    delay=NUDGE_DELAY,
                    blink_interval=LED_SLOW_BLINK_INTERVAL,
                )
        finally:
            deenergize_coils()
            set_led_standby()
            now = time.monotonic()
            last_button_time = now
            last_keepalive_time = now
        time.sleep(DEBOUNCE_DELAY)

    else:
        # Standby: keep button LED steady ON whenever the board has power
        if not trigger_led.value:
            set_led_standby()

        # Check 15-minute inactivity timeout before pulsing keep-alive
        now = time.monotonic()
        if KEEPALIVE_ENABLED and not keepalive_timed_out:
            if (now - last_button_time) >= KEEPALIVE_TIMEOUT:
                if DEEP_SLEEP_ON_TIMEOUT:
                    enter_deep_sleep()
                else:
                    keepalive_timed_out = True
                    deenergize_coils()
                    print("Inactivity timeout ({} min) reached. Keep-alive stopped so power pack can sleep.".format(
                        int(KEEPALIVE_TIMEOUT // 60)
                    ))
            elif (now - last_keepalive_time) >= KEEPALIVE_INTERVAL:
                pulse_keepalive()

        # Print current KEEPALIVE_TIMEOUT status every 10 seconds
        if (now - last_status_print_time) >= STATUS_PRINT_INTERVAL:
            print_keepalive_status(now)
            last_status_print_time = now

        time.sleep(0.01)

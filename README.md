# Pool Ball Server

Pool Ball Server for improving repetitive shots in pool practice. The server places balls onto the pool table with the same speed and direction on each delivery, putting the ball in nearly the same spot every time so you can practice your shot in a very repeatable fashion.

![Pool Ball Server](images/IMG_7663.JPEG)

![Common Ramps](images/IMG_7657.JPEG)

![Experimental Ramps](images/IMG_7660.JPEG)

<!-- Demo Video: Drag and drop a <10 MB .mp4 into the GitHub web editor (or paste a YouTube link) here -->

## Bill of Materials & Documentation

- **3D Printable Model:** `Whole Model 40mm.scad` / `Whole Model 40mm  this one.3mf` (individual printable STL pieces are in the `exports` directory).
- **Microcontroller:** [Seeed Studio XIAO ESP32-C6](https://www.amazon.com/dp/B0DJ6N55FX)
- **Stepper Motor & Driver:** [28BYJ-48 5V Stepper Motor and ULN2003 Driver](https://www.amazon.com/dp/B01CP18J4A?th=1)
- **Wiring Diagram:** Described in [Wiring Diagram](wiring_diagram.md)
- **Firmware:** Written in CircuitPython ([code.py](code.py)). Guides for loading CircuitPython onto the XIAO ESP32-C6 are in [LoadingAndProgrammingESP32C6.md](CircuitPythonSeeedStudio/LoadingAndProgrammingESP32C6.md).

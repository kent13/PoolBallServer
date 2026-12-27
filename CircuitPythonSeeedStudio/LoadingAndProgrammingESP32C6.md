# CircuitPython programming the XIAO ESP32C6

Since the ESP32C6 chip does not have support for native USB, you won’t see a CIRCUITPY drive appear when you plug it into your computer.

A complete guide for getting Circuitpython installed onto an ESP32C6 device:
https://learn.adafruit.com/circuitpython-with-esp32-quick-start/overview

1) Download the Firmware: [https://circuitpython.org/board/seeed_xiao_esp32c6/](https://circuitpython.org/board/seeed_xiao_esp32c6/)
2) Connect the board via USB cable to the computer
3) Install the Firmware using **the web serial browser based tool** [https://adafruit.github.io/Adafruit_WebSerial_ESPTool/](https://adafruit.github.io/Adafruit_WebSerial_ESPTool/)
   There are more detailed instructions [here](https://learn.adafruit.com/circuitpython-with-esp32-quick-start/web-serial-esptool).
4) Press the **Connect** button in the top right of the web browser. You will get a pop up asking you to select the COM or Serial port. Look for something with ​**ESP32**​, ​**JTAG Loader**​, ​**SLAB**​, or **FTDI** in the name.
5) To erase the contents, click the Erase button.
6) To Load the new firmware use **Choose a file...** to pick the firmware you downloaded.
7) Select the **Program** button to start flashing.
8) Unplug the board to reset it.
9) Plug the board back in and connect with Thonny
10) Add a settings.toml file to the root of the board:
    CIRCUITPY_WIFI_SSID = "wifissid"
    CIRCUITPY_WIFI_PASSWORD = "wifipassword"
    CIRCUITPY_WEB_API_PASSWORD= "webpassword"
11) Stop then Start the board in Thonny
12) Get the IP address from the title board. The stop Thonny.
13) Try [http://circuitpython.local](http://circuitpython.local) or use the IP address to use the Web Workflow.

Directions for enabling Web Workflow so you can load your Python code onto it.
[https://docs.circuitpython.org/en/latest/docs/workflows.html](https://docs.circuitpython.org/en/latest/docs/workflows.html)




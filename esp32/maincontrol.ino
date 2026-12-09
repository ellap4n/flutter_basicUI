#include <WiFi.h>
#include <WebServer.h>

const char* SSID = "ESP32-LED";
const char* PASSWORD = "led12345";  // at least 8 characters
const int LED_PIN = 2;              // onboard LED on many dev boards

WebServer server(80);

bool ledOn = false;
bool blinking = false;
unsigned long halfPeriodMs = 250;
unsigned long lastToggle = 0;
bool blinkLevel = false;

void handleSet() {
  ledOn = server.arg("on") == "1"; //function argument scan for on == 1 true/false
  blinking = server.arg("blink") == "1"; //scan for if state is blinking or not
  long ms = server.arg("ms").toInt(); // convert the argument to an integer
  if (ms >= 20) halfPeriodMs = ms; // set the half-period for blinking, with a minimum of 20 ms
  if (!blinking) digitalWrite(LED_PIN, ledOn); //if not blinking straight set LED ON
  server.send(200, "text/plain", "OK");
}

void setup() {
  pinMode(LED_PIN, OUTPUT);
  WiFi.softAP(SSID, PASSWORD);  // IP: 192.168.4.1
  server.on("/set", handleSet);
  server.begin();
}

void loop() {
  server.handleClient();

  if (blinking && millis() - lastToggle >= halfPeriodMs) { // Check if it's time to toggle the LED state
    lastToggle = millis(); // Update the last toggle time
    blinkLevel = !blinkLevel; // Toggle the blink level
    digitalWrite(LED_PIN, blinkLevel); // Set the LED state based on the blink level
  }
}
#include "ledcontrol.h"

#include <Arduino.h>
#include <WebServer.h>
#include <WiFi.h>

LEDControl::LEDControl()
    : _isBlinking(false), _blinkingSpeed(1000) {}  // default

void LEDControl::toggleLED() {
  // Implement the logic to toggle the LED state
  // This is a placeholder for actual hardware control code
}
  
void LEDControl::setBlinking(bool blinking) {
  _isBlinking = blinking;
  // Implement the logic to start or stop blinking the LED
  // This is a placeholder for actual hardware control code
}

void LEDControl::setBlinkingSpeed(uint32_t speed) {
  _blinkingSpeed = speed;
  // Implement the logic to change the blinking speed of the LED
  // This is a placeholder for actual hardware control code
}
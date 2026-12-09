#ifndef LEDCONTROL_H
#define LEDCONTROL_H

#include <stdint.h>

// From flutter App:
//  1. Toggle LED On and Off
//  2. Create Blinking state for LED
//  3. Slider to change blinking speed of LED

class LEDControl {
 public:
  LEDControl();
  void toggleLED();
  void setBlinking(bool blinking);
  void setBlinkingSpeed(uint32_t speed);

 private:
  bool _isBlinking;
  uint32_t _blinkingSpeed;
};

#endif  // LEDCONTROL_H
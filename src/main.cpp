#include <Arduino.h>

#include "led.h"
#include "debug.h"
#include "wifi-connection.hpp"
<<<<<<< HEAD
#include "ota-handler.hpp"
#include "metronome.hpp"
=======
#include "dummy-wifi-dependent.hpp"
#include "led-blinker.hpp"
>>>>>>> upstream/main

const int LOOP_DURATION = 5000;

LedBlinker led_blinker(LOOP_DURATION);

// cppcheck-suppress unusedFunction
void setup()
{

  initDebugging();

  pinMode(LED_BUILT_IN_ESP, OUTPUT);
  pinMode(LED_BUILT_IN_NODE, OUTPUT);
  digitalWrite(LED_BUILT_IN_NODE, HIGH);
  digitalWrite(LED_BUILT_IN_ESP, HIGH);

<<<<<<< HEAD
  std::list<WifiDependent *> deps;
  deps.push_back(&OtaHandler::getInstance());

  WifiConnection::getInstance().init(deps);
=======
  // WifiConnection keeps these pointers, so the dependents must outlive
  // setup(): static locals live as long as the program does.
  static DummyWifiDependent dependent1;
  static DummyWifiDependent dependent2;

  WifiConnection::getInstance().init({&dependent1, &dependent2});
>>>>>>> upstream/main
}

// cppcheck-suppress unusedFunction
void loop()
{
<<<<<<< HEAD
  blinkLed();
  OtaHandler::getInstance().handleUpload();
}

void blinkLed()
{
  digitalWrite(led_built_in_Node, LOW);
  delay(BLINK_INTERVAL);
  digitalWrite(led_built_in_Node, HIGH);

  metronome.waitForNextCycle();

  DEBUG_PRINT("Loop ended at: ");
  DEBUG_PRINTLN(millis());
=======
  led_blinker.blink();
>>>>>>> upstream/main
}

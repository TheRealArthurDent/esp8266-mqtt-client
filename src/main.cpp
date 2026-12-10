#include <Arduino.h>

#include "led.h"
#include "debug.h"
#include "wifi-connection.hpp"
#include "ota-handler.hpp"
<<<<<<< HEAD
#include "mqtt-client.hpp"
#include "metronome.hpp"

const int LOOP_DURATION = 2000;
const int BLINK_INTERVAL = LOOP_DURATION / 2;
=======
#include "led-blinker.hpp"

const int LOOP_DURATION = 5000;
>>>>>>> upstream/main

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
  MqttClient mqttClient;
  mqttClient.init();

  std::list<WifiDependent *> deps;
  deps.push_back(&OtaHandler::getInstance());
  deps.push_back(&mqttClient);

  WifiConnection::getInstance().init(deps);
=======
  // WifiConnection keeps this pointer; the OtaHandler singleton lives as long
  // as the program does.
  WifiConnection::getInstance().init({&OtaHandler::getInstance()});
>>>>>>> upstream/main
}

// cppcheck-suppress unusedFunction
void loop()
{
  led_blinker.blink();
  OtaHandler::getInstance().handleUpload();
}
<<<<<<< HEAD

void blinkLed()
{
  digitalWrite(led_built_in_Node, LOW);
  delay(BLINK_INTERVAL);
  digitalWrite(led_built_in_Node, HIGH);

  metronome.waitForNextCycle();
}
=======
>>>>>>> upstream/main

#include <Arduino.h>

#include "led.h"
#include "debug.h"
#include "wifi-connection.hpp"
#include "ota-handler.hpp"
#include "mqtt-client.hpp"
#include "led-blinker.hpp"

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

  // WifiConnection keeps these pointers, so both dependents must live as long
  // as the program does: OtaHandler is a singleton, the MqttClient is static.
  static MqttClient mqtt_client;
  mqtt_client.init();

  WifiConnection::getInstance().init({&OtaHandler::getInstance(), &mqtt_client});
}

// cppcheck-suppress unusedFunction
void loop()
{
  led_blinker.blink();
  OtaHandler::getInstance().handleUpload();
}

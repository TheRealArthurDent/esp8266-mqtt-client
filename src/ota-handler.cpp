#include "ota-handler.hpp"
#include "debug.h"
#include "ArduinoOTA.h"

// cppcheck-suppress unusedFunction
void OtaHandler::onWifiConnectionEstablished()
{
  wifi_connected = true;
  DEBUG_PRINTLN("OtaHandler connected!");
}

// cppcheck-suppress unusedFunction
void OtaHandler::onWifiConnectionLost()
{
  wifi_connected = false;
  DEBUG_PRINTLN("OtaHandler disconnected.");
}

// cppcheck-suppress unusedFunction
void OtaHandler::handleUpload()
{
  if (!wifi_connected)
  {
    return;
  }

  // ArduinoOTA.begin() runs only once: its UDP listener is bound to any
  // address and mDNS follows the network on its own, so both survive a
  // reconnect.
  if (!ota_started)
  {
    startOta();
    ota_started = true;
  }

  ArduinoOTA.handle();
}

void OtaHandler::startOta()
{
  ArduinoOTA.setPassword(SECRET_OTA_PASSWORD);
  ArduinoOTA.setPort(SECRET_OTA_PORT);

  ArduinoOTA.onStart([]()
                     {
    // NOTE: if updating FS this would be the place to unmount FS using FS.end()
    if (ArduinoOTA.getCommand() == U_FLASH) {
      DEBUG_PRINTLN("Start updating sketch");
    } else {  // U_FS
      DEBUG_PRINTLN("Start updating filesystem");
    } });
  ArduinoOTA.onEnd([]()
                   { DEBUG_PRINTLN("\nEnd"); });
  ArduinoOTA.onProgress([](unsigned int progress, unsigned int total)
                        { DEBUG_PRINTF("Progress: %u%%\r", (progress / (total / 100))); });
  ArduinoOTA.onError([](ota_error_t error)
                     {
    DEBUG_PRINTF("Error[%u]: ", error);
    if (error == OTA_AUTH_ERROR) {
      DEBUG_PRINTLN("Auth Failed");
    } else if (error == OTA_BEGIN_ERROR) {
      DEBUG_PRINTLN("Begin Failed");
    } else if (error == OTA_CONNECT_ERROR) {
      DEBUG_PRINTLN("Connect Failed");
    } else if (error == OTA_RECEIVE_ERROR) {
      DEBUG_PRINTLN("Receive Failed");
    } else if (error == OTA_END_ERROR) {
      DEBUG_PRINTLN("End Failed");
    } });
  ArduinoOTA.begin();

  DEBUG_PRINTLN("ArduinoOTA ready.");
}

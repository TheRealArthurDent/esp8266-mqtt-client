#pragma once

#include "wifi-dependent.hpp"

/**
 * \brief A handler that takes care of over-the-air updates of your controller.
 *
 * This controller will accept authorized uploads to your controller on the ota
 * port configured via \code SECRET_OTA_PORT \endcode.
 * The controller will simply delegate uploads to
 * <a href="https://github.com/esp8266/Arduino/tree/master/libraries/ArduinoOTA">ArduinoOTA</a>.
 *
 * The WiFi callbacks only record whether the connection is up. Everything
 * else happens in handleUpload(), called from \c loop(): it starts ArduinoOTA
 * once the first connection is established and hands uploads to it while
 * connected.
 */
class OtaHandler final : public WifiDependent
{
public:
  /**
   * \brief Returns the one and only \c OtaHandler.
   *
   * \return The singleton instance, created on the first call.
   */
  static auto getInstance() -> OtaHandler &
  {
    static OtaHandler instance;
    return instance;
  }

  OtaHandler(const OtaHandler &) = delete;
  OtaHandler(OtaHandler &&) = delete;
  auto operator=(const OtaHandler &) -> OtaHandler & = delete;
  auto operator=(OtaHandler &&) -> OtaHandler & = delete;
  ~OtaHandler() = default;

  /**
   * \brief Records that the WiFi connection is up.
   *
   * Runs in the SDK's system context, so it only sets a flag; handleUpload()
   * acts on it.
   */
  void onWifiConnectionEstablished() override;

  /**
   * \brief Records that the WiFi connection is down.
   *
   * Runs in the SDK's system context, so it only clears a flag.
   */
  void onWifiConnectionLost() override;

  /**
   * \brief Starts ArduinoOTA if needed and hands uploads to it.
   *
   * Call it on every pass of \c loop(). While the WiFi is connected, it
   * starts ArduinoOTA on the first call (only once, it keeps running across
   * reconnects) and then calls \c ArduinoOTA.handle(). Without WiFi, it does
   * nothing.
   */
  void handleUpload();

private:
  OtaHandler() = default;

  /// Sets up the ArduinoOTA handlers and calls \c ArduinoOTA.begin().
  static void startOta();

  /// Set and cleared by the WiFi callbacks in the SDK's system context.
  volatile bool wifi_connected = false;
  /// Whether startOta() has run; only touched from \c loop().
  bool ota_started = false;
};

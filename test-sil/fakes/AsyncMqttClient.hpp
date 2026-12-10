#pragma once

// SIL stand-in for marvinroger's AsyncMqttClient: the host emulation has no
// lwIP raw TCP API for ESPAsyncTCP. It keeps the callbacks, logs the calls the
// scenarios check and never connects to a broker.

#include <Arduino.h>
#include <cstddef>
#include <cstdint>
#include <functional>

enum class AsyncMqttClientDisconnectReason : uint8_t
{
  TCP_DISCONNECTED = 0,
};

struct AsyncMqttClientMessageProperties
{
  uint8_t qos;
  bool dup;
  bool retain;
};

class AsyncMqttClient
{
public:
  using OnConnect = std::function<void(bool)>;
  using OnDisconnect = std::function<void(AsyncMqttClientDisconnectReason)>;
  using OnMessage = std::function<void(char *, char *, AsyncMqttClientMessageProperties, size_t, size_t, size_t)>;

  AsyncMqttClient &setWill(const char *topic, uint8_t /*qos*/, bool /*retain*/, const char * /*payload*/ = nullptr, size_t /*length*/ = 0)
  {
    Serial.printf("[fake MQTT] will on %s\n", topic);
    return *this;
  }
  AsyncMqttClient &setCredentials(const char * /*username*/, const char * /*password*/ = nullptr)
  {
    return *this;
  }
  AsyncMqttClient &setServer(const char *host, uint16_t port)
  {
    Serial.printf("[fake MQTT] server %s:%u\n", host, port);
    return *this;
  }
  AsyncMqttClient &onConnect(OnConnect callback)
  {
    on_connect = std::move(callback);
    return *this;
  }
  AsyncMqttClient &onDisconnect(OnDisconnect callback)
  {
    on_disconnect = std::move(callback);
    return *this;
  }
  AsyncMqttClient &onMessage(OnMessage callback)
  {
    on_message = std::move(callback);
    return *this;
  }
  void connect()
  {
    Serial.println("[fake MQTT] connect");
  }
  uint16_t publish(const char * /*topic*/, uint8_t /*qos*/, bool /*retain*/, const char * /*payload*/ = nullptr, size_t /*length*/ = 0)
  {
    return 0;
  }
  uint16_t subscribe(const char * /*topic*/, uint8_t /*qos*/)
  {
    return 0;
  }

private:
  OnConnect on_connect;
  OnDisconnect on_disconnect;
  OnMessage on_message;
};

#pragma once

// SIL stand-in for the core's Ticker: the host emulation has no os_timer. The
// fake MQTT client never disconnects, so nothing schedules a reconnect here.

class Ticker
{
public:
  template <typename TArg>
  void once(float /*seconds*/, void (* /*callback*/)(TArg), TArg /*arg*/)
  {
  }
};

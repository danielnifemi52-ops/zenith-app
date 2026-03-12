#ifndef ZENITH_BLOCKING_PLUGIN_H_
#define ZENITH_BLOCKING_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <memory>
#include <string>
#include <vector>
#include <thread>
#include <atomic>
#include <mutex>

namespace zenith {

class ZenithBlockingPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  ZenithBlockingPlugin(flutter::PluginRegistrarWindows *registrar);

  virtual ~ZenithBlockingPlugin();

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  void StartProcessMonitor(const flutter::EncodableList& rules);
  void StopProcessMonitor();
  void StartUIAutomationMonitor(const flutter::EncodableList& rules);
  void StopUIAutomationMonitor();
  
  flutter::EncodableValue GetInstalledApps();

  flutter::PluginRegistrarWindows *registrar_;
  std::unique_ptr<flutter::EventSink<flutter::EncodableValue>> event_sink_;
  
  std::atomic<bool> process_monitor_running_{false};
  std::thread process_monitor_thread_;
  std::vector<flutter::EncodableMap> active_rules_;
  std::mutex rules_mutex_;
};

}  // namespace zenith

#endif  // ZENITH_BLOCKING_PLUGIN_H_

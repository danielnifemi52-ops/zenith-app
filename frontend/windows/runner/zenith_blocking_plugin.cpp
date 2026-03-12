#include "zenith_blocking_plugin.h"

#include <windows.h>
#include <psapi.h>
#include <uiautomation.h>
#include <iostream>
#include <algorithm>

namespace zenith {

// Helper to convert wstring to string
std::string WideStringToString(const std::wstring& wstr) {
    if (wstr.empty()) return std::string();
    int size_needed = WideCharToMultiByte(CP_UTF8, 0, &wstr[0], (int)wstr.size(), NULL, 0, NULL, NULL);
    std::string strTo(size_needed, 0);
    WideCharToMultiByte(CP_UTF8, 0, &wstr[0], (int)wstr.size(), &strTo[0], size_needed, NULL, NULL);
    return strTo;
}

void ZenithBlockingPlugin::RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar) {
  auto channel = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      registrar->messenger(), "zenith/blocking_windows",
      &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<ZenithBlockingPlugin>(registrar);

  auto event_channel = std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
      registrar->messenger(), "zenith/blocking_events",
      &flutter::StandardMethodCodec::GetInstance());

  auto handler = std::make_unique<flutter::StreamHandlerFunctions<flutter::EncodableValue>>(
      [plugin_pointer = plugin.get()](const flutter::EncodableValue* arguments,
                                      std::unique_ptr<flutter::EventSink<flutter::EncodableValue>>&& events)
          -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
        plugin_pointer->event_sink_ = std::move(events);
        return nullptr;
      },
      [plugin_pointer = plugin.get()](const flutter::EncodableValue* arguments)
          -> std::unique_ptr<flutter::StreamHandlerError<flutter::EncodableValue>> {
        plugin_pointer->event_sink_ = nullptr;
        return nullptr;
      });

  event_channel->SetStreamHandler(std::move(handler));

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

ZenithBlockingPlugin::ZenithBlockingPlugin(flutter::PluginRegistrarWindows *registrar)
    : registrar_(registrar) {}

ZenithBlockingPlugin::~ZenithBlockingPlugin() {
    StopProcessMonitor();
    StopUIAutomationMonitor();
}

void ZenithBlockingPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  
  if (method_call.method_name().compare("startProcessMonitor") == 0) {
    const auto* rules = std::get_if<flutter::EncodableList>(method_call.arguments());
    if (rules) {
      StartProcessMonitor(*rules);
      result->Success(flutter::EncodableValue(true));
    } else {
      result->Error("Bad Arguments", "Rules must be a list");
    }
  } else if (method_call.method_name().compare("stopProcessMonitor") == 0) {
    StopProcessMonitor();
    result->Success(flutter::EncodableValue(true));
  } else if (method_call.method_name().compare("getInstalledApps") == 0) {
    result->Success(GetInstalledApps());
  } else {
    result->NotImplemented();
  }
}

void ZenithBlockingPlugin::StartProcessMonitor(const flutter::EncodableList& rules) {
    StopProcessMonitor();
    
    {
        std::lock_guard<std::mutex> lock(rules_mutex_);
        active_rules_.clear();
        for (const auto& rule_val : rules) {
            if (auto* rule = std::get_if<flutter::EncodableMap>(&rule_val)) {
                active_rules_.push_back(*rule);
            }
        }
    }

    process_monitor_running_ = true;
    process_monitor_thread_ = std::thread([this]() {
        while (process_monitor_running_) {
            std::vector<flutter::EncodableMap> current_rules;
            {
                std::lock_guard<std::mutex> lock(rules_mutex_);
                current_rules = active_rules_;
            }

            // Simple polling of processes
            DWORD aProcesses[1024], cbNeeded, cProcesses;
            if (EnumProcesses(aProcesses, sizeof(aProcesses), &cbNeeded)) {
                cProcesses = cbNeeded / sizeof(DWORD);
                for (unsigned int i = 0; i < cProcesses; i++) {
                    if (aProcesses[i] != 0) {
                        TCHAR szProcessName[MAX_PATH] = TEXT("<unknown>");
                        HANDLE hProcess = OpenProcess(PROCESS_QUERY_INFORMATION | PROCESS_VM_READ | PROCESS_TERMINATE, FALSE, aProcesses[i]);
                        if (NULL != hProcess) {
                            HMODULE hMod;
                            DWORD cbNeededMod;
                            if (EnumProcessModules(hProcess, &hMod, sizeof(hMod), &cbNeededMod)) {
                                GetModuleBaseName(hProcess, hMod, szProcessName, sizeof(szProcessName) / sizeof(TCHAR));
                            }
                            
                            std::string procName = WideStringToString(szProcessName);
                            // Check against rules
                            for (const auto& rule : current_rules) {
                                auto target_id = std::get_if<std::string>(&rule.at(flutter::EncodableValue("target_identifier")));
                                if (target_id && procName.find(*target_id) != std::string::npos) {
                                    // Found a violation! Trigger block event
                                    if (event_sink_) {
                                        flutter::EncodableMap event;
                                        event[flutter::EncodableValue("packageName")] = flutter::EncodableValue(procName);
                                        event[flutter::EncodableValue("label")] = rule.at(flutter::EncodableValue("label"));
                                        event_sink_->Success(flutter::EncodableValue(event));
                                    }
                                }
                            }
                            CloseHandle(hProcess);
                        }
                    }
                }
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(500));
        }
    });
}

void ZenithBlockingPlugin::StopProcessMonitor() {
    process_monitor_running_ = false;
    if (process_monitor_thread_.joinable()) {
        process_monitor_thread_.join();
    }
}

void ZenithBlockingPlugin::StartUIAutomationMonitor(const flutter::EncodableList& rules) {
    // Similar thread for UI Automation using COM
}

void ZenithBlockingPlugin::StopUIAutomationMonitor() {
    // Stop thread
}

flutter::EncodableValue ZenithBlockingPlugin::GetInstalledApps() {
    flutter::EncodableList apps;
    
    HKEY hKey;
    if (RegOpenKeyEx(HKEY_LOCAL_MACHINE, TEXT("SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\App Paths"), 0, KEY_READ, &hKey) == ERROR_SUCCESS) {
        TCHAR szSubKey[MAX_PATH];
        DWORD cchSubKey = MAX_PATH;
        for (DWORD i = 0; RegEnumKeyEx(hKey, i, szSubKey, &cchSubKey, NULL, NULL, NULL, NULL) == ERROR_SUCCESS; i++) {
            flutter::EncodableMap app_info;
            app_info[flutter::EncodableValue("label")] = flutter::EncodableValue(WideStringToString(szSubKey));
            app_info[flutter::EncodableValue("packageName")] = flutter::EncodableValue(WideStringToString(szSubKey));
            apps.push_back(flutter::EncodableValue(app_info));
            cchSubKey = MAX_PATH;
        }
        RegCloseKey(hKey);
    }
    
    return flutter::EncodableValue(apps);
}

}  // namespace zenith

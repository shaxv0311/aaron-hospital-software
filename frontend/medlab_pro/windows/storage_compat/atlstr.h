#pragma once
// flutter_secure_storage_windows 4.2.2 uses only these two ATL string
// conversions. Retain Windows ANSI code page semantics on Build Tools only hosts.
#include <windows.h>
#include <vector>
#include <stdexcept>
class CA2W {
  std::vector<wchar_t> storage;
 public:
  wchar_t* m_psz;
  explicit CA2W(const char* value) {
    const int n = MultiByteToWideChar(CP_ACP, 0, value, -1, nullptr, 0);
    if (!n) throw std::runtime_error("Invalid credential name");
    storage.resize(n);
    m_psz = storage.data();
    if (!MultiByteToWideChar(CP_ACP, 0, value, -1, m_psz, n))
      throw std::runtime_error("Credential conversion failed");
  }
  CA2W(const CA2W&) = delete;
};
class CW2A {
  std::vector<char> storage;
 public:
  explicit CW2A(const wchar_t* value) {
    const int n = WideCharToMultiByte(CP_ACP, 0, value, -1, nullptr, 0, nullptr, nullptr);
    if (!n) throw std::runtime_error("Invalid credential name");
    storage.resize(n);
    if (!WideCharToMultiByte(CP_ACP, 0, value, -1, storage.data(), n, nullptr, nullptr))
      throw std::runtime_error("Credential conversion failed");
  }
  operator const char*() const { return storage.data(); }
};
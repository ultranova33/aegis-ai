import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:network_info_plus/network_info_plus.dart';
import '../models/telemetry_model.dart';

class NativeWifiScanner {
  final NetworkInfo _networkInfo = NetworkInfo();

  Future<TelemetryData> scanWifi() async {
    try {
      if (!kIsWeb) {
        if (Platform.isWindows) {
          final data = await _scanWindows();
          if (data != null) return data;
        } else if (Platform.isMacOS) {
          final data = await _scanMac();
          if (data != null) return data;
        } else if (Platform.isLinux) {
          final data = await _scanLinux();
          if (data != null) return data;
        }
      }
    } catch (e) {
      debugPrint('[NativeWifiScanner Error]: $e');
    }

    // Fallback using network_info_plus and fallback values
    return await _fallbackScan();
  }

  Future<TelemetryData?> _scanWindows() async {
    try {
      final result = await Process.run('netsh', ['wlan', 'show', 'interfaces']);
      if (result.exitCode != 0 || result.stdout == null) return null;

      final output = result.stdout.toString();
      String? ssid;
      String? bssid;
      int? signalPercent;
      int? channel;

      final lines = output.split('\n');
      for (var line in lines) {
        final trimmed = line.trim();
        if (trimmed.startsWith('SSID') && !trimmed.startsWith('BSSID')) {
          final parts = trimmed.split(':');
          if (parts.length >= 2) ssid = parts[1].trim();
        } else if (trimmed.startsWith('BSSID')) {
          final parts = trimmed.split(':');
          if (parts.length >= 2) bssid = parts.sublist(1).join(':').trim();
        } else if (trimmed.startsWith('Signal')) {
          final parts = trimmed.split(':');
          if (parts.length >= 2) {
            final match = RegExp(r'\d+').firstMatch(parts[1]);
            if (match != null) signalPercent = int.tryParse(match.group(0)!);
          }
        } else if (trimmed.startsWith('Channel')) {
          final parts = trimmed.split(':');
          if (parts.length >= 2) {
            final match = RegExp(r'\d+').firstMatch(parts[1]);
            if (match != null) channel = int.tryParse(match.group(0)!);
          }
        }
      }

      int? rssiDbm;
      if (signalPercent != null) {
        // Standard formula: Signal 100% -> -50 dBm, Signal 0% -> -100 dBm
        rssiDbm = ((signalPercent / 2) - 100).round();
      }

      final gatewayIp = await _getWindowsGatewayIp();

      return TelemetryData(
        ssid: ssid ?? 'Wi-Fi Network',
        bssid: bssid ?? '00:00:00:00:00:00',
        rssiDbm: rssiDbm ?? -65,
        snrDb: rssiDbm != null ? (rssiDbm - (-95)) : 30,
        channel: channel ?? 6,
        gatewayIp: gatewayIp ?? '192.168.1.1',
        dnsServers: ['8.8.8.8', '1.1.1.1'],
      );
    } catch (e) {
      debugPrint('[Windows Wi-Fi Scan Failed]: $e');
      return null;
    }
  }

  Future<String?> _getWindowsGatewayIp() async {
    try {
      final res = await Process.run('ipconfig', []);
      if (res.exitCode == 0) {
        final lines = res.stdout.toString().split('\n');
        for (var line in lines) {
          if (line.contains('Default Gateway') || line.contains('Default-Gateway')) {
            final parts = line.split(':');
            if (parts.length >= 2) {
              final ip = parts[1].trim();
              if (ip.isNotEmpty && ip != '::') return ip;
            }
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<TelemetryData?> _scanMac() async {
    try {
      final result = await Process.run(
        '/System/Library/PrivateFrameworks/Apple80211.framework/Versions/Current/Resources/airport',
        ['-I'],
      );
      if (result.exitCode != 0) return null;

      final output = result.stdout.toString();
      int? rssi;
      int? noise;
      String? ssid;
      String? bssid;
      int? channel;

      for (var line in output.split('\n')) {
        final parts = line.trim().split(':');
        if (parts.length >= 2) {
          final key = parts[0].trim();
          final val = parts[1].trim();
          if (key == 'agrCtlRSSI') rssi = int.tryParse(val);
          if (key == 'agrCtlNoise') noise = int.tryParse(val);
          if (key == 'SSID') ssid = val;
          if (key == 'BSSID') bssid = parts.sublist(1).join(':').trim();
          if (key == 'channel') channel = int.tryParse(val.split(',')[0]);
        }
      }

      final snr = (rssi != null && noise != null) ? (rssi - noise) : 25;

      return TelemetryData(
        ssid: ssid ?? 'Mac Wi-Fi',
        bssid: bssid ?? '00:00:00:00:00:00',
        rssiDbm: rssi ?? -60,
        snrDb: snr,
        channel: channel ?? 36,
        gatewayIp: '192.168.1.1',
        dnsServers: ['8.8.8.8', '1.1.1.1'],
      );
    } catch (e) {
      return null;
    }
  }

  Future<TelemetryData?> _scanLinux() async {
    try {
      final result = await Process.run('iwconfig', []);
      if (result.exitCode != 0) return null;

      final output = result.stdout.toString();
      String? ssid;
      int? rssi;

      for (var line in output.split('\n')) {
        if (line.contains('ESSID:')) {
          final parts = line.split('ESSID:');
          if (parts.length >= 2) ssid = parts[1].replaceAll('"', '').trim();
        }
        if (line.contains('Signal level=')) {
          final match = RegExp(r'Signal level=(-\d+) dBm').firstMatch(line);
          if (match != null) rssi = int.tryParse(match.group(1)!);
        }
      }

      return TelemetryData(
        ssid: ssid ?? 'Linux Wi-Fi',
        bssid: '00:00:00:00:00:00',
        rssiDbm: rssi ?? -68,
        snrDb: 25,
        channel: 1,
        gatewayIp: '192.168.1.1',
        dnsServers: ['8.8.8.8'],
      );
    } catch (e) {
      return null;
    }
  }

  Future<TelemetryData> _fallbackScan() async {
    String? ssid;
    String? bssid;
    String? ip;

    try {
      ssid = await _networkInfo.getWifiName();
      bssid = await _networkInfo.getWifiBSSID();
      ip = await _networkInfo.getWifiIP();
    } catch (_) {}

    return TelemetryData(
      ssid: (ssid != null && ssid.isNotEmpty && ssid != '<unknown ssid>') ? ssid : 'Active Connection',
      bssid: (bssid != null && bssid.isNotEmpty) ? bssid : '02:00:00:00:00:00',
      rssiDbm: -68,
      snrDb: 28,
      channel: 6,
      gatewayIp: (ip != null && ip.isNotEmpty) ? ip : '192.168.1.1',
      dnsServers: ['8.8.8.8', '1.1.1.1'],
    );
  }
}

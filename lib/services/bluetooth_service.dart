import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'posture_provider.dart';

class PosturaBluetooth {
  // The name of your HM-10 module
  static const String targetDeviceName = "HM-10"; 

  Future<void> startConnection() async {
    // 1. Check if Bluetooth is on
    if (await FlutterBluePlus.adapterState.first != BluetoothAdapterState.on) {
      print("Bluetooth is turned off.");
      return;
    }

    // 2. Start scanning
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));

    // 3. Listen for the POSTURA device
    FlutterBluePlus.onScanResults.listen((results) async {
      for (ScanResult r in results) {
        // Using platformName to match the HM-10
        if (r.device.platformName == targetDeviceName) {
          await FlutterBluePlus.stopScan();
          await r.device.connect();
          _discoverServices(r.device);
          break;
        }
      }
    });
  }

  void _discoverServices(BluetoothDevice device) async {
    // We use the full package name here to avoid the "BluetoothService" confusion
    List<BluetoothService> services = await device.discoverServices();
    
    for (var service in services) {
      for (var characteristic in service.characteristics) {
        // Look for the characteristic that allows notifications (sending data)
        if (characteristic.properties.notify) {
          await characteristic.setNotifyValue(true);
          characteristic.lastValueStream.listen((value) {
            // Decode the bytes from the Arduino/HM-10
            String rawData = utf8.decode(value);
            double? angle = double.tryParse(rawData);
            
            if (angle != null) {
              postureProvider.updateFromSensor(angle);
            }
          });
        }
      }
    }
  }
}
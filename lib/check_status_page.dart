import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class CheckStatusPage extends StatefulWidget {
  @override
  _CheckStatusPageState createState() => _CheckStatusPageState();
}

class _CheckStatusPageState extends State<CheckStatusPage> {
  String status = "Press the button to check IoT device";

  // change to your IoT bluetooth name
  final String iotDeviceName = "CrowdEye_IOT";

  void checkIoTStatus() async {
    setState(() {
      status = "Checking IoT device...";
    });

    // Start scanning
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));

    bool found = false;

    // Listen to scan results
    FlutterBluePlus.scanResults.listen((results) {
      for (var r in results) {
        if (r.device.name == iotDeviceName) {
          found = true;

          setState(() {
            status = "IoT Device FOUND ✓ (Working)";
          });

          FlutterBluePlus.stopScan();
          return;
        }
      }
    });

    // After scan timeout
    Future.delayed(const Duration(seconds: 4), () {
      if (!found) {
        setState(() {
          status = "IoT NOT FOUND ✗ — scanning nearby devices...";
        });

        scanNearbyDevices();
      }
    });
  }

  void scanNearbyDevices() async {
    await FlutterBluePlus.startScan(timeout: const Duration(seconds: 5));

    List<String> devices = [];

    FlutterBluePlus.scanResults.listen((results) {
      for (var r in results) {
        devices.add(r.device.name);
      }
    });

    Future.delayed(const Duration(seconds: 5), () {
      FlutterBluePlus.stopScan();
      setState(() {
        status = "Nearby Devices:\n${devices.join("\n")}";
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("CrowdEye – IoT Checker"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(status, textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: checkIoTStatus,
                child: Text("Check IoT Device"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

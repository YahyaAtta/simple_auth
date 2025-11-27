import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:simple_auth/home.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Home());
  }
}

final LocalAuthentication auth = LocalAuthentication();
// Check for biometric availability
Future<bool> checkBiometrics() async {
  bool isAvailable = await auth.canCheckBiometrics;
  bool isDeviceSupported = await auth.isDeviceSupported();
  return isAvailable || isDeviceSupported;
}

Future<bool> authenticate(BuildContext context) async {
  try {
    bool checkCapabiltes = await checkBiometrics();
    List biometerics = await auth.getAvailableBiometrics();
    print(biometerics);
    if (checkCapabiltes) {
      if (biometerics.isEmpty) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("Alert"),
            actions: [
              TextButton(
                onPressed: () {
                  AppSettings.openAppSettings(type: AppSettingsType.security);
                },
                child: Text("OK"),
              ),
              TextButton(onPressed: () {}, child: Text("Cancel")),
            ],
            content: Text(
              "Biomertics is not Enabled please enable in Settings Security Biomertics Either Fingerprint or Face Unlock",
            ),
          ),
        );
        return false;
      } else {
        bool isAuth = await auth.authenticate(
          localizedReason: 'Please authenticate to proceed',
          biometricOnly: true,
        );
        return isAuth;
      }
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Alert"),
          content: Text("Sorry Biometric is not Supported in Your Device"),
        ),
      );
      return false;
    }
  } catch (e) {
    return false;
  }
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Simple Authentication")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                bool isAuth = await authenticate(context);
                if (isAuth) {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (context) => Dashboard()));
                }
              },
              child: Text("Check Authentication"),
            ),
          ],
        ),
      ),
    );
  }
}

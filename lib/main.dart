// Main Flutter app scaffold for Consultant/Admin app
// Includes role-based login, geolocation tracking, visit booking, start/end day

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Consultant App',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const LoginScreen(),
    );
  }
}

// ---------------- LOGIN ----------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String role = 'consultant';

  void login() {
    if (role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboard()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ConsultantDashboard()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<String>(
              value: role,
              items: const [
                DropdownMenuItem(value: 'admin', child: Text('Admin')),
                DropdownMenuItem(
                  value: 'consultant',
                  child: Text('Consultant'),
                ),
              ],
              onChanged: (v) => setState(() => role = v!),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: login, child: const Text('Login')),
          ],
        ),
      ),
    );
  }
}

// ---------------- ADMIN ----------------
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: const Center(
        child: Text('Admin reports & consultant tracking will be here'),
      ),
    );
  }
}

// ---------------- CONSULTANT ----------------
class ConsultantDashboard extends StatefulWidget {
  const ConsultantDashboard({super.key});

  @override
  State<ConsultantDashboard> createState() => _ConsultantDashboardState();
}

class _ConsultantDashboardState extends State<ConsultantDashboard> {
  Position? startLocation;
  Position? endLocation;

  Future<Position> _getLocation() async {
    await Geolocator.requestPermission();
    return await Geolocator.getCurrentPosition();
  }

  void startDay() async {
    final pos = await _getLocation();
    setState(() => startLocation = pos);
  }

  void endDay() async {
    final pos = await _getLocation();
    setState(() => endLocation = pos);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consultant Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ElevatedButton(
              onPressed: startDay,
              child: const Text('Start Day (Capture Location)'),
            ),
            if (startLocation != null)
              Text(
                'Start: ${startLocation!.latitude}, ${startLocation!.longitude}',
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VisitBookingScreen()),
              ),
              child: const Text('Book Client Visit'),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomCenter,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 121, 32, 26),
                  foregroundColor: Colors.white,
                ),
                onPressed: endDay,
                child: const Text('End Day & Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- GET USER GEO LOCATION ----------------
Future<Position> _getCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Check if location services are enabled
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception("Location services are disabled.");
  }

  // Check permission
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception("Location permission denied");
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception("Location permission permanently denied");
  }

  return await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
}

// ---------------- VISIT BOOKING ----------------
class VisitBookingScreen extends StatefulWidget {
  const VisitBookingScreen({super.key});

  @override
  State<VisitBookingScreen> createState() => _VisitBookingScreenState();
}

class _VisitBookingScreenState extends State<VisitBookingScreen> {
  TextEditingController controller = TextEditingController();
  final nameCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  String userName = "";
  XFile? image;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    image = await picker.pickImage(source: ImageSource.camera);
    setState(() {});
  }

  dynamic saveVisit() {
    // Save to backend / Firebase / local DB
    setState(() {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            // Retrieve the text the that user has entered by using the
            // TextEditingController.
            content: Text(nameCtrl.text + phoneCtrl.text + addressCtrl.text),
          );
        },
      );
      // Navigator.pop(context);
    });
  }

  dynamic showGeoLocation(position) {
    String locationText = "";
    // Save to backend / Firebase / local DB
    setState(() {
      locationText = "Lat: ${position.latitude}, Lng: ${position.longitude}";
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(content: Text(locationText));
        },
      );
      //Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Visit')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Client Name'),
            ),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter
                    .digitsOnly, // 👈 allows only numbers
              ],
              decoration: const InputDecoration(
                labelText: 'Client Mobile Number',
              ),
            ),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(labelText: 'Client Address'),
            ),

            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: pickImage,
              child: const Text('Capture Client Photo'),
            ),
            if (image != null) Text('Image captured'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                Position position = await _getCurrentLocation();
                showGeoLocation(position);
              },
              child: Text("Get Location"),
            ),
            ElevatedButton(
              onPressed: saveVisit,
              child: const Text('Save Visit'),
            ),
          ],
        ),
      ),
    );
  }
}

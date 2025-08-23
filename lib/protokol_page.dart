import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ProtokolPage extends StatefulWidget {
  final String tcNo;

  const ProtokolPage({super.key, required this.tcNo});

  @override
  State<ProtokolPage> createState() => _ProtokolPageState();
}

class _ProtokolPageState extends State<ProtokolPage> {
  List departments = [];
  List doctors = [];
  List times = [];

  String? selectedDepartmentId;
  String? selectedDoctorId;
  String? selectedTime;

  bool loading = false;

  final String baseUrl = "http://192.168.1.101/flutter_api";

  @override
  void initState() {
    super.initState();
    fetchDepartments();
  }

  Future<void> fetchDepartments() async {
    final response = await http.get(Uri.parse("$baseUrl/get_departments.php"));
    if (response.statusCode == 200) {
      setState(() {
        departments = jsonDecode(response.body);
      });
    }
  }

  Future<void> fetchDoctors(String departmentId) async {
    final response = await http.get(Uri.parse("$baseUrl/get_doctors.php?department_id=$departmentId"));
    if (response.statusCode == 200) {
      setState(() {
        doctors = jsonDecode(response.body);
        selectedDoctorId = null;
        times = [];
        selectedTime = null;
      });
    }
  }

  Future<void> fetchTimes(String doctorId) async {
    final response = await http.get(Uri.parse("$baseUrl/get_available_times.php?doctor_id=$doctorId"));
    if (response.statusCode == 200) {
      setState(() {
        times = jsonDecode(response.body);
        selectedTime = null;
      });
    }
  }

  Future<void> createProtokol() async {
    if (selectedDepartmentId == null || selectedDoctorId == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lütfen tüm alanları doldurun.")),
      );
      return;
    }

    final response = await http.post(
      Uri.parse("$baseUrl/create_protokol.php"),
      body: {
        "patient_tc": widget.tcNo,
        "department_id": selectedDepartmentId!,
        "doctor_id": selectedDoctorId!,
        "appointment_time": selectedTime!,
      },
    );

    final result = jsonDecode(response.body);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result["message"] ?? "İşlem tamamlanamadı")),
    );

    if (result["status"] == "success") {
      Navigator.pop(context); // Go back
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Protokol Aç"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Bölüm Seç", border: OutlineInputBorder()),
              value: selectedDepartmentId,
              items: departments.map<DropdownMenuItem<String>>((dept) {
                return DropdownMenuItem<String>(
                  value: dept['id'].toString(),
                  child: Text(dept['name']),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDepartmentId = value;
                  doctors = [];
                  times = [];
                });
                fetchDoctors(value!);
              },
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Doktor Seç", border: OutlineInputBorder()),
              value: selectedDoctorId,
              items: doctors.map<DropdownMenuItem<String>>((doc) {
                return DropdownMenuItem<String>(
                  value: doc['id'].toString(),
                  child: Text(doc['name']),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedDoctorId = value;
                  times = [];
                });
                fetchTimes(value!);
              },
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Saat Seç", border: OutlineInputBorder()),
              value: selectedTime,
              items: times.map<DropdownMenuItem<String>>((t) {
                return DropdownMenuItem<String>(
                  value: t['available_time'],
                  child: Text(t['available_time']),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedTime = value;
                });
              },
            ),
            const SizedBox(height: 30),

            ElevatedButton.icon(
              onPressed: createProtokol,
              icon: const Icon(Icons.save),
              label: const Text("Kaydı Oluştur", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

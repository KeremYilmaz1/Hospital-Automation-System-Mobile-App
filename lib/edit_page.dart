import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditPage extends StatefulWidget {
  final Map<String, dynamic> patient;

  const EditPage({super.key, required this.patient});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  late TextEditingController _tcController;
  late TextEditingController _adController;
  late TextEditingController _soyadController;
  late TextEditingController _babaAdiController;
  late TextEditingController _dogumYeriController;
  late TextEditingController _telNoController;
  late TextEditingController _adresController;
  late TextEditingController _ilController;
  late TextEditingController _ilceController;

  String? _cinsiyet;
  DateTime? _dogumTarihi;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;

    _tcController = TextEditingController(text: p["TC_NO"]);
    _adController = TextEditingController(text: p["AD"]);
    _soyadController = TextEditingController(text: p["SOY_AD"]);
    _babaAdiController = TextEditingController(text: p["BABA_ADI"]);
    _dogumYeriController = TextEditingController(text: p["DOGUM_YERI"]);
    _telNoController = TextEditingController(text: p["TEL_NO"]);
    _adresController = TextEditingController(text: p["ADRES"]);
    _ilController = TextEditingController(text: p["IL"]);
    _ilceController = TextEditingController(text: p["ILCE"]);
    _cinsiyet = p["CINSIYET"];

    // Parse date string
    _dogumTarihi = DateTime.tryParse(p["DOGUM_TARIHI"]);
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dogumTarihi ?? DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _dogumTarihi = picked;
      });
    }
  }

  Future<void> _saveChanges() async {
    final response = await http.post(
      Uri.parse('http://192.168.1.101/flutter_api/update_patient.php'),
      body: {
        "TC_NO": _tcController.text,
        "AD": _adController.text,
        "SOY_AD": _soyadController.text,
        "BABA_ADI": _babaAdiController.text,
        "DOGUM_YERI": _dogumYeriController.text,
        "DOGUM_TARIHI": _dogumTarihi?.toIso8601String().split('T')[0] ?? '',
        "CINSIYET": _cinsiyet ?? '',
        "TEL_NO": _telNoController.text,
        "ADRES": _adresController.text,
        "IL": _ilController.text,
        "ILCE": _ilceController.text,
      },
    );

    final result = jsonDecode(response.body);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'] ?? 'Beklenmedik bir hata oluştu')),
    );

    if (result['success'] == true) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bilgileri Düzenle"),
        backgroundColor: Colors.amber,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField("TC No", _tcController, enabled: false),
            _buildTextField("Ad", _adController),
            _buildTextField("Soyad", _soyadController),
            _buildTextField("Baba Adı", _babaAdiController),
            _buildTextField("Doğum Yeri", _dogumYeriController),

            const SizedBox(height: 20),
            GestureDetector(
              onTap: _selectDate,
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: _dogumTarihi == null
                        ? "Doğum Tarihi"
                        : "Doğum Tarihi: ${_dogumTarihi!.toLocal().toString().split(" ")[0]}",
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _cinsiyet,
              decoration: const InputDecoration(
                labelText: "Cinsiyet",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: "E", child: Text("Erkek")),
                DropdownMenuItem(value: "K", child: Text("Kadın")),
              ],
              onChanged: (value) {
                setState(() {
                  _cinsiyet = value;
                });
              },
            ),

            const SizedBox(height: 20),
            _buildTextField("Telefon", _telNoController),
            _buildTextField("Adres", _adresController),
            _buildTextField("İl", _ilController),
            _buildTextField("İlçe", _ilceController),

            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _saveChanges,
                icon: const Icon(Icons.save, color: Colors.white),
                label: const Text(
                  "Kaydet",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 5,
                  shadowColor: Colors.tealAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        enabled: enabled,
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
